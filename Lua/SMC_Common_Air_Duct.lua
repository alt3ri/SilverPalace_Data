local SMC_Common_Air_Duct = {}
SMC_Common_Air_Duct.ViewModelPath = "/Game/UI/CommonSubModule/SM_Common_Air_Duct/VM_Common_Air_Duct.VM_Common_Air_Duct_C"
SMC_Common_Air_Duct.WidgetPanelList = {
  {
    WidgetName = "UMG_Popup_Air_Duct_UnLocK_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Air_Duct/UMG_Popup_Air_Duct_UnLocK_Panel.UMG_Popup_Air_Duct_UnLocK_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Air_Duct/Controller/c_UMG_Popup_Air_Duct_UnLocK_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DuctUnlockUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
local DuctTrackConfig = {}
DuctTrackConfig.InteractionButton = {
  Submit = "1",
  Close = "2",
  OtherClose = "3"
}
DuctTrackConfig.InteractionStatus = {Insufficient = "1", Sufficient = "2"}
SMC_Common_Air_Duct.DuctTrackConfig = DuctTrackConfig
return SMC_Common_Air_Duct
