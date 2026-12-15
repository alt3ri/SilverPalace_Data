local SMC_WP_WantedPosterRewardTip = {}
SMC_WP_WantedPosterRewardTip.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_WPRT_Bless",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/UMG_WP_WPRT_Bless_V2.UMG_WP_WPRT_Bless_V2_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/Controller/c_UMG_WP_WPRT_Bless"
  },
  {
    WidgetName = "UMG_WP_WPRT_Relic",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/UMG_WP_WPRT_Bless_V2.UMG_WP_WPRT_Bless_V2_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/Controller/c_UMG_WP_WPRT_Relic"
  },
  {
    WidgetName = "UMG_WP_WPRT_Gem",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/UMG_WP_WPRT_Gem.UMG_WP_WPRT_Gem_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/Controller/c_UMG_WP_WPRT_Gem"
  }
}
SMC_WP_WantedPosterRewardTip.RewardType = {
  Bless = 1,
  Relic = 2,
  RelicNegative = 3,
  Bond = 4,
  Creature = 5,
  Gem = 6
}
return SMC_WP_WantedPosterRewardTip
