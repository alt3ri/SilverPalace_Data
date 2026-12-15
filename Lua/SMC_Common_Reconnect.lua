local SMC_Common_Reconnect = {}
SMC_Common_Reconnect.Step = {
  Idle = 0,
  Basic = 1,
  Task = 2,
  UI = 3,
  Complete = 4
}
SMC_Common_Reconnect.StepTimeout = 15
SMC_Common_Reconnect.BasicFetchList = {
  {
    Name = "PlayerData",
    SubModuleName = nil,
    RequestFunc = function()
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ACCOUNT_INFO_QUERY_REQ, {}, false)
    end,
    WaitMsgName = "SC_ACCOUNT_INFO_QUERY_RSP"
  },
  {
    Name = "Item",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "BagData",
    RequestMethod = "_OnEstablish",
    WaitMsgName = "SC_ITEM_BAG_GET_LIST",
    WaitingKey = "Reconnect_BagData"
  },
  {
    Name = "Character",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "CharacterData",
    RequestMethod = "Request_CharacterList",
    WaitMsgName = "SC_RES_CHARACTER_LIST",
    WaitingKey = "Reconnect_CharacterData"
  },
  {
    Name = "Motive",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "MotiveData",
    RequestMethod = "_OnEstablish",
    WaitMsgName = "SC_MOTIVE_QUERY",
    WaitingKey = "Reconnect_MotiveData",
    SkipPageComplete = true
  },
  {
    Name = "Equipment",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "EquipmentData",
    RequestMethod = "_OnEstablish",
    WaitMsgName = "SC_EQUIPMENT_DATA",
    WaitingKey = "Reconnect_EquipmentData",
    SkipPageComplete = true
  },
  {
    Name = "Talent",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "TalentData",
    RequestMethod = "Request_TalentData",
    WaitMsgName = "SC_TALENT_QUERY",
    WaitingKey = "Reconnect_TalentData"
  },
  {
    Name = "Constellation",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "ConstellationData",
    RequestMethod = "Request_QueryConstellation",
    WaitMsgName = "SC_CONSTELLATION_QUERY_RSP",
    WaitingKey = "Reconnect_ConstellationData"
  },
  {
    Name = "Override",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "OverrideData",
    RequestMethod = "Request_Data",
    WaitMsgName = "SC_CHARACTER_OVERRIDE_LIST_RSP",
    WaitingKey = "Reconnect_OverrideData"
  },
  {
    Name = "CharacterTemp",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "CharacterTempData",
    RequestMethod = "Request_Data",
    WaitMsgName = "SC_TMP_CHARACTER_LIST_RSP",
    WaitingKey = "Reconnect_CharacterTempData"
  },
  {
    Name = "GuideBook",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "GuideBookData",
    RequestMethod = "_OnEstablish",
    WaitMsgName = "SC_CHARACTER_GUIDE_BOOK_RSP",
    WaitingKey = "Reconnect_GuideBookData"
  }
}
SMC_Common_Reconnect.TaskFetch = {
  Name = "Task",
  SubModuleName = "GameTaskSystem",
  SystemName = "TaskInfoSystem",
  RequestMethod = "RequestTaskListInfo",
  RequestArgs = {true},
  WaitMsgName = "SC_RES_TASK_LIST",
  WaitingKey = "Reconnect_TaskInfo"
}
SMC_Common_Reconnect.EdgeFetchList = {
  {
    Name = "Track",
    SubModuleName = "TaskNavModule",
    SystemName = "TaskNavSystem_Network",
    RequestMethod = "Req_InitTrackTaskData",
    WaitMsgName = "SC_TASK_TRACK_DATA_RSP",
    WaitingKey = "Reconnect_TaskTrack",
    PassWaitingList = true,
    UseTargetWaiting = true
  },
  {
    Name = "Team",
    SubModuleName = "PlayerDetailDataModule",
    SystemName = "TeamData",
    RequestMethod = "ReqTeamData",
    WaitMsgName = "SC_CHARACTER_TEAMS",
    WaitingKey = "Reconnect_TeamData"
  }
}
return SMC_Common_Reconnect
