local SMC_Common_Puzzle = {}
SMC_Common_Puzzle.PuzzleState = {
  None = 1,
  Create = 2,
  Activate = 3,
  FinishSuccess = 4,
  FinishFailure = 5,
  Finishing = 6,
  MAX = 7
}
SMC_Common_Puzzle.PuzzleStateType = {
  None = 0,
  Init = 1,
  DataReady = 2,
  LoadingPuzzleObjects = 3,
  LoadingInteractingObject = 3,
  PuzzleObjectsReady = 4,
  PuzzleRuleReady = 5,
  Playing = 6,
  Finish = 7,
  Finishing = 8,
  MAX = 9
}
SMC_Common_Puzzle.ObjectType = {
  Unknown = 0,
  InteractingObject = 1,
  PuzzleObject = 2
}
SMC_Common_Puzzle.VisibilitySource = {
  InstanceLocal = 1,
  Inherited = 2,
  Disable = 3,
  Visibility = 4
}
SMC_Common_Puzzle.ActivationResult = {
  Pending = 1,
  Ready = 2,
  Failed = 3
}
SMC_Common_Puzzle.PuzzleConstructResult = {
  Success = 1,
  Failed = 2,
  Skip = 3
}
SMC_Common_Puzzle.PuzzleLoadResult = {
  Success = 1,
  Failed = 2,
  Cancelled = 3,
  Skipped = 4
}
SMC_Common_Puzzle.PuzzleLoadingStage = {
  PreparingAsset = 1,
  WaitingVisibility = 2,
  WaitingParentCreate = 3,
  LoadingObjects = 4,
  CreatingRuntime = 5,
  CreatingObjects = 6,
  Ready = 7
}
SMC_Common_Puzzle.PauseReason = {
  None = 0,
  Transmit = 1,
  Dialogue = 2,
  Gameplay = 4,
  GlobalPause = 8
}
SMC_Common_Puzzle.PauseTypes = {
  [UE.ESPGameSystemPauseType.EnterBattle] = true
}
SMC_Common_Puzzle.ObjectPoolSize = 20
SMC_Common_Puzzle.DiagnosticConfig = {
  CheckInterval = 1,
  FirstWaitSeconds = 10,
  RepeatInterval = 20,
  MaxReportsPerWait = 2,
  GlobalReportInterval = 5,
  MaxObjectsPerReport = 8,
  MaxSequencesPerObject = 16
}
SMC_Common_Puzzle.MaxNestedPuzzleDepth = 3
SMC_Common_Puzzle.MaxDestroyInteractingObjectPerFrame = 2
SMC_Common_Puzzle.MaxPauseSyncPuzzlePerFrame = 6
SMC_Common_Puzzle.EnableDetachedDestroy = true
SMC_Common_Puzzle.PuzzleInitStateType = {
  Initialize = 0,
  Activate = 1,
  Finish = 2
}
SMC_Common_Puzzle.ESpawnType = {
  Dynamic = 1,
  Static = 2,
  Always = 3
}
SMC_Common_Puzzle.TeleportCameraParams = {KillBoxCameraDistance = 500, KillBoxCameraBlendTime = 0.5}
SMC_Common_Puzzle.TeleportTransmitTimeoutSeconds = 5
SMC_Common_Puzzle.PuzzleInstanceLuaTablePath = "Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_Common_Puzzle_Instance"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath = {}
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.AlwaysMeet = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_AlwaysMeet"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.State = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_ObjectState"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.PuzzleState = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_PuzzleState"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.Range = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Range"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.MultiRange = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_MultiRange"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.Sphere = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_SphereRange"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.Rotation = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Rotation"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.Message = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Message"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.ScenarioFinish = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_ScenarioFinish"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.LevelSequencePlayFinish = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_LevelSequencePlayFinish"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.PlayerInRange = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_PlayerInRange"
SMC_Common_Puzzle.PuzzleConditionLuaTablePath.LevelSequenceCallEvent = "Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_LevelSequenceCallEvent"
SMC_Common_Puzzle.PuzzleActionLuaTablePath = {}
SMC_Common_Puzzle.PuzzleActionLuaTablePath.LogicKey = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_LogicEventKey"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.Finish = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Finish"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.CustomEvent = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_CustomEvent"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.Transform = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Transform"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.MultiTransform = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_MultiTransform"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.ShowToastWidget = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_ShowToastWidget"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.InterruptPuzzle = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_InterruptPuzzle"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.Countdown = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Countdown"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.SetPhysicsState = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_SetPhysicsState"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.SetPostProcess = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_SetPostProcess"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.SetObjectParameter = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_SetObjectParameter"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.PlayLevelSequence = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_PlayLevelSequence"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.ReleaseExternalSequence = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_ReleaseExternalSequence"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.TryResetObject = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_TryResetObject"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.BroadCastBPDelegate = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_BroadCastBPDelegate"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.SetCameraLimit = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_SetCameraLimit"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.PlayScenarioWithParam = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_PlayScenarioWithParam"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.PuzzleCustomReportData = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_PuzzleCustomReportData"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.SetPuzzleState = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_SetPuzzleState"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.TriggerDamage = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_TriggerDamage"
SMC_Common_Puzzle.PuzzleActionLuaTablePath.TeleportPlayer = "Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_TeleportPlayer"
SMC_Common_Puzzle.PuzzleSystemConfigPath = "/Game/LogicRes/Configs/DataAsset/DA_PuzzleSystemConfig.DA_PuzzleSystemConfig"
SMC_Common_Puzzle.AssetLoadTag = "PuzzleInstanceEditMode_LoadPuzzle"
SMC_Common_Puzzle.PuzzleHideReason = {Disable = 1, Visibility = 2}
SMC_Common_Puzzle.PuzzleVisibilityConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {VisibleDistance = 8000, CheckInterval = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {VisibleDistance = 7000, CheckInterval = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {VisibleDistance = 6000, CheckInterval = 1.0},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {VisibleDistance = 5000, CheckInterval = 1.0},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {VisibleDistance = 4000, CheckInterval = 2.0}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {VisibleDistance = 7000, CheckInterval = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {VisibleDistance = 6000, CheckInterval = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {VisibleDistance = 5000, CheckInterval = 1.0},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {VisibleDistance = 4000, CheckInterval = 1.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {VisibleDistance = 3500, CheckInterval = 2.0}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {VisibleDistance = 8000, CheckInterval = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {VisibleDistance = 7000, CheckInterval = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {VisibleDistance = 6000, CheckInterval = 1.0},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {VisibleDistance = 5000, CheckInterval = 1.0},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {VisibleDistance = 4000, CheckInterval = 1.5}
  },
  [-1] = {VisibleDistance = 5000, CheckInterval = 1.0}
}
return SMC_Common_Puzzle
