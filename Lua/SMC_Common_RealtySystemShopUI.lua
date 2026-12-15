local SMC_Common_RealtySystemShopUI = {}
SMC_Common_RealtySystemShopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_RealtySystem_Shop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/Shop/UMG_RealtySystem_Shop.UMG_RealtySystem_Shop_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Shop/Controller/c_UMG_RealtySystem_Shop"
  },
  {
    WidgetName = "UMG_PurchasePopup_RealtySystem",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/Popup/PurchasePopup/UMG_PurchasePopup_RealtySystem.UMG_PurchasePopup_RealtySystem_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Shop/Controller/c_UMG_RealtySystem_Shop_Purchase"
  }
}
return SMC_Common_RealtySystemShopUI
