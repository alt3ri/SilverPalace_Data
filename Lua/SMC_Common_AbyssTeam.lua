local SMC_Common_AbyssTeam = {}
SMC_Common_AbyssTeam.WidgetPanelList = {
  {
    WidgetName = "UMG_AbyssTeam",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AbyssEntranceUI_New/UMG_AbyssEntranceUI_Formation_New.UMG_AbyssEntranceUI_Formation_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AbyssTeam/Controller/c_UMG_AbyssTeam",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AbyssFormation,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_AbyssTeam
