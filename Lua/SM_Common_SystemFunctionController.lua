local SM_Common_SystemFunctionController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SystemFunctionController.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/SMC_Common_SystemFunctionController").New()
SM_Common_SystemFunctionController.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/SL_Common_SystemFunctionController").New()

function SM_Common_SystemFunctionController:OnInitialize(MainModuleConfig)
  self:TryReadTravelParams()
  local authentic = _SP.VersionUpdateManager.Authentic
  local isAudit = authentic:IsInAudit()
  if true == isAudit then
    self:SetSystemFunctionUnlockState(_SP.SystemFunctionController.Config.SystemFunctionType.HUD_Chat, 0, "isAudit")
    self:SetSystemFunctionUnlockState(_SP.SystemFunctionController.Config.SystemFunctionType.ChatUI, 0, "isAudit")
  end
end

function SM_Common_SystemFunctionController:OnUnInitialize()
end

function SM_Common_SystemFunctionController:NeedAutoTickSystem()
  return true
end

function SM_Common_SystemFunctionController:IsVerboseLog()
  return false
end

function SM_Common_SystemFunctionController:TryReadTravelParams()
  local TravelParams = _SP.SystemFunctionController:GetSystemParam()
  if nil == TravelParams then
    _SP.Logger.LogWithGFrameNumber("SM_Common_SystemFunctionController:TryReadTravelParams TravelParams is nil")
    return
  end
  local SwitcherType = _SP.SystemFunctionController.CurrentSwitcherType
  local SwitcherPath = self.SubModuleConfig.SubModuleSwitcherPath[SwitcherType]
  if not SwitcherPath then
    _SP.Logger.LogError("SM_Common_SystemFunctionController:TryReadTravelParams SwitcherPath is nil")
    return
  end
  local SwitcherClass = _SP.MakeClass(SwitcherPath)
  if not SwitcherClass then
    _SP.Logger.LogError("SM_Common_SystemFunctionController:TryReadTravelParams SwitcherClass is nil")
    return
  end
  local Switcher = SwitcherClass.New()
  Switcher:StartFromReader(TravelParams)
end

function SM_Common_SystemFunctionController:IsSystemFunctionTypeValid(SystemFunctionType)
  return _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SystemFunctionType, SystemFunctionType) ~= nil
end

function SM_Common_SystemFunctionController:GetSystemFunctionName(SystemFunctionType)
  local SystemFunctionName = _SP.SystemFunctionController:GetSystemNameByID(SystemFunctionType)
  return string.format("%s(%s)", SystemFunctionName, tostring(SystemFunctionType))
end

function SM_Common_SystemFunctionController:GetDisableSourceName(DisableSource)
  local DisableSourceName = _SP.SystemFunctionController:GetDisableSourceNameByID(DisableSource)
  return string.format("%s(%s)", DisableSourceName, tostring(DisableSource))
end

function SM_Common_SystemFunctionController:GetSystemSubModuleName(SystemFunctionType)
  local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig[SystemFunctionType]
  return nil ~= SystemFunctionConfig and SystemFunctionConfig.SubModuleName or nil
end

function SM_Common_SystemFunctionController:GetSubModuleSystemList(SubModuleName)
  local SystemFunctionTypeList = {}
  for _, SystemFunctionConfig in pairs(_SP.SystemFunctionController.Config.SystemFunctionConfig) do
    if SystemFunctionConfig.SubModuleName == SubModuleName then
      SystemFunctionTypeList[#SystemFunctionTypeList + 1] = SystemFunctionConfig.SystemFunctionType
    end
  end
  return SystemFunctionTypeList
end

function SM_Common_SystemFunctionController:RequestSystemFunctionHandle(SubFunctionType)
  if self:IsVerboseLog() then
    _SP.Logger.LogWithGFrameNumber("SM_Common_SystemFunctionController:RequestSystemFunctionHandle SubFunctionType:%s", SubFunctionType)
  end
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if SystemFunctionInfoCenter then
    local SystemFunctionHandle = SystemFunctionInfoCenter:RequestSystemFunctionHandle(SubFunctionType)
    return SystemFunctionHandle
  end
  return nil
end

function SM_Common_SystemFunctionController:ReleaseSystemFunctionHandle(SubFunctionType)
  if self:IsVerboseLog() then
    _SP.Logger.LogWithGFrameNumber("SM_Common_SystemFunctionController:ReleaseSystemFunctionHandle SubFunctionType:%s", SubFunctionType)
  end
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if SystemFunctionInfoCenter then
    SystemFunctionInfoCenter:ReleaseSystemFunctionHandle(SubFunctionType)
  end
end

function SM_Common_SystemFunctionController:FindSystemObserverHandle(SubFunctionType)
  _SP.Logger.LogWithGFrameNumber("SM_Common_SystemFunctionController:FindSystemObserverHandle SubFunctionType:%s", SubFunctionType)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if SystemFunctionInfoCenter then
    local SystemObserverHandle = SystemFunctionInfoCenter:FindObserverHandle(SubFunctionType)
    return SystemObserverHandle
  end
  return nil
end

function SM_Common_SystemFunctionController:RequestSystemObserverHandle(SubFunctionType)
  _SP.Logger.LogWithGFrameNumber("SM_Common_SystemFunctionController:RequestSystemObserverHandle SubFunctionType:%s", SubFunctionType)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if SystemFunctionInfoCenter then
    local SystemObserverHandle = SystemFunctionInfoCenter:FindOrCreateObserverHandle(SubFunctionType)
    return SystemObserverHandle
  end
  return nil
end

function SM_Common_SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType, Source)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:IsSystemFunctionUnlock SystemFunctionInfoCenter is nil")
    return false
  end
  return SystemFunctionInfoCenter:IsSystemFunctionUnlock(SystemFunctionType, Source)
end

function SM_Common_SystemFunctionController:GetSystemFunctionLockSources(SystemFunctionType, OutLockSources)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:GetSystemFunctionLockSources SystemFunctionInfoCenter is nil")
    return OutLockSources
  end
  return SystemFunctionInfoCenter:GetSystemFunctionLockSources(SystemFunctionType, OutLockSources)
end

function SM_Common_SystemFunctionController:GetSystemFunctionUnlockSources(SystemFunctionType, OutUnlockSources)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:GetSystemFunctionUnlockSources SystemFunctionInfoCenter is nil")
    return OutUnlockSources
  end
  return SystemFunctionInfoCenter:GetSystemFunctionUnlockSources(SystemFunctionType, OutUnlockSources)
end

function SM_Common_SystemFunctionController:SetSystemFunctionUnlockState(SystemFunctionType, UnlockState, Source)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:SetSystemFunctionUnlockState SystemFunctionInfoCenter is nil")
    return false
  end
  return SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, UnlockState, Source)
end

function SM_Common_SystemFunctionController:SetSystemFunctionEnable(SystemFunctionType, SystemFunctionEnableReason, ParamsTbl)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:SetSystemFunctionEnable SystemFunctionInfoCenter is nil")
    return
  end
  SystemFunctionInfoCenter:SetSystemFunctionEnable(SystemFunctionType, SystemFunctionEnableReason, ParamsTbl)
end

function SM_Common_SystemFunctionController:StopSystemFunctionEnable(SystemFunctionType, SystemFunctionEnableReason)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:StopSystemFunctionEnable SystemFunctionInfoCenter is nil")
    return
  end
  SystemFunctionInfoCenter:StopSystemFunctionEnable(SystemFunctionType, SystemFunctionEnableReason)
end

function SM_Common_SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, SystemFunctionDisableReason, ParamsTbl)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:SetSystemFunctionDisable SystemFunctionInfoCenter is nil")
    return
  end
  SystemFunctionInfoCenter:SetSystemFunctionDisable(SystemFunctionType, SystemFunctionDisableReason, ParamsTbl)
end

function SM_Common_SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, SystemFunctionDisableReason)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:StopSystemFunctionDisable SystemFunctionInfoCenter is nil")
    return
  end
  SystemFunctionInfoCenter:StopSystemFunctionDisable(SystemFunctionType, SystemFunctionDisableReason)
end

function SM_Common_SystemFunctionController:IsSystemFunctionDisableByReason(SystemFunctionType, SystemFunctionDisableReason)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:IsSystemFunctionDisableByReason SystemFunctionInfoCenter is nil")
    return
  end
  return SystemFunctionInfoCenter:IsSystemFunctionDisableByReason(SystemFunctionType, SystemFunctionDisableReason)
end

function SM_Common_SystemFunctionController:GetCharacterSwitchInRules(characterID)
  local rules = _SP.SystemFunctionController.Config.CharacterSwitchInRules
  return rules and rules[characterID] or nil
end

function SM_Common_SystemFunctionController:GetSystemFunctionDisableInfoByReason(DisableSource)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:GetSystemFunctionDisableInfoByReason SystemFunctionInfoCenter is nil")
    return nil, nil
  end
  return SystemFunctionInfoCenter:GetDisableInfoByReason(DisableSource)
end

function SM_Common_SystemFunctionController:GetSystemFunctionDisableInfo(SystemFunctionType)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:GetDisableInfoMap SystemFunctionInfoCenter is nil")
    return
  end
  return SystemFunctionInfoCenter:GetDisableInfoMap(SystemFunctionType)
end

function SM_Common_SystemFunctionController:CheckAndApplyEnableStateChanged(SystemFunctionType)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:CheckAndApplyEnableStateChanged SystemFunctionInfoCenter is nil")
    return
  end
  SystemFunctionInfoCenter:CheckAndApplyEnableStateChanged(SystemFunctionType)
end

function SM_Common_SystemFunctionController:CheckTargetSystemFunctionValid(SystemFunctionType)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:CheckTargetSystemFunctionValid SystemFunctionInfoCenter is nil")
    return false
  end
  return SystemFunctionInfoCenter:CheckSystemFunctionValid(SystemFunctionType)
end

function SM_Common_SystemFunctionController:CheckTargetSystemFunctionEnable(SystemFunctionType)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:CheckTargetSystemFunctionEnable SystemFunctionInfoCenter is nil")
    return false
  end
  return SystemFunctionInfoCenter:CheckSystemFunctionEnable(SystemFunctionType)
end

function SM_Common_SystemFunctionController:CheckTargetSystemFunctionActive(SystemFunctionType)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:CheckTargetSystemFunctionActive SystemFunctionInfoCenter is nil")
    return false
  end
  return SystemFunctionInfoCenter:GetSystemFunctionActive(SystemFunctionType)
end

function SM_Common_SystemFunctionController:GetSystemFunctionActiveParams(FunctionType, OutActiveParams)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("SM_Common_SystemFunctionController:CheckTargetSystemFunctionActive SystemFunctionInfoCenter is nil")
    return OutActiveParams or {}
  end
  return SystemFunctionInfoCenter:GetSystemFunctionActiveParams(FunctionType, OutActiveParams)
end

function SM_Common_SystemFunctionController:RegisterOnSystemFunctionUnlock(LuaObj, Callback, ...)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  return nil ~= SystemFunctionInfoCenter and SystemFunctionInfoCenter:RegisterOnSystemFunctionUnlock(LuaObj, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterOnSystemFunctionUnlock(BindID)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if nil ~= SystemFunctionInfoCenter then
    SystemFunctionInfoCenter:UnRegisterOnSystemFunctionUnlock(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterOnSystemFunctionEnable(LuaObj, Callback, ...)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  return nil ~= SystemFunctionInfoCenter and SystemFunctionInfoCenter:RegisterOnSystemFunctionEnable(LuaObj, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterOnSystemFunctionEnable(BindID)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if nil ~= SystemFunctionInfoCenter then
    SystemFunctionInfoCenter:UnRegisterOnSystemFunctionEnable(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterOnSystemFunctionActive(LuaObj, Callback, ...)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  return nil ~= SystemFunctionInfoCenter and SystemFunctionInfoCenter:RegisterOnSystemFunctionActive(LuaObj, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterOnSystemFunctionActive(BindID)
  local SystemFunctionInfoCenter = self:GetSubModuleSystem("SystemFunctionInfoCenter")
  if nil ~= SystemFunctionInfoCenter then
    SystemFunctionInfoCenter:UnRegisterOnSystemFunctionActive(BindID)
  end
end

function SM_Common_SystemFunctionController:BuildSwitchContext(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, OverrideConfig)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:BuildSwitchContext: SystemFunctionSwitchController is nil")
    return nil
  end
  return SystemFunctionSwitchController:BuildSwitchContext(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, OverrideConfig)
end

function SM_Common_SystemFunctionController:SwitchContext(Context_To)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:SwitchContext: SystemFunctionSwitchController is nil")
    return nil
  end
  return SystemFunctionSwitchController:SwitchContext(Context_To)
end

function SM_Common_SystemFunctionController:SwitchGroup(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:SwitchGroup: SystemFunctionSwitchController is nil")
    return nil
  end
  return SystemFunctionSwitchController:SwitchGroup(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
end

function SM_Common_SystemFunctionController:SwitchGroupByUserOperation(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  return self:SwitchGroup(SystemFunctionGroup, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, ActiveParams, ActiveReason, OverrideConfig)
end

function SM_Common_SystemFunctionController:SwitchGroupBySystemLogic(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  return self:SwitchGroup(SystemFunctionGroup, _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, ActiveParams, ActiveReason, OverrideConfig)
end

function SM_Common_SystemFunctionController:SwitchBackgroundGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  return self:SwitchGroup(SystemFunctionGroup, SwitchReason, SystemParams, SystemReason, {IsCritical = IsCritical})
end

function SM_Common_SystemFunctionController:SwitchMutexGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  return self:SwitchGroup(SystemFunctionGroup, SwitchReason, SystemParams, SystemReason, {IsCritical = IsCritical})
end

function SM_Common_SystemFunctionController:SwitchDependentGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomDependentGroups, CustomPriority)
  return self:SwitchGroup(SystemFunctionGroup, SwitchReason, SystemParams, SystemReason, {IsCritical = IsCritical, DependentGroups = CustomDependentGroups})
end

function SM_Common_SystemFunctionController:SwitchFloatingGroup(SystemFunctionGroup, SystemReason, SystemParams, IsCritical)
  return self:SwitchGroupBySystemLogic(SystemFunctionGroup, SystemParams, SystemReason, {IsCritical = IsCritical})
end

function SM_Common_SystemFunctionController:SwitchGroupImmediately(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:SwitchGroupImmediately: SystemFunctionSwitchController is nil")
    return false, nil
  end
  local IsSuccess, SwitcherHandle = SystemFunctionSwitchController:SwitchGroupImmediately(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  return IsSuccess, SwitcherHandle
end

function SM_Common_SystemFunctionController:ExitToBackground(DeActiveReason, DeActiveParams)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:ExitToBackground: SystemFunctionSwitchController is nil")
    return
  end
  SystemFunctionSwitchController:ExitToBackground(DeActiveReason, DeActiveParams)
end

function SM_Common_SystemFunctionController:ExitAllSystemFunctionGroup(Context_From, DeActiveReason, DeActiveParams, IncludeCriticalGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:ExitAllSystemFunctionGroup: SystemFunctionSwitchController is nil")
    return
  end
  SystemFunctionSwitchController:ExitAllSystemFunctionGroup(Context_From, DeActiveReason, DeActiveParams, IncludeCriticalGroup)
end

function SM_Common_SystemFunctionController:SwitchGroupByUserOperationImmediately(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  local IsSuccess, SwitcherHandle = self:SwitchGroupImmediately(SystemFunctionGroup, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, ActiveParams, ActiveReason, OverrideConfig)
  return IsSuccess, SwitcherHandle
end

function SM_Common_SystemFunctionController:SwitchGroupBySystemLogicImmediately(SystemFunctionGroup, ActiveParams, ActiveReason, OverrideConfig)
  local IsSuccess, SwitcherHandle = self:SwitchGroupImmediately(SystemFunctionGroup, _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, ActiveParams, ActiveReason, OverrideConfig)
  return IsSuccess, SwitcherHandle
end

function SM_Common_SystemFunctionController:GetGroupState(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:GetGroupState: SystemFunctionSwitchController is nil")
    return _SP.SystemFunctionController.Config.SwitchState.None
  end
  return SystemFunctionSwitchController:GetGroupState(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsGroupValid(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupValid: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsSystemFunctionGroupValid(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsGroupSwitching(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupSwitching: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsSwitching(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:GetAnotherSwitchingGroup(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:GetAnotherSwitchingGroup: SystemFunctionSwitchController is nil")
    return nil, nil
  end
  local AnotherSystemFunctionGroup, AnotherSystemFunctionGroupState = SystemFunctionSwitchController:GetAnotherSwitchingGroup(SystemFunctionGroup)
  return AnotherSystemFunctionGroup, AnotherSystemFunctionGroupState
end

function SM_Common_SystemFunctionController:IsGroupActivating(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupSwitching: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsActiveGroup(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsMutexOrBackgroundSwitching()
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsMutexOrBackgroundSwitching: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsMutexOrBackgroundSwitching()
end

function SM_Common_SystemFunctionController:IsActiveGroup(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsActiveGroup: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsActiveGroup(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsGroupPendingKill(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupPendingKill: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsPendingKill(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsGroupFirstActivating(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupFirstActivating: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsFirstActivating(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsGroupJumpingBack(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupJumpingBack: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsJumpingBack(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsGroupJumpingOut(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupJumpingOut: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsJumpingOut(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:IsGroupLastDeActivating(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsGroupLastDeActivating: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:IsLastDeActivating(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:GetSwitchingSwitcherHandle(SystemFunctionType)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:GetSwitchingSwitcherHandle: SystemFunctionSwitchController is nil")
    return nil
  end
  return SystemFunctionSwitchController:GetSwitchingSwitcherHandle(SystemFunctionType)
end

function SM_Common_SystemFunctionController:GetActiveSwitcherHandle(SystemFunctionType)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:GetActiveSwitcherHandle: SystemFunctionSwitchController is nil")
    return nil
  end
  return SystemFunctionSwitchController:GetActiveSwitcherHandle(SystemFunctionType)
end

function SM_Common_SystemFunctionController:GetSystemFunctionGroupCategory(SystemFunctionGroup)
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  return nil ~= GroupConfig and GroupConfig.Category or nil
end

function SM_Common_SystemFunctionController:GetCurrentGroups(OutSystemGroups)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:GetCurrentGroups: SystemFunctionSwitchController is nil")
    return nil
  end
  return SystemFunctionSwitchController:GetCurrentGroups(OutSystemGroups)
end

function SM_Common_SystemFunctionController:GetCurrentGroupsByCategory(Categories, OutMatchList, OutMismatchList)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:GetCurrentGroupsByCategory: SystemFunctionSwitchController is nil")
    return {}, {}
  end
  local match_list, mismatch_list = SystemFunctionSwitchController:GetCurrentGroupsByCategory(Categories, OutMatchList, OutMismatchList)
  return match_list, mismatch_list
end

function SM_Common_SystemFunctionController:RegisterSystemParamCheckFunction(SystemFunctionType, LuaObject, Function)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSystemParamCheckFunction(SystemFunctionType, LuaObject, Function)
end

function SM_Common_SystemFunctionController:UnRegisterSystemParamCheckFunction(SystemFunctionType)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:UnRegisterSystemParamCheckFunction(SystemFunctionType)
end

function SM_Common_SystemFunctionController:IsSystemParamValid(SystemFunctionType, Params, SwitchSource)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:IsSystemParamValid: SystemFunctionSwitchController is nil")
    return false, nil
  end
  local result, message, CannotSwitchSystemType = SystemFunctionSwitchController:IsSystemParamValid(SystemFunctionType, Params, SwitchSource)
  return result, message, CannotSwitchSystemType
end

function SM_Common_SystemFunctionController:GetTrackActionID(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:GetTrackActionID: SystemFunctionSwitchController is nil")
    return nil
  end
  return SystemFunctionSwitchController:GetTrackActionID(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:SetTrackActiveParams(SystemFunctionGroup, TrackActiveParams)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:SetTrackActiveParams: SystemFunctionSwitchController is nil")
    return
  end
  SystemFunctionSwitchController:SetTrackActiveParams(SystemFunctionGroup, TrackActiveParams)
end

function SM_Common_SystemFunctionController:AppendTrackActiveParams(SystemFunctionGroup, key, value)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:AppendTrackActiveParams: SystemFunctionSwitchController is nil")
    return
  end
  SystemFunctionSwitchController:AppendTrackActiveParams(SystemFunctionGroup, key, value)
end

function SM_Common_SystemFunctionController:SetTrackDeActiveParams(SystemFunctionGroup, TrackDeActiveParams)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:SetTrackDeActiveParams: SystemFunctionSwitchController is nil")
    return
  end
  SystemFunctionSwitchController:SetTrackDeActiveParams(SystemFunctionGroup, TrackDeActiveParams)
end

function SM_Common_SystemFunctionController:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:AppendTrackDeActiveParams: SystemFunctionSwitchController is nil")
    return
  end
  SystemFunctionSwitchController:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
end

function SM_Common_SystemFunctionController:RegisterSwitchStartDelegate(LuaObject, Callback, ...)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSwitchStartDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterSwitchStartDelegate(BindID)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    SystemFunctionSwitchController:UnRegisterSwitchStartDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterSwitchBeforeStepDelegate(LuaObject, Callback, ...)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSwitchBeforeStepDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterSwitchBeforeStepDelegate(BindID)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    SystemFunctionSwitchController:UnRegisterSwitchBeforeStepDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterSwitchAfterStepDelegate(LuaObject, Callback, ...)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSwitchAfterStepDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterSwitchAfterStepDelegate(BindID)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    SystemFunctionSwitchController:UnRegisterSwitchAfterStepDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterSwitchFinishDelegate(LuaObject, Callback, ...)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSwitchFinishDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterSwitchFinishDelegate(BindID)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    SystemFunctionSwitchController:UnRegisterSwitchFinishDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterSwitchFailedDelegate(LuaObject, Callback, ...)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSwitchFailedDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterSwitchFailedDelegate(BindID)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    SystemFunctionSwitchController:UnRegisterSwitchFailedDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterSwitchWastedDelegate(LuaObject, Callback, ...)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSwitchWastedDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterSwitchWastedDelegate(BindID)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    SystemFunctionSwitchController:UnRegisterSwitchWastedDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:GetSystemJumpConfig(JumpID)
  local JumpConfig, TypeConfig, ConstSystemFunctionGroupConfig
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil ~= SystemFunctionJump then
    JumpConfig, TypeConfig, ConstSystemFunctionGroupConfig = SystemFunctionJump:GetSystemJumpConfig(JumpID)
  end
  return JumpConfig, TypeConfig, ConstSystemFunctionGroupConfig
end

function SM_Common_SystemFunctionController:GetSystemJumpDesc(JumpID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:GetSystemJumpDesc(JumpID) or ""
end

function SM_Common_SystemFunctionController:IsSystemJumpValid(JumpID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:IsSystemJumpValid(JumpID)
end

function SM_Common_SystemFunctionController:IsSystemJumpUnlock(JumpID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:IsSystemJumpUnlock(JumpID)
end

function SM_Common_SystemFunctionController:IsSystemJumpEnable(JumpID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:IsSystemJumpEnable(JumpID)
end

function SM_Common_SystemFunctionController:IsSystemJumpParamValid(JumpID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil == SystemFunctionJump then
    return false, nil
  end
  local result, message = SystemFunctionJump:IsSystemJumpParamValid(JumpID)
  return result, message
end

function SM_Common_SystemFunctionController:CanExecuteSystemJump(JumpID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil ~= SystemFunctionJump then
    local CanExecute, ActiveLimitMessage, CannotExecuteSystemType = SystemFunctionJump:CanExecuteSystemJump(JumpID)
    return CanExecute, ActiveLimitMessage, CannotExecuteSystemType
  else
    return false, nil, nil
  end
end

function SM_Common_SystemFunctionController:ExecuteSystemJump(JumpID, SwitchReason, OverrideConfig)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:ExecuteSystemJump(JumpID, SwitchReason, OverrideConfig) or nil
end

function SM_Common_SystemFunctionController:ClearAllGroup(IncludeCriticalGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:ClearAllGroup: SystemFunctionSwitchController is nil")
    return
  end
  SystemFunctionSwitchController:ClearAllGroup(IncludeCriticalGroup)
end

function SM_Common_SystemFunctionController:RegisterJumpStartDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:RegisterJumpStartDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterJumpStartDelegate(JumpID, BindID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil ~= SystemFunctionJump then
    SystemFunctionJump:UnRegisterJumpStartDelegate(JumpID, BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterJumpBeforeStepDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:RegisterJumpBeforeStepDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterJumpBeforeStepDelegate(JumpID, BindID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil ~= SystemFunctionJump then
    SystemFunctionJump:UnRegisterJumpBeforeStepDelegate(JumpID, BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterJumpAfterStepDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:RegisterJumpAfterStepDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterJumpAfterStepDelegate(JumpID, BindID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil ~= SystemFunctionJump then
    SystemFunctionJump:UnRegisterJumpAfterStepDelegate(JumpID, BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterJumpFinishDelegate(JumpID, LuaObject, Callback, ...)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:RegisterJumpFinishDelegate(JumpID, LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterJumpFinishDelegate(JumpID, BindID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil ~= SystemFunctionJump then
    SystemFunctionJump:UnRegisterJumpFinishDelegate(JumpID, BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterJumpFailedDelegate(LuaObject, Callback, ...)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  return nil ~= SystemFunctionJump and SystemFunctionJump:RegisterJumpFailedDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterJumpFailedDelegate(BindID)
  local SystemFunctionJump = self:GetSubModuleSystem("SystemFunctionJump")
  if nil ~= SystemFunctionJump then
    SystemFunctionJump:UnRegisterJumpFailedDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:RegisterSwitchCheckFailedDelegate(LuaObject, Callback, ...)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  return nil ~= SystemFunctionSwitchController and SystemFunctionSwitchController:RegisterSwitchCheckFailedDelegate(LuaObject, Callback, ...) or -1
end

function SM_Common_SystemFunctionController:UnRegisterSwitchCheckFailedDelegate(BindID)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    SystemFunctionSwitchController:UnRegisterSwitchCheckFailedDelegate(BindID)
  end
end

function SM_Common_SystemFunctionController:HasMutexGroupCanAttach(SystemFunctionGroup)
  local SystemFunctionSwitchController = self:GetSubModuleSystem("SystemFunctionSwitchController")
  if not SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:BuildSwitchContext: SystemFunctionSwitchController is nil")
    return false
  end
  return SystemFunctionSwitchController:HasMutexGroupCanAttach(SystemFunctionGroup)
end

function SM_Common_SystemFunctionController:ApplyAllFunctionStateChange()
  local FunctionStateChanger = self:GetSubModuleSystem("FunctionStateChanger")
  if not FunctionStateChanger then
    _SP.Logger.LogWarn("[SystemFunctionController] SM_Common_SystemFunctionController:ApplyAllFunctionStateChange: FunctionStateChanger is nil")
    return
  end
  FunctionStateChanger:ApplyAllFunctionStateChange()
end

return SM_Common_SystemFunctionController
