local lt_SSO_SpecialMoveStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_SpecialMoveStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local CharacterSpecialMoveState = CharacterInfoFacade:GetCharacterSpecialMoveState()
  local IsSpecialMoveNoCare = CharacterSpecialMoveState > UE.ECharacterSpecialMoveState.Normal
  self:OnStateChanged(IsSpecialMoveNoCare)
end

function lt_SSO_SpecialMoveStateMonitor:GetName()
  return "SpecialMoveState"
end

return _SP.LuaClass(lt_SSO_SpecialMoveStateMonitor)
