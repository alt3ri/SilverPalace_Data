local SMC_Common_StreetRestorationPopupUI = {}
SMC_Common_StreetRestorationPopupUI.WidgetPanelList = {
  {
    WidgetName = "UMG_StreetRestoration_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StreetRestorationUI/UMG_StreetRestoration_Popup.UMG_StreetRestoration_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StreetRestorationPopupUI/Controller/c_UMG_StreetRestoration_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StreetRestorationPopup
  }
}
return SMC_Common_StreetRestorationPopupUI
