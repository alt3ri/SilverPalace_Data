local SMC_Common_Tutorial = {}
SMC_Common_Tutorial.WidgetPanelList = {
  {
    WidgetName = "UMG_Tutorial_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Tutorial/UMG_Tutorial_Main_V2.UMG_Tutorial_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Tutorial/Controller/c_UMG_Tutorial_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GraphicHandBook,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  }
}
SMC_Common_Tutorial.DynamicWidgetList = {
  {
    ControllerName = "UMG_Tutorial_Media",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Tutorial/UMG_Tutorial_Media.UMG_Tutorial_Media_C",
    LuaFile = "Module/CommonSubModule/SubModule_Tutorial/Controller/c_UMG_Tutorial_Media"
  }
}
SMC_Common_Tutorial.ViewModelVariableTable = {}
SMC_Common_Tutorial.ViewModelVariableTable.TutorialTypeName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Tutorial.ViewModelVariableTable.NextEntryText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Tutorial.ViewModelVariableTable.PreEntryText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Tutorial.ViewModelVariableTable.EmptyTutorialText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Tutorial.ViewModelVariableTable.SwitcherTutorialState = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Tutorial.ViewModelVariableTable.TutorialContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Tutorial.ViewModelVariableTable.TutorialTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Tutorial.ViewModelVariableTable.PreEntryImageVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.NextEntryImageVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.PreEntryImageOpacity = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Tutorial.ViewModelVariableTable.NextEntryImageOpacity = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Tutorial.ViewModelVariableTable.PreEntryVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.NextEntryVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.PreButtonHoveredImageVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.NextButtonHoveredImageVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.PreButtonPressedImageVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.NextButtonPressedImageVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.PreEntryVis_NavigationTip = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Tutorial.ViewModelVariableTable.NextEntryVis_NavigationTip = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_Tutorial
