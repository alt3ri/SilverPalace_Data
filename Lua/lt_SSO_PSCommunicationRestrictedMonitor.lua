local lt_SSO_PSCommunicationRestrictedMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_PSCommunicationRestrictedMonitor:OnConstruct_Derived()
  local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
  if not Socialization then
    _SP.Logger.Log("[SystemStateObserver] lt_SSO_PSCommunicationRestrictedMonitor: Socialization not found")
    return
  end
  self.CommunicationRestrictedChangedHandle = Socialization:RegisterOnPSCommunicationRestrictedChangedDelegate(self, self._OnPSCommunicationRestrictedChanged)
end

function lt_SSO_PSCommunicationRestrictedMonitor:_OnPSCommunicationRestrictedChanged(bRestricted)
  self:OnStateChanged(bRestricted)
end

function lt_SSO_PSCommunicationRestrictedMonitor:OnUnInitialize_Derived()
  if self.CommunicationRestrictedChangedHandle then
    local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
    if Socialization then
      Socialization:UnRegisterOnPSCommunicationRestrictedChangedDelegate(self.CommunicationRestrictedChangedHandle)
    end
    self.CommunicationRestrictedChangedHandle = nil
  end
end

function lt_SSO_PSCommunicationRestrictedMonitor:GetName()
  return "PSCommunicationRestricted"
end

return _SP.LuaClass(lt_SSO_PSCommunicationRestrictedMonitor)
