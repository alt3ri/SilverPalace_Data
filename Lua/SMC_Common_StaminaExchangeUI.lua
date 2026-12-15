local SMC_Common_StaminaExchangeUI = {}
SMC_Common_StaminaExchangeUI.TrackCloseType = {
  ButtonClick = 1,
  MoneyExchangeSuccess = 2,
  ItemExchangeSuccess = 3,
  ExitKey = 4
}
SMC_Common_StaminaExchangeUI.TrackSelectedTab = {Money = 1, Item = 2}
SMC_Common_StaminaExchangeUI.WidgetPanelList = {
  {
    WidgetName = "UMG_StaminaExchangeUI_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StaminaExchangeUI/UMG_StaminaExchangeUI_Popup_V2.UMG_StaminaExchangeUI_Popup_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_StaminaExchangeUI/Controller/c_UMG_StaminaExchangeUI_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonStamina,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_StaminaExchangeUI_Redeem_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StaminaExchangeUI/UMG_StaminaExchangeUI_Redeem_Popup.UMG_StaminaExchangeUI_Redeem_Popup_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_StaminaExchangeUI/Controller/c_UMG_StaminaExchangeUI_Redeem_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonStamina
  }
}
return SMC_Common_StaminaExchangeUI
