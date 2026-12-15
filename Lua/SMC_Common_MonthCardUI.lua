local SMC_Common_MonthCardUI = {}
SMC_Common_MonthCardUI.WidgetPanelList = {
  {
    WidgetName = "UMG_MonthCard_ClaimPopup_MallUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MonthCardUI/UMG_MonthCard_ClaimPopup_MallUI.UMG_MonthCard_ClaimPopup_MallUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MonthCardUI/Controller/c_UMG_MonthCard_ClaimPopup_MallUI",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MonthCardReward,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "MonthCard_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MonthCardUI/UMG_MonthCard_Main_MallUI.UMG_MonthCard_Main_MallUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MonthCardUI/Controller/c_UMG_MonthCard_Main_MallUI",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "MonthCard_RulesPopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MonthCardUI/UMG_MonthCard_RulesPopup_MallUI.UMG_MonthCard_RulesPopup_MallUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MonthCardUI/Controller/c_UMG_MonthCard_RulesPopup_MallUI",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MonthCardRules,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_MonthCardUI.ViewModelVariableTable = {}
SMC_Common_MonthCardUI.ViewModelVariableTable.RemainingDays = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Date = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Days = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_TitleName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_RuleDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_ReceiveDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_RemainingDays = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_RemainingDaysNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_RemainingDaysUnit = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_TotalGainsDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_LabelSwitIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_PurchaseText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Rules_Content = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Rules_BtnConfirmText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Rules_BtnCancelVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_Prop_Tips1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_Prop_Tips2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_Prop_Num1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_Prop_Num2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MonthCardUI.ViewModelVariableTable.PropItemVisi1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MonthCardUI.ViewModelVariableTable.PropItemVisi2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Store_Achievable = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MonthCardUI.ViewModelVariableTable.Skip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_MonthCardUI
