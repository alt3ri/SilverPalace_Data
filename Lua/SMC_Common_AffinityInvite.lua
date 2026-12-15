local SMC_Common_AffinityInvite = {}
SMC_Common_AffinityInvite.InviteFailedToastID = 1951000137
SMC_Common_AffinityInvite.ClientTeamEnterTimeout = 180
SMC_Common_AffinityInvite.ClientTeamExitTimeout = 60
SMC_Common_AffinityInvite.AffinityTransitionStyleID = 5
SMC_Common_AffinityInvite.AffinityInviteState = {
  None = 0,
  Requesting = 1,
  Transmitting = 2,
  ReadyToPlayScenario = 3,
  PlayingScenario = 4,
  Exiting = 5
}
SMC_Common_AffinityInvite.AffinityInviteCheckResult = {
  Success = 0,
  InviteCountExhausted = 1,
  InviteInProgress = 2,
  CharacterAffinityNotSupport = 3,
  AffinityLocked = 4,
  RomanticDateInProgress = 5,
  LocationLocked = 6,
  LocationCfgError = 7,
  ScenarioCfgError = 8
}
SMC_Common_AffinityInvite.AffinityItemTypeList = {23}
return SMC_Common_AffinityInvite
