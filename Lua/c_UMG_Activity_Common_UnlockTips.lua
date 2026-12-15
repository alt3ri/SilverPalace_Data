local c_UMG_Activity_Common_UnlockTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local UnlockTipsMode = {
  None = 0,
  Red = 1,
  Yellow = 2,
  Task = 3
}
local LockedStateMap = {
  [3] = true,
  [4] = true
}

function c_UMG_Activity_Common_UnlockTips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switch_BG_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RHSPtxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ActivitySubModule = self:GetOtherSubModule("Activity")
  if self.ActivitySubModule == nil then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips:OnInitialize Activity not registered")
  end
  self.UnlockTipsMode = UnlockTipsMode.None
  self.TaskUnlockTaskID = nil
  self.TaskUnlockTaskDesc = nil
  self.bShowActivityDetailBtn = false
  if self.bIsDynamicController then
    self.BtnOnClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Button_Circle.Btn_ClickArea.OnClicked, self, self.OnDetailBtnClicked)
  end
end

function c_UMG_Activity_Common_UnlockTips:OnUnInitialize()
  if self.BtnOnClickedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnOnClickedHandle)
    self.BtnOnClickedHandle = nil
  end
  self.ActivitySubModule = nil
  self.ActivityData = nil
  self.ActivityID = nil
  self.TaskUnlockTaskID = nil
  self.TaskUnlockTaskDesc = nil
  self.bShowActivityDetailBtn = false
  self.UnlockTipsMode = UnlockTipsMode.None
end

function c_UMG_Activity_Common_UnlockTips:OnShow()
end

function c_UMG_Activity_Common_UnlockTips:OnHidden()
  self.ActivityData = nil
  self.ActivityID = nil
  self.TaskUnlockTaskID = nil
  self.TaskUnlockTaskDesc = nil
  self.bShowActivityDetailBtn = false
  self.UnlockTipsMode = UnlockTipsMode.None
  self:_ClearUnlockTipsDisplay()
end

function c_UMG_Activity_Common_UnlockTips:OnDetailBtnClicked()
  if self.UnlockTipsMode == UnlockTipsMode.Yellow then
    self:OpenRecommendTaskDialog()
    return
  end
  if self.UnlockTipsMode ~= UnlockTipsMode.Red then
    return
  end
  local CommonActivityUI = self:GetOtherSubModule("CommonActivityUI")
  if nil == CommonActivityUI then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips:OnDetailBtnClicked CommonActivityUI not registered")
    return
  end
  if nil == self.ActivityID then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips:OnDetailBtnClicked ActivityID is nil")
    return
  end
  CommonActivityUI:ShowActivityPopUp(self.ActivityID)
end

function c_UMG_Activity_Common_UnlockTips:OpenRecommendTaskDialog()
  local LocIDs = self:GetLocIDs()
  if nil == LocIDs then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  local PopupSystem = PopupModule and PopupModule:GetSubModuleSystem("PopupSystem") or nil
  if nil == PopupSystem then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips:OpenRecommendTaskDialog PopupSystem not registered")
    return
  end
  local Args = {
    title = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.RecommendTaskDialogTitle),
    content = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.RecommendTaskDialogContent),
    confirmCallBack = self.OnRecommendTaskConfirm,
    cancelCallBack = self.OnRecommendTaskCancel,
    luaObject = self
  }
  PopupSystem:OnOpenDialog(Args)
end

function c_UMG_Activity_Common_UnlockTips:OnRecommendTaskCancel()
end

function c_UMG_Activity_Common_UnlockTips:OnRecommendTaskConfirm()
  if self.ActivityData == nil or 0 == self.ActivityData.RecommendTaskID then
    return
  end
  self:GetOtherSubModule("CommonActivityUI"):GetSubModuleSystem("ActivityInfo"):OpenRecommendTask(self.ActivityData.RecommendTaskID)
end

function c_UMG_Activity_Common_UnlockTips:GetLocIDs()
  local CommonActivityUI = self:GetOtherSubModule("CommonActivityUI")
  local Config = CommonActivityUI and CommonActivityUI.SubModuleConfig or nil
  if nil == Config or nil == Config.LocIDs then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips:GetLocIDs CommonActivityUI config not found")
    return nil
  end
  return Config.LocIDs
end

function c_UMG_Activity_Common_UnlockTips:BuildUnlockTipsContent(UnlockTaskInfo, LocIDs)
  local LevelContent
  local TaskContents = {}
  local FeatureContent
  for _, TaskInfo in ipairs(UnlockTaskInfo or {}) do
    if not TaskInfo.bFinished then
      if TaskInfo.bIsFeature then
        local FeatureName = self:GetFeatureNameByID(TaskInfo.TaskID)
        FeatureContent = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockFeature)
        FeatureContent = _SP.LocalizeUtil.FormatText(FeatureContent, FeatureName)
      elseif TaskInfo.bIsLevel then
        LevelContent = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockLevel)
        LevelContent = _SP.LocalizeUtil.FormatText(LevelContent, TaskInfo.TaskID)
      else
        TaskContents[#TaskContents + 1] = self:GetTaskContentByID(TaskInfo.TaskID, LocIDs)
      end
    end
  end
  local Conditions = {}
  if LevelContent then
    Conditions[#Conditions + 1] = LevelContent
  end
  if #TaskContents > 0 then
    local Separator = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockTaskSeparator)
    local TaskContent = table.concat(TaskContents, Separator)
    local TaskCondition = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockTask)
    Conditions[#Conditions + 1] = _SP.LocalizeUtil.FormatText(TaskCondition, TaskContent)
  end
  if FeatureContent then
    Conditions[#Conditions + 1] = FeatureContent
  end
  local CombinedContent = Conditions[1] or ""
  if 2 == #Conditions then
    local Template = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockTwoConditions)
    CombinedContent = _SP.LocalizeUtil.FormatText(Template, Conditions[1], Conditions[2])
  elseif 3 == #Conditions then
    local Template = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockThreeConditions)
    CombinedContent = _SP.LocalizeUtil.FormatText(Template, Conditions[1], Conditions[2], Conditions[3])
  elseif 0 == #Conditions then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips:BuildUnlockTipsContent no unfinished condition for locked ActivityID:%s", tostring(self.ActivityID))
  end
  local Content = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockAfter)
  return _SP.LocalizeUtil.FormatText(Content, CombinedContent)
end

function c_UMG_Activity_Common_UnlockTips:GetFeatureNameByID(FeatureID)
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
  if nil == FeatureInfo then
    _SP.Logger.LogCfgError("P_UnlockFeatureTable", FeatureID, nil, "c_UMG_Activity_Common_UnlockTips:GetFeatureNameByID FeatureID:%d not exist", FeatureID)
    return tostring(FeatureID)
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(FeatureInfo.FeatureName)
end

function c_UMG_Activity_Common_UnlockTips:GetTaskContentByID(TaskID, LocIDs)
  local TaskInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if nil == TaskInfo then
    _SP.Logger.LogCfgError("C_TaskTaskUITable", TaskID, nil, "c_UMG_Activity_Common_UnlockTips:GetTaskContentByID TaskID:%d not exist", TaskID)
    return tostring(TaskID)
  end
  local TaskTypeString = ""
  local TaskTitleString = ""
  local TaskNameString = _SP.MultiLanguageManager:GetLanguageTransData(TaskInfo.task_name)
  local bTypeOne = 1 == TaskInfo.task_type
  local ContentTemplateID = bTypeOne and LocIDs.TaskTypeOne or LocIDs.TaskTypeOther
  local TaskContent = _SP.MultiLanguageManager:GetLanguageTransData(ContentTemplateID)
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
  if bTypeOne then
    TaskContent = _SP.LocalizeUtil.FormatText(TaskContent, TaskTypeString, TaskTitleString, TaskNameString)
  else
    TaskContent = _SP.LocalizeUtil.FormatText(TaskContent, TaskTypeString, TaskNameString)
  end
  return TaskContent
end

function c_UMG_Activity_Common_UnlockTips:RefreshRedUnlockTips(TaskUnlockState, LocIDs)
  self.WidgetBP.Switch_BG:SetActiveWidgetIndex(1)
  local Content
  if 4 == TaskUnlockState then
    Content = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockPreTask)
    local TaskContent = self:GetTaskContentByID(self.ActivityData.PreUnlockTaskID, LocIDs)
    Content = _SP.LocalizeUtil.FormatText(Content, TaskContent)
  else
    local UnlockTaskInfo = self.ActivitySubModule:GetActivityUnlockTaskInfo(self.ActivityID)
    Content = self:BuildUnlockTipsContent(UnlockTaskInfo, LocIDs)
  end
  self.WidgetBP.RHSPtxt_Content:SetText(Content)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Activity_Common_UnlockTips:RefreshYellowUnlockTips(LocIDs)
  self.WidgetBP.Switch_BG:SetActiveWidgetIndex(0)
  local TaskContent = self:GetTaskContentByID(self.ActivityData.RecommendTaskID, LocIDs)
  local Content = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.RecommendTask)
  Content = _SP.LocalizeUtil.FormatText(Content, TaskContent)
  self.WidgetBP.RHSPtxt_Content:SetText(Content)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Activity_Common_UnlockTips:RefreshUnlockTips()
  local TaskUnlockState = self:CheckUnlockState()
  local LocIDs = self:GetLocIDs()
  if nil == LocIDs then
    self.UnlockTipsMode = UnlockTipsMode.None
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if LockedStateMap[TaskUnlockState] then
    self.UnlockTipsMode = UnlockTipsMode.Red
    self:RefreshRedUnlockTips(TaskUnlockState, LocIDs)
    return
  end
  if self:CanShowRecommendTask() then
    self.UnlockTipsMode = UnlockTipsMode.Yellow
    self:RefreshYellowUnlockTips(LocIDs)
    return
  end
  self.UnlockTipsMode = UnlockTipsMode.None
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Activity_Common_UnlockTips:CanShowRecommendTask()
  if self.ActivitySubModule == nil or nil == self.ActivityData or nil == self.ActivityID then
    return false
  end
  if nil == self.ActivityData.RecommendTaskID or 0 == self.ActivityData.RecommendTaskID then
    return false
  end
  return not self.ActivitySubModule:IsActivityRecommendTaskFinished(self.ActivityID)
end

function c_UMG_Activity_Common_UnlockTips:CheckUnlockState()
  if self.ActivitySubModule == nil or nil == self.ActivityID then
    return nil
  end
  local bFinished = self.ActivitySubModule:IsActivityFinished(self.ActivityID)
  local bUnlocked = self.ActivitySubModule:IsActivityUnlocked(self.ActivityID)
  local bCanUnlock = self.ActivitySubModule:CanUnlockActivity(self.ActivityID)
  local bCanPreUnlock = self.ActivitySubModule:CanPreUnlockActivity(self.ActivityID)
  local bIsPreUnlockTaskFinished = self.ActivitySubModule:IsActivityPreUnlockTaskFinished(self.ActivityID)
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

function c_UMG_Activity_Common_UnlockTips:_ClearUnlockTipsDisplay()
  self.UnlockTipsMode = UnlockTipsMode.None
  if self.WidgetBP == nil then
    return
  end
  self.WidgetBP.Switch_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.RHSPtxt_Content:SetText("")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Activity_Common_UnlockTips:_RefreshTaskUnlockTips()
  local TaskID = self.TaskUnlockTaskID
  if nil == TaskID or 0 == TaskID then
    self:_ClearUnlockTipsDisplay()
    return
  end
  local LocIDs = self:GetLocIDs()
  if nil == LocIDs then
    self:_ClearUnlockTipsDisplay()
    return
  end
  local Content
  if nil ~= self.TaskUnlockTaskDesc and 0 ~= self.TaskUnlockTaskDesc then
    Content = _SP.MultiLanguageManager:GetLanguageTransData(self.TaskUnlockTaskDesc)
  end
  if nil == Content then
    local TaskContent = self:GetTaskContentByID(TaskID, LocIDs)
    local UnlockTaskTemplate = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockTask)
    local UnlockTaskContent = _SP.LocalizeUtil.FormatText(UnlockTaskTemplate, TaskContent)
    Content = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.UnlockAfter)
    Content = _SP.LocalizeUtil.FormatText(Content, UnlockTaskContent)
  end
  self.UnlockTipsMode = UnlockTipsMode.Task
  self.WidgetBP.Switch_BG:SetActiveWidgetIndex(1)
  self.WidgetBP.Switch_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.RHSPtxt_Content:SetText(Content)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Activity_Common_UnlockTips:_RefreshUnlockTipsDisplay()
  if self.WidgetBP == nil then
    return
  end
  self.UnlockTipsMode = UnlockTipsMode.None
  self.WidgetBP.Switch_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  if nil ~= self.ActivitySubModule and nil ~= self.ActivityData and nil ~= self.ActivityID then
    self.WidgetBP.Switch_Btn:SetVisibility(self.bShowActivityDetailBtn and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:RefreshUnlockTips()
    if self.UnlockTipsMode == UnlockTipsMode.Red or self.UnlockTipsMode == UnlockTipsMode.Yellow then
      return
    end
  end
  self:_RefreshTaskUnlockTips()
end

function c_UMG_Activity_Common_UnlockTips:SetTaskUnlockTipsData(UnlockTaskID, UnlockTaskDesc)
  self.TaskUnlockTaskID = UnlockTaskID
  self.TaskUnlockTaskDesc = UnlockTaskDesc
  self:_RefreshUnlockTipsDisplay()
end

function c_UMG_Activity_Common_UnlockTips:SetUnlockTipsData(ActivityID, bShowDetailBtn)
  self.ActivityID = tonumber(ActivityID) or 0
  self.ActivityData = nil
  self.bShowActivityDetailBtn = bShowDetailBtn
  if nil == self.ActivitySubModule then
    self:_RefreshUnlockTipsDisplay()
    return
  end
  self.ActivityData = self.ActivitySubModule:GetActivityData(self.ActivityID)
  if self.ActivityData == nil then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips:SetUnlockTipsData ActivityID:%d not found", self.ActivityID)
  end
  self:_RefreshUnlockTipsDisplay()
end

function c_UMG_Activity_Common_UnlockTips:SetContent(bIsRed, bIsView, ContentText)
  self.UnlockTipsMode = bIsRed and UnlockTipsMode.Red or UnlockTipsMode.Yellow
  self.WidgetBinding.Switch_BG_ActiveWidgetIndex = bIsRed and 1 or 0
  self.WidgetBinding.Switch_Btn_ActiveWidgetIndex = bIsView and 0 or 1
  if nil ~= ContentText then
    self.WidgetBinding.RHSPtxt_Content_Text = ContentText
  end
end

return c_UMG_Activity_Common_UnlockTips
