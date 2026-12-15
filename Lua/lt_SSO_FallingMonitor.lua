local lt_SSO_FallingMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_FallingMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local MoveGait = CharacterInfoFacade:GetCurControlCharacterMoveState()
  local bFalling = MoveGait == UE.ESPMoveState.Fall
  self:OnStateChanged(bFalling)
end

function lt_SSO_FallingMonitor:GetName()
  return "Falling"
end

return _SP.LuaClass(lt_SSO_FallingMonitor)
