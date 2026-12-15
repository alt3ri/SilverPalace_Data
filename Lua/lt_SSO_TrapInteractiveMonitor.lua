local lt_SSO_TrapInteractiveMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_TrapInteractiveMonitor:OnConstruct_Derived()
  self.FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
end

function lt_SSO_TrapInteractiveMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local Provider = self.FunctionalNPCModule
  local State
  if Provider then
    State = Provider:InTrapInteractive()
  end
  self:OnStateChanged(State or false)
end

function lt_SSO_TrapInteractiveMonitor:GetName()
  return "TrapInteractive"
end

return _SP.LuaClass(lt_SSO_TrapInteractiveMonitor)
