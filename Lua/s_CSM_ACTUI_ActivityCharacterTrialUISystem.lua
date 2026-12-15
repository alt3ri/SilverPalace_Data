local s_CSM_ACTUI_ActivityCharacterTrialUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ACTIVITY_CHARACTER_TRIAL_AUTO_OPEN_KEY = "ActivityCharacterTrialAutoOpen"
local ACTIVITY_CHARACTER_TRIAL_PARAM_KEY = {
  PortraitOffset = "PortraitOffset"
}

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnConstruct(WaitingList)
  self.OnCharacterTrialDataRefreshDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterTrialSelectionChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._ActivityID = 0
  self._WidgetName = nil
  self._ActivityData = nil
  self._CharacterTrialList = {}
  self._TaskIDToViewData = {}
  self._SelectedTaskID = nil
  self._PendingSelectTaskID = 0
  self._ActivityTaskDataUpdateHandle = nil
  self._ActivityTaskRewardHandle = nil
  self._HandleProxy = nil
  self._RedDotUIModule = nil
  self._ActivityMainUISystem = nil
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnInitialize(WaitingList)
  self._RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self._ActivityTaskModule = self:GetOtherSubModule("ActivityTask")
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self._ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
  if self._ActivityTaskModule then
    self._ActivityTaskDataUpdateHandle = self._ActivityTaskModule:RegisterActivityTaskDataUpdateDelegate(self, self._OnActivityTaskDataUpdate)
    self._ActivityTaskRewardHandle = self._ActivityTaskModule:RegisterActivityTaskRewardDelegate(self, self._OnActivityTaskReward)
  else
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnInitialize ActivityTask module is nil")
  end
  self._HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityCharacterTrialUI
  })
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnUnInitialize()
  if self._ActivityMainUISystem then
    self._ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self._ActivityTaskModule then
    if self._ActivityTaskDataUpdateHandle then
      self._ActivityTaskModule:UnRegisterActivityTaskDataUpdateDelegate(self._ActivityTaskDataUpdateHandle)
      self._ActivityTaskDataUpdateHandle = nil
    end
    if self._ActivityTaskRewardHandle then
      self._ActivityTaskModule:UnRegisterActivityTaskRewardDelegate(self._ActivityTaskRewardHandle)
      self._ActivityTaskRewardHandle = nil
    end
  end
  if self.OnCharacterTrialDataRefreshDelegate then
    self.OnCharacterTrialDataRefreshDelegate:RemoveAll()
  end
  if self.OnCharacterTrialSelectionChangedDelegate then
    self.OnCharacterTrialSelectionChangedDelegate:RemoveAll()
  end
  self._HandleProxy = nil
  self._ActivityTaskModule = nil
  self._RedDotUIModule = nil
  self._ActivityMainUISystem = nil
  self:_ClearActivityState(false)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnSystemFunctionActive(Params, SystemFunctionType)
  self.ViewModel = self.ViewModel or self.ParentSubModule:GetViewModel()
  local SwitcherParams = Params and Params.SwitcherParams or nil
  if not SwitcherParams then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnSystemFunctionActive SwitcherParams is nil")
    return
  end
  if not _SP.SPUtil.IsNullOrEmpty(SwitcherParams.WidgetName) then
    self._WidgetName = SwitcherParams.WidgetName
    local bValidActivity = self:SetActivityID(SwitcherParams.ActivityID, SwitcherParams.TaskID, SwitcherParams.PreparedActivityData)
    if self._ActivityMainUISystem and bValidActivity then
      self._ActivityMainUISystem:OpenActivityWidget("ActivityCharacterTrialUI", self._WidgetName, self._ActivityID, self)
    end
    return
  end
  self:SetActivityID(SwitcherParams.ActivityID, SwitcherParams.TaskID, SwitcherParams.PreparedActivityData)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  local SwitcherParams = Params and Params.SwitcherParams or nil
  if SwitcherParams then
    local PreviousWidgetName = self._WidgetName
    if not _SP.SPUtil.IsNullOrEmpty(SwitcherParams.WidgetName) then
      self._WidgetName = SwitcherParams.WidgetName
    end
    if SwitcherParams.ActivityID ~= nil then
      local bValidActivity = self:SetActivityID(SwitcherParams.ActivityID, SwitcherParams.TaskID, SwitcherParams.PreparedActivityData)
      if PreviousWidgetName ~= self._WidgetName and self.ViewModel and PreviousWidgetName then
        self.ViewModel:CloseWidget(PreviousWidgetName)
      end
      if self._ActivityMainUISystem and self._WidgetName and bValidActivity then
        self._ActivityMainUISystem:OpenActivityWidget("ActivityCharacterTrialUI", self._WidgetName, self._ActivityID, self)
      end
      return
    end
  end
  self:_RebuildCharacterTrialViewData(true)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self._ActivityMainUISystem then
    self._ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.ViewModel and self._WidgetName then
    self.ViewModel:CloseWidget(self._WidgetName)
  end
  self:_ClearActivityState(true)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:SetActivityID(InActivityID, InTaskID, PreparedActivityData)
  local ActivityID = tonumber(InActivityID) or 0
  if ActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:SetActivityID invalid ActivityID:%s", tostring(InActivityID))
    return false
  end
  if not self._ActivityTaskModule then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:SetActivityID ActivityTask module is nil, ActivityID:%d", ActivityID)
    return false
  end
  self._PendingSelectTaskID = tonumber(InTaskID) or 0
  local bActivityChanged = self._ActivityID ~= ActivityID
  if bActivityChanged and self._ActivityMainUISystem then
    self._ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self._ActivityID = ActivityID
  self._ActivityTaskModule:SetActivityID(ActivityID)
  if not bActivityChanged or PreparedActivityData then
    self:_RebuildCharacterTrialViewData(true)
    return true
  end
  self:_RebuildCharacterTrialViewData(true)
  local bRequestSent = self._ActivityTaskModule:RequestActivityTaskData(ActivityID)
  if not bRequestSent then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:SetActivityID request failed, use cached data, ActivityID:%d", ActivityID)
  end
  return true
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetActivityID()
  return self._ActivityID
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetWidgetName()
  return self._WidgetName
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetActivityInfo()
  if not self._ActivityData then
    return nil
  end
  return {
    ActivityID = self._ActivityID,
    Title = self._ActivityData.Name or 0,
    Desc = self._ActivityData.Desc or 0,
    InfoID = self._ActivityData.FeatureInfoID or 0,
    FeatureKey = self._ActivityData.FeatureKey
  }
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetActivityStartTime()
  return self._ActivityData and self._ActivityData.StartTime or 0
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetActivityEndTime()
  return self._ActivityData and self._ActivityData.EndTime or 0
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetCharacterTrialList()
  local Result = {}
  for Index, ViewData in ipairs(self._CharacterTrialList) do
    Result[Index] = self:_CopyViewData(ViewData)
  end
  return Result
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetSelectedTaskID()
  return self._SelectedTaskID
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetSelectedCharacterTrialData()
  return self:GetCharacterTrialDataByTaskID(self._SelectedTaskID)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GetCharacterTrialDataByTaskID(TaskID)
  local ViewData = self._TaskIDToViewData[tonumber(TaskID) or 0]
  return ViewData and self:_CopyViewData(ViewData) or nil
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:SelectCharacterTrialByTaskID(TaskID)
  TaskID = tonumber(TaskID) or 0
  if not self._TaskIDToViewData[TaskID] then
    return false
  end
  if self._SelectedTaskID == TaskID then
    return true
  end
  self._SelectedTaskID = TaskID
  self.OnCharacterTrialSelectionChangedDelegate:Broadcast(TaskID)
  return true
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:RegisterDataRefreshDelegate(LuaObject, Callback, ...)
  return self.OnCharacterTrialDataRefreshDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:UnRegisterDataRefreshDelegate(BindID)
  self.OnCharacterTrialDataRefreshDelegate:UnRegister(BindID)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:RegisterSelectionChangedDelegate(LuaObject, Callback, ...)
  return self.OnCharacterTrialSelectionChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:UnRegisterSelectionChangedDelegate(BindID)
  self.OnCharacterTrialSelectionChangedDelegate:UnRegister(BindID)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:RequestActivityTaskReward(TaskID)
  if self._ActivityMainUISystem and self._ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return false
  end
  TaskID = tonumber(TaskID) or 0
  if not self._ActivityTaskModule or not self._TaskIDToViewData[TaskID] then
    return false
  end
  return self._ActivityTaskModule:RequestActivityTaskReward(TaskID)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:StartCharacterTrial(TaskID)
  if self._ActivityMainUISystem and self._ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return false
  end
  local ViewData = self._TaskIDToViewData[tonumber(TaskID) or self._SelectedTaskID or 0]
  local JumpSystemID, DungeonID = self:_ResolveCharacterTrialDungeon(ViewData)
  if not JumpSystemID then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:StartCharacterTrial invalid TrialJump, ActivityID:%d TaskID:%d", self._ActivityID, ViewData and ViewData.TaskID or 0)
    self:_ClearCharacterTrialAutoOpenContext()
    return false
  end
  local SwitchHandle = _SP.SystemFunctionController:ExecuteSystemJump(JumpSystemID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  if nil == SwitchHandle then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:StartCharacterTrial jump rejected, ActivityID:%d TaskID:%d JumpSystemID:%d", self._ActivityID, ViewData.TaskID, JumpSystemID)
    self:_ClearCharacterTrialAutoOpenContext()
    return false
  end
  _SP.SystemFunctionController:SetSystemParam(ACTIVITY_CHARACTER_TRIAL_AUTO_OPEN_KEY, {
    ActivityID = self._ActivityID,
    TaskID = ViewData.TaskID,
    TrialJumpSystemID = JumpSystemID,
    DungeonID = DungeonID
  })
  return true
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:GoToGacha(TaskID)
  if self._ActivityMainUISystem and self._ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return false
  end
  local ViewData = self._TaskIDToViewData[tonumber(TaskID) or self._SelectedTaskID or 0]
  return self:_ExecuteSystemJump(ViewData, ViewData and ViewData.GachaJumpSystemID or 0, "GoToGacha")
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:TrackDataReport_Activity_ActivityClickUpcharacter(Params)
  Params = Params or {}
  local ButtonName = Params.button_name
  local TrackButtonName = self.SubModuleConfig.TrackButtonName
  if ButtonName ~= TrackButtonName.Rule and ButtonName ~= TrackButtonName.Gacha and ButtonName ~= TrackButtonName.Trial then
    return
  end
  local ViewData = self:GetSelectedCharacterTrialData()
  local Controller = self.ViewModel and self._WidgetName and self.ViewModel:GetWidgetLuaObject(self._WidgetName) or nil
  if not (Controller and Controller.bIsShow and not (self._ActivityID <= 0) and self._ActivityData and self._ActivityData.ActivityType ~= nil and ViewData) or ViewData.ActivityID ~= self._ActivityID or (tonumber(ViewData.CharacterID) or 0) <= 0 then
    return
  end
  if ButtonName == TrackButtonName.Trial and (tonumber(ViewData.TaskID) or 0) <= 0 then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.activity_id = tostring(self._ActivityID)
  event_data.activity_type = tostring(self._ActivityData.ActivityType)
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID(self.SubModuleConfig.TrackActionName))
  event_data.button_name = tostring(ButtonName)
  event_data.trial_char = tostring(ViewData.CharacterID)
  event_data.red_dot = self:_GetActivityTabRedDotState()
  if ButtonName == TrackButtonName.Trial then
    event_data.task_id = tostring(ViewData.TaskID)
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Click_Upcharacter, event_data)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_GetActivityTabRedDotState()
  if not self._RedDotUIModule then
    return "0"
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local bActive = self._RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_Normal, self._ActivityID) or self._RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_New, self._ActivityID) or self._RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_Normal_Client, self._ActivityID)
  return bActive and "1" or "0"
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ParseTaskParams(TaskData)
  local ParamMap = TaskData and TaskData.ParamMap or nil
  if type(ParamMap) ~= "table" then
    return nil
  end
  local ParsedParams = {
    CharacterID = tonumber(ParamMap.CharacterID) or 0,
    GachaJumpSystemID = tonumber(ParamMap.GachaJumpID) or 0,
    OriginalItemID = tonumber(ParamMap.OriginalItemID) or 0,
    ExchangedItemID = tonumber(ParamMap.ExchangedItemID) or 0,
    PortraitOffset = self:_ParsePortraitOffset(ParamMap, TaskData.TaskID)
  }
  ParsedParams.CharacterID = ParsedParams.CharacterID > 0 and ParsedParams.CharacterID or 0
  ParsedParams.GachaJumpSystemID = ParsedParams.GachaJumpSystemID > 0 and ParsedParams.GachaJumpSystemID or 0
  ParsedParams.OriginalItemID = ParsedParams.OriginalItemID > 0 and ParsedParams.OriginalItemID or 0
  ParsedParams.ExchangedItemID = ParsedParams.ExchangedItemID > 0 and ParsedParams.ExchangedItemID or 0
  if ParsedParams.CharacterID <= 0 then
    return nil
  end
  return ParsedParams
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ParsePortraitOffset(ParamMap, TaskID)
  local PortraitOffset = {X = 0, Y = 0}
  local RawPortraitOffset = ParamMap and ParamMap[ACTIVITY_CHARACTER_TRIAL_PARAM_KEY.PortraitOffset] or nil
  if nil == RawPortraitOffset then
    return PortraitOffset
  end
  local OffsetText = tostring(RawPortraitOffset)
  local bHasOpeningParen = string.sub(OffsetText, 1, 1) == "("
  local bHasClosingParen = string.sub(OffsetText, -1) == ")"
  if not bHasOpeningParen or not bHasClosingParen then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ParsePortraitOffset invalid PortraitOffset! ActivityID:%d TaskID:%d Value:%s", self._ActivityID, tonumber(TaskID) or 0, OffsetText)
    return PortraitOffset
  end
  local OffsetValues = _SP.SPUtil.split(string.sub(OffsetText, 2, -2), ",", true) or {}
  local XValue = tonumber(OffsetValues[1])
  local YValue = tonumber(OffsetValues[2])
  PortraitOffset.X = XValue or 0
  PortraitOffset.Y = YValue or 0
  if 2 ~= #OffsetValues or nil == XValue or nil == YValue then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ParsePortraitOffset invalid PortraitOffset! ActivityID:%d TaskID:%d Value:%s", self._ActivityID, tonumber(TaskID) or 0, OffsetText)
  end
  return PortraitOffset
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_BuildCharacterTrialViewData(TaskData)
  local ParsedParams = self:_ParseTaskParams(TaskData)
  if not ParsedParams or (tonumber(ParsedParams.CharacterID) or 0) <= 0 then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:_BuildCharacterTrialViewData invalid Params, ActivityID:%d TaskID:%d", self._ActivityID, TaskData and TaskData.TaskID or 0)
    return nil
  end
  local TaskID = TaskData.TaskID
  return {
    ActivityID = self._ActivityID,
    TaskID = TaskID,
    CharacterID = tonumber(ParsedParams.CharacterID),
    Desc = TaskData.Desc or 0,
    Progress = TaskData.Progress or 0,
    Target = TaskData.Target or 0,
    RewardDatas = self:_BuildDisplayRewardDatas(TaskData.RewardDatas, ParsedParams.OriginalItemID, ParsedParams.ExchangedItemID),
    RewardState = self:_GetRewardState(TaskID),
    TrialJumpSystemID = TaskData.JumpSystemID or 0,
    GachaJumpSystemID = ParsedParams.GachaJumpSystemID,
    Args = self:_CopyArray(TaskData.Args),
    Params = self:_CopyArray(TaskData.Params),
    PortraitOffset = self:_CopyPortraitOffset(ParsedParams.PortraitOffset)
  }
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_HasActivityTaskData(ActivityInfo)
  local TaskData = ActivityInfo and ActivityInfo.TaskData
  if type(TaskData) ~= "table" then
    return false
  end
  return next(TaskData) ~= nil
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_RebuildCharacterTrialViewData(bBroadcast)
  local PreviousSelectedTaskID = self._SelectedTaskID
  local ActivityInfo = self._ActivityTaskModule and self._ActivityTaskModule:GetActivityDataByActivityID(self._ActivityID) or nil
  self._ActivityData = ActivityInfo and ActivityInfo.ActivityData or nil
  self._CharacterTrialList = {}
  self._TaskIDToViewData = {}
  for _, TaskData in pairs(ActivityInfo and ActivityInfo.TaskData or {}) do
    local ViewData = self:_BuildCharacterTrialViewData(TaskData)
    if ViewData then
      self._CharacterTrialList[#self._CharacterTrialList + 1] = ViewData
    end
  end
  table.sort(self._CharacterTrialList, s_CSM_ACTUI_ActivityCharacterTrialUISystem._SortViewDataByTaskID)
  for _, ViewData in ipairs(self._CharacterTrialList) do
    self._TaskIDToViewData[ViewData.TaskID] = ViewData
  end
  local PendingTaskID = self._PendingSelectTaskID
  local DesiredTaskID
  if PendingTaskID and PendingTaskID > 0 then
    if self._TaskIDToViewData[PendingTaskID] then
      DesiredTaskID = PendingTaskID
      self._PendingSelectTaskID = 0
    elseif self:_HasActivityTaskData(ActivityInfo) then
      self._PendingSelectTaskID = 0
    end
  end
  if nil == DesiredTaskID then
    if PreviousSelectedTaskID and self._TaskIDToViewData[PreviousSelectedTaskID] then
      DesiredTaskID = PreviousSelectedTaskID
    else
      local FirstViewData = self._CharacterTrialList[1]
      DesiredTaskID = FirstViewData and FirstViewData.TaskID or nil
    end
  end
  self._SelectedTaskID = DesiredTaskID
  self:_RefreshRewardRedDots()
  if bBroadcast then
    self.OnCharacterTrialDataRefreshDelegate:Broadcast(self._ActivityID)
    if PreviousSelectedTaskID ~= self._SelectedTaskID then
      self.OnCharacterTrialSelectionChangedDelegate:Broadcast(self._SelectedTaskID)
    end
  end
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_RefreshRewardRedDots()
  if not (self._RedDotUIModule and self._ActivityTaskModule) or self._ActivityID <= 0 then
    return
  end
  local RedDotConfigType = self.SubModuleConfig.RedDotConfigType
  for _, ViewData in ipairs(self._CharacterTrialList) do
    self._RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = RedDotConfigType.ActivityCenterTab,
        DynamicId = self._ActivityID
      },
      {
        RedDotConfigType = RedDotConfigType.TaskRewardClaimable,
        DynamicId = ViewData.TaskID
      }
    })
    local bActive = self._ActivityTaskModule:IsTaskRewardClaimable(ViewData.TaskID, self._ActivityID)
    self._RedDotUIModule:SetRedDotActive(RedDotConfigType.TaskRewardClaimable, ViewData.TaskID, bActive, "ActivityCharacterTrialUI_RefreshRewardRedDots")
  end
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ClearActivityState(bBroadcast)
  local PreviousSelectedTaskID = self._SelectedTaskID
  self._ActivityID = 0
  self._WidgetName = nil
  self._ActivityData = nil
  self._CharacterTrialList = {}
  self._TaskIDToViewData = {}
  self._SelectedTaskID = nil
  self._PendingSelectTaskID = 0
  if bBroadcast then
    self.OnCharacterTrialDataRefreshDelegate:Broadcast(0)
    if nil ~= PreviousSelectedTaskID then
      self.OnCharacterTrialSelectionChangedDelegate:Broadcast(nil)
    end
  end
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_GetRewardState(TaskID)
  local RewardState = self.SubModuleConfig.RewardState
  if self._ActivityTaskModule:IsTaskClaimed(TaskID, self._ActivityID) then
    return RewardState.Claimed
  end
  if self._ActivityTaskModule:IsTaskRewardClaimable(TaskID, self._ActivityID) then
    return RewardState.Claimable
  end
  return RewardState.InProgress
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_CopyArray(InArray)
  local Result = {}
  for Index, Value in ipairs(InArray or {}) do
    Result[Index] = Value
  end
  return Result
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_CopyRewardDatas(InRewardDatas)
  local Result = {}
  for Index, RewardData in ipairs(InRewardDatas or {}) do
    Result[Index] = {
      ItemID = RewardData.ItemID,
      ItemCount = RewardData.ItemCount
    }
  end
  return Result
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_CopyPortraitOffset(InPortraitOffset)
  return {
    X = tonumber(InPortraitOffset and InPortraitOffset.X) or 0,
    Y = tonumber(InPortraitOffset and InPortraitOffset.Y) or 0
  }
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_BuildDisplayRewardDatas(InRewardDatas, OriginalItemID, ExchangedItemID)
  local Result = self:_CopyRewardDatas(InRewardDatas)
  OriginalItemID = tonumber(OriginalItemID) or 0
  ExchangedItemID = tonumber(ExchangedItemID) or 0
  if OriginalItemID <= 0 or ExchangedItemID <= 0 then
    return Result
  end
  for _, RewardData in ipairs(Result) do
    if RewardData.ItemID == OriginalItemID then
      RewardData.ItemID = ExchangedItemID
    end
  end
  return Result
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_CopyViewData(ViewData)
  return {
    ActivityID = ViewData.ActivityID,
    TaskID = ViewData.TaskID,
    CharacterID = ViewData.CharacterID,
    Desc = ViewData.Desc,
    Progress = ViewData.Progress,
    Target = ViewData.Target,
    RewardDatas = self:_CopyRewardDatas(ViewData.RewardDatas),
    RewardState = ViewData.RewardState,
    TrialJumpSystemID = ViewData.TrialJumpSystemID,
    GachaJumpSystemID = ViewData.GachaJumpSystemID,
    Args = self:_CopyArray(ViewData.Args),
    Params = self:_CopyArray(ViewData.Params),
    PortraitOffset = self:_CopyPortraitOffset(ViewData.PortraitOffset)
  }
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem._SortViewDataByTaskID(A, B)
  return A.TaskID < B.TaskID
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_IsDungeonJumpGroup(SystemFunctionGroupConfig)
  local EnterSystemTypeList = SystemFunctionGroupConfig and SystemFunctionGroupConfig.EnterSystemTypeList
  if type(EnterSystemTypeList) ~= "table" then
    return false
  end
  local DungeonJumpSystemType = _SP.SystemFunctionController.Config.SystemFunctionType.DungeonJump
  for _, SystemFunctionType in pairs(EnterSystemTypeList) do
    if SystemFunctionType == DungeonJumpSystemType then
      return true
    end
  end
  return false
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ResolveCharacterTrialDungeon(ViewData)
  local JumpSystemID = ViewData and tonumber(ViewData.TrialJumpSystemID) or 0
  if JumpSystemID <= 0 then
    return nil, 0
  end
  local JumpConfig, _, SystemFunctionGroupConfig = _SP.SystemFunctionController:GetSystemJumpConfig(JumpSystemID)
  if not JumpConfig or not self:_IsDungeonJumpGroup(SystemFunctionGroupConfig) then
    return nil, 0
  end
  local DungeonID = tonumber(JumpConfig.IntArgs and JumpConfig.IntArgs[1]) or 0
  if DungeonID <= 0 then
    return nil, 0
  end
  return JumpSystemID, DungeonID
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ClearCharacterTrialAutoOpenContext()
  _SP.SystemFunctionController:SetSystemParam(ACTIVITY_CHARACTER_TRIAL_AUTO_OPEN_KEY, nil)
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_ExecuteSystemJump(ViewData, SystemJumpID, ActionName)
  SystemJumpID = tonumber(SystemJumpID) or 0
  if not ViewData or SystemJumpID <= 0 then
    _SP.Logger.LogWarn("s_CSM_ACTUI_ActivityCharacterTrialUISystem:%s invalid SystemJump, ActivityID:%d TaskID:%d", ActionName, self._ActivityID, ViewData and ViewData.TaskID or 0)
    return false
  end
  _SP.SystemFunctionController:ExecuteSystemJump(SystemJumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  return true
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_OnActivityTaskDataUpdate(ActivityID, bSucc)
  if bSucc and self._ActivityID == ActivityID then
    self:_RebuildCharacterTrialViewData(true)
  end
end

function s_CSM_ACTUI_ActivityCharacterTrialUISystem:_OnActivityTaskReward(ActivityID, bSucc)
  if bSucc and self._ActivityID == ActivityID then
    self:_RebuildCharacterTrialViewData(true)
  end
end

return s_CSM_ACTUI_ActivityCharacterTrialUISystem
