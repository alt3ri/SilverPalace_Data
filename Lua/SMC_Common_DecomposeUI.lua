local SMC_Common_DecomposeUI = {}
SMC_Common_DecomposeUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Bag_Decompose_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DecomposeUI/UMG_Bag_Decompose_Main.UMG_Bag_Decompose_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DecomposeUI/Controller/c_UMG_Bag_Decompose_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DecomposeUI,
    bBindingDebug = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Decompose_QuickSelect",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DecomposeUI/UMG_Decompose_QuickSelect.UMG_Decompose_QuickSelect_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_DecomposeUI/Controller/c_UMG_Decompose_QuickSelect",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Popup_DecomposeConfirm",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DecomposeUI/UMG_Popup_DecomposeConfirm.UMG_Popup_DecomposeConfirm_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DecomposeUI/Controller/c_UMG_Popup_DecomposeConfirm",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_DecomposeUI
