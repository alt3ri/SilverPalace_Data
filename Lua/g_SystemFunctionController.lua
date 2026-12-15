local SystemFunctionController = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
SystemFunctionController.Config = _SP.MakeClass("Global/GlobalSystem/SystemFunctionController/SystemFunctionControllerConfig"):New()

function SystemFunctionController:OnInitialize()
  self.DelegateHandle_VersionUpdateFinished = _SP.VersionUpdateManager:RegisterOnVersionUpdateFinished(self, self.InitConfigData)
end

function SystemFunctionController:OnPostInitialize()
end

function SystemFunctionController:OnUnInitialize()
  if self.DelegateHandle_VersionUpdateFinished then
    _SP.VersionUpdateManager:UnregisterOnVersionUpdateFinished(self.DelegateHandle_VersionUpdateFinished)
    self.DelegateHandle_VersionUpdateFinished = nil
  end
end

function SystemFunctionController:InitConfigData()
  if self.ConfigReady then
    return
  end
  self.SystemParamMap = {}
  self.Config:BuildSystemConfigMap()
  self.Config:BuildGroupConfigMap()
  self.ConfigReady = true
end

function SystemFunctionController:SetSystemParam(Key, Value)
  self.SystemParamMap[Key] = Value
end

function SystemFunctionController:GetSystemParam(Key)
  return self.SystemParamMap[Key]
end

function SystemFunctionController:IsValid()
  local ModuleManager = _SP.ModuleManager
  if nil == ModuleManager then
    return false
  end
  local CurrentMainModule = ModuleManager.CurrentModule
  if nil == CurrentMainModule then
    return false
  end
  return nil ~= CurrentMainModule:GetSubModule("SystemFunctionController")
end

function SystemFunctionController:GetModule(try)
  local ModuleManager = _SP.ModuleManager
  if nil == ModuleManager then
    if not try then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionController:GetModule: ModuleManager not found !")
    end
    return nil
  end
  local CurrentMainModule = ModuleManager.CurrentModule
  if nil == CurrentMainModule then
    if not try then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionController:GetModule: Current main module not found !")
    end
    return nil
  end
  local SystemFunctionController = CurrentMainModule:GetSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    if not try then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionController:GetModule: SystemFunctionController not found in current main module (type = %s, path = %s) !", CurrentMainModule.ModuleType, CurrentMainModule.MainModulePath)
    end
    return nil
  end
  return SystemFunctionController
end

function SystemFunctionController:IsSystemFunctionTypeValid(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsSystemFunctionTypeValid(SystemFunctionType)
end

function SystemFunctionController:GetSystemFunctionName(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSystemFunctionName(SystemFunctionType) or nil
end

function SystemFunctionController:GetSystemSubModuleName(SystemFunctionType)
  if nil == SystemFunctionType then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionController:GetSystemSubModuleName: SystemFunctionType is nil !")
    return nil
  end
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSystemSubModuleName(SystemFunctionType) or nil
end

function SystemFunctionController:GetSubModuleSystemList(SubModuleName)
  if nil == SubModuleName then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionController:GetSubModuleSystemList: SubModuleName is nil !")
    return {}
  end
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSubModuleSystemList(SubModuleName) or {}
end

function SystemFunctionController:RequestSystemFunctionHandle(SystemFunctionType)
  if nil == SystemFunctionType then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionController:RequestSystemFunctionHandle: SystemFunctionType is nil !")
    return nil
  end
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RequestSystemFunctionHandle(SystemFunctionType) or nil
end

function SystemFunctionController:ReleaseSystemFunctionHandle(SystemFunctionType)
  if nil == SystemFunctionType then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionController:ReleaseSystemFunctionHandle: SystemFunctionType is nil !")
    return
  end
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:ReleaseSystemFunctionHandle(SystemFunctionType)
  end
end

function SystemFunctionController:FindSystemObserverHandle(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:FindSystemObserverHandle(SystemFunctionType) or nil
end

function SystemFunctionController:RequestSystemObserverHandle(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RequestSystemObserverHandle(SystemFunctionType) or nil
end

function SystemFunctionController:SetSystemFunctionUnlockState(SystemFunctionType, UnlockState, Source)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    return SystemFunctionController:SetSystemFunctionUnlockState(SystemFunctionType, UnlockState, Source)
  end
  return false
end

function SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType, Source)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType, Source)
end

function SystemFunctionController:GetSystemFunctionLockSources(SystemFunctionType, OutLockSources)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSystemFunctionLockSources(SystemFunctionType, OutLockSources) or OutLockSources
end

function SystemFunctionController:GetSystemFunctionUnlockSources(SystemFunctionType, OutUnlockSources)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSystemFunctionUnlockSources(SystemFunctionType, OutUnlockSources) or OutUnlockSources
end

function SystemFunctionController:SetSystemFunctionEnable(SystemFunctionType, EnableReason, EnableParams)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:SetSystemFunctionEnable(SystemFunctionType, EnableReason, EnableParams)
  end
end

function SystemFunctionController:StopSystemFunctionEnable(SystemFunctionType, EnableReason)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:StopSystemFunctionEnable(SystemFunctionType, EnableReason)
  end
end

function SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, DisableReason, DisableParams)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, DisableReason, DisableParams)
  end
end

function SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, DisableReason)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, DisableReason)
  end
end

function SystemFunctionController:IsSystemFunctionDisableByReason(SystemFunctionType, DisableReason)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    return SystemFunctionController:IsSystemFunctionDisableByReason(SystemFunctionType, DisableReason)
  end
  return false
end

function SystemFunctionController:GetSystemFunctionDisableInfo(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    return SystemFunctionController:GetSystemFunctionDisableInfo(SystemFunctionType)
  end
  return nil
end

function SystemFunctionController:CheckAndApplyEnableStateChanged(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:CheckAndApplyEnableStateChanged(SystemFunctionType)
  end
end

function SystemFunctionController:IsSystemFunctionValid(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:CheckTargetSystemFunctionValid(SystemFunctionType)
end

function SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:CheckTargetSystemFunctionEnable(SystemFunctionType)
end

function SystemFunctionController:IsSystemFunctionActive(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:CheckTargetSystemFunctionActive(SystemFunctionType)
end

function SystemFunctionController:GetSystemFunctionActiveParams(FunctionType, OutActiveParams)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSystemFunctionActiveParams(FunctionType, OutActiveParams) or {}
end

function SystemFunctionController:RegisterOnSystemFunctionUnlock(LuaObj, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterOnSystemFunctionUnlock(LuaObj, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterOnSystemFunctionUnlock(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterOnSystemFunctionUnlock(BindID)
  end
end

function SystemFunctionController:RegisterOnSystemFunctionEnable(LuaObj, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterOnSystemFunctionEnable(LuaObj, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterOnSystemFunctionEnable(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterOnSystemFunctionEnable(BindID)
  end
end

function SystemFunctionController:RegisterOnSystemFunctionActive(LuaObj, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterOnSystemFunctionActive(LuaObj, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterOnSystemFunctionActive(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterOnSystemFunctionActive(BindID)
  end
end

function SystemFunctionController:BuildSwitchContext(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:BuildSwitchContext(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, OverrideConfig) or nil
end

function SystemFunctionController:SwitchContext(Context_To)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchContext(Context_To) or nil
end

function SystemFunctionController:SwitchGroup(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchGroup(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig) or nil
end

function SystemFunctionController:SwitchGroupByUserOperation(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchGroupByUserOperation(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig) or nil
end

function SystemFunctionController:SwitchGroupBySystemLogic(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchGroupBySystemLogic(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig) or nil
end

function SystemFunctionController:SwitchBackgroundGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchBackgroundGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority) or nil
end

function SystemFunctionController:SwitchMutexGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchMutexGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority) or nil
end

function SystemFunctionController:SwitchDependentGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomDependentGroups, CustomPriority)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchDependentGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomDependentGroups, CustomPriority) or nil
end

function SystemFunctionController:SwitchFloatingGroup(SystemFunctionGroup, SystemReason, SystemParams, IsCritical)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:SwitchFloatingGroup(SystemFunctionGroup, SystemReason, SystemParams, IsCritical) or nil
end

function SystemFunctionController:SwitchGroupImmediately(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  if nil == SystemFunctionController then
    return false, nil
  end
  local IsSuccess, SwitcherHandle = SystemFunctionController:SwitchGroupImmediately(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  return IsSuccess, SwitcherHandle
end

function SystemFunctionController:ExitToBackground(DeActiveReason, DeActiveParams)
  local SystemFunctionController = self:GetModule(true)
  if nil == SystemFunctionController then
    return
  end
  SystemFunctionController:ExitToBackground(DeActiveReason, DeActiveParams)
end

function SystemFunctionController:ExitAllSystemFunctionGroup(Context_From, DeActiveReason, DeActiveParams, IncludeCriticalGroup)
  local SystemFunctionController = self:GetModule(true)
  if nil == SystemFunctionController then
    return
  end
  SystemFunctionController:ExitAllSystemFunctionGroup(Context_From, DeActiveReason, DeActiveParams, IncludeCriticalGroup)
end

function SystemFunctionController:SwitchGroupByUserOperationImmediately(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  if nil == SystemFunctionController then
    return false, nil
  end
  local IsSuccess, SwitcherHandle = SystemFunctionController:SwitchGroupByUserOperationImmediately(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  return IsSuccess, SwitcherHandle
end

function SystemFunctionController:SwitchGroupBySystemLogicImmediately(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  if nil == SystemFunctionController then
    return false, nil
  end
  local IsSuccess, SwitcherHandle = SystemFunctionController:SwitchGroupBySystemLogicImmediately(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  return IsSuccess, SwitcherHandle
end

function SystemFunctionController:GetGroupState(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetGroupState(SystemFunctionGroup) or self.Config.SwitchState.None
end

function SystemFunctionController:IsGroupValid(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsGroupValid(SystemFunctionGroup)
end

function SystemFunctionController:IsGroupSwitching(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsGroupSwitching(SystemFunctionGroup)
end

function SystemFunctionController:GetAnotherSwitchingGroup(SystemFunctionGroup)
  local AnotherSystemFunctionGroup, AnotherSystemFunctionGroupState
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    AnotherSystemFunctionGroup, AnotherSystemFunctionGroupState = SystemFunctionController:GetAnotherSwitchingGroup(SystemFunctionGroup)
  end
  return AnotherSystemFunctionGroup, AnotherSystemFunctionGroupState
end

function SystemFunctionController:IsGroupActivating(SystemFunctionGroup)
  return self:GetGroupState(SystemFunctionGroup) == self.Config.SwitchState.Activating
end

function SystemFunctionController:IsGroupDeActivating(SystemFunctionGroup)
  return self:GetGroupState(SystemFunctionGroup) == self.Config.SwitchState.DeActivating
end

function SystemFunctionController:IsGroupFirstActivating(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsGroupFirstActivating(SystemFunctionGroup)
end

function SystemFunctionController:IsGroupJumpingBack(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsGroupJumpingBack(SystemFunctionGroup)
end

function SystemFunctionController:IsGroupJumpingOut(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsGroupJumpingOut(SystemFunctionGroup)
end

function SystemFunctionController:IsGroupLastDeActivating(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsGroupLastDeActivating(SystemFunctionGroup)
end

function SystemFunctionController:IsGroupActive(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsActiveGroup(SystemFunctionGroup)
end

function SystemFunctionController:IsMutexOrBackgroundSwitching()
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsMutexOrBackgroundSwitching()
end

function SystemFunctionController:IsActiveGroup(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsActiveGroup(SystemFunctionGroup)
end

function SystemFunctionController:IsGroupPendingKill(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsGroupPendingKill(SystemFunctionGroup)
end

function SystemFunctionController:GetSwitchingSwitcherHandle(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSwitchingSwitcherHandle(SystemFunctionType) or nil
end

function SystemFunctionController:GetActiveSwitcherHandle(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetActiveSwitcherHandle(SystemFunctionType) or nil
end

function SystemFunctionController:GetSystemFunctionGroupCategory(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSystemFunctionGroupCategory(SystemFunctionGroup) or nil
end

function SystemFunctionController:GetCurrentGroups(OutSystemGroups)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetCurrentGroups(OutSystemGroups) or nil
end

function SystemFunctionController:GetCurrentGroupsByCategory(Categories, OutMatchList, OutMismatchList)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    local match_list, mismatch_list = SystemFunctionController:GetCurrentGroupsByCategory(Categories, OutMatchList, OutMismatchList)
    return match_list, mismatch_list
  end
  return {}, {}
end

function SystemFunctionController:RegisterSystemParamCheckFunction(SystemFunctionType, LuaObject, Function)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterSystemParamCheckFunction(SystemFunctionType, LuaObject, Function)
end

function SystemFunctionController:UnRegisterSystemParamCheckFunction(SystemFunctionType)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:UnRegisterSystemParamCheckFunction(SystemFunctionType)
end

function SystemFunctionController:IsSystemParamValid(SystemFunctionType, Params, SwitchSource)
  local SystemFunctionController = self:GetModule(true)
  if not SystemFunctionController then
    return false, nil
  end
  local result, message = SystemFunctionController:IsSystemParamValid(SystemFunctionType, Params, SwitchSource)
  return result, message
end

function SystemFunctionController:GetTrackActionID(SystemFunctionGroup)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetTrackActionID(SystemFunctionGroup) or nil
end

function SystemFunctionController:SetTrackActiveParams(SystemFunctionGroup, TrackActiveParams)
  local SystemFunctionController = self:GetModule(true)
  if not SystemFunctionController then
    return
  end
  SystemFunctionController:SetTrackActiveParams(SystemFunctionGroup, TrackActiveParams)
end

function SystemFunctionController:AppendTrackActiveParams(SystemFunctionGroup, key, value)
  local SystemFunctionController = self:GetModule(true)
  if not SystemFunctionController then
    return
  end
  SystemFunctionController:AppendTrackActiveParams(SystemFunctionGroup, key, value)
end

function SystemFunctionController:SetTrackDeActiveParams(SystemFunctionGroup, TrackDeActiveParams)
  local SystemFunctionController = self:GetModule(true)
  if not SystemFunctionController then
    return
  end
  SystemFunctionController:SetTrackDeActiveParams(SystemFunctionGroup, TrackDeActiveParams)
end

function SystemFunctionController:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
  local SystemFunctionController = self:GetModule(true)
  if not SystemFunctionController then
    return
  end
  SystemFunctionController:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
end

function SystemFunctionController:RegisterSwitchStartDelegate(LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterSwitchStartDelegate(LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterSwitchStartDelegate(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchStartDelegate(BindID)
  end
end

function SystemFunctionController:RegisterSwitchBeforeStepDelegate(LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterSwitchBeforeStepDelegate(LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterSwitchBeforeStepDelegate(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchBeforeStepDelegate(BindID)
  end
end

function SystemFunctionController:RegisterSwitchAfterStepDelegate(LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterSwitchAfterStepDelegate(LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterSwitchAfterStepDelegate(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchAfterStepDelegate(BindID)
  end
end

function SystemFunctionController:RegisterSwitchFinishDelegate(LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterSwitchFinishDelegate(LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterSwitchFinishDelegate(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchFinishDelegate(BindID)
  end
end

function SystemFunctionController:RegisterSwitchFailedDelegate(LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterSwitchFailedDelegate(LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterSwitchFailedDelegate(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchFailedDelegate(BindID)
  end
end

function SystemFunctionController:RegisterSwitchWastedDelegate(LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterSwitchWastedDelegate(LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterSwitchWastedDelegate(BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchWastedDelegate(BindID)
  end
end

function SystemFunctionController:GetSystemJumpConfig(JumpID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    local JumpConfig, TypeConfig, SystemFunctionGroupConfig = SystemFunctionController:GetSystemJumpConfig(JumpID)
    return JumpConfig, TypeConfig, SystemFunctionGroupConfig
  end
  return nil, nil, nil
end

function SystemFunctionController:GetSystemJumpDesc(JumpID)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:GetSystemJumpDesc(JumpID) or ""
end

function SystemFunctionController:IsSystemJumpValid(JumpID)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsSystemJumpValid(JumpID)
end

function SystemFunctionController:IsSystemJumpUnlock(JumpID)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsSystemJumpUnlock(JumpID)
end

function SystemFunctionController:IsSystemJumpEnable(JumpID)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:IsSystemJumpEnable(JumpID)
end

function SystemFunctionController:IsSystemJumpParamValid(JumpID)
  local SystemFunctionController = self:GetModule(true)
  if nil == SystemFunctionController then
    return false, nil
  end
  local result, message = SystemFunctionController:IsSystemJumpParamValid(JumpID)
  return result, message
end

function SystemFunctionController:CanExecuteSystemJump(JumpID)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:CanExecuteSystemJump(JumpID)
end

function SystemFunctionController:ExecuteSystemJump(JumpID, SwitchReason, OverrideConfig)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:ExecuteSystemJump(JumpID, SwitchReason, OverrideConfig) or nil
end

function SystemFunctionController:ClearAllGroup(IncludeCriticalGroup)
  local SystemFunctionController = self:GetModule(true)
  if SystemFunctionController then
    SystemFunctionController:ClearAllGroup(IncludeCriticalGroup)
  end
end

function SystemFunctionController:RegisterJumpStartDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterJumpStartDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterJumpStartDelegate(JumpID, BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterJumpStartDelegate(JumpID, BindID)
  end
end

function SystemFunctionController:RegisterJumpBeforeStepDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterJumpBeforeStepDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterJumpBeforeStepDelegate(JumpID, BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterJumpBeforeStepDelegate(JumpID, BindID)
  end
end

function SystemFunctionController:RegisterJumpAfterStepDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterJumpAfterStepDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterJumpAfterStepDelegate(JumpID, BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterJumpAfterStepDelegate(JumpID, BindID)
  end
end

function SystemFunctionController:RegisterJumpFinishDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionController = self:GetModule(true)
  return nil ~= SystemFunctionController and SystemFunctionController:RegisterJumpFinishDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SystemFunctionController:UnRegisterJumpFinishDelegate(JumpID, BindID)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterJumpFinishDelegate(JumpID, BindID)
  end
end

function SystemFunctionController:HasMutexGroupCanAttach(DependentSystemGroup)
  local SystemFunctionController = self:GetModule(true)
  if nil ~= SystemFunctionController then
    return SystemFunctionController:HasMutexGroupCanAttach(DependentSystemGroup)
  end
  return false
end

function SystemFunctionController:GetSystemNameByID(SystemFunctionType)
  if not self.Config.SystemID2Name then
    _SP.Logger.LogWarn("SystemFunctionController:GetSystemNameByID SystemID2Name map not found!")
    return "None"
  end
  if not SystemFunctionType then
    _SP.Logger.LogWarn("SystemFunctionController:GetSystemNameByID SystemFunctionType is nil!")
    return "None"
  end
  return self.Config.SystemID2Name[SystemFunctionType] or tostring(SystemFunctionType)
end

function SystemFunctionController:GetDisableSourceNameByID(DisableSource)
  if not self.Config.DisableSourceID2Name then
    _SP.Logger.LogWarn("SystemFunctionController:GetSystemDisableSourceNameByID DisableSourceID2Name map not found!")
    return "None"
  end
  if not DisableSource then
    _SP.Logger.LogWarn("SystemFunctionController:GetSystemDisableSourceNameByID DisableSource is nil!")
    return "None"
  end
  return self.Config.DisableSourceID2Name[DisableSource] or tostring(DisableSource)
end

return SystemFunctionController
