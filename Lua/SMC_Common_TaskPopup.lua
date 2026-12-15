local SMC_Common_TaskPopup = {}
SMC_Common_TaskPopup.WidgetPanelList = {
  {
    WidgetName = "UMG_Task_Notification_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TaskPopup/UMG_Task_Notification_Popup_V2.UMG_Task_Notification_Popup_V2_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_TaskPopup/Controller/c_UMG_Task_Notification_Popup_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TaskPopup,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_WorldLevel_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TaskPopup/UMG_WorldLevel_Popup.UMG_WorldLevel_Popup_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_TaskPopup/Controller/c_UMG_WorldLevel_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TaskPopup,
    bBindingDebug = true
  }
}
SMC_Common_TaskPopup.LevelActionPopupWidgetName = "UMG_Task_Notification_Popup"
SMC_Common_TaskPopup.ViewModelVariableTable = {}
SMC_Common_TaskPopup.ViewModelVariableTable.Text_TaskState = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_TaskPopup.ViewModelVariableTable.Text_SetTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_TaskPopup.ViewModelVariableTable.Text_SetName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_TaskPopup.ViewModelVariableTable.Text_TaskName_WLU = {
  Value = "False",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_TaskPopup.ViewModelVariableTable.Text_TaskSetName_WLU = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_TaskPopup
