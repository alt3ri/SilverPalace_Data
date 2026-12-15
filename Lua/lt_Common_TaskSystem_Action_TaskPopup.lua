local lt_Common_TaskSystem_Action_TaskPopup = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TaskPopup:OnConstruct_CallFromBase(ActionConfig)
  if not ActionConfig then
    self:LevelActionLog("lt_Common_TaskSystem_Action_TaskPopup:OnConstruct_CallFromBase client_param1 is nil! Error!")
    return
  end
  self.TaskPopupID = tonumber(ActionConfig.client_param1)
  if not self.TaskPopupID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_TaskPopup:OnConstruct_CallFromBase TaskPopupID could not parse")
    return
  end
end

function lt_Common_TaskSystem_Action_TaskPopup:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TaskPopup:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TaskPopup:StartAction_CallFromBase(...)
  local TaskNavModule = self.ParentSubModule:GetOtherSubModule("TaskNavModule")
  if TaskNavModule and self.TaskPopupID then
    TaskNavModule:PlayTaskPopupByLevelAction(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.TaskPopupID)
  else
    self:LevelActionLog("lt_Common_TaskSystem_Action_TaskPopup:StartAction_CallFromBase skip play, TaskNavModule is %s, TaskPopupID is %s", tostring(TaskNavModule), tostring(self.TaskPopupID))
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_TaskPopup:OnUnInitialize_CallFromBase()
end

return lt_Common_TaskSystem_Action_TaskPopup
