local c_UMG_BigMap_Popup_RegionalEvents = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_RegionalEvents:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.bHasTargetText = false
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1820300041)
end

function c_UMG_BigMap_Popup_RegionalEvents:OnUnInitialize()
end

function c_UMG_BigMap_Popup_RegionalEvents:OnLoadData(TagInfo, WaitingList)
  self.POITaskModule = self:GetOtherSubModule("POITaskModule")
  if self.POITaskModule == nil then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_RegionalEvents:OnLoadData() POITaskModule is nil Pls Check")
    self:RefreshSlotVisibility()
    return
  end
  self.TagInfo = TagInfo
  local TaskID = self.TagInfo.TagID
  local TaskInfo = self:GetTaskInfoByTaskID(TaskID)
  if self.POITaskModule:IsTaskInQuestionMarkState(TaskID) then
    self:SetWidgetLuaBindingLocalizedText("Text_Target_Text", 1820100030)
    self.bHasTargetText = true
  elseif TaskInfo and TaskInfo.TaskTargetDesc then
    self:SetWidgetLuaBindingLocalizedText("Text_Target_Text", TaskInfo.TaskTargetDesc)
    self.bHasTargetText = true
  end
  self:RefreshSlotVisibility()
end

function c_UMG_BigMap_Popup_RegionalEvents:OnShow()
  self:RefreshSlotVisibility()
end

function c_UMG_BigMap_Popup_RegionalEvents:OnHidden()
end

function c_UMG_BigMap_Popup_RegionalEvents:RefreshSlotVisibility()
  local Visibility = self.bHasTargetText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP:SetVisibility(Visibility)
  if self.ParentController then
    self.ParentController:SetWidgetLuaBindingValue("Overlay_MidInfo_2_Visibility", Visibility)
  end
end

function c_UMG_BigMap_Popup_RegionalEvents:GetTaskInfoByTaskID(TaskID)
  if not TaskID then
    return nil
  end
  local TaskInfo = {}
  TaskInfo.TaskName = -1
  TaskInfo.TaskDesc = -1
  TaskInfo.TaskType = 1
  local TaskUIConfig = self:GetTargetTaskUIConfig(TaskID)
  if TaskUIConfig then
    TaskInfo.TaskName = TaskUIConfig.task_name or 1010700073
    TaskInfo.TaskTargetDesc = TaskUIConfig.tasktarget_desc or 1010700073
    TaskInfo.TaskDesc = TaskUIConfig.task_desc or 1010700073
    TaskInfo.TaskReward = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id) or {}
    TaskInfo.SubregionID = TaskUIConfig.SubregionID or 100001001001
  end
  return TaskInfo
end

function c_UMG_BigMap_Popup_RegionalEvents:GetTargetTaskUIConfig(TaskID)
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_RegionalEvents: GetTargetTaskUIConfig:TaskModule is nil")
    return
  end
  self.TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not self.TaskInfoSystem then
    return
  end
  return self.TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
end

return c_UMG_BigMap_Popup_RegionalEvents
