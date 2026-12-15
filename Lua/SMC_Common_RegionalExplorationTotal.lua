local SMC_Common_RegionalExplorationTotal = {}
SMC_Common_RegionalExplorationTotal.WidgetPanelList = {
  {
    WidgetName = "UMG_RegionalExplorationTotal_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RegionalExplorationTotal/RegionalExplorationTotal_V2/UMG_RegionalExplorationTotal_Main_V2.UMG_RegionalExplorationTotal_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RegionalExplorationTotal/Controller/c_UMG_RegionalExplorationTotal_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RegionalExplorationTotal,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_RegionalExplorationTotal_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RegionalExplorationTotal/UMG_RegionalExplorationTotal_Panel.UMG_RegionalExplorationTotal_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RegionalExplorationTotal/Controller/c_UMG_RegionalExplorationTotal_Panel",
    bBindingDebug = true
  }
}
SMC_Common_RegionalExplorationTotal.AudioIDs = {14309}
SMC_Common_RegionalExplorationTotal.ViewModelVariableTable = {}
SMC_Common_RegionalExplorationTotal.ViewModelVariableTable.DefaulTopVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationTotal.ViewModelVariableTable.TitleText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationTotal.ViewModelVariableTable.Vis_PC = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationTotal.ViewModelVariableTable.Vis_Mobile = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationTotal.ViewModelVariableTable.UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_RegionalExplorationTotal
