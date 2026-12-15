local SMC_Common_ActivityTaskUI = {}
SMC_Common_ActivityTaskUI.LazyWidgetPanelList = {
  {
    WidgetName = "UMG_Guided_Content",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityTaskUI/UMG_Guided_Content.UMG_Guided_Content_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityTaskUI/Controller/c_UMG_Guided_Content",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityTaskUI
  },
  {
    WidgetName = "UMG_Activity_Task_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_Activity_Task/UMG_Activity_Task_Main.UMG_Activity_Task_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityTaskUI/Controller/c_UMG_Activity_Task_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityTaskUI
  }
}
SMC_Common_ActivityTaskUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  }
}
SMC_Common_ActivityTaskUI.ActivityTaskStyleMappings = {
  {
    TextureName = "icon_activity_task_bg_14",
    WidgetNames = {"Img_Bg", "Img_Bg_2"}
  },
  {
    TextureName = "icon_activity_task_bg_7",
    WidgetNames = {
      "Img_Bg_Dec_03"
    }
  },
  {
    TextureName = "icon_activity_task_bg_5",
    WidgetNames = {
      "Img_Bg_Dec_02"
    }
  },
  {
    TextureName = "icon_activity_task_bg_13",
    WidgetNames = {
      "Img_Bg_Dec_04"
    }
  },
  {
    TextureName = "icon_activity_task_bg_17",
    WidgetNames = {
      "Img_Bg_Dec_05"
    }
  },
  {
    TextureName = "icon_activity_task_bg_12",
    WidgetNames = {
      "Img_Bg_Dec_06"
    }
  },
  {
    TextureName = "icon_activity_task_bg_11",
    WidgetNames = {
      "Img_Bg_Dec_07"
    }
  }
}
SMC_Common_ActivityTaskUI.TrackActionName = "Activity"
SMC_Common_ActivityTaskUI.TrackButtonName = {
  Rule = "1",
  Task = "2",
  RewardPreview = "3"
}
SMC_Common_ActivityTaskUI.TrackStatus = {
  NotFinished = "1",
  CanClaim = "2",
  Claimed = "3"
}
SMC_Common_ActivityTaskUI.TrackBoolFlag = {
  [false] = "0",
  [true] = "1"
}
return SMC_Common_ActivityTaskUI
