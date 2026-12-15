local lt_Common_TaskSystem_Action_OnScenarioPlayNode = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnConstruct_CallFromBase Error client_param1")
  end
  self.ScenarioInstanceID = math.floor(tonumber(ActionConfig.client_param1 or 0))
  if nil == ActionConfig.client_param2 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnConstruct_CallFromBase Error client_param2")
  end
  self.NodeID = math.floor(tonumber(ActionConfig.client_param2 or 0))
end

function lt_Common_TaskSystem_Action_OnScenarioPlayNode:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnScenarioPlayNode:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnScenarioPlayNode:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayNode:StartAction_CallFromBase ScenarioInstanceID : %s , NodeID : %s ", tostring(self.ScenarioInstanceID), tostring(self.NodeID))
  local SM_Common_Scenario = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= SM_Common_Scenario then
    local s_Common_Scenario = SM_Common_Scenario:GetSubModuleSystem("ScenarioSys")
    self.BindID = s_Common_Scenario:RegisterOnPlayNode(self, self.OnPlayNode, self.ScenarioInstanceID, self.NodeID, true)
  end
end

function lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnPlayNode()
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnPlayNode ScenarioInstanceID : %s , NodeID : %s ", tostring(self.ScenarioInstanceID), tostring(self.NodeID))
  self.BindID = nil
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnUnInitialize_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayNode:OnUnInitialize_CallFromBase ScenarioInstanceID : %s , NodeID : %s ", tostring(self.ScenarioInstanceID), tostring(self.NodeID))
  local SM_Common_Scenario = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= SM_Common_Scenario and nil ~= self.BindID then
    local s_Common_Scenario = SM_Common_Scenario:GetSubModuleSystem("ScenarioSys")
    s_Common_Scenario:UnRegisterOnPlayNode(self.ScenarioInstanceID, self.NodeID, self.BindID)
  end
end

return lt_Common_TaskSystem_Action_OnScenarioPlayNode
