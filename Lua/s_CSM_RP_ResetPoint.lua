local s_CSM_RP_ResetPoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function GetResetPointVolumeTypeName(VolumeType)
  local VolumeTypeName = {
    [UE.ESPResetPointVolumeType.ResetPoint] = "ResetPoint",
    [UE.ESPResetPointVolumeType.DeathVolume] = "DeathVolume",
    [UE.ESPResetPointVolumeType.PointData] = "PointData"
  }
  return VolumeTypeName[VolumeType] or "Unknown(" .. tostring(VolumeType) .. ")"
end

local OrderedMap = {}
OrderedMap.__index = OrderedMap

function OrderedMap.New()
  return setmetatable({
    Values = {},
    OrderedKeys = {}
  }, OrderedMap)
end

function OrderedMap:Add(Key, Value)
  if self.Values[Key] ~= nil then
    return false
  end
  self.Values[Key] = Value
  self.OrderedKeys[#self.OrderedKeys + 1] = Key
  return true
end

function OrderedMap:Remove(Key)
  if self.Values[Key] == nil then
    return
  end
  self.Values[Key] = nil
  for Index = 1, #self.OrderedKeys do
    if self.OrderedKeys[Index] == Key then
      table.remove(self.OrderedKeys, Index)
      return
    end
  end
end

function OrderedMap:GetLastValue()
  local LastKey = self.OrderedKeys[#self.OrderedKeys]
  if nil == LastKey then
    return nil
  end
  return self.Values[LastKey]
end

function s_CSM_RP_ResetPoint:OnConstruct(WaitingList)
  self.ResetPointSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPResetPointSystem.StaticClass())
  self.OnOverlapResetPointDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurrentMapID = 0
  self.bResetPointsLoaded = false
  self.bLoadMapFromResetPoint = false
  self.bPendingLoadResetPoints = false
  self.FinishEnterMapSubModule = nil
  self.MapIDChangeBindID = nil
  self.MapIDChangeSubModule = nil
  self.SaveID = _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.ResetPoint
  self.PersistentResetPointIDs = OrderedMap.New()
  local TaskModule = self.ParentSubModule:GetOtherSubModule("GameTaskSystem")
  local TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if nil ~= TaskInfoSystem then
    self.TaskInfoSystem = TaskInfoSystem
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnConstruct, task persistent delegate bind ids, create: %s, destroy: %s", tostring(self.OnTaskPersistentCreateBindID), tostring(self.OnTaskPersistentDestroyBindID))
  else
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:OnConstruct, Empty TaskInfoSystem, \230\148\182\228\184\141\229\136\176\230\140\129\228\185\133\229\140\150\233\135\141\231\189\174\231\130\185\239\188\140\230\173\187\228\186\161\231\155\146\229\173\144/\233\135\141\231\148\159\231\130\185\229\143\175\232\131\189\228\184\141\228\188\154\230\140\137\233\135\141\231\189\174\231\130\185\230\137\128\229\156\168\229\156\176\229\155\190\229\187\186\231\155\146")
  end
  self.DataTableLoadWaitingHandle = WaitingList:RegisterWaitingList("ResetPoint_DataTable")
  self.OnDataTableLoadedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnResetPointDataTableLoaded, self, self.OnDataTableLoaded)
  self.ResetPointSystem:Initialize(self.ParentSubModule.SubModuleConfig.DataTablePath)
end

function s_CSM_RP_ResetPoint:OnDataTableLoaded(LoadResult)
  if 1 ~= LoadResult then
    _SP.Logger.LogError("[ResetPoint] s_CSM_RP_ResetPoint:OnDataTableLoaded, failed to load reset point data table, result: %s", tostring(LoadResult))
  else
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnDataTableLoaded, reset point data table loaded")
  end
  self:ClearDataTableLoadWaiting()
end

function s_CSM_RP_ResetPoint:ClearDataTableLoadWaiting()
  if self.OnDataTableLoadedHandle ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnDataTableLoadedHandle)
    self.OnDataTableLoadedHandle = nil
  end
  local WaitingHandle = self.DataTableLoadWaitingHandle
  self.DataTableLoadWaitingHandle = nil
  if nil ~= WaitingHandle then
    WaitingHandle:OnWaitingOver()
  end
end

function s_CSM_RP_ResetPoint:OnClear(WaitingList)
  self:ClearDataTableLoadWaiting()
end

function s_CSM_RP_ResetPoint:OnInitialize(WaitingList)
  self:RegisterOverlapEvent()
end

function s_CSM_RP_ResetPoint:RegisterOverlapEvent()
  if self.OnResetPointOverlapHandle == nil then
    self.OnResetPointOverlapHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnResetPointOverlap, self, self.OnResetPointOverlap)
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RegisterOverlapEvent, cpp event: OnResetPointOverlap, handle: %s", tostring(self.OnResetPointOverlapHandle))
  end
end

function s_CSM_RP_ResetPoint:OnUnInitialize()
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnUnInitialize, loaded map id: %s, bResetPointsLoaded: %s, bLoadMapFromResetPoint: %s, bPendingLoadResetPoints: %s", tostring(self.CurrentMapID), tostring(self.bResetPointsLoaded), tostring(self.bLoadMapFromResetPoint), tostring(self.bPendingLoadResetPoints))
  self:ClearDataTableLoadWaiting()
  if self.bResetPointsLoaded then
    self.ResetPointSystem:Deinitialize()
  end
  self.CurrentMapID = 0
  self.bResetPointsLoaded = false
  self.bLoadMapFromResetPoint = false
  self:ClearPendingLoadResetPoints()
  if self.OnResetPointOverlapHandle ~= nil then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnUnInitialize, unregister cpp event: OnResetPointOverlap, handle: %s", tostring(self.OnResetPointOverlapHandle))
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnResetPointOverlapHandle)
    self.OnResetPointOverlapHandle = nil
  end
  local TaskInfoSystem = self.TaskInfoSystem
  if nil ~= TaskInfoSystem then
    if nil ~= self.OnTaskPersistentCreateBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
      self.OnTaskPersistentCreateBindID = nil
    end
    if nil ~= self.OnTaskPersistentDestroyBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
      self.OnTaskPersistentDestroyBindID = nil
    end
  end
  self.TaskInfoSystem = nil
  self.PersistentResetPointIDs = OrderedMap.New()
end

function s_CSM_RP_ResetPoint:OnActive(WaitingList)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnActive, loaded map id: %s, bResetPointsLoaded: %s, bLoadMapFromResetPoint: %s, bPendingLoadResetPoints: %s", tostring(self.CurrentMapID), tostring(self.bResetPointsLoaded), tostring(self.bLoadMapFromResetPoint), tostring(self.bPendingLoadResetPoints))
  self:RefreshLoadMapByResetPoint(self:GetLastPersistentResetPointID())
end

function s_CSM_RP_ResetPoint:ResolveCurrentMapID()
  local WorldRegionSubModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionSubModule then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:ResolveCurrentMapID, WorldRegionModule is nil, \230\151\160\230\179\149\231\161\174\229\174\154\229\187\186\231\155\146\229\156\176\229\155\190")
    return 0
  end
  local CurrentMapID = WorldRegionSubModule:GetCurrentMapID()
  if nil == CurrentMapID or CurrentMapID <= 0 then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:ResolveCurrentMapID, invalid map id: %s", tostring(CurrentMapID))
    return 0
  end
  return CurrentMapID
end

function s_CSM_RP_ResetPoint:CanUseResetPointMap(ResetPointMapID, LogicalMapID)
  local WorldRegionSubModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionSubModule then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:CanUseResetPointMap, reject: WorldRegionModule is nil, reset point map: %s, logical map: %s", tostring(ResetPointMapID), tostring(LogicalMapID))
    return false
  end
  local ResetPointMapData = WorldRegionSubModule:GetMapDataForID(ResetPointMapID)
  if nil == ResetPointMapData then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:CanUseResetPointMap, reject: no map data for reset point map: %s, logical map: %s", tostring(ResetPointMapID), tostring(LogicalMapID))
    return false
  end
  local LogicalMapData = WorldRegionSubModule:GetMapDataForID(LogicalMapID)
  if nil == LogicalMapData then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:CanUseResetPointMap, reject: no map data for logical map: %s, reset point map: %s", tostring(LogicalMapID), tostring(ResetPointMapID))
    return false
  end
  if LogicalMapData.ModuleType == _SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.BigWorld then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:CanUseResetPointMap, reject: logical map is BigWorld, logical map: %s, reset point map: %s", tostring(LogicalMapID), tostring(ResetPointMapID))
    return false
  end
  local LevelPath = ResetPointMapData.LevelPath
  if nil == LevelPath or "" == LevelPath then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:CanUseResetPointMap, reject: reset point map: %s has empty LevelPath, logical map: %s", tostring(ResetPointMapID), tostring(LogicalMapID))
    return false
  end
  if LevelPath ~= LogicalMapData.LevelPath then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:CanUseResetPointMap, reject: level path differs, reset point map: %s (%s), logical map: %s (%s)", tostring(ResetPointMapID), tostring(LevelPath), tostring(LogicalMapID), tostring(LogicalMapData.LevelPath))
    return false
  end
  return true
end

function s_CSM_RP_ResetPoint:ResolveLoadMapID(ResetPointID)
  local LogicalMapID = self:ResolveCurrentMapID()
  local ResetPointMapID = 0
  if nil ~= ResetPointID then
    local bHasQuery, MapID = self:QueryResetPointMapID(ResetPointID)
    if bHasQuery and nil ~= MapID and MapID > 0 then
      ResetPointMapID = MapID
    end
  end
  if self.bLoadMapFromResetPoint then
    if ResetPointMapID <= 0 or ResetPointMapID == LogicalMapID or ResetPointMapID == self.CurrentMapID then
      _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, keep map: %s (already redirected), reset point: %s, reset point map: %s, logical map: %s", tostring(self.CurrentMapID), tostring(ResetPointID), tostring(ResetPointMapID), tostring(LogicalMapID))
      return self.CurrentMapID
    end
    if not self:CanUseResetPointMap(ResetPointMapID, self.CurrentMapID) then
      _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, keep map: %s, reset point: %s, reset point map: %s rejected, not same level as loaded map: %s", tostring(self.CurrentMapID), tostring(ResetPointID), tostring(ResetPointMapID), tostring(self.CurrentMapID))
      return self.CurrentMapID
    end
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, redirect map: %s -> %s, reset point: %s (sibling map)", tostring(self.CurrentMapID), tostring(ResetPointMapID), tostring(ResetPointID))
    return ResetPointMapID
  end
  if ResetPointMapID <= 0 or ResetPointMapID == LogicalMapID then
    if nil ~= ResetPointID and ResetPointMapID <= 0 then
      _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, reset point: %s has no map id (\232\161\140\231\188\186\229\164\177\230\136\150\230\149\176\230\141\174\232\161\168\230\156\170\229\138\160\232\189\189), logic map: %s", tostring(ResetPointID), tostring(LogicalMapID))
    else
      _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, keep logical map: %s, reset point: %s, reset point map: %s (same as logical map or no reset point)", tostring(LogicalMapID), tostring(ResetPointID), tostring(ResetPointMapID))
    end
    if LogicalMapID <= 0 then
      _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, logical map not ready yet, return 0, reset point: %s", tostring(ResetPointID))
    end
    return LogicalMapID
  end
  if not self:CanUseResetPointMap(ResetPointMapID, LogicalMapID) then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, keep logical map: %s, reset point: %s, reset point map: %s rejected, \228\184\141\229\156\168\229\144\140\228\184\128\231\137\169\231\144\134\229\133\179\229\141\161 / \229\164\167\228\184\150\231\149\140 / \231\188\186\229\156\176\229\155\190\230\149\176\230\141\174", tostring(LogicalMapID), tostring(ResetPointID), tostring(ResetPointMapID))
    return LogicalMapID
  end
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:ResolveLoadMapID, redirect map: logical %s -> %s, reset point: %s", tostring(LogicalMapID), tostring(ResetPointMapID), tostring(ResetPointID))
  self.bLoadMapFromResetPoint = true
  return ResetPointMapID
end

function s_CSM_RP_ResetPoint:LoadResetPointsForMap(MapID)
  if nil == MapID or MapID <= 0 then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:LoadResetPointsForMap, invalid map id: %s, skip", tostring(MapID))
    return false
  end
  if self.CurrentMapID == MapID then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:LoadResetPointsForMap, map id: %s already loaded, skip", tostring(MapID))
    return false
  end
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:LoadResetPointsForMap, map id: %s, previous map id: %s", tostring(MapID), tostring(self.CurrentMapID))
  if self.CurrentMapID > 0 then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:LoadResetPointsForMap, deinitialize previous map id: %s", tostring(self.CurrentMapID))
    self.ResetPointSystem:Deinitialize()
  end
  self.CurrentMapID = MapID
  self.bResetPointsLoaded = true
  self:RegisterOverlapEvent()
  self.ResetPointSystem:LoadResetPoints(MapID)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:LoadResetPointsForMap, LoadResetPoints submitted, map id: %s", tostring(MapID))
  return true
end

function s_CSM_RP_ResetPoint:GetLastPersistentResetPointID()
  local PointData = self:GetLastPersistentResetPointData()
  return PointData and PointData.ResetPointID or nil
end

function s_CSM_RP_ResetPoint:RefreshLoadMapByResetPoint(ResetPointID)
  local bWasPending = self.bPendingLoadResetPoints
  local MapID = self:ResolveLoadMapID(ResetPointID)
  if self:LoadResetPointsForMap(MapID) then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RefreshLoadMapByResetPoint, loaded map id: %s, reset point: %s, was pending: %s", tostring(MapID), tostring(ResetPointID), tostring(bWasPending))
    self:ClearPendingLoadResetPoints()
    return true
  end
  if MapID > 0 and self.CurrentMapID == MapID then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RefreshLoadMapByResetPoint, map id: %s already loaded, reset point: %s, was pending: %s", tostring(MapID), tostring(ResetPointID), tostring(bWasPending))
    self:ClearPendingLoadResetPoints()
    return true
  end
  self:MarkPendingLoadResetPoints()
  return false
end

function s_CSM_RP_ResetPoint:MarkPendingLoadResetPoints()
  if self.bPendingLoadResetPoints then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:MarkPendingLoadResetPoints, ignore: already pending, loaded map id: %s", tostring(self.CurrentMapID))
    return
  end
  self.bPendingLoadResetPoints = true
  _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:MarkPendingLoadResetPoints, map id not ready, loaded map id: %s, wait for map ready to load reset points", tostring(self.CurrentMapID))
  self:RegisterFinishEnterMapRetry()
  self:RegisterMapIDChangeRetry()
end

function s_CSM_RP_ResetPoint:ClearPendingLoadResetPoints()
  self.bPendingLoadResetPoints = false
  self:UnregisterFinishEnterMapRetry()
  self:UnregisterMapIDChangeRetry()
end

function s_CSM_RP_ResetPoint:OnFinishEnterMapForRetry(luaObject, Msg)
  self.FinishEnterMapSubModule = nil
  if not self.bPendingLoadResetPoints then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnFinishEnterMapForRetry, ignore: no pending load, map id: %s", tostring(Msg and Msg.map_id))
    self:UnregisterMapIDChangeRetry()
    return
  end
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnFinishEnterMapForRetry, map id: %s ready, retry load reset points", tostring(Msg and Msg.map_id))
  if not self:RefreshLoadMapByResetPoint(self:GetLastPersistentResetPointID()) then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:OnFinishEnterMapForRetry, map still not ready after finish enter map, keep waiting for map id change")
  end
end

function s_CSM_RP_ResetPoint:RegisterFinishEnterMapRetry()
  if self.FinishEnterMapSubModule ~= nil then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RegisterFinishEnterMapRetry, ignore: already registered")
    return
  end
  local WorldRegionSubModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionSubModule or nil == WorldRegionSubModule.RegisterFinishEnterMap then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:RegisterFinishEnterMapRetry, WorldRegionModule or RegisterFinishEnterMap is nil, \229\156\176\229\155\190\230\153\154\229\176\177\231\187\170\230\151\182\230\151\160\230\179\149\232\161\165\229\187\186\231\162\176\230\146\158\231\155\146")
    return
  end
  self.FinishEnterMapSubModule = WorldRegionSubModule
  WorldRegionSubModule:RegisterFinishEnterMap(self, self.OnFinishEnterMapForRetry)
  if self.FinishEnterMapSubModule ~= nil then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RegisterFinishEnterMapRetry, registered finish enter map callback")
  else
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RegisterFinishEnterMapRetry, finish enter map already arrived, callback invoked synchronously, pending: %s", tostring(self.bPendingLoadResetPoints))
  end
end

function s_CSM_RP_ResetPoint:UnregisterFinishEnterMapRetry()
  local WorldRegionSubModule = self.FinishEnterMapSubModule
  if nil == WorldRegionSubModule then
    return
  end
  self.FinishEnterMapSubModule = nil
  WorldRegionSubModule:UnregisterFinishEnterMap(self)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:UnregisterFinishEnterMapRetry, unregistered finish enter map callback")
end

function s_CSM_RP_ResetPoint:RegisterMapIDChangeRetry()
  if self.MapIDChangeBindID ~= nil then
    return
  end
  local WorldRegionSubModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionSubModule or nil == WorldRegionSubModule.RegisterMapIDChange then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:RegisterMapIDChangeRetry, WorldRegionModule or RegisterMapIDChange is nil, \229\156\176\229\155\190\230\153\154\229\176\177\231\187\170\230\151\182\230\151\160\230\179\149\232\161\165\229\187\186\231\162\176\230\146\158\231\155\146")
    return
  end
  self.MapIDChangeSubModule = WorldRegionSubModule
  self.MapIDChangeBindID = WorldRegionSubModule:RegisterMapIDChange(self, self.OnMapIDChangeForRetry)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RegisterMapIDChangeRetry, bind id: %s", tostring(self.MapIDChangeBindID))
end

function s_CSM_RP_ResetPoint:UnregisterMapIDChangeRetry()
  local BindID = self.MapIDChangeBindID
  if nil == BindID then
    return
  end
  self.MapIDChangeBindID = nil
  local WorldRegionSubModule = self.MapIDChangeSubModule
  self.MapIDChangeSubModule = nil
  if nil ~= WorldRegionSubModule then
    WorldRegionSubModule:UnregisterMapIDChange(BindID)
  end
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:UnregisterMapIDChangeRetry, bind id: %s", tostring(BindID))
end

function s_CSM_RP_ResetPoint:OnMapIDChangeForRetry(NewMapID, PreviousMapID)
  if not self.bPendingLoadResetPoints then
    self:UnregisterMapIDChangeRetry()
    return
  end
  if nil == NewMapID or NewMapID <= 0 then
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnMapIDChangeForRetry, ignore invalid map id: %s", tostring(NewMapID))
    return
  end
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnMapIDChangeForRetry, map id: %s -> %s, retry load reset points", tostring(PreviousMapID), tostring(NewMapID))
  self:RefreshLoadMapByResetPoint(self:GetLastPersistentResetPointID())
end

function s_CSM_RP_ResetPoint:HasOverlappedResetPoint()
  return self.ResetPointSystem:HasOverlappedResetPoint()
end

function s_CSM_RP_ResetPoint:OnResetPointOverlap(VolumeType)
  local bValidPoint, OverlapLocation, OverlapRotator, ResetPointID = self.ResetPointSystem:GetLastOverlapInfo(VolumeType)
  if bValidPoint then
    local luaLocation = _SP.TypeConversion.toLuaVector(OverlapLocation)
    local luaRotator = _SP.TypeConversion.toLuaRotator(OverlapRotator)
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnResetPointOverlap, reset point id: %s, volume type: %s (%s), location: %s, loaded map id: %s", tostring(ResetPointID), tostring(VolumeType), GetResetPointVolumeTypeName(VolumeType), tostring(luaLocation), tostring(self.CurrentMapID))
    self.OnOverlapResetPointDelegate:Broadcast(luaLocation, luaRotator, ResetPointID, VolumeType)
  else
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:OnResetPointOverlap, not find reset point, volume type: %s (%s), loaded map id: %s", tostring(VolumeType), GetResetPointVolumeTypeName(VolumeType), tostring(self.CurrentMapID))
  end
end

function s_CSM_RP_ResetPoint:ClearLastOverlapInfo(VolumeType)
  self.ResetPointSystem:ClearLastOverlapInfo(VolumeType)
end

function s_CSM_RP_ResetPoint:GetKillBoxCameraConfigByID(ResetPointID)
  if self.ResetPointSystem == nil then
    return false
  end
  return self.ResetPointSystem:GetKillBoxCameraConfigByID(ResetPointID)
end

function s_CSM_RP_ResetPoint:RegisterOverlapResetPointDelegate(luaObject, luaCallback)
  local BindID = self.OnOverlapResetPointDelegate:Register(luaObject, luaCallback)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:RegisterOverlapResetPointDelegate, subscriber: %s, bind id: %s", tostring(luaObject and luaObject.SubSystemName), tostring(BindID))
  return BindID
end

function s_CSM_RP_ResetPoint:UnregisterOverlapResetPointDelegate(BindID)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:UnregisterOverlapResetPointDelegate, bind id: %s", tostring(BindID))
  self.OnOverlapResetPointDelegate:UnRegister(BindID)
end

function s_CSM_RP_ResetPoint:SetDebugEnable(bEnable)
end

function s_CSM_RP_ResetPoint:SavePointID(PointID, MapID)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:SavePointID, reset point id: %s, map id: %s", tostring(PointID), tostring(MapID))
  local MapExplorationManger = _SP.ModuleManager:GetSubModule("MapExplorationManger")
  MapExplorationManger:SetInteractStateData(_SP.DataManager.DataEnumTypeConfig.InteractiveType.ResetPoint, MapID, PointID)
end

function s_CSM_RP_ResetPoint:QueryResetPointByMapID(MapID)
  local MapExplorationManger = _SP.ModuleManager:GetSubModule("MapExplorationManger")
  local PointID = MapExplorationManger:GetInteractStateDataByID(_SP.DataManager.DataEnumTypeConfig.InteractiveType.ResetPoint, MapID)
  if nil == PointID or PointID <= 0 then
    return false
  end
  return self:QueryResetPoint(PointID)
end

function s_CSM_RP_ResetPoint:ClearSavedResetPointByMapID(MapID)
  local MapExplorationManger = _SP.ModuleManager:GetSubModule("MapExplorationManger")
  MapExplorationManger:ClearInteractStateDataByID(_SP.DataManager.DataEnumTypeConfig.InteractiveType.ResetPoint, MapID)
end

function s_CSM_RP_ResetPoint:QueryResetPoint(PointID)
  if PointID <= 0 or nil == PointID then
    return false, nil, nil
  end
  local bHasFound, ResetLocationUE, ResetRotatorUE = self.ResetPointSystem:GetResetPointTransformByID(PointID)
  local ResetLocation, ResetRotator
  if bHasFound then
    ResetLocation = _SP.TypeConversion.toLuaVector(ResetLocationUE)
    ResetRotator = _SP.TypeConversion.toLuaRotator(ResetRotatorUE)
  end
  return bHasFound, ResetLocation, ResetRotator
end

function s_CSM_RP_ResetPoint:QueryResetPointMapID(PointID)
  if nil == PointID or PointID <= 0 then
    return false, 0
  end
  local bHasFound, MapID = self.ResetPointSystem:GetResetPointMapID(PointID)
  return bHasFound, MapID
end

function s_CSM_RP_ResetPoint:GetLastPersistentResetPointData()
  return self.PersistentResetPointIDs:GetLastValue()
end

function s_CSM_RP_ResetPoint:GetLastPersistentResetPoint()
  local ResetPointData = self:GetLastPersistentResetPointData()
  local PointID = ResetPointData and ResetPointData.ResetPointID or 0
  local bHasFound, ResetLocation, ResetRotator
  if ResetPointData and PointID > 0 then
    bHasFound, ResetLocation, ResetRotator = self:QueryResetPoint(ResetPointData.ResetPointID)
  else
    bHasFound = false
  end
  return bHasFound, ResetLocation, ResetRotator, PointID
end

function s_CSM_RP_ResetPoint:OnTaskPersistentCreate(Data)
  if nil == Data then
    return
  end
  local SystemType = Data.SystemType
  local ResetPointID = Data.TemplateID
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.ResetPoint or nil == ResetPointID then
    return
  end
  if nil == Data.TaskID or nil == Data.TaskType or nil == Data.Index then
    _SP.Logger.LogError("[ResetPoint] s_CSM_RP_ResetPoint:OnTaskPersistentCreate, invalid data, task id:%d, task type:%d, task index:%d", Data.TaskID or -1, Data.TaskType or -1, Data.Index or -1)
    return
  end
  if nil == self.TaskInfoSystem then
    _SP.Logger.LogError("[ResetPoint] s_CSM_RP_ResetPoint:OnTaskPersistentCreate, TaskInfoSystem is nil")
    return
  end
  local InstanceID = self.TaskInfoSystem:MakeInstanceIDByPersistData(Data)
  local PersistentResetData = {
    ResetPointID = ResetPointID,
    WorldID = Data.MapID
  }
  if not self.PersistentResetPointIDs:Add(InstanceID, PersistentResetData) then
    _SP.Logger.LogWarn("[ResetPoint] s_CSM_RP_ResetPoint:OnTaskPersistentCreate, duplicated InstanceID:%s, existing ResetPointData:%s, new ResetPointID:%s", tostring(InstanceID), tostring(self.PersistentResetPointIDs.Values[InstanceID]), tostring(ResetPointID))
  else
    _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnTaskPersistentCreate, reset point id: %s, map id: %s, instance id: %s", tostring(ResetPointID), tostring(Data.MapID), tostring(InstanceID))
  end
  self:RefreshLoadMapByResetPoint(ResetPointID)
end

function s_CSM_RP_ResetPoint:OnTaskPersistentDestroy(Data)
  if nil == Data then
    return
  end
  local SystemType = Data.SystemType
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.ResetPoint then
    return
  end
  if nil == Data.TaskID or nil == Data.TaskType or nil == Data.Index or nil == self.TaskInfoSystem then
    return
  end
  local InstanceID = self.TaskInfoSystem:MakeInstanceIDByPersistData(Data)
  self.PersistentResetPointIDs:Remove(InstanceID)
  _SP.Logger.Log("[ResetPoint] s_CSM_RP_ResetPoint:OnTaskPersistentDestroy, reset point id: %s, map id: %s, instance id: %s", tostring(Data.TemplateID), tostring(Data.MapID), tostring(InstanceID))
end

return s_CSM_RP_ResetPoint
