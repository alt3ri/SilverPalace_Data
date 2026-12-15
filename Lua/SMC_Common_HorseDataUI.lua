local SMC_Common_HorseDataUI = {}
SMC_Common_HorseDataUI.ViewModelPath = "/Game/UI/CommonSubModule/SM_Common_HorseDataUI/VM_Common_HorseDataUI.VM_Common_HorseDataUI_C"
SMC_Common_HorseDataUI.WidgetPanelList = {
  {
    WidgetName = "UMG_VehicleOverviewUI_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_VehicleUI/VehicleOverviewUI/UMG_VehicleOverviewUI_Panel.UMG_VehicleOverviewUI_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HorseDataUI/Controller/c_UMG_VehicleOverviewUI_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.VehicleUI
  },
  {
    WidgetName = "UMG_VehicleOverviewUI_Attribute_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_VehicleUI/VehicleOverviewUI/UMG_VehicleOverviewUI_Attribute_Popup.UMG_VehicleOverviewUI_Attribute_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HorseDataUI/Controller/c_UMG_VehicleOverviewUI_Attribute_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_VehicleOverviewUI_Deailt_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_VehicleUI/VehicleOverviewUI/UMG_VehicleOverviewUI_Deailt_Tips.UMG_VehicleOverviewUI_Deailt_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HorseDataUI/Controller/c_UMG_VehicleOverviewUI_Deailt_Tips"
  }
}
return SMC_Common_HorseDataUI
