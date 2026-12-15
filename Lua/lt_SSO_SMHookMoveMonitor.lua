local lt_SSO_SMHookMoveMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_SMHookMoveMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local CharacterSpecialMoveState = CharacterInfoFacade:GetCharacterSpecialMoveState()
  local IsHookMove = CharacterSpecialMoveState == UE.ECharacterSpecialMoveState.CS_SM_HookMove
  self:OnStateChanged(IsHookMove)
end

function lt_SSO_SMHookMoveMonitor:GetName()
  return "SMHookMove"
end

return _SP.LuaClass(lt_SSO_SMHookMoveMonitor)
