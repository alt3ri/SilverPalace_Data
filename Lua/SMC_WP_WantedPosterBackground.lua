local SMC_WP_WantedPosterBackground = {}
SMC_WP_WantedPosterBackground.WidgetPanelList = {
  {
    WidgetName = "UMG_WantedPoster_Background",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterBackground/UMG_WantedPoster_Background.UMG_WantedPoster_Background_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterBackground/Controller/c_UMG_WantedPoster_Background",
    InputBindingList = {
      {
        LogicKey = "LK_Key_F",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_R",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bShowHomeButton = false
  }
}
SMC_WP_WantedPosterBackground.EEventType = {
  RandomReward_Bless = 1,
  RandomReward_Relic = 2,
  RandomReward_Gem = 3,
  RewardTip_Bless = 4,
  RewardTip_Relic = 5,
  RewardTip_RelicNegative = 6,
  RewardTip_Gem = 7,
  GemEvolution = 8,
  GemMerge = 9
}
SMC_WP_WantedPosterBackground.EEventTypeToBriefEnumType = {
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Bless] = _SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless,
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Relic] = _SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic,
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Gem] = _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem,
  [SMC_WP_WantedPosterBackground.EEventType.GemEvolution] = _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem,
  [SMC_WP_WantedPosterBackground.EEventType.GemMerge] = _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem
}
SMC_WP_WantedPosterBackground.EventTypeToSubModuleMap = {
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Bless] = "WantedPosterRandomReward",
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Relic] = "WantedPosterRandomReward",
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Gem] = "WantedPosterRandomReward",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Bless] = "WantedPosterRewardTip",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Relic] = "WantedPosterRewardTip",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_RelicNegative] = "WantedPosterRewardTip",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Gem] = "WantedPosterRewardTip",
  [SMC_WP_WantedPosterBackground.EEventType.GemEvolution] = "WantedPosterGemUI",
  [SMC_WP_WantedPosterBackground.EEventType.GemMerge] = "WantedPosterGemUI"
}
SMC_WP_WantedPosterBackground.EventTypeToWidgetNameMap = {
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Bless] = "UMG_WP_WPRR_Bless",
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Relic] = "UMG_WP_WPRR_Relic",
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Gem] = "UMG_WP_WPRR_Gem",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Bless] = "UMG_WP_WPRT_Bless",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Relic] = "UMG_WP_WPRT_Relic",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_RelicNegative] = "UMG_WP_WPRT_Relic",
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Gem] = "UMG_WP_WPRT_Gem",
  [SMC_WP_WantedPosterBackground.EEventType.GemEvolution] = "UMG_WP_GemEvolution",
  [SMC_WP_WantedPosterBackground.EEventType.GemMerge] = "UMG_WP_GemMerge"
}
SMC_WP_WantedPosterBackground.EventTypeToBackgroundConfig = {
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Bless] = {
    bShowTop = true,
    bShowConfirmButton = true,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Reception.T_RogueCheck_Icon_Reception",
    ViewButtonTransID = 1910000008,
    SystemTransID = 1910000006,
    CenterTopTransID = 1910000006,
    DisableTip = 1910000007
  },
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Relic] = {
    bShowTop = true,
    bShowConfirmButton = true,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Souvenir.T_RogueCheck_Icon_Souvenir",
    ViewButtonTransID = 1910000014,
    SystemTransID = 1910000012,
    CenterTopTransID = 1910000012,
    DisableTip = 1910000013
  },
  [SMC_WP_WantedPosterBackground.EEventType.RandomReward_Gem] = {
    bShowTop = true,
    bShowConfirmButton = true,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Catalyst.T_RogueCheck_Icon_Catalyst",
    ViewButtonTransID = 1910000193,
    SystemTransID = 1910000194,
    CenterTopTransID = 1910000012,
    DisableTip = 1910000258
  },
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Bless] = {
    bShowTop = false,
    bShowConfirmButton = false,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Reception.T_RogueCheck_Icon_Reception",
    ViewButtonTransID = -1,
    SystemTransID = -1,
    CenterTopTransID = 1910000006
  },
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Relic] = {
    bShowTop = false,
    bShowConfirmButton = false,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Souvenir.T_RogueCheck_Icon_Souvenir",
    ViewButtonTransID = -1,
    SystemTransID = -1,
    CenterTopTransID = 1910000006
  },
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_RelicNegative] = {
    bShowTop = false,
    bShowConfirmButton = false,
    bShowNegativeBg = true,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Souvenir.T_RogueCheck_Icon_Souvenir",
    ViewButtonTransID = -1,
    SystemTransID = -1,
    CenterTopTransID = 1910000006
  },
  [SMC_WP_WantedPosterBackground.EEventType.RewardTip_Gem] = {
    bShowTop = false,
    bShowConfirmButton = false,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Catalyst.T_RogueCheck_Icon_Catalyst",
    ViewButtonTransID = -1,
    SystemTransID = -1,
    CenterTopTransID = 1910000006
  },
  [SMC_WP_WantedPosterBackground.EEventType.GemEvolution] = {
    bShowTop = true,
    bShowConfirmButton = true,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Catalyst.T_RogueCheck_Icon_Catalyst",
    ViewButtonTransID = 1910000193,
    SystemTransID = 1910000195,
    CenterTopTransID = 1910000012
  },
  [SMC_WP_WantedPosterBackground.EEventType.GemMerge] = {
    bShowTop = true,
    bShowConfirmButton = true,
    bShowNegativeBg = false,
    ViewButtonIconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Catalyst.T_RogueCheck_Icon_Catalyst",
    ViewButtonTransID = 1910000193,
    SystemTransID = 1910000196,
    CenterTopTransID = 1910000012
  }
}
return SMC_WP_WantedPosterBackground
