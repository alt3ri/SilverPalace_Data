local SM_Common_InstanceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_InstanceSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InstanceSystem/SMC_Common_InstanceSystem"):New()
SM_Common_InstanceSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InstanceSystem/SL_Common_InstanceSystem"):New()

function SM_Common_InstanceSystem:OnInitialize(MainModuleConfig)
end

function SM_Common_InstanceSystem:NeedAutoTickSystem()
  return true
end

function SM_Common_InstanceSystem:OnUnInitialize(MainModuleConfig)
end

function SM_Common_InstanceSystem:OnFocusWorldStateOut()
end

function SM_Common_InstanceSystem:GetGMInfo()
  local GMInfo = {}
  GMInfo.LoadingRangeRate = self.SubSystems.InstanceSystem.LoadingRangeRate
  return GMInfo
end

function SM_Common_InstanceSystem:SetLoadingRangeRate(LoadingRangeRate)
  self.SubSystems.InstanceSystem:SetLoadingRangeRate(LoadingRangeRate)
end

function SM_Common_InstanceSystem:UpdateDataLinker(InstanceDataType, SystemTypeIndex, TargetWorldId, bRemove)
  self.SubSystems.InstanceSystem:UpdateDataLinker(InstanceDataType, SystemTypeIndex, TargetWorldId, bRemove)
end

function SM_Common_InstanceSystem:LoadWorldStreamingData(WorldID, KeepSystemIndices)
  self.SubSystems.InstanceSystem:LoadWorldStreamingData(WorldID, KeepSystemIndices)
end

function SM_Common_InstanceSystem:UnloadWorldStreamingData(WorldID, SystemIndices)
  self.SubSystems.InstanceSystem:UnloadWorldStreamingData(WorldID, SystemIndices)
end

function SM_Common_InstanceSystem:SetSystemFilter(SystemTypeIndex)
  self.SubSystems.InstanceSystem:SetSystemFilter(SystemTypeIndex)
end

function SM_Common_InstanceSystem:RegisterOnInstanceStateChangeEvent(SystemNameIndex, luaobject, callback, ...)
  if self.SubSystems.InstanceSystem.OnInstancesStateChanged then
    local BindId = self.SubSystems.InstanceSystem.OnInstancesStateChanged:Register(luaobject, callback, ...)
    self:RegisterSystemNameIndex(SystemNameIndex)
    return BindId
  else
    return nil
  end
end

function SM_Common_InstanceSystem:UnRegisterOnInstanceStateChangeEvent(SystemNameIndex, BindId)
  if self.SubSystems.InstanceSystem.OnInstancesStateChanged then
    self.SubSystems.InstanceSystem.OnInstancesStateChanged:UnRegister(BindId)
    self:UnregisterSystemNameIndex(SystemNameIndex)
  end
end

function SM_Common_InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(luaobject, callback, ...)
  if self.SubSystems.InstanceSystem.OnDynamicInstancesStateChanged then
    return self.SubSystems.InstanceSystem.OnDynamicInstancesStateChanged:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(BindId)
  if self.SubSystems.InstanceSystem.OnDynamicInstancesStateChanged then
    self.SubSystems.InstanceSystem.OnDynamicInstancesStateChanged:UnRegister(BindId)
  end
end

function SM_Common_InstanceSystem:RegisterOnMiniMapInstanceStateChangeEvent(luaobject, callback, ...)
  if self.SubSystems.InstanceSystem.OnMiniMapInstanceStateChanged then
    return self.SubSystems.InstanceSystem.OnMiniMapInstanceStateChanged:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_InstanceSystem:UnRegisterOnMiniMapInstanceStateChangeEvent(BindId)
  if self.SubSystems.InstanceSystem.OnMiniMapInstanceStateChanged then
    self.SubSystems.InstanceSystem.OnMiniMapInstanceStateChanged:UnRegister(BindId)
  end
end

function SM_Common_InstanceSystem:RegisterSystemNameIndex(SystemNameIndex)
  self.SubSystems.InstanceSystem:RegisterLuaSystemNameIndex(SystemNameIndex)
  self.SubSystems.InstanceSystem:BroadcastCachedDataBySystemNameIndex(SystemNameIndex)
end

function SM_Common_InstanceSystem:UnregisterSystemNameIndex(SystemNameIndex)
  self.SubSystems.InstanceSystem:UnregisterLuaSystemNameIndex(SystemNameIndex)
end

function SM_Common_InstanceSystem:RegisterDynamicSystemNameIndex(SystemNameIndex)
  self.SubSystems.InstanceSystem:RegisterDynamicSystemNameIndex(SystemNameIndex)
end

function SM_Common_InstanceSystem:UnregisterDynamicSystemNameIndex(SystemNameIndex)
  self.SubSystems.InstanceSystem:UnregisterDynamicSystemNameIndex(SystemNameIndex)
end

function SM_Common_InstanceSystem:RegisterMiniMapSystem(SystemNameIndex)
  self.SubSystems.InstanceSystem:RegisterMiniMapSystem(SystemNameIndex)
end

function SM_Common_InstanceSystem:UnregisterMiniMapSystem(SystemNameIndex)
  self.SubSystems.InstanceSystem:UnregisterMiniMapSystem(SystemNameIndex)
end

function SM_Common_InstanceSystem:InitMiniMapRange(InBoxExtent)
  self.SubSystems.InstanceSystem:InitMiniMapRange(InBoxExtent)
end

function SM_Common_InstanceSystem:RegisterTaskId(TaskId, TaskType)
  self.SubSystems.InstanceSystem:RegisterTaskId(TaskId, TaskType)
end

function SM_Common_InstanceSystem:UnregisterTaskId(TaskId, TaskType)
  self.SubSystems.InstanceSystem:UnregisterTaskId(TaskId, TaskType)
end

function SM_Common_InstanceSystem:UpdateMapID(mapId)
  _SP.Logger.Log(string.format("SM_Common_InstanceSystem Update MapId %s", tostring(mapId)))
  self.SubSystems.InstanceSystem:UpdateMapID(mapId)
end

function SM_Common_InstanceSystem:UpdateSourcePosition(Position)
  self.SubSystems.InstanceSystem:UpdateSourcePosition(Position)
end

function SM_Common_InstanceSystem:UpdateSourceRotator(Rotator)
  self.SubSystems.InstanceSystem:UpdateSourceRotator(Rotator)
end

function SM_Common_InstanceSystem:UpdateCharacterInfo(velocity, bInRiding, bInFight, playerMoveType, vehicleMoveType)
  playerMoveType = playerMoveType or 0
  vehicleMoveType = vehicleMoveType or 1
  self.SubSystems.InstanceSystem:UpdateCharacterInfo(velocity, bInRiding, bInFight, playerMoveType, vehicleMoveType)
end

function SM_Common_InstanceSystem:UpdateEnvironmentInfo(timeID, weatherID)
  self.SubSystems.InstanceSystem:UpdateEnvironmentInfo(timeID, weatherID)
end

function SM_Common_InstanceSystem:UpdateExternalFilterInfo(FilterType, IDs)
  return self.SubSystems.InstanceSystem:UpdateExternalFilterInfo(FilterType, IDs)
end

function SM_Common_InstanceSystem:IsEnvironmentMatched(timeID, weatherID)
  return self.SubSystems.InstanceSystem:IsEnvironmentMatched(timeID, weatherID)
end

function SM_Common_InstanceSystem:RequestSpecialTimeEnable(bSpecialTimeEnable, specialTimeID)
  self.SubSystems.InstanceSystem:RequestSpecialTimeEnable(bSpecialTimeEnable, specialTimeID)
end

function SM_Common_InstanceSystem:TestLoadMobileJson()
  self.SubSystems.InstanceSystem:TestLoadMobileJson()
end

function SM_Common_InstanceSystem:GetGridSize(SystemNameIndex, InstanceID)
  return self.SubSystems.InstanceSystem:GetGridSize(SystemNameIndex, InstanceID)
end

function SM_Common_InstanceSystem:GetLoadingRange(SystemNameIndex)
  return self.SubSystems.InstanceSystem:GetLoadingRange(SystemNameIndex)
end

function SM_Common_InstanceSystem:GetActiveInstanceCount()
  return self.SubSystems.InstanceSystem:GetActiveInstanceCount()
end

function SM_Common_InstanceSystem:GetLoadInstanceCount()
  return self.SubSystems.InstanceSystem:GetLoadInstanceCount()
end

function SM_Common_InstanceSystem:GetCacheDataBySystemIndex(InSystemNameIndex)
  return self.SubSystems.InstanceSystem:GetCacheDataBySystemIndex(InSystemNameIndex)
end

function SM_Common_InstanceSystem:SetForceWPLevelStreamingFlag(bInForceWPStreaming)
  return self.SubSystems.InstanceSystem:SetForceWPLevelStreamingFlag(bInForceWPStreaming)
end

return SM_Common_InstanceSystem
