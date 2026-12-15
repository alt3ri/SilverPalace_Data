local SMC_Common_AccessPathUI = {}
SMC_Common_AccessPathUI.WidgetPanelList = {
  {
    WidgetName = "UMG_AccessPath_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AccessPathUI/UMG_AccessPath_Popup.UMG_AccessPath_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AccessPathUI/Controller/c_UMG_AccessPath_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AccessPathUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_AccessPathUI
