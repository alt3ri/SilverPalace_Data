local lt_Common_TaskSystem_Action_OnTargetScenarioOver = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnConstruct_CallFromBase(ActionConfig, ...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnConstruct_CallFromBase Error client_param1")
  end
  self.ScenarioID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_OnTargetScenarioOver:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioOver:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnTargetScenarioOver:StartAction_CallFromBase(...)
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_PlayOver = ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:Register(self, self.OnPlayOver)
  end
end

function lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnPlayOver(ScenarioID)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnPlayOver : %s %s", tostring(ScenarioID), tostring(self.ScenarioID))
  if ScenarioID == self.ScenarioID then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    local bShouldEndAction = true
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
      if ScenarioSys.bClearing then
        bShouldEndAction = false
      end
    end
    if bShouldEndAction then
      self:OnActionEnd_Base()
    else
      self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnPlayOver ScenarioID : %s Stop by System Clear", tostring(self.ScenarioID))
    end
  end
end

function lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnPreDestroy_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnTargetScenarioOver:OnUnInitialize_CallFromBase : %s ", tostring(self.ScenarioID))
  if self:CheckCurrentState(7) then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.DelegateHandle_PlayOver)
    end
  elseif self:GetCurrentState() > 7 then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys:TryUnloadAssets(self.ScenarioID)
    end
  end
end

return lt_Common_TaskSystem_Action_OnTargetScenarioOver
