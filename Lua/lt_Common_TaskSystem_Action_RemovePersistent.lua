local lt_Common_TaskSystem_Action_RemovePersistent = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_RemovePersistent:OnConstruct_CallFromBase(ActionConfig, ...)
  self.PersistentTableIDs = {}
  local Param = ActionConfig.client_param1
  if nil == Param or "" == Param then
    return
  end
  for _, Value in ipairs(_SP.SPUtil.split(tostring(Param), "#")) do
    table.insert(self.PersistentTableIDs, tonumber(Value))
  end
end

function lt_Common_TaskSystem_Action_RemovePersistent:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_RemovePersistent:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_RemovePersistent:StartAction_CallFromBase(...)
  for _, PersistentTableID in ipairs(self.PersistentTableIDs) do
    self:LevelActionLog("RemovePersistent StartAction, TaskType: %s, PersistentTableID: %s", tostring(self.ParentAction.TaskType), tostring(PersistentTableID))
    self.ParentSystem:RemovePersistentObjectByID(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, PersistentTableID, self.ParentAction.ActionID)
  end
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_RemovePersistent
