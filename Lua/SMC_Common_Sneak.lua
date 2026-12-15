local SMC_Common_Sneak = {}
SMC_Common_Sneak.WidgetPanelList = {
  {
    WidgetName = "UMG_Sneak_Fail",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Sneak/UMG_Sneak_Fail_V2.UMG_Sneak_Fail_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Sneak/Controller/c_UMG_Sneak_Fail",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SneakFail,
    bBindingDebug = true
  }
}
SMC_Common_Sneak.ViewModelVariableTable = {}
SMC_Common_Sneak.ViewModelVariableTable.BtnExitText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Sneak.ViewModelVariableTable.BtnRechangeText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Sneak.ViewModelVariableTable.TitleText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Sneak.ViewModelVariableTable.TipsTitleText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Sneak.ViewModelVariableTable.TipsText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Sneak.ViewModelVariableTable.BtnRechangeVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_Sneak
