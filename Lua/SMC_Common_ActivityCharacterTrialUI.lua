local SMC_Common_ActivityCharacterTrialUI = {}
SMC_Common_ActivityCharacterTrialUI.LazyWidgetPanelList = {
  {
    WidgetName = "UMG_Activity_UpCharacterTrial_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityUpCharacterTrial/UMG_Activity_UpCharacterTrial_Main.UMG_Activity_UpCharacterTrial_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityCharacterTrialUI/Controller/c_UMG_Activity_UpCharacterTrial_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityCharacterTrialUI
  }
}
SMC_Common_ActivityCharacterTrialUI.WidgetPanelList = {}
SMC_Common_ActivityCharacterTrialUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_UpCharacterTrial_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityUpCharacterTrial/Item/UMG_Activity_UpCharacterTrial_Title.UMG_Activity_UpCharacterTrial_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityCharacterTrialUI/Controller/c_UMG_Activity_UpCharacterTrial_Title"
  },
  {
    ControllerName = "UMG_Avatar_List",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Avatar_List.UMG_Activity_Common_Avatar_List_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Avatar_List"
  },
  {
    ControllerName = "UMG_CharacterInfo",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_CharacterInfo.UMG_Activity_Common_CharacterInfo_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_CharacterInfo"
  }
}
SMC_Common_ActivityCharacterTrialUI.RewardState = {
  InProgress = 1,
  Claimable = 2,
  Claimed = 3
}
SMC_Common_ActivityCharacterTrialUI.RedDotConfigType = {
  ActivityCenterTab = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
  TaskRewardClaimable = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityTask_Reward_Claimable
}
SMC_Common_ActivityCharacterTrialUI.TrackActionName = "Activity"
SMC_Common_ActivityCharacterTrialUI.TrackButtonName = {
  Rule = "1",
  Gacha = "2",
  Trial = "3"
}
return SMC_Common_ActivityCharacterTrialUI
