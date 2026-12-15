local lt_CSM_A_Activity_Data = {}
lt_CSM_A_Activity_Data.INVALID_ACTIVITY_LEVEL = 9999

function lt_CSM_A_Activity_Data:OnConstruct(InActivityID)
  self.ActivityID = tonumber(InActivityID) or 0
  if self.ActivityID <= 0 then
    self.bValid = false
    self:InitDefaultActivityData()
    _SP.Logger.LogWarn("lt_CSM_A_Activity_Data:OnConstruct Invalid ActivityID:%d", self.ActivityID)
  else
    self:InitActivityDataByConfig()
  end
end

function lt_CSM_A_Activity_Data:InitDefaultActivityData()
  self.bValid = false
  self.ActivityType = 0
  self.SortID = 0
  self.Name = 0
  self.Desc = 0
  self.FeatureInfoID = 0
  self.FeatureKey = ""
  self.ClientSystemType = 0
  self.UMGName = ""
  self.DisplayLevel = self.INVALID_ACTIVITY_LEVEL
  self.UnlockLevel = self.INVALID_ACTIVITY_LEVEL
  self.FeatureLock = 0
  self.UnlockTaskInfos = {}
  self.bPreUnlock = false
  self.PreUnlockTaskID = 0
  self.PreUnlockTaskType = 0
  self.RecommendTaskID = 0
  self.RecommendTaskType = 0
  self.RewardDatas = {}
  self.StartTime = 0
  self.EndTime = 0
  self.bLimitTime = false
  self.JumpSysType = 0
  self.JumpSystemID = 0
  self.ActivityState = 0
  self.bShowPermanentInLimitedTab = false
end

function lt_CSM_A_Activity_Data:InitActivityDataByConfig()
  local ActivityRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_NewActivityTable, self.ActivityID)
  if ActivityRow then
    self.bValid = true
    self.ActivityType = ActivityRow.Type
    self.ClientSystemType = ActivityRow.ClientSystemType or 0
    self.UMGName = ActivityRow.UMGName or ""
    self.SortID = ActivityRow.SortID or 0
    self.Name = ActivityRow.Name or ""
    self.Desc = ActivityRow.Desc or ""
    self.BGPath = ActivityRow.BGPath or ""
    self.FeatureInfoID = ActivityRow.InfoID or 0
    self.FeatureKey = ""
    self.DisplayLevel = ActivityRow.ShowLock or 0
    self.UnlockLevel = ActivityRow.LevelLock or 0
    self.FeatureLock = ActivityRow.FeatureLock or 0
    self.UnlockTasks = _SP.CopyTable(ActivityRow.TaskLock, {})
    self.UnlockTaskInfos = {}
    self.bPreUnlock = ActivityRow.PreUnlockOrNot or false
    self.PreUnlockTaskID = ActivityRow.TaskPreUnlock or 0
    self.PreUnlockTaskType = 0
    self.RecommendTaskID = ActivityRow.TaskRecommend or 0
    self.RecommendTaskType = 0
    self.RewardDatas = {}
    self.StartTime = 0
    self.EndTime = 0
    self.bLimitTime = false
    self.JumpSysType = ActivityRow.JumpSysType or 0
    self.JumpSystemID = ActivityRow.JumpSys or 0
    self.ActivityState = _SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_NONE
    self.bShowPermanentInLimitedTab = ActivityRow.ShowUnlimitedInLimitTab or false
    self.CurrencyList = {}
    self:InitRewardDatasByConfig(ActivityRow.RewardPreview or {})
    self:InitFeatureInfoKey()
    self:InitCurrencyListByConfig(ActivityRow.CurrencyDisplay or {})
  else
    self:InitDefaultActivityData()
    _SP.Logger.LogWarn("lt_CSM_A_Activity_Data:OnConstruct InitActivityDataByConfig cant find this ActivityConfig in P_NewActivityTable ActivityID:%d", self.ActivityID)
  end
end

function lt_CSM_A_Activity_Data:InitRewardDatasByConfig(RewardPreview)
  RewardPreview = RewardPreview or {}
  self.RewardDatas = {}
  local ConfigLength = #RewardPreview
  if 0 == ConfigLength then
    return
  end
  for i = 1, ConfigLength // 2 do
    local RewardItemID = tonumber(RewardPreview[2 * i - 1]) or 0
    local RewardItemCount = tonumber(RewardPreview[2 * i]) or 0
    if RewardItemID > 0 then
      local RewardData = {ItemID = RewardItemID, ItemCount = RewardItemCount}
      self.RewardDatas[#self.RewardDatas + 1] = RewardData
    else
      _SP.Logger.LogWarn("lt_CSM_A_Activity_Data:InitRewardDatasByConfig Error !!! ActivityID:%d, Index:%d, ItemID:%d, ItemCount:%d ", self.ActivityID, i, RewardItemID, RewardItemID)
    end
  end
end

function lt_CSM_A_Activity_Data:InitCurrencyListByConfig(CurrencyConfig)
  CurrencyConfig = CurrencyConfig or {}
  self.CurrencyList = {}
  for _, CurrencyInfo in ipairs(CurrencyConfig) do
    local StrCurrencyInfo = _SP.SPUtil.split(CurrencyInfo, "=")
    if #StrCurrencyInfo >= 2 then
      local ItemID = tonumber(StrCurrencyInfo[1]) or 0
      local IsShowAdd = 1 == tonumber(StrCurrencyInfo[2])
      if ItemID > 0 then
        self.CurrencyList[#self.CurrencyList + 1] = {ItemID = ItemID, IsShowAdd = IsShowAdd}
      end
      self.CurrencyList[#self.CurrencyList + 1] = {ItemID = ItemID, IsShowAdd = IsShowAdd}
    end
  end
end

function lt_CSM_A_Activity_Data:InitRewardDatasByProto(ItemIDCountList)
  ItemIDCountList = ItemIDCountList or {}
  self.RewardDatas = {}
  for _, RewardInfo in ipairs(ItemIDCountList) do
    if RewardInfo.item_id > 0 and RewardInfo.count >= 0 then
      local RewardData = {
        ItemID = RewardInfo.item_id,
        ItemCount = RewardInfo.count
      }
      self.RewardDatas[#self.RewardDatas + 1] = RewardData
    end
  end
end

function lt_CSM_A_Activity_Data:InitUnlockTaskInfosByProto(InTaskIDTypeInfos)
  InTaskIDTypeInfos = InTaskIDTypeInfos or {}
  self.UnlockTasks = {}
  self.UnlockTaskInfos = {}
  for _, TaskIDInfo in ipairs(InTaskIDTypeInfos) do
    local TaskID = TaskIDInfo.task_id or 0
    if TaskID > 0 then
      local TaskType = TaskIDInfo.task_type or 0
      self.UnlockTasks[#self.UnlockTasks + 1] = TaskID
      self.UnlockTaskInfos[TaskID] = TaskType
    else
      _SP.Logger.LogWarn("lt_CSM_A_Activity_Data:InitUnlockTaskInfosByProto TaskID:%d is invalid", TaskID)
    end
  end
end

function lt_CSM_A_Activity_Data:InitCurrencyListByProto(DisplayCurrencies)
  DisplayCurrencies = DisplayCurrencies or {}
  self.CurrencyList = {}
  for _, DisplayCurrency in ipairs(DisplayCurrencies) do
    local ItemID = DisplayCurrency.currency_id or 0
    local IsShowAdd = DisplayCurrency.show_add > 0
    if ItemID > 0 then
      self.CurrencyList[#self.CurrencyList + 1] = {ItemID = ItemID, IsShowAdd = IsShowAdd}
    end
  end
end

function lt_CSM_A_Activity_Data:InitFeatureInfoKey()
  if not self:IsValid() then
    return
  end
  local C_FeatureInfoRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FeatureInfoTable, self.FeatureInfoID)
  if C_FeatureInfoRow then
    self.FeatureKey = C_FeatureInfoRow.FeatureKey or ""
  end
end

function lt_CSM_A_Activity_Data:IsValid()
  return self.bValid or false
end

function lt_CSM_A_Activity_Data:IsLimitTime()
  return self:IsValid() and self.bLimitTime
end

function lt_CSM_A_Activity_Data:IsUnlocked()
  return self:IsValid() and self.ActivityState == _SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_RUNNING
end

function lt_CSM_A_Activity_Data:CanUnlock()
  if not self:IsValid() then
    return false
  end
  if not self:CanPreUnlock() then
    return false
  end
  return self.ActivityState == _SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_UNLOCKABLE
end

function lt_CSM_A_Activity_Data:CanPreUnlock()
  if not self:IsValid() then
    return false
  end
  return self.bPreUnlock
end

function lt_CSM_A_Activity_Data:IsFinished()
  return self:IsValid() and self.ActivityState == _SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_COMPLETED
end

function lt_CSM_A_Activity_Data:IsExpired()
  return self:IsValid() and self.ActivityState == _SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_ENDED
end

function lt_CSM_A_Activity_Data:UpdateActivityDataByServer(MsgInfo)
  if self.ActivityID ~= MsgInfo.activity_id then
    _SP.Logger.LogError("lt_CSM_A_Activity_Data:UpdateActivityDataByServer ActivityID mismatch! Local:%d, Server:%d", self.ActivityID, MsgInfo.activity_id)
    return
  end
  self.bValid = true
  self.ActivityType = MsgInfo.activity_type or 0
  self.StartTime = MsgInfo.start_time or 0
  self.EndTime = MsgInfo.end_time or 0
  self:SetActivityState(MsgInfo.state)
  self.SortID = MsgInfo.sort_id or 0
  self.UnlockLevel = MsgInfo.open_level or 0
  self.FeatureLock = MsgInfo.feature_lock or 0
  self.RecommendTaskID = MsgInfo.recommend_task.task_id or 0
  self.RecommendTaskType = MsgInfo.recommend_task.task_type or 0
  self.bPreUnlock = MsgInfo.can_early_unlock or false
  self.PreUnlockTaskID = MsgInfo.early_required_task.task_id or 0
  self.PreUnlockTaskType = MsgInfo.early_required_task.task_type or 0
  self.bShowPermanentInLimitedTab = MsgInfo.show_permanent_in_limited_tab and MsgInfo.show_permanent_in_limited_tab > 0 or false
  self.bLimitTime = self.EndTime > 0 or self.bShowPermanentInLimitedTab
  self:InitRewardDatasByProto(MsgInfo.preview_rewards)
  self:InitUnlockTaskInfosByProto(MsgInfo.open_required_tasks)
  self:InitCurrencyListByProto(MsgInfo.display_currencies)
end

function lt_CSM_A_Activity_Data:SetActivityState(ActivityState)
  if not self:IsValid() then
    return
  end
  ActivityState = ActivityState or 0
  self.ActivityState = ActivityState
end

function lt_CSM_A_Activity_Data:GetUnlockTaskType(TaskID)
  if not self:IsValid() then
    return 0
  end
  return self.UnlockTaskInfos[TaskID] or 0
end

function lt_CSM_A_Activity_Data:GetCurrencyList()
  return self.CurrencyList
end

return lt_CSM_A_Activity_Data
