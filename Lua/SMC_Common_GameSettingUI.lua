local SMC_Common_GameSettingUI = {}
SMC_Common_GameSettingUI.WidgetPanelListForStartUp = {
  {
    WidgetName = "UMG_Setting_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/StartUp_GameSettingUI/UMG_Setting_Main_StartUp.UMG_Setting_Main_StartUp_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Main_StartUp",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GameSettingUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Setting_Popup_SelectVoice",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/StartUp_GameSettingUI/UMG_Setting_Popup_SelectVoice_StartUp.UMG_Setting_Popup_SelectVoice_StartUp_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Popup_SelectVoice_StartUp",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Popup_Decision_StartUp",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/UMG_Popup_Decision_StartUp.UMG_Popup_Decision_StartUp_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Popup_Decision_StartUp",
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  }
}
SMC_Common_GameSettingUI.WidgetPanelListForOther = {
  {
    WidgetName = "UMG_Setting_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameSettingUI/UMG_Setting_Main.UMG_Setting_Main_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GameSettingUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Setting_Color",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameSettingUI/UMG_Setting_Color.UMG_Setting_Color_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Color",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Setting_Change_Key",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameSettingUI/UMG_Setting_Change_Key.UMG_Setting_Change_Key_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Change_Key",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Setting_Popup_SelectVoice",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameSettingUI/UMG_Setting_Popup_SelectVoice.UMG_Setting_Popup_SelectVoice_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Popup_SelectVoice",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Setting_Popup_VoiceManager",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameSettingUI/UMG_Setting_Popup_SelectVoice.UMG_Setting_Popup_SelectVoice_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Popup_VoiceManager",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Setting_Popup_RedemptionCode",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameSettingUI/UMG_Setting_Popup_RedemptionCode.UMG_Setting_Popup_RedemptionCode_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GameSettingUI/Controller/c_UMG_Setting_Popup_RedemptionCode",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  }
}
SMC_Common_GameSettingUI.JumpList = {
  [1] = "UMG_Setting_Color",
  [2] = "UMG_Setting_Popup_SelectVoice",
  [3] = "UMG_Setting_Popup_RedemptionCode",
  [4] = "UMG_Setting_Popup_VoiceManager"
}
SMC_Common_GameSettingUI.GamepadKey = {
  [1] = "Gamepad_Special_Left",
  [2] = "Gamepad_LeftTrigger",
  [3] = "Gamepad_LeftShoulder",
  [4] = "Gamepad_Left2D",
  [5] = "Gamepad_DPad_Up",
  [6] = "Gamepad_DPad_Left",
  [7] = "Gamepad_DPad_Down",
  [8] = "Gamepad_Right2D",
  [9] = "Gamepad_Special_Right",
  [10] = "Gamepad_RightTrigger",
  [11] = "Gamepad_RightShoulder",
  [12] = "Gamepad_FaceButton_Top",
  [13] = "Gamepad_FaceButton_Right",
  [14] = "Gamepad_FaceButton_Bottom",
  [15] = "Gamepad_FaceButton_Left"
}
SMC_Common_GameSettingUI.GamepadKeyRichText = {
  [1] = "<img id=\"Gamepad_Special_Left\"/>",
  [2] = "<img id=\"Gamepad_LeftTrigger\"/>",
  [3] = "<img id=\"Gamepad_LeftShoulder\"/>",
  [4] = "<img id=\"Gamepad_Left2D\"/>",
  [5] = "<img id=\"Gamepad_DPad_Up\"/>",
  [6] = "<img id=\"Gamepad_DPad_Left\"/><img id=\"Gamepad_DPad_Right\"/>",
  [7] = "<img id=\"Gamepad_DPad_Down\"/>",
  [8] = "<img id=\"Gamepad_Right2D\"/>",
  [9] = "<img id=\"Gamepad_Special_Right\"/>",
  [10] = "<img id=\"Gamepad_RightTrigger\"/>",
  [11] = "<img id=\"Gamepad_RightShoulder\"/>",
  [12] = "<img id=\"Gamepad_FaceButton_Top\"/>",
  [13] = "<img id=\"Gamepad_FaceButton_Right\"/>",
  [14] = "<img id=\"Gamepad_FaceButton_Bottom\"/>",
  [15] = "<img id=\"Gamepad_FaceButton_Left\"/>"
}
SMC_Common_GameSettingUI.FloatButtonType = {
  [1] = {
    CheckIconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Setting/icon_settings_volume.icon_settings_volume",
    UnCheckIconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Setting/icon_settings_volume_mute.icon_settings_volume_mute"
  }
}
SMC_Common_GameSettingUI.EFirstLoginSetStep = {Step1 = 1, StepMax = 2}
SMC_Common_GameSettingUI.EDisplayState = {
  Hidden = 2,
  Editable = 1,
  Locked = 0
}
SMC_Common_GameSettingUI.ETrackButtonName_SettingMain = {
  Close = "1",
  TabClick = "2",
  FunctionClick = "3"
}
SMC_Common_GameSettingUI.ETrackButtonName_SettingSub = {
  FunctionClick = "1",
  Close = "2",
  Confirm = "3",
  Reset = "4"
}
SMC_Common_GameSettingUI.ETrackFunctionType = {
  Dropdown = "1",
  ToggleSlider = "2",
  Slider = "3",
  JumpButton = "4",
  KeyBinding = "5"
}
SMC_Common_GameSettingUI.ETrackModifiedType = {NotModified = "0", Modified = "1"}
SMC_Common_GameSettingUI.TrackActionName = {
  GameSetting = "GameSetting"
}
SMC_Common_GameSettingUI.AudioIDs = {
  14029,
  14033,
  14062
}
SMC_Common_GameSettingUI.EUserCenterStates = {
  FailedOpen = 0,
  Noraml = 1,
  ExitLogin = 10,
  SubmitCancellation = 12,
  ChangeBinding = 13,
  LoginFailure = 14
}
SMC_Common_GameSettingUI.UserCenterStates2Content = {
  [SMC_Common_GameSettingUI.EUserCenterStates.ExitLogin] = {Content = 1010310023, Btn = 1010310027},
  [SMC_Common_GameSettingUI.EUserCenterStates.SubmitCancellation] = {Content = 1010310025, Btn = 1010310028},
  [SMC_Common_GameSettingUI.EUserCenterStates.ChangeBinding] = {Content = 1010310024, Btn = 1010310028},
  [SMC_Common_GameSettingUI.EUserCenterStates.LoginFailure] = {Content = 1010310026, Btn = 1010310027}
}
SMC_Common_GameSettingUI.RedemptionCodeMaxLen = 20
SMC_Common_GameSettingUI.ViewModelVariableTable = {}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_SystemTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Switcher_PCOrPhone = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Swithcer_GamePad = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Special_Left1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_LeftTrigger1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_LeftShoulder1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Left2D1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_DPad_Up1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_DPad_Left1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_DPad_Down1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Right2D1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Special_Right1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_RightTrigger1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_RightShoulder1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Top1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Right1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Bottom1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Left1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeKeyTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeTip1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeFrom1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeTo1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeTip2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeFrom2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeTo2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeCanel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ChangeSure = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorRest = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorBright = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorSaturation = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorContrast = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorBrightValue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorSaturationValue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_ColorContrastValue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Progress_ColorBrightValue = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Progress_ColorSaturationValue = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Progress_ColorContrastValue = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_GamepadReset = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Special_Left2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_LeftTrigger2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_LeftShoulder2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Left2D2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_DPad_Up2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_DPad_Left2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_DPad_Down2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Right2D2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_Special_Right2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_RightTrigger2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_RightShoulder2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Top2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Right2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Bottom2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_Gamepad_FaceButton_Left2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Visibility_BtnReset = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Visibility_LeftKey = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Visibility_RightKey = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_LeftKey = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_RightKey = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Visibility_PCTab = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Visibility_PhoneTab = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Visibility_Gamepad = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_VoiceTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_VoiceCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.Text_VoiceConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GameSettingUI.ViewModelVariableTable.VoiceDefaultVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_GameSettingUI
