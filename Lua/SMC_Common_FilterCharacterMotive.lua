local SMC_Common_FilterCharacterMotive = {}
SMC_Common_FilterCharacterMotive.WidgetPanelList = {
  {
    WidgetName = "UMG_FiterCharacterMotive_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FilterCharacterMotive/UMG_FilterCharacterMotive_Popup_V2.UMG_FilterCharacterMotive_Popup_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FilterCharacterMotive/Controller/c_UMG_FiterCharacterMotive_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MotiveFilterUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_FilterCharacterMotive
