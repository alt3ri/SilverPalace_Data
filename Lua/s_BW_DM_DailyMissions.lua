local s_BW_DM_DailyMissions = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_DM_DailyMissions:OnConstruct()
  self.DailyMissionTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DailyMissionTable)
  self.DailyMissionRewardTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DailyMissionRewardTable)
  self.DailyMissionInfo = {
    SumActivePoint = 0,
    MissionList = {}
  }
  self.DailyMissionRewardInfo = {}
  self.Handler_DailyMissionInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DAILY_MISSION_QUERY.cmd, self, self.recv_DailyMissionInfo)
  self.Handler_DailyMissionNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DAILY_MISSION_NTF.cmd, self, self.recv_DailyMissionNtf)
  self.Handler_DailyMissionReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DAILY_MISSION_REWARD_CLAIM.cmd, self, self.recv_DailyMissionReward)
  self.Handler_DailyActivityPoint = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DAILY_MISSION_ACTIVEPOINT_CLAIM.cmd, self, self.recv_DailyActivityPoint)
end

function s_BW_DM_DailyMissions:OnInitializeNetworkData()
  self:Req_DailyMissionsInfo()
end

function s_BW_DM_DailyMissions:OnInitialize()
end

function s_BW_DM_DailyMissions:OnUnInitialize()
  if self.Handler_DailyMissionInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_DailyMissionInfo)
    self.Handler_DailyMissionInfo = nil
  end
  if self.Handler_DailyMissionReward then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_DailyMissionReward)
    self.Handler_DailyMissionReward = nil
  end
  if self.Handler_DailyActivityPoint then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_DailyActivityPoint)
    self.Handler_DailyActivityPoint = nil
  end
  if self.Handler_DailyMissionNtf then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_DailyMissionNtf)
    self.Handler_DailyMissionNtf = nil
  end
  self.DailyMissionInfo = nil
  self.DailyMissionRewardInfo = nil
end

function s_BW_DM_DailyMissions:GetDailyMissionsInfo()
  return self.DailyMissionInfo
end

function s_BW_DM_DailyMissions:GetDailyMissionReward()
  return self.DailyMissionRewardInfo
end

function s_BW_DM_DailyMissions:Req_DailyMissionsInfo()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DAILY_MISSION_QUERY, {}, false)
end

function s_BW_DM_DailyMissions:Req_DailyMissionsReward()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DAILY_MISSION_REWARD_CLAIM, {}, true)
end

function s_BW_DM_DailyMissions:Req_DailyActivityPoint(mission_id)
  self.CurrentClaimMissionID = mission_id
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DAILY_MISSION_ACTIVEPOINT_CLAIM, {mission_id = mission_id}, true)
end

function s_BW_DM_DailyMissions:recv_DailyMissionNtf(msg)
  self:FormatDailyMissionInfo(msg.data)
  if self.ParentSubModule.Delegate_DailyMissionRefresh then
    self.ParentSubModule.Delegate_DailyMissionRefresh:Broadcast()
  end
end

function s_BW_DM_DailyMissions:recv_DailyMissionInfo(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_BW_DM_DailyMissions:recv_DailyMissionInfo result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  self:FormatDailyMissionInfo(msg.data)
  self.ParentSubModule.Delegate_DailyMissionInfo:Broadcast()
  self:TrackDataReport_DailyMission(true)
end

function s_BW_DM_DailyMissions:recv_DailyMissionReward(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_BW_DM_DailyMissions:recv_DailyMissionReward result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  local rewardList = {}
  local newRewardList = {}
  for _, rewardID in pairs(msg.reward_data.claimed_rewardids) do
    local rewardInfo = self.DailyMissionRewardInfo[rewardID]
    if rewardInfo and rewardInfo.IsGetReward == false then
      rewardInfo.IsGetReward = true
      for _, itemInfo in pairs(rewardInfo.ItemList) do
        if rewardList[itemInfo.ItemID] then
          rewardList[itemInfo.ItemID] = rewardList[itemInfo.ItemID] + itemInfo.ItemNum
          for key, value in pairs(newRewardList) do
            if value.id == itemInfo.ItemID then
              value.num = value.num + itemInfo.ItemNum
            end
          end
        else
          rewardList[itemInfo.ItemID] = itemInfo.ItemNum
          table.insert(newRewardList, {
            id = itemInfo.ItemID,
            num = itemInfo.ItemNum
          })
        end
      end
    end
  end
  if #newRewardList > 0 then
    local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
    if nil ~= SystemFunctionController then
      SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", newRewardList, "ObtainItemsUI")
    end
  end
  self.ParentSubModule.Delegate_DailyMissionReward:Broadcast(rewardList)
end

function s_BW_DM_DailyMissions:recv_DailyActivityPoint(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_BW_DM_DailyMissions:recv_DailyActivityPoint result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  self.DailyMissionInfo.SumActivePoint = msg.active_point
  local missionInfoList = self.DailyMissionInfo.MissionList
  local serverItemMap = {}
  for _, item in pairs(msg.mission_items) do
    serverItemMap[item.mission_id] = item
  end
  for _, missionInfo in pairs(missionInfoList) do
    local serverItem = serverItemMap[missionInfo.QuestID]
    if serverItem then
      local wasClaimed = missionInfo.IsGetActivePoint
      missionInfo.CurProgress = serverItem.progress
      missionInfo.IsGetActivePoint = serverItem.is_claimed
      if not wasClaimed and serverItem.is_claimed then
        self:TrackDataReport_DailyMission(false, missionInfo.QuestID, missionInfo.ActivityPoint, self.DailyMissionInfo.SumActivePoint)
      end
    end
  end
  self.ParentSubModule.Delegate_DailyMissionActivePoint:Broadcast()
end

function s_BW_DM_DailyMissions:GetAllActivePoint()
  return self.DailyMissionInfo and self.DailyMissionInfo.SumActivePoint
end

function s_BW_DM_DailyMissions:FormatDailyMissionInfo(dailyMissionData)
  local missionListData = dailyMissionData.mission_list_data
  local missionRewardData = dailyMissionData.reward_data
  if not self.DailyMissionInfo then
    return
  end
  self.DailyMissionInfo.SumActivePoint = dailyMissionData.active_point
  self.DailyMissionInfo.MissionList = {}
  for _, missionInfo in pairs(missionListData.mission_items) do
    local rowData = self.DailyMissionTbl[missionInfo.mission_id]
    if rowData then
      local newdata = {}
      newdata.QuestID = rowData.ID
      newdata.Desc = rowData.Name
      newdata.MaxProgress = rowData.NeedCount
      newdata.ActivityPoint = rowData.ActivePoint
      newdata.CurProgress = missionInfo.progress
      newdata.IsGetActivePoint = missionInfo.is_claimed
      newdata.JumpID = rowData.JumpID or 0
      self.DailyMissionInfo.MissionList[missionInfo.mission_id] = newdata
    end
  end
  for _, rowInfo in pairs(self.DailyMissionRewardTbl) do
    local info = {}
    info.ID = rowInfo.ID
    info.NeedActivePoint = rowInfo.NeedActivePoint
    info.ItemList = {}
    for _, item in pairs(rowInfo.Items) do
      local itemInfo = {}
      local itemarray = _SP.SPUtil.split(item, "=")
      itemInfo.ItemID = tonumber(itemarray[1])
      itemInfo.ItemNum = tonumber(itemarray[2])
      table.insert(info.ItemList, itemInfo)
    end
    info.IsGetReward = false
    for _, activityID in pairs(missionRewardData.claimed_rewardids) do
      if info.ID == activityID then
        info.IsGetReward = true
      end
    end
    self.DailyMissionRewardInfo[rowInfo.ID] = info
  end
end

function s_BW_DM_DailyMissions:PopErrorCode(errorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(errorCode)
  end
end

function s_BW_DM_DailyMissions:TrackDataReport_DailyMission(bIsMissionStart, CompletedMissionID, ActivityPoint, SumActivePoint)
  if bIsMissionStart then
    if self.DailyMissionInfo.MissionList then
      local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Daily_Mission")
      local event_data = _SP.TrackSystem:GetEventDataFromPool()
      event_data.action_id = DailyMissionActionID
      local MissionIDTable = {}
      local MissionInfoList = self.DailyMissionInfo.MissionList
      for MissionID, MissionInfo in pairs(MissionInfoList) do
        table.insert(MissionIDTable, MissionInfo.QuestID)
      end
      event_data.mission_id = table.concat(MissionIDTable, "_")
      local config = _SP.TrackSystem.Config
      _SP.Logger.LogWarn(string.format("[TRACK_TEST][DailyMission] CategoryType=Mission_Daily | sub=Mission_Distribution | action_id=%s | mission_id=%s | type=distribution", tostring(event_data.action_id or "nil"), tostring(event_data.mission_id or "nil")))
      _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Mission_Daily, config.SubCategoryType.Mission_Distribution, event_data)
    end
  else
    local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Daily_Mission")
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    event_data.action_id = DailyMissionActionID
    event_data.mission_id = CompletedMissionID
    event_data.activity_num = ActivityPoint
    event_data.resource_num = SumActivePoint
    local config = _SP.TrackSystem.Config
    _SP.Logger.LogWarn(string.format("[TRACK_TEST][DailyMission] CategoryType=Mission_Daily | sub=Mission_Done | action_id=%s | mission_id=%s | activity_num=%s | resource_num=%s | type=done", tostring(event_data.action_id or "nil"), tostring(event_data.mission_id or "nil"), tostring(event_data.activity_num or "nil"), tostring(event_data.resource_num or "nil")))
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Mission_Daily, config.SubCategoryType.Mission_Done, event_data)
  end
end

return s_BW_DM_DailyMissions
