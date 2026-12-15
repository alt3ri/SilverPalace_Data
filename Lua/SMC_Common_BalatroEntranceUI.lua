local SMC_Common_BalatroEntranceUI = {}
SMC_Common_BalatroEntranceUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Balatro_OutsideTheGame_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_OutsideTheGame_V2.UMG_Balatro_OutsideTheGame_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BalatroEntranceUI/Controller/c_UMG_Balatro_OutsideTheGame_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BalatroEntranceUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block
  },
  {
    WidgetName = "UMG_Balatro_DifficultySelect_Main_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_DifficultySelect_Main_V2.UMG_Balatro_DifficultySelect_Main_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_BalatroEntranceUI/Controller/c_UMG_Balatro_DifficultySelect_Main_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BalatroEntranceUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_Balatro_DifficultySelect_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_DifficultySelect_V2.UMG_Balatro_DifficultySelect_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_BalatroEntranceUI/Controller/c_UMG_Balatro_DifficultySelect_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BalatroEntranceUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_Balatro_BattlePass_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_BattlePass.UMG_Balatro_BattlePass_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_BalatroEntranceUI/Controller/c_UMG_Balatro_BattlePass_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BalatroEntranceUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_BalatroEntranceUI.LocIDs = {
  Title = 0,
  Subtitle = 1690000001,
  EntryItem1Name = 1690000063,
  EntryItem2Name = 1690000151,
  EntryItem3Name = 1690000152,
  EntryAccess_BattlePass_Name = 1690000152,
  EntryAccess_Shop_Name = 1690000153,
  EntryItem_Text_Unlock = 0,
  EntryItem_Text_QuitMidGame = 1690000067,
  EntryItem_Text_InProgress = 1011400006,
  EntryItem_Text_TipComingSoon = 1690000150,
  EntryItem_Text_ComingSoonHint = 1890000142,
  EntryItem_Text_Lock = 0,
  EntryItem_Text_ProgressFormat = 1690000064,
  EntryItem_BtnSettlement = 1690000065,
  EntryItem_BtnContinueChallenge = 1690000066,
  DifficultySelect_Title = 1690000062,
  CharacterUnlockDescFallback = 1011220014,
  DifficultySelect_DifficultyNameFormat = 1690000074,
  DifficultySelect_TextRoundTitle = 1690000070,
  DifficultySelect_RewardFirstClear = 1690000071,
  DifficultySelect_RewardRepeat = 1690000072,
  DifficultySelect_EnergyCostFormat = 1690000073,
  DifficultySelect_FunctionTipFormat = 1690000068,
  DifficultySelect_FunctionTip_EndOfRun = 1690000168,
  DifficultySelect_BtnStartChallenge = 1690000076,
  DifficultySelect_BtnContinueGame = 1690000069,
  DifficultySelect_BtnSettlement = 1690000065,
  DifficultySelect_BtnDifficultySelect = 1690000184,
  Banner_NewDifficultyUnlocked = 1690000075,
  Toast_LockedDifficulty = 1690000092,
  Toast_LockedDifficulty_IntelCenterLevel = 1690000103,
  Toast_HasUnFinishedRun_OnSwitch = 1690000067,
  Toast_StaminaInsufficient = 0,
  Dialog_SettlementTitle = 1690000101,
  Dialog_SettlementContent = 1690000080,
  BattlePass_Title = 1690000152,
  BattlePass_KnowledgeLevel = 1697000011,
  DifficultySelect_RoomEffect_Title = 1690000158,
  DifficultySelect_BtnLimitedText = 1690000092,
  DifficultySelect_TurnInfo_Title = 1690000070,
  DifficultySelect_BonusInfo_Title = 1690000161,
  Tag_NightmareName = 0
}
SMC_Common_BalatroEntranceUI.AudioIDs = {
  Audio_EnterEntry = 0,
  Audio_OpenDifficultySelect = 0,
  Audio_SelectDifficulty = 0,
  Audio_StartChallenge = 0,
  Audio_ContinueChallenge = 0,
  Audio_Settlement = 0
}
SMC_Common_BalatroEntranceUI.FeatureKey = "Balatro"
return SMC_Common_BalatroEntranceUI
