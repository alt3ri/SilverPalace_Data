local SMC_Common_CoffeeMakeEntranceUI = {}
SMC_Common_CoffeeMakeEntranceUI.WidgetPanelList = {
  {
    WidgetName = "UMG_IntelligenceCenter_LevelSelect",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/LevelSelect/UMG_IntelligenceCenter_LevelSelect.UMG_IntelligenceCenter_LevelSelect_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CoffeeMakeEntranceUI/Controller/c_UMG_IntelligenceCenter_LevelSelect",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GinkgoCafe,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bShowHomeButton = false
  }
}
return SMC_Common_CoffeeMakeEntranceUI
