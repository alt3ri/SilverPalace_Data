local SMC_VU_PSNBind = {}
SMC_VU_PSNBind.WidgetPanelList = {
  {
    WidgetName = "UMG_PSNBind_PrivacyPolicy",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_PSNBind/UMG_PSNBind_PrivacyPolicy.UMG_PSNBind_PrivacyPolicy_C",
    ZOrder = 0,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/Controller/c_UMG_PSNBind_PrivacyPolicy",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_PSNBind_LoginMethod",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_PSNBind/UMG_PSNBind_LoginMethod.UMG_PSNBind_LoginMethod_C",
    ZOrder = 0,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/Controller/c_UMG_PSNBind_LoginMethod",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block
  },
  {
    WidgetName = "UMG_PSNBind_Login",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_PSNBind/UMG_PSNBind_Login.UMG_PSNBind_Login_C",
    ZOrder = 0,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/Controller/c_UMG_PSNBind_Login",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_PSNBind_Success",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_PSNBind/UMG_PSNBind_Success.UMG_PSNBind_Success_C",
    ZOrder = 0,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/Controller/c_UMG_PSNBind_Success",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block
  }
}
return SMC_VU_PSNBind
