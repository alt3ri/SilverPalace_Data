local SMC_Common_HorseRaceUI = {}
SMC_Common_HorseRaceUI.WidgetPanelList = {
  {
    WidgetName = "SelectRaceTrack",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_HorseRaceUI/UMG_HorseRaceUI_SelectRaceTrack_Main.UMG_HorseRaceUI_SelectRaceTrack_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HorseRaceUI/Controller/c_UMG_HorseRaceUI_SelectRaceTrack_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceTrackUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "ConfirmRaceTrack",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_HorseRaceUI/UMG_HorseRaceUI_RaceInfo.UMG_HorseRaceUI_RaceInfo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HorseRaceUI/Controller/c_UMG_HorseRaceUI_RaceInfo"
  },
  {
    WidgetName = "SelectRider",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_HorseRaceUI/UMG_HorseRaceUI_SelectRider_Main.UMG_HorseRaceUI_SelectRider_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HorseRaceUI/Controller/c_UMG_HorseRaceUI_SelectRider_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceRiderUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_HorseRaceUI
