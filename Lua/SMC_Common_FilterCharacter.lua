local SMC_Common_FilterCharacter = {}
SMC_Common_FilterCharacter.WidgetPanelList = {
  {
    WidgetName = "UMG_FilterCharacter_Popup_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FilterCharacter/UMG_FilterCharacter_Popup_V2.UMG_FilterCharacter_Popup_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FilterCharacter/Controller/c_UMG_FilterCharacter_Popup_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterFilterUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_FilterCharacter
