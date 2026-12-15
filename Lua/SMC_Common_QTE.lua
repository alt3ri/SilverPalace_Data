local SMC_Common_QTE = {}
SMC_Common_QTE.WidgetPanelList = {
  {
    WidgetName = "UMG_QTE_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QTE/UMG_QTE_Main.UMG_QTE_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_QTE/Controller/c_UMG_QTE_Main"
  },
  {
    WidgetName = "UMG_QTE_Ashely_Item",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QTE/UMG_QTE_Ashely_Item.UMG_QTE_Ashely_Item_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_QTE/Controller/c_UMG_QTE_Ashely_Item",
    bBindingDebug = true
  }
}
SMC_Common_QTE.QTEType = {Ashely = 1}
SMC_Common_QTE.AudioIDs = {
  14172,
  14174,
  14173
}
SMC_Common_QTE.ViewModelVariableTable = {}
SMC_Common_QTE.ViewModelVariableTable.AshelyQTEVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_QTE.ViewModelVariableTable.AshelyPCVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_QTE.ViewModelVariableTable.AshelyMobileVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_QTE.ViewModelVariableTable.AshelPCBtnVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_QTE.ViewModelVariableTable.AshelMobileBtnVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_QTE.ViewModelVariableTable.AshelyBtn_Tip = {
  Value = "Visible",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_QTE
