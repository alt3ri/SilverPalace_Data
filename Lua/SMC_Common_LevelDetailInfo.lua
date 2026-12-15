local SMC_Common_LevelDetailInfo = {}
SMC_Common_LevelDetailInfo.WidgetPanelList = {
  {
    WidgetName = "UMG_LevelDetailsInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_LevelDetails_Popup.UMG_WPUI_Entrance_LevelDetails_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_LevelDetailInfo/Controller/c_UMG_LevelDetailsInfo",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.LevelDetailInfo
  }
}
SMC_Common_LevelDetailInfo.LevelInfoTabType = {Mechanis = 1, Enemy = 2}
return SMC_Common_LevelDetailInfo
