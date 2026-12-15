local SMC_Common_MiddleUpPop = {}
SMC_Common_MiddleUpPop.UMGType = {
  AdventureLevelUp = 1,
  RegionUnlock = 2,
  POI = 3,
  TaskNormal = 4,
  WorldLevelUp = 5,
  SystemUnlock = 6,
  HuntProgress = 8,
  POIHunt = 9,
  RegionalProgressFeedback = 10,
  CaseUnlock = 11,
  ClusterNightmare = 12
}
SMC_Common_MiddleUpPop.WidgetPanelList = {
  {
    WidgetName = "UMG_System_Unlock_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_System_Unlock_Popup.UMG_System_Unlock_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_System_Unlock_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MiddlePopupSystemUnlockUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_MiddleUpPop.WidgetList = {
  [SMC_Common_MiddleUpPop.UMGType.AdventureLevelUp] = {
    WidgetName = "UMG_MiddleUpPop_AdventureLevelUp",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_MiddleUpPop_AdventureLevelUp.UMG_MiddleUpPop_AdventureLevelUp_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_MiddleUpPop_AdventureLevelUp",
    bBindingDebug = true,
    bUseLast = true
  },
  [SMC_Common_MiddleUpPop.UMGType.RegionUnlock] = {
    WidgetName = "UMG_Region_Unlock_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_Region_Unlock_Popup.UMG_Region_Unlock_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_Region_Unlock_Popup",
    bBindingDebug = true
  },
  [SMC_Common_MiddleUpPop.UMGType.CaseUnlock] = {
    WidgetName = "UMG_Region_Unlock_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_Region_Unlock_Popup.UMG_Region_Unlock_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_Region_Unlock_Popup",
    bBindingDebug = true
  },
  [SMC_Common_MiddleUpPop.UMGType.POI] = {
    WidgetName = "UMG_MidUpPop_POI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_MidUpPop_POI.UMG_MidUpPop_POI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_MidUpPop_POI",
    bBindingDebug = true
  },
  [SMC_Common_MiddleUpPop.UMGType.TaskNormal] = {
    WidgetName = "UMG_MiddlePopup_TaskNormal",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_MiddleUpPop_Task_State.UMG_MiddleUpPop_Task_State_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_MiddleUpPop_Task_State",
    bBindingDebug = true
  },
  [SMC_Common_MiddleUpPop.UMGType.WorldLevelUp] = {
    WidgetName = "UMG_MiddleUpPop_WorldLevelUp",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_MiddleUpPop_WorldLevelUp.UMG_MiddleUpPop_WorldLevelUp_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_MiddleUpPop_WorldLevelUp",
    bBindingDebug = true,
    bUseLast = true
  },
  [SMC_Common_MiddleUpPop.UMGType.HuntProgress] = {
    WidgetName = "UMG_Hunt_Progress_Feedback",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntFlowUI/UMG_HuntFlowUI_Progress_Feedback_V2.UMG_HuntFlowUI_Progress_Feedback_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_Hunt_Progress_Feedback",
    bBindingDebug = true
  },
  [SMC_Common_MiddleUpPop.UMGType.POIHunt] = {
    WidgetName = "UMG_MiddleUpPop_POIHunt",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MiddleUpPop/UMG_MiddleUpPop_POIHunt.UMG_MiddleUpPop_POIHunt_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_MiddleUpPop_POIHunt"
  },
  [SMC_Common_MiddleUpPop.UMGType.RegionalProgressFeedback] = {
    WidgetName = "UMG_Regional_Progress_Feedback",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Regional_Progress/UMG_Regional_Progress_Feedback.UMG_Regional_Progress_Feedback_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_Regional_Progress_Feedback",
    bBindingDebug = true
  },
  [SMC_Common_MiddleUpPop.UMGType.ClusterNightmare] = {
    WidgetName = "UMG_MiddleUpPop_ClusterNightmare",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClusterNightmare/UMG_ClusterNightmare_SettlementPos.UMG_ClusterNightmare_SettlementPos_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_UMG_MiddleUpPop_ClusterNightmare",
    bBindingDebug = true
  }
}
SMC_Common_MiddleUpPop.IconImagePathMap = {
  Daily = "/Game/UI/Common/Atlas/Icon/Navigation/icon_submodule_navigation_task_01.icon_submodule_navigation_task_01",
  Success = "/Game/UI/Common/Atlas/Icon/Navigation/icon_submodule_navigation_succes.icon_submodule_navigation_succes",
  Fail = "/Game/UI/Common/Atlas/Icon/Navigation/icon_submodule_navigation_fail.icon_submodule_navigation_fail"
}
SMC_Common_MiddleUpPop.DataItemPath = {
  [SMC_Common_MiddleUpPop.UMGType.AdventureLevelUp] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.RegionUnlock] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.CaseUnlock] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.POI] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.TaskNormal] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.WorldLevelUp] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.SystemUnlock] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopSystemGroupDataItem",
  [SMC_Common_MiddleUpPop.UMGType.HuntProgress] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.POIHunt] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.RegionalProgressFeedback] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem",
  [SMC_Common_MiddleUpPop.UMGType.ClusterNightmare] = "Module/CommonSubModule/SubModule_MiddleUpPop/ModuleSystem/s_CSM_MUP_MiddleUpPopDataItem"
}
SMC_Common_MiddleUpPop.POIDefaultIconPath = "/Game/UI/Common/Atlas/Icon/POITask/T_POITask_Explore.T_POITask_Explore"
SMC_Common_MiddleUpPop.AudioIDs = {
  14064,
  14065,
  14049,
  14463,
  14072,
  14073,
  14074,
  14041
}
return SMC_Common_MiddleUpPop
