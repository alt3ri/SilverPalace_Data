local SMC_Common_VehicleSkinUI = {}
SMC_Common_VehicleSkinUI.WidgetPanelList = {
  {
    WidgetName = "UMG_VehicleSkinUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_VehicleUI/VehicleSkinUI/UMG_VehicleSkinUI_Main.UMG_VehicleSkinUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_VehicleHorseSkinUI/Controller/c_UMG_VehicleSkinUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.VehicleUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
return SMC_Common_VehicleSkinUI
