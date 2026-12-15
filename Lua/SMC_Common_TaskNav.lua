local SMC_Common_TaskNav = {}
SMC_Common_TaskNav.WidgetPanelList = {
  {
    WidgetName = "UMG_TaskDisplay_area",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TaskSystem/UMG_TaskDisplay_area_New.UMG_TaskDisplay_area_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_TaskNav/Controller/c_UMG_TaskDisplay_area_New",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TaskNavList,
    bBindingDebug = true
  }
}
SMC_Common_TaskNav.DefaultNavigationIconPath = {
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Task/Internal_Task/icon_task_navigation_mainline.icon_task_navigation_mainline"
}
SMC_Common_TaskNav.TaskTypeTrackPriority = {
  [_SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask] = 1,
  [_SP.DataManager.DataEnumTypeConfig.GameTaskType.SideTask] = 3,
  [_SP.DataManager.DataEnumTypeConfig.GameTaskType.CharacterTask] = 4,
  [_SP.DataManager.DataEnumTypeConfig.GameTaskType.GuideTask] = 5,
  [_SP.DataManager.DataEnumTypeConfig.GameTaskType.BreakthroughTask] = 2,
  [_SP.DataManager.DataEnumTypeConfig.GameTaskType.ReasoningTask] = 6
}
SMC_Common_TaskNav.TaskState = {
  Start = 1,
  Success = 2,
  Failed = 3
}
SMC_Common_TaskNav.StepState = {
  Start = 1,
  Finished = 2,
  Failed = 3
}
SMC_Common_TaskNav.ActionState = {Start = 1, Finished = 2}
SMC_Common_TaskNav.MiddlePopupTaskAnimType = {
  [3] = true
}
SMC_Common_TaskNav.ETaskOperationType = {
  None = 1,
  TrackTask = 2,
  ResetPuzzle = 3,
  OpenSystem = 4,
  ResetTask = 5
}
SMC_Common_TaskNav.AudioEndReason = {
  SwitchTrackTask = 1,
  StepFinished = 2,
  StepFailed = 3
}
SMC_Common_TaskNav.TaskPopupSaveSettingID = _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.TaskPopup_CommonTask
SMC_Common_TaskNav.PopupTypeName_TaskBigPopup = "TaskBigPopup"
SMC_Common_TaskNav.StepTargetType_LuaPath = {
  [_SP.DataManager.DataEnumTypeConfig.EStepTargetType.Default] = "Module/CommonSubModule/SubModule_TaskNav/StepTarget/lt_CSM_TN_StepTarget_Base",
  [_SP.DataManager.DataEnumTypeConfig.EStepTargetType.DungeonChestCount] = "Module/CommonSubModule/SubModule_TaskNav/StepTarget/lt_CSM_TN_StepTarget_DungeonChestCount",
  [_SP.DataManager.DataEnumTypeConfig.EStepTargetType.PatrolMonsterKilledCount] = "Module/CommonSubModule/SubModule_TaskNav/StepTarget/lt_CSM_TN_StepTarget_PatrolMonsterKilledCount"
}
SMC_Common_TaskNav.StepTargetTaskTypeMap = {
  [_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain] = true,
  [_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest] = true
}
SMC_Common_TaskNav.ViewModelVariableTable = {}
SMC_Common_TaskNav.ViewModelVariableTable.StaticText_OpenTaskTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_TaskNav.ViewModelVariableTable.Vis_NewTask = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_TaskNav.ViewModelVariableTable.Text_TaskName_POI = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_TaskNav.ViewModelVariableTable.Vis_Task_POI = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_TaskNav.ViewModelVariableTable.Text_TaskName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_TaskNav.ViewModelVariableTable.Vis_Task = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_TaskNav.ViewModelVariableTable.Vis_NavTip = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_TaskNav.ViewModelVariableTable.Vis_NavTip_POI = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_TaskNav.ViewModelVariableTable.StaticText_NavTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_TaskNav
