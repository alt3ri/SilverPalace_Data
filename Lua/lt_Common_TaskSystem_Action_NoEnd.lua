local lt_Common_TaskSystem_Action_NoEnd = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_NoEnd:OnConstruct_CallFromBase(ActionConfig)
end

function lt_Common_TaskSystem_Action_NoEnd:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_NoEnd:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_NoEnd:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_NoEnd:StartAction_CallFromBase will never finish in client")
end

return lt_Common_TaskSystem_Action_NoEnd
