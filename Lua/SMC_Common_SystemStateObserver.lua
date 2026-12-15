local SMC_Common_SystemStateObserver = {}
SMC_Common_SystemStateObserver.RidingStateChangedDelay = 1.0
SMC_Common_SystemStateObserver.ServerDisableToastID = 1011220084
local EnumSourceTable = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
SMC_Common_SystemStateObserver.PollingMonitorSources = {
  EnumSourceTable.Fighting,
  EnumSourceTable.SpecialMove,
  EnumSourceTable.Interaction,
  EnumSourceTable.RidingRun,
  EnumSourceTable.Guiding,
  EnumSourceTable.SpecialMoveAccurate,
  EnumSourceTable.CommonMoveGait,
  EnumSourceTable.GetAwayFromStuck,
  EnumSourceTable.SMHookMove,
  EnumSourceTable.SMTrackFlying,
  EnumSourceTable.SwitchTempTeam,
  EnumSourceTable.NPCEnterBattle,
  EnumSourceTable.ReturnPos
}
if EnumSourceTable.TrapInteractive then
  SMC_Common_SystemStateObserver.PollingMonitorSources[#SMC_Common_SystemStateObserver.PollingMonitorSources + 1] = EnumSourceTable.TrapInteractive
end
SMC_Common_SystemStateObserver.lt_Monitors = {}
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.ReturnPos] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_ReturnPosMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.OnHomeDecoration] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_OnHomeDecorationMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.Fighting] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_FightStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.SpecialMove] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_SpecialMoveStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.Interaction] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_InteractionMoveStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.Riding] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_RidingStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.Scenario] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_ScenarioStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.RidingFly] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_RidingFlyStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.RidingRun] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_RidingRunStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.Guiding] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_GuidingMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.RidingTransiting] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_RidingTransitingMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.SpecialMoveAccurate] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_SpecialMoveAccurateStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.CommonMoveGait] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_CommonMoveGaitMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.RomanticDate] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_RomanticDateStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.RomanticDateInteraction] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_RomanticDateInteractionMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.GetAwayFromStuck] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_GetAwayFromStuckMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.VehicleInteractState] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_VehicleInteractStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.VehicleState] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_VehicleStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.VehicleSubstate] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_VehicleSubstateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.SMHookMove] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_SMHookMoveMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.SMTrackFlying] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_SMTrackFlyingMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.RoleEffective] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_RoleEffectiveMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.InteractiveState] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_InteractiveStateMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.CurrentCharacter] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_CurrentCharacterMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.SwitchTempTeam] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_SwitchTempTeamMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.GameplaySystemDispatcher] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_GameplaySystemDispatcherMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.PSCommunicationRestricted] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_PSCommunicationRestrictedMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.PSCrossPlayRestricted] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_PSCrossPlayRestrictedMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.PlayerDisableChat] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_PlayerDisableChatMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.PlayerDisableRecvApply] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_PlayerDisableRecvApplyMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.PlayerDisableRecvRecommend] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_PlayerDisableRecvRecommendMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.SDKSocialRestricted] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_SDKSocialRestrictedMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.NPCEnterBattle] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_NPCEnterBattleMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.OnPublicTransit] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_OnPublicTransitMonitor"
SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.CameraAction] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_CameraActionMonitor"
if EnumSourceTable.TrapInteractive then
  SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.TrapInteractive] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_TrapInteractiveMonitor"
end
if EnumSourceTable.Falling then
  SMC_Common_SystemStateObserver.lt_Monitors[EnumSourceTable.Falling] = "Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_FallingMonitor"
  SMC_Common_SystemStateObserver.PollingMonitorSources[#SMC_Common_SystemStateObserver.PollingMonitorSources + 1] = EnumSourceTable.Falling
end
SMC_Common_SystemStateObserver.EagerInitMonitors = {
  EnumSourceTable.Riding,
  EnumSourceTable.RidingTransiting,
  EnumSourceTable.RidingFly,
  EnumSourceTable.RomanticDate,
  EnumSourceTable.RomanticDateInteraction,
  EnumSourceTable.VehicleInteractState,
  EnumSourceTable.VehicleState,
  EnumSourceTable.VehicleSubstate,
  EnumSourceTable.OnPublicTransit,
  EnumSourceTable.RoleEffective,
  EnumSourceTable.InteractiveState,
  EnumSourceTable.CurrentCharacter,
  EnumSourceTable.GameplaySystemDispatcher,
  EnumSourceTable.PSCommunicationRestricted,
  EnumSourceTable.PSCrossPlayRestricted,
  EnumSourceTable.PlayerDisableChat,
  EnumSourceTable.PlayerDisableRecvApply,
  EnumSourceTable.PlayerDisableRecvRecommend,
  EnumSourceTable.SDKSocialRestricted,
  EnumSourceTable.CameraAction
}
SMC_Common_SystemStateObserver.VehicleInteractToastMap = {
  [UE.EVehicleInteractStatus.RejectMountSpaceBlocked] = 1000012201,
  [UE.EVehicleInteractStatus.RejectAirObstructed] = 1000012203,
  [UE.EVehicleInteractStatus.RejectAirTooLow] = 1000012202
}
return SMC_Common_SystemStateObserver
