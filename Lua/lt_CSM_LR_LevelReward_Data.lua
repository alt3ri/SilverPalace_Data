local lt_CSM_LR_LevelReward_Data = {}

function lt_CSM_LR_LevelReward_Data:OnConstruct(InTeamLevelRow, InRewardDatas, InWorldLevelData)
  self.Level = tonumber(InTeamLevelRow.ID) or 0
  self.Desc = _SP.DeepCopyTable(InTeamLevelRow.level_reward_desc or {}, {})
  self.RewardDropID = tonumber(InTeamLevelRow.level_reward_drop) or 0
  self.RewardDatas = {}
  self.bMilestone = nil ~= InWorldLevelData
  self.RequiredWorldLevel = 0
  self.BreakthroughTaskID = 0
  self.BreakthroughDesc = {}
  self.BreakthroughSwitcherIndex = nil
  self.State = _SP.MsgEnum.EnmPlayerLevelRewardState.ENM_PLAYER_LEVEL_REWARD_STATE_NONE
  self.bCompleted = false
  self.bClaimable = false
  self.bClaimed = false
  if InWorldLevelData then
    self.RequiredWorldLevel = InWorldLevelData.RequiredWorldLevel or 0
    self.BreakthroughTaskID = InWorldLevelData.BreakthroughTaskID or 0
    self.BreakthroughDesc = _SP.DeepCopyTable(InWorldLevelData.BreakthroughDesc or {}, {})
    self.BreakthroughSwitcherIndex = InWorldLevelData.BreakthroughSwitcherIndex
  end
  for _, RewardData in ipairs(InRewardDatas or {}) do
    self.RewardDatas[#self.RewardDatas + 1] = {
      ItemID = RewardData.ItemID,
      ItemCount = RewardData.ItemCount
    }
  end
end

function lt_CSM_LR_LevelReward_Data:UpdateStateByProto(InState)
  local StateEnum = _SP.MsgEnum.EnmPlayerLevelRewardState
  local State = tonumber(InState) or StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_NONE
  local bValid = State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_NONE or State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_NOT_REACHED or State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMABLE or State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMED
  if not bValid then
    return false, false
  end
  local bCompleted = State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMABLE or State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMED
  local bClaimable = State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMABLE
  local bClaimed = State == StateEnum.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMED
  local bChanged = self.State ~= State or self.bCompleted ~= bCompleted or self.bClaimable ~= bClaimable or self.bClaimed ~= bClaimed
  self.State = State
  self.bCompleted = bCompleted
  self.bClaimable = bClaimable
  self.bClaimed = bClaimed
  return bChanged, true
end

function lt_CSM_LR_LevelReward_Data:ResetProtocolState()
  local bChanged = self:UpdateStateByProto(_SP.MsgEnum.EnmPlayerLevelRewardState.ENM_PLAYER_LEVEL_REWARD_STATE_NONE)
  return bChanged
end

return lt_CSM_LR_LevelReward_Data
