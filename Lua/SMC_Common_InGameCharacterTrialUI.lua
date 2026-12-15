local SMC_Common_InGameCharacterTrialUI = {}
SMC_Common_InGameCharacterTrialUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Activity_UpCharacterTrial_Details_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityUpCharacterTrial/UMG_Activity_UpCharacterTrial_Details_Popup.UMG_Activity_UpCharacterTrial_Details_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_InGameCharacterTrialUI/Controller/c_UMG_Activity_UpCharacterTrial_Details_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterTrialUI
  }
}
SMC_Common_InGameCharacterTrialUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_CharacterInfo",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_CharacterInfo.UMG_Activity_Common_CharacterInfo_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_CharacterInfo"
  }
}
return SMC_Common_InGameCharacterTrialUI
