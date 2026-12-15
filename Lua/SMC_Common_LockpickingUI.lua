local SMC_Common_LockpickingUI = {}
SMC_Common_LockpickingUI.PinEmptyExitDelay = 1.5
SMC_Common_LockpickingUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Lockpick_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_LockpickingUI/UMG_Lockpick_Main.UMG_Lockpick_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_LockpickingUI/Controller/c_UMG_Lockpick_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.LockpickingUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Space",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
return SMC_Common_LockpickingUI
