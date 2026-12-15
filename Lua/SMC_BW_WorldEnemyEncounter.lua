local SMC_BW_WorldEnemyEncounter = {}
SMC_BW_WorldEnemyEncounter.NetStateCheckInterval = 10.0
SMC_BW_WorldEnemyEncounter.EnterBattleAlreadyExistRetryInterval = 1.0
SMC_BW_WorldEnemyEncounter.EnterBattleAlreadyExistMaxRetries = 15
SMC_BW_WorldEnemyEncounter.PrepareEnterBattleResponseTimeout = 10.0
SMC_BW_WorldEnemyEncounter.PreparePendingLeaveResendInterval = 10.0
SMC_BW_WorldEnemyEncounter.PrepareWaitPendingLeaveTimeout = 30.0
SMC_BW_WorldEnemyEncounter.LeaveAckWaitingToastID = 1000100005
SMC_BW_WorldEnemyEncounter.WorldBattleState = {
  None = 0,
  Prepare = 1,
  Started = 2,
  Finish = 3,
  Ended = 4
}
SMC_BW_WorldEnemyEncounter.BattleFlowType = {
  Expose = "Expose",
  Patrol = "Patrol",
  Boss = "Boss",
  Horde = "Horde",
  WorldBoss = "WorldBoss",
  WorldDungeon = "WorldDungeon"
}
SMC_BW_WorldEnemyEncounter.DefaultBattleFlowMapping = {
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_EXPOSE] = "Expose",
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_PATROL] = "Patrol",
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_BOSS] = "Boss",
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_HORDE] = "Horde",
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WORLD_BOSS] = "WorldBoss",
  [_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WORLD_DUNGEON] = "WorldDungeon"
}
SMC_BW_WorldEnemyEncounter.BattlePrepareConditionDefine = {
  Horde = {"CountDown"},
  WorldDungeon = {"CountDown"}
}
SMC_BW_WorldEnemyEncounter.BattleFinishConditionDefine = {
  Expose = {
    "TeamDie",
    "BattleDataTimeout",
    "BattleFieldFinish",
    "WorldPauseExit",
    "DungeonKillDisplay"
  },
  Patrol = {
    "TeamDie",
    "BattleFieldFinish",
    "WorldPauseExit",
    "DungeonKillDisplay"
  },
  WorldBoss = {
    "TeamDie",
    "BattleFieldFinish",
    "TimeOut",
    "DungeonUIExit",
    "DungeonKillDisplay"
  },
  WorldDungeon = {
    "TeamDie",
    "BattleFieldFinish",
    "TimeOut",
    "DungeonUIExit",
    "DungeonKillDisplay"
  },
  Boss = {
    "TeamDie",
    "BattleFieldFinish",
    "WorldPauseExit",
    "DungeonKillDisplay"
  },
  Horde = {
    "TeamDie",
    "BattleFieldFinish",
    "TimeOut",
    "DungeonUIExit",
    "DungeonKillDisplay"
  }
}
SMC_BW_WorldEnemyEncounter.BattleEndConditionDefine = {
  Expose = {
    "ExitBattleFinish"
  },
  Patrol = {
    "ExitBattleFinish"
  },
  WorldBoss = {
    "ExitBattleFinish"
  },
  WorldDungeon = {
    "ExitBattleFinish"
  },
  Boss = {
    "ExitBattleFinish_BossDelay"
  },
  Horde = {
    "ExitBattleFinish"
  }
}
SMC_BW_WorldEnemyEncounter.BattleProcessOverrideLayer = {
  Runtime = 0,
  MainModule = 1,
  Default = 2
}
SMC_BW_WorldEnemyEncounter.ClearBattleObjectsConfig = {
  Finish = {
    Horde = {},
    WorldDungeon = {}
  },
  End = {
    Horde = {
      [_SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL] = {
        ["*"] = true
      },
      [_SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL] = {
        ["*"] = true
      }
    },
    WorldDungeon = {
      [_SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL] = {
        ["*"] = true
      },
      [_SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL] = {
        ["*"] = true
      }
    }
  }
}
return SMC_BW_WorldEnemyEncounter
