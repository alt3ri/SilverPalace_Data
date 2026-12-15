local It_CSM_CA_ChallengeActivityDataStore = {}

function It_CSM_CA_ChallengeActivityDataStore:OnConstruct()
  self.ActivityDataMap = {}
end

function It_CSM_CA_ChallengeActivityDataStore:OnUnInitialize()
  self.ActivityDataMap = nil
end

function It_CSM_CA_ChallengeActivityDataStore:ApplyFullData(ActivityID, LevelDatas, RewardStates)
  local ActivityData = self:FindOrAddActivityData(ActivityID)
  ActivityData.LevelDataMap = {}
  ActivityData.TotalStarRewardMap = {}
  for _, LevelInfo in pairs(LevelDatas or {}) do
    local LevelID = LevelInfo.level_id
    if LevelID then
      local Data = {
        LevelID = LevelID,
        BestScore = LevelInfo.best_score or 0,
        IndexStar = {
          0,
          0,
          0
        },
        StartTime = LevelInfo.unlock_time or 0
      }
      for _, v in pairs(LevelInfo.index_star or {}) do
        Data.IndexStar[v] = 1
      end
      ActivityData.LevelDataMap[LevelID] = Data
    end
  end
  for _, RewardInfo in pairs(RewardStates or {}) do
    local RewardID = RewardInfo.ui_reward_id
    if RewardID then
      ActivityData.TotalStarRewardMap[RewardID] = {
        RewardID = RewardID,
        bCompleted = RewardInfo.is_completed == true,
        bClaimed = true == RewardInfo.has_claimed
      }
    end
  end
  ActivityData.bNetDataValid = true
  _SP.Logger.Log("[ChallengeActivity] ApplyFullData, ActivityID=%s", tostring(ActivityID))
end

function It_CSM_CA_ChallengeActivityDataStore:FindOrAddActivityData(ActivityID)
  local ActivityData = self.ActivityDataMap[ActivityID]
  if not ActivityData then
    ActivityData = {
      ActivityID = ActivityID,
      LevelDataMap = {},
      TotalStarRewardMap = {},
      bNetDataValid = false
    }
    self.ActivityDataMap[ActivityID] = ActivityData
  end
  return ActivityData
end

function It_CSM_CA_ChallengeActivityDataStore:MarkClaimableRewardsClaimed(ActivityID)
  local ActivityData = self.ActivityDataMap[ActivityID]
  if not ActivityData then
    return
  end
  for _, RewardInfo in pairs(ActivityData.TotalStarRewardMap) do
    if RewardInfo.bCompleted and not RewardInfo.bClaimed then
      RewardInfo.bClaimed = true
    end
  end
  _SP.Logger.Log("[ChallengeActivity] MarkClaimableRewardsClaimed, ActivityID=%s", tostring(ActivityID))
end

function It_CSM_CA_ChallengeActivityDataStore:GetLevelInfo(ActivityID, LevelID)
  local ActivityData = self.ActivityDataMap[ActivityID]
  return ActivityData and ActivityData.LevelDataMap[LevelID]
end

function It_CSM_CA_ChallengeActivityDataStore:GetTotalStarRewardInfo(ActivityID, RewardID)
  local ActivityData = self.ActivityDataMap[ActivityID]
  return ActivityData and ActivityData.TotalStarRewardMap[RewardID]
end

function It_CSM_CA_ChallengeActivityDataStore:GetTotalStarRewardList(ActivityID)
  local ActivityData = self.ActivityDataMap[ActivityID]
  return ActivityData and ActivityData.TotalStarRewardMap
end

function It_CSM_CA_ChallengeActivityDataStore:IsActivityDataValid(ActivityID)
  local ActivityData = self.ActivityDataMap[ActivityID]
  return nil ~= ActivityData and ActivityData.bNetDataValid == true
end

return It_CSM_CA_ChallengeActivityDataStore
