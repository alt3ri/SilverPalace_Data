local SMC_Common_LevelRewardUI = {}
SMC_Common_LevelRewardUI.LevelRewardUINodeType = {LevelReward = 1, Breakthrough = 2}
SMC_Common_LevelRewardUI.LevelRewardUINodeTypeTextMap = {
  [SMC_Common_LevelRewardUI.LevelRewardUINodeType.LevelReward] = "LevelReward",
  [SMC_Common_LevelRewardUI.LevelRewardUINodeType.Breakthrough] = "Breakthrough"
}
SMC_Common_LevelRewardUI.RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.LevelReward_Node
SMC_Common_LevelRewardUI.WidgetPanelList = {
  {
    WidgetName = "UMG_LevelReward_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_LevelReward/UMG_LevelReward_Main.UMG_LevelReward_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_LevelRewardUI/Controller/c_UMG_LevelReward_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.LevelRewardUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_LevelRewardUI.FeatureKey = "LevelReward"
return SMC_Common_LevelRewardUI
