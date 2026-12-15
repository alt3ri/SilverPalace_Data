local SMC_Common_ActivityCommonUI = {}
SMC_Common_ActivityCommonUI.LazyWidgetPanelList = {
  {
    WidgetName = "UMG_Activity_Common_Layout",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Layout.UMG_Activity_Common_Layout_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Layout",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonActivityUI,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Activity_Common_Title",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Activity_Common_Reward",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Reward.UMG_Activity_Common_Reward_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Reward",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Activity_Common_UnlockTipsYellow",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_UnlockTips.UMG_Activity_Common_UnlockTips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_UnlockTips",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Activity_Common_UnlockTipsRed",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_UnlockTips.UMG_Activity_Common_UnlockTips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_UnlockTips",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Activity_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Popup.UMG_Activity_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Popup",
    bBindingDebug = true
  }
}
SMC_Common_ActivityCommonUI.WidgetPanelList = {}
SMC_Common_ActivityCommonUI.LazyWidgetDependencies = {
  UMG_Activity_Common_Layout = {
    "UMG_Activity_Common_Title",
    "UMG_Activity_Common_Reward",
    "UMG_Activity_Common_UnlockTipsYellow",
    "UMG_Activity_Common_UnlockTipsRed"
  }
}
SMC_Common_ActivityCommonUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_Common_UnlockTips",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_UnlockTips.UMG_Activity_Common_UnlockTips_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_UnlockTips"
  },
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  }
}
SMC_Common_ActivityCommonUI.UnLockType = {
  Locked_NoPreview = 1,
  Locked_Preview = 2,
  Unlock_Preview = 3,
  Unlock_Ready = 4
}
SMC_Common_ActivityCommonUI.LocIDs = {
  UnlockAfter = 1030000305,
  UnlockLevel = 1030000306,
  UnlockTask = 1030000307,
  UnlockTaskSeparator = 1030000308,
  RecommendTask = 1030000309,
  UnlockPreTask = 1030000310,
  PopupLevel = 1030000313,
  PopupTask = 1030000314,
  TaskTypeOne = 1030000315,
  TaskTypeOther = 1030000316,
  PopupFeature = 1030000318,
  UnlockFeature = 1030000319,
  UnlockTwoConditions = 1030000320,
  UnlockThreeConditions = 1030000321,
  RecommendTaskDialogTitle = 1000100014,
  RecommendTaskDialogContent = 1030000246
}
return SMC_Common_ActivityCommonUI
