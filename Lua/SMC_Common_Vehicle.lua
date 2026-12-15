local SMC_Common_Vehicle = {}
SMC_Common_Vehicle.DuctEnterLockedToastID = 1671000143
SMC_Common_Vehicle.HorseShowRateConfigID = {
  MouseScale = 5,
  TouchScale = 6,
  GamepadScale = 7,
  MouseRotate = 8,
  TouchRotate = 9,
  GamepadRotate = 10
}
SMC_Common_Vehicle.HorseShowCameraConfigID = {FocusScaleDistanceMax = 4}
SMC_Common_Vehicle.MountTrackConfig = {
  Source = {
    MainMenuDetective = "1",
    ObtainPopup = "2",
    HorseRace = "3",
    Tutorial = "4"
  },
  OpenReason = {
    MainMenuDetective = 1,
    ObtainPopup = 2,
    HorseRace = 3,
    Tutorial = 4
  },
  SourceByOpenReason = {},
  Tab = {
    Unknown = 0,
    Attribute = 1,
    Show = 2,
    Talent = 3
  },
  Owned = {Unowned = 0, Owned = 1},
  AttrButton = {
    ViewAll = "1",
    HideUI = "2",
    InGameObtain = "3",
    TrialRide = "4",
    ShopPurchase = "5"
  },
  ShowButton = {
    Equip = "1",
    InGameObtain = "2",
    ShopPurchase = "3"
  },
  ActionName = {
    Switch = "MountSwitch",
    Attr = "MountAttr",
    AttrClick = "MountAttrClick",
    Show = "MountShow",
    ShowClick = "MountShowClick"
  },
  InvalidActionID = -1
}
SMC_Common_Vehicle.MountTrackConfig.SourceByOpenReason[SMC_Common_Vehicle.MountTrackConfig.OpenReason.MainMenuDetective] = SMC_Common_Vehicle.MountTrackConfig.Source.MainMenuDetective
SMC_Common_Vehicle.MountTrackConfig.SourceByOpenReason[SMC_Common_Vehicle.MountTrackConfig.OpenReason.ObtainPopup] = SMC_Common_Vehicle.MountTrackConfig.Source.ObtainPopup
SMC_Common_Vehicle.MountTrackConfig.SourceByOpenReason[SMC_Common_Vehicle.MountTrackConfig.OpenReason.HorseRace] = SMC_Common_Vehicle.MountTrackConfig.Source.HorseRace
SMC_Common_Vehicle.MountTrackConfig.SourceByOpenReason[SMC_Common_Vehicle.MountTrackConfig.OpenReason.Tutorial] = SMC_Common_Vehicle.MountTrackConfig.Source.Tutorial
local WorldSkillEffectType = _SP.DataManager.DataEnumTypeConfig.WorldSkillEffectType
local WorldSkillTreeType = _SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType
SMC_Common_Vehicle.HorseMountSkillSnapshotRuleSource = {
  NodeLevel = "NodeLevel",
  EffectParam = "EffectParam"
}
SMC_Common_Vehicle.HorseMountSkillSnapshotRuleOperator = {Add = "Add", Max = "Max"}
local RuleSource = SMC_Common_Vehicle.HorseMountSkillSnapshotRuleSource
local RuleOperator = SMC_Common_Vehicle.HorseMountSkillSnapshotRuleOperator
SMC_Common_Vehicle.HorseSkillTreeRedDotConfig = {
  TreeType = WorldSkillTreeType.HorseMountSkill,
  RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_SkillTreeTab_Normal,
  DynamicID = 2
}
SMC_Common_Vehicle.HorseMountSkillSnapshotConfig = {
  TreeType = WorldSkillTreeType.HorseMountSkill,
  Defaults = {
    HMS_HorseRidingSystemOpen_UnLock = false,
    HMS_TurnOnInMoving_UnLock = false,
    HMS_EnterFlying_UnLock = false,
    HMS_GroundLocomotion_Level = 0,
    HMS_GroundSprint_Level = 0,
    HMS_GroundStaminaMaxValue_Level = 0,
    HMS_GroundStaminaStaminaRecoverSpeed_Level = 0,
    HMS_GroundStaminaRecoverSpeedWhenIdle_Level = 0,
    HMS_GroundStaminaSprintCost_Level = 0,
    HMS_FlyLocomotion_Level = 0,
    HMS_FlySprint_Level = 0,
    HMS_FlyStaminaMaxValue_Level = 0,
    HMS_FlyStaminaCost_Level = 0,
    HMS_StraightTalent_UnLock = false,
    HMS_StraightTalent_TotalTime_Level = 0,
    HMS_StraightTalent_TimeToGain_Level = 0,
    HMS_StraightTalent_CDTime_Level = 0,
    HMS_Drift_UnLock = false,
    HMS_StaminaRecoverInDrift_Level = 0,
    HMS_BoostAfterDrift_UnLock = false,
    HMS_BoostAfterHurdle_UnLock = false,
    HMS_BoostAfterHurdle_Level = 0,
    HMS_GroundWingJump_UnLock = false,
    HMS_FlyWingJump_UnLock = false,
    HMS_WingJump_ActivationCost_Level = 0
  },
  FieldTypes = {
    HMS_HorseRidingSystemOpen_UnLock = "boolean",
    HMS_TurnOnInMoving_UnLock = "boolean",
    HMS_EnterFlying_UnLock = "boolean",
    HMS_GroundLocomotion_Level = "number",
    HMS_GroundSprint_Level = "number",
    HMS_GroundStaminaMaxValue_Level = "number",
    HMS_GroundStaminaStaminaRecoverSpeed_Level = "number",
    HMS_GroundStaminaRecoverSpeedWhenIdle_Level = "number",
    HMS_GroundStaminaSprintCost_Level = "number",
    HMS_FlyLocomotion_Level = "number",
    HMS_FlySprint_Level = "number",
    HMS_FlyStaminaMaxValue_Level = "number",
    HMS_FlyStaminaCost_Level = "number",
    HMS_StraightTalent_UnLock = "boolean",
    HMS_StraightTalent_TotalTime_Level = "number",
    HMS_StraightTalent_TimeToGain_Level = "number",
    HMS_StraightTalent_CDTime_Level = "number",
    HMS_Drift_UnLock = "boolean",
    HMS_StaminaRecoverInDrift_Level = "number",
    HMS_BoostAfterDrift_UnLock = "boolean",
    HMS_BoostAfterHurdle_UnLock = "boolean",
    HMS_BoostAfterHurdle_Level = "number",
    HMS_GroundWingJump_UnLock = "boolean",
    HMS_FlyWingJump_UnLock = "boolean",
    HMS_WingJump_ActivationCost_Level = "number"
  },
  EffectRules = {
    [WorldSkillEffectType.HorseGroundMoveSpeed] = {
      {
        Field = "HMS_GroundLocomotion_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseGroundSprintSpeed] = {
      {
        Field = "HMS_GroundSprint_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseGroundStaminaMax] = {
      {
        Field = "HMS_GroundStaminaMaxValue_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseGroundStaminaCostSpeed] = {
      {
        Field = "HMS_GroundStaminaSprintCost_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseGroundStaminaRecoverySpeed] = {
      {
        Field = "HMS_GroundStaminaStaminaRecoverSpeed_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseFlyingMoveSpeed] = {
      {
        Field = "HMS_FlyLocomotion_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseFlyingSprintSpeed] = {
      {
        Field = "HMS_FlySprint_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseFlyingStaminaMax] = {
      {
        Field = "HMS_FlyStaminaMaxValue_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseFlyingStaminaCostSpeed] = {
      {
        Field = "HMS_FlyStaminaCost_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseUnlockRiding] = {
      {
        Field = "HMS_HorseRidingSystemOpen_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    },
    [WorldSkillEffectType.HorseUnlockWindDuct] = {
      {
        Field = "HMS_EnterFlying_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    },
    [WorldSkillEffectType.HorseUnlockStraightSprintNoStamina] = {
      {
        Field = "HMS_StraightTalent_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    },
    [WorldSkillEffectType.HorseStraightSprintNoStaminaRequiredTime] = {
      {
        Field = "HMS_StraightTalent_TimeToGain_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseStraightSprintNoStaminaDuration] = {
      {
        Field = "HMS_StraightTalent_TotalTime_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseStraightSprintNoStaminaCooldown] = {
      {
        Field = "HMS_StraightTalent_CDTime_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseUnlockStationaryStaminaRecovery] = {
      {
        Field = "HMS_GroundStaminaRecoverSpeedWhenIdle_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseUnlockDrift] = {
      {
        Field = "HMS_Drift_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    },
    [WorldSkillEffectType.HorseUnlockDriftStaminaRecovery] = {
      {
        Field = "HMS_StaminaRecoverInDrift_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseUnlockDriftShortSprint] = {
      {
        Field = "HMS_BoostAfterDrift_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    },
    [WorldSkillEffectType.HorseUnlockPostObstacleSpeedBoost] = {
      {
        Field = "HMS_BoostAfterHurdle_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    },
    [WorldSkillEffectType.HorsePostObstacleSpeedBoostDuration] = {
      {
        Field = "HMS_BoostAfterHurdle_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseUnlockStationaryTakeoff] = {
      {
        Field = "HMS_GroundWingJump_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    },
    [WorldSkillEffectType.HorseStationaryTakeoffStaminaCost] = {
      {
        Field = "HMS_WingJump_ActivationCost_Level",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Add
      }
    },
    [WorldSkillEffectType.HorseUnlockAirDoubleTakeoff] = {
      {
        Field = "HMS_FlyWingJump_UnLock",
        Source = RuleSource.NodeLevel,
        Operator = RuleOperator.Max
      }
    }
  }
}
SMC_Common_Vehicle.SequenceID = 1500801
SMC_Common_Vehicle.HorseSkillTemporaryGM = {
  Owner98 = "GM_HorseSkill_Temporary98",
  Owner99 = "GM_HorseSkill_Temporary99",
  Owner100 = "GM_HorseSkill_Temporary100",
  Values98 = {
    HMS_HorseRidingSystemOpen_UnLock = true,
    HMS_TurnOnInMoving_UnLock = true,
    HMS_EnterFlying_UnLock = true,
    HMS_GroundLocomotion_Level = 1,
    HMS_GroundSprint_Level = 1,
    HMS_GroundStaminaMaxValue_Level = 1,
    HMS_GroundStaminaStaminaRecoverSpeed_Level = 1,
    HMS_GroundStaminaRecoverSpeedWhenIdle_Level = 1,
    HMS_GroundStaminaSprintCost_Level = 1,
    HMS_FlyLocomotion_Level = 0,
    HMS_FlySprint_Level = 1,
    HMS_FlyStaminaMaxValue_Level = 1,
    HMS_FlyStaminaCost_Level = 1,
    HMS_StraightTalent_UnLock = true,
    HMS_StraightTalent_TotalTime_Level = 1,
    HMS_StraightTalent_TimeToGain_Level = 1,
    HMS_StraightTalent_CDTime_Level = 1,
    HMS_Drift_UnLock = true,
    HMS_StaminaRecoverInDrift_Level = 1,
    HMS_BoostAfterDrift_UnLock = true,
    HMS_BoostAfterHurdle_UnLock = true,
    HMS_BoostAfterHurdle_Level = 1,
    HMS_GroundWingJump_UnLock = true,
    HMS_FlyWingJump_UnLock = true,
    HMS_WingJump_ActivationCost_Level = 1
  },
  Values99 = {
    HMS_HorseRidingSystemOpen_UnLock = true,
    HMS_TurnOnInMoving_UnLock = true,
    HMS_EnterFlying_UnLock = true,
    HMS_GroundLocomotion_Level = 1,
    HMS_GroundSprint_Level = 1,
    HMS_GroundStaminaMaxValue_Level = 1,
    HMS_GroundStaminaStaminaRecoverSpeed_Level = 1,
    HMS_GroundStaminaRecoverSpeedWhenIdle_Level = 1,
    HMS_GroundStaminaSprintCost_Level = 1,
    HMS_FlyLocomotion_Level = 1,
    HMS_FlySprint_Level = 1,
    HMS_FlyStaminaMaxValue_Level = 1,
    HMS_FlyStaminaCost_Level = 1,
    HMS_StraightTalent_UnLock = true,
    HMS_StraightTalent_TotalTime_Level = 1,
    HMS_StraightTalent_TimeToGain_Level = 1,
    HMS_StraightTalent_CDTime_Level = 1,
    HMS_Drift_UnLock = true,
    HMS_StaminaRecoverInDrift_Level = 1,
    HMS_BoostAfterDrift_UnLock = true,
    HMS_BoostAfterHurdle_UnLock = true,
    HMS_BoostAfterHurdle_Level = 1,
    HMS_GroundWingJump_UnLock = true,
    HMS_FlyWingJump_UnLock = true,
    HMS_WingJump_ActivationCost_Level = 1
  },
  Values100 = {
    HMS_HorseRidingSystemOpen_UnLock = true,
    HMS_TurnOnInMoving_UnLock = true,
    HMS_EnterFlying_UnLock = true,
    HMS_GroundLocomotion_Level = 1,
    HMS_GroundSprint_Level = 1,
    HMS_GroundStaminaMaxValue_Level = 1,
    HMS_GroundStaminaStaminaRecoverSpeed_Level = 1,
    HMS_GroundStaminaRecoverSpeedWhenIdle_Level = 1,
    HMS_GroundStaminaSprintCost_Level = 1,
    HMS_FlyLocomotion_Level = 2,
    HMS_FlySprint_Level = 1,
    HMS_FlyStaminaMaxValue_Level = 1,
    HMS_FlyStaminaCost_Level = 1,
    HMS_StraightTalent_UnLock = true,
    HMS_StraightTalent_TotalTime_Level = 1,
    HMS_StraightTalent_TimeToGain_Level = 1,
    HMS_StraightTalent_CDTime_Level = 1,
    HMS_Drift_UnLock = true,
    HMS_StaminaRecoverInDrift_Level = 1,
    HMS_BoostAfterDrift_UnLock = true,
    HMS_BoostAfterHurdle_UnLock = true,
    HMS_BoostAfterHurdle_Level = 1,
    HMS_GroundWingJump_UnLock = true,
    HMS_FlyWingJump_UnLock = true,
    HMS_WingJump_ActivationCost_Level = 1
  }
}
SMC_Common_Vehicle.HorseShowRotateAxisOffset = 50
SMC_Common_Vehicle.VehicleDataChangedReason = {
  DataInvalidated = 1,
  FullData = 2,
  EquippedChanged = 3,
  VehicleAdded = 4
}
SMC_Common_Vehicle.WidgetPanelList = {}
return SMC_Common_Vehicle
