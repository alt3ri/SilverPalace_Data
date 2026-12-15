local SMC_WP_WantedPosterGemShopUI = {}
SMC_WP_WantedPosterGemShopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_WantedPosterGemShop",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/UMG_WP_WantedPosterShop.UMG_WP_WantedPosterShop_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/Controller/c_UMG_WP_WantedPosterShop",
    SystemName = nil,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterGemShopUI,
    bExclusiveInput = false,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_WP_WantedPosterGemShopUI
