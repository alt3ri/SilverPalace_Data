local BigWorld_FocusModuleConfig = {}
BigWorld_FocusModuleConfig.InteractingObjectSubModuleName = "InteractingObjectSubModule"
BigWorld_FocusModuleConfig.FocusKeyCode = UE.ELogicKey.LK_Key_Mouse1
BigWorld_FocusModuleConfig.FocusConstantFireTraceResult = {
  None = 0,
  InteractingObject = 8,
  HumanFlow = 3,
  Pedestrian = 5
}
BigWorld_FocusModuleConfig.FocusState = {
  None = 1,
  PrepareToEnter = 2,
  EnteringFocus = 3,
  InFocus = 4,
  LeavingFocus = 6
}
BigWorld_FocusModuleConfig.FocusStateType = {
  Root = 1,
  Parent = 2,
  PostFire = 3,
  Focus = 4,
  Action = 5,
  ObserveNpc = 6,
  ObserveAny = 7,
  Capture = 8,
  Absorbed = 9,
  Lantern = 10,
  Exposed = 11,
  Hold = 12,
  Fire = 13
}
BigWorld_FocusModuleConfig.CaptureState = {
  None = 1,
  ReadyToPickUp = 2,
  StartPick = 6,
  PickUp = 3,
  Holding = 4,
  Drop = 5
}
BigWorld_FocusModuleConfig.NPCType = {ExposeMonster = 1, Human = 2}
BigWorld_FocusModuleConfig.ObserveItemState = {
  None = 1,
  PrepareToShow = 2,
  Showing = 3,
  PrepareToHide = 4,
  Hiding = 5
}
BigWorld_FocusModuleConfig.ObserveState = {
  None = 1,
  Turning = 2,
  TurningOver = 3,
  ObserveFinish = 4
}
BigWorld_FocusModuleConfig.FocusTextShowGroupMap = {
  {
    1,
    2,
    3
  },
  {
    4,
    5,
    6
  },
  {
    7,
    8,
    9
  },
  {
    10,
    11,
    12
  },
  {
    13,
    14,
    15
  },
  {
    16,
    17,
    18
  }
}
BigWorld_FocusModuleConfig.FocusTextShowPosMap = {
  "Image_ObserveShow_1",
  "Image_ObserveShow_2",
  "Image_ObserveShow_3",
  "Image_ObserveShow_4",
  "Image_ObserveShow_5",
  "Image_ObserveShow_6",
  "Image_ObserveShow_7",
  "Image_ObserveShow_8",
  "Image_ObserveShow_9",
  "Image_ObserveShow_10",
  "Image_ObserveShow_11",
  "Image_ObserveShow_12",
  "Image_ObserveShow_13",
  "Image_ObserveShow_14",
  "Image_ObserveShow_15",
  "Image_ObserveShow_16",
  "Image_ObserveShow_17",
  "Image_ObserveShow_18"
}
BigWorld_FocusModuleConfig.WallStartTime = 0.1
BigWorld_FocusModuleConfig.EnterFightTime = 2
BigWorld_FocusModuleConfig.CaptureAnimTime = 0.2
BigWorld_FocusModuleConfig.DangerousChange = 30
BigWorld_FocusModuleConfig.AudioEventIDMap = {
  Sys_UI_Interact_Screen_Focus_On = 14016,
  Sys_UI_Interact_Screen_Focus_Off = 14017,
  Sys_UI_Interact_Screen_Unmask_On = 14018,
  Sys_UI_Interact_Screen_Unmask_Info_Normal = 14019,
  Sys_UI_Interact_Screen_Unmask_Info_Mark = 14020,
  Sys_UI_Interact_Screen_Unmask_PCT_LP = 14021,
  Sys_UI_Interact_Screen_Unmask_Danger = 14024,
  Sys_UI_Interact_Screen_Unmask_Safe = 14025,
  AKE_Stop_Sys_UI_Interact_Screen_Unmask_PCT_LP = 14027,
  Capture_Start = 110011,
  Capture_StopLoop = 110039,
  Capture_End = 110040,
  Capture_ThrowOut = 110115,
  Absorbed_Start = 110041,
  Absorbed_StopLoop = 110043,
  Absorbed_End = 110044,
  OnObserveNPC = 30005,
  OnEndObserveNPC = 30107,
  OnStaminaLow = 500072
}
BigWorld_FocusModuleConfig.AudioEventSlot = {
  CAPTURE_START = 1,
  CAPTURE_END = 2,
  ABSORB_START = 2,
  ABSORB_END = 1
}
return BigWorld_FocusModuleConfig
