local SMC_WP_WantedPosterViewBuildRelic = {}
SMC_WP_WantedPosterViewBuildRelic.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_WPUI_blessingBuild_Relic",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterViewBuildRelic/UMG_BW_WPUI_blessingBuild_Relic.UMG_BW_WPUI_blessingBuild_Relic_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBuildRelic/Controller/c_UMG_BW_WPUI_blessingBuild_Relic",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterViewBuildRelic
  }
}
SMC_WP_WantedPosterViewBuildRelic.ViewModelVariableTable = {}
SMC_WP_WantedPosterViewBuildRelic.ViewModelVariableTable.TextNoRelic = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterViewBuildRelic
