local SMC_Common_UITrackableGameplay = {}
SMC_Common_UITrackableGameplay.WidgetPanelList = {
  {
    WidgetName = "UMG_Track_Start",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UITrackableGameplay/UMG_Track_Start.UMG_Track_Start_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UITrackableGameplay/Controller/c_UMG_Track_Start",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_UITrackableGameplay_Start
  },
  {
    WidgetName = "UMG_Track_Countdown",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UITrackableGameplay/UMG_Track_Countdown.UMG_Track_Countdown_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UITrackableGameplay/Controller/c_UMG_Track_Countdown",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_UITrackableGameplay_CountDown
  },
  {
    WidgetName = "UMG_Track_Progress_New",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UITrackableGameplay/UMG_Track_Progress_New.UMG_Track_Progress_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UITrackableGameplay/Controller/c_UMG_Track_Progress_New",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_UITrackableGameplay_Progress
  }
}
return SMC_Common_UITrackableGameplay
