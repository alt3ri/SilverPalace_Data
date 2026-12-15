local s_CSM_ATUI_ActivityTaskUIDataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ATUI_ActivityTaskUIDataSystem:OnConstruct(waitingList)
  self.ActivityTaskSystem = self:GetOtherSubModule("ActivityTask")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.UpdateHandle = self.ActivityTaskSystem:RegisterActivityTaskDataUpdateDelegate(self, self.UpdateActivityData)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityTaskUI
  })
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and PopupModule.RegisterOnCurrencyListRuleBtnClicked then
    self.BindIDOnCurrencyListRuleBtnClicked = PopupModule:RegisterOnCurrencyListRuleBtnClicked(self, self.OnCurrencyListRuleBtnClicked)
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:OnInitialize(waitingList)
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self.ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:OnUnInitialize()
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self.ActivityMainUISystem = nil
  if self.UpdateHandle then
    self.ActivityTaskSystem:UnRegisterActivityTaskDataUpdateDelegate(self.UpdateHandle)
  end
  if self.BindIDOnCurrencyListRuleBtnClicked then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule and PopupModule.UnRegisterOnCurrencyListRuleBtnClicked then
      PopupModule:UnRegisterOnCurrencyListRuleBtnClicked(self.BindIDOnCurrencyListRuleBtnClicked)
    end
    self.BindIDOnCurrencyListRuleBtnClicked = nil
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:OnSystemFunctionActive(Params)
  local SwitcherParams = Params.SwitcherParams
  local ActivityID
  if SwitcherParams then
    ActivityID = SwitcherParams.ActivityID
    self.WidgetName = SwitcherParams.WidgetName
  end
  if self.ActivityTaskSystem and ActivityID then
    self:SetActivityID(ActivityID, SwitcherParams.PreparedActivityData)
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:OnSystemFunctionDeActive(Params)
  self.ActivityID = 0
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.ViewModel and self.WidgetName then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:SetActivityID(InActivityID, PreparedActivityData)
  if not self.ActivityTaskSystem or not InActivityID then
    return
  end
  if self.ActivityID ~= InActivityID then
    if self.ActivityMainUISystem then
      self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
    end
    self.ActivityID = InActivityID
    self.ActivityTaskSystem:SetActivityID(self.ActivityID)
    if PreparedActivityData then
      self:GetTaskInfo()
      self:UpdateActivityWidget()
      return
    end
    local bSucc = self.ActivityTaskSystem:RequestActivityTaskData(self.ActivityID)
    if not bSucc then
      _SP.Logger.LogWarn("SetActivityID ActivityTaskData request failed! ActivityID:%d", self.ActivityID)
      self:UpdateActivityWidget()
    end
  else
    self:UpdateActivityWidget()
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:UpdateActivityData(ActivityID, bSucc)
  if not self.ActivityTaskSystem or self.ActivityID ~= ActivityID or not bSucc then
    return
  end
  self:GetTaskInfo()
  self:UpdateActivityWidget()
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:UpdateActivityWidget()
  self.ViewModel = self.ViewModel or self.ParentSubModule:GetViewModel()
  if self.WidgetName == nil or nil == self.ActivityData or self.ViewModel == nil then
    return
  end
  local CurrentUMGName = self.ActivityTaskSystem:GetActivityDataByActivityID(self.ActivityID).ActivityData.UMGName
  if nil ~= CurrentUMGName and "" ~= CurrentUMGName and CurrentUMGName ~= self.WidgetName then
    if self.ActivityMainUISystem then
      self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
    end
    self.ViewModel:CloseWidget(self.WidgetName)
    self.WidgetName = CurrentUMGName
  end
  local UmgContent = self.ViewModel:GetWidgetLuaObject(self.WidgetName)
  if UmgContent then
    if UmgContent.bIsShow ~= true then
      self.ViewModel:OpenWidget(self.WidgetName)
    elseif UmgContent.UpdataActivityDate and type(UmgContent.UpdataActivityDate) == "function" then
      UmgContent:UpdataActivityDate()
    end
  elseif self.ActivityMainUISystem then
    self.ActivityMainUISystem:OpenActivityWidget("ActivityTaskUI", self.WidgetName, self.ActivityID, self)
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetActivityID()
  return self.ActivityID or 0
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetActivityTaskNextResetTime()
  local ActivityID = tonumber(self.ActivityID) or 0
  if not self.ActivityTaskSystem or ActivityID <= 0 then
    return nil
  end
  return self.ActivityTaskSystem:GetNextActivityTaskResetTime(ActivityID)
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:IsLastActivityTaskReset()
  local ActivityID = tonumber(self.ActivityID) or 0
  if not self.ActivityTaskSystem or ActivityID <= 0 then
    return false
  end
  return self.ActivityTaskSystem:IsLastActivityTaskReset(ActivityID)
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetOpenedTaskMainActivityID()
  local ActivityID = tonumber(self.ActivityID) or 0
  if self.WidgetName ~= "UMG_Activity_Task_Main" or ActivityID <= 0 or not self.ViewModel then
    return 0
  end
  local WidgetController = self.ViewModel:GetWidgetLuaObject(self.WidgetName)
  if not WidgetController or WidgetController.bIsShow ~= true then
    return 0
  end
  return ActivityID
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetItemDataByID(ItemID)
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if PlayerDetailDataModule then
    local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    if ItemTableReader then
      return ItemTableReader:GetItemInfoById(ItemID)
    end
  end
  return nil
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetTaskLenght()
  return self.TaskLenght
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetTaskInfo()
  self.TaskData = {}
  local ActivityInfo = self.ActivityTaskSystem:GetCurrentActivityData()
  if nil == ActivityInfo then
    return self.TaskData
  end
  if nil == ActivityInfo.ActivityData then
    return self.TaskData
  end
  self.ActivityData = ActivityInfo.ActivityData
  self.TaskLenght = 0
  for TaskID, TaskData in pairs(ActivityInfo.TaskData) do
    self.TaskLenght = self.TaskLenght + 1
    table.insert(self.TaskData, TaskData)
  end
  table.sort(self.TaskData, function(a, b)
    local WeightA = self:GetTaskSortWeight(a)
    local WeightB = self:GetTaskSortWeight(b)
    if WeightA ~= WeightB then
      return WeightA < WeightB
    end
    return a.TaskID < b.TaskID
  end)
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
      local bActive = self.ActivityTaskSystem:IsTaskRewardClaimable(TaskData.TaskID, TaskData.ActivityID)
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.ActivityTask_Reward_Claimable, TaskData.TaskID, bActive, "ActivityTask_GetTaskInfo")
    end
  end
  return self.TaskData
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetTaskSortWeight(TaskItem)
  if self.ActivityTaskSystem:IsTaskFinished(TaskItem.TaskID, TaskItem.ActivityID) then
    if self.ActivityTaskSystem:IsTaskRewardClaimable(TaskItem.TaskID, TaskItem.ActivityID) then
      return 0
    else
      return 2
    end
  else
    return 1
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:RequestActivityTaskReward(InTaskID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  if not self.ActivityTaskSystem then
    return
  end
  self.ActivityTaskSystem:RequestActivityTaskReward(InTaskID)
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetPreviewItemIDByActivityID()
  local Re = self.ActivityTaskSystem:GetPreviewItemIDByActivityID(self.ActivityID)
  return Re
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:BuildActivityTrackBaseData(Params)
  Params = Params or {}
  local ActivityData = self.ActivityData or {}
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID(self.SubModuleConfig.TrackActionName))
  event_data.activity_id = tostring(ActivityData.ActivityID or self.ActivityID or "")
  event_data.activity_type = tostring(ActivityData.ActivityType or "")
  event_data.button_name = tostring(Params.button_name or "")
  return event_data
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetTrackTaskStatus(TaskID)
  local TrackStatus = self.SubModuleConfig.TrackStatus
  if not self.ActivityTaskSystem then
    return TrackStatus.NotFinished
  end
  if not self.ActivityTaskSystem:IsTaskFinished(TaskID, self.ActivityID) then
    return TrackStatus.NotFinished
  elseif self.ActivityTaskSystem:IsTaskRewardClaimable(TaskID, self.ActivityID) then
    return TrackStatus.CanClaim
  else
    return TrackStatus.Claimed
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:GetTrackTaskRedDot(TaskID)
  local bHasRedDot = self.ActivityTaskSystem ~= nil and self.ActivityTaskSystem:IsTaskRewardClaimable(TaskID, self.ActivityID) == true
  return self.SubModuleConfig.TrackBoolFlag[bHasRedDot]
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:OnCurrencyListRuleBtnClicked(FeatureKey)
  if _SP.SPUtil.IsNullOrEmpty(FeatureKey) then
    return
  end
  local ActivityData = self.ActivityData
  if not ActivityData or ActivityData.FeatureKey ~= FeatureKey then
    return
  end
  local RuleButtonName = self.SubModuleConfig.TrackButtonName.Rule
  if self.WidgetName == "UMG_Guided_Content" then
    self:TrackDataReport_Activity_ActivityClickGuide({button_name = RuleButtonName})
  else
    self:TrackDataReport_Activity_ActivityClickTask({button_name = RuleButtonName})
  end
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:TrackDataReport_Activity_ActivityClickGuide(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local TrackButtonName = self.SubModuleConfig.TrackButtonName
  local event_data = self:BuildActivityTrackBaseData(Params)
  if tostring(Params.button_name) == TrackButtonName.RewardPreview and Params.task_id ~= nil then
    event_data.task_id = tostring(Params.task_id)
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Click_Guide, event_data)
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:TrackDataReport_Activity_ActivityClickTask(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local TrackButtonName = self.SubModuleConfig.TrackButtonName
  local event_data = self:BuildActivityTrackBaseData(Params)
  local btn = tostring(Params.button_name)
  if btn == TrackButtonName.Task and Params.status ~= nil then
    event_data.status = tostring(Params.status)
  end
  if (btn == TrackButtonName.Task or btn == TrackButtonName.RewardPreview) and nil ~= Params.task_id then
    event_data.task_id = tostring(Params.task_id)
  end
  event_data.red_dot = tostring(Params.red_dot or self.SubModuleConfig.TrackBoolFlag[false])
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Click_Task, event_data)
end

function s_CSM_ATUI_ActivityTaskUIDataSystem:PreviewCharacter(CharacterID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  return _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {CharacterID = CharacterID}, "Preview")
end

return s_CSM_ATUI_ActivityTaskUIDataSystem
