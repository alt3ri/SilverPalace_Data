local SMC_Common_Balatro = {}
SMC_Common_Balatro.WidgetPanelList = {
  {
    WidgetName = "UMG_Balatro_Run",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_Run.UMG_Balatro_Run_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_Run",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Balatro_UsageSelection",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_UsageSelection.UMG_Balatro_UsageSelection_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_UsageSelection",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Balatro
  },
  {
    WidgetName = "UMG_Balatro_Shop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_Shop.UMG_Balatro_Shop_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_Shop",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Balatro,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Balatro_HandRecord",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_HandRecord.UMG_Balatro_HandRecord_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_HandRecord",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block
  },
  {
    WidgetName = "UMG_Balatro_View",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_View.UMG_Balatro_View_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_View"
  },
  {
    WidgetName = "UMG_Balatro_HandExplanation",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/Item/UMG_Balatro_HandExplanation.UMG_Balatro_HandExplanation_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_HandExplanation"
  },
  {
    WidgetName = "UMG_Balatro_HandLevelUp",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_HandLevelUp.UMG_Balatro_HandLevelUp_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_HandLevelUp"
  },
  {
    WidgetName = "UMG_Balatro_RoundStart",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_RoundStart.UMG_Balatro_RoundStart_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/LQ0/Controller/c_UMG_Balatro_RoundStart"
  },
  {
    WidgetName = "UMG_Balatro_OpponentScore",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_OpponentScore.UMG_Balatro_OpponentScore_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_OpponentScore"
  },
  {
    WidgetName = "UMG_Balatro_ChallengeVictory",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_ChallengeVictory.UMG_Balatro_ChallengeVictory_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_ChallengeVictory"
  },
  {
    WidgetName = "UMG_Balatro_PhotoUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Balatro/UMG_Balatro_PhotoUI.UMG_Balatro_PhotoUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_PhotoUI",
    bBindingDebug = false,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_R",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_RT",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Key_Mouse1",
        TriggerType = UE.ESPUIInputTriggerType.Hold,
        HoldTime = 0.05
      }
    }
  }
}
SMC_Common_Balatro.InteractionAreaClass = "Module/CommonSubModule/SubModule_Balatro/ItemWidget/UMG_Balatro_InteractionArea"
SMC_Common_Balatro.JokerCardSlotClass = "Module/CommonSubModule/SubModule_Balatro/ItemWidget/UMG_Balatro_Joker_CardSlot"
SMC_Common_Balatro.TarotCardSlotClass = "Module/CommonSubModule/SubModule_Balatro/ItemWidget/UMG_Balatro_Tarot_CardSlot"
SMC_Common_Balatro.ViewHandClass = "Module/CommonSubModule/SubModule_Balatro/ItemWidget/UMG_Balatro_ViewHand"
SMC_Common_Balatro.RoundUIDefaults = {CharacterID = 1504}
SMC_Common_Balatro.RichTextFormat = {RoundProgress = 1690000046}
SMC_Common_Balatro.LocIDs = {
  RoundStart_ChallengeObjective = 1690000104,
  RoundStart_ScoreLabel = 1690000106,
  RoundStart_RewardTitle = 1690000107,
  RoundStart_ContinueHint = 1690000108,
  ChallengeVictory_TitleWin = 1690000109,
  ChallengeVictory_TitleLose = 1690000110,
  ChallengeVictory_GainText = 1690000111,
  ChallengeVictory_RewardTitle = 1690000112,
  ChallengeVictory_HandsRemainingTitle = 1690000113,
  ChallengeVictory_InterestTitle = 1690000114,
  HellGateway_BtnContinue = 1690000159,
  HellGateway_BtnSkip = 1690000065,
  Tag_Nightmare = 1690000159,
  RoundStart_ClosePrompt = 1690000108
}
SMC_Common_Balatro.GameConstants = {
  PokerSuitCount = 4,
  PokerNumberCount = 13,
  HandTypeCount = 12,
  BonusCardChips = 30,
  StoneCardChips = 50,
  MultCardBonus = 4,
  GlassCardMultiplier = 2.0,
  SteelCardMultiplier = 1.5,
  FamiliarAddCount = 3,
  GrimAddCount = 2,
  IncantationAddCount = 4,
  ImmolateDestroyCount = 5,
  ImmolateMoney = 20,
  InitialMoney = 400,
  InitialTargetScore = 300,
  InitialHands = 4,
  InitialDiscards = 3,
  HandLimit = 8,
  MaxJokerSlots = 5,
  MaxConsumableSlots = 2,
  ShopRefreshCost = 2,
  ShopItemCount = 10,
  PokerBasePrice = 3,
  TargetScoreMultiplier = 1.5
}
SMC_Common_Balatro.PVELevelCache = {}
SMC_Common_Balatro.PVEFieldCache = {}
SMC_Common_Balatro.SpectralsTable = {
  [1] = {
    ID = 1,
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Familiar,
    Quality = 3,
    Price = 4,
    Sale = 2
  },
  [2] = {
    ID = 2,
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Grim,
    Quality = 3,
    Price = 4,
    Sale = 2
  },
  [3] = {
    ID = 3,
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Incantation,
    Quality = 3,
    Price = 4,
    Sale = 2
  },
  [4] = {
    ID = 4,
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Immolate,
    Quality = 3,
    Price = 4,
    Sale = 2
  },
  [5] = {
    ID = 5,
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Wraith,
    Quality = 4,
    Price = 4,
    Sale = 2
  },
  [6] = {
    ID = 6,
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.BlackHole,
    Quality = 4,
    Price = 6,
    Sale = 3
  }
}
SMC_Common_Balatro.CalculateStepType = {
  HandRecognized = "HandRecognized",
  CardPopUp = "CardPopUp",
  CardChips = "CardChips",
  CardBonusBuff = "CardBonusBuff",
  CardStoneBuff = "CardStoneBuff",
  CardEditionChips = "CardEditionChips",
  CardEditionMult = "CardEditionMult",
  CardEditionMultMul = "CardEditionMultMul",
  JokerCardChips = "JokerCardChips",
  JokerCardMult = "JokerCardMult",
  JokerCardMultMul = "JokerCardMultMul",
  CardMultBuff = "CardMultBuff",
  CardGlassMult = "CardGlassMult",
  CardSteelMult = "CardSteelMult",
  CardLuckyMult = "CardLuckyMult",
  CardRetrigger = "CardRetrigger",
  HeldCardEffect = "HeldCardEffect",
  JokerHeldEffect = "JokerHeldEffect",
  JokerChips = "JokerChips",
  JokerMult = "JokerMult",
  JokerMultMul = "JokerMultMul",
  JokerEditionChips = "JokerEditionChips",
  JokerEditionMult = "JokerEditionMult",
  JokerEditionMultMul = "JokerEditionMultMul",
  JokerSelfModify = "JokerSelfModify",
  JokerAfterScore = "JokerAfterScore",
  FinalScore = "FinalScore",
  CardGlassShatter = "CardGlassShatter",
  CardLuckyMoney = "CardLuckyMoney",
  JokerVampireDevour = "JokerVampireDevour",
  JokerVampireGainMult = "JokerVampireGainMult",
  JokerVampireDevourAnim = "JokerVampireDevourAnim",
  HandLevelUp = "HandLevelUp",
  JokerGrowUP = "JokerGrowUP",
  JokerChipsAccum = "JokerChipsAccum",
  SameHandMoney = "SameHandMoney",
  JokerShake = "JokerShake",
  CardAddBuff = "CardAddBuff"
}
SMC_Common_Balatro.LiveEventType = {
  JokerAttrChanged = "JokerAttrChanged",
  GmFieldChanged = "GmFieldChanged",
  MoneyChanged = "MoneyChanged",
  DeckChanged = "DeckChanged"
}
SMC_Common_Balatro.LiveEventSourceKind = {
  Joker = "Joker",
  Buff = "Buff",
  System = "System"
}
SMC_Common_Balatro.PlayerEffectToClassMap = {}
SMC_Common_Balatro.PlayerEffectToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroPlayerEffect.Rosy] = "Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_RosyPlayerEffect"
SMC_Common_Balatro.PlayerEffectToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroPlayerEffect.Alf] = "Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_AlfPlayerEffect"
SMC_Common_Balatro.PlayerEffectToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroPlayerEffect.Lorin] = "Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_LorinPlayerEffect"
SMC_Common_Balatro.PlayerEffectToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroPlayerEffect.Bentham] = "Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_BenthamPlayerEffect"
SMC_Common_Balatro.PlayerEffectToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroPlayerEffect.Argos] = "Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_ArgosPlayerEffect"
SMC_Common_Balatro.PlayerEffectToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroPlayerEffect.Gratia] = "Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_GratiaPlayerEffect"
SMC_Common_Balatro.JokerTypeToClassMap = {}
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.GreedJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SuitJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.LustJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SuitJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.WrathJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SuitJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.GluttonyJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SuitJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.JoyousJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.EccentricJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.LunaticJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.WildJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.ZanyJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.TreacherousJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandChipJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.CunningJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandChipJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.CleverJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandChipJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.InsidiousJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandChipJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.ShrewdJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandChipJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Splash] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SplashJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Constellation] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_ConstellationJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.GoldenJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_GoldenJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Tribe] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_TribeJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_FourFingerJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.BlurredJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_BlurredJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.HappyAndy] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HappyAndyJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Castle] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_CastleJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Yorick] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_YorickJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.TheBanner] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_TheBannerJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FacelessJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_FacelessJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Fibonacci] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_FibonacciJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FailedStandUp] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_FailedStandUpJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.TheRunner] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_TheRunnerJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Shortcut] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_ShortcutJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Order] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_OrderJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Vision] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_VisionJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.HorrorFace] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HorrorFaceJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Photograph] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_PhotographJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.ComedyAndTragedy] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_ComedyAndTragedyJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Triboulet] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_TribouletJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.MysticSummit] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_MysticSummitJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.StoneJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_StoneJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Hologram] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HologramJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.MarbleJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_MarbleJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.AbstractJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_AbstractJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.SpaceJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SpaceJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Acrobat] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_AcrobatJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Satellite] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SatelliteJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.SteelJoker] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SteelJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.EvenSteven] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_EvenStevenJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.OddTodd] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_OddToddJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Vampire] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_VampireJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Juggler] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JugglerJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Drunkard] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_DrunkardJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Doctor1] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_Doctor1Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.HandAllLevelMult] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandAllLevelMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.HandLevelUp] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandLevelUpJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.SameHand] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SameHandJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.HandGrow] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandGrowJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.OneTurnKill] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_OneTurnKillJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Poor1] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_Poor1Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Magic] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_MagicJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.RefreshStronger2] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_RefreshStronger2Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.HandLevelChips] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandLevelChipsJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.UseItem] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_UseItemJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.King] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_KingJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.DiscordGrow] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_DiscordGrowJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.DiscordMoney] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_DiscordMoneyJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.JQKMult] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JQKMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.DiscordMult] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_DiscordMultJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Doctor2] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_Doctor2Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Doctor3] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_Doctor3Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Doctor4] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_Doctor4Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.HandAllLevelChips] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_HandAllLevelChipsJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.SameHandList] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SameHandJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Poor2] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_Poor2Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.RefreshStronger1] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_RefreshStronger1Joker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.UniqueRanks] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_UniqueRanksJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.SuitStraight] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SuitStraightJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FullHand] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_FullHandJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.TwoCrads] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_TwoCradsJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.SpareCards] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SpareCardsJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.CardDestruction] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_CardDestructionJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FaceDestruction] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_FaceDestructionJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.ThinDeck] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_ThinDeckJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.LuckyTrigger] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_LuckyTriggerJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.MarkVariety] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_MarkVarietyJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.LagreHand] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_LagreHandJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.SparePair] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_SparePairJoker"
SMC_Common_Balatro.JokerTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.PlainCards] = "Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_PlainCardsJoker"
SMC_Common_Balatro.TarotTypeToClassMap = {}
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheEmpress] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_EmpressTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheHierophant] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_HierophantTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheLovers] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_LoversTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheHermit] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_HermitTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheStar] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_SuitTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheMoon] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_SuitTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheSun] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_SuitTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheWorld] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_SuitTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheTower] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheTowerTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheChariot] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheChariotTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheJustice] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheJusticeTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.Devil] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_DevilTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheFoil] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheEditionTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheHolographic] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheEditionTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.ThePolychrome] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheEditionTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheCopy] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheCopyTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheMagic] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheMagicTarot"
SMC_Common_Balatro.TarotTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheDestruct] = "Module/CommonSubModule/SubModule_Balatro/Logics/Tarots/lc_B_T_TheDestructTarot"
SMC_Common_Balatro.SpectralTypeToClassMap = {}
SMC_Common_Balatro.SpectralTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Familiar] = "Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_FamiliarSpectral"
SMC_Common_Balatro.SpectralTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Grim] = "Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_GrimSpectral"
SMC_Common_Balatro.SpectralTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Incantation] = "Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_IncantationSpectral"
SMC_Common_Balatro.SpectralTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Immolate] = "Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_ImmolateSpectral"
SMC_Common_Balatro.SpectralTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.Wraith] = "Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_WraithSpectral"
SMC_Common_Balatro.SpectralTypeToClassMap[_SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards.BlackHole] = "Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_BlackHoleSpectral"
SMC_Common_Balatro.RandomObjectPath = "Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LCGRandom"
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
SMC_Common_Balatro.ServerErrorTextTable = {
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_RUN_ALREADY_ACTIVE] = "\229\183\178\230\156\137\232\191\155\232\161\140\228\184\173\231\154\132\229\175\185\229\177\128",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_RUN_NOT_ACTIVE] = "\230\151\160\232\191\155\232\161\140\228\184\173\231\154\132\229\175\185\229\177\128",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_RUN_NOT_OVER] = "\229\175\185\229\177\128\230\156\170\231\187\147\230\157\159",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_WRONG_BLIND_STATUS] = "\231\155\178\230\179\168\231\138\182\230\128\129\228\184\141\230\173\163\231\161\174",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_INVALID_LEVEL] = "\229\133\179\229\141\161\233\133\141\231\189\174\228\184\141\229\173\152\229\156\168",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_NOT_ENOUGH_GOLD] = "\233\135\145\229\184\129\228\184\141\232\182\179",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_ITEM_ALREADY_SOLD] = "\229\149\134\229\147\129\229\183\178\229\148\174\229\135\186",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_INVALID_ITEM_INDEX] = "\229\149\134\229\147\129\231\180\162\229\188\149\232\182\138\231\149\140",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_ITEM_NOT_FOUND] = "\233\129\147\229\133\183\228\184\141\229\173\152\229\156\168\230\136\150\228\184\141\232\182\179",
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_BALATRO_INVENTORY_FULL] = "\233\129\147\229\133\183\230\167\189\228\189\141\229\183\178\230\187\161"
}
SMC_Common_Balatro.ClientValidationText = {
  InvalidLevel = "\229\133\179\229\141\161\233\133\141\231\189\174\228\184\141\229\173\152\229\156\168",
  InvalidItemIndex = "\229\149\134\229\147\129\231\180\162\229\188\149\232\182\138\231\149\140"
}
SMC_Common_Balatro.CardPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/"
SMC_Common_Balatro.EditionPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Tag/"
SMC_Common_Balatro.EditionText = {
  1695000012,
  1695000022,
  1695000032,
  1695000042
}
SMC_Common_Balatro.LevelColor = {
  [1] = 0,
  [2] = 1,
  [3] = 2,
  [4] = 3,
  [5] = 4,
  [6] = 5,
  [7] = 6,
  [8] = 6,
  [9] = 6
}
SMC_Common_Balatro.BalatroPhotoPrompt = {
  [1] = {Name = 1080100021},
  [2] = {Name = 1011800007}
}
SMC_Common_Balatro.PhotoUIInputPrompt = {
  Reset = {
    [1] = "<img id=\"R\"/>",
    [2] = "<img id=\"Gamepad_RightThumbstick\"/>"
  }
}
SMC_Common_Balatro.PhotoUICameraWaveScale = 1.0
SMC_Common_Balatro.PhotoFOVZoomData = {HoldTimeoutTime = 0.3, ReleaseConfirmTime = 0.05}
SMC_Common_Balatro.PhotoUIMoveKeyData = {HoldDelay = 0.2, PulseTime = 0.12}
SMC_Common_Balatro.EnumPhotoDirection = {
  Top = 1,
  Right = 2,
  Bottom = 3,
  Left = 4
}
SMC_Common_Balatro.TopOpenInterval = -45
SMC_Common_Balatro.TopClosedInterval = 45
SMC_Common_Balatro.RightOpenInterval = 45
SMC_Common_Balatro.RightClosedInterval = 135
SMC_Common_Balatro.BottomOpenInterval = 135
SMC_Common_Balatro.BottomClosedInterval = 225
SMC_Common_Balatro.TopVector = UE.FVector2D(0, 1)
SMC_Common_Balatro.RightVector = UE.FVector2D(1, 0)
SMC_Common_Balatro.BottomVector = UE.FVector2D(0, -1)
SMC_Common_Balatro.LeftVector = UE.FVector2D(-1, 0)
return SMC_Common_Balatro
