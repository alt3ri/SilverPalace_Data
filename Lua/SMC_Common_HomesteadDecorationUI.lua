local SMC_Common_HomesteadDecorationUI = {}
SMC_Common_HomesteadDecorationUI.WidgetPanelList = {
  {
    WidgetName = "UMG_RealtySystem_Customize",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/Customize/UMG_RealtySystem_Customize.UMG_RealtySystem_Customize_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadDecorationUI/Controller/c_UMG_RealtySystem_Customize",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HomesteadDecorationUI,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Interval
      },
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Interval
      },
      {
        LogicKey = "LK_Key_A",
        TriggerType = UE.ESPUIInputTriggerType.Interval
      },
      {
        LogicKey = "LK_Key_D",
        TriggerType = UE.ESPUIInputTriggerType.Interval
      }
    },
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_HomesteadDecorationUI
