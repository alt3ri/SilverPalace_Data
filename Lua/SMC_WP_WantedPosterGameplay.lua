local SMC_WP_WantedPosterGameplay = {}
local EWantedModeType = _SP.DataManager.DataEnumTypeConfig.WantedModeType
SMC_WP_WantedPosterGameplay.EState = {
  None = -1,
  Normal = 0,
  InTransmit = 1,
  InBattle = 2,
  InAllDie = 3,
  InSettlement = 4,
  InQuitting = 5,
  InRequestNetwork = 10,
  InRequestTransmit = 11,
  InRequestEnterBattle = 12,
  InRequestQuitBattle = 13,
  InRequestSettlement = 14,
  InRequestQuit = 15,
  End = 99
}
SMC_WP_WantedPosterGameplay.E3Choose1AwardType = {
  Blessing = 3,
  Relic = 6,
  Creature = 9,
  Gem = 12
}
SMC_WP_WantedPosterGameplay.EWantedPosterBattleType = {
  None = 0,
  Normal = 1,
  Endless = 2,
  Patrol = 3,
  Zombie = 4,
  Uninjured = 5
}
SMC_WP_WantedPosterGameplay.InteractiveProcessorLuaPath = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/ModuleSystem/s_WP_WantedPosterInteractiveProcessor"
SMC_WP_WantedPosterGameplay.RogueTransmitManagerLuaPath = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/Gameplay/lt_WP_WPG_RogueTransmitManager"
SMC_WP_WantedPosterGameplay.ERogueRoomLoadPolicy = {MultiRoom = 1, SingleRoom = 2}
SMC_WP_WantedPosterGameplay.GameModePath = {
  [EWantedModeType.BionicPilot] = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/Gameplay/lt_WP_WPG_Rogue",
  [EWantedModeType.HilbertHotel] = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/Gameplay/lt_WP_WPG_Rogue"
}
SMC_WP_WantedPosterGameplay.EWPStepType = {
  Common = 1,
  UnlimitedChallenge = 2,
  EliteChallenge = 3
}
SMC_WP_WantedPosterGameplay.GameModeDisableBattleResonance = {
  [EWantedModeType.BionicPilot] = true,
  [EWantedModeType.HilbertHotel] = false
}
SMC_WP_WantedPosterGameplay.EndlessStageDataHandlePath = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/ChallengeEndlessContent/lt_WP_WPG_EndlessStageDataHandle"
SMC_WP_WantedPosterGameplay.EndlessStageDataPath = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/ChallengeEndlessContent/lt_WP_WPG_EndlessStageData"
SMC_WP_WantedPosterGameplay.EEndlessStageDataType = {
  HP = 0,
  ATK = 1,
  Coin = 2
}
return SMC_WP_WantedPosterGameplay
