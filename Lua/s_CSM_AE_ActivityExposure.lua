local s_CSM_AE_ActivityExposure = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ExposureParamKey = {
  CharacterID = "CharacterID",
  GachaJumpID = "GachaJumpID",
  OriginalItemID = "OriginalItemID",
  ExchangedItemID = "ExchangedItemID",
  PortraitOffset = "PortraitOffset"
}
local AbyssDataReadyPollInterval = 0.5

local function SortActivityTaskData(LeftTask, RightTask)
  return LeftTask.MaxCount < RightTask.MaxCount
end

local function SortMissionData(LeftData, RightData)
  return LeftData.ActivityTaskID < RightData.ActivityTaskID
end

local function GetPositiveNumber(Value)
  local NumberValue = tonumber(Value) or 0
  return NumberValue > 0 and NumberValue or 0
end

local function GetPositiveInteger(Value)
  if type(Value) ~= "number" and type(Value) ~= "string" then
    return 0
  end
  local NumberValue = tonumber(Value)
  if not NumberValue or NumberValue <= 0 or 0 ~= NumberValue % 1 then
    return 0
  end
  return NumberValue
end

function s_CSM_AE_ActivityExposure:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityExposure,
    AudioID = 0
  })
end

function s_CSM_AE_ActivityExposure:OnInitialize(waitingList)
  self.ActivityTaskModule = self:GetOtherSubModule("ActivityTask")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.GameTaskSystem = self:GetOtherSubModule("GameTaskSystem")
  self.AbyssSystem = self:GetOtherSubModule("AbyssSystem")
  self.TaskInfoSystem = self.GameTaskSystem and self.GameTaskSystem:GetSubModuleSystem("TaskInfoSystem") or nil
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self.ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
  self.OnActivityTaskDataUpdateUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityTaskRewardUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BindIDActivityTaskDataUpdate = self.ActivityTaskModule:RegisterActivityTaskDataUpdateDelegate(self, self.OnActivityTaskDataUpdate)
  self.BindIDActivityTaskReward = self.ActivityTaskModule:RegisterActivityTaskRewardDelegate(self, self.OnActivityTaskReward)
end

function s_CSM_AE_ActivityExposure:OnInitializeNetworkData(waitingList)
end

function s_CSM_AE_ActivityExposure:OnActive()
end

function s_CSM_AE_ActivityExposure:OnClear(waitingList)
end

function s_CSM_AE_ActivityExposure:OnUnInitialize()
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.BindIDActivityTaskDataUpdate then
    self.ActivityTaskModule:UnRegisterActivityTaskDataUpdateDelegate(self.BindIDActivityTaskDataUpdate)
    self.BindIDActivityTaskDataUpdate = nil
  end
  if self.BindIDActivityTaskReward then
    self.ActivityTaskModule:UnRegisterActivityTaskRewardDelegate(self.BindIDActivityTaskReward)
    self.BindIDActivityTaskReward = nil
  end
  self:_UnsubscribeAbyssDataUpdate()
  self.GameTaskSystem = nil
  self.TaskInfoSystem = nil
  self.AbyssSystem = nil
end

function s_CSM_AE_ActivityExposure:ExitSystemForJump()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystemToCriticalGroup()
  end
end

function s_CSM_AE_ActivityExposure:OnSystemFunctionActive(Params)
  local SwitcherParams = Params.SwitcherParams
  if not SwitcherParams then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  if not _SP.SPUtil.IsNullOrEmpty(SwitcherParams.WidgetName) then
    self.WidgetName = SwitcherParams.WidgetName
  else
    self.WidgetName = self.ParentSubModule:GetActivityWidgetName()
  end
  self:SetActivityID(SwitcherParams.ActivityID or 0, SwitcherParams.PreparedActivityData)
  self:UpdateCurrentActivityUIData()
  self:_EnsureAbyssDataRequested()
end

function s_CSM_AE_ActivityExposure:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  local SwitcherParams = Params.SwitcherParams
  if not SwitcherParams then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  self:SetActivityID(SwitcherParams.ActivityID or 0, SwitcherParams.PreparedActivityData)
  self:UpdateCurrentActivityUIData()
  self:_EnsureAbyssDataRequested()
  self.OnActivityTaskDataUpdateUIDelegate:Broadcast(self.ActivityID, true)
end

function s_CSM_AE_ActivityExposure:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ActivityID = 0
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self:_UnsubscribeAbyssDataUpdate()
  if self.ActivityTaskModule then
    self.ActivityTaskModule:SetActivityID(self.ActivityID)
  end
  if self.ViewModel then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function s_CSM_AE_ActivityExposure:SetActivityID(ActivityID, PreparedActivityData)
  local LastActivityID = self.ActivityID or 0
  self.ActivityID = ActivityID or 0
  if LastActivityID ~= self.ActivityID and self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.ActivityTaskModule then
    self.ActivityTaskModule:SetActivityID(self.ActivityID)
    if not PreparedActivityData and LastActivityID ~= self.ActivityID and self.ActivityID > 0 then
      local bSucc = self.ActivityTaskModule:RequestActivityTaskData(self.ActivityID)
      if not bSucc then
        _SP.Logger.LogWarn("SetActivityID ActivityTaskData request failed! ActivityID:%d", self.ActivityID)
        self:UpdateCurrentActivityUIData()
      end
    end
  end
  if self.RedDotUIModule and self.ActivityID > 0 then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
        DynamicId = self.ActivityID
      },
      {
        RedDotConfigType = RedDotClientConfigType.Activity_Unlock,
        DynamicId = self.ActivityID
      }
    })
  end
end

function s_CSM_AE_ActivityExposure:GetActivityID()
  return self.ActivityID or 0
end

function s_CSM_AE_ActivityExposure:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_AE_ActivityExposure:UpdateCurrentActivityUIData(bSkipWidgetUpdate)
  if self.ActivityTaskModule then
    local ActivityAndTaskData = self.ActivityTaskModule:GetActivityDataByActivityID(self.ActivityID)
    if ActivityAndTaskData and ActivityAndTaskData.ActivityData and ActivityAndTaskData.ActivityData.bValid then
      self.CurrentActivityUIData = self:RebuildActivityData(ActivityAndTaskData)
      if not bSkipWidgetUpdate then
        self:UpdateActivityWidget(ActivityAndTaskData.ActivityData)
      end
    else
      _SP.Logger.LogWarn("UpdateCurrentActivityUIData ActivityData is nil or not valid")
    end
  end
end

function s_CSM_AE_ActivityExposure:UpdateActivityWidget(ActivityData)
  self.ViewModel = self.ViewModel or self.ParentSubModule:GetViewModel()
  local CurrentUMGName = ActivityData.UMGName
  if _SP.SPUtil.IsNullOrEmpty(CurrentUMGName) or not self.ViewModel then
    return
  end
  if CurrentUMGName ~= self.WidgetName then
    if self.ActivityMainUISystem then
      self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
    end
    self.ViewModel:CloseWidget(self.WidgetName)
    self.WidgetName = CurrentUMGName
  end
  local UmgContent = self.ViewModel:GetWidgetLuaObject(self.WidgetName)
  if UmgContent and not UmgContent.bIsShow then
    self.ViewModel:OpenWidget(self.WidgetName)
  elseif not UmgContent and self.ActivityMainUISystem then
    self.ActivityMainUISystem:OpenActivityWidget("ActivityExposure", self.WidgetName, self.ActivityID, self)
  end
end

function s_CSM_AE_ActivityExposure:OpenBackgroundBlueprint(BgUMGName)
  if self.ViewModel and not _SP.SPUtil.IsNullOrEmpty(BgUMGName) and BgUMGName ~= self.WidgetName then
    self.ViewModel:OpenWidget(BgUMGName)
  end
end

function s_CSM_AE_ActivityExposure:EnsureBackgroundBlueprint(BgUMGName, Callback)
  if not self.ActivityMainUISystem then
    return false
  end
  return self.ActivityMainUISystem:EnsureActivityWidget("ActivityExposure", BgUMGName, self.ActivityID, Callback)
end

function s_CSM_AE_ActivityExposure:CloseBackgroundBlueprint(BgUMGName)
  if self.ViewModel and not _SP.SPUtil.IsNullOrEmpty(BgUMGName) and BgUMGName ~= self.WidgetName then
    self.ViewModel:CloseWidget(BgUMGName)
  end
end

function s_CSM_AE_ActivityExposure:_GetPositiveParam(ParamMap, ParamKey, DefaultValue, ActivityID, ActivityTaskID)
  local RawValue = ParamMap[ParamKey]
  if nil == RawValue then
    return DefaultValue
  end
  local NumberValue = GetPositiveNumber(RawValue)
  if NumberValue <= 0 then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_GetPositiveParam invalid param! ActivityID:%d ActivityTaskID:%d ParamKey:%s Value:%s", ActivityID, ActivityTaskID, ParamKey, tostring(RawValue))
    return DefaultValue
  end
  return NumberValue
end

function s_CSM_AE_ActivityExposure:_ParseExposureTaskParams(TaskData, ActivityID)
  local ParamMap = type(TaskData.ParamMap) == "table" and TaskData.ParamMap or {}
  local ActivityTaskID = GetPositiveNumber(TaskData.TaskID)
  local PortraitOffset = {X = 0, Y = 0}
  local RawPortraitOffset = ParamMap[ExposureParamKey.PortraitOffset]
  if nil ~= RawPortraitOffset then
    local OffsetText = tostring(RawPortraitOffset)
    local HasOpeningParen = string.sub(OffsetText, 1, 1) == "("
    local HasClosingParen = string.sub(OffsetText, -1) == ")"
    if HasOpeningParen and HasClosingParen then
      OffsetText = string.sub(OffsetText, 2, -2)
      local OffsetValues = _SP.SPUtil.split(OffsetText, ",", true) or {}
      local XValue = tonumber(OffsetValues[1])
      local YValue = tonumber(OffsetValues[2])
      PortraitOffset.X = XValue or 0
      PortraitOffset.Y = YValue or 0
      if nil == XValue or nil == YValue or 2 ~= #OffsetValues then
        _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_ParseExposureTaskParams invalid PortraitOffset! ActivityID:%d ActivityTaskID:%d Value:%s", ActivityID, ActivityTaskID, tostring(RawPortraitOffset))
      end
    else
      _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_ParseExposureTaskParams invalid PortraitOffset! ActivityID:%d ActivityTaskID:%d Value:%s", ActivityID, ActivityTaskID, tostring(RawPortraitOffset))
    end
  end
  return {
    CharacterID = self:_GetPositiveParam(ParamMap, ExposureParamKey.CharacterID, 0, ActivityID, ActivityTaskID),
    GachaJumpID = self:_GetPositiveParam(ParamMap, ExposureParamKey.GachaJumpID, 0, ActivityID, ActivityTaskID),
    OriginalItemID = self:_GetPositiveParam(ParamMap, ExposureParamKey.OriginalItemID, 0, ActivityID, ActivityTaskID),
    ExchangedItemID = self:_GetPositiveParam(ParamMap, ExposureParamKey.ExchangedItemID, 0, ActivityID, ActivityTaskID),
    PortraitOffset = PortraitOffset
  }
end

function s_CSM_AE_ActivityExposure:_BuildDisplayRewardDatas(RewardDatas, OriginalItemID)
  local DisplayRewardDatas = {}
  for _, RewardData in ipairs(RewardDatas or {}) do
    if OriginalItemID <= 0 or RewardData.ItemID ~= OriginalItemID then
      DisplayRewardDatas[#DisplayRewardDatas + 1] = {
        ItemID = RewardData.ItemID,
        ItemCount = RewardData.ItemCount
      }
    end
  end
  return DisplayRewardDatas
end

function s_CSM_AE_ActivityExposure:_GetMissionRewardDatas(TaskData, ActivityID)
  local RewardDatas = type(TaskData.RewardDatas) == "table" and TaskData.RewardDatas or {}
  if next(RewardDatas) ~= nil then
    return RewardDatas
  end
  if TaskData.SubType ~= _SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_Task then
    return RewardDatas
  end
  local ActivityTaskID = GetPositiveNumber(TaskData.TaskID)
  local QuestMainTaskID = GetPositiveNumber("table" == type(TaskData.Args) and TaskData.Args[1] or nil)
  if QuestMainTaskID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_GetMissionRewardDatas invalid quest main task ID! ActivityID:%d ActivityTaskID:%d QuestMainTaskID:%d", ActivityID, ActivityTaskID, QuestMainTaskID)
    return RewardDatas
  end
  if not self.TaskInfoSystem then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_GetMissionRewardDatas TaskInfoSystem is unavailable! ActivityID:%d ActivityTaskID:%d QuestMainTaskID:%d", ActivityID, ActivityTaskID, QuestMainTaskID)
    return RewardDatas
  end
  local TaskUIConfig = self.TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, QuestMainTaskID)
  if not TaskUIConfig then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_GetMissionRewardDatas quest main task UI config not found! ActivityID:%d ActivityTaskID:%d QuestMainTaskID:%d", ActivityID, ActivityTaskID, QuestMainTaskID)
    return RewardDatas
  end
  local MissionRewardDatas = {}
  local RewardItems = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id)
  if not RewardItems then
    return MissionRewardDatas
  end
  for _, RewardItem in ipairs(RewardItems) do
    local RewardValues = _SP.SPUtil.split(RewardItem, "=")
    MissionRewardDatas[#MissionRewardDatas + 1] = {
      ItemID = tonumber(RewardValues[1]),
      ItemCount = tonumber(RewardValues[2])
    }
  end
  return MissionRewardDatas
end

function s_CSM_AE_ActivityExposure:_GetMissionUnlockState(TaskData, UnlockTaskID, ActivityID)
  local GES_Task = _SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_Task
  if TaskData.SubType ~= GES_Task then
    return TaskData.bUnlock == true
  end
  local QuestMainTaskID = GetPositiveInteger(UnlockTaskID)
  if QuestMainTaskID <= 0 then
    return TaskData.bUnlock == true
  end
  local ActivityTaskID = GetPositiveNumber(TaskData.TaskID)
  if not self.GameTaskSystem then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_GetMissionUnlockState GameTaskSystem is unavailable! ActivityID:%d ActivityTaskID:%d UnlockTaskID:%d", ActivityID, ActivityTaskID, QuestMainTaskID)
    return false
  end
  local TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  local bTaskProcessing = true == self.GameTaskSystem:IsTaskProcessing(TaskType, QuestMainTaskID)
  local bTaskFinished = true == self.GameTaskSystem:IsTaskFinished(TaskType, QuestMainTaskID)
  return bTaskProcessing or bTaskFinished
end

function s_CSM_AE_ActivityExposure:_BuildMissionData(TaskData, ExposureParams, ActivityID)
  local ActivityTaskID = GetPositiveNumber(TaskData.TaskID)
  local UnlockTaskID = TaskData.UnlockTaskID or 0
  local UnlockTaskDesc = TaskData.UnlockTaskDesc or 0
  local RewardDatas = self:_GetMissionRewardDatas(TaskData, ActivityID)
  return {
    ActivityTaskID = ActivityTaskID,
    ActivityID = TaskData.ActivityID,
    MaxCount = TaskData.Target,
    CurCount = TaskData.Progress,
    bUnlock = self:_GetMissionUnlockState(TaskData, UnlockTaskID, ActivityID),
    bFinished = TaskData.bFinished,
    bClaimed = TaskData.bClaimed,
    UnlockTaskID = UnlockTaskID,
    UnlockTaskDesc = UnlockTaskDesc,
    Title = TaskData.Title,
    Desc = TaskData.Desc,
    RewardDatas = self:_BuildDisplayRewardDatas(RewardDatas, ExposureParams.OriginalItemID),
    JumpSystemID = GetPositiveNumber(TaskData.JumpSystemID),
    CharacterID = ExposureParams.CharacterID,
    GachaJumpID = ExposureParams.GachaJumpID,
    OriginalItemID = ExposureParams.OriginalItemID,
    ExchangedItemID = ExposureParams.ExchangedItemID,
    PortraitOffset = ExposureParams.PortraitOffset
  }
end

function s_CSM_AE_ActivityExposure:_BuildMissionDatas(TaskDatas, ActivityID)
  local MissionDatas = {}
  for _, TaskData in pairs(TaskDatas or {}) do
    local ActivityTaskID = GetPositiveNumber(TaskData.TaskID)
    if ActivityTaskID > 0 then
      local ExposureParams = self:_ParseExposureTaskParams(TaskData, ActivityID)
      MissionDatas[#MissionDatas + 1] = self:_BuildMissionData(TaskData, ExposureParams, ActivityID)
    else
      _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:_BuildMissionDatas invalid activity task ID! ActivityID:%d ActivityTaskID:%d", ActivityID, ActivityTaskID)
    end
  end
  table.sort(MissionDatas, SortMissionData)
  return MissionDatas
end

function s_CSM_AE_ActivityExposure:_BuildMissionExposureData(ExposureData, TaskDatas)
  if ExposureData.SubType == _SP.DataManager.DataEnumTypeConfig.ActivityExposureSubType.Gameplay then
    return
  end
  local MissionDatas = self:_BuildMissionDatas(TaskDatas, ExposureData.ActivityID)
  ExposureData.MissionTabs = MissionDatas
  if 1 == #MissionDatas then
    ExposureData.MissionData = MissionDatas[1]
  end
end

function s_CSM_AE_ActivityExposure:RebuildActivityData(ActivityAndTaskData, bSkipRedDot)
  local ActivityData = ActivityAndTaskData.ActivityData
  local TaskDatas = ActivityAndTaskData.TaskData
  local ActivityExposureConfig = self.ActivityTaskModule:GetActivityExposureConfig(ActivityData.ActivityID)
  local taskList = {}
  for activityTaskID, taskData in pairs(TaskDatas) do
    local TaskData = {
      ActivityID = taskData.ActivityID,
      TaskID = taskData.TaskID,
      MaxCount = taskData.Target,
      CurCount = taskData.Progress,
      RewardDatas = taskData.RewardDatas,
      bFinished = taskData.bFinished,
      bClaimed = taskData.bClaimed
    }
    taskList[#taskList + 1] = TaskData
  end
  table.sort(taskList, SortActivityTaskData)
  if not bSkipRedDot and self.RedDotUIModule and ActivityData.ActivityID and ActivityData.ActivityID > 0 then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    for _, task in ipairs(taskList) do
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
          DynamicId = ActivityData.ActivityID
        },
        {
          RedDotConfigType = RedDotClientConfigType.ActivityTask_Reward_Claimable,
          DynamicId = task.TaskID
        }
      })
      local bActive = self.ActivityTaskModule:IsTaskRewardClaimable(task.TaskID, ActivityData.ActivityID)
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.ActivityTask_Reward_Claimable, task.TaskID, bActive, "ActivityExposure_RebuildData")
    end
  end
  local ExposureData = {
    ActivityID = ActivityData.ActivityID,
    ActivityType = ActivityData.ActivityType,
    FeatureKey = ActivityData.FeatureKey,
    JumpSysType = ActivityData.JumpSysType,
    JumpSys = ActivityData.JumpSystemID,
    Name = ActivityData.Name,
    Desc = ActivityData.Desc,
    StartTime = ActivityData.StartTime,
    EndTime = ActivityData.EndTime,
    bLimitTime = ActivityData.bLimitTime,
    RewardDatas = ActivityData.RewardDatas,
    TaskList = taskList,
    TaskNum = #taskList,
    SubType = ActivityExposureConfig.SubType,
    BgUMGName = ActivityExposureConfig.BgUMGName,
    TagName = ActivityExposureConfig.TagName,
    SlotTag = ActivityExposureConfig.SlotTag,
    MissionData = nil,
    MissionTabs = {}
  }
  self:_BuildMissionExposureData(ExposureData, TaskDatas)
  return ExposureData
end

function s_CSM_AE_ActivityExposure:GM_PrintActivityExposureData(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:GM_PrintActivityExposureData invalid ActivityID:%d", ActivityID)
    return false
  end
  if not self.ActivityTaskModule then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:GM_PrintActivityExposureData ActivityTask module is unavailable! ActivityID:%d", ActivityID)
    return false
  end
  local ActivityAndTaskData = self.ActivityTaskModule:GetActivityDataByActivityID(ActivityID)
  local ActivityData = ActivityAndTaskData and ActivityAndTaskData.ActivityData
  if not ActivityData or not ActivityData.bValid then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:GM_PrintActivityExposureData activity data is invalid! ActivityID:%d", ActivityID)
    return false
  end
  local ActivityExposureType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityExposure
  if ActivityData.ClientSystemType ~= ActivityExposureType then
    _SP.Logger.LogWarn("s_CSM_AE_ActivityExposure:GM_PrintActivityExposureData target is not an exposure activity! ActivityID:%d ClientSystemType:%d", ActivityID, ActivityData.ClientSystemType or 0)
    return false
  end
  local ActivityExposureConfig = self.ActivityTaskModule:GetActivityExposureConfig(ActivityID)
  local ActivityExposureUIData = self:RebuildActivityData(ActivityAndTaskData, true)
  local PrintData = {
    ActivityData = ActivityData,
    ActivityExposureConfig = ActivityExposureConfig,
    ActivityTaskData = ActivityAndTaskData.TaskData,
    ActivityExposureUIData = ActivityExposureUIData
  }
  _SP.Logger.LogFormat([[
s_CSM_AE_ActivityExposure:GM_PrintActivityExposureData ActivityID:%d
%s]], ActivityID, _SP.TableToString(PrintData, 5))
  return true
end

function s_CSM_AE_ActivityExposure:GetTaskData(TaskIndex)
  return self.CurrentActivityUIData.TaskList[TaskIndex]
end

function s_CSM_AE_ActivityExposure:GetTaskReward(TaskID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  self.ActivityTaskModule:RequestActivityTaskAllReward(self.ActivityID)
end

function s_CSM_AE_ActivityExposure:ShouldShowTotalRewardDescription()
  return self.ActivityTaskModule:ShouldShowTotalRewardDescription(self.ActivityID)
end

function s_CSM_AE_ActivityExposure:CalculateTotalRewardCount()
  return self.ActivityTaskModule:CalculateTotalRewardCount(self.ActivityID)
end

function s_CSM_AE_ActivityExposure:GetActivityTaskExtraParams()
  return self.ActivityTaskModule:GetActivityTaskExtraParams(self.ActivityID)
end

function s_CSM_AE_ActivityExposure:GetExtraDataBySystemFunctionType(SystemFunctionType, ...)
  local SystemFunctionTypeEnum = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  if tonumber(SystemFunctionType) == SystemFunctionTypeEnum.AbyssEntrance then
    return self:_GetAbyssLayerExtraData()
  end
  if not self.ActivityTaskModule then
    return nil
  end
  return self.ActivityTaskModule:GetExtraDataBySystemFunctionType(SystemFunctionType, ...)
end

function s_CSM_AE_ActivityExposure:_GetAbyssLayerExtraParam()
  if not self.ActivityTaskModule then
    return nil
  end
  local AbyssEntranceType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AbyssEntrance
  for _, ExtraParam in ipairs(self:GetActivityTaskExtraParams() or {}) do
    if tonumber(ExtraParam.SystemFunctionType) == AbyssEntranceType then
      return ExtraParam
    end
  end
  return nil
end

function s_CSM_AE_ActivityExposure:_GetAbyssLayerExtraData()
  local ExtraParam = self:_GetAbyssLayerExtraParam()
  if not ExtraParam or not self.AbyssSystem then
    return nil
  end
  local SystemJumpData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SystemJumpTable, ExtraParam.SystemJumpID)
  local AbyssID = GetPositiveInteger(SystemJumpData and SystemJumpData.IntArgs and SystemJumpData.IntArgs[1])
  local bReady = self.AbyssSystem:IsNetDataReady() == true
  if AbyssID <= 0 then
    AbyssID = tonumber(self.AbyssSystem:GetActivePermnantAbyssID()) or 0
  end
  local AbyssInfo = AbyssID > 0 and self.AbyssSystem:GetAbyssInfoByID(AbyssID) or nil
  if bReady and AbyssID > 0 and not AbyssInfo then
    AbyssID = tonumber(self.AbyssSystem:GetActivePermnantAbyssID()) or 0
    AbyssInfo = AbyssID > 0 and self.AbyssSystem:GetAbyssInfoByID(AbyssID) or nil
  end
  local DataInfo = {
    AbyssID = AbyssID,
    HighestLayer = 0,
    PassedLayerCount = 0,
    bReady = bReady
  }
  if not AbyssInfo or type(AbyssInfo.LayerList) ~= "table" then
    return DataInfo
  end
  for LayerKey, LayerInfo in pairs(AbyssInfo.LayerList) do
    if LayerInfo and LayerInfo.bPassed then
      local LayerIndex = tonumber(LayerKey) or 0
      DataInfo.PassedLayerCount = DataInfo.PassedLayerCount + 1
      if LayerIndex > DataInfo.HighestLayer then
        DataInfo.HighestLayer = LayerIndex
      end
    end
  end
  return DataInfo
end

function s_CSM_AE_ActivityExposure:_EnsureAbyssDataRequested()
  if not self.AbyssSystem or not self:_GetAbyssLayerExtraParam() then
    self:_UnsubscribeAbyssDataUpdate()
    return
  end
  self:_SubscribeAbyssDataUpdate()
  if self.AbyssSystem:IsNetDataReady() then
    self:_StopAbyssDataReadyPoll()
    return
  end
  if self.AbyssDataReadyPollTickHandle then
    return
  end
  self.AbyssSystem:InitNetData(nil)
  self.AbyssDataReadyPollElapsed = 0
  self.AbyssDataReadyPollTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnAbyssDataReadyPoll)
end

function s_CSM_AE_ActivityExposure:_SubscribeAbyssDataUpdate()
  if not self.AbyssSystem or self.BindIDAbyssDataUpdate then
    return
  end
  self.BindIDAbyssDataUpdate = self.AbyssSystem:RegisterAbyssDataUpdate(self, self.OnAbyssDataUpdate)
end

function s_CSM_AE_ActivityExposure:_UnsubscribeAbyssDataUpdate()
  self:_StopAbyssDataReadyPoll()
  if not self.AbyssSystem or not self.BindIDAbyssDataUpdate then
    return
  end
  self.AbyssSystem:UnregisterAbyssDataUpdate(self.BindIDAbyssDataUpdate)
  self.BindIDAbyssDataUpdate = nil
end

function s_CSM_AE_ActivityExposure:_StopAbyssDataReadyPoll()
  if self.AbyssDataReadyPollTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.AbyssDataReadyPollTickHandle)
    self.AbyssDataReadyPollTickHandle = nil
  end
  self.AbyssDataReadyPollElapsed = 0
end

function s_CSM_AE_ActivityExposure:OnAbyssDataReadyPoll(DeltaTime)
  if not self.AbyssSystem or self.ActivityID <= 0 then
    self:_StopAbyssDataReadyPoll()
    return
  end
  self.AbyssDataReadyPollElapsed = (self.AbyssDataReadyPollElapsed or 0) + DeltaTime
  if self.AbyssDataReadyPollElapsed < AbyssDataReadyPollInterval then
    return
  end
  self.AbyssDataReadyPollElapsed = 0
  if not self:_GetAbyssLayerExtraParam() then
    self:_StopAbyssDataReadyPoll()
    return
  end
  if self.AbyssSystem:IsNetDataReady() then
    self:_StopAbyssDataReadyPoll()
    self.OnActivityTaskDataUpdateUIDelegate:Broadcast(self.ActivityID, false)
  end
end

function s_CSM_AE_ActivityExposure:OnAbyssDataUpdate(AbyssID)
  if not (not (self.ActivityID <= 0) and self.AbyssSystem) or not self.AbyssSystem:IsNetDataReady() then
    return
  end
  self:_StopAbyssDataReadyPoll()
  self.OnActivityTaskDataUpdateUIDelegate:Broadcast(self.ActivityID, false)
end

function s_CSM_AE_ActivityExposure:GetBattlePassTransID(SystemJumpID)
  local systemJumpData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SystemJumpTable, SystemJumpID)
  if not systemJumpData then
    return 1001, nil
  end
  local battlePassData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BattlePass, systemJumpData.IntArgs[1])
  if not battlePassData then
    return systemJumpData.IntArgs[1], nil
  end
  return systemJumpData.IntArgs[1], battlePassData.Name
end

function s_CSM_AE_ActivityExposure:OnActivityTaskDataUpdate(ActivityID, bSucc)
  if not bSucc or ActivityID ~= self.ActivityID then
    return
  end
  local SelectedActivityID = self.ActivityMainUISystem and self.ActivityMainUISystem.SelectActivityID or 0
  if SelectedActivityID > 0 and SelectedActivityID ~= ActivityID then
    return
  end
  local bRefreshAll = not self.CurrentActivityUIData or self.CurrentActivityUIData.ActivityID ~= ActivityID
  self:UpdateCurrentActivityUIData(not bRefreshAll)
  self.OnActivityTaskDataUpdateUIDelegate:Broadcast(ActivityID, bRefreshAll)
end

function s_CSM_AE_ActivityExposure:OnActivityTaskReward(BindID, bSucc)
  if BindID == self.ActivityID then
    self:UpdateCurrentActivityUIData()
    self.OnActivityTaskRewardUIDelegate:Broadcast(self.ActivityID)
  end
end

function s_CSM_AE_ActivityExposure:RegisterActivityTaskDataUpdateUIDelegate(LuaObject, Callback, ...)
  return self.OnActivityTaskDataUpdateUIDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_AE_ActivityExposure:UnRegisterActivityTaskDataUpdateUIDelegate(BindID)
  self.OnActivityTaskDataUpdateUIDelegate:UnRegister(BindID)
end

function s_CSM_AE_ActivityExposure:RegisterActivityTaskRewardUIDelegate(LuaObject, Callback, ...)
  return self.OnActivityTaskRewardUIDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_AE_ActivityExposure:UnRegisterActivityTaskRewardUIDelegate(BindID)
  self.OnActivityTaskRewardUIDelegate:UnRegister(BindID)
end

function s_CSM_AE_ActivityExposure:_GetActivityRedDotState(ActivityID)
  if not ActivityID or ActivityID <= 0 then
    return self.SubModuleConfig.TrackRedDot.None
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local bActive = _SP.UIManager.UIRedDotManager:IsRedDotActive(RedDotClientConfigType.ActivityCenter_Tab_Normal_Client, ActivityID)
  return bActive and self.SubModuleConfig.TrackRedDot.Has or self.SubModuleConfig.TrackRedDot.None
end

function s_CSM_AE_ActivityExposure:_BuildActivityClickEventData(Params, IncludeBattlePassLevel)
  Params = Params or {}
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.activity_id = tostring(Params.activity_id or "")
  event_data.activity_type = tonumber(Params.activity_type) or 0
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID("ActivityExposure"))
  event_data.button_name = tostring(Params.button_name or "")
  event_data.status = tostring(Params.status or "")
  event_data.task_id = tostring(Params.task_id or "")
  event_data.red_dot = tonumber(Params.red_dot) or 0
  if IncludeBattlePassLevel then
    event_data.battlepass_level = tonumber(Params.battlepass_level) or 0
  end
  return event_data
end

function s_CSM_AE_ActivityExposure:TrackDataReport_Activity_ActivityClickWantedposter(Params)
  local config = _SP.TrackSystem.Config
  local event_data = self:_BuildActivityClickEventData(Params, true)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Click_Wantedposter, event_data)
end

function s_CSM_AE_ActivityExposure:TrackDataReport_Activity_ActivityClickHunt(Params)
  local config = _SP.TrackSystem.Config
  local event_data = self:_BuildActivityClickEventData(Params, false)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Click_Hunt, event_data)
end

function s_CSM_AE_ActivityExposure:RequestActivityTaskReward(TaskID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  self.ActivityTaskModule:RequestActivityTaskReward(TaskID)
end

function s_CSM_AE_ActivityExposure:ExecuteSystemJump(SystemJumpID, bDetectiveHandbook)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  if bDetectiveHandbook then
    local MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
    if MonsterHuntModule then
      MonsterHuntModule._PendingOpenIntoType = MonsterHuntModule.OpenDetectiveHandbookSource.ActivityCenter
    end
  end
  return _SP.SystemFunctionController:ExecuteSystemJump(SystemJumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function s_CSM_AE_ActivityExposure:ExecuteActivityJump()
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  local UIData = self.CurrentActivityUIData
  if not (UIData and UIData.JumpSys) or 0 == UIData.JumpSys then
    return
  end
  if 1 == UIData.JumpSysType then
    self:ExitSystemForJump()
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  if ActivityModule then
    ActivityModule:ExecuteActivityJump(UIData.ActivityID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  end
end

return s_CSM_AE_ActivityExposure
