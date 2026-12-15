local SMC_Common_IntelCenter_EntranceUI = {}
SMC_Common_IntelCenter_EntranceUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Intelligence_Center_Entrance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Entrance/UMG_Intelligence_Center_Entrance.UMG_Intelligence_Center_Entrance_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_EntranceUI/Controller/c_UMG_Intelligence_Center_Entrance",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IntelCenterUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Intelligence_Center_Reward_Preview",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Architecture/UMG_Intelligence_Center_Reward_Preview.UMG_Intelligence_Center_Reward_Preview_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_EntranceUI/Controller/c_UMG_Intelligence_Center_Reward_Preview",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Intelligence_Center_Upgrade",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Architecture/UMG_Intelligence_Center_Upgrade.UMG_Intelligence_Center_Upgrade_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_EntranceUI/Controller/c_UMG_Intelligence_Center_Upgrade",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_IntelCenter_EntranceUI
