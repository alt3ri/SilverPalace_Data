local lt_SSO_InteractiveStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_InteractiveStateMonitor:OnConstruct_Derived()
  local FunctionalNPC = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionalNPC then
    _SP.Logger.Log("[SystemStateObserver] lt_SSO_InteractiveStateMonitor: FunctionalNPCModule not found")
    return
  end
  self.InteractiveStateChangeHandle = FunctionalNPC:RegisterInteractiveStateChange(self, self._OnInteractiveStateChange)
end

function lt_SSO_InteractiveStateMonitor:_OnInteractiveStateChange(bIsEnter)
  _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] %s InteractiveState changed: %s", self:GetName(), tostring(bIsEnter))
  self:OnStateChanged(bIsEnter)
end

function lt_SSO_InteractiveStateMonitor:OnUnInitialize_Derived()
  if self.InteractiveStateChangeHandle then
    local FunctionalNPC = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
    if FunctionalNPC then
      FunctionalNPC:UnregisterInteractiveStateChange(self.InteractiveStateChangeHandle)
    end
    self.InteractiveStateChangeHandle = nil
  end
end

function lt_SSO_InteractiveStateMonitor:GetName()
  return "InteractiveState"
end

return _SP.LuaClass(lt_SSO_InteractiveStateMonitor)
