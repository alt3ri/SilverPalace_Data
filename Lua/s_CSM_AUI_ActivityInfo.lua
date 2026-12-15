local s_CSM_AUI_ActivityInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AUI_ActivityInfo:OnConstruct(waitingList)
end

function s_CSM_AUI_ActivityInfo:OnInitialize(waitingList)
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self.ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
  self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CommonActivityUI,
    AudioID = 0
  })
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_TaskSetUITable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable, nil, nil)
  self.CurActivityData = {}
  self.UnlockTaskInfo = {}
  self.UnFinishTaskID = {}
  self.Delegate_UpdateInfo = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_AUI_ActivityInfo:OnInitializeNetworkData(waitingList)
end

function s_CSM_AUI_ActivityInfo:OnActive()
end

function s_CSM_AUI_ActivityInfo:OnClear(waitingList)
end

function s_CSM_AUI_ActivityInfo:OnUnInitialize()
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self.ActivityMainUISystem = nil
end

function s_CSM_AUI_ActivityInfo:OnSystemFunctionActive(Params)
  local SwitcherParams = Params.SwitcherParams
  if not SwitcherParams then
    return
  end
  if not self:SetActivityID(SwitcherParams.ActivityID) then
    return
  end
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if nil ~= ActivitySubModule then
    self.CurActivityData = ActivitySubModule:GetActivityData(self.ActivityID)
    self:OpenLayoutWhenReady()
  end
end

function s_CSM_AUI_ActivityInfo:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self.ParentSubModule)
  end
  if self.ViewModel then
    self.ViewModel:CloseWidget("UMG_Activity_Common_Layout")
  end
end

function s_CSM_AUI_ActivityInfo:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  local SwitcherParams = Params and Params.SwitcherParams
  local ActivityID = SwitcherParams and SwitcherParams.ActivityID or self.ActivityID
  if not self:SetActivityID(ActivityID) then
    return
  end
  if nil ~= ActivitySubModule then
    ActivitySubModule:OnOtherActivitySubSystemActive(self.ActivityID, self)
    self.CurActivityData = ActivitySubModule:GetActivityData(self.ActivityID)
    self:OpenLayoutWhenReady()
  end
end

function s_CSM_AUI_ActivityInfo:OpenLayoutWhenReady()
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:OpenActivityWidget("CommonActivityUI", "UMG_Activity_Common_Layout", self.ActivityID, self)
  end
end

function s_CSM_AUI_ActivityInfo:SetActivityID(ActivityID)
  if type(ActivityID) ~= "number" or ActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_AUI_ActivityInfo:SetActivityID invalid ActivityID:%s", tostring(ActivityID))
    return false
  end
  if self.ActivityID ~= ActivityID and self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self.ActivityID = ActivityID
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  self.CurActivityData = ActivitySubModule:GetActivityData(self.ActivityID)
  self:SetUnlockTaskInfo()
  self.Delegate_UpdateInfo:ExecuteIfBind()
  return true
end

function s_CSM_AUI_ActivityInfo:GetCurActivityData()
  return self.CurActivityData
end

function s_CSM_AUI_ActivityInfo:GetUnFinishTaskID()
  return self.UnFinishTaskID
end

function s_CSM_AUI_ActivityInfo:CheckUnlockState()
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if nil == ActivitySubModule then
    return nil
  end
  local bUnlocked = ActivitySubModule:IsActivityUnlocked(self.ActivityID)
  local bCanUnlock = ActivitySubModule:CanUnlockActivity(self.ActivityID)
  local bCanPreUnlock = ActivitySubModule:CanPreUnlockActivity(self.ActivityID)
  local bIsPreUnlockTaskFinished = ActivitySubModule:IsActivityPreUnlockTaskFinished(self.ActivityID)
  if bUnlocked then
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

function s_CSM_AUI_ActivityInfo:CanShowRecommendTask()
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  local bRecommendTaskFinished = ActivitySubModule:IsActivityRecommendTaskFinished(self.ActivityID)
  return 0 ~= self.CurActivityData.RecommendTaskID and not bRecommendTaskFinished
end

function s_CSM_AUI_ActivityInfo:GetUnlockTaskInfo()
  return self.UnlockTaskInfo
end

function s_CSM_AUI_ActivityInfo:SetUnlockTaskInfo()
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  self.UnlockTaskInfo = {}
  self.UnFinishTaskID = {}
  local UnlockDetails = ActivitySubModule:GetActivityTaskStateDetails(self.ActivityID)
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
    TaskID = self.CurActivityData.UnlockLevel,
    bFinished = Level >= self.CurActivityData.UnlockLevel and true or false,
    bIsLevel = true
  }
  table.sort(self.UnlockTaskInfo, function(left, right)
    if left.bFinished == left.bFinished then
      return left.TaskIndex < left.TaskIndex
    end
    return not left.bFinished and not right.bFinished
  end)
end

function s_CSM_AUI_ActivityInfo:GetTaskContentByID(TaskID)
  local TaskContent = ""
  local TaskInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if nil == TaskInfo then
    _SP.Logger.LogCfgError("C_TaskTaskUITable", TaskID, nil, "s_CSM_AUI_ActivityInfo: Can not find TaskID:%d in C_TaskTaskUITable please check", TaskID)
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

function s_CSM_AUI_ActivityInfo:ExecuteActivityJump(ActivityID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  self:GetOtherSubModule("Activity"):ExecuteActivityJump(ActivityID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function s_CSM_AUI_ActivityInfo:RequestUnlockActivity(ActivityID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  self:GetOtherSubModule("Activity"):RequestUnlockActivity(ActivityID, false)
end

function s_CSM_AUI_ActivityInfo:OpenRecommendTask(TaskID)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("TaskPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TaskID", TaskID)
end

function s_CSM_AUI_ActivityInfo:PreviewCharacter(Params)
  if self.ActivityMainUISystem and self.ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  return _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", Params, "Preview")
end

return s_CSM_AUI_ActivityInfo
