local SMC_Common_Safe = {}
SMC_Common_Safe.SafeCustomEventName = "SafeInteract"
SMC_Common_Safe.SafeUnlockInputName = "SafeUnlockInput"
SMC_Common_Safe.MsgDigitLeft = "SafeDigitLeft"
SMC_Common_Safe.MsgDigitRight = "SafeDigitRight"
SMC_Common_Safe.MsgDigitUp = "SafeDigitUp"
SMC_Common_Safe.MsgDigitDown = "SafeDigitDown"
SMC_Common_Safe.MsgPasswordCorrect = "SafePasswordCorrect"
SMC_Common_Safe.WidgetPanelList = {
  {
    WidgetName = "UMG_SafeDepositBox_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SafeDepositBox/UMG_SafeDepositBox_Main.UMG_SafeDepositBox_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Safe/Controller/c_UMG_SafeDepositBox_Main",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    }
  }
}
return SMC_Common_Safe
