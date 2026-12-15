local lt_SSO_SMTrackFlyingMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_SMTrackFlyingMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local CharacterSpecialMoveState = CharacterInfoFacade:GetCharacterSpecialMoveState()
  local IsTrackFlying = CharacterSpecialMoveState == UE.ECharacterSpecialMoveState.CS_SM_TrackFlying
  self:OnStateChanged(IsTrackFlying)
end

function lt_SSO_SMTrackFlyingMonitor:GetName()
  return "SMTrackFlying"
end

return _SP.LuaClass(lt_SSO_SMTrackFlyingMonitor)
