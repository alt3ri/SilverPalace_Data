local It_CSM_PUI_AUI_UnlockTipsRed = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_AUI_UnlockTipsRed:OnConstruct_Extend()
  self.ActivitySubModule = self:GetOtherSubModule("Activity")
  self.BtnOnClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Button_Circle.Btn_ClickArea.OnClicked, self, self.OnDetailBtnClicked)
end

function It_CSM_PUI_AUI_UnlockTipsRed:OnDestruct_Extend()
  if self.BtnOnClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnOnClickedHandle)
    self.BtnOnClickedHandle = nil
  end
end

function It_CSM_PUI_AUI_UnlockTipsRed:OnDetailBtnClicked()
  _SP.Logger.Log("It_CSM_PUI_AUI_UnlockTipsRed:OnDetailBtnClicked")
  local CommonActivityUI = self:GetOtherSubModule("CommonActivityUI")
  if nil == CommonActivityUI then
    _SP.Logger.LogWarn("It_CSM_PUI_AUI_UnlockTipsRed:OnDetailBtnClicked CommonActivityUI \230\156\170\230\179\168\229\134\140")
    return
  end
  CommonActivityUI:ShowActivityPopUp(self.ActivityID)
end

function It_CSM_PUI_AUI_UnlockTipsRed:RefreshUnlockTips()
  self.WidgetBP.Switch_BG:SetActiveWidgetIndex(1)
  local TaskUnlockState = self:CheckUnlockState()
  local ValidStates = {
    [1] = false,
    [2] = false,
    [3] = true,
    [4] = true
  }
  local bShowRed = ValidStates[TaskUnlockState]
  if bShowRed then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local Content = ""
    local TaskContent = ""
    if 4 == TaskUnlockState then
      Content = _SP.MultiLanguageManager:GetLanguageTransData(1030000310)
      TaskContent = self:GetTaskContentByID(self.ActivityData.PreUnlockTaskID)
      Content = string.gsub(Content, "{0}", TaskContent)
    else
      local TeamLevel, _ = _SP.NetWork:GetPlayerTeamLevel()
      local bLockLevelFinished = TeamLevel >= self.ActivityData.UnlockLevel
      local bAllTaskFinish = self.ActivitySubModule:IsActivityTasksFinished(self.ActivityData.ActivityID)
      local UnFinishTask = self:GetUnFinishTaskID()
      local SplitString = _SP.MultiLanguageManager:GetLanguageTransData(1030000308)
      for k, v in pairs(UnFinishTask) do
        if 1 ~= k then
          TaskContent = TaskContent .. SplitString
        end
        TaskContent = TaskContent .. self:GetTaskContentByID(v)
      end
      if bAllTaskFinish and not bLockLevelFinished then
        Content = _SP.MultiLanguageManager:GetLanguageTransData(1030000305)
        Content = string.gsub(Content, "{0}", self.ActivityData.UnlockLevel)
      elseif not bAllTaskFinish and bLockLevelFinished then
        Content = _SP.MultiLanguageManager:GetLanguageTransData(1030000306)
        Content = string.gsub(Content, "{0}", TaskContent)
      else
        Content = _SP.MultiLanguageManager:GetLanguageTransData(1030000307)
        Content = string.gsub(Content, "{0}", self.ActivityData.UnlockLevel)
        Content = string.gsub(Content, "{1}", TaskContent)
      end
    end
    self.WidgetBP.RHSPtxt_Content:SetText(Content)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_PUI_AUI_UnlockTipsRed:CheckUnlockState()
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if nil == ActivitySubModule then
    return nil
  end
  local bFinished = ActivitySubModule:IsActivityFinished(self.ActivityID)
  local bUnlocked = ActivitySubModule:IsActivityUnlocked(self.ActivityID)
  local bCanUnlock = ActivitySubModule:CanUnlockActivity(self.ActivityID)
  local bCanPreUnlock = ActivitySubModule:CanPreUnlockActivity(self.ActivityID)
  local bIsPreUnlockTaskFinished = ActivitySubModule:IsActivityPreUnlockTaskFinished(self.ActivityID)
  if bFinished or bUnlocked then
    return 1
  end
  if bCanUnlock then
    return 2
  end
  if not bCanPreUnlock then
    return 3
  end
  return bIsPreUnlockTaskFinished and 2 or 4
end

function It_CSM_PUI_AUI_UnlockTipsRed:GetTaskContentByID(TaskID)
  local TaskContent = ""
  local TaskInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if nil == TaskInfo then
    _SP.Logger.LogCfgError("C_TaskTaskUITable", TaskID, nil, "It_CSM_PUI_AUI_UnlockTipsRed: Can not find TaskID:%d in C_TaskTaskUITable please check", TaskID)
    TaskContent = string.format("<Can not find TaskID:%d please check>", TaskID)
    return TaskContent
  end
  local TaskTypeString = ""
  local TaskTitleString = ""
  local TaskNameString = _SP.MultiLanguageManager:GetLanguageTransData(TaskInfo.task_name)
  local bTypeOne = 1 == TaskInfo.task_type
  local ContentTemplateIndex = bTypeOne and 1030000315 or 1030000316
  TaskContent = _SP.MultiLanguageManager:GetLanguageTransData(ContentTemplateIndex)
  local TaskTypeInfo
  if nil ~= TaskInfo.task_type then
    TaskTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable, TaskInfo.task_type)
  end
  local TaskSetInfo
  if nil ~= TaskInfo.task_setid then
    TaskSetInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskSetUITable, TaskInfo.task_setid)
  end
  if nil ~= TaskTypeInfo then
    TaskTypeString = _SP.MultiLanguageManager:GetLanguageTransData(TaskTypeInfo.task_type_name)
  end
  if nil ~= TaskSetInfo then
    TaskTitleString = _SP.MultiLanguageManager:GetLanguageTransData(TaskSetInfo.task_set_title)
  end
  TaskContent = string.gsub(TaskContent, "{0}", TaskTypeString)
  if bTypeOne then
    TaskContent = string.gsub(TaskContent, "{1}", TaskTitleString)
    TaskContent = string.gsub(TaskContent, "{2}", TaskNameString)
  else
    TaskContent = string.gsub(TaskContent, "{1}", TaskNameString)
  end
  return TaskContent
end

function It_CSM_PUI_AUI_UnlockTipsRed:SetUnlockTaskInfo()
  self.UnlockTaskInfo = {}
  self.UnFinishTaskID = {}
  local UnlockDetails = self.ActivitySubModule:GetActivityTaskStateDetails(self.ActivityID)
  for k, UnlockDetail in pairs(UnlockDetails) do
    self.UnlockTaskInfo[#self.UnlockTaskInfo + 1] = {
      TaskIndex = UnlockDetail.Index,
      TaskID = UnlockDetail.TaskID,
      bFinished = UnlockDetail.bFinished,
      bIsLevel = false
    }
    if not UnlockDetail.bFinished then
      self.UnFinishTaskID[#self.UnFinishTaskID + 1] = UnlockDetail.TaskID
    end
  end
  local Level, _ = _SP.NetWork:GetPlayerTeamLevel()
  self.UnlockTaskInfo[#self.UnlockTaskInfo + 1] = {
    TaskIndex = #self.UnlockTaskInfo + 1,
    TaskID = self.ActivityData.UnlockLevel,
    bFinished = Level >= self.ActivityData.UnlockLevel and true or false,
    bIsLevel = true
  }
  table.sort(self.UnlockTaskInfo, function(left, right)
    if left.bFinished == left.bFinished then
      return left.TaskIndex < left.TaskIndex
    end
    return not left.bFinished and not right.bFinished
  end)
end

function It_CSM_PUI_AUI_UnlockTipsRed:GetUnFinishTaskID()
  return self.UnFinishTaskID
end

function It_CSM_PUI_AUI_UnlockTipsRed:GetUnlockTaskInfo()
  return self.UnlockTaskInfo
end

function It_CSM_PUI_AUI_UnlockTipsRed:SetUnlockTipsData(ActivityID, bShowDetailBtn)
  self.ActivityID = ActivityID
  self.ActivityData = self.ActivitySubModule:GetActivityData(self.ActivityID)
  self:SetUnlockTaskInfo()
  self:RefreshUnlockTips()
  self.WidgetBP.Switch_Btn:SetVisibility(bShowDetailBtn and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return It_CSM_PUI_AUI_UnlockTipsRed
