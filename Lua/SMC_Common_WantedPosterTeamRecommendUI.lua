local SMC_Common_WantedPosterTeamRecommendUI = {}
SMC_Common_WantedPosterTeamRecommendUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_HilbertQuickTeam_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_HilbertQuickTeam_Popup.UMG_WPUI_HilbertQuickTeam_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterTeamRecommendUI/Controller/c_UMG_WPUI_HilbertQuickTeam_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_WantedPosterTeamRecommendUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_WantedPosterTeamRecommendUI
