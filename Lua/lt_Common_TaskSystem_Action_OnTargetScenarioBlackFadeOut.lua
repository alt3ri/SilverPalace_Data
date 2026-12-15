local lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:OnConstruct_CallFromBase(ActionConfig, ...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:OnConstruct_CallFromBase Error client_param1")
  end
  self.ScenarioID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:StartAction_CallFromBase(...)
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_PlayBlackFadeOut = ScenarioSys.MultiCastDelegate_OnScenarioBlackFadeOut:Register(self, self.OnPlayOverBlackFadeOut)
  end
end

function lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:OnPlayOverBlackFadeOut(ScenarioID)
  if ScenarioID == self.ScenarioID then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioBlackFadeOut:UnRegister(self.DelegateHandle_PlayBlackFadeOut)
    end
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:OnPreDestroy_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut:OnUnInitialize_CallFromBase()
  if self:CheckCurrentState(7) then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioBlackFadeOut:UnRegister(self.DelegateHandle_PlayBlackFadeOut)
    end
  end
end

return lt_Common_TaskSystem_Action_OnTargetScenarioBlackFadeOut
