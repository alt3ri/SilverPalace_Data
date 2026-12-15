local SMC_Common_NewspaperUI = {}
SMC_Common_NewspaperUI.WidgetPanelList = {
  {
    WidgetName = "UMG_NewsPaper",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/UMG_NewsPaper.UMG_NewsPaper_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_NewspaperUI/Controller/c_UMG_NewsPaper",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.NewspaperMainUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_NewsPaper_History",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/UMG_NewsPaper_History.UMG_NewsPaper_History_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_NewspaperUI/Controller/c_UMG_NewsPaper_History",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.NewspaperHistoryUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_NewsPaper_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/UMG_NewsPaper_Popup.UMG_NewsPaper_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_NewspaperUI/Controller/c_UMG_NewsPaper_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_NewspaperUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_NewsPaper_Paper",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/Widgets/UMG_NewsPaper_Paper.UMG_NewsPaper_Paper_C",
    LuaFile = "Module/CommonSubModule/SubModule_NewspaperUI/Widgets/Controller/c_UMG_NewsPaper_Paper"
  }
}
SMC_Common_NewspaperUI.PathResidentPoolCounts = {
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/Widgets/UMG_NewsPaper_TagSamll.UMG_NewsPaper_TagSamll_C"] = 50,
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/Widgets/UMG_NewsPaper_RightList_Item.UMG_NewsPaper_RightList_Item_C"] = 20,
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/UMG_NewsPaper_Popup.UMG_NewsPaper_Popup_C"] = 5,
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/Widgets/UMG_NewsPaper_History_Tab_Item.UMG_NewsPaper_History_Tab_Item_C"] = 20,
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/Widgets/UMG_NewsPaper_Reply2.UMG_NewsPaper_Reply2_C"] = 10,
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NewsPaper/Widgets/UMG_NewsPaper_TagBig.UMG_NewsPaper_TagBig_C"] = 10
}
SMC_Common_NewspaperUI.TextID = {
  ClickBlankToClose = 1900999014,
  Newspaper = 1990600001,
  TimelyKiosk = 1990600002,
  InfoList = 1990600003,
  HistoryPaper = 1990600004,
  PastIssues = 1990600005,
  PublishPublication = 1990600006,
  RevenueEstimate = 1990600007,
  UnfinishedEdit = 1990600008,
  ConfirmPublish = 1990600009,
  PublishSuccess = 1990600010,
  Complete = 1990600011,
  NewMessage = 1990600012,
  MessageFrom = 1990600013,
  WaitRefresh = 1990600014,
  ReturnToList = 1990600015,
  NoMessageYet = 1990600016,
  ExitConfirmTitle = 1990600017,
  ExitConfirmContent = 1990600018,
  ConfirmPublishContent = 1990600019,
  PublishNewPaper = 1990600020,
  GreenCommentName = 1990600021,
  NoHistoryPaper = 1990600029
}
return SMC_Common_NewspaperUI
