local lt_Common_TaskSystem_Action_StartCaseInspect = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_StartCaseInspect:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLog("lt_Common_TaskSystem_Action_StartCaseInspect:OnConstruct_CallFromBase client_param1 is nil! Error!")
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartCaseInspect:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  self.TargetCaseInspectID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_StartCaseInspect:StartLoading_CallFromBase()
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartCaseInspect:StartCreating_CallFromBase()
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartCaseInspect:StartAction_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartCaseInspect:StartAction_CallFromBase")
  local CaseInspectModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  if nil ~= CaseInspectModule then
    if CaseInspectModule:IsCaseInspectInstanceLoaded(self.TargetCaseInspectID) then
      CaseInspectModule:StartCaseInspect(self.TargetCaseInspectID)
      self:OnActionEnd_Base()
    else
      CaseInspectModule:StartCaseInspect(self.TargetCaseInspectID)
      self:OnActionEnd_Base()
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartCaseInspect:StartAction_CallFromBase, CaseInspectInstance ID=%d is not loaded", self.TargetCaseInspectID)
    end
  else
    self:OnActionEnd_Base()
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartCaseInspect:StartAction_CallFromBase, CaseInspectModule is nil")
  end
end

return lt_Common_TaskSystem_Action_StartCaseInspect
