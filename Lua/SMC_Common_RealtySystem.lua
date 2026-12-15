local SMC_Common_RealtySystem = {}
SMC_Common_RealtySystem.WidgetPanelList = {
  {
    WidgetName = "UMG_RealtySystem_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_Main.UMG_RealtySystem_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RealtySystem,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_1",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_2",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_3",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_4",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_F",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    }
  },
  {
    WidgetName = "UMG_RealtySystem_DetailsScreen",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/Details/UMG_RealtySystem_DetailsScreen.UMG_RealtySystem_DetailsScreen_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Details/Controller/c_UMG_RealtySystem_DetailsScreen",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RealtySystemDetailUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    }
  },
  {
    WidgetName = "UMG_RealtySystem_CharacterList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/PDSU/UMG_RealtySystem_CharacterList.UMG_RealtySystem_CharacterList_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Controller/c_UMG_RealtySystem_CharacterList",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_RealtySystem_ListScreen",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/PDSU/UMG_RealtySystem_ListScreen.UMG_RealtySystem_ListScreen_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Controller/c_UMG_RealtySystem_ListScreen",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_RealtySystem_SwitchArea",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_SwitchArea.UMG_RealtySystem_SwitchArea_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_SwitchArea",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    },
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_RealtySystem_RewardScreen",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_RewardScreen_V2.UMG_RealtySystem_RewardScreen_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_RewardScreen",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_RealtySystem_Tip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/PDSU/UMG_RealtySystem_Tip.UMG_RealtySystem_Tip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Common/Controller/c_UMG_RealtySystem_Tip",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_RealtySystem_Popup_Settlement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/PDSU/UMG_RealtySystem_Popup_Settlement_V2.UMG_RealtySystem_Popup_Settlement_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Dispatch/Controller/c_UMG_RealtySystem_Popup_Settlement"
  }
}
SMC_Common_RealtySystem.DynamicWidgetList = {
  {
    ControllerName = "UMG_RealtySystem_Item_Traveling_Salon",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/PDSU/UMG_RealtySystem_Item_Traveling_Salon.UMG_RealtySystem_Item_Traveling_Salon_C",
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Controller/c_UMG_RealtySystem_Item_Traveling_Salon"
  }
}
SMC_Common_RealtySystem.DetailReturnHouseIconInDelay = 0.5
SMC_Common_RealtySystem.LoadIconType = {SysTitleIcon = 1, CurrencyIcon = 2}
SMC_Common_RealtySystem.TopBarBranding = {
  TitleLocID = 1920100015,
  IconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_house.icon_title_house"
}
SMC_Common_RealtySystem.OperationFeedbackType = {
  PurchaseTip = 1,
  PatrolTip = 2,
  StationedTip = 3
}
SMC_Common_RealtySystem.OperationFeedbackTextID = {
  [SMC_Common_RealtySystem.OperationFeedbackType.PurchaseTip] = "\232\180\173\228\185\176\230\136\144\229\138\159",
  [SMC_Common_RealtySystem.OperationFeedbackType.PatrolTip] = "\229\183\161\233\128\187\229\188\128\229\167\139",
  [SMC_Common_RealtySystem.OperationFeedbackType.StationedTip] = "\229\186\151\229\145\152\229\133\165\228\189\143"
}
SMC_Common_RealtySystem.DispatchStatus = {
  NotDispatch = 1,
  Dispatching = 2,
  Dispatched = 3
}
SMC_Common_RealtySystem.RarePathMap = {
  [1] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/Circle/bg_itembg_circle_01.bg_itembg_circle_01",
  [2] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/Circle/bg_itembg_circle_02.bg_itembg_circle_02",
  [3] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/Circle/bg_itembg_circle_03.bg_itembg_circle_03",
  [4] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/Circle/bg_itembg_circle_04.bg_itembg_circle_04",
  [5] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/Circle/bg_itembg_circle_05.bg_itembg_circle_05"
}
SMC_Common_RealtySystem.BottomCentralState = {
  NotFound = 0,
  NotPurchased = 1,
  NotAssigned = 2,
  Assigned = 3
}
SMC_Common_RealtySystem.BottomLandmarkState = {
  NotFound = 0,
  NotPurchased = 1,
  NotDeployed = 2,
  Deploying = 3,
  Deployed = 4
}
SMC_Common_RealtySystem.BottomIntelState = {
  NotFound = 0,
  NotPurchased = 1,
  NotAssigned = 2,
  Assigned = 3
}
SMC_Common_RealtySystem.BottomInteriorState = {
  NotPurchased = 0,
  PurchasedNoButler = 1,
  PurchasedButler = 2
}
SMC_Common_RealtySystem.IntelFragmentProgressFormat = "<S_Yellow36_A>%s</>/%s"
SMC_Common_RealtySystem.EBuyValidationCode = {
  Ok = 0,
  PriceNotEnough = 1,
  InvestConditionNotEnough = 2,
  Both = 3
}
SMC_Common_RealtySystem.EBtnLimitedTextState = {LevelInsufficient = 0, MaxLevel = 1}
SMC_Common_RealtySystem.TextID_LimitedTextLevelInsufficient = 1920100267
SMC_Common_RealtySystem.TextID_LimitedTextMaxLevel = 1920100250
SMC_Common_RealtySystem.ESWBtnPurchased = {Upgrade = 0, LimitedText = 1}
SMC_Common_RealtySystem.EItemEarningsState = {NotPurchased = 0, Purchased = 1}
SMC_Common_RealtySystem.EFragmentItemState = {Locked = 0, Unlocked = 1}
SMC_Common_RealtySystem.TopNavIndex = {
  Landmark = 1,
  PrimaryEstate = 2,
  NearbyEstate = 3,
  IntelEstate = 4
}
SMC_Common_RealtySystem.IntelEstateNavContextId = {
  NotFound = 1,
  NotPurchased = 2,
  NotDispatched = 3,
  Dispatched = 4
}
SMC_Common_RealtySystem.BottomSurroundState = {NotPurchased = 0, Purchased = 1}
SMC_Common_RealtySystem.EDispatchTabType = {DispatchPatrol = 1, IntelZone = 2}
SMC_Common_RealtySystem.DispatchStateToLandmarkState = {
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Empty] = SMC_Common_RealtySystem.BottomLandmarkState.NotDeployed,
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching] = SMC_Common_RealtySystem.BottomLandmarkState.Deploying,
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Reward] = SMC_Common_RealtySystem.BottomLandmarkState.Deployed
}
SMC_Common_RealtySystem.DispatchStateToIntelState = {
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Empty] = SMC_Common_RealtySystem.BottomIntelState.NotAssigned,
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching] = SMC_Common_RealtySystem.BottomIntelState.Assigned,
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Reward] = SMC_Common_RealtySystem.BottomIntelState.Assigned
}
SMC_Common_RealtySystem.LocID = {
  CharacterList_Title = 1920100124,
  NoItemTips = 1920100125,
  NoListScreenItemTips = 1920100277,
  ChoosePatrolTitle = 1920100126,
  ChoosEStationTitle = 1920100127,
  PatrolTeamTitle = 1920100128,
  PatrolRewardTitle = 1920100129,
  StationTitle = 1920100130,
  PatrolTeamFull = 1920100131,
  Patrolling = 1920100132,
  StartPatrol = 1920100133,
  PatrolPopHintTitle = 1920100134,
  PatrolPopHintContent = 1920100135,
  StationReward = 1920100136,
  StartStation = 1920100137,
  StartRemove = 1920100138,
  StationPopHintTitle = 1920100139,
  StationPopHintContent = 1920100140,
  RealtySystem = 1920100141,
  PatrolOverview = 1920100142,
  QuestTitle = 1920100268,
  LevelTitle = 1920100269,
  Quest_1 = 1920100270,
  SwitchAreaSubTitle = 1920100266,
  ZoneLocked = 1920100193,
  DetailSubTitle = 1920100272,
  IntelEstateLockedProperty = 1920100274,
  IntelInvestConditionNotEnough = 1890100016,
  IntelInvestConditionCurrencyNotEnough = 1890100018,
  PatrolTitle = 1920100143,
  StationSubTitle = 1920100144,
  Receive = 1920100145,
  Recall = 1920100146,
  Patrol = 1920100147,
  PatrolLimit = 1920100148,
  PatroledLimit = 1920100149,
  StationSwitch = 1920100150,
  StationAdd = 1920100151,
  StationedMsg = 1920100185,
  StationRemoved = 1920100186,
  RoleItemLevel = 1920100183,
  RequimentCount = 1920100184,
  PatrolLimitInfo = 1920100187,
  PatroledLimitInfo = 1920100188,
  ExtraTag = 1920100189,
  PatrolSucessed = 1920100161,
  StationingState = 1920100194,
  PatrollingState = 1920100195,
  SelfStationState = 1920100196,
  FragmentFull = 1920100250,
  IntelFragmentProgressTitle = 1920100256,
  IntelFragmentGetMethodTitle = 1920100257,
  IntelFragmentGotoBtn = 1920100258,
  IntelFragmentUnlockHint = 1920100255,
  PatrolClaimTips = 1920100275,
  IntelZoneTitle = 1890000058,
  IntelHouseIncomePerMinute = 1890000093
}
SMC_Common_RealtySystem.EDispatchTabTitle = {
  [SMC_Common_RealtySystem.EDispatchTabType.DispatchPatrol] = SMC_Common_RealtySystem.LocID.PatrolTitle,
  [SMC_Common_RealtySystem.EDispatchTabType.IntelZone] = SMC_Common_RealtySystem.LocID.IntelZoneTitle
}
SMC_Common_RealtySystem.IntelFragmentUnlockHintTextFallback = 1920100255
SMC_Common_RealtySystem.IntelFragmentGotoBtnTextFallback = 1920100258
SMC_Common_RealtySystem.ECharacterWorkType = {Patrol = 1, Stationed = 2}
SMC_Common_RealtySystem.ECharacterWorkState = {
  Free = 1,
  Patrol = 2,
  Stationed = 3,
  SelfStationed = 4
}
SMC_Common_RealtySystem.EPatrolStateSort = {
  [SMC_Common_RealtySystem.ECharacterWorkState.Free] = 1,
  [SMC_Common_RealtySystem.ECharacterWorkState.Stationed] = 2,
  [SMC_Common_RealtySystem.ECharacterWorkState.SelfStationed] = 3,
  [SMC_Common_RealtySystem.ECharacterWorkState.Patrol] = 4
}
SMC_Common_RealtySystem.EStationStateSort = {
  [SMC_Common_RealtySystem.ECharacterWorkState.SelfStationed] = 1,
  [SMC_Common_RealtySystem.ECharacterWorkState.Free] = 2,
  [SMC_Common_RealtySystem.ECharacterWorkState.Stationed] = 3,
  [SMC_Common_RealtySystem.ECharacterWorkState.Patrol] = 4
}
SMC_Common_RealtySystem.EPatrolOverviewStateSort = {
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Reward] = 1,
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching] = 2,
  [_SP.CommonEnumType.HouseDispatchTypeEnum.Empty] = 3
}
SMC_Common_RealtySystem.PatrolSmallIcon = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_LandMark_Obtained.T_Navigation_Hud_LandMark_Obtained"
SMC_Common_RealtySystem.StationedSmallIcon = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_RealEstate_Core_OpeningForBusiness.T_Navigation_Hud_RealEstate_Core_OpeningForBusiness"
SMC_Common_RealtySystem.HouseAttrIconPath = {
  [_SP.CommonEnumType.HousePropertyTypeEnum.Famous] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealtySystem/Icon/T_Icon_BuildingQuality.T_Icon_BuildingQuality",
  [_SP.CommonEnumType.HousePropertyTypeEnum.Positive] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealtySystem/Icon/T_Icon_ResidentSatisfaction.T_Icon_ResidentSatisfaction",
  [_SP.CommonEnumType.HousePropertyTypeEnum.Passenger] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealtySystem/Icon/T_Icon_LandValue.T_Icon_LandValue"
}
SMC_Common_RealtySystem.HouseAttrUpIconPath = {
  [_SP.CommonEnumType.HousePropertyTypeEnum.Famous] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealtySystem/Icon/T_Icon_BuildingQuality_Up.T_Icon_BuildingQuality_Up",
  [_SP.CommonEnumType.HousePropertyTypeEnum.Positive] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealtySystem/Icon/T_Icon_ResidentSatisfaction_Up.T_Icon_ResidentSatisfaction_Up",
  [_SP.CommonEnumType.HousePropertyTypeEnum.Passenger] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealtySystem/Icon/T_Icon_LandValue_Up.T_Icon_LandValue_Up"
}
SMC_Common_RealtySystem.HouseTypeToWidgetType = {
  [_SP.CommonEnumType.EnmHouseType.Central] = 1,
  [_SP.CommonEnumType.EnmHouseType.LandMark] = 0,
  [_SP.CommonEnumType.EnmHouseType.Surround] = 2,
  [_SP.CommonEnumType.EnmHouseType.Intel] = 3,
  [_SP.CommonEnumType.EnmHouseType.Interior] = 4
}
SMC_Common_RealtySystem.HouseTypeToWorkType = {
  [_SP.CommonEnumType.EnmHouseType.LandMark] = SMC_Common_RealtySystem.ECharacterWorkType.Patrol,
  [_SP.CommonEnumType.EnmHouseType.Central] = SMC_Common_RealtySystem.ECharacterWorkType.Stationed,
  [_SP.CommonEnumType.EnmHouseType.Intel] = SMC_Common_RealtySystem.ECharacterWorkType.Stationed,
  [_SP.CommonEnumType.EnmHouseType.Interior] = SMC_Common_RealtySystem.ECharacterWorkType.Patrol
}
SMC_Common_RealtySystem.SubRegionIconState = {LandMark = 0, Intel = 1}
SMC_Common_RealtySystem.ZoneHouseTypePriority = {
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Surround] = 1,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Central] = 2,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Landmark] = 3,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Intel] = 4,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Interior] = 5
}
SMC_Common_RealtySystem.ZoneNodeIconState = {
  Normal = 0,
  Landmark = 1,
  Intel = 2,
  Interior = 3
}
SMC_Common_RealtySystem.ZoneNodeIconStateByHouseType = {
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Surround] = SMC_Common_RealtySystem.ZoneNodeIconState.Normal,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Central] = SMC_Common_RealtySystem.ZoneNodeIconState.Normal,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Landmark] = SMC_Common_RealtySystem.ZoneNodeIconState.Landmark,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Intel] = SMC_Common_RealtySystem.ZoneNodeIconState.Intel,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Interior] = SMC_Common_RealtySystem.ZoneNodeIconState.Interior
}
SMC_Common_RealtySystem.SubRegionIconStateByHouseType = {
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Landmark] = SMC_Common_RealtySystem.SubRegionIconState.LandMark,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Intel] = SMC_Common_RealtySystem.SubRegionIconState.Intel,
  [_SP.DataManager.DataEnumTypeConfig.HouseType.Interior] = SMC_Common_RealtySystem.ZoneNodeIconState.Interior
}
SMC_Common_RealtySystem.TextID_HouseName = 1920100152
SMC_Common_RealtySystem.TextID_HouseDesc = 1920100153
SMC_Common_RealtySystem.TextID_AttrUp = 1920100154
SMC_Common_RealtySystem.TextID_PatrolReward = 1920100155
SMC_Common_RealtySystem.TextID_BuyRequirement = 1920100156
SMC_Common_RealtySystem.TextID_Price = 1920100157
SMC_Common_RealtySystem.TextID_PatrolTeam = 1920100158
SMC_Common_RealtySystem.TextID_DispatchReward = 1920100159
SMC_Common_RealtySystem.TextID_RemainTime = 1920100160
SMC_Common_RealtySystem.TextID_Completed = 1920100161
SMC_Common_RealtySystem.TextID_InvestmentIncome = 1920100162
SMC_Common_RealtySystem.TextID_InvestConditionNotEnough = 1890100016
SMC_Common_RealtySystem.TextID_CurrencyNotEnough = 1890100017
SMC_Common_RealtySystem.TextID_InvestCurrencyNotEnough = 1890100018
SMC_Common_RealtySystem.TextID_Buy = 1920100176
SMC_Common_RealtySystem.TextID_Upgrade = 1920100177
SMC_Common_RealtySystem.TextID_Track = 1920100178
SMC_Common_RealtySystem.TextID_CancelTrack = 1920100179
SMC_Common_RealtySystem.TextID_InitialIncome = 1920100180
SMC_Common_RealtySystem.TextID_Stationed = 1920100181
SMC_Common_RealtySystem.TextID_NotSettleIn = 1890000108
SMC_Common_RealtySystem.TextID_SelectAssistant = 1890000104
SMC_Common_RealtySystem.TextID_Efficiency = 1890000101
SMC_Common_RealtySystem.TextID_StationCharacter = 1890000103
SMC_Common_RealtySystem.TextID_NoAssistant = 1890000108
SMC_Common_RealtySystem.TextID_RequimentCount = 1920100184
SMC_Common_RealtySystem.TextID_PatrolLimitInfo = 1920100187
SMC_Common_RealtySystem.TextID_PatroledLimitInfo = 1920100188
SMC_Common_RealtySystem.TextID_RecallConfirmTitle = 1920100191
SMC_Common_RealtySystem.TextID_RecallConfirmContent = 1920100192
SMC_Common_RealtySystem.TextID_HouseLevelSuffix = 1920100276
SMC_Common_RealtySystem.TextID_HouseSingleLevel = 1920100197
SMC_Common_RealtySystem.TextID_PurchaseRatePrefix = 1920100198
SMC_Common_RealtySystem.TextID_AreaPurchaseRate = 1920100254
SMC_Common_RealtySystem.TextID_PurchaseSuccess = 1920100227
SMC_Common_RealtySystem.TextID_PatrolBegun = 1920100228
SMC_Common_RealtySystem.TextID_EmployeeStationed = 1920100229
SMC_Common_RealtySystem.TextID_PatrolReportTitle = 1920100230
SMC_Common_RealtySystem.TextID_PatrolReportClose = 1755100049
SMC_Common_RealtySystem.TextID_PatrolReportAgain = 1920100232
SMC_Common_RealtySystem.TextID_PatrolReportCloseGamepad = 1000002004
SMC_Common_RealtySystem.TextID_DiscoverHouse = 1920100245
SMC_Common_RealtySystem.TextID_LevelUpTitle = 1920100261
SMC_Common_RealtySystem.RewardListItemFormat = 1920100262
SMC_Common_RealtySystem.TextID_PerMinute = 1920100260
SMC_Common_RealtySystem.TextID_PerHour = 1920100259
SMC_Common_RealtySystem.TextID_BuyHouseConfirm = 1925100039
SMC_Common_RealtySystem.InteriorLocID = {
  HomeBrand = 1925100001,
  Renovate = 1925100002,
  Invite = 1925100003,
  Log = 1925100004,
  InvitableCount = 1925100005,
  ButlerService = 1925100006,
  PurchaseReward = 1925100007,
  PurchaseCondition = 1925100008,
  PurchaseSuccess = 1925100009,
  GoHome = 1925100010,
  InviteAction = 1925100011,
  Place = 1925100012,
  Replace = 1925100013,
  Purchase = 1925100268,
  ChapterMoveIn = 1925100014,
  ChapterFurnish = 1925100015,
  ChapterSettle = 1925100016,
  QuestReplaceFurniture = 1925100017,
  QuestCollectFurniture = 1925100018,
  QuestInviteResident = 1925100019,
  QuestLearnButlerSkill = 1925100020,
  QuestReplaceSurface = 1925100021,
  QuestCollectRareFurniture = 1925100022,
  QuestCharInteract = 1925100023,
  QuestUseButlerSkill = 1925100024,
  QuestBuyMediumHouse = 1925100025,
  QuestReplaceRareFurniture = 1925100026,
  QuestCollectFurniture2 = 1925100027,
  QuestInviteResidentTotal = 1925100028,
  QuestUpgradeButlerSkill = 1925100029,
  QuestBuyHouseTotal = 1925100030,
  Visit = 1925100031,
  Leave = 1925100032,
  SetButler = 1925100033,
  NotOwnCharacter = 1925100034,
  IntimacyLevelNotEnough = 1925100035,
  InvitableCountFull = 1925100036,
  OppositeGenderVisited = 1925100037,
  VisitOtherHouseConfirm = 1925100038,
  BuyHouseConfirm = 1925100039,
  LearnedCount = 1925100040,
  NeedQuickNav = 1925100041,
  BackToHouse = 1925100042,
  Furniture = 1925100043,
  LogReward = 1925100044,
  HouseNameInitial = 1925100045,
  HousePropInitial = 1925100046,
  HouseNameS1 = 1925100047,
  HousePropS1 = 1925100048,
  HouseNameM1 = 1925100049,
  HousePropM1 = 1925100050,
  LearnedCount2 = 1925100051,
  LearnedCount3 = 1925100269,
  NextLevelEffect = 1925100052,
  UpgradeNeed = 1925100053,
  Upgrade = 1925100054,
  LearnNeed = 1925100055,
  Learn = 1925100056,
  QuickNav = 1925100057,
  QuickNavShortDesc = 1925100058,
  QuickNavDesc = 1925100059,
  InviteButlerActivateSkill = 1925100267,
  SmallSalon = 1925100060,
  SmallSalonDesc = 1925100061,
  SmallSalonFullDesc = 1925100062,
  MockPractice = 1925100063,
  MockPracticeDesc = 1925100064,
  MockPracticeFullDesc = 1925100065,
  EfficientBattle = 1925100066,
  EfficientBattleDesc = 1925100067,
  EfficientBattleFullDesc = 1925100068,
  BuffDefense = 1925100069,
  BuffDefenseDesc = 1925100070,
  BuffDefenseFullDesc = 1925100071,
  BuffCritRate = 1925100072,
  BuffCritRateDesc = 1925100073,
  BuffCritRateFullDesc = 1925100074,
  BuffCritDamage = 1925100075,
  BuffCritDamageDesc = 1925100076,
  BuffCritDamageFullDesc = 1925100077,
  BuffAttack = 1925100078,
  BuffAttackDesc = 1925100079,
  BuffAttackFullDesc = 1925100080,
  ScheduleOrganize = 1925100081,
  ScheduleOrganizeDesc = 1925100082,
  ScheduleOrganizeFullDesc = 1925100083,
  HorseCare = 1925100084,
  HorseCareDesc = 1925100085,
  HorseCareFullDesc = 1925100086,
  EnergyRetain = 1925100087,
  EnergyRetainDesc = 1925100088,
  EnergyRetainFullDesc = 1925100089,
  IntimacyUp = 1925100090,
  IntimacyUpDesc = 1925100091,
  IntimacyUpFullDesc = 1925100092,
  DailyManage = 1925100093,
  DailyManageDesc = 1925100094,
  DailyManageFullDesc = 1925100095,
  CondAntiqueTotal = 1925100096,
  CondTask = 1925100097,
  CondSchedule = 1925100098,
  CondEnergy = 1925100099,
  CondHorseRace = 1925100100,
  CondIntimacy = 1925100101,
  CondChest = 1925100102,
  CondRidingSkill = 1925100103,
  ChapterReward = 1925100104,
  ChapterRewardDesc = 1925100105,
  Received = 1925100106,
  Receive = 1925100107,
  InProgress = 1925100108,
  Completed = 1925100109,
  RenovationManual = 1925100110,
  SelectCharacter = 1925100111,
  InviteDate = 1925100112
}
SMC_Common_RealtySystem.InteriorSizeTypeTexts = {
  [_SP.DataManager.DataEnumTypeConfig.HouseInteriorSizeType.Small] = "S",
  [_SP.DataManager.DataEnumTypeConfig.HouseInteriorSizeType.Medium] = "M",
  [_SP.DataManager.DataEnumTypeConfig.HouseInteriorSizeType.Large] = "L"
}
SMC_Common_RealtySystem.ECommonPopupType = {
  PurchaseSuccess = 1,
  PatrolBegun = 2,
  EmployeeStationed = 3
}
SMC_Common_RealtySystem.CommonPopup = {
  [SMC_Common_RealtySystem.ECommonPopupType.PurchaseSuccess] = {
    LocID = SMC_Common_RealtySystem.TextID_PurchaseSuccess,
    ActiveWidgetIndex = 0,
    InteriorLocID = SMC_Common_RealtySystem.InteriorLocID.PurchaseSuccess
  },
  [SMC_Common_RealtySystem.ECommonPopupType.PatrolBegun] = {
    LocID = SMC_Common_RealtySystem.TextID_PatrolBegun,
    ActiveWidgetIndex = 1
  },
  [SMC_Common_RealtySystem.ECommonPopupType.EmployeeStationed] = {
    LocID = SMC_Common_RealtySystem.TextID_EmployeeStationed,
    ActiveWidgetIndex = 2
  }
}
SMC_Common_RealtySystem.SwitchAreaHouseIconPos = {
  [1] = {2555, 1320},
  [2] = {2010, 1070},
  [3] = {2180, 670},
  [4] = {2590, 670}
}
SMC_Common_RealtySystem.MapBaseLength = 3200
SMC_Common_RealtySystem.MapBaseWidth = 1800
SMC_Common_RealtySystem.EnumDirection = {
  Top = 1,
  Bottom = 2,
  Left = 3,
  Right = 4
}
SMC_Common_RealtySystem.TrackResultType = {
  Success = 1,
  CurrencyNotEnough = 2,
  AttrNotEnough = 3,
  SystemLocked = 4,
  ServerError = 5,
  IsMaxLevel = 6
}
return SMC_Common_RealtySystem
