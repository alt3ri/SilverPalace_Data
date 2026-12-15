local s_CSM_N_Navigation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local NavPointClass = _SP.MakeClass("Module/CommonSubModule/SubModule_Navigation/ModuleSystem/lt_Common_Nav_NavPointInfo")
local VSizeCeil = _SP.BaseTypeUtil.UEVectorSizeCeil
local NavParamTemplate = {}
local NavTrackTagPairTemplate = {}
local ResetLuaVector = _SP.BaseTypeUtil.ResetLuaVector
local VectorIsNearlyZero = _SP.BaseTypeUtil.UEVectorIsNearlyZero
local VectorCopy = _SP.BaseTypeUtil.UEVectorCopyInPlace
local RotatorCopy = _SP.BaseTypeUtil.UERotatorCopyInPlace
local UEVectorSub = _SP.BaseTypeUtil.UEVectorSub
local UEVector2DSub = _SP.BaseTypeUtil.UEVector2DSub
local TempOutNavPointInfoList = {}
local ResetTable = _SP.SPUtil.ResetTable

function s_CSM_N_Navigation:OnConstruct()
  self:InitNavTypeConfigMap()
  self.NavPoints = {}
  self.NavBeamHandles = {}
  self.CurMutexGroupMap = {}
  self.CurWorldState = UE.EWorldState.EWS_Normal
  self.InvalidNPCMap = {}
  self.LongAxisRatio = self:GetConfigByKey("LongAxisRatio", tonumber)
  self.MinorAxisRatio = self:GetConfigByKey("MinorAxisRatio", tonumber)
  self.YOffset = self:GetConfigByKey("YOffset", tonumber)
  self.NavBeamTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NavBeam)
  self.DefaultNavNPCDistance = self:GetConfigByKey("DefaultNavNPCDistance", tonumber)
  self.NavExitDistance = self:GetConfigByKey("NavExitDistance", tonumber)
  self.NavExitDistanceSqr = self.NavExitDistance * self.NavExitDistance
  self.LastPlayerPos = UE.FVector(0, 0, 0)
  self.CurPlayerPos = UE.FVector(0, 0, 0)
  self.LastCameraPos = UE.FVector(0, 0, 0)
  self.CurCameraPos = UE.FVector(0, 0, 0)
  self.LastCameraRot = UE.FRotator(0, 0, 0)
  self.CurCameraRot = UE.FRotator(0, 0, 0)
  self.bNavPointUpdated = true
  self.MovablePoints = {}
  self.NavParamPool = _SP.BaseType.SimpleObjectPool:new(NavParamTemplate)
  self.NavParamPool:Prepare(1)
  self.NavTrackTagPairPool = _SP.BaseType.SimpleObjectPool:new(NavTrackTagPairTemplate)
  self.NavTrackTagPairPool:Prepare(1)
  self:InitTempMembers()
end

function s_CSM_N_Navigation:GetAllNavTypeConfigMap()
  return self.NavTypeConfigMap
end

function s_CSM_N_Navigation:InitNavTypeConfigMap()
  if self.NavTypeConfigMap then
    return
  end
  self.NavTypeConfigMap = {}
  local NavTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NavTypeTable)
  if NavTable then
    for ID, Config in pairs(NavTable) do
      self.NavTypeConfigMap[ID] = {}
      for Key, value in pairs(Config) do
        self.NavTypeConfigMap[ID][Key] = value
      end
      if nil == self.NavTypeConfigMap[ID].WorldStateMap then
        self.NavTypeConfigMap[ID].WorldStateMap = {}
      end
      if Config.WorldStates then
        for i, WorldStatesName in ipairs(Config.WorldStates) do
          self.NavTypeConfigMap[ID].WorldStateMap[UE.EWorldState[WorldStatesName]] = true
        end
      end
    end
  else
    _SP.Logger.LogCfgError("C_NavTypeTable", nil, nil, "s_CSM_N_Navigation:InitNavTypeConfigMap can not find _SP.DataManager.DBConfig.TableType.C_NavTypeTable !")
  end
  return self.NavTypeConfigMap
end

function s_CSM_N_Navigation:GetNavTypeConfigByNavType(NavType)
  return self.NavTypeConfigMap[NavType]
end

function s_CSM_N_Navigation:OnInitialize()
  self.UniqueCache = self:GetSubModuleOtherSystem("NavUniqueCache")
  self.NavSaveSys = self:GetSubModuleOtherSystem("NavSave")
  local MapSubModule = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule
  self.MapSys = nil
  if MapSubModule then
    self.MapSys = MapSubModule.SubSystems.Map
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not self.WorldRegionModule then
    _SP.Logger.LogError("s_CSM_N_Navigation:OnInitialize WorldRegionModule not found!")
    return
  end
  self.RoleModule = self:GetOtherSubModule("RoleManager")
  if not self.RoleModule then
    _SP.Logger.LogWarn("s_CSM_N_Navigation:OnInitialize RoleManager module not found!")
    return
  end
  self.CppNavSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNavigationSystem.StaticClass())
  if not self.CppNavSystem then
    _SP.Logger.LogError("s_CSM_N_Navigation:OnInitialize CppNavSystem not found!")
    return
  end
  self.Bind_WorldStateEnter = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self:OnWorldStateEnter(nil, {
    EWS = _SP.WorldStateSystem:GetCurrentWorldState()
  })
end

function s_CSM_N_Navigation:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bind_WorldStateEnter)
  self.InvalidNPCMap = nil
  self.BelongWorldIDCache = nil
end

function s_CSM_N_Navigation:InitTempMembers()
  self.TempLuaVector1 = _SP.BaseType.FVector:new(0, 0, 0)
  self.TempVector1 = UE.FVector(0, 0, 0)
  self.TempVector2 = UE.FVector(0, 0, 0)
  self.bTempChangeRelate = false
  self.TempRelateDistance = UE.FVector(0, 0, 0)
  self.TempNavPointInfoList = {}
  self.TempUIWorldLocation = UE.FVector(0, 0, 0)
  self.TempStateParams = {}
  self.bTempNeedRefresh = false
end

function s_CSM_N_Navigation:GetConfigByKey(Key, ConvFunc)
  local Value = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_NavConfig, Key)
  if ConvFunc then
    return ConvFunc(Value)
  end
  return Value
end

function s_CSM_N_Navigation:GetNavParam()
  return self.NavParamPool:PopObject()
end

function s_CSM_N_Navigation:GetTrackTagPair()
  return self.NavTrackTagPairPool:PopObject()
end

function s_CSM_N_Navigation:SetNavigationPoint(NavType, PointID, NavParam, TrackTagPair)
  local NavTypeInfo = self:GetNavTypeConfigByNavType(NavType)
  if not NavTypeInfo then
    _SP.Logger.LogError("s_CSM_N_Navigation:SetNavigationPoint Can not find Nav Info! NavType:%d", NavType)
    return
  end
  self.bNavPointUpdated = true
  local MutexGroup = self:GetMutexGroup(NavType)
  local CurNavType = self.CurMutexGroupMap[MutexGroup]
  if CurNavType and CurNavType ~= NavType then
    self:EndNavigation(CurNavType)
    self.CurMutexGroupMap[MutexGroup] = nil
  end
  if not self.NavPoints[NavType] then
    self.NavPoints[NavType] = {}
  end
  local bNewPoint = false
  local NavPointInfo = self.NavPoints[NavType][PointID]
  local NavUniqueID = self.UniqueCache:GetUniqueID(NavType, PointID)
  if nil == NavPointInfo then
    if 1 == NavTypeInfo.bTrackOne then
      self:EndNavigation(CurNavType)
    end
    NavPointInfo = NavPointClass.New(NavType, PointID, NavUniqueID)
    self.NavPoints[NavType][PointID] = NavPointInfo
    bNewPoint = true
  end
  self:UpdateNavPointInfo(NavPointInfo, NavParam, TrackTagPair)
  if TrackTagPair then
    self:UpdateMapTrackTag(TrackTagPair)
  end
  if NavParam.BeamType then
    local DistSqr = self:GetTargetDistanceSqr(NavPointInfo.UIWorldLocation.X, NavPointInfo.UIWorldLocation.Y, NavPointInfo.UIWorldLocation.Z, NavTypeInfo.IsTwoDimensional)
    local BeamCfg = self:GetBeamConfig(NavParam.BeamType)
    if BeamCfg and DistSqr > BeamCfg.HideDistance * BeamCfg.HideDistance then
      self:LoadBeamActor(NavType, PointID, NavParam.BeamType, true)
    end
  end
  self.CurMutexGroupMap[MutexGroup] = NavType
  if NavTypeInfo.IsNeedSave then
    self.NavSaveSys:SetSavePoint(NavType, NavPointInfo)
  end
  if bNewPoint and true ~= NavParam.bDisableNewLog then
    _SP.Logger.LogWithGFrameNumber("s_CSM_N_Navigation:SetNavigationPoint NewPoint NavType: %d, PointID: %d", NavType, PointID)
  end
  self.ParentSubModule:CallOnNavPointSetNotifyByNavType(NavType, PointID)
  self.NavParamPool:PushObject(NavParam)
  if TrackTagPair then
    self.NavTrackTagPairPool:PushObject(TrackTagPair)
  end
end

function s_CSM_N_Navigation:RemoveNavigationPoint(NavType, PointID, bDisableLog)
  if not self.NavPoints[NavType] then
    return
  end
  if not self.NavPoints[NavType][PointID] then
    return
  end
  self.bNavPointUpdated = true
  local NavPointInfo = self.NavPoints[NavType][PointID]
  self.NavPoints[NavType][PointID] = nil
  if self.MovablePoints[NavPointInfo.NavUniqueID] then
    self.MovablePoints[NavPointInfo.NavUniqueID] = nil
  end
  local TrackTagPair = NavPointInfo.TrackTagPair
  if TrackTagPair and nil ~= self.MapSys then
    self.MapSys:RemoveTrackTag(TrackTagPair.MapID, TrackTagPair.TagType, TrackTagPair.TagID)
  end
  self:DestroyBeamActor(NavType, PointID)
  self:RecoverNavNPCIcon(NavPointInfo)
  if _SP.SPUtil.TableIsEmpty(self.NavPoints[NavType]) then
    local MutexGroup = self:GetMutexGroup(NavType)
    local CurNavType = self.CurMutexGroupMap[MutexGroup]
    if CurNavType and CurNavType == NavType then
      self.CurMutexGroupMap[MutexGroup] = nil
    end
  end
  local NavTypeInfo = self:GetNavTypeConfigByNavType(NavType)
  if nil ~= NavTypeInfo.IsNeedSave then
    self.NavSaveSys:SetRemoveSavePoint(NavType, PointID)
  end
  if true ~= bDisableLog then
    _SP.Logger.LogFormat("s_CSM_N_Navigation:RemoveNavigationPoint NavType: %d, PointID: %d", NavType, PointID)
  end
  self.ParentSubModule:CallOnNavPointRemoveNotifyByNavType(NavType, PointID)
end

function s_CSM_N_Navigation:UpdateNavPointInfo(NavPointInfo, NavParam, TrackTagPair)
  self.bNavPointUpdated = true
  for k, v in pairs(NavParam) do
    NavPointInfo[k] = v
  end
  if not NavPointInfo.WorldLocation and not NavParam.LocationX and not NavParam.LocationY and not NavParam.LocationZ then
    NavParam.LocationX = 0
    NavParam.LocationY = 0
    NavParam.LocationZ = 0
  end
  if NavParam.LocationX and NavParam.LocationY and NavParam.LocationZ then
    if not NavPointInfo.WorldLocation then
      NavPointInfo.WorldLocation = UE.FVector(NavParam.LocationX, NavParam.LocationY, NavParam.LocationZ)
    else
      NavPointInfo.WorldLocation.X, NavPointInfo.WorldLocation.Y, NavPointInfo.WorldLocation.Z = NavParam.LocationX, NavParam.LocationY, NavParam.LocationZ
    end
  end
  if TrackTagPair then
    NavPointInfo.TrackTagPair = {}
    for k, v in pairs(TrackTagPair) do
      NavPointInfo.TrackTagPair[k] = v
    end
  end
  if NavPointInfo.IconID ~= nil then
    local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NavIcon, NavPointInfo.IconID)
    if IconCfg then
      NavPointInfo.IconPath = IconCfg.IconPath
    end
  end
  self:CheckNavPointInfo(NavPointInfo)
  self:CalcUIWorldLocation(NavPointInfo)
  if NavPointInfo.TrackTagPair and NavPointInfo.NavRange then
    self:CalcRangeSize(NavPointInfo)
  end
  if NavPointInfo.IsNPCMove then
    self.MovablePoints[NavPointInfo.NavUniqueID] = NavPointInfo
  end
end

function s_CSM_N_Navigation:UpdateMapTrackTag(TrackTagPair)
  if not TrackTagPair then
    return
  end
  if not self.MapSys then
    return
  end
  local NavSaveSys = self:GetSubModuleOtherSystem("NavSave")
  if NavSaveSys and NavSaveSys:IsRecoveringPoint() then
    self.MapSys.ParentSubModule:CallDynamicSetTagDelegate(TrackTagPair.TagType, TrackTagPair.MapID, TrackTagPair.TagID)
  end
  self.MapSys:SetTrackTag(TrackTagPair.TrackType, TrackTagPair.MapID, TrackTagPair.TagType, TrackTagPair.TagID)
end

function s_CSM_N_Navigation:EndNavigation(NavType)
  if not self.NavPoints[NavType] then
    return
  end
  for PointID, _ in pairs(self.NavPoints[NavType]) do
    self:RemoveNavigationPoint(NavType, PointID)
  end
end

function s_CSM_N_Navigation:GetNavPointInfo(NavType, PointID)
  if self.NavPoints[NavType] then
    return self.NavPoints[NavType][PointID]
  end
  return nil
end

function s_CSM_N_Navigation:GetNavPointInfoIDListByNavType(NavType)
  ResetTable(TempOutNavPointInfoList)
  if self.NavPoints[NavType] then
    for _, NavPointInfo in pairs(self.NavPoints[NavType]) do
      TempOutNavPointInfoList[#TempOutNavPointInfoList + 1] = NavPointInfo.PointID
    end
  end
  return TempOutNavPointInfoList
end

function s_CSM_N_Navigation:GetNavPointInfoListByWorldID(WorldID, OutNavPointInfoList)
  for _, NavPointTable in pairs(self.NavPoints) do
    for _, NavPointInfo in pairs(NavPointTable) do
      local NavWorldID = NavPointInfo.WorldID
      if self.WorldRegionModule and self.WorldRegionModule:IsWorldBelongSame(WorldID, NavWorldID) then
        OutNavPointInfoList[#OutNavPointInfoList + 1] = NavPointInfo
      end
    end
  end
end

function s_CSM_N_Navigation:RefreshNavPointsCurrentWorld(DeltaTime, OutNavPointList)
  if not self.WorldRegionModule then
    return false, OutNavPointList
  end
  if not self.RoleModule then
    return false, OutNavPointList
  end
  self:CalcCurrentCharacterLocation()
  self.TempWorldID = self.WorldRegionModule:GetCurrentWorldID()
  ResetTable(self.TempNavPointInfoList)
  self:GetNavPointInfoListByWorldID(self.TempWorldID, self.TempNavPointInfoList)
  local OutCount = #OutNavPointList
  local NavTypeConfigMap = self.NavTypeConfigMap
  local CurWorldState = self.CurWorldState
  for _, NavPointInfo in pairs(self.TempNavPointInfoList) do
    local NavTypeInfo = NavTypeConfigMap[NavPointInfo.NavType]
    if NavTypeInfo then
      local WorldStateMap = NavTypeInfo.WorldStateMap
      local bWorldStateShow = WorldStateMap[CurWorldState] or CurWorldState == UE.EWorldState.EWS_Normal
      if bWorldStateShow then
        if NavPointInfo.ConsumerID then
          if self:CanNavPointShow(NavPointInfo) then
            OutCount = OutCount + 1
            OutNavPointList[OutCount] = NavPointInfo
          end
        else
          if NavPointInfo.NavNPCID then
            self:RefreshNavNPCLocation(NavPointInfo)
          end
          if not VectorIsNearlyZero(NavPointInfo.UIWorldLocation) then
            if NavPointInfo.BeamType then
              self:RefreshBeam(NavPointInfo)
            end
            if NavPointInfo.NavRange then
              self:RefreshNavRange(NavPointInfo)
            end
            if self:CanNavPointShow(NavPointInfo) then
              OutCount = OutCount + 1
              OutNavPointList[OutCount] = NavPointInfo
            end
          end
        end
      end
    end
  end
  return true
end

function s_CSM_N_Navigation:CanNavPointShow(NavPointInfo)
  if NavPointInfo.bAutoExitNav then
    local bExit = self:RefreshCheckAutoExit(NavPointInfo)
    if bExit then
      return false
    end
  end
  if NavPointInfo.bInNavRange then
    return false
  end
  return true
end

function s_CSM_N_Navigation:RefreshBeam(NavPointInfo)
  local BeamCfg = self:GetBeamConfig(NavPointInfo.BeamType)
  if not BeamCfg then
    return
  end
  local NavTypeInfo = self.NavTypeConfigMap[NavPointInfo.NavType]
  local UIWorldLoc = NavPointInfo.UIWorldLocation
  local DistSqr = self:GetTargetDistanceSqr(UIWorldLoc.X, UIWorldLoc.Y, UIWorldLoc.Z, NavTypeInfo.IsTwoDimensional)
  if DistSqr <= BeamCfg.HideDistance * BeamCfg.HideDistance then
    if self:GetBeamHandle(NavPointInfo.NavType, NavPointInfo.PointID) then
      self:SetBeamHidden(NavPointInfo.NavType, NavPointInfo.PointID, true)
    end
  elseif not self:GetBeamHandle(NavPointInfo.NavType, NavPointInfo.PointID) then
    self:LoadBeamActor(NavPointInfo.NavType, NavPointInfo.PointID, NavPointInfo.BeamType, false)
  else
    self:SetBeamHidden(NavPointInfo.NavType, NavPointInfo.PointID, false)
  end
end

function s_CSM_N_Navigation:RefreshNavNPCLocation(NavPointInfo)
  if NavPointInfo.IsNPCMove == true then
    self:RefreshMoveNpcLocation(NavPointInfo)
  else
    self:RefreshStandNpcLocation(NavPointInfo)
  end
end

function s_CSM_N_Navigation:RefreshStandNpcLocation(NavPointInfo)
  if not NavPointInfo.NavNPCID then
    return
  end
  local NavTypeInfo = self.NavTypeConfigMap[NavPointInfo.NavType]
  if not NavTypeInfo then
    _SP.Logger.LogError("s_CSM_N_Navigation:RefreshStandNpcLocation NavType is nil, NavType: %d, NavNPCID: %d", NavPointInfo.NavType, NavPointInfo.NavNPCID)
    return
  end
  local ObjectSystemType = NavPointInfo.ObjectSystemType or NavTypeInfo.NavObjectType
  if not ObjectSystemType then
    _SP.Logger.LogError("s_CSM_N_Navigation:RefreshStandNpcLocation ObjectSystemType is nil, NavNPCID: %d", NavPointInfo.NavNPCID)
    return
  end
  if NavPointInfo.bAutoExitNav then
    if not NavPointInfo.bRelateNPC then
      self:HideNavNPCIcon(NavPointInfo, ObjectSystemType)
      NavPointInfo.bRelateNPC = true
    end
    return
  end
  self.TempRelateDistance = self.DefaultNavNPCDistance
  if NavPointInfo.NavNPCDistance and 0 ~= NavPointInfo.NavNPCDistance then
    self.TempRelateDistance = NavPointInfo.NavNPCDistance
  end
  ResetLuaVector(self.TempLuaVector1)
  ResetTable(self.TempStateParams)
  self.ParentSubModule:CallNavPositionHandle(ObjectSystemType, NavPointInfo.NavNPCID, self.TempLuaVector1, self.TempStateParams)
  if true == self.TempStateParams.NoCreated then
    return
  end
  if self.TempLuaVector1:IsNearlyZero() then
    if not self.InvalidNPCMap[NavPointInfo.NavNPCID] then
      self.InvalidNPCMap[NavPointInfo.NavNPCID] = ObjectSystemType
      _SP.Logger.LogWarn("s_CSM_N_Navigation:RefreshStandNpcLocation FunctionalNPC IconOffset config not exist, ObjectType: %q, NPCID: %q", ObjectSystemType, NavPointInfo.NavNPCID)
    end
    return
  else
    self.InvalidNPCMap[NavPointInfo.NavNPCID] = nil
  end
  self.TempVector2.X, self.TempVector2.Y, self.TempVector2.Z = self.TempLuaVector1.x, self.TempLuaVector1.y, self.TempLuaVector1.z
  local DistSqr = self:GetTargetDistanceSqr(self.TempVector2.X, self.TempVector2.Y, self.TempVector2.Z, NavTypeInfo.IsTwoDimensional)
  if DistSqr > self.TempRelateDistance * self.TempRelateDistance then
    self.bTempChangeRelate = NavPointInfo.bRelateNPC == true
    NavPointInfo.bRelateNPC = false
    VectorCopy(NavPointInfo.UIWorldLocation, NavPointInfo.WorldLocation)
    if not NavPointInfo.bHandledRelate then
      if not NavPointInfo.bRetainNPCIcon then
        self:HideNavNPCIcon(NavPointInfo, ObjectSystemType)
      end
    elseif self.bTempChangeRelate and NavPointInfo.bRetainNPCIcon then
      self:RecoverNavNPCIcon(NavPointInfo)
    end
  else
    self.bTempChangeRelate = NavPointInfo.bRelateNPC == false
    NavPointInfo.bRelateNPC = true
    NavPointInfo.UIWorldLocation.X = self.TempLuaVector1.x
    NavPointInfo.UIWorldLocation.Y = self.TempLuaVector1.y
    NavPointInfo.UIWorldLocation.Z = self.TempLuaVector1.z
    if self.bTempChangeRelate and not NavPointInfo.bRetainNPCIcon then
      self:HideNavNPCIcon(NavPointInfo, ObjectSystemType)
    end
  end
  NavPointInfo.bHandledRelate = true
end

function s_CSM_N_Navigation:RefreshMoveNpcLocation(NavPointInfo)
  if not NavPointInfo.NavNPCID then
    return
  end
  local NavTypeInfo = self.NavTypeConfigMap[NavPointInfo.NavType]
  if not NavTypeInfo then
    _SP.Logger.LogError("s_CSM_N_Navigation:RefreshMoveNpcLocation NavType is nil, NavType: %d, NavNPCID: %d", NavPointInfo.NavType, NavPointInfo.NavNPCID)
    return
  end
  local ObjectSystemType = NavPointInfo.ObjectSystemType or NavTypeInfo.NavObjectType
  if not ObjectSystemType then
    _SP.Logger.LogError("s_CSM_N_Navigation:RefreshMoveNpcLocation ObjectSystemType is nil, NavNPCID: %d", NavPointInfo.NavNPCID)
    return
  end
  ResetLuaVector(self.TempLuaVector1)
  ResetTable(self.TempStateParams)
  self.ParentSubModule:CallNavPositionHandle(ObjectSystemType, NavPointInfo.NavNPCID, self.TempLuaVector1, self.TempStateParams)
  if self.TempStateParams.NoCreated == true then
    return
  end
  if self.TempLuaVector1:IsNearlyZero() then
    if not self.InvalidNPCMap[NavPointInfo.NavNPCID] then
      self.InvalidNPCMap[NavPointInfo.NavNPCID] = ObjectSystemType
      _SP.Logger.LogWarn("s_CSM_N_Navigation:RefreshMoveNpcLocation FunctionalNPC IconOffset config not exist, ObjectType: %q, NPCID: %q", ObjectSystemType, NavPointInfo.NavNPCID)
    end
    return
  else
    self.InvalidNPCMap[NavPointInfo.NavNPCID] = nil
  end
  NavPointInfo.UIWorldLocation.X = self.TempLuaVector1.x
  NavPointInfo.UIWorldLocation.Y = self.TempLuaVector1.y
  NavPointInfo.UIWorldLocation.Z = self.TempLuaVector1.z
  if NavPointInfo.TrackTagPair and self.MapSys then
    local TagParam = self.MapSys:GetTagParam()
    TagParam.LocationX = NavPointInfo.UIWorldLocation.X
    TagParam.LocationY = NavPointInfo.UIWorldLocation.Y
    TagParam.LocationZ = NavPointInfo.UIWorldLocation.Z
    self.MapSys:SetTagData(NavPointInfo.TrackTagPair.MapID, NavPointInfo.TrackTagPair.TagType, NavPointInfo.TrackTagPair.TagID, TagParam)
  end
  if NavPointInfo.bRelateNPC == false then
    self:HideNavNPCIcon(NavPointInfo, ObjectSystemType)
    NavPointInfo.bRelateNPC = true
  end
end

function s_CSM_N_Navigation:HideNavNPCIcon(NavPointInfo, ObjectSystemType)
  if NavPointInfo.bNavNPCIconHidden then
    return
  end
  if self.ParentSubModule:CallNavHeadHandle(ObjectSystemType, NavPointInfo.NavNPCID, true) then
    NavPointInfo.bNavNPCIconHidden = true
  end
end

function s_CSM_N_Navigation:RecoverNavNPCIcon(NavPointInfo)
  local NPCID = NavPointInfo.NavNPCID
  if not NPCID then
    return
  end
  local NavTypeInfo = self:GetNavTypeConfigByNavType(NavPointInfo.NavType)
  if not NavTypeInfo then
    _SP.Logger.LogError("s_CSM_N_Navigation:RecoverNavNPCIcon NavType is nil, NavType: %d, NavNPCID: %d", NavPointInfo.NavType, NavPointInfo.NavNPCID)
    return
  end
  local ObjectSystemType = NavPointInfo.ObjectSystemType or NavTypeInfo.NavObjectType
  if ObjectSystemType and NavPointInfo.bNavNPCIconHidden then
    NavPointInfo.bNavNPCIconHidden = false
    self.ParentSubModule:CallNavHeadHandle(ObjectSystemType, NavPointInfo.NavNPCID, false)
  end
end

function s_CSM_N_Navigation:RefreshCheckAutoExit(NavPointInfo)
  if not NavPointInfo.bAutoExitNav then
    return false
  end
  local NavTypeInfo = self.NavTypeConfigMap[NavPointInfo.NavType]
  local UIWorldLoc = NavPointInfo.UIWorldLocation
  local DistSqr = self:GetTargetDistanceSqr(UIWorldLoc.X, UIWorldLoc.Y, UIWorldLoc.Z, NavTypeInfo.IsTwoDimensional)
  if DistSqr <= self.NavExitDistanceSqr then
    self:RemoveNavigationPoint(NavPointInfo.NavType, NavPointInfo.PointID)
    return true
  end
  return false
end

function s_CSM_N_Navigation:GetTargetDistanceSqr(X, Y, Z, IsTwoDimensional)
  if IsTwoDimensional then
    return self.ParentSubModule:GetTargetXYDistanceSquareToPlayer(X, Y)
  end
  return self.ParentSubModule:GetTargetDistanceSquareToPlayer(X, Y, Z)
end

function s_CSM_N_Navigation:SetBeamHidden(NavType, PointID, bHidden)
  local Handle = self:GetBeamHandle(NavType, PointID)
  if Handle.bHidden == bHidden then
    return
  end
  if not Handle.ObjectHandle then
    return
  end
  Handle.ObjectHandle:SetHideInGame(bHidden, false)
  Handle.bHidden = bHidden
end

function s_CSM_N_Navigation:RefreshNavRange(NavPointInfo)
  if not self.MapSys then
    return
  end
  local TrackTagPair = NavPointInfo.TrackTagPair
  if not TrackTagPair then
    return
  end
  NavPointInfo.bInNavRange = self.MapSys:IsNeedCloseTrack(TrackTagPair.MapID, TrackTagPair.TagType, TrackTagPair.TagID)
end

function s_CSM_N_Navigation:CheckNavPointInfo(NavPointInfo)
  if NavPointInfo.WorldID == nil then
    _SP.Logger.LogError("s_CSM_N_Navigation:CheckNavPointInfo WorldID is nil, NavType: %d, PointID: %s", NavPointInfo.NavType, tostring(NavPointInfo.PointID))
  end
  if nil == NavPointInfo.WorldLocation then
    _SP.Logger.LogError("s_CSM_N_Navigation:CheckNavPointInfo WorldLocation is nil, NavType: %d, PointID: %s", NavPointInfo.NavType, tostring(NavPointInfo.PointID))
  end
end

function s_CSM_N_Navigation:LoadBeamActor(NavType, PointID, BeamType, bLog)
  local BeamTable = self.NavBeamTable and self.NavBeamTable[BeamType]
  if nil == BeamTable then
    if bLog then
      _SP.Logger.LogCfgError("C_NavBeam", BeamType, nil, "s_CSM_N_Navigation:LoadBeamActor BeamType is not exist, BeamType: %d", BeamType)
    end
    return
  end
  local EntryID = BeamTable.InteractiveEntryID
  local ObjectLoader = self:GetInteractingObjectLoader()
  if not ObjectLoader then
    if bLog then
      _SP.Logger.LogError("s_CSM_N_Navigation:LoadBeamActor ObjectLoader is nil, NavType: %d, PointID: %d, BeamType: %d", NavType, PointID, BeamType)
    end
    return
  end
  if nil ~= self:GetBeamHandle(NavType, PointID) then
    if bLog then
      _SP.Logger.LogError("s_CSM_N_Navigation:LoadBeamActor Beam has been Loading, NavType: %d, PointID: %d, BeamType: %d", NavType, PointID, BeamType)
    end
    return
  end
  local LoadHandle = ObjectLoader:LoadInteractingObject(EntryID, self.SubModuleConfig.ModuleName)
  LoadHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver, NavType, PointID)
  local BeamHandle = self:CreateBeamHandle(NavType, PointID)
  BeamHandle.LoadHandle = LoadHandle
  BeamHandle.ObjectHandle = nil
  BeamHandle.bHidden = false
  BeamHandle.BeamType = BeamType
end

function s_CSM_N_Navigation:OnInteractingObjectLoadOver(EntryID, NavType, PointID)
  if self.NavBeamHandles[NavType] == nil then
    return
  end
  local BeamHandle = self.NavBeamHandles[NavType][PointID]
  if nil == BeamHandle then
    return
  end
  local PointInfo = self:GetNavPointInfo(NavType, PointID)
  local Trans = _SP.TypeConversion.NewTransform(_SP.TypeConversion.toLuaVector(PointInfo.WorldLocation), _SP.BaseType.FRotator:new(0, 0, 0))
  local ObjectHandle = BeamHandle.LoadHandle:CreateLoadedInteractingObject(Trans, 0, true)
  if not ObjectHandle then
    _SP.Logger.LogError("s_CSM_N_Navigation:OnInteractingObjectLoadOver ObjectHandle is nil, NavType: %d, PointID: %d", NavType, PointID)
    return
  end
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver, NavType, PointID)
  BeamHandle.ObjectHandle = ObjectHandle
end

function s_CSM_N_Navigation:OnInteractingObjectCreateOver(InstanceID, NavType, PointID)
  if self.NavBeamHandles[NavType] == nil then
    return
  end
  local BeamHandle = self.NavBeamHandles[NavType][PointID]
  if nil == BeamHandle then
    return
  end
  _SP.Logger.LogFormat("s_CSM_N_Navigation:OnInteractingObjectCreateOver InstanceID: %d, NavType: %d, PointID: %d, BeamType: %d", InstanceID, NavType, PointID, BeamHandle.BeamType)
  if not self:CheckHasNavPoint(NavType, PointID) then
    self:DestroyBeamActor(NavType, PointID)
  end
end

function s_CSM_N_Navigation:GetBeamHandle(NavType, PointID)
  if self.NavBeamHandles[NavType] == nil then
    return nil
  end
  return self.NavBeamHandles[NavType][PointID]
end

function s_CSM_N_Navigation:CreateBeamHandle(NavType, PointID)
  if self.NavBeamHandles[NavType] == nil then
    self.NavBeamHandles[NavType] = {}
  end
  if self.NavBeamHandles[NavType][PointID] == nil then
    self.NavBeamHandles[NavType][PointID] = {}
  end
  return self.NavBeamHandles[NavType][PointID]
end

function s_CSM_N_Navigation:DestroyBeamActor(NavType, PointID)
  local BeamHandle = self:GetBeamHandle(NavType, PointID)
  if not BeamHandle then
    return
  end
  if BeamHandle.LoadHandle then
    BeamHandle.LoadHandle:OnUnInitialize()
  end
  if BeamHandle.ObjectHandle then
    BeamHandle.ObjectHandle:DestroyInteractingObject()
  end
  self.NavBeamHandles[NavType][PointID] = nil
  _SP.Logger.LogFormat("s_CSM_N_Navigation:DestroyBeamActor NavType: %d, PointID: %d, BeamType: %d", NavType, PointID, BeamHandle.BeamType)
end

function s_CSM_N_Navigation:CheckHasNavPoint(NavType, PointID)
  if not self.NavPoints[NavType] then
    return false
  end
  if not self.NavPoints[NavType][PointID] then
    return false
  end
  return true
end

function s_CSM_N_Navigation:GetInteractingObjectLoader()
  local InteractingSubModule = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule
  if nil ~= InteractingSubModule then
    return InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return nil
end

function s_CSM_N_Navigation:CalcPointDistanceToPlayer(TargetPos, bTwoDimension)
  if not bTwoDimension then
    UEVectorSub(self.TempVector1, TargetPos, self.LastPlayerPos)
  else
    UEVector2DSub(self.TempVector1, TargetPos, self.LastPlayerPos)
    self.TempVector1.Z = 0
  end
  return VSizeCeil(self.TempVector1)
end

function s_CSM_N_Navigation:CalcCurrentCharacterLocation()
  self.CurPlayerPos.X, self.CurPlayerPos.Y, self.CurPlayerPos.Z = self.RoleModule:GetCharacterLocation()
  self.CurCameraPos.X, self.CurCameraPos.Y, self.CurCameraPos.Z, self.CurCameraRot.Pitch, self.CurCameraRot.Yaw, self.CurCameraRot.Roll = self.RoleModule:GetCameraLocationRotation()
  VectorCopy(self.LastPlayerPos, self.CurPlayerPos)
  VectorCopy(self.LastCameraPos, self.CurCameraPos)
  RotatorCopy(self.LastCameraRot, self.CurCameraRot)
end

function s_CSM_N_Navigation:CalcUIWorldLocation(NavPointInfo)
  if not NavPointInfo.WorldLocation then
    return
  end
  if NavPointInfo.bInterp and NavPointInfo.UIWorldLocation and not NavPointInfo.InterpUILocation then
    if not NavPointInfo.InterpUILocation then
      NavPointInfo.InterpUILocation = UE.FVector(0, 0, 0)
    end
    VectorCopy(NavPointInfo.InterpUILocation, NavPointInfo.UIWorldLocation)
  end
  VectorCopy(NavPointInfo.UIWorldLocation, NavPointInfo.WorldLocation)
  if not NavPointInfo.BeamType then
    return
  end
  local BeamCfg = self:GetBeamConfig(NavPointInfo.BeamType)
  if BeamCfg then
    NavPointInfo.UIWorldLocation.Z = NavPointInfo.UIWorldLocation.Z + BeamCfg.OffsetZ
  end
end

function s_CSM_N_Navigation:CalcRangeSize(NavPointInfo)
  local TrackTagPair = NavPointInfo.TrackTagPair
  if not TrackTagPair then
    return
  end
  if not self.MapSys then
    return
  end
  if not NavPointInfo.NavRange or 0 == NavPointInfo.NavRange then
    return
  end
  local Param = self.MapSys:GetTagParam()
  Param.SizeX = NavPointInfo.NavRange
  Param.SizeY = NavPointInfo.NavRange
  Param.SizeZ = 0
  Param.RangeShowDistance = NavPointInfo.NavRangeShowDistance
  Param.bNeedShowRange = true
  self.MapSys:SetTagData(TrackTagPair.MapID, TrackTagPair.TagType, TrackTagPair.TagID, Param)
end

function s_CSM_N_Navigation:GetBeamConfig(BeamType)
  return self.NavBeamTable and self.NavBeamTable[BeamType]
end

function s_CSM_N_Navigation:SetNeedUpdate()
  self.bNavPointUpdated = true
end

function s_CSM_N_Navigation:GetMutexGroup(NavType)
  local NavConfigInfo = self.NavTypeConfigMap[NavType]
  if nil == NavConfigInfo then
    _SP.Logger.LogError("s_CSM_N_Navigation:GetMutexGroup NavConfigInfo is nil , NavType is %d", NavType)
    return
  end
  return NavConfigInfo.MutexGroup or _SP.DataManager.DataEnumTypeConfig.NavMutexType.Default
end

function s_CSM_N_Navigation:OnWorldStateEnter(FromWorldState, ToWorldState)
  self.CurWorldState = ToWorldState.EWS
  self:SetNeedUpdate()
end

function s_CSM_N_Navigation:OnCoreTick(DeltaTime)
end

function s_CSM_N_Navigation:HandleDebugInfo(DeltaTime)
  local NavType2Name = {}
  self.NavConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NavTypeTable)
  for Index, NavInfo in pairs(self.NavConfig) do
    NavType2Name[NavInfo.NavType] = Index
  end
  local Time = DeltaTime * 1.4
  local Color = UE.FLinearColor(0, 1, 0, 1)
  local Extent = UE.FVector(0.5, 0.5, 10000)
  local Extent2 = UE.FVector(20, 20, 20)
  for _, TypeMap in pairs(self.NavPoints) do
    for _, PointInfo in pairs(TypeMap) do
      local Center = PointInfo.WorldLocation
      UE.UKismetSystemLibrary.DrawDebugBox(_SP.GetWorld(), Center, Extent, Color, UE.FRotator(0, 0, 0), Time, 0)
      UE.UKismetSystemLibrary.DrawDebugBox(_SP.GetWorld(), Center, Extent2, Color, UE.FRotator(0, 0, 0), Time, 0)
      local TextHeight = 320
      UE.UKismetSystemLibrary.DrawDebugString(_SP.GetWorld(), PointInfo.WorldLocation + UE.FVector(0, 0, TextHeight), string.format("Type: %d(%s), ID: %d, NPCID: %s", PointInfo.NavType, NavType2Name[PointInfo.NavType], PointInfo.PointID, tostring(PointInfo.NavNPCID)), nil, Color, Time)
    end
  end
end

function s_CSM_N_Navigation:SetStyleParams(InLongAxisRatio, InMinorAxisRatio, InYOffset)
  self.LongAxisRatio = InLongAxisRatio
  self.MinorAxisRatio = InMinorAxisRatio
  self.YOffset = InYOffset
end

return s_CSM_N_Navigation
