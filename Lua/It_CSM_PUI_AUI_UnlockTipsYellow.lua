local It_CSM_PUI_AUI_UnlockTipsYellow = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_AUI_UnlockTipsYellow:OnConstruct_Extend()
  self.ActivitySubModule = self:GetOtherSubModule("Activity")
  self.BtnOnClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Button_Circle.Btn_ClickArea.OnClicked, self, self.OnDetailBtnClicked)
end

function It_CSM_PUI_AUI_UnlockTipsYellow:OnDestruct_Extend()
  if self.BtnOnClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnOnClickedHandle)
    self.BtnOnClickedHandle = nil
  end
end

function It_CSM_PUI_AUI_UnlockTipsYellow:OnDetailBtnClicked()
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1030000246)
  args.confirmCallBack = self.OnConfirmClick
  args.cancelCallBack = self.OnClickCancel
  args.luaObject = self
  if nil ~= Popup then
    Popup:OnOpenDialog(args)
  end
end

function It_CSM_PUI_AUI_UnlockTipsYellow:OnClickCancel()
end

function It_CSM_PUI_AUI_UnlockTipsYellow:OnConfirmClick()
  if self.ActivityData == nil or 0 == self.ActivityData.RecommendTaskID then
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("TaskPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TaskID", self.ActivityData.RecommendTaskID)
end

function It_CSM_PUI_AUI_UnlockTipsYellow:RefreshUnlockTips()
  self.WidgetBP.Switch_BG:SetActiveWidgetIndex(0)
  local bShowYellow = self:CanShowRecommendTask()
  if bShowYellow then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local TaskContent = self:GetTaskContentByID(self.ActivityData.RecommendTaskID)
    local Content = _SP.MultiLanguageManager:GetLanguageTransData(1030000309)
    Content = string.gsub(Content, "{0}", TaskContent)
    self.WidgetBP.RHSPtxt_Content:SetText(Content)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_PUI_AUI_UnlockTipsYellow:CanShowRecommendTask()
  local bRecommendTaskFinished = self.ActivitySubModule:IsActivityRecommendTaskFinished(self.ActivityID)
  return 0 ~= self.ActivityData.RecommendTaskID and not bRecommendTaskFinished
end

function It_CSM_PUI_AUI_UnlockTipsYellow:GetTaskContentByID(TaskID)
  local TaskContent = ""
  local TaskInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if nil == TaskInfo then
    _SP.Logger.LogCfgError("C_TaskTaskUITable", TaskID, nil, "It_CSM_PUI_AUI_UnlockTipsYellow: Can not find TaskID:%d in C_TaskTaskUITable please check", TaskID)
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

function It_CSM_PUI_AUI_UnlockTipsYellow:SetUnlockTaskInfo()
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

function It_CSM_PUI_AUI_UnlockTipsYellow:GetUnFinishTaskID()
  return self.UnFinishTaskID
end

function It_CSM_PUI_AUI_UnlockTipsYellow:GetUnlockTaskInfo()
  return self.UnlockTaskInfo
end

function It_CSM_PUI_AUI_UnlockTipsYellow:SetUnlockTipsData(ActivityID, bShowDetailBtn)
  self.ActivityID = ActivityID
  self.ActivityData = self.ActivitySubModule:GetActivityData(self.ActivityID)
  self:SetUnlockTaskInfo()
  self:RefreshUnlockTips()
  self.WidgetBP.Switch_Btn:SetVisibility(bShowDetailBtn and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return It_CSM_PUI_AUI_UnlockTipsYellow
