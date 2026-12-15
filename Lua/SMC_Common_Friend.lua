local SMC_Common_Friend = {}
SMC_Common_Friend.LocIDs = {FriendApplyFullTag = 1011200107}
SMC_Common_Friend.WidgetPanelList = {
  {
    WidgetName = "UMG_Friend_Management",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_Management.UMG_Friend_Management_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_Management"
  },
  {
    WidgetName = "UMG_Friend_ApplyPopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Popup/UMG_Friend_ApplyPopup.UMG_Friend_ApplyPopup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_ApplyPopup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendApplyUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Friend_Blacklist",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Popup/UMG_Friend_Blacklist.UMG_Friend_Blacklist_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_Blacklist",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendBlackUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Friend_SearchResults",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_SearchResults.UMG_Friend_SearchResults_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_SearchResults",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendSearchUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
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
    WidgetName = "UMG_Friend_ReportMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_ReportMain.UMG_Friend_ReportMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_ReportMain",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Friend_ReportChat_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Popup/UMG_Friend_ReportChat_Popup.UMG_Friend_ReportChat_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_ReportChat_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_Friend.PathResidentPoolCounts = {
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_List.UMG_Friend_List_C"] = 100,
  ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_Item.UMG_Friend_Item_C"] = 100
}
SMC_Common_Friend.EReportType = {
  Name = 1,
  Introduction = 2,
  Chat = 3,
  Cheat = 4
}
return SMC_Common_Friend
