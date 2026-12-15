local SMC_WP_WantedPosterGemUpgradeLinkUI = {}
SMC_WP_WantedPosterGemUpgradeLinkUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_GemLink_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterGemUpgradeLinkUI/UMG_WP_GemLink_Main.UMG_WP_GemLink_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterGemUpgradeLinkUI/Controller/c_UMG_WP_GemLink_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_GemLink,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  }
}
SMC_WP_WantedPosterGemUpgradeLinkUI.DynamicWidgetList = {}
return SMC_WP_WantedPosterGemUpgradeLinkUI
