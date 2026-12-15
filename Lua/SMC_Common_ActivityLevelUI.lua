local SMC_Common_ActivityLevelUI = {}
SMC_Common_ActivityLevelUI.LazyWidgetPanelList = {
  {
    WidgetName = "UMG_Reputation_Level_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityReputation_Level/UMG_Reputation_Level_Main.UMG_Reputation_Level_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityLevelUI/Controller/c_UMG_Reputation_Level_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityLevelUI
  }
}
SMC_Common_ActivityLevelUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  }
}
SMC_Common_ActivityLevelUI.TrackActionName = "Activity"
SMC_Common_ActivityLevelUI.TrackButtonName = {
  Rule = "1",
  Task = "2",
  RewardPreview = "3"
}
SMC_Common_ActivityLevelUI.TrackStatus = {
  Claimed = "1",
  CanClaim = "2",
  Locked = "3"
}
SMC_Common_ActivityLevelUI.TrackBoolFlag = {
  [false] = "0",
  [true] = "1"
}
return SMC_Common_ActivityLevelUI
