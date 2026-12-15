local SMC_Common_SpecialShopUI = {}
SMC_Common_SpecialShopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Main_SpecialShopUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ShopsUI/SubModule_SpecialShopUI/UMG_SpecialShopUI_Main.UMG_SpecialShopUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ShopsUI/SubModule_SpecialShopUI/Controller/c_UMG_SpecialShopUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SpecialShopUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_SpecialShopUI.LimitTimeIconPath = {
  LimitCycle = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/ShopUI/ShopItem/icon_commodit_cd.icon_commodit_cd",
  LimitOnce = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/ShopUI/ShopItem/icon_commodity_time.icon_commodity_time"
}
return SMC_Common_SpecialShopUI
