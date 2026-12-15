local SMC_Common_GeneralShopUI = {}
SMC_Common_GeneralShopUI.PurchaseAwardNotifyItemIDs = {
  [33710001] = true,
  [33710002] = true,
  [33710003] = true
}
SMC_Common_GeneralShopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Main_GeneralShopUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ShopsUI/SubModule_GeneralShopUI/UMG_GeneralShopUI_Main_V2.UMG_GeneralShopUI_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ShopsUI/SubModule_GeneralShopUI/Controller/c_UMG_GeneralShopUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonShopUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_GeneralShopUI.LimitTimeIconPath = {
  LimitCycle = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/ShopUI/ShopItem/icon_commodit_cd.icon_commodit_cd",
  LimitOnce = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/ShopUI/ShopItem/icon_commodity_time.icon_commodity_time"
}
return SMC_Common_GeneralShopUI
