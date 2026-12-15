local SMC_Common_ConfirmAndPauseUI = {}
SMC_Common_ConfirmAndPauseUI.WidgetPanelList = {
  {
    WidgetName = "UMG_ConfirmAndPauseUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ConfirmAndPauseUI/UMG_ConfirmAndPauseUI_Main.UMG_ConfirmAndPauseUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ConfirmAndPauseUI/Controller/c_UMG_ConfirmAndPauseUI_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ConfirmAndPauseUI,
    bExclusiveInput = true,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_ConfirmAndPauseUI.DefaultPauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.Common
SMC_Common_ConfirmAndPauseUI.MainIconPath = {
  [1] = "/Game/UI/Common/Atlas/Sprites/Common/T_Comnon_Continue.T_Comnon_Continue",
  [2] = "/Game/UI/Common/Atlas/Sprites/Common/T_Comnon_Again.T_Comnon_Again",
  [3] = "/Game/UI/Common/Atlas/Sprites/Common/T_Comnon_Save.T_Comnon_Save",
  [4] = "/Game/UI/Common/Atlas/Sprites/Common/T_Comnon_Quit.T_Comnon_Quit",
  [5] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CombatTutorial/T_BasicTutorial_Icon.T_BasicTutorial_Icon"
}
SMC_Common_ConfirmAndPauseUI.BattleTutorialTextID = 1010100025
SMC_Common_ConfirmAndPauseUI.LevelInfoTitleTextID = 1880000125
SMC_Common_ConfirmAndPauseUI.DisabledToastTextID = 1000012234
SMC_Common_ConfirmAndPauseUI.ButtomIconPath = {
  [1] = "/Game/UI/Common/Atlas/Sprites/Common/T_Comnon_Icon_setUp.T_Comnon_Icon_setUp",
  [2] = "/Game/UI/Common/Atlas/Sprites/Common/T_Comnon_Icon_Photograph.T_Comnon_Icon_Photograph",
  [3] = "/Game/UI/Common/Atlas/Sprites/Common/T_Comnon_Icon_GetAway.T_Comnon_Icon_GetAway"
}
SMC_Common_ConfirmAndPauseUI.ButtomTransID = {
  [1] = 1000012163,
  [2] = 1000012164,
  [3] = 1000012165
}
SMC_Common_ConfirmAndPauseUI.ButtomGamepadKey = {
  [1] = "<img id=\"Gamepad_Special_Left\"/>",
  [2] = "<img id=\"Gamepad_FaceButton_Top\"/>",
  [3] = "<img id=\"Gamepad_FaceButton_Left\"/>"
}
return SMC_Common_ConfirmAndPauseUI
