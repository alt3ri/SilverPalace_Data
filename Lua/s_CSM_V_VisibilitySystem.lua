local s_CSM_V_VisibilitySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_V_VisibilitySystem:OnConstruct(WaitingList)
  self.SystemNameIndex = 0
  self.InstanceStateChangedEventID = 0
  self.CurrentMapID = 0
  self:InitVisibilitySystem(WaitingList)
end

function s_CSM_V_VisibilitySystem:OnInitialize(WaitingList)
  local WorldRegionSubModule = self.ParentSubModule.MainModule:GetSubModule("WorldRegionModule")
  if nil ~= WorldRegionSubModule then
    self.MapIDChangeEventID = WorldRegionSubModule:RegisterMapIDChange(self, self.OnEnterNewMap)
  end
end

function s_CSM_V_VisibilitySystem:OnActive()
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:SetLoadingFlag(false)
end

function s_CSM_V_VisibilitySystem:OnClear(WaitingList)
  self.SystemNameIndex = 0
  self.InstanceStateChangedEventID = 0
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:DisableSystem()
end

function s_CSM_V_VisibilitySystem:OnUnInitialize()
  local WorldRegionSubModule = self.ParentSubModule.MainModule:GetSubModule("WorldRegionModule")
  if nil ~= WorldRegionSubModule and nil ~= self.MapIDChangeEventID then
    WorldRegionSubModule:UnregisterMapIDChange(self.MapIDChangeEventID)
    self.MapIDChangeEventID = nil
  end
end

function s_CSM_V_VisibilitySystem:InitVisibilitySystem(WaitingList)
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:SetShieldPVS(true)
  VisibilitySystem:SetShieldVoxel(true)
  self.VisibilityMapConfigDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_VisibilityMapConfigTable)
  if nil ~= self.VisibilityMapConfigDataTable then
    local UEMapConfigArray = UE.TArray(UE.FSPLEVisibilityMapConfig)
    for Key, MapConfig in pairs(self.VisibilityMapConfigDataTable) do
      local UEMapConfig = UE.FSPLEVisibilityMapConfig()
      UEMapConfig.LevelID = MapConfig.ID
      UEMapConfig.DataPath = MapConfig.DataPath
      UEMapConfig.LevelMin = UE.FVector(MapConfig.LevelMinX, MapConfig.LevelMinY, MapConfig.LevelMinZ)
      UEMapConfig.LevelMax = UE.FVector(MapConfig.LevelMaxX, MapConfig.LevelMaxY, MapConfig.LevelMaxZ)
      UEMapConfigArray:Add(UEMapConfig)
    end
    VisibilitySystem:SetMapConfigData(UEMapConfigArray)
  end
  if _SP.NetWork:IsNetMode() and nil ~= _SP.NetWork.TargetMapID then
    self:OnEnterNewMap(_SP.NetWork.TargetMapID)
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  local bIsValidSpawnInfo = WorldRegionSystemUE:IsSpawnInfoValid()
  if true == bIsValidSpawnInfo then
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    if nil ~= SpawnTransform then
      VisibilitySystem:UpdateSpawnTransform(SpawnTransform.Translation)
    end
  end
  VisibilitySystem:SetLoadingFlag(true)
  VisibilitySystem:EnableSystem()
end

function s_CSM_V_VisibilitySystem:OnEnterNewMap(NewMapID)
  self:Log(string.format("[s_CSM_V_VisibilitySystem] OnEnterNewMap : %d", NewMapID), true)
  if self.CurrentMapID ~= NewMapID then
    self.CurrentBlockID = NewMapID
    local VisibilitySystem = self:GetVisibilityManager()
    if nil ~= VisibilitySystem then
      VisibilitySystem:UpdateMapID(self.CurrentBlockID)
    end
  end
end

function s_CSM_V_VisibilitySystem:GetVisibilityManager()
  local VisibilitySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEVisibilityManager.StaticClass())
  if nil == VisibilitySystem then
    self:Log(string.format("[s_CSM_V_VisibilitySystem] USPLEVisibilityManager is nil"), true)
  end
  return VisibilitySystem
end

function s_CSM_V_VisibilitySystem:CheckDynamicObjectVisibility(InLocationX, InLocationY, InLocationZ)
  local Result = UE.USPLEVisibilityManager.CheckDynamicObjectVisibility_CPP(InLocationX, InLocationY, InLocationZ)
  return Result
end

function s_CSM_V_VisibilitySystem:CheckStaticObjectVisibility(InInstanceID, InSystemID, InLocationX, InLocationY, InLocationZ, InVisibilityDistance)
  local Result, CameraDistance = UE.USPLEVisibilityManager.CheckStaticObjectVisibility_CPP(InInstanceID, InSystemID, InLocationX, InLocationY, InLocationZ, InVisibilityDistance)
  return Result, CameraDistance
end

function s_CSM_V_VisibilitySystem:Log(LogString, ForceLog)
  if self.ParentSubModule.bEnableDebug or ForceLog then
    _SP.Logger.Log(LogString)
  end
end

function s_CSM_V_VisibilitySystem:DrawVoxel(InGridID)
  self:Log(string.format("[s_CSM_V_VisibilitySystem] DrawVoxel: %d", InGridID), true)
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:DrawVoxel(InGridID)
end

function s_CSM_V_VisibilitySystem:DrawNearestVoxel()
  self:Log(string.format("[s_CSM_V_VisibilitySystem] DrawNearestVoxel"), true)
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:DrawNearestVoxel()
end

function s_CSM_V_VisibilitySystem:SetCheckType(InType)
  self:Log(string.format("[s_CSM_V_VisibilitySystem] SetCheckType: %d", InType), true)
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:SetCheckType(InType)
end

function s_CSM_V_VisibilitySystem:SetCheckStep(InStep)
  self:Log(string.format("[s_CSM_V_VisibilitySystem] SetCheckStep: %d", InStep), true)
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:SetCheckStep(InStep)
end

function s_CSM_V_VisibilitySystem:SetDrawPVSData(InDraw)
  self:Log(string.format("[s_CSM_V_VisibilitySystem] SetDrawPVSData: %s", tostring(InDraw)), true)
  local VisibilitySystem = self:GetVisibilityManager()
  if nil == VisibilitySystem then
    return
  end
  VisibilitySystem:SetDrawPVSData(InDraw)
end

return s_CSM_V_VisibilitySystem
