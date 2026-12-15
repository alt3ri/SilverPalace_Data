local SMC_Common_OutsideAttributeUI = {}
SMC_Common_OutsideAttributeUI.SourceGroupTitleTextID = {Base = 1600000120, Extra = 1600000121}
SMC_Common_OutsideAttributeUI.WidgetPanelList = {
  {
    WidgetName = "UMG_AttributeList_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_OutsideAttributeUI/UMG_AttributeList_Main.UMG_AttributeList_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_OutsideAttributeUI/Controller/c_UMG_AttributeList_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.OutsideAttributeDisplayList,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_AttributeList_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_OutsideAttributeUI/UMG_AttributeList_Popup.UMG_AttributeList_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_OutsideAttributeUI/Controller/c_UMG_AttributeList_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_AttributeList_Deailt_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_OutsideAttributeUI/UMG_AttributeList_Deailt_Tips.UMG_AttributeList_Deailt_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_OutsideAttributeUI/Controller/c_UMG_AttributeList_Deailt_Tips"
  }
}
return SMC_Common_OutsideAttributeUI
