local lt_Common_TaskSystem_Action_EmptyActionFast = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_EmptyActionFast:OnConstruct_CallFromBase(ActionConfig)
end

function lt_Common_TaskSystem_Action_EmptyActionFast:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_EmptyActionFast:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_EmptyActionFast:StartAction_CallFromBase(...)
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_EmptyActionFast
