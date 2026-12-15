local SMC_Common_FilterGem = {}
SMC_Common_FilterGem.WidgetPanelList = {
  {
    WidgetName = "UMG_FilterGem_Popup_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FilterGem/UMG_FilterGem_Popup_V2.UMG_FilterGem_Popup_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FilterGem/Controller/c_UMG_FilterGem_Popup_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GemFilterUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_FilterGem
