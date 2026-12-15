local SMC_Common_StreetRestorationUI = {}
SMC_Common_StreetRestorationUI.WidgetPanelList = {
  {
    WidgetName = "UMG_StreetRestoration_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StreetRestorationUI/UMG_StreetRestoration_Main.UMG_StreetRestoration_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StreetRestorationUI/Controller/c_UMG_StreetRestoration_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StreetRestorationUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true
  }
}
return SMC_Common_StreetRestorationUI
