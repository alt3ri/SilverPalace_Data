local SMC_BW_HouseUI = {}
SMC_BW_HouseUI.WidgetPanelList = {
  {
    WidgetName = "UMG_House_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_House/UMG_House_Main.UMG_House_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HouseUI/Controller/c_UMG_House_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HouseUI
  },
  {
    WidgetName = "UMG_House_Main_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_House/UMG_House_Main_Panel.UMG_House_Main_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HouseUI/Controller/c_UMG_House_Main_Panel"
  }
}
SMC_BW_HouseUI.ViewModelVariableTable = {}
SMC_BW_HouseUI.ViewModelVariableTable.HouseType = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.HouseName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.HousePrice = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.HouseDropDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.HouseDropProgress = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_HouseUI.ViewModelVariableTable.HouseDropNumDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.StaticText_0 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.StaticText_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.StaticText_2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.StaticText_3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_HouseUI.ViewModelVariableTable.StaticText_4 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_BW_HouseUI
