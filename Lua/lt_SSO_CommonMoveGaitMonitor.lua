local lt_SSO_CommonMoveGaitMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_CommonMoveGaitMonitor:OnConstruct_Derived()
  self.CurrentTargetState = UE.ESPMoveState.Run
end

function lt_SSO_CommonMoveGaitMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local MoveState = CharacterInfoFacade:GetCurControlCharacterMoveState()
  self:OnStateChanged(MoveState)
end

function lt_SSO_CommonMoveGaitMonitor:GetName()
  return "CommonMoveGait"
end

return _SP.LuaClass(lt_SSO_CommonMoveGaitMonitor)
