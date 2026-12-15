local lt_SSO_RidingRunStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_RidingRunStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local _, IsRiding = CharacterInfoFacade:GetRidingMode()
  local Speed = 0
  local HasSpeed = 0
  if IsRiding then
    HasSpeed, Speed = CharacterInfoFacade:GetLinearSpeed()
  end
  self:OnStateChanged(IsRiding and Speed > 1.0)
end

function lt_SSO_RidingRunStateMonitor:GetName()
  return "RidingRunState"
end

return _SP.LuaClass(lt_SSO_RidingRunStateMonitor)
