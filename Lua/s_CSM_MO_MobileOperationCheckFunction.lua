local Func = require("Module.MainModule_WantedPoster.SM_WP_WantedPosterGameplay.ChallengeEndlessContent.lt_WP_WPG_EndlessStageData").Func
local s_CSM_MO_MobileOperationCheckFunction = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HORSE_DRIFT_ENTRY_ID = 9

function s_CSM_MO_MobileOperationCheckFunction:OnConstruct(waitingList)
  self.VehicleModule = nil
  self.VehicleDataChangedBindID = nil
end

function s_CSM_MO_MobileOperationCheckFunction:OnInitialize(waitingList)
  self.MobileOperationDispatcherSystem = self:GetSubModuleOtherSystem("MobileOperationDefaultDispatcher")
  self:TryInitVehicleDependency()
  self.OnSystemFunctionEnableChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnableChanged)
  self.OnSystemFunctionUnlockStateChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self.OnSystemFunctionUnlockStateChanged)
  self._WorldSkillTreeModule = self:GetOtherSubModule("WorldSkillTree")
  if self._WorldSkillTreeModule == nil then
    return
  end
  self._OnWorldSkillTreeDataChangedBindID = self._WorldSkillTreeModule:RegisterTreeDataChangedDelegate(self, self.OnWorldSkillTreeDataChanged)
end

function s_CSM_MO_MobileOperationCheckFunction:OnInitializeNetworkData(waitingList)
end

function s_CSM_MO_MobileOperationCheckFunction:OnActive()
  self:TryInitVehicleDependency()
end

function s_CSM_MO_MobileOperationCheckFunction:OnClear(waitingList)
end

function s_CSM_MO_MobileOperationCheckFunction:OnUnInitialize()
  if self._WorldSkillTreeModule ~= nil and nil ~= self._OnWorldSkillTreeDataChangedBindID then
    self._WorldSkillTreeModule:UnRegisterTreeDataChangedDelegate(self._OnWorldSkillTreeDataChangedBindID)
  end
  self._OnWorldSkillTreeDataChangedBindID = nil
  if self.OnSystemFunctionEnableChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnSystemFunctionEnableChangedHandle)
    self.OnSystemFunctionEnableChangedHandle = nil
  end
  if self.OnSystemFunctionUnlockStateChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.OnSystemFunctionUnlockStateChangedHandle)
    self.OnSystemFunctionUnlockStateChangedHandle = nil
  end
  if self.VehicleModule and self.VehicleDataChangedBindID then
    self.VehicleModule:UnRegisterVehicleDataChangedDelegate(self.VehicleDataChangedBindID)
  end
  self.VehicleDataChangedBindID = nil
  self.VehicleModule = nil
end

function s_CSM_MO_MobileOperationCheckFunction:TryInitVehicleDependency()
  if not self.VehicleModule then
    self.VehicleModule = self:GetOtherSubModule("Vehicle")
  end
  if not self.VehicleModule then
    return
  end
  local SM_RoleManager = self:GetOtherSubModule("RoleManager")
  if not SM_RoleManager then
    _SP.Logger.LogError("s_CSM_MO_MobileOperationCheckFunction:TryInitVehicleDependency SM_RoleManager is nil pls check")
    return
  end
  self.s_CSM_RM_VehicleManager = SM_RoleManager:GetSubModuleSystem("VehicleManager")
  if not self.s_CSM_RM_VehicleManager then
    _SP.Logger.LogError("s_CSM_MO_MobileOperationCheckFunction:TryInitVehicleDependency s_CSM_RM_VehicleManager is nil pls check")
    return
  end
  if not self.VehicleDataChangedBindID then
    self.VehicleDataChangedBindID = self.VehicleModule:RegisterVehicleDataChangedDelegate(self, self.OnVehicleDataChanged)
  end
end

local CheckEnableSystemFunctionTypeMap = {
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint] = {8},
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BanSprint] = {8},
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustWalk] = {8}
}
local CheckUnlockSystemFunctionTypeMap = {
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Jump] = {4},
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint] = {8}
}
local FlyHorseTreeType = {
  [_SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType.HorseMountSkill] = {32, 33}
}

function s_CSM_MO_MobileOperationCheckFunction:OnSystemFunctionEnableChanged(SystemFunctionType, IsEnable, Params)
  local CheckEnableOperationEntryIDList = CheckEnableSystemFunctionTypeMap[SystemFunctionType]
  if CheckEnableOperationEntryIDList and #CheckEnableOperationEntryIDList > 0 then
    self.ParentSubModule:UpdateMobileOperationEntryState(CheckEnableOperationEntryIDList)
  end
end

function s_CSM_MO_MobileOperationCheckFunction:OnSystemFunctionUnlockStateChanged(SystemFunctionType, IsUnlock, Params)
  local CheckUnlockOperationEntryIDList = CheckUnlockSystemFunctionTypeMap[SystemFunctionType]
  if CheckUnlockOperationEntryIDList and #CheckUnlockOperationEntryIDList > 0 then
    self.ParentSubModule:UpdateMobileOperationEntryState(CheckUnlockOperationEntryIDList)
  end
end

function s_CSM_MO_MobileOperationCheckFunction:OnWorldSkillTreeDataChanged(TreeType, Reason)
  if not TreeType then
    return
  end
  local CheckEnableOperationEntryIDList = FlyHorseTreeType[TreeType]
  if CheckEnableOperationEntryIDList and #CheckEnableOperationEntryIDList > 0 then
    self.ParentSubModule:UpdateMobileOperationEntryState(CheckEnableOperationEntryIDList)
  end
end

function s_CSM_MO_MobileOperationCheckFunction:OnVehicleDataChanged(Reason, Data)
  if not self:IsHorseDriftRelatedChange(Reason) then
    return
  end
  self:RefreshHorseDriftEntryState()
end

function s_CSM_MO_MobileOperationCheckFunction:IsHorseDriftRelatedChange(Reason)
  if nil == Reason then
    return true
  end
  local VehicleConfig = self.VehicleModule and self.VehicleModule.SubModuleConfig
  local ReasonConfig = VehicleConfig and VehicleConfig.VehicleDataChangedReason
  if not ReasonConfig then
    return true
  end
  return Reason == ReasonConfig.FullData or Reason == ReasonConfig.DataInvalidated
end

function s_CSM_MO_MobileOperationCheckFunction:RefreshHorseDriftEntryState()
  self.ParentSubModule:UpdateMobileOperationEntryState({HORSE_DRIFT_ENTRY_ID})
end

function s_CSM_MO_MobileOperationCheckFunction:CheckEnable_HorseDrift()
  if not self.MobileOperationDispatcherSystem then
    return false
  end
  return self.MobileOperationDispatcherSystem.bCanEnterDrift
end

function s_CSM_MO_MobileOperationCheckFunction:CheckEnable_Sprint()
  if not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BanSprint) and not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustWalk) and _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint) then
    return true
  else
    return false
  end
end

function s_CSM_MO_MobileOperationCheckFunction:CheckUnlock_HorseDrift()
  if not self.VehicleModule or not _SP.NetWork:IsNetMode() then
    return true
  end
  return self.VehicleModule:IsHorseMountSkillAvailable(_SP.DataManager.DataEnumTypeConfig.WorldSkillEffectType.HorseUnlockDrift)
end

function s_CSM_MO_MobileOperationCheckFunction:CheckUnlock_HorseGroundFly()
  if not self.s_CSM_RM_VehicleManager then
    return true
  end
  return self.s_CSM_RM_VehicleManager:GetGroundWingJumpUnlocked()
end

function s_CSM_MO_MobileOperationCheckFunction:CheckUnlock_HorseAirFly()
  if not self.s_CSM_RM_VehicleManager then
    return true
  end
  return self.s_CSM_RM_VehicleManager:GetFlyWingJumpUnlocked()
end

function s_CSM_MO_MobileOperationCheckFunction:CheckUnlock_Jump()
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Jump)
end

function s_CSM_MO_MobileOperationCheckFunction:CheckUnlock_Sprint()
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint)
end

return s_CSM_MO_MobileOperationCheckFunction
