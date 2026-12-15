local SMC_Common_AbyssEntranceUI = {}
SMC_Common_AbyssEntranceUI.WidgetPanelList = {
  {
    WidgetName = "UMG_AbyssEntranceUI_Entrance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AbyssEntranceUI_New/UMG_AbyssEntranceUI_Entrance_New.UMG_AbyssEntranceUI_Entrance_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AbyssEntranceUI/Controller/c_UMG_AbyssEntranceUI_Entrance",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AbyssEntrance,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_AbyssEntranceUI.EAbyssType = {Permanent = 1, Rotation = 2}
SMC_Common_AbyssEntranceUI.LevelNumIconPath = "/Game/UI/Common/Atlas/Icon/AbyssEntrance/Icon_SubModule_AbyssEntrance_%d.Icon_SubModule_AbyssEntrance_%d"
return SMC_Common_AbyssEntranceUI
