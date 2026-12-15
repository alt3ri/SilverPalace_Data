local lt_SystemFunctionSubModuleGroupSwitcherHandle_Base = {}

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:Initialize_Base()
  self.Delegate_OnStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnBeforeStep = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnAfterStep = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnWasted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitcherParams = {}
  self:Initialize()
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:Initialize()
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSwitchStart(SystemFunctionGroup_From, SystemFunctionGroup_To)
  self.Delegate_OnStart:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSwitchBeforeStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
  self.Delegate_OnBeforeStep:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSwitchAfterStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
  self.Delegate_OnAfterStep:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  self.Delegate_OnFinish:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSwitchWasted()
  self.Delegate_OnWasted:Broadcast(self.Context)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsSwitching()
  return _SP.SystemFunctionController:IsGroupSwitching(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:GetAnotherSwitchingGroup()
  local AnotherSystemFunctionGroup, AnotherSystemFunctionGroupState = _SP.SystemFunctionController:GetAnotherSwitchingGroup(self.Context.SystemFunctionGroup)
  return AnotherSystemFunctionGroup, AnotherSystemFunctionGroupState
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsActivating()
  return _SP.SystemFunctionController:IsGroupActivating(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsFirstActivating()
  return _SP.SystemFunctionController:IsGroupFirstActivating(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsJumpingBack()
  return _SP.SystemFunctionController:IsGroupJumpingBack(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsDeActivating()
  return _SP.SystemFunctionController:IsGroupDeActivating(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsLastDeActivating()
  return _SP.SystemFunctionController:IsGroupLastDeActivating(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsJumpingOut()
  return _SP.SystemFunctionController:IsGroupJumpingOut(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsActive()
  return _SP.SystemFunctionController:IsGroupActive(self.Context.SystemFunctionGroup)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:RegisterSwitchStart(LuaObject, CallBack, ...)
  return self.Delegate_OnStart:Register(LuaObject, CallBack, ...)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:UnRegisterSwitchStart(BindID)
  self.Delegate_OnStart:UnRegister(BindID)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:RegisterSwitchBeforeStep(LuaObject, CallBack, ...)
  return self.Delegate_OnBeforeStep:Register(LuaObject, CallBack, ...)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:UnRegisterSwitchBeforeStep(BindID)
  self.Delegate_OnBeforeStep:UnRegister(BindID)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:RegisterSwitchAfterStep(LuaObject, CallBack, ...)
  return self.Delegate_OnAfterStep:Register(LuaObject, CallBack, ...)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:UnRegisterSwitchAfterStep(BindID)
  self.Delegate_OnAfterStep:UnRegister(BindID)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:RegisterSwitchFinish(LuaObject, CallBack, ...)
  return self.Delegate_OnFinish:Register(LuaObject, CallBack, ...)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:UnRegisterSwitchFinish(BindID)
  self.Delegate_OnFinish:UnRegister(BindID)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:RegisterSwitchWasted(LuaObject, CallBack, ...)
  return self.Delegate_OnWasted:Register(LuaObject, CallBack, ...)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:UnRegisterSwitchWasted(BindID)
  self.Delegate_OnWasted:UnRegister(BindID)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:IsSwitcherParamsValuable()
  return self:IsJumpingOut() and not self.Context:Irreversible()
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:SetSwitcherParams(SystemFunctionType, Params)
  self.SwitcherParams[SystemFunctionType] = Params
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:GetSystemParams(SystemFunctionType, OutSystemParams)
  return self.Context:GetSystemParams(SystemFunctionType, OutSystemParams)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:GetSystemParamsBySubModuleName(SubModuleName, OutSystemParams)
  return self.Context:GetSystemParamsBySubModuleName(SubModuleName, OutSystemParams)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:GetJumpInputAction()
  if self.Context == nil then
    return nil
  end
  return self.Context:GetJumpInputAction()
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:SetSystemFunctionActive(SystemFunctionTypeList, Params)
  local SystemFunctionController = _SP.SystemFunctionController:GetModule()
  if nil == SystemFunctionController then
    return
  end
  local SystemFunctionSwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:SetSystemFunctionActive: SystemFunctionSwitchController not found !")
    return
  end
  if nil ~= Params then
    for _, SystemFunctionType in pairs(SystemFunctionTypeList) do
      self.SwitcherParams[SystemFunctionType] = Params
    end
  end
  SystemFunctionSwitchController:SetSystemFunctionActive(self.Context, SystemFunctionTypeList)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:GetTrackActionID()
  return self.Context:GetTrackActionID()
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:SetTrackActiveParams(track_active_params)
  _SP.SystemFunctionController:SetTrackActiveParams(self.Context.SystemFunctionGroup, track_active_params)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:AppendTrackActiveParams(SystemFunctionGroup, key, value)
  _SP.SystemFunctionController:AppendTrackActiveParams(SystemFunctionGroup, key, value)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:SetTrackDeActiveParams(track_deactive_params)
  _SP.SystemFunctionController:SetTrackDeActiveParams(self.Context.SystemFunctionGroup, track_deactive_params)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
  _SP.SystemFunctionController:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSystemExit(DeActiveReason, DeActiveParams)
  _SP.UIManager:MarkGamepadBCloseRequest("SystemExit:" .. tostring(DeActiveReason))
  local SystemFunctionController = _SP.SystemFunctionController:GetModule()
  if nil == SystemFunctionController then
    return false
  end
  local SystemFunctionSwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSystemExit: SystemFunctionSwitchController not found !")
    return false
  end
  return SystemFunctionSwitchController:ExitSystemFunctionGroup(self.Context, DeActiveReason, DeActiveParams)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSystemExitToHUD(DeActiveReason, DeActiveParams)
  if self.Context == nil or self.Context:IsBackground() or self.Context:IsFloating() then
    _SP.Logger.LogError("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSystemExitToHUD: Only mutex or dependent system group can call OnSystemExitToHUD !")
    return
  end
  _SP.UIManager:MarkGamepadBCloseRequest("SystemExitToHUD:" .. tostring(DeActiveReason))
  local SystemFunctionController = _SP.SystemFunctionController:GetModule()
  if nil == SystemFunctionController then
    return
  end
  local SystemFunctionSwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSystemExitToHUD: SystemFunctionSwitchController not found !")
    return
  end
  SystemFunctionSwitchController:ExitToBackground(DeActiveReason, DeActiveParams)
end

function lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSystemExitToCriticalGroup(DeActiveReason, DeActiveParams)
  _SP.UIManager:MarkGamepadBCloseRequest("SystemExitToCritical:" .. tostring(DeActiveReason))
  local SystemFunctionController = _SP.SystemFunctionController:GetModule()
  if nil == SystemFunctionController then
    return
  end
  local SystemFunctionSwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcherHandle_Base:OnSystemExitToCriticalGroup: SystemFunctionSwitchController not found !")
    return
  end
  SystemFunctionSwitchController:ExitAllSystemFunctionGroup(self.Context, DeActiveReason, DeActiveParams)
end

return lt_SystemFunctionSubModuleGroupSwitcherHandle_Base
