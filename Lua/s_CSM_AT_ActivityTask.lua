local s_CSM_AT_ActivityTask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AT_ActivityTask:OnConstruct()
  self.AllActivityTaskData = {}
  self.TaskGroupData = {}
  self.ActivityTaskResetDurationByID = {}
  self.CurrentActivityID = 0
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  self._PendingRefreshActivityID = nil
  self.TotalRewardItemID = 0
  self.TotalRewardShowLimit = 0
  self.AllExtraArgs = {}
  self.ActivityExposureSubTypeTagNames = {}
  self.ActivityExposureSubTypeSlotTags = {}
  self.AllActivityExposureConfigs = {}
  self:InitTaskGroupDataByConfig()
  self:InitAllActivityTaskDataByConfig()
  self:InitActivityExposureSubTypeByConfig()
  self:InitAllActivityTaskExtraArgsByConfig()
  self:InitConstData()
  self.NetHandlerActivityTaskData = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACTIVITY_DATA_RSP.cmd, self, self.OnReceiveActivityTaskData)
  self.NetHandlerActivityTaskReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACTIVITY_REWARD_RSP.cmd, self, self.OnReceiveActivityTaskReward)
  self.NetHandlerActivityTaskAllReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACTIVITY_CLAIM_ALL_RSP.cmd, self, self.OnReceiveActivityTaskAllReward)
  self.NetHandlerActivityTaskReset = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACTIVITY_RESET_NTF.cmd, self, self.OnReceiveActivityTaskResetNtf)
  self.OnActivityTaskDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityTaskRewardDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self._QueryDisconnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnActivityQueryDisconnected)
  self.BindIDActivityListUpdate = nil
  self.BindIDActivityExpired = nil
  self.CheckTaskGroupUnlockedInterval = 1.0
  self.TimerCheckTaskGroupUnlocked = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerCheckTaskGroupUnlocked:Bind(self, self.OnCheckTaskGroupUnlocked)
end

function s_CSM_AT_ActivityTask:OnInitialize()
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    self.BindIDActivityListUpdate = ActivityModule:RegisterActivityListUpdateDelegate(self, self.OnActivityListUpdate)
    self.BindIDActivityExpired = ActivityModule:RegisterActivityExpiredDelegate(self, self.OnActivityExpired)
  end
  if self.TimerCheckTaskGroupUnlocked and not self.TimerCheckTaskGroupUnlocked:IsStart() then
    self.TimerCheckTaskGroupUnlocked:Start(true, self.CheckTaskGroupUnlockedInterval)
  end
end

function s_CSM_AT_ActivityTask:OnUnInitialize()
  self:OnActivityQueryDisconnected()
  _SP.NetWork:UnRegisterNetHandler(self._QueryDisconnectedHandle)
  self._QueryDisconnectedHandle = nil
  self._PendingRefreshActivityID = nil
  self.CurrentActivityID = 0
  if self.NetHandlerActivityTaskData then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerActivityTaskData)
    self.NetHandlerActivityTaskData = nil
  end
  if self.NetHandlerActivityTaskReward then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerActivityTaskReward)
    self.NetHandlerActivityTaskReward = nil
  end
  if self.NetHandlerActivityTaskAllReward then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerActivityTaskAllReward)
    self.NetHandlerActivityTaskAllReward = nil
  end
  if self.NetHandlerActivityTaskReset then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerActivityTaskReset)
    self.NetHandlerActivityTaskReset = nil
  end
  if self.OnActivityTaskDataUpdateDelegate then
    self.OnActivityTaskDataUpdateDelegate:RemoveAll()
  end
  if self.OnActivityTaskRewardDelegate then
    self.OnActivityTaskRewardDelegate:RemoveAll()
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    if self.BindIDActivityListUpdate then
      ActivityModule:UnRegisterActivityListUpdateDelegate(self.BindIDActivityListUpdate)
      self.BindIDActivityListUpdate = nil
    end
    if self.BindIDActivityExpired then
      ActivityModule:UnRegisterActivityExpiredDelegate(self.BindIDActivityExpired)
      self.BindIDActivityExpired = nil
    end
  end
  if self.TimerCheckTaskGroupUnlocked then
    self.TimerCheckTaskGroupUnlocked:UnBind()
    self.TimerCheckTaskGroupUnlocked = nil
  end
end

function s_CSM_AT_ActivityTask:InitTaskGroupDataByConfig()
  local TaskGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ActivityTaskGroupTable)
  if TaskGroupTable then
    for ID, TaskGroupRow in pairs(TaskGroupTable) do
      local TimeOffsetMinutes = TaskGroupRow.UnlockTimeOffset or 0
      local ActivityID = tonumber(TaskGroupRow.ActivityId) or 0
      local ResetDuration = tonumber(TaskGroupRow.ResetDuration) or 0
      self.TaskGroupData[ID] = {
        ActivityID = ActivityID,
        UnlockOffset = TimeOffsetMinutes * 60,
        Unlocked = 0 == TaskGroupRow.UnlockTimeOffset,
        ActivityStartTime = 0,
        ResetDuration = ResetDuration
      }
      if ActivityID > 0 and ResetDuration > 0 then
        local ExistingResetDuration = self.ActivityTaskResetDurationByID[ActivityID]
        if nil == ExistingResetDuration then
          self.ActivityTaskResetDurationByID[ActivityID] = ResetDuration
        elseif false ~= ExistingResetDuration and ExistingResetDuration ~= ResetDuration then
          self.ActivityTaskResetDurationByID[ActivityID] = false
          _SP.Logger.LogCfgError("P_ActivityTaskGroupTable", ID, "ResetDuration", string.format("s_CSM_AT_ActivityTask: conflicting ResetDuration for ActivityID:%d", ActivityID))
        end
      end
    end
  end
end

function s_CSM_AT_ActivityTask:InitAllActivityTaskDataByConfig()
  local ActivityTaskTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ActivityTaskTable)
  if ActivityTaskTable then
    for TaskID, ActivityTaskRow in pairs(ActivityTaskTable) do
      local GroupID = ActivityTaskRow.GroupId
      if nil ~= GroupID then
        local TaskGroup = self.TaskGroupData[GroupID]
        if TaskGroup then
          local ActivityID = TaskGroup.ActivityID
          if nil ~= ActivityID then
            if not self.AllActivityTaskData[ActivityID] then
              self.AllActivityTaskData[ActivityID] = {}
            end
            self.AllActivityTaskData[ActivityID][TaskID] = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ActivityTaskDataClassPath).New(ActivityID, TaskID, ActivityTaskRow)
          else
            _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:InitAllActivityTaskDataByConfig ActivityID is nil! TaskID:%d GroupID:%d", TaskID, GroupID)
          end
        else
          _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:InitAllActivityTaskDataByConfig TaskGroupData is nil! TaskID:%d GroupID:%d", TaskID, GroupID)
        end
      else
        _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:InitAllActivityTaskDataByConfig GroupID is nil! TaskID:%d", TaskID)
      end
    end
  else
    _SP.Logger.LogCfgError("P_ActivityTaskTable", nil, nil, "s_CSM_AT_ActivityTask:InitAllActivityTaskDataByConfig P_ActivityTaskTable not found!")
  end
end

function s_CSM_AT_ActivityTask:InitActivityExposureSubTypeByConfig()
  local ActivityExposureSubTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityExposureSubTypeTable)
  if not ActivityExposureSubTypeTable then
    _SP.Logger.LogCfgError("C_ActivityExposureSubTypeTable", nil, nil, "s_CSM_AT_ActivityTask:InitActivityExposureSubTypeByConfig C_ActivityExposureSubTypeTable not found!")
    return
  end
  for _, DataTableRow in pairs(ActivityExposureSubTypeTable) do
    local SubType = tonumber(DataTableRow.SubType) or 0
    if SubType > 0 then
      self.ActivityExposureSubTypeTagNames[SubType] = DataTableRow.TagName or 0
      self.ActivityExposureSubTypeSlotTags[SubType] = DataTableRow.SlotTag or ""
    end
  end
end

function s_CSM_AT_ActivityTask:InitAllActivityTaskExtraArgsByConfig()
  local ClientActivityExposureTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityExposureTable)
  if ClientActivityExposureTable then
    for ActivityID, DataTableRow in pairs(ClientActivityExposureTable) do
      local SubType = tonumber(DataTableRow.SubType) or 0
      local TagName = self.ActivityExposureSubTypeTagNames[SubType] or 0
      local SlotTag = self.ActivityExposureSubTypeSlotTags[SubType] or ""
      self.AllActivityExposureConfigs[ActivityID] = {
        SubType = SubType,
        BgUMGName = DataTableRow.BgUMGName or "",
        TagName = TagName,
        SlotTag = SlotTag
      }
      if SubType > 0 and TagName <= 0 and "" == SlotTag then
        _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:InitAllActivityTaskExtraArgsByConfig TagName and SlotTag not found! ActivityID:%d SubType:%d", ActivityID, SubType)
      end
      if DataTableRow.ExtraParams ~= nil then
        local ExtraParams = {}
        for _, ExtraParam in ipairs(DataTableRow.ExtraParams) do
          local SplitStrings = _SP.SPUtil.split(ExtraParam, "=")
          if #SplitStrings >= 2 then
            ExtraParams[#ExtraParams + 1] = {
              SystemFunctionType = tonumber(SplitStrings[1]),
              SystemJumpID = tonumber(SplitStrings[2]),
              ShowDataFunc = function()
                return self:GetExtraDataBySystemFunctionType(tonumber(SplitStrings[1]))
              end,
              RedDotFunc = function()
                return self:GetExtraSystemRedDotState(tonumber(SplitStrings[1]))
              end
            }
          end
        end
        self.AllExtraArgs[ActivityID] = ExtraParams
      end
    end
  else
    _SP.Logger.LogCfgError("C_ActivityExposureTable", nil, nil, "s_CSM_AT_ActivityTask:InitAllActivityTaskExtraArgsByConfig C_ActivityExposureTable not found!")
  end
end

function s_CSM_AT_ActivityTask:InitConstData()
  self.TotalRewardItemID = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ActivityTaskConstConfig, "TotalRewardItemID")) or 0
  self.TotalRewardShowLimit = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ActivityTaskConstConfig, "TotalRewardShowLimit")) or 0
end

function s_CSM_AT_ActivityTask:OnCoreTick(DeltaTime)
  if self.TimerCheckTaskGroupUnlocked and self.TimerCheckTaskGroupUnlocked:IsStart() then
    self.TimerCheckTaskGroupUnlocked:TickEvent(DeltaTime)
  end
end

function s_CSM_AT_ActivityTask:OnCheckTaskGroupUnlocked()
  local UnlockedActivityIDs = {}
  local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
  if not bServerTimeValid then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:OnCheckTaskGroupUnlocked ServerTime is not valid!")
    return
  end
  local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  for GroupID, TaskGroupData in pairs(self.TaskGroupData) do
    if not TaskGroupData.Unlocked and 0 ~= TaskGroupData.UnlockOffset and CurrentServerTime >= TaskGroupData.ActivityStartTime + TaskGroupData.UnlockOffset then
      if not UnlockedActivityIDs[TaskGroupData.ActivityID] then
        UnlockedActivityIDs[TaskGroupData.ActivityID] = true
      end
      TaskGroupData.Unlocked = true
    end
  end
  if next(UnlockedActivityIDs) ~= nil then
    self:OnTaskGroupUnlocked(UnlockedActivityIDs)
  end
end

function s_CSM_AT_ActivityTask:OnTaskGroupUnlocked(UnlockedActivityIDs)
  for ActivityID, _ in pairs(UnlockedActivityIDs) do
    self:RequestActivityTaskData(ActivityID)
  end
end

function s_CSM_AT_ActivityTask:OnActivityListUpdate()
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    for ActivityID, ActivityTaskDataList in pairs(self.AllActivityTaskData) do
      local ActivityData = ActivityModule:GetActivityData(ActivityID)
      if ActivityData then
        for _, ActivityTaskData in pairs(ActivityTaskDataList) do
          ActivityTaskData:InitUnlockTimeByGroupConfig(self.TaskGroupData[ActivityTaskData.GroupID].UnlockOffset, ActivityData.StartTime)
        end
        local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
        local CurrentServerTime = 0
        if bServerTimeValid then
          CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
        end
        for GroupID, GroupData in pairs(self.TaskGroupData) do
          if GroupData.ActivityID == ActivityID then
            GroupData.ActivityStartTime = ActivityData.StartTime
            if CurrentServerTime > 0 then
              GroupData.Unlocked = CurrentServerTime >= ActivityData.StartTime + GroupData.UnlockOffset
            end
          end
        end
      end
    end
  end
end

function s_CSM_AT_ActivityTask:OnActivityExpired(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID == self.CurrentActivityID then
  end
end

function s_CSM_AT_ActivityTask:RegisterActivityTaskDataUpdateDelegate(LuaObject, Callback, ...)
  return self.OnActivityTaskDataUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_AT_ActivityTask:UnRegisterActivityTaskDataUpdateDelegate(BindID)
  self.OnActivityTaskDataUpdateDelegate:UnRegister(BindID)
end

function s_CSM_AT_ActivityTask:RegisterActivityTaskRewardDelegate(LuaObject, Callback, ...)
  return self.OnActivityTaskRewardDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_AT_ActivityTask:UnRegisterActivityTaskRewardDelegate(BindID)
  self.OnActivityTaskRewardDelegate:UnRegister(BindID)
end

function s_CSM_AT_ActivityTask:SetActivityID(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:SetCurrentActivityID ActivityID:%d <= 0", ActivityID)
    return
  end
  self.CurrentActivityID = ActivityID
end

function s_CSM_AT_ActivityTask:GetNextActivityTaskResetTime(InActivityID)
  InActivityID = tonumber(InActivityID) or 0
  if InActivityID <= 0 then
    return nil
  end
  local ResetDuration = self.ActivityTaskResetDurationByID[InActivityID]
  if type(ResetDuration) ~= "number" or ResetDuration <= 0 then
    return nil
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  local ActivityData = ActivityModule and ActivityModule:GetActivityData(InActivityID)
  local ActivityStartTime = ActivityData and tonumber(ActivityData.StartTime) or 0
  if ActivityStartTime <= 0 or not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return nil
  end
  local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurrentServerTime or CurrentServerTime <= 0 then
    return nil
  end
  local PeriodSeconds = ResetDuration * 86400
  local ElapsedSeconds = math.max(0, CurrentServerTime - ActivityStartTime)
  return ActivityStartTime + (math.floor(ElapsedSeconds / PeriodSeconds) + 1) * PeriodSeconds
end

function s_CSM_AT_ActivityTask:IsLastActivityTaskReset(InActivityID)
  InActivityID = tonumber(InActivityID) or 0
  if InActivityID <= 0 then
    return false
  end
  local NextResetTime = self:GetNextActivityTaskResetTime(InActivityID)
  if not NextResetTime then
    return false
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  local ActivityData = ActivityModule and ActivityModule:GetActivityData(InActivityID)
  local ActivityEndTime = ActivityData and tonumber(ActivityData.EndTime) or 0
  if ActivityEndTime <= 0 then
    return false
  end
  return NextResetTime >= ActivityEndTime
end

function s_CSM_AT_ActivityTask:GetActivityTaskDatasByActivityID(InActivityID)
  InActivityID = tonumber(InActivityID) or 0
  return self.AllActivityTaskData[InActivityID] or {}
end

function s_CSM_AT_ActivityTask:GetActivityDataByActivityID(InActivityID)
  InActivityID = tonumber(InActivityID) or 0
  local ActivityData, TaskData
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    ActivityData = ActivityModule:GetActivityData(InActivityID)
  end
  return {
    ActivityData = ActivityData or {},
    TaskData = self:GetActivityTaskDatasByActivityID(InActivityID)
  }
end

function s_CSM_AT_ActivityTask:GetCurrentActivityData()
  return self:GetActivityDataByActivityID(self.CurrentActivityID)
end

function s_CSM_AT_ActivityTask:GetSpecifiedActivityTaskData(InTaskID, InActivityID)
  InTaskID = tonumber(InTaskID) or 0
  InActivityID = tonumber(InActivityID) or 0
  if InTaskID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:GetSpecifiedActivityTaskData InTaskID:%d <= 0", InTaskID, InActivityID)
    return nil
  end
  if InActivityID <= 0 then
    InActivityID = self.CurrentActivityID
  end
  return self:GetActivityTaskDatasByActivityID(InActivityID)[InTaskID]
end

function s_CSM_AT_ActivityTask:IsTaskFinished(InTaskID, InActivityID)
  local TaskData = self:GetSpecifiedActivityTaskData(InTaskID, InActivityID)
  if nil == TaskData then
    return false
  end
  return TaskData.bFinished == true
end

function s_CSM_AT_ActivityTask:IsTaskClaimed(InTaskID, InActivityID)
  local TaskData = self:GetSpecifiedActivityTaskData(InTaskID, InActivityID)
  if nil == TaskData then
    return false
  end
  if TaskData.bFinished and not TaskData.bRewardClaimable then
    return true
  end
  return TaskData.bClaimed == true
end

function s_CSM_AT_ActivityTask:IsTaskRewardClaimable(InTaskID, InActivityID)
  local TaskData = self:GetSpecifiedActivityTaskData(InTaskID, InActivityID)
  if nil == TaskData then
    return false
  end
  if not TaskData.RewardDatas or _SP.SPUtil.TableIsEmpty(TaskData.RewardDatas) then
    return false
  end
  if not TaskData.bFinished then
    return false
  end
  if not TaskData.bRewardClaimable then
    return false
  end
  return not TaskData.bClaimed
end

function s_CSM_AT_ActivityTask:GetPreviewItemIDByActivityID(InActivityID)
  InActivityID = tonumber(InActivityID) or self.CurrentActivityID
  if InActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:GetPreviewItemIDByActivityID InActivityID:%d <= 0", InActivityID)
    return nil
  end
  local ActivityData = self:GetActivityDataByActivityID(InActivityID).ActivityData
  if next(ActivityData) ~= nil then
    if nil ~= next(ActivityData.RewardDatas) then
      return ActivityData.RewardDatas[1].ItemID
    else
      _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:GetPreviewItemIDByActivityID ActivityData.RewardDatas is nil! InActivityID:%d", InActivityID)
      return nil
    end
  else
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:GetPreviewItemIDByActivityID ActivityData is nil! InActivityID:%d", InActivityID)
    return nil
  end
end

function s_CSM_AT_ActivityTask:GetActivityTaskExtraParams(InActivityID)
  InActivityID = tonumber(InActivityID) or self.CurrentActivityID
  if InActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:GetActivityTaskExtraJumpArgs InActivityID:%d <= 0", InActivityID)
    return {}
  end
  return self.AllExtraArgs[InActivityID] or {}
end

function s_CSM_AT_ActivityTask:GetActivityExposureConfig(InActivityID)
  InActivityID = tonumber(InActivityID) or self.CurrentActivityID
  local ActivityExposureConfig = self.AllActivityExposureConfigs[InActivityID]
  if not ActivityExposureConfig then
    return {
      SubType = 0,
      BgUMGName = "",
      TagName = 0,
      SlotTag = ""
    }
  end
  return {
    SubType = ActivityExposureConfig.SubType,
    BgUMGName = ActivityExposureConfig.BgUMGName,
    TagName = ActivityExposureConfig.TagName,
    SlotTag = ActivityExposureConfig.SlotTag
  }
end

function s_CSM_AT_ActivityTask:GetExtraDataBySystemFunctionType(InSystemFunctionType, ...)
  InSystemFunctionType = tonumber(InSystemFunctionType) or 0
  if InSystemFunctionType <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:GetExtraDataBySystemFunctionType InSystemFunctionType:%d <= 0", InSystemFunctionType)
    return nil
  end
  local SystemFunctionTypeEnum = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  if InSystemFunctionType == SystemFunctionTypeEnum.WantedPosterBattlePassUI then
    local BattlePassID = select(1, ...) or 0
    local BattlePassModule = self:GetOtherSubModule("BattlePass")
    if BattlePassModule then
      local DataInfo = {}
      DataInfo.Level = BattlePassModule:GetBattlePassLevel(BattlePassID)
      DataInfo.ClaimLevel = BattlePassModule:GetBattlePassClaimedRewardLevel(BattlePassID)
      DataInfo.CurExp = BattlePassModule:GetBattlePassLevelExp(BattlePassID)
      DataInfo.MaxExp = BattlePassModule:GetBattlePassLevelTotalExp(BattlePassID)
      DataInfo.MaxLevel = BattlePassModule:GetBattlePassMaxLevel(BattlePassID)
      return DataInfo
    end
  end
  return nil
end

function s_CSM_AT_ActivityTask:OnReceiveActivityTaskData(InMsgInfo)
  local ResponseActivityID = tonumber(InMsgInfo and InMsgInfo.activity_id) or 0
  local ActivityID = ResponseActivityID
  if ActivityID <= 0 then
    ActivityID = self._ActivityQueryActivityID
  end
  local QueryContext = ActivityID == self._ActivityQueryActivityID and self._ActivityQueryContext or nil
  if ActivityID == self._ActivityQueryActivityID then
    self._ActivityQueryActivityID = nil
    self._ActivityQueryContext = nil
  end
  local bSucc = false
  if not InMsgInfo then
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskData InMsgInfo is nil!")
  elseif 0 ~= InMsgInfo.result then
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskData result = %q", _SP.NetWork:GetErrorMessage(InMsgInfo.result))
    self:ShowErrorCodeToast(InMsgInfo.result)
  elseif ResponseActivityID <= 0 or type(InMsgInfo.activity_data) ~= "table" then
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskData Error!!! activity_data is nil ActivityID:%d", self.CurrentActivityID)
  else
    self:UpdateActivityTaskDataByProto(InMsgInfo.activity_data, ActivityID)
    bSucc = true
  end
  self.OnActivityTaskDataUpdateDelegate:Broadcast(ActivityID, bSucc, QueryContext)
  local RefreshActivityID = self._PendingRefreshActivityID
  self._PendingRefreshActivityID = nil
  if RefreshActivityID then
    self:RequestActivityTaskData(RefreshActivityID)
  end
end

function s_CSM_AT_ActivityTask:IsActivityQueryPending()
  return self._ActivityQueryActivityID ~= nil
end

function s_CSM_AT_ActivityTask:PrepareActivityData(ActivityID, Context)
  return self:RequestActivityTaskData(ActivityID, Context)
end

function s_CSM_AT_ActivityTask:OnActivityQueryDisconnected()
  local ActivityID, Context = self._ActivityQueryActivityID, self._ActivityQueryContext
  self._ActivityQueryActivityID = nil
  self._ActivityQueryContext = nil
  if ActivityID then
    self.OnActivityTaskDataUpdateDelegate:Broadcast(ActivityID, false, Context)
  end
end

function s_CSM_AT_ActivityTask:UpdateActivityTaskDataByProto(InActivityTaskDatas, InActivityID)
  if type(InActivityTaskDatas) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:UpdateActivityTaskDataByProto InActivityTaskDatas is invalid!")
    return
  end
  if next(InActivityTaskDatas) == nil then
    return
  end
  InActivityID = tonumber(InActivityID) or self.CurrentActivityID
  for _, ActivityTaskData in ipairs(InActivityTaskDatas) do
    local TaskID = tonumber(ActivityTaskData.activity_task_id) or 0
    local TaskData = self:GetSpecifiedActivityTaskData(TaskID, InActivityID)
    if nil ~= TaskData then
      TaskData:UpdateDataByProto(ActivityTaskData)
    else
      _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:UpdateActivityTaskDataByProto TaskData is nil! ActivityID:%d TaskID:%s", InActivityID, tostring(TaskID))
    end
  end
end

function s_CSM_AT_ActivityTask:GetOpenedActivityTaskMainActivityID()
  local ActivityTaskUIModule = self:GetOtherSubModule("ActivityTaskUI")
  local ActivityTaskUIDataSystem = ActivityTaskUIModule and ActivityTaskUIModule:GetSubModuleSystem("ActivityTaskUIDataSystem")
  if not ActivityTaskUIDataSystem or not ActivityTaskUIDataSystem.GetOpenedTaskMainActivityID then
    return 0
  end
  return tonumber(ActivityTaskUIDataSystem:GetOpenedTaskMainActivityID()) or 0
end

function s_CSM_AT_ActivityTask:OnReceiveActivityTaskResetNtf(InMsgInfo)
  local OpenedActivityID = self:GetOpenedActivityTaskMainActivityID()
  if OpenedActivityID <= 0 then
    return
  end
  if not InMsgInfo or type(InMsgInfo.activity_list) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:OnReceiveActivityTaskResetNtf activity_list is invalid!")
    return
  end
  local bMatchedActivity = false
  for _, ActivityInfo in ipairs(InMsgInfo.activity_list) do
    if ActivityInfo and tonumber(ActivityInfo.activity_id) == OpenedActivityID then
      bMatchedActivity = true
      self:UpdateActivityTaskDataByProto(ActivityInfo.activity_data or {}, OpenedActivityID)
    end
  end
  if bMatchedActivity then
    local bRequested = self:RequestActivityTaskData(OpenedActivityID)
    _SP.Logger.LogWithGFrameNumber("[ActivityTaskReset] ActivityID=%d DataRequested=%s", OpenedActivityID, tostring(bRequested))
  end
end

function s_CSM_AT_ActivityTask:OnReceiveActivityTaskReward(InMsgInfo)
  local bSucc = false
  if not InMsgInfo then
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskReward InMsgInfo is nil!")
  elseif 0 ~= InMsgInfo.result then
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskReward result = %q", _SP.NetWork:GetErrorMessage(InMsgInfo.result))
    self:ShowErrorCodeToast(InMsgInfo.result)
  elseif InMsgInfo.activity_task_id ~= nil then
    local TaskData = self:GetSpecifiedActivityTaskData(InMsgInfo.activity_task_id)
    if nil ~= TaskData then
      TaskData:SetClaimed(true)
    end
    bSucc = true
  else
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskReward activity_task_id is nil!")
  end
  self.OnActivityTaskRewardDelegate:Broadcast(self.CurrentActivityID, bSucc)
end

function s_CSM_AT_ActivityTask:OnReceiveActivityTaskAllReward(InMsgInfo)
  local bSucc = false
  if not InMsgInfo then
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskAllReward InMsgInfo is nil!")
  elseif 0 ~= InMsgInfo.result then
    _SP.Logger.LogError("s_CSM_AT_ActivityTask:OnReceiveActivityTaskAllReward result = %q", _SP.NetWork:GetErrorMessage(InMsgInfo.result))
    self:ShowErrorCodeToast(InMsgInfo.result)
  elseif InMsgInfo.claimed_task_ids ~= nil and nil ~= next(InMsgInfo.claimed_task_ids) then
    for _, TaskID in ipairs(InMsgInfo.claimed_task_ids) do
      local TaskData = self:GetSpecifiedActivityTaskData(TaskID)
      if nil ~= TaskData then
        TaskData:SetClaimed(true)
      end
    end
    bSucc = true
  end
  self.OnActivityTaskRewardDelegate:Broadcast(InMsgInfo and InMsgInfo.activity_id or nil, bSucc)
end

function s_CSM_AT_ActivityTask:ShowErrorCodeToast(ErrorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(ErrorCode)
  end
end

function s_CSM_AT_ActivityTask:RequestActivityTaskData(InActivityID, PrepareContext)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  InActivityID = tonumber(InActivityID) or 0
  if InActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskData InActivityID:%d <= 0", InActivityID)
    return false
  end
  if not PrepareContext and InActivityID ~= self.CurrentActivityID then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskData InActivityID:%d ~= self.CurrentActivityID:%d", InActivityID, self.CurrentActivityID)
    return false
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    if not ActivityModule:IsActivityUnlocked(InActivityID) and not ActivityModule:IsActivityFinished(InActivityID) then
      _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskData ActivityData is not unlocked or finished! InActivityID:%d", InActivityID)
      return false
    end
  else
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskData ActivityModule is nil! InActivityID:%d", InActivityID)
    return false
  end
  local MsgBody = {activity_id = InActivityID}
  if self:IsActivityQueryPending() then
    if not PrepareContext then
      self._PendingRefreshActivityID = InActivityID
    end
    return false
  end
  self._ActivityQueryActivityID = InActivityID
  self._ActivityQueryContext = PrepareContext
  local MsgResp
  local bLocalMode = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACTIVITY_DATA_REQ, MsgBody, false, bLocalMode, MsgResp)
  return true
end

function s_CSM_AT_ActivityTask:RequestActivityTaskReward(InTaskID)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  InTaskID = tonumber(InTaskID) or 0
  if InTaskID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskReward InTaskID:%d <= 0", InTaskID)
    return false
  end
  if self:GetSpecifiedActivityTaskData(InTaskID, self.CurrentActivityID) == nil then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskReward TaskData is nil! TaskID:%d", InTaskID)
    return false
  end
  if not self:IsTaskRewardClaimable(InTaskID, self.CurrentActivityID) then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskReward TaskData can not claim! TaskID:%d", InTaskID)
    return false
  end
  local MsgBody = {activity_task_id = InTaskID}
  local MsgResp
  local bLocalMode = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACTIVITY_REWARD_REQ, MsgBody, true, bLocalMode, MsgResp)
  return true
end

function s_CSM_AT_ActivityTask:RequestActivityTaskAllReward(InActivityID)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  InActivityID = tonumber(InActivityID) or 0
  if InActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskAllReward InActivityID:%d <= 0", InActivityID)
    return false
  end
  if InActivityID ~= self.CurrentActivityID then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:RequestActivityTaskAllReward InActivityID:%d ~= self.CurrentActivityID:%d", InActivityID, self.CurrentActivityID)
    return false
  end
  local MsgBody = {activity_id = InActivityID}
  local MsgResp
  local bLocalMode = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACTIVITY_CLAIM_ALL_REQ, MsgBody, true, bLocalMode, MsgResp)
  return true
end

function s_CSM_AT_ActivityTask:ShouldShowTotalRewardDescription(InActivityID)
  if self.TotalRewardItemID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:ShouldShowTotalRewardDescription TotalRewardItemID:%d", self.TotalRewardItemID)
    return false
  end
  InActivityID = tonumber(InActivityID) or self.CurrentActivityID
  if InActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:ShouldShowTotalRewardDescription InActivityID:%d <= 0", InActivityID)
    return false
  end
  local TotalCount = self:CalculateTotalRewardCount(InActivityID)
  return TotalCount > 0 and TotalCount >= self.TotalRewardShowLimit
end

function s_CSM_AT_ActivityTask:CalculateTotalRewardCount(InActivityID)
  InActivityID = tonumber(InActivityID) or self.CurrentActivityID
  if InActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:CalculateTotalRewardCount InActivityID:%d <= 0", InActivityID)
    return 0
  end
  local TotalCount = 0
  local ActivityTaskDatas = self:GetActivityTaskDatasByActivityID(InActivityID)
  for _, TaskData in pairs(ActivityTaskDatas) do
    local RewardDatas = TaskData:GetRewardDatas()
    for _, RewardData in ipairs(RewardDatas) do
      if RewardData.ItemID == self.TotalRewardItemID then
        TotalCount = TotalCount + RewardData.ItemCount
      end
    end
  end
  return TotalCount
end

function s_CSM_AT_ActivityTask:GetDebugActivityTaskDataResp(InActivityID)
  local MsgActivityTaskData = self:GetDebugMsgActivityTaskData(InActivityID)
  local MsgResp = {
    id = _SP.MsgInfo.MsgType.SC_TASK_ACTIVITY_DATA_RSP.cmd,
    msg = MsgActivityTaskData
  }
  return MsgResp
end

function s_CSM_AT_ActivityTask:GetDebugMsgActivityTaskData(InActivityID)
  local ConfigDatas = self.AllActivityTaskData[InActivityID]
  local MsgTaskData = {}
  for TaskID, TaskData in pairs(ConfigDatas) do
    if TaskData:GetGroupID() <= 2 then
      MsgTaskData[#MsgTaskData + 1] = {
        activity_task_id = TaskID,
        progress = TaskData:GetTarget(),
        is_finished = true,
        has_claimed = false
      }
    end
  end
  local MsgActivityTaskData = {
    result = 0,
    activity_id = InActivityID or 0,
    activity_data = MsgTaskData
  }
  return MsgActivityTaskData
end

function s_CSM_AT_ActivityTask:GetDebugActivityTaskRewardResp(InTaskID)
  local MsgActivityTaskReward = self:GetDebugMsgActivityTaskReward(InTaskID)
  local MsgResp = {
    id = _SP.MsgInfo.MsgType.SC_TASK_ACTIVITY_REWARD_RSP.cmd,
    msg = MsgActivityTaskReward
  }
  return MsgResp
end

function s_CSM_AT_ActivityTask:GetDebugMsgActivityTaskReward(InTaskID)
  local RewardItemIDCounts = {}
  local TaskData = self:GetSpecifiedActivityTaskData(InTaskID)
  if nil ~= TaskData then
    if self:IsTaskRewardClaimable(InTaskID, self.CurrentActivityID) then
      local RewardDatas = TaskData:GetRewardDatas()
      for _, RewardData in ipairs(RewardDatas) do
        RewardItemIDCounts[#RewardItemIDCounts + 1] = {
          item_id = RewardData.ItemID,
          count = RewardData.ItemCount
        }
      end
      return {
        result = 0,
        activity_task_id = InTaskID or 0,
        reward_items = RewardItemIDCounts
      }
    else
      return {
        result = 1,
        activity_task_id = InTaskID or 0,
        reward_items = {}
      }
    end
  else
    return {
      result = 1,
      activity_task_id = InTaskID or 0,
      reward_items = {}
    }
  end
end

function s_CSM_AT_ActivityTask:GetDebugActivityTaskAllRewardResp(InActivityID)
  local MsgActivityTaskAllReward = self:GetDebugMsgActivityTaskAllReward(InActivityID)
  local MsgResp = {
    id = _SP.MsgInfo.MsgType.SC_TASK_ACTIVITY_CLAIM_ALL_RSP.cmd,
    msg = MsgActivityTaskAllReward
  }
  return MsgResp
end

function s_CSM_AT_ActivityTask:GetDebugMsgActivityTaskAllReward(InActivityID)
  local ClaimedTaskIDs = {}
  local ActivityTaskData = self:GetActivityTaskDatasByActivityID(InActivityID)
  for TaskID, _ in pairs(ActivityTaskData) do
    if self:IsTaskRewardClaimable(TaskID, InActivityID) then
      ClaimedTaskIDs[#ClaimedTaskIDs + 1] = TaskID
    end
  end
  return {
    result = 0,
    activity_id = InActivityID or 0,
    claimed_task_ids = ClaimedTaskIDs
  }
end

function s_CSM_AT_ActivityTask:GM_PrintAllActivityTaskData()
  _SP.Logger.Log(_SP.TableToString(self.AllActivityTaskData))
end

function s_CSM_AT_ActivityTask:GM_PrintCurrentActivityTaskData()
  _SP.Logger.Log(_SP.TableToString(self:GetCurrentActivityData()))
end

function s_CSM_AT_ActivityTask:GetExtraSystemRedDotState(InSystemFunctionType)
  InSystemFunctionType = tonumber(InSystemFunctionType) or 0
  if InSystemFunctionType <= 0 then
    _SP.Logger.LogWarn("s_CSM_AT_ActivityTask:GetExtraSystemRedDotState InSystemFunctionType:%d <= 0", InSystemFunctionType)
    return false
  end
  local SystemFunctionTypeEnum = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  if InSystemFunctionType == SystemFunctionTypeEnum.WantedPosterBattlePassUI then
    return false
  end
  return false
end

return s_CSM_AT_ActivityTask
