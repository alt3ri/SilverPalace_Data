local SMC_Common_AchievementUI = {}
SMC_Common_AchievementUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Achievement_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AchievementUINew/UMG_Achievement_Main_New.UMG_Achievement_Main_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AchievementUI/Controller/c_UMG_Achievement_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AchievementMainUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_MouseWheel"
      }
    }
  },
  {
    WidgetName = "UMG_Achievement_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AchievementUINew/UMG_Achievement_List_New.UMG_Achievement_List_New_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_AchievementUI/Controller/c_UMG_Achievement_List_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AchievementListUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_AchievementUI.DynamicWidgetList = {
  {
    WidgetName = "UMG_Achievement_TaskItem_New",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AchievementUINew/UMG_Achievement_TaskItem_New.UMG_Achievement_TaskItem_New_C",
    LuaFile = "Module/CommonSubModule/SubModule_AchievementUI/Controller/c_UMG_Achievement_TaskItem_New"
  }
}
return SMC_Common_AchievementUI
