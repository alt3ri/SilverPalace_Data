local s_CSM_WR_WorldSubRegionManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WR_WorldSubRegionManager:OnConstruct(WaitingList)
  self.WorldSubRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldSubRegionSystem.StaticClass())
end

function s_CSM_WR_WorldSubRegionManager:OnInitializeNetworkData(WaitingList)
  if self.WorldSubRegionSystemUE == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_WR_WorldSubRegionManager:OnConstruct, SPWorldSubRegionSystem is invalid"))
    return
  end
  local CurrentMapID = self.ParentSubModule.SubSystems.EnterMapCore:GetCurrentMapID()
  self.WorldSubRegionSystemUE:Init(self.ParentSubModule.SubModuleConfig.WorldSubRegionSystemConfigPath, CurrentMapID)
  self.WaitFinishLoadingHandle = WaitingList:RegisterWaitingList("WorldSubRegionSystem")
  self.WorldSubRegionConfigLoadFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnWorldSubRegionSystemConfigLoaded, self, self.OnConfigLoadFinish)
end

function s_CSM_WR_WorldSubRegionManager:OnInitialize(WaitingList)
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.WorldSubRegionEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  end
end

function s_CSM_WR_WorldSubRegionManager:OnActive(WaitingList)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.CurrentSubRegionUpdateHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCurrentWorldSubRegionUpdated, self, self.OnCurrentWorldSubRegionUpdated)
end

function s_CSM_WR_WorldSubRegionManager:OnCoreTick(DeltaTime)
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.BigWorld then
    return
  end
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if CurrentWorldState ~= UE.EWorldState.EWS_Normal and CurrentWorldState ~= UE.EWorldState.EWS_Focus then
    return
  end
  if self.WorldSubRegionSystemUE ~= nil then
    self.WorldSubRegionSystemUE:TryUpdateCurrentSubRegion()
  end
end

function s_CSM_WR_WorldSubRegionManager:OnClear(WaitingList)
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
  if nil ~= self.CurrentSubRegionUpdateHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CurrentSubRegionUpdateHandle)
  end
  self.CurrentSubRegionUpdateHandle = nil
  if nil ~= self.WorldSubRegionConfigLoadFinishEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.WorldSubRegionConfigLoadFinishEventID)
  end
  self.WorldSubRegionConfigLoadFinishEventID = nil
  self.WaitFinishLoadingHandle = nil
  if nil ~= self.WorldSubRegionSystemUE then
    self.WorldSubRegionSystemUE:Uninit()
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  self.WorldSubRegionSystemUE = nil
end

function s_CSM_WR_WorldSubRegionManager:OnUnInitialize()
end

function s_CSM_WR_WorldSubRegionManager:OnConfigLoadFinish()
  if self.WaitFinishLoadingHandle ~= nil then
    self.WaitFinishLoadingHandle:OnWaitingOver()
    self.WaitFinishLoadingHandle = nil
  end
end

function s_CSM_WR_WorldSubRegionManager:OnCurrentWorldSubRegionUpdated(NewSubRegionID)
  self.ParentSubModule.SubSystems.RegionTransition:UpdateCurrentMapData(NewSubRegionID)
end

function s_CSM_WR_WorldSubRegionManager:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  local InstanceLoad = false
  if InstanceState == SwitchState.Active then
    InstanceLoad = true
  elseif InstanceState == SwitchState.Unload then
    InstanceLoad = false
  else
    return
  end
  if self.WorldSubRegionSystemUE == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_WR_WorldSubRegionManager:OnInstanceStateChange, WorldSubRegionSystemUE is nil"))
    return
  end
  for _, id in pairs(InstanceIDs) do
    self.WorldSubRegionSystemUE:UpdateSubRegionInstanceState(id, InstanceLoad)
  end
end

function s_CSM_WR_WorldSubRegionManager:QueryMapIDByWorldPosition(WorldID, WorldPosition)
  if self.WorldSubRegionSystemUE == nil then
    return nil
  end
  local PositionUE = _SP.TypeConversion.toUEVector(WorldPosition)
  local MapID = self.WorldSubRegionSystemUE:QueryMapIDByWorldPosition(WorldID, PositionUE)
  if -1 == MapID then
    return nil
  end
  return MapID
end

function s_CSM_WR_WorldSubRegionManager:GetSubRegionsByRange(Center, Radius)
  if self.WorldSubRegionSystemUE == nil then
    return {}
  end
  local CenterUE = _SP.TypeConversion.toUEVector(Center)
  local ValidIDs = self.WorldSubRegionSystemUE:GetSubRegionsByRange(CenterUE, Radius)
  return ValidIDs:ToTable()
end

function s_CSM_WR_WorldSubRegionManager:GetCurrentSubRegionAverageGroundSurface()
  if self.WorldSubRegionSystemUE == nil then
    return false, 0
  end
  local bSuccess, Result = self.WorldSubRegionSystemUE:GetCurrentSubRegionAverageGroundSurface()
  return bSuccess, Result
end

function s_CSM_WR_WorldSubRegionManager:GetAverageGroundSurfaceBySubRegionID(SubRegionID)
  if self.WorldSubRegionSystemUE == nil then
    return false, 0
  end
  local bSuccess, Result = self.WorldSubRegionSystemUE:GetAverageGroundSurfaceBySubRegionID(SubRegionID)
  return bSuccess, Result
end

function s_CSM_WR_WorldSubRegionManager:GetCurrentWorldOceanHorizon()
  if self.WorldSubRegionSystemUE == nil then
    return false, 0
  end
  local bSuccess, Result = self.WorldSubRegionSystemUE:GetCurrentWorldOceanHorizon()
  return bSuccess, Result
end

function s_CSM_WR_WorldSubRegionManager:GetWorldOceanHorizonByWorldID(WorldID)
  if self.WorldSubRegionSystemUE == nil then
    return false, 0
  end
  local bSuccess, Result = self.WorldSubRegionSystemUE:GetWorldOceanHorizonByWorldID(WorldID)
  return bSuccess, Result
end

return s_CSM_WR_WorldSubRegionManager
