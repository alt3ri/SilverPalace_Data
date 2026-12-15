local SMC_WP_WantedPosterRandomReward = {}
local HotKeyBindingList = {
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
  }
}
SMC_WP_WantedPosterRandomReward.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_WPRR_Bless",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/UMG_WP_WPRR_Bless_V2.UMG_WP_WPRR_Bless_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/Controller/c_UMG_WP_WPRR_Bless",
    InputBindingList = HotKeyBindingList
  },
  {
    WidgetName = "UMG_WP_WPRR_Relic",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/UMG_WP_WPRR_Bless_V2.UMG_WP_WPRR_Bless_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/Controller/c_UMG_WP_WPRR_Relic",
    InputBindingList = HotKeyBindingList
  },
  {
    WidgetName = "UMG_WP_WPRR_Gem",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/UMG_WP_WPRR_Gem.UMG_WP_WPRR_Gem_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/Controller/c_UMG_WP_WPRR_Gem",
    InputBindingList = HotKeyBindingList
  }
}
return SMC_WP_WantedPosterRandomReward
