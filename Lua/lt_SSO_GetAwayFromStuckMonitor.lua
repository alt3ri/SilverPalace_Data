local lt_SSO_GetAwayFromStuckMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_GetAwayFromStuckMonitor:OnConstruct_Derived()
  self.StuckEscapeSystem = self.ParentSubModule:GetOtherSubModule("StuckEscape")
end

function lt_SSO_GetAwayFromStuckMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local Provider = self.StuckEscapeSystem
  local State
  if Provider then
    State = Provider:GetStuckEscapeActive()
  end
  self:OnStateChanged(State or false)
end

function lt_SSO_GetAwayFromStuckMonitor:GetName()
  return "GetAwayFromStuck"
end

return _SP.LuaClass(lt_SSO_GetAwayFromStuckMonitor)
