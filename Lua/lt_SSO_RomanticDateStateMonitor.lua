local lt_SSO_RomanticDateStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_RomanticDateStateMonitor:OnConstruct_Derived()
  self.RomanticDateModule = self.ParentSubModule:GetOtherSubModule("RomanticDate")
end

function lt_SSO_RomanticDateStateMonitor:TryBindEvents()
  self.RomanticDateModule = self.ParentSubModule:GetOtherSubModule("RomanticDate")
  local Module = self.RomanticDateModule
  if not Module then
    return false, self.Observer:IsSubModuleConfigured("RomanticDate")
  end
  local System = Module:GetSubModuleSystem("RomanticDateSystem")
  if not System or not System.RomanticDateFlowStateChangedDelegate then
    return false, true
  end
  if not self:IsValidBinding(self.FlowStateHandle) then
    self.FlowStateHandle = Module:RegisterRomanticDateFlowStateChanged(self, self.OnObservedStateChanged)
  end
  return self:IsValidBinding(self.FlowStateHandle), true
end

function lt_SSO_RomanticDateStateMonitor:RefreshState(CharacterInfoFacade)
  self:OnCoreTick_Derived(0, CharacterInfoFacade)
  return self.RomanticDateModule ~= nil
end

function lt_SSO_RomanticDateStateMonitor:OnUnInitialize_Derived()
  if self.RomanticDateModule and self:IsValidBinding(self.FlowStateHandle) then
    self.RomanticDateModule:UnRegisterRomanticDateFlowStateChanged(self.FlowStateHandle)
  end
  self.FlowStateHandle = nil
  self.RomanticDateModule = nil
end

function lt_SSO_RomanticDateStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  if self.RomanticDateModule then
    self:OnStateChanged(self.RomanticDateModule:IsInRomanticDateGameplay())
  end
end

function lt_SSO_RomanticDateStateMonitor:GetName()
  return "RomanticDate"
end

return _SP.LuaClass(lt_SSO_RomanticDateStateMonitor)
