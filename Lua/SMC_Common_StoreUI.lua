local SMC_Common_StoreUI = {}
SMC_Common_StoreUI.WidgetPanelList = {
  {
    WidgetName = "UMG_StoreUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/UMG_StoreUI_Main.UMG_StoreUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUI/Controller/c_UMG_StoreUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StoreUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchaseDetails_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/UMG_PurchaseDetails_Popup.UMG_PurchaseDetails_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUI/Controller/c_UMG_PurchaseDetails_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchaseMethod_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/UMG_PurchaseMethod_Popup.UMG_PurchaseMethod_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUI/Controller/c_UMG_PurchaseMethod_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_StoreUI.ViewModelVariableTable = {}
SMC_Common_StoreUI.ViewModelVariableTable.GamepadVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.GamepadSwitIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_StoreUI.ViewModelVariableTable.PcBoxVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.MobileBoxVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.StoreTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.StoreName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.MonthlyCardVsi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.SubTabListVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.ItemPageVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_ItemTitleName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_IconBoxVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_BtnCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_BtnConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_ItemTypeText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_BuySDKVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_BuyCoinVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_LimitInfoBgSwit = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_LimitTimeIconVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_LimitInfoVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_LimitInfoRichText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_AddBtnState = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_ReduceBtnState = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_MaxBtnState = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_SliderState = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_ConfirmBtnState = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_ItemCountMaxNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_ExchangeItemNumDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_ExchangeItemCost = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_Percent_Exchange = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_IconPrice = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_StoreUI.ViewModelVariableTable.Pop_IconBtnPriceSwit = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
return SMC_Common_StoreUI
