local SMC_WPS_BioproofingProducts = {}
SMC_WPS_BioproofingProducts.WidgetPanelList = {
  {
    WidgetName = "UMG_BionicsPopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_BioproofingProducts/UMG_BW_WPUI_BioproofingProductsPopup.UMG_BW_WPUI_BioproofingProductsPopup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_BioproofingProducts/Controller/c_UMG_BW_WPUI_BioproofingProductsPopup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_BionicsShop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_BioproofingProducts/UMG_BW_WPUI_Shop_BioproofingProducts.UMG_BW_WPUI_Shop_BioproofingProducts_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_BioproofingProducts/Controller/c_UMG_BW_WPUI_Shop_BioproofingProducts",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBionicsShopUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable = {}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Top_Txt_ShopName = {
  Value = "False",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Top_Txt_ViewDetails = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Txt_CurItemName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Txt_LvInfo = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Txt_CurItemDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Txt_CurSeleListTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Txt_Btn_Confirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Txt_Btn_Tips_Cost = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.ImgCostVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Top_ViewDetails_Btn_HoverVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.PopUp_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.PopUp_Content = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.PopUp_BtnCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.PopUp_BtnConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.PopUp_BtnConfirm_EnableVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.PopUp_BtnConfirm_DisEnableVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.PopUp_BtnConfirm_Enable = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.GamepadVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Swit_Txt_Btn_Confirm = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WPS_BioproofingProducts.ViewModelVariableTable.Btn_Confirm_Enabled = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
return SMC_WPS_BioproofingProducts
