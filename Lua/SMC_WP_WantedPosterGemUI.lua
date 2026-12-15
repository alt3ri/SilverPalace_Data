local SMC_WP_WantedPosterGemUI = {}
SMC_WP_WantedPosterGemUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_GemEvolution",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterGemUI/UMG_WP_GemEvolution.UMG_WP_GemEvolution_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGemUI/Controller/c_UMG_WP_GemEvolution"
  },
  {
    WidgetName = "UMG_WP_GemMerge",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterGemUI/UMG_WP_GemMerge.UMG_WP_GemMerge_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGemUI/Controller/c_UMG_WP_GemMerge"
  }
}
SMC_WP_WantedPosterGemUI.GemUIType = {GemEvolution = 1, GemMerge = 2}
return SMC_WP_WantedPosterGemUI
