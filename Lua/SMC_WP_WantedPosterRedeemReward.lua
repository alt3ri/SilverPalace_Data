local SMC_WP_WantedPosterRedeemReward = {}
SMC_WP_WantedPosterRedeemReward.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_WPU_RedeemPopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterRedeemReward/UMG_BW_WPU_RedeemPopup.UMG_BW_WPU_RedeemPopup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterRedeemReward/Controller/c_UMG_BW_WPU_RedeemPopup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterRedeemRewardUI,
    bBindingDebug = true
  }
}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable = {}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable.ConsumedQuantity = {
  Value = "False",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable.Description = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable.GetTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable.ButtonConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable.ButtonCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable.Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterRedeemReward.ViewModelVariableTable.Consume = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterRedeemReward
