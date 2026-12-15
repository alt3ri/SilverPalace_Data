local SMC_Common_CharacterMotivePreviewUI = {}
SMC_Common_CharacterMotivePreviewUI.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterShowPreview_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotivePreview/UMG_CharacterShowPreview_Main.UMG_CharacterShowPreview_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotivePreviewUI/Controller/c_UMG_CharacterShowPreview_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_MotivePreviewUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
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
    WidgetName = "UMG_CharacterMotive_ShowCard",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_ShowCard.UMG_CharacterMotive_ShowCard_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotivePreviewUI/Controller/c_UMG_CharacterMotivePreviewShowCard",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_CharacterMotivePreviewUI.MotiveInfoClass = "Module/CommonSubModule/SubModule_CharacterMotivePreviewUI/MotiveInfo/It_CSM_CM_MotivePreviewInfo"
SMC_Common_CharacterMotivePreviewUI.MotiveCardClass = "Module/CommonSubModule/SubModule_CharacterMotivePreviewUI/MotiveInfo/It_CSM_CM_MotivePreviewCard"
return SMC_Common_CharacterMotivePreviewUI
