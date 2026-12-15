local SMC_Common_ChooseReward = {}
SMC_Common_ChooseReward.ViewModelPath = "/Game/UI/CommonSubModule/SM_Common_ChooseReward/VM_Common_ChooseReward.VM_Common_ChooseReward_C"
SMC_Common_ChooseReward.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_Entrance_ChoiceReward_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_ChoiceReward_Popup.UMG_WPUI_Entrance_ChoiceReward_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ChooseReward/Controller/c_UMG_ChooseReward",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ChooseReward,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_ChooseReward
