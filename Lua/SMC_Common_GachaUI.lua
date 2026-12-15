local SMC_Common_GachaUI = {}
SMC_Common_GachaUI.WidgetPanelList = {
  {
    WidgetName = "UMG_GachaUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/Main/UMG_GachaUI_Main.UMG_GachaUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GachaUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_GachaUI_PoolDetail_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/PoolDetailPopup/UMG_GachaUI_PoolDetail_Popup.UMG_GachaUI_PoolDetail_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_PoolDetail_Popup",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_GachaUI_DrawRecord_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/DrawRecordPopup/UMG_GachaUI_DrawRecord_Popup.UMG_GachaUI_DrawRecord_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_DrawRecord_Popup",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_GachaUI_DrawRewards_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/DrawRewardsPopup/UMG_GachaUI_DrawRewards_Popup.UMG_GachaUI_DrawRewards_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_DrawRewards_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_GachaUI.ExchangeStage = {
  GachaTicket = "GachaTicket",
  PaidToBindDiamond = "PaidToBindDiamond"
}
SMC_Common_GachaUI.ShowTitleChrIDs = {
  [1501] = true
}
SMC_Common_GachaUI.ShowTitleItemUIIDs = {
  [11051501] = 1501
}
SMC_Common_GachaUI.LocID = {
  GachaUIMain_Title = 1970000001,
  GetCharacterHint_View = 1970000002,
  GetMotiveHint_View = 1970000003,
  SSRDrawLeft_View = 1970000004,
  NewbieDrawProgress_View = 1011200005,
  DrawCard_Btn = 1970000005,
  ShopExchange_Btn = 1970000006,
  CharacterTrail_Btn = 1970000007,
  CommonCost_View = 1970000008,
  ActiveTag_View = 1970000009,
  NewbieTag_View = 1970000038,
  ActiveCharacterTag_View = 1970000010,
  ActiveWeaponTag_View = 1970000011,
  NormalCharacterTag_View = 1970000012,
  NormalWeaponTag_View = 1970000013,
  CurrencyNotEnough_View = 1970000016,
  PaidToBindDiamondConfirm_View = 1971000039,
  PaidDiamondRechargeConfirm_View = 1971000040,
  BindDiamondNotEnough_View = 1970000017,
  Cash_Title = 1970000018,
  ToBeDevelop = 1970000020,
  SelfSelectTitle = 1970000001,
  SelfSelectLockedTip = 1971000032,
  SelfSelectClaimableTip = 1971000033,
  SelfSelectClaimedTip = 1971000032,
  PoolInfoChanged = 1970000019,
  PoolLocked = 1000012137,
  GachaCD = 1970000030,
  UpTitle = 1970000022,
  DetailTitle = 1970000023,
  UpSubTitle = 1970000024,
  DetailSubTitle = 1970000025,
  GetCharacterHint_White_View = 1971000003,
  GetMotiveHint_White_View = 1971000004,
  GetCharacterHint_Black_View = 1971000001,
  GetMotiveHint_Black_View = 1971000002,
  RolePreview = 1971000005,
  MotivePreview = 1971000006,
  HistoryTitle = 1971000007,
  BagFull_Title = 1000100014,
  BagFull_Content = 1970000035,
  GetUpCharacterHint_White_View = 1971000013,
  GetUpMotiveHint_White_View = 1971000014,
  GetUpCharacterHint_Black_View = 1971000011,
  GetUpMotiveHint_Black_View = 1971000012
}
SMC_Common_GachaUI.EBGDisplayType = {
  None = 0,
  Image = 1,
  Movie = 2,
  Both = 3
}
SMC_Common_GachaUI.AudioStateIDs = {Audio_Mix_On = 30308, Audio_Mix_Off = 30310}
SMC_Common_GachaUI.EPoolType = {
  None = 0,
  Character = 1,
  Motive = 2
}
SMC_Common_GachaUI.EPopType = {Up = 1, Normal = 2}
SMC_Common_GachaUI.EPoolDrawCount = {Single = 1, Multi = 10}
SMC_Common_GachaUI.GachaTypeShare2WidgetInfoPart = {
  [_SP.DataManager.DataEnumTypeConfig.GachaType.Character] = {
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_Bg_NormalCharacter_01"
  },
  [_SP.DataManager.DataEnumTypeConfig.GachaType.Motive] = {
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_Bg_NormalWeapon_01"
  },
  [_SP.DataManager.DataEnumTypeConfig.GachaType.LimitCharacter] = {
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_Bg_LimitCharacter_Common"
  },
  [_SP.DataManager.DataEnumTypeConfig.GachaType.LimitMotive] = {
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_Bg_LimitWeapon_Common"
  },
  [_SP.DataManager.DataEnumTypeConfig.GachaType.Newbie] = {
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GachaUI/Controller/c_UMG_GachaUI_Bg_Newbie_Character_Common"
  }
}
SMC_Common_GachaUI.GachaPoolBgBPPathPart = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/PoolBg/%s.%s_C"
return SMC_Common_GachaUI
