local lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:OnConstruct_CallFromBase(ActionConfig, ...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:OnConstruct_CallFromBase Error client_param1")
  end
  self.ScenarioID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:StartAction_CallFromBase ScenarioID : %s", tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_PlayOver = ScenarioSys:RegisterFadeOut(self, self.OnFadeOut, self.ScenarioID)
  end
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:OnFadeOut()
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:OnFadeOut ScenarioID : %s", tostring(self.ScenarioID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    ScenarioSys:UnRegisterFadeOut(self.ScenarioID, self.DelegateHandle_PlayOver)
    self.DelegateHandle_PlayOver = nil
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:OnPreDestroy_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut:OnUnInitialize_CallFromBase()
  if self.DelegateHandle_PlayOver ~= nil then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys:UnRegisterFadeOut(self.ScenarioID, self.DelegateHandle_PlayOver)
    end
  end
end

return lt_Common_TaskSystem_Action_OnTargetScenarioFadeOut
