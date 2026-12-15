local lt_SSO_OnPublicTransitMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_OnPublicTransitMonitor:OnConstruct_Derived()
  self.PublicTransitModule = self.ParentSubModule:GetOtherSubModule("PublicTransit")
  self.PlayerTransitStateChangedBindID = nil
  if self.PublicTransitModule == nil then
    return
  end
  self.PlayerTransitStateChangedBindID = self.PublicTransitModule:RegisterOnPlayerTransitStateChangeEvent(self, self._OnPlayerTransitStateChanged)
  if self.PlayerTransitStateChangedBindID == nil then
    _SP.Logger.LogError("[SystemStateObserver] lt_SSO_OnPublicTransitMonitor: RegisterOnPlayerTransitStateChangeEvent failed")
  end
  self:OnStateChanged(self.PublicTransitModule:CheckPlayerInTransit() == true)
end

function lt_SSO_OnPublicTransitMonitor:_OnPlayerTransitStateChanged(_, bEntered)
  self:OnStateChanged(true == bEntered)
end

function lt_SSO_OnPublicTransitMonitor:OnUnInitialize_Derived()
  if self.PublicTransitModule and self.PlayerTransitStateChangedBindID then
    self.PublicTransitModule:UnRegisterOnPlayerTransitStateChangeEvent(self.PlayerTransitStateChangedBindID)
  end
  self.PlayerTransitStateChangedBindID = nil
  self.PublicTransitModule = nil
end

function lt_SSO_OnPublicTransitMonitor:GetName()
  return "OnPublicTransit"
end

return _SP.LuaClass(lt_SSO_OnPublicTransitMonitor)
