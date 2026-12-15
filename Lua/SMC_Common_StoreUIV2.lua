local SMC_Common_StoreUIV2 = {}
SMC_Common_StoreUIV2.TitleLocID = 1010700152
SMC_Common_StoreUIV2.ChargeTypeGoodsConfig = {
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.StoreItem] = {
    GoodsBoxType = "Item",
    WidgetName = "UMG_StoreUI_Exchange_List"
  },
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift] = {
    GoodsBoxType = "Gift",
    WidgetName = "UMG_StoreUI_Present_List"
  },
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney] = {
    GoodsBoxType = "ChargeMoney",
    WidgetName = "UMG_StoreUI_Recharge_List"
  },
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond] = {GoodsBoxType = "Recommend", WidgetName = nil},
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.MonthCard] = {GoodsBoxType = "MonthCard", WidgetName = nil},
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.CumulativeSignGift] = {
    GoodsBoxType = "CumulativeSignGift",
    WidgetName = "UMG_CumulativeSignGiftUI_Main"
  },
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.CumulativePurchaseReward] = {GoodsBoxType = "PassCombo", WidgetName = nil}
}
SMC_Common_StoreUIV2.ChargeTypeToTabOwnerSystemMap = {
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.StoreItem] = "ItemGoodsSys",
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift] = "GiftGoodsSys",
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney] = "RechargeGoodsSys",
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond] = "RecommendSystem",
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.CumulativeSignGift] = "CumulativeSignGiftStoreUI"
}
SMC_Common_StoreUIV2.ChargeTypeToRecommendSubSystemMap = {
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.MonthCard] = "MonthCardSys",
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.CumulativePurchaseReward] = "PassComboSys",
  [_SP.DataManager.DataEnumTypeConfig.ChargeType.RecommendGift] = "RecommendPresentSys"
}
SMC_Common_StoreUIV2.UtilLocalizationText = {
  Permanent = 1030000221,
  SoldOut = 1010700228,
  Owned = 1010700229,
  TakenDown = 1040500106,
  NotAvailable = 1010700201,
  Free = 1010700202,
  PurchaseLimit = 1010700207,
  NotEnoughCurrency = 1010700080,
  LastTimeDayHour = 1010700244,
  LastTimeHourMin = 1010700245,
  LastTimeMinSec = 1010700246,
  LastTimeSec = 1010700247
}
SMC_Common_StoreUIV2.LimitTypeToTextIdMap = {
  [_SP.DataManager.DataEnumTypeConfig.StoreLimitType.Daily] = 1010700203,
  [_SP.DataManager.DataEnumTypeConfig.StoreLimitType.Weekly] = 1010700204,
  [_SP.DataManager.DataEnumTypeConfig.StoreLimitType.Monthly] = 1010700205,
  [_SP.DataManager.DataEnumTypeConfig.StoreLimitType.Forever] = 1010700206,
  [_SP.DataManager.DataEnumTypeConfig.StoreLimitType.Activity] = 1010700207
}
SMC_Common_StoreUIV2.RequirementTypeToTextIdMap = {
  [_SP.DataManager.DataEnumTypeConfig.StoreRequirementType.PlayerLv] = 1010700224,
  [_SP.DataManager.DataEnumTypeConfig.StoreRequirementType.CharacterOwned] = 1010700225,
  [_SP.DataManager.DataEnumTypeConfig.StoreRequirementType.AccumulateItem] = 1010700226
}
SMC_Common_StoreUIV2.PayLimitErrorCodeTransTab = {
  [40016] = 1010700094,
  [40013] = 1010700095,
  [40019] = 1010700120,
  [40011] = 1010700096,
  [40014] = 1010700096,
  [40017] = 1010700096,
  [40001] = 1010700098,
  [40020] = 1010700098,
  [40015] = 1010700099,
  [40012] = 1010700100,
  [40018] = 1010700121
}
SMC_Common_StoreUIV2.DefaultBgWBPName = "CommonBg_1"
SMC_Common_StoreUIV2.GoodsClickPopupCD = 1
SMC_Common_StoreUIV2.GoodsPopupPendingTimeout = 5
SMC_Common_StoreUIV2.RecommendSubStoreRefreshIntervel = 5
SMC_Common_StoreUIV2.WidgetPanelList = {
  {
    WidgetName = "UMG_StoreUI_Main_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/UMG_StoreUI_Main_V2.UMG_StoreUI_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_Main_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StoreUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_StoreUI_Present_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/UMG_StoreUI_Present_List.UMG_StoreUI_Present_List_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_Present_List"
  },
  {
    WidgetName = "UMG_StoreUI_Recharge_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/UMG_StoreUI_Recharge_List.UMG_StoreUI_Recharge_List_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_Recharge_List"
  },
  {
    WidgetName = "UMG_StoreUI_Exchange_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/UMG_StoreUI_Exchange_List.UMG_StoreUI_Exchange_List_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_Exchange_List"
  },
  {
    WidgetName = "UMG_CumulativeSignGiftUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CumulativeSignGiftUI/UMG_CumulativeSignGiftUI_Main.UMG_CumulativeSignGiftUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_CumulativeSignGiftUI_Main"
  },
  {
    WidgetName = "MonthCard_Main_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MonthCardUI/UMG_MonthCard_Main_MallUI.UMG_MonthCard_Main_MallUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_MonthCard_Main_MallUI_V2"
  },
  {
    WidgetName = "UMG_StoreUI_PassCombo_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PassCombo/UMG_StoreUI_PassCombo_Main.UMG_StoreUI_PassCombo_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_PassCombo_Main"
  },
  {
    WidgetName = "UMG_StoreUI_RecommendedPresent_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/RecommendedPresent/UMG_StoreUI_RecommendedPresent_Main.UMG_StoreUI_RecommendedPresent_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_RecommendedPresent_Main"
  }
}
SMC_Common_StoreUIV2.DynamicWidgetList = {
  {
    ControllerName = "PropItem1",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MonthCardUI/UMG_MonthCard_PropItem_MallUI.UMG_MonthCard_PropItem_MallUI_C",
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_MonthCard_PropItem_MallUI",
    WidgetNameInWidgetTree = "PropItem1",
    RewardType = 1
  },
  {
    ControllerName = "PropItem2",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MonthCardUI/UMG_MonthCard_PropItem_MallUI.UMG_MonthCard_PropItem_MallUI_C",
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_MonthCard_PropItem_MallUI",
    WidgetNameInWidgetTree = "PropItem2",
    RewardType = 2
  },
  {
    ControllerName = "Button_BattlePass",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PassCombo/UMG_StoreUI_PassCombo_Button.UMG_StoreUI_PassCombo_Button_C",
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_PassCombo_Button",
    WidgetNameInWidgetTree = "Button_BattlePass",
    ButtonType = 1
  },
  {
    ControllerName = "Button_MonthCard",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PassCombo/UMG_StoreUI_PassCombo_Button.UMG_StoreUI_PassCombo_Button_C",
    LuaFile = "Module/CommonSubModule/SubModule_StoreUIV2/Controller/c_UMG_StoreUI_PassCombo_Button",
    WidgetNameInWidgetTree = "Button_MonthCard",
    ButtonType = 2
  }
}
SMC_Common_StoreUIV2.EMonthlyCardRewardType = {Once = 1, Daily = 2}
return SMC_Common_StoreUIV2
