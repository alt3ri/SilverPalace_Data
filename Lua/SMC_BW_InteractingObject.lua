local SMC_BW_InteractingObject = {}
SMC_BW_InteractingObject.UIHookAction = {TriggerInterval = 0.3}
SMC_BW_InteractingObject.WidgetPanelList = {
  {
    WidgetName = "UMG_BigWorld_InteractingObject_MultiList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InteractingObject_2K/UMG_BigWorld_InteractingObject_MultiList.UMG_BigWorld_InteractingObject_MultiList_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Controller/c_UMG_BigWorld_InteractingObject_MultiList_K3",
    InputBindingList = {
      {
        LogicKey = "LK_Key_MouseWheel"
      },
      {
        LogicKey = "LK_Key_W",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_S",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_RT",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        InputAction = "POIReset",
        TriggerType = UE.ESPUIInputTriggerType.ClickAndHold,
        HoldTime = 1,
        bCutOffInput = true
      },
      {LogicKey = "LK_None", bListenRawPhysicalKey = true}
    }
  }
}
SMC_BW_InteractingObject.ShowState = {
  LogStart = 0,
  Logging = 1,
  OnDisplay = 2,
  OutStart = 3
}
SMC_BW_InteractingObject.SoftGuidanceState = {
  Hidden = 0,
  Middle = 1,
  Close = 2
}
SMC_BW_InteractingObject.SoftGuidanceIconID = {
  [SMC_BW_InteractingObject.SoftGuidanceState.Middle] = 0,
  [SMC_BW_InteractingObject.SoftGuidanceState.Close] = 0
}
SMC_BW_InteractingObject.ConditionType = {
  Min = 0,
  FocusOn = 1,
  Capture_PickUp = 2,
  Capture_PickUpEnd = 3,
  Capture_HoldingRelease = 4,
  OnExitFocusState = 5,
  Capture_FallDown = 6,
  Observe = 7,
  UIAction = 8,
  MoveClose = 9,
  TimePast = 10,
  ExitWorldState = 11,
  UIAction_Angle = 12,
  Capture_StartPick = 13,
  LogicEvent = 14,
  LogicEvent_LerpMove = 15,
  LogicEvent_LerpRotate = 16,
  LogicEvent_LerpMoveOffset = 17,
  AlwaysTrue = 18,
  StartAbsorbed = 19,
  AbsorbedSuccess = 20,
  AbsorbedFailed = 21,
  MoveFarAway = 22,
  FocusOut = 23,
  SurveyOn = 24,
  SurveyOut = 25,
  AlwaysFalse = 26,
  SpecialMoveAction = 27,
  Physics_CheckState = 28,
  Physics_Pulling = 29,
  Physics_StartGrab = 30,
  Physics_Grab = 31,
  Physics_Aiming = 32,
  Physics_CancelAiming = 33,
  Physics_Throw = 34,
  Physics_GrabSuccess = 35,
  Physics_GrabFailed = 36,
  Physics_Control = 37,
  Physics_Sleep = 38,
  PreInteractive = 40,
  FinishInteractive = 41,
  BoxUIAction = 42,
  TrapDisAction = 43,
  MoveClose_HR = 50,
  MoveFarAway_HR = 51,
  BoxCheck_HorseRace = 52,
  BoxCheck_HorseRaceNPC = 53,
  MoveClose_HorseRaceNPC = 54,
  PlayerInBox = 55,
  PlayerInSphereSector = 56,
  LanternLightOn = 62,
  MatchTaskParams = 63
}
SMC_BW_InteractingObject.RangeCheckType = {Sphere = 0, Cylindrical = 1}
SMC_BW_InteractingObject.SurveyTransitionType = {
  None = 0,
  InSurveyTransition = 1,
  SurveySuccess = 2
}
SMC_BW_InteractingObject.LanternLightTransitionType = {
  None = 0,
  InLightTransition = 1,
  LightOnSuccess = 2
}
SMC_BW_InteractingObject.ConditionPath = {
  [SMC_BW_InteractingObject.ConditionType.FocusOn] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_FocusOn",
  [SMC_BW_InteractingObject.ConditionType.Capture_PickUp] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Capture_PickUp",
  [SMC_BW_InteractingObject.ConditionType.Capture_PickUpEnd] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Capture_PickUpEnd",
  [SMC_BW_InteractingObject.ConditionType.Capture_HoldingRelease] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Capture_HoldingRelease",
  [SMC_BW_InteractingObject.ConditionType.OnExitFocusState] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_OnExitFocusState",
  [SMC_BW_InteractingObject.ConditionType.Capture_FallDown] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Capture_FallDown",
  [SMC_BW_InteractingObject.ConditionType.Observe] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Observe",
  [SMC_BW_InteractingObject.ConditionType.UIAction] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_UIAction",
  [SMC_BW_InteractingObject.ConditionType.MoveClose] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_MoveClose",
  [SMC_BW_InteractingObject.ConditionType.TimePast] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_TimePass",
  [SMC_BW_InteractingObject.ConditionType.ExitWorldState] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_OnExitWorldState",
  [SMC_BW_InteractingObject.ConditionType.UIAction_Angle] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_UIAction_Angle",
  [SMC_BW_InteractingObject.ConditionType.Capture_StartPick] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Capture_StartPick",
  [SMC_BW_InteractingObject.ConditionType.LogicEvent] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_LogicEvent",
  [SMC_BW_InteractingObject.ConditionType.LogicEvent_LerpMove] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_LogicEvent_LerpMove",
  [SMC_BW_InteractingObject.ConditionType.LogicEvent_LerpRotate] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_LogicEvent_LerpRotate",
  [SMC_BW_InteractingObject.ConditionType.LogicEvent_LerpMoveOffset] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_LogicEvent_LerpMoveOffset",
  [SMC_BW_InteractingObject.ConditionType.AlwaysTrue] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_AlwaysTrue",
  [SMC_BW_InteractingObject.ConditionType.StartAbsorbed] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_StartAbsorbed",
  [SMC_BW_InteractingObject.ConditionType.AbsorbedSuccess] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_AbsorbedSuccess",
  [SMC_BW_InteractingObject.ConditionType.AbsorbedFailed] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_AbsorbedFailed",
  [SMC_BW_InteractingObject.ConditionType.MoveFarAway] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_MoveFarAway",
  [SMC_BW_InteractingObject.ConditionType.FocusOut] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_FocusOut",
  [SMC_BW_InteractingObject.ConditionType.SurveyOn] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_SurveyOn",
  [SMC_BW_InteractingObject.ConditionType.SurveyOut] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_SurveyOut",
  [SMC_BW_InteractingObject.ConditionType.AlwaysFalse] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_AlwaysFalse",
  [SMC_BW_InteractingObject.ConditionType.SpecialMoveAction] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_SpecialMoveAction",
  [SMC_BW_InteractingObject.ConditionType.PreInteractive] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_PreInteractive",
  [SMC_BW_InteractingObject.ConditionType.FinishInteractive] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_CheckFinishInteractive",
  [SMC_BW_InteractingObject.ConditionType.Physics_CheckState] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_CheckState",
  [SMC_BW_InteractingObject.ConditionType.Physics_Pulling] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_Pulling",
  [SMC_BW_InteractingObject.ConditionType.Physics_StartGrab] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_StartGrab",
  [SMC_BW_InteractingObject.ConditionType.Physics_Grab] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_Grab",
  [SMC_BW_InteractingObject.ConditionType.Physics_Aiming] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_Aiming",
  [SMC_BW_InteractingObject.ConditionType.Physics_CancelAiming] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_CancelAiming",
  [SMC_BW_InteractingObject.ConditionType.Physics_Throw] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_Throw",
  [SMC_BW_InteractingObject.ConditionType.Physics_GrabSuccess] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_GrabSuccess",
  [SMC_BW_InteractingObject.ConditionType.Physics_GrabFailed] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_GrabFailed",
  [SMC_BW_InteractingObject.ConditionType.Physics_Control] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_Control",
  [SMC_BW_InteractingObject.ConditionType.Physics_Sleep] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_Physics_Sleep",
  [SMC_BW_InteractingObject.ConditionType.BoxUIAction] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_BoxUIAction",
  [SMC_BW_InteractingObject.ConditionType.TrapDisAction] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_TrapDisAction",
  [SMC_BW_InteractingObject.ConditionType.MoveClose_HR] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_MoveClose_HorseRace",
  [SMC_BW_InteractingObject.ConditionType.MoveClose_HorseRaceNPC] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_MoveClose_HorseRaceNPC",
  [SMC_BW_InteractingObject.ConditionType.MoveFarAway_HR] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_MoveFarAway_HorseRace",
  [SMC_BW_InteractingObject.ConditionType.BoxCheck_HorseRace] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_BoxCheck_HorseRace",
  [SMC_BW_InteractingObject.ConditionType.BoxCheck_HorseRaceNPC] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_BoxCheck_HorseRaceNPC",
  [SMC_BW_InteractingObject.ConditionType.LanternLightOn] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_LanternLightOn",
  [SMC_BW_InteractingObject.ConditionType.PlayerInBox] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_PlayerInBox",
  [SMC_BW_InteractingObject.ConditionType.PlayerInSphereSector] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_PlayerInSphereSector",
  [SMC_BW_InteractingObject.ConditionType.MatchTaskParams] = "Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_MatchTaskParams"
}
SMC_BW_InteractingObject.ConditionCopyLib = {
  [SMC_BW_InteractingObject.ConditionType.Observe] = function(Params, ConditionConfig)
    Params.ObserveTime = ConditionConfig.ObserveTime
    Params.ObserveStyleType = ConditionConfig.ObserveStyleType
  end,
  [SMC_BW_InteractingObject.ConditionType.UIAction] = function(Params, ConditionConfig)
    Params.ShowDistance = ConditionConfig.ShowDistance
    Params.ActionShowNameID = ConditionConfig.ActionShowNameID
  end,
  [SMC_BW_InteractingObject.ConditionType.MoveClose] = function(Params, ConditionConfig)
    Params.TriggerDistance = ConditionConfig.TriggerDistance
    Params.RangeCheckType = ConditionConfig.RangeCheckType
  end,
  [SMC_BW_InteractingObject.ConditionType.TimePast] = function(Params, ConditionConfig)
    Params.PastTime = ConditionConfig.PastTime
  end,
  [SMC_BW_InteractingObject.ConditionType.ExitWorldState] = function(Params, ConditionConfig)
    Params.TargetState = ConditionConfig.TargetState
  end,
  [SMC_BW_InteractingObject.ConditionType.UIAction_Angle] = function(Params, ConditionConfig)
    Params.bUseBoxCheck = ConditionConfig.bUseBoxCheck
    Params.ShowDistance = ConditionConfig.ShowDistance
    Params.bOpenHorseInteraction = ConditionConfig.bOpenHorseInteraction
    Params.ShowDistanceOnHorse = ConditionConfig.ShowDistanceOnHorse
    Params.ShowPriority = ConditionConfig.ShowPriority
    Params.ActionShowNameID = ConditionConfig.ActionShowNameID
    Params.IconID = ConditionConfig.IconID
    Params.AngleToFront_Start = ConditionConfig.AngleToFront_Start
    Params.AngleToFront_End = ConditionConfig.AngleToFront_End
    Params.LimitPlayerAngle = ConditionConfig.LimitPlayerAngle
    if ConditionConfig.InteractingConditionTypes then
      Params.InteractingConditionTypes = ConditionConfig.InteractingConditionTypes:ToTable()
    else
      Params.InteractingConditionTypes = {}
    end
    Params.HalfLength = ConditionConfig.HalfLength
    Params.HalfWidth = ConditionConfig.HalfWidth
    Params.HalfHeight = ConditionConfig.HalfHeight
    if ConditionConfig.BoxOffset then
      Params.BoxOffsetVector = _SP.TypeConversion.toLuaVector(ConditionConfig.BoxOffset.Translation)
      Params.BoxOffsetRotation = _SP.TypeConversion.toLuaRotator(ConditionConfig.BoxOffset.Rotation)
    end
  end,
  [SMC_BW_InteractingObject.ConditionType.LogicEvent] = function(Params, ConditionConfig)
    Params.LogicEventKey = ConditionConfig.LogicEventKey
  end,
  [SMC_BW_InteractingObject.ConditionType.LogicEvent_LerpMove] = function(Params, ConditionConfig)
    Params.LogicEventKey = ConditionConfig.LogicEventKey
  end,
  [SMC_BW_InteractingObject.ConditionType.LogicEvent_LerpRotate] = function(Params, ConditionConfig)
    Params.LogicEventKey = ConditionConfig.LogicEventKey
  end,
  [SMC_BW_InteractingObject.ConditionType.LogicEvent_LerpMoveOffset] = function(Params, ConditionConfig)
    Params.LogicEventKey = ConditionConfig.LogicEventKey
  end,
  [SMC_BW_InteractingObject.ConditionType.AbsorbedSuccess] = function(Params, ConditionConfig)
    Params.AbsorbedTime = ConditionConfig.AbsorbedTime
  end,
  [SMC_BW_InteractingObject.ConditionType.MoveFarAway] = function(Params, ConditionConfig)
    Params.TriggerDistance = ConditionConfig.TriggerDistance
    Params.RangeCheckType = ConditionConfig.RangeCheckType
  end,
  [SMC_BW_InteractingObject.ConditionType.SurveyOn] = function(Params, ConditionConfig)
    Params.SurveyDistance = ConditionConfig.SurveyDistance
    Params.SurveyTime = ConditionConfig.SurveyTime
  end,
  [SMC_BW_InteractingObject.ConditionType.SpecialMoveAction] = function(Params, ConditionConfig)
    Params.ICSM_Action = ConditionConfig.ICSM_Action
    Params.ICSM_UI_ShowNameID = ConditionConfig.ICSM_UI_ShowNameID
    Params.ShowPriority = ConditionConfig.ShowPriority
  end,
  [SMC_BW_InteractingObject.ConditionType.PreInteractive] = function(Params, ConditionConfig)
    Params.bUseBoxCheck = ConditionConfig.bUseBoxCheck
    Params.ShowDistance = ConditionConfig.ShowDistance
    Params.bOpenHorseInteraction = ConditionConfig.bOpenHorseInteraction
    Params.ShowDistanceOnHorse = ConditionConfig.ShowDistanceOnHorse
    Params.ShowPriority = ConditionConfig.ShowPriority
    Params.ActionShowNameID = ConditionConfig.ActionShowNameID
    Params.IconID = ConditionConfig.IconID
    Params.AngleToFront_Start = ConditionConfig.AngleToFront_Start
    Params.AngleToFront_End = ConditionConfig.AngleToFront_End
    Params.LimitPlayerAngle = ConditionConfig.LimitPlayerAngle
    if ConditionConfig.InteractingConditionTypes then
      Params.InteractingConditionTypes = ConditionConfig.InteractingConditionTypes:ToTable()
    else
      Params.InteractingConditionTypes = {}
    end
    Params.ScenarioID = ConditionConfig.ScenarioID
    Params.bUseSoftGuidance = ConditionConfig.bUseSoftGuidance
    Params.MiddleDistance = ConditionConfig.MiddleDistance
    Params.CloseDistance = ConditionConfig.CloseDistance
    Params.bOpenSurvey = ConditionConfig.bOpenSurvey
    Params.SurveyDistance = ConditionConfig.SurveyDistance
    Params.SurveyTime = ConditionConfig.SurveyTime
    Params.bFinishOnEnterDistance = ConditionConfig.bFinishOnEnterDistance
    Params.HalfLength = ConditionConfig.HalfLength
    Params.HalfWidth = ConditionConfig.HalfWidth
    Params.HalfHeight = ConditionConfig.HalfHeight
    if ConditionConfig.BoxOffset then
      Params.BoxOffsetVector = _SP.TypeConversion.toLuaVector(ConditionConfig.BoxOffset.Translation)
      Params.BoxOffsetRotation = _SP.TypeConversion.toLuaRotator(ConditionConfig.BoxOffset.Rotation)
    end
  end,
  [SMC_BW_InteractingObject.ConditionType.Physics_CheckState] = function(Params, ConditionConfig)
    Params.CheckActive = ConditionConfig.CheckActive
  end,
  [SMC_BW_InteractingObject.ConditionType.Physics_GrabSuccess] = function(Params, ConditionConfig)
    Params.GrabTime = ConditionConfig.GrabTime
  end,
  [SMC_BW_InteractingObject.ConditionType.Physics_Sleep] = function(Params, ConditionConfig)
    Params.ResetTime = ConditionConfig.ResetTime
  end,
  [SMC_BW_InteractingObject.ConditionType.BoxUIAction] = function(Params, ConditionConfig)
    Params.HalfLength = ConditionConfig.HalfLength
    Params.HalfWidth = ConditionConfig.HalfWidth
    Params.HalfHeight = ConditionConfig.HalfHeight
    Params.ActionShowNameID = ConditionConfig.ActionShowNameID
    Params.IconID = ConditionConfig.IconID
    Params.ShowPriority = ConditionConfig.ShowPriority
    if ConditionConfig.InteractingConditionTypes then
      Params.InteractingConditionTypes = ConditionConfig.InteractingConditionTypes:ToTable()
    else
      Params.InteractingConditionTypes = {}
    end
    if ConditionConfig.BoxOffset then
      Params.BoxOffsetVector = _SP.TypeConversion.toLuaVector(ConditionConfig.BoxOffset.Translation)
      Params.BoxOffsetRotation = _SP.TypeConversion.toLuaRotator(ConditionConfig.BoxOffset.Rotation)
    end
  end,
  [SMC_BW_InteractingObject.ConditionType.TrapDisAction] = function(Params, ConditionConfig)
    Params.ActionShowNameID = ConditionConfig.ActionShowNameID
    Params.IconID = ConditionConfig.IconID
    Params.ShowPriority = ConditionConfig.ShowPriority
    Params.DistanceType = ConditionConfig.DistanceType
    Params.CheckDistance = ConditionConfig.CheckDistance
    Params.WaitPlayerCaptureAnimTime = ConditionConfig.WaitPlayerCaptureAnimTime
    Params.WaitPlayerExitCaptureAnimTime = ConditionConfig.WaitPlayerExitCaptureAnimTime
  end,
  [SMC_BW_InteractingObject.ConditionType.MoveClose_HR] = function(Params, ConditionConfig)
    Params.TriggerDistance = ConditionConfig.TriggerDistance
    Params.RangeCheckType = ConditionConfig.RangeCheckType
  end,
  [SMC_BW_InteractingObject.ConditionType.MoveClose_HorseRaceNPC] = function(Params, ConditionConfig)
    Params.TriggerDistance = ConditionConfig.TriggerDistance
    Params.RangeCheckType = ConditionConfig.RangeCheckType
  end,
  [SMC_BW_InteractingObject.ConditionType.BoxCheck_HorseRace] = function(Params, ConditionConfig)
    Params.BoxLength = ConditionConfig.BoxLength
    Params.BoxWidth = ConditionConfig.BoxWidth
    Params.BoxHeight = ConditionConfig.BoxHeight
    Params.RangeCheckType = ConditionConfig.RangeCheckType
  end,
  [SMC_BW_InteractingObject.ConditionType.BoxCheck_HorseRaceNPC] = function(Params, ConditionConfig)
    Params.BoxLength = ConditionConfig.BoxLength
    Params.BoxWidth = ConditionConfig.BoxWidth
    Params.BoxHeight = ConditionConfig.BoxHeight
    Params.RangeCheckType = ConditionConfig.RangeCheckType
  end,
  [SMC_BW_InteractingObject.ConditionType.MoveFarAway_HR] = function(Params, ConditionConfig)
    Params.TriggerDistance = ConditionConfig.TriggerDistance
    Params.RangeCheckType = ConditionConfig.RangeCheckType
  end,
  [SMC_BW_InteractingObject.ConditionType.LanternLightOn] = function(Params, ConditionConfig)
    Params.LightOnTime = ConditionConfig.LightOnTime
  end,
  [SMC_BW_InteractingObject.ConditionType.PlayerInBox] = function(Params, ConditionConfig)
    Params.BoxCenterX = ConditionConfig.BoxCenterX
    Params.BoxCenterY = ConditionConfig.BoxCenterY
    Params.BoxCenterZ = ConditionConfig.BoxCenterZ
    Params.BoxLength = ConditionConfig.BoxLength
    Params.BoxWidth = ConditionConfig.BoxWidth
    Params.BoxHeight = ConditionConfig.BoxHeight
  end,
  [SMC_BW_InteractingObject.ConditionType.PlayerInSphereSector] = function(Params, ConditionConfig)
    Params.Radius = ConditionConfig.Radius
    Params.CenterOffsetX = ConditionConfig.CenterOffsetX
    Params.CenterOffsetY = ConditionConfig.CenterOffsetY
    Params.CenterOffsetZ = ConditionConfig.CenterOffsetZ
    if ConditionConfig.RotationOffset then
      local RotationOffset = _SP.TypeConversion.toLuaRotator(ConditionConfig.RotationOffset)
      Params.RotationOffsetPitch = RotationOffset.pitch
      Params.RotationOffsetYaw = RotationOffset.yaw
      Params.RotationOffsetRoll = RotationOffset.roll
    end
    if ConditionConfig.HorizontalAngleRange then
      Params.HorizontalAngleMin = ConditionConfig.HorizontalAngleRange.X
      Params.HorizontalAngleMax = ConditionConfig.HorizontalAngleRange.Y
    end
    if ConditionConfig.VerticalAngleRange then
      Params.VerticalAngleMin = ConditionConfig.VerticalAngleRange.X
      Params.VerticalAngleMax = ConditionConfig.VerticalAngleRange.Y
    end
  end,
  [SMC_BW_InteractingObject.ConditionType.MatchTaskParams] = function(Params, ConditionConfig)
    Params.TaskType = ConditionConfig.TaskType
    Params.TaskID = ConditionConfig.TaskID
    Params.MatchParams = ConditionConfig.MatchParams:ToTable()
    Params.MatchType = ConditionConfig.MatchType
  end
}
SMC_BW_InteractingObject.ConditionState = {
  None = 1,
  Active = 2,
  Finish = 3,
  DeActive = 4
}
SMC_BW_InteractingObject.CheckLogicOnlyEventKeyEnterResult = {
  NoError = 1,
  OtherKeyEnter = 2,
  OtherTypeConditionEnter = 3,
  GCBeforeCheck = 4,
  CheckBeforeCreate = 5
}
SMC_BW_InteractingObject.CheckLogicOnlyEventKeyLeaveResult = {
  NoError = 1,
  OtherKeyLeave = 2,
  OtherTypeConditionLeave = 3,
  GCBeforeCheck = 4,
  CheckBeforeCreate = 5
}
SMC_BW_InteractingObject.CheckLogicOnlyEventKeyLeaveAndEnterResult = {
  NoError = 1,
  OtherKeyCause = 2,
  OtherTypeConditionCause = 3,
  GCBeforeCheck = 4,
  CheckBeforeCreate = 5
}
SMC_BW_InteractingObject.bEnableDebug = false
SMC_BW_InteractingObject.CreateCountPerFrame = 1
SMC_BW_InteractingObject.CreateCountPerFrameInLoading = 999
SMC_BW_InteractingObject.ObjectHandlePoolSize = 300
SMC_BW_InteractingObject.ObjectHandlePoolRecycleFrame = 10
SMC_BW_InteractingObject.LoadCountPerFrame = 5
SMC_BW_InteractingObject.LoadCountPerFrameInLoading = 999
SMC_BW_InteractingObject.LoadObjectHandlePoolSize = 300
SMC_BW_InteractingObject.StateFlowItemPoolSize = 500
SMC_BW_InteractingObject.StateFlowLoaderPoolSize = 500
SMC_BW_InteractingObject.ActivePhysicsMaxNum = 1
SMC_BW_InteractingObject.AbsorbDistance = 700
SMC_BW_InteractingObject.AbsorbRadius = 150
SMC_BW_InteractingObject.AbsorbConeApexOffset = 600
SMC_BW_InteractingObject.AbsorbConeLeftOffset = 55
SMC_BW_InteractingObject.CaptureDistance = 2000
SMC_BW_InteractingObject.GrabMaxDistance = 800
SMC_BW_InteractingObject.GarbFollowDistance = 800
SMC_BW_InteractingObject.GrabDistanceFromSelf = 600
SMC_BW_InteractingObject.CaptureLerpInterpSpeed = 10
SMC_BW_InteractingObject.CaptureLerpStiffness = 20
SMC_BW_InteractingObject.CaptureLerpCriticalDamping = 2
SMC_BW_InteractingObject.CaptureLerpTargetVelocityAmount = 1
SMC_BW_InteractingObject.PhysicsPullingDistanceMax = 1500
SMC_BW_InteractingObject.PhysicsPullingDistanceMin = 600
SMC_BW_InteractingObject.PhysicsCaptureCancelledDistance = 2000
SMC_BW_InteractingObject.PhysicsCaptureCancelledAngle = 90
SMC_BW_InteractingObject.PhysicsCapturePointX = 500
SMC_BW_InteractingObject.PhysicsCapturePointY = 0
SMC_BW_InteractingObject.PhysicsCapturePointZ = 0
SMC_BW_InteractingObject.PhysicsCaptureZRange = 300
SMC_BW_InteractingObject.PhysicsCaptureCancelledDelayTime = 2.0
SMC_BW_InteractingObject.PhysicsForceLimit = 0
SMC_BW_InteractingObject.PhysicsDefaultResetTime = 30
SMC_BW_InteractingObject.OcclusionCancelDelayTime = 0.5
SMC_BW_InteractingObject.GrabLerpTime = 0.5
SMC_BW_InteractingObject.ScrollControl_MouseUnitDelta = 50
SMC_BW_InteractingObject.ScrollControl_GamepadUnitDelta = 20
SMC_BW_InteractingObject.ScrollControl_OffsetMin = -200
SMC_BW_InteractingObject.ScrollControl_OffsetMax = 500
SMC_BW_InteractingObject.FocusAsyncTraceDistance = 500
SMC_BW_InteractingObject.FocusAsyncTraceFrameInterval = 3
SMC_BW_InteractingObject.InteractiveGamepadZoomStep = 0.1
SMC_BW_InteractingObject.GamepadInteractiveDragSurfaceOnDragStep = 4
SMC_BW_InteractingObject.InteractiveMobileTwoFingerDragStep = 0.2
SMC_BW_InteractingObject.InteractiveMobileDragSurfaceOnDragStep = 1
SMC_BW_InteractingObject.InteractiveDragSurfaceOnDragStep = 0.2
SMC_BW_InteractingObject.LanternLightDistance = 600
SMC_BW_InteractingObject.LanternLightConeAngle = 35
SMC_BW_InteractingObject.RoleStopDistance = 100
SMC_BW_InteractingObject.HorseStopDistance = 400
SMC_BW_InteractingObject.TrajectoryTimeStep = 0.1
SMC_BW_InteractingObject.TrajectorySegments = 30
SMC_BW_InteractingObject.ResetVFXDisappearPath = "/Script/Niagara.NiagaraSystem'/Game/ArtRes/EffectRes/Env/OpenWorld/FresnelLightKettle/Particles/NS_OW_FresnelLightKettle_Light_03_01.NS_OW_FresnelLightKettle_Light_03_01'"
SMC_BW_InteractingObject.ResetVFXAppearPath = "/Script/Niagara.NiagaraSystem'/Game/ArtRes/EffectRes/Env/OpenWorld/FresnelLightKettle/Particles/NS_OW_FresnelLightKettle_Light_03_02.NS_OW_FresnelLightKettle_Light_03_02'"
SMC_BW_InteractingObject.ResetVFXDuration = 0.5
SMC_BW_InteractingObject.ResetVFXScale = 0.75
SMC_BW_InteractingObject.DebugActiveColor = _SP.BaseType.FVector4:new(1, 1, 0, 1)
SMC_BW_InteractingObject.DebugDeActiveColor = _SP.BaseType.FVector4:new(0.5, 0.5, 0.5, 1)
SMC_BW_InteractingObject.EveryFrameTickModules = {FollowAssistant = true}
SMC_BW_InteractingObject.StopTickInBattleModules = {
  SpecialMoveEditMode_ = true,
  ClaimEditMode = true,
  PassiveObjectEditMode_ = true,
  AirWallEditMode_ = true,
  DuctEditMode_ = true,
  PuzzleInstanceEditMode_LoadPuzzle = true,
  CollectionObjectEditMode_ = true
}
SMC_BW_InteractingObject.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {BucketSize = 60},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {BucketSize = 55},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {BucketSize = 50},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {BucketSize = 45},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {BucketSize = 40}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {BucketSize = 45},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {BucketSize = 40},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {BucketSize = 35},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {BucketSize = 30},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {BucketSize = 20}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {BucketSize = 50},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {BucketSize = 45},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {BucketSize = 40},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {BucketSize = 35},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {BucketSize = 30}
  }
}
SMC_BW_InteractingObject.DynamicSignificanceLevelConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.57, TickInterval = 0.1},
      {SignificanceScale = 0.3, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.65, TickInterval = 0.1},
      {SignificanceScale = 0.48, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.69, TickInterval = 0.1},
      {SignificanceScale = 0.52, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      {SignificanceScale = 0.84, TickInterval = 0},
      {SignificanceScale = 0.72, TickInterval = 0.1},
      {SignificanceScale = 0.61, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      {SignificanceScale = 0.84, TickInterval = 0},
      {SignificanceScale = 0.76, TickInterval = 0.1},
      {SignificanceScale = 0.65, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.69, TickInterval = 0.1},
      {SignificanceScale = 0.52, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.72, TickInterval = 0.1},
      {SignificanceScale = 0.57, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      {SignificanceScale = 0.84, TickInterval = 0},
      {SignificanceScale = 0.76, TickInterval = 0.1},
      {SignificanceScale = 0.61, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      {SignificanceScale = 0.84, TickInterval = 0},
      {SignificanceScale = 0.78, TickInterval = 0.1},
      {SignificanceScale = 0.65, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      {SignificanceScale = 0.84, TickInterval = 0},
      {SignificanceScale = 0.78, TickInterval = 0.1},
      {SignificanceScale = 0.69, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.61, TickInterval = 0.1},
      {SignificanceScale = 0.39, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.69, TickInterval = 0.1},
      {SignificanceScale = 0.52, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      {SignificanceScale = 0.79, TickInterval = 0},
      {SignificanceScale = 0.72, TickInterval = 0.1},
      {SignificanceScale = 0.57, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      {SignificanceScale = 0.84, TickInterval = 0},
      {SignificanceScale = 0.76, TickInterval = 0.1},
      {SignificanceScale = 0.65, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      {SignificanceScale = 0.84, TickInterval = 0},
      {SignificanceScale = 0.78, TickInterval = 0.1},
      {SignificanceScale = 0.69, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.5}
    }
  }
}
return SMC_BW_InteractingObject
