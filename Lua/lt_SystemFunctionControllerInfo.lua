local lt_SystemFunctionStateChangerHandle = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionStateChangerHandle")
local SystemFunctionControllerInfo = {}

function SystemFunctionControllerInfo:OnConstruct(SPSystemFunctionType, ParentSubSystem, IsValid)
  self.ParentSubSystem = ParentSubSystem
  self.SPSystemFunctionType = SPSystemFunctionType
  self.ChangerHandle = lt_SystemFunctionStateChangerHandle.New(SPSystemFunctionType, ParentSubSystem)
  self.IsValid = not not IsValid
  self.FunctionUnlockData = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerInfoData_Unlock").New(self)
  self.FunctionEnableData = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerInfoData_Enable").New(self)
  self.FunctionLoadData = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerInfoData_Load").New(self)
  self.FunctionActiveData = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerInfoData_Active").New(self)
end

function SystemFunctionControllerInfo:SetUnlockState(UnlockState, Source)
  return self.FunctionUnlockData:SetUnlockState(UnlockState, Source)
end

function SystemFunctionControllerInfo:IsUnlock(Source)
  return 0 ~= self.FunctionUnlockData:GetUnlockState(Source)
end

function SystemFunctionControllerInfo:GetLockSources(OutLockSources)
  return self.FunctionUnlockData:GetLockSources(OutLockSources)
end

function SystemFunctionControllerInfo:GetUnlockSources(OutUnlockSources)
  return self.FunctionUnlockData:GetUnlockSources(OutUnlockSources)
end

function SystemFunctionControllerInfo:SetEnable(EnableReason, ParamsTbl)
  self.FunctionEnableData:SetEnable(EnableReason, ParamsTbl)
end

function SystemFunctionControllerInfo:OnStopEnable(EnableReason)
  self.FunctionEnableData:OnStopEnable(EnableReason)
end

function SystemFunctionControllerInfo:SetDisable(DisableReason, ParamsTbl)
  self.FunctionEnableData:SetDisable(DisableReason, ParamsTbl)
end

function SystemFunctionControllerInfo:OnStopDisable(DisableReason)
  self.FunctionEnableData:OnStopDisable(DisableReason)
end

function SystemFunctionControllerInfo:IsDisableByReason(DisableReason)
  return self.FunctionEnableData:IsDisableByReason(DisableReason)
end

function SystemFunctionControllerInfo:GetDisableInfoMap()
  return self.FunctionEnableData:GetDisableInfoMap()
end

function SystemFunctionControllerInfo:SetLoadState(LoadReason, ParamsTbl, WaitingList, SwitcherHandle)
  self.FunctionLoadData:SetLoadState(LoadReason, ParamsTbl, WaitingList, SwitcherHandle)
end

function SystemFunctionControllerInfo:StopLoadState(LoadReason)
  self.FunctionLoadData:StopLoadState(LoadReason)
end

function SystemFunctionControllerInfo:SetActiveState(ActiveReason, ParamsTbl, SwitcherHandle)
  self.FunctionActiveData:SetActiveState(ActiveReason, ParamsTbl, SwitcherHandle)
end

function SystemFunctionControllerInfo:StopActiveState(ActiveReason)
  self.FunctionActiveData:StopActiveState(ActiveReason)
end

function SystemFunctionControllerInfo:SetDeActiveState(DeActiveReason, ParamsTbl, SwitcherHandle)
  self.FunctionActiveData:SetDeActiveState(DeActiveReason, ParamsTbl, SwitcherHandle)
end

function SystemFunctionControllerInfo:StopDeActiveState(DeActiveReason)
  self.FunctionActiveData:StopDeActiveState(DeActiveReason)
end

function SystemFunctionControllerInfo:CheckAndApplyUnlockStateChanged()
  if not self.FunctionUnlockData:IsUnlockStateChanged() then
    return true
  end
  self.FunctionUnlockData:CollectUnlockStateChangeInfo(self.ChangerHandle)
  local bApplySuccess, bIsUnlock = self.FunctionUnlockData:ApplyUnlockStateChange()
  if bApplySuccess then
    self.ChangerHandle:ApplyUnlockStateChange_Internal()
    return true
  else
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfo:CheckAndApplyUnlockStateChanged FunctionType: %s, ApplyEnableStateChange failed", self.ParentSubSystem.ParentSubModule:GetSystemFunctionName(self.SPSystemFunctionType))
    return false
  end
end

function SystemFunctionControllerInfo:CheckAndApplyEnableStateChanged()
  if not self.FunctionEnableData:GetIsMarkAsEnableChanged() then
    return true
  end
  self.FunctionEnableData:CollectEnableStateChangeInfo(self.ChangerHandle)
  local bApplySuccess, bIsEnable = self.FunctionEnableData:ApplyEnableStateChange()
  if bApplySuccess then
    self.ChangerHandle:ApplyEnableStateChange_Internal()
    return true
  else
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfo:CheckAndApplyEnableStateChanged FunctionType: %s, ApplyEnableStateChange failed", self.ParentSubSystem.ParentSubModule:GetSystemFunctionName(self.SPSystemFunctionType))
    return false
  end
end

function SystemFunctionControllerInfo:CheckAndApplyLoadStateChanged()
  if not self.FunctionLoadData:GetIsMarkAsLoadStateChanged() then
    return true
  end
  self.FunctionLoadData:CollectLoadStateChangeInfo(self.ChangerHandle)
  local bApplySuccess, bShouldLoad = self.FunctionLoadData:ApplyLoadStateChanged()
  if bApplySuccess then
    self.ChangerHandle:ApplyLoadStateChange_Internal()
    return true
  else
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfo:CheckAndApplyLoadStateChanged FunctionType: %s, ApplyLoadStateChange failed", self.ParentSubSystem.ParentSubModule:GetSystemFunctionName(self.SPSystemFunctionType))
    return false
  end
end

function SystemFunctionControllerInfo:CheckAndApplyActiveStateChanged()
  if not self.FunctionActiveData:GetIsMarkAsActiveChanged() then
    return true
  end
  self.FunctionActiveData:CollectActiveStateChangeInfo(self.ChangerHandle)
  local bApplySuccess, bIsActive = self.FunctionActiveData:ApplyActiveStateChanged()
  if bApplySuccess then
    self.ChangerHandle:ApplyActiveStateChange_Internal()
    return true
  else
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfo:CheckAndApplyActiveStateChanged FunctionType: %s, ApplyActiveStateChange failed", self.ParentSubSystem.ParentSubModule:GetSystemFunctionName(self.SPSystemFunctionType))
    return false
  end
end

function SystemFunctionControllerInfo:ApplyStateChange()
  if not self:CheckAndApplyUnlockStateChanged() then
    return false
  end
  if not self:CheckAndApplyEnableStateChanged() then
    return false
  end
  return true
end

function SystemFunctionControllerInfo:CheckCurrentIsEnable()
  return self.FunctionEnableData:IsCurrentEnable()
end

function SystemFunctionControllerInfo:GetFunctionHaveBeDisabled()
  return self.FunctionEnableData:GetFunctionHaveBeDisabled()
end

function SystemFunctionControllerInfo:GetIsMarkAsChanged()
  return self.FunctionUnlockData:IsUnlockStateChanged() or self.FunctionEnableData:GetIsMarkAsEnableChanged()
end

function SystemFunctionControllerInfo:IsCurrentLoad()
  return self.FunctionLoadData.bCurrentFunctionLoaded
end

function SystemFunctionControllerInfo:IsCurrentActive()
  return self.FunctionActiveData.bCurrentFunctionActive
end

function SystemFunctionControllerInfo:HasDeActiveReasons()
  return next(self.FunctionActiveData.DeActiveInfoMap) ~= nil
end

function SystemFunctionControllerInfo:MarkChanged()
  local FunctionStateChangerSystem = self.ParentSubSystem:GetSubModuleOtherSystem("FunctionStateChanger")
  if nil ~= FunctionStateChangerSystem then
    local Changed = self:GetIsMarkAsChanged()
    if Changed then
      FunctionStateChangerSystem:MarkFunctionStateChanged(self)
    else
      FunctionStateChangerSystem:UnMarkFunctionStateChanged(self)
    end
  end
end

return SystemFunctionControllerInfo
