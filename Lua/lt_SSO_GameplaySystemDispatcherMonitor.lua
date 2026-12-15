local lt_SSO_GameplaySystemDispatcherMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")
local GameplaySystemDispatcherGroup = "GameplaySystemDispatcher"
local InvalidBindID = -1

function lt_SSO_GameplaySystemDispatcherMonitor:OnConstruct_Derived()
  local SystemFunctionController = _SP.SystemFunctionController
  if not SystemFunctionController then
    _SP.Logger.LogError("[SystemStateObserver] lt_SSO_GameplaySystemDispatcherMonitor: SystemFunctionController is nil")
    return
  end
  self._SwitchFinishBindID = SystemFunctionController:RegisterSwitchFinishDelegate(self, self._OnSystemGroupSwitchFinished)
  if not self._SwitchFinishBindID or self._SwitchFinishBindID == InvalidBindID then
    _SP.Logger.LogError("[SystemStateObserver] lt_SSO_GameplaySystemDispatcherMonitor: RegisterSwitchFinishDelegate failed")
    self._SwitchFinishBindID = nil
  end
  self:_RefreshState()
end

function lt_SSO_GameplaySystemDispatcherMonitor:_RefreshState()
  local SystemFunctionController = _SP.SystemFunctionController
  if not SystemFunctionController then
    return
  end
  self:OnStateChanged(SystemFunctionController:IsActiveGroup(GameplaySystemDispatcherGroup))
end

function lt_SSO_GameplaySystemDispatcherMonitor:_OnSystemGroupSwitchFinished()
  self:_RefreshState()
end

function lt_SSO_GameplaySystemDispatcherMonitor:OnUnInitialize_Derived()
  if not self._SwitchFinishBindID then
    return
  end
  local SystemFunctionController = _SP.SystemFunctionController
  if SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchFinishDelegate(self._SwitchFinishBindID)
  else
    _SP.Logger.LogWarn("[SystemStateObserver] lt_SSO_GameplaySystemDispatcherMonitor: SystemFunctionController is nil when unregistering")
  end
  self._SwitchFinishBindID = nil
end

function lt_SSO_GameplaySystemDispatcherMonitor:GetName()
  return GameplaySystemDispatcherGroup
end

return _SP.LuaClass(lt_SSO_GameplaySystemDispatcherMonitor)
