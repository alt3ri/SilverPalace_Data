local lt_Common_TaskSystem_Action_UnLockCharacterChange = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_UnLockCharacterChange:OnConstruct_CallFromBase(ActionConfig)
end

function lt_Common_TaskSystem_Action_UnLockCharacterChange:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_UnLockCharacterChange:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_UnLockCharacterChange:StartAction_CallFromBase(...)
  self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LockCharacterChange: TaskAction[UnLockCharacterChange] is deprecated.")
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_UnLockCharacterChange
