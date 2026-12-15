local SMC_Common_BuffShopUI = {}
SMC_Common_BuffShopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Main_BuffShopUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ShopsUI/SubModule_BuffShopUI/UMG_BuffShopUI_Main_V2.UMG_BuffShopUI_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ShopsUI/SubModule_BuffShopUI/Controller/c_UMG_BuffShopUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BuffShopUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_BuffShopUI.ColorType = {
  ItemSatietyNormal = {
    R = 0.052083,
    G = 0.039261,
    B = 0.013753,
    A = 1
  },
  ItemSatietyWarn = {
    R = 0.450786,
    G = 0.057805,
    B = 0.045186,
    A = 1
  },
  PopUpSatietyNormal = {
    R = 0.863157,
    G = 0.863157,
    B = 0.863157,
    A = 0.8
  },
  PopUpSatietyWarn = {
    R = 0.450786,
    G = 0.057805,
    B = 0.045186,
    A = 0.8
  },
  CheckOutBtnNormal = {
    R = 0.005182,
    G = 0.004777,
    B = 0.004777,
    A = 1
  },
  CheckOutBtnDisable = {
    R = 0.341915,
    G = 0.341915,
    B = 0.341915,
    A = 1
  }
}
SMC_Common_BuffShopUI.LimitTimeIconPath = {
  LimitCycle = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/ShopUI/ShopItem/icon_commodit_cd.icon_commodit_cd",
  LimitOnce = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/ShopUI/ShopItem/icon_commodity_time.icon_commodity_time"
}
return SMC_Common_BuffShopUI
