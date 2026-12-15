local SMC_BW_Aim = {}
SMC_BW_Aim.WidgetPanelList = {
  {
    WidgetName = "UMG_Capture_PickUp_Aim",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_Aim/UMG_Capture_PickUp_Aim.UMG_Capture_PickUp_Aim_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_Aim/Controller/c_UMG_Capture_PickUp_Aim"
  },
  {
    WidgetName = "UMG_FocusCrosshair",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_Aim/UMG_FocusCrosshair.UMG_FocusCrosshair_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_Aim/Controller/c_UMG_FocusCrosshair"
  }
}
SMC_BW_Aim.ViewModelVariableTable = {}
SMC_BW_Aim.ViewModelVariableTable.OperationEntryText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_Aim.ViewModelVariableTable.Vis_FocusProgressBar = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_BW_Aim
