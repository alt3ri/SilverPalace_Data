local SMC_WP_WantedPosterFullScreenNotice = {}
SMC_WP_WantedPosterFullScreenNotice.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_Start",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterFullScreenNotice/UMG_WPUI_Start_V3.UMG_WPUI_Start_V3_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterFullScreenNotice/Controller/c_UMG_WPUI_Start_V3",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterFullScreenNotice
  }
}
SMC_WP_WantedPosterFullScreenNotice.ViewModelVariableTable = {}
SMC_WP_WantedPosterFullScreenNotice.ViewModelVariableTable.StaticText_WantedPosterStart = {
  Value = "\230\142\162\231\180\162\229\188\128\229\167\139",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterFullScreenNotice
