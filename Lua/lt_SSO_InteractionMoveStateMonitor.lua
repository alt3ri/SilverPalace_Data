local lt_SSO_InteractionMoveStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_InteractionMoveStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local CharacterInteractionState = CharacterInfoFacade:GetCharacterInteractionState()
  local IsInteractionNoCare = CharacterInteractionState > UE.ECharacterSpecialMoveState.Normal
  self:OnStateChanged(IsInteractionNoCare)
end

function lt_SSO_InteractionMoveStateMonitor:GetName()
  return "InteractionMoveState"
end

return _SP.LuaClass(lt_SSO_InteractionMoveStateMonitor)
