local SMC_BW_NPCEnterBattle = {}
SMC_BW_NPCEnterBattle.PublicGEIDIndex = 0
SMC_BW_NPCEnterBattle.GEIDMap = {
  GEID_ExposedNPCCamera = 36003,
  GEID_ExposedMonsterCamera = 36002,
  GEID_TransitionCamera = 35004
}
SMC_BW_NPCEnterBattle.AudioEventIDMap = {AudioEventID_StartFight = 30012, AudioEventID_EndFight = 30013}
SMC_BW_NPCEnterBattle.GEType2GEFieldMap = {
  [UE.ESPCharacterEEBGameEffectType.StandingEnterBattle] = "StandingEnterBattleGE",
  [UE.ESPCharacterEEBGameEffectType.MovingEnterBattle] = "MovingEnterBattleGE",
  [UE.ESPCharacterEEBGameEffectType.SprintingEnterBattle] = "SprintingEnterBattleGE",
  [UE.ESPCharacterEEBGameEffectType.ExposeEnterBattle] = "PlayerAttackGE",
  [UE.ESPCharacterEEBGameEffectType.SpecialEnterBattle] = "SpecialEnterBattlePlayerShowGE",
  [UE.ESPCharacterEEBGameEffectType.EnterBattleOnHorse] = "EnterBattleOnHorseEffectID",
  [UE.ESPCharacterEEBGameEffectType.NPCHitGE] = "NPCHitGE",
  [UE.ESPCharacterEEBGameEffectType.StandingExitBattle] = "StandingExitBattleGE",
  [UE.ESPCharacterEEBGameEffectType.MovingExitBattle] = "MovingExitBattleGE",
  [UE.ESPCharacterEEBGameEffectType.SprintingExitBattle] = "SprintingExitBattleGE",
  [UE.ESPCharacterEEBGameEffectType.SpecialExitBattle] = "SpecialExitBattleGE",
  [UE.ESPCharacterEEBGameEffectType.SpecialDrawWeapon] = "SpecialEnterBattlePlayerShowGE",
  [UE.ESPCharacterEEBGameEffectType.PreStandingExitBattleGE] = "PreStandingExitBattleGE",
  [UE.ESPCharacterEEBGameEffectType.PreMovingExitBattleGE] = "PreMovingExitBattleGE",
  [UE.ESPCharacterEEBGameEffectType.PreSprintingExitBattleGE] = "PreSprintingExitBattleGE",
  [UE.ESPCharacterEEBGameEffectType.PreSpecialExitBattleGE] = "PreSpecialExitBattleGE"
}
SMC_BW_NPCEnterBattle.DefaultExposePosition = {
  R = 300,
  Offset = 27,
  AngleStep = 30
}
return SMC_BW_NPCEnterBattle
