local lt_SSO_PSCrossPlayRestrictedMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_PSCrossPlayRestrictedMonitor:OnConstruct_Derived()
  local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
  if not Socialization then
    _SP.Logger.Log("[SystemStateObserver] lt_SSO_PSCrossPlayRestrictedMonitor: Socialization not found")
    return
  end
  self.CrossPlayRestrictedChangedHandle = Socialization:RegisterOnPSCrossPlayRestrictedChangedDelegate(self, self._OnPSCrossPlayRestrictedChanged)
end

function lt_SSO_PSCrossPlayRestrictedMonitor:_OnPSCrossPlayRestrictedChanged(bRestricted)
  self:OnStateChanged(bRestricted)
end

function lt_SSO_PSCrossPlayRestrictedMonitor:OnUnInitialize_Derived()
  if self.CrossPlayRestrictedChangedHandle then
    local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
    if Socialization then
      Socialization:UnRegisterOnPSCrossPlayRestrictedChangedDelegate(self.CrossPlayRestrictedChangedHandle)
    end
    self.CrossPlayRestrictedChangedHandle = nil
  end
end

function lt_SSO_PSCrossPlayRestrictedMonitor:GetName()
  return "PSCrossPlayRestricted"
end

return _SP.LuaClass(lt_SSO_PSCrossPlayRestrictedMonitor)
