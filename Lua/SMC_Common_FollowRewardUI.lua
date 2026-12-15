local SMC_Common_FollowRewardUI = {}
SMC_Common_FollowRewardUI.WidgetPanelList = {
  {
    WidgetName = "UMG_FollowReward_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FollowRewardUI/UMG_FollowReward_Main.UMG_FollowReward_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FollowRewardUI/Controller/c_UMG_FollowReward_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FollowRewardUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_FollowReward_QRCode",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FollowRewardUI/UMG_FollowReward_QRCode.UMG_FollowReward_QRCode_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_FollowRewardUI/Controller/c_UMG_FollowReward_QRCode",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_FollowRewardUI
