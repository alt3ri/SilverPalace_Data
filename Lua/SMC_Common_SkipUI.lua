local SMC_Common_SkipUI = {}
SMC_Common_SkipUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Scenario_Skip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/Scenario_Customize/UMG_Scenario_Skip.UMG_Scenario_Skip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_SkipUI/Controller/c_UMG_Scenario_Skip",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SkipUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
return SMC_Common_SkipUI
