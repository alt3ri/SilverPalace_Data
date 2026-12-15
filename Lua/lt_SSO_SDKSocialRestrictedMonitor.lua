local lt_SSO_SDKSocialRestrictedMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_SDKSocialRestrictedMonitor:OnConstruct_Derived()
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  if nil == UserEligibilitySystem then
    _SP.Logger.LogError("[SystemStateObserver] lt_SSO_SDKSocialRestrictedMonitor: UserEligibilitySystem not found")
    return
  end
  self.SDKSocialRestrictedChangedHandle = UserEligibilitySystem:RegisterOnSocialEligibilityChangedDelegate(self, self._OnSocialEligibilityChanged)
  self:_RefreshState()
end

function lt_SSO_SDKSocialRestrictedMonitor:_OnSocialEligibilityChanged(bRestricted)
  _SP.Logger.LogFormat("[SystemStateObserver] lt_SSO_SDKSocialRestrictedMonitor: upstream changed, bRestricted=%s", tostring(bRestricted))
  self:OnStateChanged(true == bRestricted)
end

function lt_SSO_SDKSocialRestrictedMonitor:_RefreshState()
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  if nil == UserEligibilitySystem then
    _SP.Logger.LogError("[SystemStateObserver] lt_SSO_SDKSocialRestrictedMonitor: UserEligibilitySystem not found when refreshing state")
    return
  end
  self:OnStateChanged(UserEligibilitySystem:IsSocialRestricted() == true)
end

function lt_SSO_SDKSocialRestrictedMonitor:OnUnInitialize_Derived()
  if self.SDKSocialRestrictedChangedHandle then
    local UserEligibilitySystem = _SP.UserEligibilitySystem
    if UserEligibilitySystem then
      UserEligibilitySystem:UnRegisterOnSocialEligibilityChangedDelegate(self.SDKSocialRestrictedChangedHandle)
    else
      _SP.Logger.LogWarn("[SystemStateObserver] lt_SSO_SDKSocialRestrictedMonitor: UserEligibilitySystem not found when unregistering")
    end
    self.SDKSocialRestrictedChangedHandle = nil
  end
end

function lt_SSO_SDKSocialRestrictedMonitor:GetName()
  return "SDKSocialRestricted"
end

return _SP.LuaClass(lt_SSO_SDKSocialRestrictedMonitor)
