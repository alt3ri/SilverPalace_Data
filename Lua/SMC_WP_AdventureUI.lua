local SMC_WP_AdventureUI = {}
SMC_WP_AdventureUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_AdventurePanel_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_AdventureUI/UMG_WP_AdventurePanel_V2.UMG_WP_AdventurePanel_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_AdventureUI/Controller/c_UMG_WP_AdventurePanel_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterAdventureUI
  }
}
return SMC_WP_AdventureUI
