local SMC_Common_IntelCenter_SettlementUI = {}
SMC_Common_IntelCenter_SettlementUI.GameplayProxyClassList = {
  {
    Name = "HorseRace",
    ClassPath = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/GameplayProxy/IntelGameplayProxy_HorseRace"
  }
}
SMC_Common_IntelCenter_SettlementUI.SettlementStepClassList = {
  {
    Name = "IntelSettlementCommonStep",
    ClassPath = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementCommonStep"
  },
  {
    Name = "IntelSettlementReplayAwardStep",
    ClassPath = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementReplayAwardStep"
  },
  {
    Name = "IntelSettlementRewardStep",
    ClassPath = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementRewardStep"
  }
}
SMC_Common_IntelCenter_SettlementUI.SettlementFlowInputSource = "IntelCenterSettlementFlow"
SMC_Common_IntelCenter_SettlementUI.SettlementFlowSubModuleLoadSource = "IntelCenterSettlementFlow"
SMC_Common_IntelCenter_SettlementUI.SettlementCommonFrameWidgetName = "UMG_IntelCenter_Settlement_CommonFrame"
SMC_Common_IntelCenter_SettlementUI.SettlementCommonSlotBindings = {
  {
    Slot = "Slot_Bg",
    Field = "Slot_Bg_Widget"
  },
  {
    Slot = "Slot_Title",
    Field = "Slot_Title_Widget"
  },
  {
    Slot = "Slot_Subtitle",
    Field = "Slot_Subtitle_Widget"
  },
  {
    Slot = "Slot_Content",
    Field = "Slot_Content_Widget"
  },
  {
    Slot = "Slot_Btn",
    Field = "Slot_Btn_Widget"
  },
  {
    Slot = "Slot_CloseBtn",
    Field = "Slot_CloseBtn_Widget"
  },
  {
    Slot = "Slot_Fg",
    Field = "Slot_Fg_Widget"
  }
}
SMC_Common_IntelCenter_SettlementUI.SettlementRewardBadgeType = {None = 0, FirstClear = 1}
SMC_Common_IntelCenter_SettlementUI.WidgetPanelList = {
  {
    WidgetName = "UMG_IntelCenter_Settlement_CommonFrame",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/UMG_IntelCenter_Settlement_CommonFrame.UMG_IntelCenter_Settlement_CommonFrame_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_CommonFrame"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_Btn_Complete_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Btn/UMG_IntelCenter_Settlement_Btn_Complete_Common.UMG_IntelCenter_Settlement_Btn_Complete_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_Btn_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_Btn_Interrupt_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Btn/UMG_IntelCenter_Settlement_Btn_Interrupt_Common.UMG_IntelCenter_Settlement_Btn_Interrupt_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_Btn_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_CloseBtn_Complete_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/CloseBtn/UMG_IntelCenter_Settlement_CloseBtn_Complete_Common.UMG_IntelCenter_Settlement_CloseBtn_Complete_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_CloseBtn_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_CloseBtn_Interrupt_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/CloseBtn/UMG_IntelCenter_Settlement_CloseBtn_Interrupt_Common.UMG_IntelCenter_Settlement_CloseBtn_Interrupt_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_CloseBtn_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_ReplayAward_Complete_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Content/UMG_IntelCenter_Settlement_ReplayAward_Complete_Common.UMG_IntelCenter_Settlement_ReplayAward_Complete_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_ReplayAward_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_ReplayAward_Interrupt_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Content/UMG_IntelCenter_Settlement_ReplayAward_Interrupt_Common.UMG_IntelCenter_Settlement_ReplayAward_Interrupt_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_ReplayAward_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_Reward_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Content/UMG_IntelCenter_Settlement_Reward_Common.UMG_IntelCenter_Settlement_Reward_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_Reward_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_Title_Complete_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Top/UMG_IntelCenter_Settlement_Title_Complete_Common.UMG_IntelCenter_Settlement_Title_Complete_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_Title_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_Settlement_Title_Interrupt_Common",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Top/UMG_IntelCenter_Settlement_Title_Interrupt_Common.UMG_IntelCenter_Settlement_Title_Interrupt_Common_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement_Title_Common"
  },
  {
    WidgetName = "UMG_IntelCenter_CompleteSettlement_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IntelSettlementUI,
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/UMG_IntelCenter_CompleteSettlement_V2.UMG_IntelCenter_CompleteSettlement_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement"
  },
  {
    WidgetName = "UMG_IntelCenter_InterruptSettlement_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IntelSettlementUI,
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/UMG_IntelCenter_InterruptSettlement_V2.UMG_IntelCenter_InterruptSettlement_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_IntelCenter_Settlement"
  },
  {
    WidgetName = "UMG_Balatro_InGameInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Item/UMG_Balatro_InGameInfo.UMG_Balatro_InGameInfo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_Balatro_InGameInfo"
  },
  {
    WidgetName = "UMG_Balatro_Subtitle",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Subtitle/UMG_Balatro_Subtitle.UMG_Balatro_Subtitle_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_Balatro_Subtitle"
  },
  {
    WidgetName = "UMG_Balatro_Subtitle_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Subtitle/UMG_Balatro_Subtitle_V2.UMG_Balatro_Subtitle_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_Balatro_Subtitle_V2"
  },
  {
    WidgetName = "UMG_Balatro_Bg_Complete",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Bg/UMG_Balatro_Bg_Complete.UMG_Balatro_Bg_Complete_C",
    ZOrder = 0
  },
  {
    WidgetName = "UMG_Balatro_Bg_Interrupt",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Bg/UMG_Balatro_Bg_Interrupt.UMG_Balatro_Bg_Interrupt_C",
    ZOrder = 0
  },
  {
    WidgetName = "UMG_CoffeeMake_Settlement_Info",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/Settlement/UMG_CoffeeMake_Settlement_Info.UMG_CoffeeMake_Settlement_Info_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_CoffeeMake_Settlement_Info"
  },
  {
    WidgetName = "UMG_Coffee_Subtitle",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Subtitle/UMG_Coffee_Subtitle.UMG_Coffee_Subtitle_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/Controller/c_UMG_Coffee_Subtitle"
  },
  {
    WidgetName = "UMG_Coffee_Bg_Complete",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Bg/UMG_Coffee_Bg_Complete.UMG_Coffee_Bg_Complete_C",
    ZOrder = 0
  },
  {
    WidgetName = "UMG_Coffee_Bg_Interrupt",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Settlement/Bg/UMG_Coffee_Bg_Interrupt.UMG_Coffee_Bg_Interrupt_C",
    ZOrder = 0
  }
}
SMC_Common_IntelCenter_SettlementUI.NamedSlotBindings = {
  {
    Slot = "SPNamedSlot_InGameInfo",
    Field = "Slot_InGameInfo_Widget"
  },
  {
    Slot = "SPNamedSlot_Subtitle",
    Field = "Slot_Subtitle_Widget"
  },
  {
    Slot = "SPNamedSlot_Bg",
    Field = "Slot_Bg_Widget"
  }
}
SMC_Common_IntelCenter_SettlementUI.LocIDs = {
  Settlement_ReplayAwardTitle = 1890210286,
  Settlement_TitleDone = 1690000120,
  Settlement_TitleInterrupt = 1690000121,
  Settlement_ClosePrompt = 1690000108,
  Settlement_ClosePromptInputKey = 1000001001,
  Settlement_ClosePromptInputText = 1910000285,
  Settlement_ButtonDark1InputKey = 1000001002,
  Settlement_ButtonDark2InputKey = 1000001003,
  Settlement_ButtonLight1InputKey = 1000001004,
  Settlement_DifficultyFormat = 1690000122,
  Settlement_TitleDone_Coffee = 1890210281,
  Settlement_TitleInterrupt_Coffee = 1890210282,
  Settlement_StaminaCostSufficient = 1010600024,
  Settlement_StaminaCostInsufficient = 1010600025,
  InGameInfo_HighestScoreTitle = 1690000116,
  InGameInfo_CommonHandTitle = 1690000117,
  InGameInfo_JokerCombosTitle = 1690000118,
  InGameInfo_Bonus_Title = 1697000011,
  Reward_WinReward = 0,
  Reward_HandsRemaining = 0,
  Reward_Interest = 0,
  Reward_Joker_Format = 0,
  CliamReward_Refresh_BoxNum_Format = 0,
  CliamReward_Refresh_StaminaCost_Format = 0,
  CoffeeMake_Info_Title = 1890210269,
  CoffeeMake_Info_LeftTitle = 1890210266,
  CoffeeMake_Info_RightTitle = 1890210267,
  CoffeeMake_Subtitle_Title = 1890210269
}
SMC_Common_IntelCenter_SettlementUI.StaminaCostRichTextIconID = "Icon_Stamina_IntelCenter"
SMC_Common_IntelCenter_SettlementUI.LocIDTable = {
  Hint_Complete = 1690000124,
  Hint_Incomplete = 1690000125,
  BtnLeft_Skip = 1690000126,
  BtnLeft_SkipAndExit = 1690000127,
  BtnLeft_Restart = 1690000128,
  BtnRight_Claim = 1690000167,
  BtnRight_Exit = 1690000130,
  StaminaInsufficient = 1690000102,
  Hint_Complete_Coffee = 1890210283,
  Hint_Incomplete_Coffee = 1890210284
}
SMC_Common_IntelCenter_SettlementUI.AudioIDs = {
  Audio_OpenCompleteSettlement = 0,
  Audio_OpenInterruptSettlement = 0,
  Audio_ClaimReward_BoxNumChange = 0
}
SMC_Common_IntelCenter_SettlementUI.FeatureKey = "Balatro"
SMC_Common_IntelCenter_SettlementUI.FeatureKeyCoffee = nil
return SMC_Common_IntelCenter_SettlementUI
