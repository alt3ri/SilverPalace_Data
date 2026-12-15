local SMC_Common_Dungeon = {}
SMC_Common_Dungeon.DungeonProcessState = {
  None = 0,
  Prepare = 1,
  Enter = 2,
  Fighting = 3,
  Leave = 4,
  Settlement = 5
}
SMC_Common_Dungeon.DungeonProcessEvents = {
  None = 0,
  NextState = 1,
  Quit = 2,
  Timeout = 3,
  TeamDeath = 4
}
SMC_Common_Dungeon.DungeonProcessStatePath = {
  DungeonProcessState_Base = "Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Base",
  DungeonProcessState_Prepare = "Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Prepare",
  DungeonProcessState_Enter = "Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Enter",
  DungeonProcessState_Fighting = "Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Fighting",
  DungeonProcessState_Leave = "Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Leave",
  DungeonProcessState_Settlement = "Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Settlement"
}
SMC_Common_Dungeon.DungeonProcessDefine = {
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_INVALID] = {
    "Prepare",
    "Enter",
    "Fighting",
    "Leave",
    "Settlement"
  },
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_REPEAT_DUNGEON] = {
    "Prepare",
    "Enter",
    "Fighting",
    "Leave",
    "Settlement"
  },
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WEEK_DUNGEON] = {
    "Prepare",
    "Enter",
    "Fighting",
    "Leave",
    "Settlement"
  },
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_ABYSS] = {
    "Prepare",
    "Enter",
    "Fighting",
    "Leave",
    "Settlement"
  }
}
SMC_Common_Dungeon.DungeonProcessOverrideLayer = {
  Specificity = 1,
  Runtime = 2,
  MainModule = 3,
  Default = 4
}
SMC_Common_Dungeon.SettlementNPCState = {
  Default = 1,
  Interactbale = 2,
  Interacting = 3,
  Finish = 4
}
SMC_Common_Dungeon.ModuleName = "Dungeon"
SMC_Common_Dungeon.DungeonGameplaySystems = {
  [_SP.MsgEnum.EnmDungeonsSystemType.EST_INVALID] = "RepeatableDungeonGameplaySystem",
  [_SP.MsgEnum.EnmDungeonsSystemType.EST_DUNGEONS] = "RepeatableDungeonGameplaySystem",
  [_SP.MsgEnum.EnmDungeonsSystemType.EST_ABYSS] = "AbyssGamplaySystem"
}
SMC_Common_Dungeon.WeatherObjectID = 11000
return SMC_Common_Dungeon
