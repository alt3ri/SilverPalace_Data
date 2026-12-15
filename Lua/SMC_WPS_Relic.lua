local SMC_WPS_Relic = {}
SMC_WPS_Relic.WidgetPanelList = {
  {
    WidgetName = "UMG_RelicShop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_Relic/UMG_BW_WPUI_Shop_Relic.UMG_BW_WPUI_Shop_Relic_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_Relic/Controller/c_UMG_BW_WPUI_Shop_Relic",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterRelicShopUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_WPS_Relic.ViewModelVariableTable = {}
SMC_WPS_Relic.ViewModelVariableTable.Top_Txt_ShopName = {
  Value = "False",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_Relic.ViewModelVariableTable.Top_Txt_ViewDetails = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_Relic.ViewModelVariableTable.Txt_CurItemName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_Relic.ViewModelVariableTable.Txt_CurItemDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_Relic.ViewModelVariableTable.Txt_Btn_Confirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_Relic.ViewModelVariableTable.Txt_Btn_Tips_Cost = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WPS_Relic.ViewModelVariableTable.ImgCostVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WPS_Relic.ViewModelVariableTable.Top_ViewDetails_Btn_HoverVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WPS_Relic.ViewModelVariableTable.Swit_Txt_Btn_Confirm = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WPS_Relic.ViewModelVariableTable.Btn_Confirm_Enabled = {
  Value = true,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
return SMC_WPS_Relic
