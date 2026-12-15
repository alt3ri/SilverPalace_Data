local SMC_Common_DetectiveGuideDailyActivity = {}
SMC_Common_DetectiveGuideDailyActivity.WidgetPanelList = {
  {
    WidgetName = "UMG_DetectiveGuide_DailyActive_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/DailyActive/UMG_DetectiveGuide_DailyActive_Main_V2.UMG_DetectiveGuide_DailyActive_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideDailyActivity/Controller/c_UMG_DetectiveGuide_DailyActive_Main_V2"
  },
  {
    WidgetName = "UMG_DetectiveGuide_DailyActive_Reward_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/DailyActive/UMG_DetectiveGuide_DailyActive_Reward_Popup.UMG_DetectiveGuide_DailyActive_Reward_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideDailyActivity/Controller/c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New"
  }
}
return SMC_Common_DetectiveGuideDailyActivity
