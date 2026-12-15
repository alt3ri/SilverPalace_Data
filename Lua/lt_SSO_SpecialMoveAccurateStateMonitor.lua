local lt_SSO_SpecialMoveAccurateStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_SpecialMoveAccurateStateMonitor:OnConstruct_Derived()
  self.CurrentTargetState = UE.ECharacterSpecialMoveState.NoCare
end

function lt_SSO_SpecialMoveAccurateStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local CharacterSpecialMoveState = CharacterInfoFacade:GetCharacterSpecialMoveState()
  self:OnStateChanged(CharacterSpecialMoveState)
end

function lt_SSO_SpecialMoveAccurateStateMonitor:OnStateChanged(newState)
  if self.CurrentTargetState ~= newState then
    _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] %s changed to %s", self:GetName(), tostring(newState))
    self.CurrentTargetState = newState
    self.OnMoitorAwakeDelegate:Broadcast(newState, self.Type)
  end
end

function lt_SSO_SpecialMoveAccurateStateMonitor:GetName()
  return "SpecialMoveStateAccurate"
end

return _SP.LuaClass(lt_SSO_SpecialMoveAccurateStateMonitor)
