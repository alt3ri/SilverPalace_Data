local SMC_Common_FriendUICommon = {}
SMC_Common_FriendUICommon.WidgetPanelList = {}
SMC_Common_FriendUICommon.FriendListSortID = {
  LastOnline = 1,
  AddedFriend = 2,
  DangerLevel = 3
}
SMC_Common_FriendUICommon.FriendListSortOptionList = {
  {
    ID = SMC_Common_FriendUICommon.FriendListSortID.LastOnline,
    Name = 1011200068
  },
  {
    ID = SMC_Common_FriendUICommon.FriendListSortID.AddedFriend,
    Name = 1011200069
  },
  {
    ID = SMC_Common_FriendUICommon.FriendListSortID.DangerLevel,
    Name = 1011200070
  }
}
SMC_Common_FriendUICommon.FriendAddSortID = {LastOnline = 1, DangerLevel = 3}
SMC_Common_FriendUICommon.FriendAddSortOptionList = {
  {
    ID = SMC_Common_FriendUICommon.FriendAddSortID.LastOnline,
    Name = 1011200068
  },
  {
    ID = SMC_Common_FriendUICommon.FriendAddSortID.DangerLevel,
    Name = 1011200070
  }
}
SMC_Common_FriendUICommon.FriendApplySortID = {
  LastOnline = 1,
  ApplyFriend = 2,
  DangerLevel = 3
}
SMC_Common_FriendUICommon.FriendApplySortOptionList = {
  {
    ID = SMC_Common_FriendUICommon.FriendApplySortID.LastOnline,
    Name = 1011200068
  },
  {
    ID = SMC_Common_FriendUICommon.FriendApplySortID.ApplyFriend,
    Name = 1011200096
  },
  {
    ID = SMC_Common_FriendUICommon.FriendApplySortID.DangerLevel,
    Name = 1011200070
  }
}
SMC_Common_FriendUICommon.SortOrder = {Asc = 1, Desc = 2}
return SMC_Common_FriendUICommon
