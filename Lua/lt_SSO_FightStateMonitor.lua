local lt_SSO_FightStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_FightStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local Fighting = CharacterInfoFacade:GetIsInFight()
  self:OnStateChanged(Fighting)
end

function lt_SSO_FightStateMonitor:GetName()
  return "FightState"
end

return _SP.LuaClass(lt_SSO_FightStateMonitor)
