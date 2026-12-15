local SMC_BW_HuntBillboardUI = {}
SMC_BW_HuntBillboardUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HuntBillboardUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntBillboardUI/UMG_HuntBillboardUI_Main.UMG_HuntBillboardUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HuntBillboardUI/Controller/c_UMG_HuntBillboardUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HuntBillboardUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_BW_HuntBillboardUI
