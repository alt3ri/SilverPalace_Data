local SMC_Common_MultiRewardActivityUI = {}
SMC_Common_MultiRewardActivityUI.ActivityWidgetName = "UMG_ActivityMultipleReward_Main"
SMC_Common_MultiRewardActivityUI.ActivityWidgetOwner = "MultiRewardActivityUI"
SMC_Common_MultiRewardActivityUI.WidgetPanelList = {}
SMC_Common_MultiRewardActivityUI.LazyWidgetPanelList = {
  {
    WidgetName = "UMG_ActivityMultipleReward_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityMultipleReward/UMG_ActivityMultipleReward_Main.UMG_ActivityMultipleReward_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_MultiRewardActivityUI/Controller/c_UMG_ActivityMultipleReward_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MultiRewardActivityUI
  }
}
SMC_Common_MultiRewardActivityUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Common_Reward",
    WidgetNameInWidgetTree = "UMG_Common_Reward",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Reward.UMG_Activity_Common_Reward_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Reward"
  },
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetNameInWidgetTree = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  }
}
return SMC_Common_MultiRewardActivityUI
