local SMC_Common_IntelCenter_GameplayEntryUI = {}
SMC_Common_IntelCenter_GameplayEntryUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Intelligence_Center_Game_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Game/UMG_Intelligence_Center_Game_Main.UMG_Intelligence_Center_Game_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_GameplayEntryUI/Controller/c_UMG_Intelligence_Center_Game_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GameplayEntryUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_IntelCenter_GameplayEntryUI
