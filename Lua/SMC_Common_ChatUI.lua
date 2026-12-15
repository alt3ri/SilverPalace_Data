local SMC_Common_ChatUI = {}
SMC_Common_ChatUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Chat_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ChatUI/UMG_Chat_Main.UMG_Chat_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ChatUI/Controller/c_UMG_Chat_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ChatUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Friend_NotePopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Popup/UMG_Friend_NotePopup.UMG_Friend_NotePopup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_NotePopup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Chat_Expression",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ChatUI/Expression/UMG_Chat_Expression.UMG_Chat_Expression_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ChatUI/Expression/Controller/c_UMG_Chat_Expression"
  },
  {
    WidgetName = "UMG_Chat_InitiateMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ChatUI/UMG_Chat_InitiateMain.UMG_Chat_InitiateMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ChatUI/Controller/c_UMG_Chat_InitiateMain",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ChatInitiateUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Friend_ReportMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_ReportMain.UMG_Friend_ReportMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_ReportMain",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Friend_ReportChat_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Popup/UMG_Friend_ReportChat_Popup.UMG_Friend_ReportChat_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_ReportChat_Popup"
  }
}
SMC_Common_ChatUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Chat_List",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ChatUI/Main/UMG_Chat_List.UMG_Chat_List_C",
    LuaFile = "Module/CommonSubModule/SubModule_ChatUI/Controller/c_UMG_Chat_List"
  }
}
SMC_Common_ChatUI.PathResidentPoolCounts = {
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_List.UMG_Friend_List_C"] = 100,
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_Item.UMG_Friend_Item_C"] = 100
}
SMC_Common_ChatUI.TextID = {
  Title = 1011210000,
  StartConversation = 1011210001,
  Loading = 1011210002,
  Send = 1011210003,
  InputHint = 1011210004,
  EmptyChat = 1011210005,
  MessageTooLong = 1011210006,
  AllHistoryLoaded = 1011210007,
  StartChat = 1011210008,
  SearchFriendHint = 1011200023,
  TimeFormat = 1011210009,
  TimeYesterday = 1011210010
}
return SMC_Common_ChatUI
