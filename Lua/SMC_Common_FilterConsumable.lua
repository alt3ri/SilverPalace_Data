local SMC_Common_FilterConsumable = {}
SMC_Common_FilterConsumable.WidgetPanelList = {
  {
    WidgetName = "UMG_FilterConsumable_Popup_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FilterConsumable/UMG_FilterConsumable_Popup_V2.UMG_FilterConsumable_Popup_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FilterConsumable/Controller/c_UMG_FilterConsumable_Popup_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ConsumableFilterUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_FilterConsumable
