local SMC_Common_BookDecryption = {}
SMC_Common_BookDecryption.WidgetPanelList = {
  {
    WidgetName = "UMG_BookDecryption_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BookDecryption/UMG_BookDecryption_Main.UMG_BookDecryption_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BookDecryption/Controller/c_UMG_BookDecryption_Main"
  },
  {
    WidgetName = "UMG_BookDecryption_Content",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BookDecryption/UMG_BookDecryption_Content.UMG_BookDecryption_Content_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BookDecryption/Controller/c_UMG_BookDecryption_Content"
  }
}
SMC_Common_BookDecryption.CurSorWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BookDecryption/UMG_BookDecryption_Cursor.UMG_BookDecryption_Cursor_C"
SMC_Common_BookDecryption.ViewModelVariableTable = {}
SMC_Common_BookDecryption.ViewModelVariableTable.Switcher_PCOrPhone = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BookDecryption.ViewModelVariableTable.Text_Content = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BookDecryption.ViewModelVariableTable.Text_UseTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BookDecryption.ViewModelVariableTable.Text_EndInspect = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_ImageBookContent = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_ImageBookFire = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_ImageBookPencil = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_ImageBookPage = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_OverlayText = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.RenderOpacity_ImageBookFire = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_ButtonEndInspect = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_SizeBoxSelectTool = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_ButtonShowContent = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BookDecryption.ViewModelVariableTable.Visibility_TouchEventWidget = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_BookDecryption
