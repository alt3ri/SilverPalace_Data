local SMC_Common_LetterUI = {}
SMC_Common_LetterUI.AffinityReplyItemTypeList = {23}
SMC_Common_LetterUI.WidgetPanelList = {
  {
    WidgetName = "UMG_LetterUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_LetterUI/UMG_LetterUI_Main.UMG_LetterUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_LetterUI/Controller/c_UMG_LetterUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.LetterUI,
    bBindingDebug = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_LetterUI_Content",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_LetterUI/UMG_LetterUI_Content.UMG_LetterUI_Content_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_LetterUI/Controller/c_UMG_LetterUI_Content",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.LetterUI
  }
}
SMC_Common_LetterUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_LetterUI_Unopened",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_LetterUI/UMG_LetterUI_Unopened.UMG_LetterUI_Unopened_C",
    LuaFile = "Module/CommonSubModule/SubModule_LetterUI/Controller/c_UMG_LetterUI_Unopened"
  },
  {
    ControllerName = "UMG_LetterUI_Anonymous",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_LetterUI/UMG_LetterUI_Anonymous.UMG_LetterUI_Anonymous_C",
    LuaFile = "Module/CommonSubModule/SubModule_LetterUI/Controller/c_UMG_LetterUI_Anonymous"
  },
  {
    ControllerName = "UMG_LetterUI_Favorability",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_LetterUI/UMG_LetterUI_Favorability.UMG_LetterUI_Favorability_C",
    LuaFile = "Module/CommonSubModule/SubModule_LetterUI/Controller/c_UMG_LetterUI_Favorability"
  }
}
return SMC_Common_LetterUI
