local SMC_BW_HuntDetailUI = {}
SMC_BW_HuntDetailUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HuntDetailsUI_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntDetailUI/UMG_HuntDetailsUI_Popup.UMG_HuntDetailsUI_Popup_C",
    ZOrder = 10,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HuntDetailUI/Controller/c_UMG_HuntDetailsUI_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HuntDetailUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_BW_HuntDetailUI
