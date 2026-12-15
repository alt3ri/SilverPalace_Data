local lt_Common_TaskSystem_Action_ToggleNormalNPC = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ToggleNormalNPC:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ToggleNormalNPC:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil or nil == ActionConfig.client_param2 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_ToggleNormalNPC:OnConstruct_CallFromBase Error client_param1")
  end
  self.InstanceID = math.tointeger(ActionConfig.client_param1)
  self.bShow = ActionConfig.client_param2
end

function lt_Common_TaskSystem_Action_ToggleNormalNPC:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ToggleNormalNPC:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ToggleNormalNPC:StartAction_CallFromBase(...)
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_ToggleNormalNPC:StartAction_CallFromBase: FunctionalNPCModule not found")
    return
  end
  FunctionalNPCModule:ToggleFunctionalNPCHide(self.InstanceID, 1 ~= self.bShow)
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_ToggleNormalNPC
