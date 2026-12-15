local SMC_Common_ItemExchangeUI = {}
SMC_Common_ItemExchangeUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Common_Popup_ItemExchange",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_Popup_ItemExchange.UMG_Common_Popup_ItemExchange_C",
    ZOrder = 3,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    LuaFile = "Module/CommonSubModule/SubModule_ItemExchangeUI/Controller/c_UMG_Common_Popup_ItemExchange",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ItemExchange
  },
  {
    WidgetName = "UMG_ItemExchangeUI_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemExchangeUI/UMG_ItemExchangeUI_Popup.UMG_ItemExchangeUI_Popup_C",
    ZOrder = 3,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    LuaFile = "Module/CommonSubModule/SubModule_ItemExchangeUI/Controller/c_UMG_ItemExchangeUI_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ItemExchange
  },
  {
    WidgetName = "UMG_Common_Popup_TreasuresPurchase",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_Popup_TreasuresPurchase.UMG_Common_Popup_TreasuresPurchase_C",
    ZOrder = 3,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    LuaFile = "Module/CommonSubModule/SubModule_ItemExchangeUI/Controller/c_UMG_Common_Popup_TreasuresPurchase",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ItemExchange
  }
}
SMC_Common_ItemExchangeUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_ItemExchangeUI_Item",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemExchangeUI/UMG_ItemExchangeUI_Item.UMG_ItemExchangeUI_Item_C",
    LuaFile = "Module/CommonSubModule/SubModule_ItemExchangeUI/Controller/c_UMG_ItemExchangeUI_Item"
  }
}
return SMC_Common_ItemExchangeUI
