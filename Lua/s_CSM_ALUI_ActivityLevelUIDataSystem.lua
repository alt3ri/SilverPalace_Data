local s_CSM_ALUI_ActivityLevelUIDataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnConstruct(waitingList)
  self.ActivityTaskSystem = self:GetOtherSubModule("ActivityTask")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.BindIDActivityTaskDataUpdate = self.ActivityTaskSystem:RegisterActivityTaskDataUpdateDelegate(self, self.OnActivityTaskDataUpdate)
  self.BindIDActivityTaskReward = self.ActivityTaskSystem:RegisterActivityTaskRewardDelegate(self, self.OnActivityTaskReward)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityLevelUI
  })
  self.OnActivityLevelDataUpdateUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClaimSignInActivityRewardUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and PopupModule.RegisterOnCurrencyListRuleBtnClicked then
    self.BindIDOnCurrencyListRuleBtnClicked = PopupModule:RegisterOnCurrencyListRuleBtnClicked(self, self.OnCurrencyListRuleBtnClicked)
  end
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnInitialize(waitingList)
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self.ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnActive()
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnClear(waitingList)
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnUnInitialize()
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self.ActivityMainUISystem = nil
  if self.DirectLevelLoadHandle then
    self.DirectLevelLoadHandle:ReleaseAll()
    self.DirectLevelLoadHandle = nil
  end
  self.DirectLevelWidgetName = nil
  self.DirectLevelWaiters = nil
  local SignInActivityModule = self:GetOtherSubModule("ActivityTask")
  if SignInActivityModule then
    if self.BindIDActivityTaskDataUpdate then
      SignInActivityModule:UnRegisterActivityTaskDataUpdateDelegate(self.BindIDActivityTaskDataUpdate)
      self.BindIDActivityTaskDataUpdate = nil
    end
    if self.BindIDActivityTaskReward then
      SignInActivityModule:UnRegisterActivityTaskRewardDelegate(self.BindIDActivityTaskReward)
      self.BindIDActivityTaskReward = nil
    end
  end
  if nil ~= self.OnActivityLevelDataUpdateUIDelegate then
    self.OnActivityLevelDataUpdateUIDelegate:RemoveAll()
  end
  if nil ~= self.OnClaimSignInActivityRewardUIDelegate then
    self.OnClaimSignInActivityRewardUIDelegate:RemoveAll()
  end
  if self.BindIDOnCurrencyListRuleBtnClicked then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule and PopupModule.UnRegisterOnCurrencyListRuleBtnClicked then
      PopupModule:UnRegisterOnCurrencyListRuleBtnClicked(self.BindIDOnCurrencyListRuleBtnClicked)
    end
    self.BindIDOnCurrencyListRuleBtnClicked = nil
  end
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnSystemFunctionActive(Params)
  self.ViewModel = self.ViewModel or self.ParentSubModule:GetViewModel()
  local SwitcherParams = Params.SwitcherParams
  if not SwitcherParams then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  if not _SP.SPUtil.IsNullOrEmpty(SwitcherParams.WidgetName) then
    self.WidgetName = SwitcherParams.WidgetName
  end
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self.ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
  self:SetActivityID(SwitcherParams.ActivityID or 0, SwitcherParams.PreparedActivityData)
  self:UpdateActivityTaskData()
  local WidgetName, ActivityID = self.WidgetName, self.ActivityID
  if not self.ActivityMainUISystem or not self.ActivityMainUISystem:OpenActivityWidget("ActivityLevelUI", WidgetName, ActivityID, self) then
    self:EnsureDirectLevelWidget(WidgetName, ActivityID, function(bReady)
      self.ViewModel = self.ViewModel or self.ParentSubModule:GetViewModel()
      if bReady and self.ActivityID == ActivityID and self.WidgetName == WidgetName and self.ViewModel then
        self.ViewModel:OpenWidget(WidgetName)
      end
    end)
  end
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:EnsureDirectLevelWidget(WidgetName, ActivityID, Callback)
  self.ViewModel = self.ViewModel or self.ParentSubModule:GetViewModel()
  if not self.ViewModel then
    Callback(false)
    return
  end
  if self.ViewModel:GetWidgetLuaObject(WidgetName) then
    Callback(true)
    return
  end
  if self.DirectLevelLoadHandle then
    if self.DirectLevelWidgetName == WidgetName and self.DirectLevelWaiters then
      self.DirectLevelWaiters[#self.DirectLevelWaiters + 1] = Callback
      return
    end
    self.DirectLevelLoadHandle:ReleaseAll()
    self.DirectLevelLoadHandle = nil
    self.DirectLevelWidgetName = nil
    local Waiters = self.DirectLevelWaiters or {}
    self.DirectLevelWaiters = nil
    for _, Waiter in ipairs(Waiters) do
      Waiter(false)
    end
  end
  local WidgetInfo
  for _, Info in ipairs(self.ParentSubModule.SubModuleConfig.LazyWidgetPanelList or {}) do
    if Info.WidgetName == WidgetName then
      WidgetInfo = Info
      break
    end
  end
  if not WidgetInfo then
    Callback(false)
    return
  end
  local Handle = _SP.UIManager:RequestUILoadHandle({WidgetInfo}, self.ParentSubModule, WidgetName)
  if not Handle then
    Callback(false)
    return
  end
  self.DirectLevelLoadHandle = Handle
  self.DirectLevelWidgetName = WidgetName
  self.DirectLevelWaiters = {Callback}
  Handle:BindWidgetCreatedEvent(self, function(_, ControllerIDList)
    if self.DirectLevelLoadHandle ~= Handle then
      return
    end
    local bReady = ControllerIDList and next(ControllerIDList) ~= nil
    if not bReady then
      _SP.Logger.LogWarn("ActivityLevelUI direct widget create failed Widget:%s ActivityID:%s", WidgetName, tostring(ActivityID))
      Handle:ReleaseAll()
      self.DirectLevelLoadHandle = nil
      self.DirectLevelWidgetName = nil
    end
    local Waiters = self.DirectLevelWaiters or {}
    self.DirectLevelWaiters = nil
    for _, Waiter in ipairs(Waiters) do
      Waiter(bReady)
    end
  end)
  Handle:LoadWidget()
  Handle:CreateWidget()
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnSystemFunctionDeActive(Params)
  self.ActivityID = 0
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.ViewModel and self.WidgetName then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
  if self.DirectLevelLoadHandle then
    self.DirectLevelLoadHandle:ReleaseAll()
    self.DirectLevelLoadHandle = nil
    self.DirectLevelWidgetName = nil
  end
  self.DirectLevelWaiters = nil
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:SetActivityID(ActivityID, PreparedActivityData)
  local LastActivityID = self.ActivityID or 0
  self.ActivityID = ActivityID or 0
  if LastActivityID ~= self.ActivityID and self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.ActivityTaskSystem then
    self.ActivityTaskSystem:SetActivityID(self.ActivityID)
    if not PreparedActivityData and LastActivityID ~= self.ActivityID and self.ActivityID > 0 then
      self.ActivityTaskSystem:RequestActivityTaskData(self.ActivityID)
    end
  end
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetActivityID()
  return self.ActivityID
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:UpdateActivityTaskData()
  local ActivityInfo = self.ActivityTaskSystem:GetCurrentActivityData()
  self.ActivityData = ActivityInfo.ActivityData
  self.TaskData = {}
  self.TaskLenght = 0
  for TaskID, TaskData in pairs(ActivityInfo.TaskData or {}) do
    self.TaskData[#self.TaskData + 1] = TaskData
  end
  table.sort(self.TaskData, function(a, b)
    if a.TaskID ~= b.TaskID then
      return a.TaskID < b.TaskID
    end
    return false
  end)
  self.TaskLenght = #self.TaskData
  if self.RedDotUIModule and self.ActivityID and self.ActivityID > 0 then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    for _, TaskData in ipairs(self.TaskData) do
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
          DynamicId = self.ActivityID
        },
        {
          RedDotConfigType = RedDotClientConfigType.ActivityTask_Reward_Claimable,
          DynamicId = TaskData.TaskID
        }
      })
      local bActive = self.ActivityTaskSystem:IsTaskFinished(TaskData.TaskID, self.ActivityID) and not self.ActivityTaskSystem:IsTaskClaimed(TaskData.TaskID, self.ActivityID)
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.ActivityTask_Reward_Claimable, TaskData.TaskID, bActive, "ActivityLevel_UpdateData")
    end
  end
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetTaskLenght()
  return self.TaskLenght
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetActivityEndTime()
  if not self.ActivityData then
    return 0
  end
  return self.ActivityData.EndTime
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetActivityTitle()
  if not self.ActivityData then
    return 0
  end
  return self.ActivityData.Name or 0
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetActivityDesc()
  if not self.ActivityData then
    return 0
  end
  return self.ActivityData.Desc or 0
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetTaskDataByIndex(index)
  if not self.TaskData then
    return nil
  end
  return self.TaskData[index]
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetTrackActivityInfo()
  local Info = {
    activity_type = 0,
    bValid = false,
    FeatureKey = nil
  }
  if not self.ActivityID or self.ActivityID <= 0 then
    return Info
  end
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if not ActivitySubModule then
    return Info
  end
  local ActivityCenter = ActivitySubModule:GetSubModuleSystem("Activity_Center")
  if not ActivityCenter then
    return Info
  end
  local ActivityData = ActivityCenter:GetActivityDataRef(self.ActivityID)
  if not ActivityData then
    return Info
  end
  Info.activity_type = ActivityData.ActivityType or 0
  Info.bValid = ActivityData.bValid == true
  Info.FeatureKey = ActivityData.FeatureKey
  return Info
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:HasTrackRedDot()
  if not self.TaskData then
    return false
  end
  for _, TaskData in ipairs(self.TaskData) do
    if self.ActivityTaskSystem and self.ActivityTaskSystem:IsTaskFinished(TaskData.TaskID, self.ActivityID) and not self.ActivityTaskSystem:IsTaskClaimed(TaskData.TaskID, self.ActivityID) then
      return true
    end
  end
  return false
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:GetRealtimeRedDotFlag()
  local SMC = self.ParentSubModule.SubModuleConfig
  if not self.RedDotUIModule then
    return SMC.TrackBoolFlag[false]
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local bActive = self.RedDotUIModule:IsRedDotActive(RedDotClientConfigType.ActivityCenter_Tab_Normal_Client, self.ActivityID)
  return SMC.TrackBoolFlag[true == bActive]
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:ReportTrackTaskClick(TaskData)
  local SMC = self.ParentSubModule.SubModuleConfig
  local Info = self:GetTrackActivityInfo()
  local status = SMC.TrackStatus.Locked
  local task_id = 0
  if TaskData then
    task_id = TaskData.TaskID or 0
    if self.ActivityTaskSystem:IsTaskClaimed(TaskData.TaskID, self.ActivityID) then
      status = SMC.TrackStatus.Claimed
    elseif self.ActivityTaskSystem:IsTaskFinished(TaskData.TaskID, self.ActivityID) then
      status = SMC.TrackStatus.CanClaim
    else
      status = SMC.TrackStatus.Locked
    end
  end
  self:TrackDataReport_Activity_ActivityClickLevel({
    button_name = SMC.TrackButtonName.Task,
    activity_id = self.ActivityID,
    activity_type = Info.activity_type,
    status = status,
    task_id = task_id,
    red_dot = SMC.TrackBoolFlag[self:HasTrackRedDot()],
    active_user_level = _SP.NetWork:GetPlayerTeamLevel()
  })
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:ReportTrackRewardPreviewClick(TaskData)
  local SMC = self.ParentSubModule.SubModuleConfig
  local Info = self:GetTrackActivityInfo()
  self:TrackDataReport_Activity_ActivityClickLevel({
    button_name = SMC.TrackButtonName.RewardPreview,
    activity_id = self.ActivityID,
    activity_type = Info.activity_type,
    task_id = TaskData and TaskData.TaskID or 0,
    active_user_level = _SP.NetWork:GetPlayerTeamLevel()
  })
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnCurrencyListRuleBtnClicked(FeatureKey)
  if _SP.SPUtil.IsNullOrEmpty(FeatureKey) then
    return
  end
  local Info = self:GetTrackActivityInfo()
  if not Info.FeatureKey or Info.FeatureKey ~= FeatureKey then
    return
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  self:TrackDataReport_Activity_ActivityClickLevel({
    button_name = SMC.TrackButtonName.Rule,
    activity_id = self.ActivityID,
    activity_type = Info.activity_type,
    red_dot = self:GetRealtimeRedDotFlag(),
    active_user_level = _SP.NetWork:GetPlayerTeamLevel()
  })
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:TrackDataReport_Activity_ActivityClickLevel(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local SMC = self.ParentSubModule.SubModuleConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID(SMC.TrackActionName))
  event_data.activity_id = tostring(Params.activity_id or "")
  event_data.activity_type = tostring(Params.activity_type or "")
  event_data.button_name = tostring(Params.button_name or "")
  event_data.status = tostring(Params.status or "")
  event_data.task_id = tostring(Params.task_id or "")
  event_data.red_dot = tostring(Params.red_dot or "")
  event_data.active_user_level = tostring(Params.active_user_level or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Click_Level, event_data)
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnActivityTaskDataUpdate(ActivityID, bSucc)
  if not self.ActivityTaskSystem or self.ActivityID ~= ActivityID or not bSucc then
    return
  end
  if not self.ActivityMainUISystem or self.ActivityMainUISystem.SelectActivityID ~= self.ActivityID then
    return
  end
  self:UpdateActivityTaskData()
  self.OnActivityLevelDataUpdateUIDelegate:Broadcast()
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:OnActivityTaskReward(ActivityID, bSucc)
  if not self.ActivityTaskSystem or self.ActivityID ~= ActivityID or not bSucc then
    return
  end
  if not self.ActivityMainUISystem or self.ActivityMainUISystem.SelectActivityID ~= self.ActivityID then
    return
  end
  self:UpdateActivityTaskData()
  self.OnClaimSignInActivityRewardUIDelegate:Broadcast()
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:RegisterActivityLevelDataUpdateUIDelegate(LuaObject, Callback, ...)
  return self.OnActivityLevelDataUpdateUIDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:UnRegisterActivityLevelDataUpdateUIDelegate(BindID)
  self.OnActivityLevelDataUpdateUIDelegate:UnRegister(BindID)
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:RegisterClaimActivityLevelRewardUIDelegate(LuaObject, Callback, ...)
  return self.OnClaimSignInActivityRewardUIDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:UnRegisterClaimActivityLevelRewardUIDelegate(BindID)
  self.OnClaimSignInActivityRewardUIDelegate:UnRegister(BindID)
end

function s_CSM_ALUI_ActivityLevelUIDataSystem:RequestActivityTaskReward(TaskID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  self.ActivityTaskSystem:RequestActivityTaskReward(TaskID)
end

return s_CSM_ALUI_ActivityLevelUIDataSystem
