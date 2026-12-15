local SMC_BW_WantedPosterCreditUI = {}
SMC_BW_WantedPosterCreditUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_WeeklyPoints",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_WantedPosterCreditUI/UMG_WPUI_WeeklyPoints.UMG_WPUI_WeeklyPoints_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_WantedPosterCreditUI/Controller/c_UMG_WPUI_WeeklyPoints",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterCredit,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_BW_WantedPosterCreditUI
