local SMC_Common_NameReveal = {}
SMC_Common_NameReveal.WidgetPanelList = {
  {
    WidgetName = "UMG_NameReveal_Tips_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NameReveal/UMG_NameReveal_Tips_Popup.UMG_NameReveal_Tips_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_NameReveal/Controller/c_UMG_NameReveal_Tips_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_NameReveal,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_NameReveal
