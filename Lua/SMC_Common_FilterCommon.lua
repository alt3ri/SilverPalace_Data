local SMC_Common_FilterCommon = {}
SMC_Common_FilterCommon.WidgetPanelList = {
  {
    WidgetName = "UMG_Common_Filter_Menu_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/Filter/UMG_Common_Filter_Menu_List.UMG_Common_Filter_Menu_List_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FilterCommon/Controller/c_UMG_Common_Filter_Menu_List",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Common_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/Tips/UMG_Common_Tips.UMG_Common_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_FilterCommon/Controller/c_UMG_Common_Tips",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_FilterCommon.CommonListMenuAction = {
  Chat = 10001,
  ViewCard = 10002,
  EditRemark = 10003,
  AddBlacklist = 10004,
  Report = 10005,
  PSNMute = 10006,
  RemoveFriend = 10007,
  CloseChat = 10008,
  ViewPSCard = 10015
}
SMC_Common_FilterCommon.FriendBlackAddChannelBySource = {
  FriendList = "1",
  Chat = "2",
  ChatInitiateFriendList = "2",
  FriendAddList = "3",
  FriendSearchResultList = "4",
  FriendApplyList = "5"
}
return SMC_Common_FilterCommon
