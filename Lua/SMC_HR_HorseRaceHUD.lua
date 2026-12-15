local SMC_HR_HorseRaceHUD = {}
SMC_HR_HorseRaceHUD.WidgetPanelList = {
  {
    WidgetName = "UMG_HorseRace_Start",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceHUD/UMG_HorseRace_Start.UMG_HorseRace_Start_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/Controller/c_UMG_HorseRace_Start"
  },
  {
    WidgetName = "UMG_HorseRace_Time_Lap",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceHUD/UMG_HorseRace_Time_Lap.UMG_HorseRace_Time_Lap_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/Controller/c_UMG_HorseRace_Time_Lap"
  },
  {
    WidgetName = "UMG_HorseRace_Speed",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceHUD/UMG_HorseRace_Speed_New.UMG_HorseRace_Speed_New_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/Controller/c_UMG_HorseRace_Speed"
  },
  {
    WidgetName = "UMG_HorseRace_Time_Player",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceHUD/UMG_HorseRace_Time_Player.UMG_HorseRace_Time_Player_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/Controller/c_UMG_HorseRace_Time_Player"
  },
  {
    WidgetName = "UMG_HorseRace_Lap",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceHUD/UMG_HorseRace_Lap.UMG_HorseRace_Lap_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/Controller/c_UMG_HorseRace_Lap"
  },
  {
    WidgetName = "UMG_HorseRace_Jump",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceHUD/UMG_HorseRace_Jump.UMG_HorseRace_Jump_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/Controller/c_UMG_HorseRace_Jump"
  }
}
SMC_HR_HorseRaceHUD.EBuffType = {
  StaminaRecover = 1,
  AccelerateBoard = 2,
  DecelerateBoard = 3
}
SMC_HR_HorseRaceHUD.ESpeedCurveState = {
  None = 0,
  Sprint = 1,
  AccelerateBoard = 2,
  DecelerateBoard = 3
}
SMC_HR_HorseRaceHUD.BuffIDToBuffTypeMap = {
  [9001000] = SMC_HR_HorseRaceHUD.EBuffType.StaminaRecover,
  [9002000] = SMC_HR_HorseRaceHUD.EBuffType.AccelerateBoard,
  [9003000] = SMC_HR_HorseRaceHUD.EBuffType.DecelerateBoard
}
SMC_HR_HorseRaceHUD.SpeedCurveStateTextureParamsMap = {
  [SMC_HR_HorseRaceHUD.ESpeedCurveState.None] = {Wave_IntensityTotal = 0.6},
  [SMC_HR_HorseRaceHUD.ESpeedCurveState.Sprint] = {Wave_IntensityTotal = 0.9},
  [SMC_HR_HorseRaceHUD.ESpeedCurveState.AccelerateBoard] = {Wave_IntensityTotal = 1},
  [SMC_HR_HorseRaceHUD.ESpeedCurveState.DecelerateBoard] = {Wave_IntensityTotal = 0}
}
return SMC_HR_HorseRaceHUD
