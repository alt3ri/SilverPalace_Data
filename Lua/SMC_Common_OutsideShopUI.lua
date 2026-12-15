local SMC_Common_OutsideShopUI = {}
SMC_Common_OutsideShopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BuffShopUI_Settlement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ShopsUI/SubModule_OutsideShopUI/UMG_BuffShopUI_Settlement.UMG_BuffShopUI_Settlement_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ShopsUI/SubModule_OutsideShopUI/Controller/c_UMG_BuffShopUI_Settlement",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.OutsideShopUI
  }
}
SMC_Common_OutsideShopUI.ViewModelVariableTable = {}
SMC_Common_OutsideShopUI.ViewModelVariableTable.SettleSecendTypeVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_OutsideShopUI.ViewModelVariableTable.SettleSecondTypeTitle = {
  Value = "\230\128\157\231\187\180\233\135\141\230\158\132",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_OutsideShopUI.ViewModelVariableTable.SettleFirstTypeTitle = {
  Value = "\231\138\182\230\128\129\230\143\144\229\141\135",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_OutsideShopUI.ViewModelVariableTable.SettleNiagaraVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_OutsideShopUI.ViewModelVariableTable.GamepadVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_OutsideShopUI.ViewModelVariableTable.GamepadKeyBarText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_OutsideShopUI.ViewModelVariableTable.SettleTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_OutsideShopUI
