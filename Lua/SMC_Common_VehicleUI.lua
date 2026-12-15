local SMC_Common_VehicleUI = {}
SMC_Common_VehicleUI.ItemPreviewTabID = 3
SMC_Common_VehicleUI.WidgetPanelList = {
  {
    WidgetName = "UMG_VehicleUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_VehicleUI/UMG_VehicleUI_Main.UMG_VehicleUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_VehicleUI/Controller/c_UMG_VehicleUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.VehicleUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_VehicleUI
