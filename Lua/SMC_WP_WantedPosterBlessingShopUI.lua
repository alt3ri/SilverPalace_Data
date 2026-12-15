local SMC_WP_WantedPosterBlessingShopUI = {}
SMC_WP_WantedPosterBlessingShopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_WPUI_Shop_Bless",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/UMG_WP_WantedPosterShop.UMG_WP_WantedPosterShop_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/Controller/c_UMG_WP_WantedPosterShop",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBlessingShopUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable = {}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.BlessingDetails = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.BlessingName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.BlessingPrice = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.ShopTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.ViewInspiration = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.LinearColor = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.BondEffect = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.Disable_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterBlessingShopUI.ViewModelVariableTable.Btn_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterBlessingShopUI
