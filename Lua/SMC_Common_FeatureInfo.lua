local SMC_Common_FeatureInfo = {}
SMC_Common_FeatureInfo.TitleTag = "<Title>"
SMC_Common_FeatureInfo.TitleTagEnd = "</>"
SMC_Common_FeatureInfo.ContentTagBegin = "<Text>"
SMC_Common_FeatureInfo.ContentTagEnd = "</>"
SMC_Common_FeatureInfo.WidgetPanelList = {
  {
    WidgetName = "UMG_FeatureInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FeatureInfo/UMG_FeatureInfo.UMG_FeatureInfo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FeatureInfo/Controller/c_UMG_FeatureInfo",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FeatureInfo,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    InputBindingList = {
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_Common_Popup_Details",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_Popup_Details.UMG_Common_Popup_Details_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_FeatureInfo/Controller/c_UMG_Common_Popup_Details",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FeatureInfo,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  }
}
SMC_Common_FeatureInfo.ContentWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_FeatureInfo/UMG_WidgetParser_Content.UMG_WidgetParser_Content_C"
SMC_Common_FeatureInfo.AudioIDs = {14029}
return SMC_Common_FeatureInfo
