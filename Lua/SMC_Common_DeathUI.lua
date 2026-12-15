local SMC_Common_DeathUI = {}
SMC_Common_DeathUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Death_Settlement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerTop,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DeathUI/UMG_Death_Settlement.UMG_Death_Settlement_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DeathUI/Controller/c_UMG_Death_Settlement",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DeathUI,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_Death_Settlement_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DeathUI/UMG_Death_Settlement_V2.UMG_Death_Settlement_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DeathUI/Controller/c_UMG_Death_Settlement_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DeathUI,
    bExclusiveInput = true
  }
}
SMC_Common_DeathUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Death_Settlement_Btn",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DeathUI/UMG_Death_Settlement_Btn.UMG_Death_Settlement_Btn_C",
    LuaFile = "Module/CommonSubModule/SubModule_DeathUI/Controller/c_UMG_Death_Settlement_Btn"
  }
}
SMC_Common_DeathUI.AudioIDs = {14056}
SMC_Common_DeathUI.ViewModelVariableTable = {}
SMC_Common_DeathUI.ViewModelVariableTable.DieWidgetTitle = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_DeathUI.ViewModelVariableTable.DieWidgetTipsName = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_DeathUI.ViewModelVariableTable.RestartText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_DeathUI.ViewModelVariableTable.DieWidgetTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_DeathUI
