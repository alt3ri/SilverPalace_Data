local SMC_Common_BigMonthCardUI = {}
SMC_Common_BigMonthCardUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BigMonthCard",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard.UMG_BigMonthCard_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI
  },
  {
    WidgetName = "UMG_BigMonthCard_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Main.UMG_BigMonthCard_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Main"
  },
  {
    WidgetName = "UMG_BigMonthCard_Mission",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Mission.UMG_BigMonthCard_Mission_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Mission"
  },
  {
    WidgetName = "UMG_BigMonthCard_Buy",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Buy.UMG_BigMonthCard_Buy_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Buy",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_BigMonthCard_Popup_BuyLevel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Popup_BuyLevel.UMG_BigMonthCard_Popup_BuyLevel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Popup_BuyLevel",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_BigMonthCard_WeaponCheck",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_WeaponCheck.UMG_BigMonthCard_WeaponCheck_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_WeaponCheck"
  },
  {
    WidgetName = "UMG_BigMonthCard_StartVX",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_StartVX.UMG_BigMonthCard_StartVX_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_StartVX",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI
  },
  {
    WidgetName = "UMG_BigMonthCard_SecondVX",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_SecondVX.UMG_BigMonthCard_SecondVX_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_SecondVX",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI
  },
  {
    WidgetName = "UMG_BigMonthCard_ObtainItemsUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_ObtainItemsUI.UMG_BigMonthCard_ObtainItemsUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_ObtainItemsUI",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterMotive_BigMonthCardShowCard",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotivePreview/UMG_CharacterMotivePreview_ShowCard.UMG_CharacterMotivePreview_ShowCard_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_CharacterMotive_BigMonthCardShowCard",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_BigMonthCard_Levelup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Levelup.UMG_BigMonthCard_Levelup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_LevelUp"
  }
}
SMC_Common_BigMonthCardUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_BigMonthCard_BpLevel",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_BpLevel.UMG_BigMonthCard_BpLevel_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_BpLevel"
  },
  {
    ControllerName = "UMG_BigMonthCard_Level",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Level.UMG_BigMonthCard_Level_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Level"
  },
  {
    ControllerName = "UMG_BigMonthCard_WeaponBig",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_WeaponBig.UMG_BigMonthCard_WeaponBig_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_WeaponBig"
  },
  {
    ControllerName = "UMG_BigMonthCard_PointList",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_PointList.UMG_BigMonthCard_PointList_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_PointList"
  },
  {
    ControllerName = "UMG_BigMonthCard_Reward",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Reward.UMG_BigMonthCard_Reward_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Reward"
  },
  {
    ControllerName = "UMG_BigMonthCard_Mission_Tab",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Mission_Tab.UMG_BigMonthCard_Mission_Tab_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Mission_Tab"
  },
  {
    ControllerName = "UMG_BigMonthCard_Mission_Item",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Mission_Item.UMG_BigMonthCard_Mission_Item_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Mission_Item"
  },
  {
    ControllerName = "UMG_BigMonthCard_Point",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Point.UMG_BigMonthCard_Point_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Point"
  },
  {
    ControllerName = "UMG_BigMonthCard_Weapon_Item",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Weapon_Item.UMG_BigMonthCard_Weapon_Item_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Weapon_Item"
  },
  {
    ControllerName = "TenReward",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_Reward.UMG_BigMonthCard_Reward_C",
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/c_UMG_BigMonthCard_Reward"
  }
}
SMC_Common_BigMonthCardUI.SubPageInfoList = {
  {
    SlotName = "Slot_Main",
    WidgetName = "UMG_BigMonthCard_Main"
  },
  {
    SlotName = "Slot_Mission",
    WidgetName = "UMG_BigMonthCard_Mission"
  },
  {
    SlotName = "Slot_WeaponCheck",
    WidgetName = "UMG_BigMonthCard_WeaponCheck"
  }
}
SMC_Common_BigMonthCardUI.EPreviewRewardType = {Normal = 1, High = 2}
SMC_Common_BigMonthCardUI.IsFakeData = false
SMC_Common_BigMonthCardUI.EnmBigMonthCardGrade = {
  ENM_BIG_MONTH_CARD_GRADE_NONE = 0,
  ENM_BIG_MONTH_CARD_GRADE_PAID = 1,
  ENM_BIG_MONTH_CARD_GRADE_PRIME = 2
}
SMC_Common_BigMonthCardUI.EPageType = {
  Reward = 1,
  Mission = 2,
  WeaponCheck = 3
}
SMC_Common_BigMonthCardUI.TrackSource = {
  Unknown = 0,
  BigWorldActivityButton = 1,
  MainMenuActivityButton = 2,
  StoreActivityButton = 3
}
SMC_Common_BigMonthCardUI.TrackSourceByPreviousGroup = {
  MainHUD_BigWorld = SMC_Common_BigMonthCardUI.TrackSource.BigWorldActivityButton,
  MainHUD_MainMenu = SMC_Common_BigMonthCardUI.TrackSource.MainMenuActivityButton,
  StoreUI = SMC_Common_BigMonthCardUI.TrackSource.StoreActivityButton
}
return SMC_Common_BigMonthCardUI
