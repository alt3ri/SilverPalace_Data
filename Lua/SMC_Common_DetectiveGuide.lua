local SMC_Common_DetectiveGuide = {}
SMC_Common_DetectiveGuide.WidgetPanelList = {
  {
    WidgetName = "UMG_DetectiveGuideUI_MainPanel_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/Main/UMG_DetectiveGuideUI_MainPanel_V2.UMG_DetectiveGuideUI_MainPanel_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuide/Controller/c_UMG_DetectiveGuideUI_MainPanel_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DetectiveGuide,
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
    WidgetName = "UMG_DetectiveGuideUI_CharacterGuideBook",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/CharacterGuideBook/UMG_DetectiveGuideUI_CharacterGuideBook.UMG_DetectiveGuideUI_CharacterGuideBook_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuide/Controller/c_UMG_DetectiveGuideUI_CharacterGuideBook"
  }
}
return SMC_Common_DetectiveGuide
