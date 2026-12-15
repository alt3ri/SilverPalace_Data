local lt_Common_TaskSystem_Action_LockCharacterChange = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_LockCharacterChange:OnConstruct_CallFromBase(ActionConfig)
end

function lt_Common_TaskSystem_Action_LockCharacterChange:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_LockCharacterChange:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_LockCharacterChange:StartAction_CallFromBase(...)
  _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_LockCharacterChange: TaskAction[LockCharacterChange] is deprecated.")
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_LockCharacterChange
