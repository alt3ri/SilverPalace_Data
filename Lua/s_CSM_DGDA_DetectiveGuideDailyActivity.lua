local s_CSM_DGDA_DetectiveGuideDailyActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MaxCurActivityValue = 100
local ProgressRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.DailyActivity_ProgressReward

local function IsTableEmpty(Table)
  return not Table or next(Table) == nil
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnConstruct(waitingList)
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnInitialize(waitingList)
  self.CurActivityValue = 0
  self.DetectiveGuide = self:GetOtherSubModule("DetectiveGuide")
  self.EndProgressAnimEvent = _SP.DeclarationUtil.LuaDelegate()
  self.RefreshRewardListEvent = _SP.DeclarationUtil.LuaDelegate()
  self.RefreshMissionsListEvent = _SP.DeclarationUtil.LuaDelegate()
  self.RefreshActivePointEvent = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:GetDailyMissionsInfoList()
  if IsTableEmpty(self.DailyMissionsInfoList) then
    self.DailyMissionsInfoList = {}
    local DailyMissionsInfo = self.DailyMissionsModule:GetDailyMissionsInfo()
    if DailyMissionsInfo and DailyMissionsInfo.MissionList then
      for k, v in pairs(DailyMissionsInfo.MissionList) do
        self.DailyMissionsInfoList[#self.DailyMissionsInfoList + 1] = v
      end
      table.sort(self.DailyMissionsInfoList, self.SortDailyMissionsInfoList)
    end
  end
  return self.DailyMissionsInfoList or {}
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:GetDailyRewardInfoList()
  if IsTableEmpty(self.DailyRewardInfoList) then
    self:SyncDailyRewardInfoList(false)
  end
  return self.DailyRewardInfoList or {}
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:SyncDailyRewardInfoList(bMarkClaimedAsKnown)
  local DailyRewardInfoTable = self.DailyMissionsModule and self.DailyMissionsModule:GetDailyMissionsReward() or nil
  self.DailyRewardInfoList = {}
  for k, v in pairs(DailyRewardInfoTable or {}) do
    self.DailyRewardInfoList[#self.DailyRewardInfoList + 1] = v
  end
  table.sort(self.DailyRewardInfoList, self.SortDailyRewardInfoList)
  if bMarkClaimedAsKnown then
    self.HasGetRewardList = self.HasGetRewardList or {}
    for i, v in ipairs(self.DailyRewardInfoList) do
      if v.IsGetReward then
        self.HasGetRewardList[i] = true
      end
    end
  end
  return self.DailyRewardInfoList
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:GetUnLockRewardIdList()
  local unlockedIds = {}
  local rewardList = self:GetDailyRewardInfoList()
  local curActive = self:GetCurActivityValue()
  for _, reward in ipairs(rewardList) do
    if curActive >= reward.NeedActivePoint then
      table.insert(unlockedIds, reward.ID)
    end
  end
  return unlockedIds
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:GetClaimedRewardIdList()
  local claimedIds = {}
  local rewardList = self:GetDailyRewardInfoList()
  for _, reward in ipairs(rewardList) do
    if reward.IsGetReward then
      table.insert(claimedIds, reward.ID)
    end
  end
  return claimedIds
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:GetMaxUnlockedRewardId()
  local curActive = self:GetCurActivityValue()
  local rewardList = self:GetDailyRewardInfoList()
  for i = #rewardList, 1, -1 do
    if curActive >= rewardList[i].NeedActivePoint then
      return rewardList[i].ID
    end
  end
  return nil
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:GetCurActivityValue()
  if not self.CurActivityValue then
    if not self.DailyMissionsModule then
      self.DailyMissionsModule = self:GetOtherSubModule("DailyMissions")
    end
    local DailyMissionsInfo = self.DailyMissionsModule:GetDailyMissionsInfo()
    self.CurActivityValue = DailyMissionsInfo.SumActivePoint
  end
  return self.CurActivityValue
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnInitializeNetworkData(waitingList)
  self.HasGetRewardList = {}
  self.DailyMissionsInfoList = {}
  self.DailyRewardInfoList = {}
  self.DailyMissionsModule = self:GetOtherSubModule("DailyMissions")
  self.MissionsUpdatedBindID = self.DailyMissionsModule:RegisterDailyMissionInfoDelegate(self, self.OnDailyMissionsInfoUpdate)
  self.DailyMissionRefreshBindID = self.DailyMissionsModule:RegisterDailyMissionRefreshDelegate(self, self.OnDailyMissionRefresh)
  self.DailyMissionActivePointBindID = self.DailyMissionsModule:RegisterDailyMissionActivePointDelegate(self, self.OnDailyMissionsInfoUpdate)
  self.DailyRewardUpdateBindID = self.DailyMissionsModule:RegisterDailyRewardDelegate(self, self.UpdateDailyRewardInfo)
  self.bFirstInit = true
  self:ReqDailyMissionsInfo()
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnActive(waitingList)
  self:UpdateDailyMissionsInfoList()
  self.RefreshMissionsListEvent:ExecuteIfBind()
  if self.NeedForceRefreshRewardList then
    self.RefreshRewardListEvent:ExecuteIfBind(self:UpdateDailyRewardInfoList())
    self.NeedForceRefreshRewardList = false
  else
    self:SyncDailyRewardInfoList(true)
    self.RefreshRewardListEvent:ExecuteIfBind({})
  end
  self:TryRemovePageRedDotIfNeeded()
  self:UpdateProgressRewardRedDots()
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnClear(waitingList)
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:UpdateDailyMissionsInfoList()
  self.DailyMissionsInfoList = {}
  local DailyMissionsInfo = self.DailyMissionsModule:GetDailyMissionsInfo()
  if DailyMissionsInfo.SumActivePoint < self.CurActivityValue then
    self.DailyRewardInfoList = {}
    self.HasGetRewardList = {}
    local DailyRewardInfoTable = self.DailyMissionsModule:GetDailyMissionsReward()
    for k, v in pairs(DailyRewardInfoTable) do
      self.DailyRewardInfoList[#self.DailyRewardInfoList + 1] = v
    end
    table.sort(self.DailyRewardInfoList, self.SortDailyRewardInfoList)
  end
  self.CurActivityValue = DailyMissionsInfo.SumActivePoint
  self.RefreshActivePointEvent:ExecuteIfBind(DailyMissionsInfo.SumActivePoint)
  if not DailyMissionsInfo.MissionList then
    return
  end
  for k, v in pairs(DailyMissionsInfo.MissionList) do
    self.DailyMissionsInfoList[#self.DailyMissionsInfoList + 1] = v
  end
  table.sort(self.DailyMissionsInfoList, self.SortDailyMissionsInfoList)
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:GetMaxActivityValue()
  local list = self:GetDailyRewardInfoList()
  return list and list[#list] and list[#list].NeedActivePoint or 100
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnDailyMissionsInfoUpdate(DailyMissionsInfo)
  self:UpdateDailyMissionsInfoList()
  self.RefreshMissionsListEvent:ExecuteIfBind()
  if self.NeedForceRefreshRewardList then
    self.RefreshRewardListEvent:ExecuteIfBind(self:UpdateDailyRewardInfoList())
    self.NeedForceRefreshRewardList = false
  end
  self:TryRemovePageRedDotIfNeeded()
  self:UpdateProgressRewardRedDots()
  if self.bFirstInit then
    self.bFirstInit = false
    self:TrackDailyActivityInitData()
  end
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:TrackDailyActivityInitData()
  local DetectiveSystem = self.DetectiveGuide and self.DetectiveGuide.DetectiveGuideSystem
  local JumpFrom = DetectiveSystem and DetectiveSystem.JumpFrom
  if DetectiveSystem and DetectiveSystem.isDailyActivityTab then
    if DetectiveSystem.bJumpBack then
      self.ParentSubModule:TrackDailyMission("Exposure", nil, nil, {source = "3"})
    elseif DetectiveSystem.GuideMoudleName[JumpFrom] then
      self.ParentSubModule:TrackDailyMission("Exposure", nil, nil, {source = "1"})
    end
  end
  if DetectiveSystem and DetectiveSystem.isDailyActivityTab then
    DetectiveSystem.JumpFrom = nil
    DetectiveSystem.bJumpBack = nil
  end
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:TryRemovePageRedDotIfNeeded()
  local CurActivityValue = self:GetCurActivityValue()
  local rewardList = self:GetDailyRewardInfoList()
  for _, reward in ipairs(rewardList) do
    if not reward.IsGetReward and CurActivityValue >= reward.NeedActivePoint then
      return
    end
  end
  local MaxActivityValue = self:GetMaxActivityValue()
  if CurActivityValue < MaxActivityValue then
    local missionList = self:GetDailyMissionsInfoList()
    for _, mission in ipairs(missionList) do
      if mission.CurProgress >= mission.MaxProgress and not mission.IsGetActivePoint then
        return
      end
    end
  end
  local redDotUIModule = self:GetOtherSubModule("RedDotUI")
  if redDotUIModule then
    local redDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.DailyActivity_DetectiveGuide_Tab
    redDotUIModule:MarkStaticRedDotRead(redDotType)
    _SP.Logger.Log("DailyActivity tab static red dot removed (all completed).")
  end
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:IsDefaultIndexShow()
  if self.CurActivityValue < MaxCurActivityValue then
    return true
  end
  local DailyRewardInfoTable = self.DailyRewardInfoList
  for k, v in pairs(DailyRewardInfoTable) do
    if not v.IsGetReward then
      return true
    end
  end
  return false
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:UpdateProgressRewardRedDots()
  local redDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not redDotUIModule then
    return
  end
  local curActive = self:GetCurActivityValue()
  if not curActive then
    return
  end
  local rewardList = self:GetDailyRewardInfoList()
  if not rewardList or 0 == #rewardList then
    return
  end
  for i, reward in ipairs(rewardList) do
    local shouldShow = curActive >= reward.NeedActivePoint and not reward.IsGetReward
    redDotUIModule:SetRedDotActive(ProgressRedDotType, reward.ID, shouldShow, "DailyActivity_ProgressReward_" .. reward.ID)
  end
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:UpdateDailyRewardInfoList()
  local NeedGetAnimationList = {}
  local DailyRewardInfoTable = self.DailyMissionsModule:GetDailyMissionsReward()
  local OldRewardClaimedMap = {}
  local OldRewardCount = 0
  for _, OldRewardInfo in ipairs(self.DailyRewardInfoList or {}) do
    if OldRewardInfo and OldRewardInfo.ID then
      OldRewardClaimedMap[OldRewardInfo.ID] = OldRewardInfo.IsGetReward
      OldRewardCount = OldRewardCount + 1
    end
  end
  self.DailyRewardInfoList = {}
  for k, v in pairs(DailyRewardInfoTable) do
    self.DailyRewardInfoList[#self.DailyRewardInfoList + 1] = v
  end
  table.sort(self.DailyRewardInfoList, self.SortDailyRewardInfoList)
  self.HasGetRewardList = self.HasGetRewardList or {}
  for i, v in ipairs(self.DailyRewardInfoList) do
    if v.IsGetReward then
      local OldClaimedStatus = OldRewardClaimedMap[v.ID]
      local bIsNewlyClaimed = OldRewardCount > 0 and false == OldClaimedStatus
      if bIsNewlyClaimed and not self.HasGetRewardList[i] then
        NeedGetAnimationList[i] = true
      end
      self.HasGetRewardList[i] = true
    else
      self.HasGetRewardList[i] = false
    end
  end
  return NeedGetAnimationList
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnDailyMissionRefresh(DailyMissionsInfo)
  self:ReqDailyMissionsInfo()
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:ReqDailyMissionsInfo()
  self.DailyMissionsModule:Req_DailyMissionsInfo()
  self.NeedForceRefreshRewardList = true
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:UpdateDailyRewardInfo(DailyRewardInfo)
  self.EndProgressAnimEvent:ExecuteIfBind()
  local NeedGetAnimationList = self:UpdateDailyRewardInfoList()
  self.RefreshRewardListEvent:ExecuteIfBind(NeedGetAnimationList)
  self:TryRemovePageRedDotIfNeeded()
  self:UpdateProgressRewardRedDots()
end

function s_CSM_DGDA_DetectiveGuideDailyActivity:OnUnInitialize()
  self.DailyMissionsModule:UnRegisterDailyMissionInfoDelegate(self.MissionsUpdatedBindID)
  self.DailyMissionsModule:UnRegisterDailyMissionRefreshDelegate(self.DailyMissionRefreshBindID)
  self.DailyMissionsModule:UnRegisterDailyRewardDelegate(self.DailyRewardUpdateBindID)
  self.DailyMissionsModule:UnRegisterDailyMissionActivePointDelegate(self.DailyMissionActivePointBindID)
end

function s_CSM_DGDA_DetectiveGuideDailyActivity.SortDailyRewardInfoList(a, b)
  return a.NeedActivePoint < b.NeedActivePoint
end

function s_CSM_DGDA_DetectiveGuideDailyActivity.SortDailyMissionsInfoList(a, b)
  local a_IsComplete = a.CurProgress == a.MaxProgress
  local b_IsComplete = b.CurProgress == b.MaxProgress
  local a_Weight, b_Weight
  if a_IsComplete then
    a_Weight = a.IsGetActivePoint and 3 or 1
  else
    a_Weight = 2
  end
  if b_IsComplete then
    b_Weight = b.IsGetActivePoint and 3 or 1
  else
    b_Weight = 2
  end
  if a_Weight ~= b_Weight then
    return a_Weight < b_Weight
  end
  return a.QuestID < b.QuestID
end

return s_CSM_DGDA_DetectiveGuideDailyActivity
