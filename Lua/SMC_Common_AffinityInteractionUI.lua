local SMC_Common_AffinityInteractionUI = {}
SMC_Common_AffinityInteractionUI.RelyOnActionToastID = 1951000138
SMC_Common_AffinityInteractionUI.SequenceBlockedToastID = 1951000137
SMC_Common_AffinityInteractionUI.WidgetPanelList = {
  {
    WidgetName = "UMG_AffinityUI_Action_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_Action/UMG_AffinityUI_Action_Panel.UMG_AffinityUI_Action_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityInteractionUI/Controller/c_UMG_AffinityUI_Action_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AffinityInteractionUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_AffinityInteractionUI
