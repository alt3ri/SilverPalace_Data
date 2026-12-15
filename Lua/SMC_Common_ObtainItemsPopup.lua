local SMC_Common_ObtainItemsPopup = {}
SMC_Common_ObtainItemsPopup.WidgetPanelList = {
  {
    WidgetName = "UMG_Common_ObtainItemsUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ObtainItemsPopup/UMG_Common_ObtainItemsUI.UMG_Common_ObtainItemsUI_C",
    ZOrder = 3,
    LuaFile = "Module/CommonSubModule/SubModule_ObtainItemsPopup/Controller/c_UMG_Common_ObtainItemsUI",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ObtainItems,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true
  }
}
SMC_Common_ObtainItemsPopup.AudioIDs = {14035}
SMC_Common_ObtainItemsPopup.ViewModelVariableTable = {}
SMC_Common_ObtainItemsPopup.ViewModelVariableTable.GetItemText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ObtainItemsPopup.ViewModelVariableTable.ClickCloseText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ObtainItemsPopup.ViewModelVariableTable.ListWidth = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_ObtainItemsPopup.ViewModelVariableTable.ListHeight = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
return SMC_Common_ObtainItemsPopup
