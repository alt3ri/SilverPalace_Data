local SMC_BW_WantedPosterTalentUI = {}
SMC_BW_WantedPosterTalentUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_TalentTree_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/UMG_WP_TalentTree_Main.UMG_WP_TalentTree_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/Controller/c_UMG_WP_TalentTree_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_WP_TalentUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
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
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    },
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_WP_TalentTree_Info",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/UMG_WP_TalentTree_Info.UMG_WP_TalentTree_Info_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/Controller/c_UMG_WP_TalentTree_Info",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_WP_TalentUI
  }
}
return SMC_BW_WantedPosterTalentUI
