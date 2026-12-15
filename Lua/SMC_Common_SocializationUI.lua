local SMC_Common_SocializationUI = {}
SMC_Common_SocializationUI.TabID = {
  Profile = 1,
  FriendList = 2,
  AddFriend = 3,
  PSPlatformFriend = 4
}
SMC_Common_SocializationUI.PrimaryTitleTextID = 1011200017
SMC_Common_SocializationUI.TabConfig = {
  {
    ID = SMC_Common_SocializationUI.TabID.Profile,
    Name = "Profile",
    Title = 1011200019,
    IconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_businesscard.icon_title_businesscard",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ProfileUI,
    RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_Tab
  },
  {
    ID = SMC_Common_SocializationUI.TabID.FriendList,
    Name = "FriendList",
    Title = 1011200018,
    IconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_friendlist.icon_title_friendlist",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendUI,
    RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Friend_Tab
  },
  {
    ID = SMC_Common_SocializationUI.TabID.AddFriend,
    Name = "AddFriend",
    Title = 1011200020,
    IconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_addfriend.icon_title_addfriend",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.FriendUI
  }
}
SMC_Common_SocializationUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Socialization_MainFrame",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SocializationUI/UMG_Socialization_MainFrame.UMG_Socialization_MainFrame_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_SocializationUI/Controller/c_UMG_Socialization_MainFrame",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SocializationUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_SocializationUI
