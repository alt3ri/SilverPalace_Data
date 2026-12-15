local lt_CSM_AT_ActivityTask_Data = {}

function lt_CSM_AT_ActivityTask_Data:OnConstruct(InActivityID, InTaskID, InActivityTaskRow)
  self.ActivityID = tonumber(InActivityID) or 0
  if self.ActivityID <= 0 then
    self:InitDefaultTaskData()
    _SP.Logger.LogWarn("lt_CSM_AT_ActivityTask_Data:OnConstruct Invalid ActivityID:%d", self.ActivityID)
  else
    self:InitTaskDataByConfig(InTaskID, InActivityTaskRow)
  end
end

function lt_CSM_AT_ActivityTask_Data:InitDefaultTaskData()
  self.bUnlock = false
  self.bFinished = false
  self.bClaimed = false
  self.TaskID = 0
  self.GroupID = 0
  self.Target = 0
  self.Progress = 0
  self.RewardDatas = {}
  self.Title = 0
  self.Desc = 0
  self.UnlockTaskID = 0
  self.UnlockTaskDesc = 0
  self.UnlockOffset = 0
  self.UnlockTime = 0
  self.JumpSystemID = 0
  self.SubType = 0
  self.bRewardClaimable = false
  self.Args = {}
  self.Params = {}
  self.ParamMap = {}
end

function lt_CSM_AT_ActivityTask_Data:InitTaskDataByConfig(InTaskID, InActivityTaskRow)
  self.bUnlock = false
  self.bFinished = false
  self.bClaimed = false
  self.TaskID = InTaskID
  self.GroupID = InActivityTaskRow.GroupId or 0
  self.Target = InActivityTaskRow.NeedCount or 0
  self.Progress = 0
  self.Title = InActivityTaskRow.Title or 0
  self.Desc = InActivityTaskRow.Desc or 0
  self.UnlockTaskID = InActivityTaskRow.UnlockTaskID or 0
  self.UnlockTaskDesc = InActivityTaskRow.UnlockTaskDesc or 0
  self.UnlockOffset = 0
  self.UnlockTime = 0
  self.JumpSystemID = InActivityTaskRow.JumpSys or 0
  self.SubType = InActivityTaskRow.SubType or 0
  self.Args = InActivityTaskRow.Args or {}
  self.Params = InActivityTaskRow.Param or {}
  self:InitParamMapByConfig(self.Params)
  if InActivityTaskRow.RewardAbandon == nil then
    self.bRewardClaimable = true
  else
    self.bRewardClaimable = 0 == InActivityTaskRow.RewardAbandon
  end
  self:InitRewardDatasByConfig(InActivityTaskRow.Reward or {})
end

function lt_CSM_AT_ActivityTask_Data:InitParamMapByConfig(InParams)
  self.ParamMap = {}
  local ParamList = InParams
  if type(InParams) == "string" then
    ParamList = {InParams}
  elseif type(InParams) ~= "table" then
    return
  end
  for _, ParamGroup in ipairs(ParamList) do
    if type(ParamGroup) == "string" then
      local ParamEntries = _SP.SPUtil.split(ParamGroup, "#", true) or {}
      for _, Param in ipairs(ParamEntries) do
        local SeparatorIndex = string.find(Param, ":", 1, true)
        if SeparatorIndex and SeparatorIndex > 1 then
          local ParamName = string.sub(Param, 1, SeparatorIndex - 1)
          self.ParamMap[ParamName] = string.sub(Param, SeparatorIndex + 1)
        end
      end
    end
  end
end

function lt_CSM_AT_ActivityTask_Data:InitRewardDatasByConfig(InRewardDatas)
  self.RewardDatas = {}
  if next(InRewardDatas) == nil then
    _SP.Logger.LogWarn("lt_CSM_AT_ActivityTask_Data:InitRewardDatasByConfig InRewardDatas is nil, TaskID:%d", self.TaskID)
    return
  else
    for _, RewardData in ipairs(InRewardDatas) do
      local SplitStrings = _SP.SPUtil.split(RewardData, "=")
      if #SplitStrings >= 2 then
        local ItemID = tonumber(SplitStrings[1])
        local ItemCount = tonumber(SplitStrings[2])
        if nil ~= ItemID and nil ~= ItemCount then
          self.RewardDatas[#self.RewardDatas + 1] = {ItemID = ItemID, ItemCount = ItemCount}
        end
      end
    end
  end
end

function lt_CSM_AT_ActivityTask_Data:InitRewardDatasByArgs(InArgs)
  self.RewardDatas = {}
  if next(InArgs) == nil then
    _SP.Logger.LogWarn("lt_CSM_AT_ActivityTask_Data:InitRewardDatasByArgs InArgs is nil, TaskID:%d", self.TaskID)
    return
  end
  local TaskID = tonumber(InArgs[1])
  if not TaskID then
    return
  end
  local TaskData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TasksList_QuestMain, TaskID)
  if not TaskData then
    _SP.Logger.LogWarn("lt_CSM_AT_ActivityTask_Data:InitRewardDatasByArgs Can not find TaskData in P_TasksList_QuestMain! TaskID:%s", tostring(TaskID))
    return
  end
  local RewardItems = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskData.ui_reward_id)
  if not RewardItems then
    return
  end
  for _, RewardInfo in ipairs(RewardItems) do
    local RewardParams = _SP.SPUtil.split(RewardInfo, "=")
    self.RewardDatas[#self.RewardDatas + 1] = {
      ItemID = tonumber(RewardParams[1]),
      ItemCount = tonumber(RewardParams[2])
    }
  end
end

function lt_CSM_AT_ActivityTask_Data:InitUnlockTimeByGroupConfig(UnlockOffset, ActivityStartTime)
  self.UnlockOffset = UnlockOffset or 0
  self.UnlockTime = ActivityStartTime + self.UnlockOffset
end

function lt_CSM_AT_ActivityTask_Data:UpdateDataByProto(InMsgInfo)
  self.Progress = InMsgInfo.progress or 0
  self.bFinished = InMsgInfo.is_finished or false
  self.bClaimed = InMsgInfo.has_claimed or false
  self.bUnlock = true
end

function lt_CSM_AT_ActivityTask_Data:SetClaimed(bClaimed)
  self.bClaimed = bClaimed or false
end

function lt_CSM_AT_ActivityTask_Data:GetGroupID()
  return self.GroupID or 0
end

function lt_CSM_AT_ActivityTask_Data:GetTarget()
  return self.Target or 0
end

function lt_CSM_AT_ActivityTask_Data:GetRewardDatas()
  return self.RewardDatas or {}
end

function lt_CSM_AT_ActivityTask_Data:GetTitle()
  return self.Title or 0
end

function lt_CSM_AT_ActivityTask_Data:GetDesc()
  return self.Desc or 0
end

function lt_CSM_AT_ActivityTask_Data:GetJumpSystemID()
  return self.JumpSystemID or 0
end

return lt_CSM_AT_ActivityTask_Data
