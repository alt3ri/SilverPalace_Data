local lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnConstruct_CallFromBase Error client_param1")
  end
  self.ScenarioInstanceID = math.floor(tonumber(ActionConfig.client_param1 or 0))
  if nil == ActionConfig.client_param2 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnConstruct_CallFromBase Error client_param2")
  end
  self.NodeID = math.floor(tonumber(ActionConfig.client_param2 or 0))
end

function lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:StartAction_CallFromBase ScenarioInstanceID : %s , NodeID : %s ", tostring(self.ScenarioInstanceID), tostring(self.NodeID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.BindID = ScenarioSys:RegisterOnPlayEndWithNodeHistory(self, self.OnPlayEndWithNodeHistory, self.ScenarioInstanceID)
  end
end

function lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnPlayEndWithNodeHistory(NodeHistory)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnPlayEndWithNodeHistory ScenarioInstanceID : %s , NodeID : %s ", tostring(self.ScenarioInstanceID), tostring(self.NodeID))
  for _, HistoryNode in ipairs(NodeHistory or {}) do
    if HistoryNode.NodeID == self.NodeID then
      local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
      if nil ~= ScenarioModule then
        local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
        ScenarioSys:UnRegisterOnPlayEndWithNodeHistory(self.ScenarioInstanceID, self.BindID)
        self.BindID = nil
        if ScenarioSys.bClearing then
          self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnPlayEndWithNodeHistory ScenarioInstanceID : %s Stop by System Clear", tostring(self.ScenarioInstanceID))
          return
        end
      end
      self:OnActionEnd_Base()
      return
    end
  end
end

function lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnUnInitialize_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode:OnUnInitialize_CallFromBase ScenarioInstanceID : %s , NodeID : %s ", tostring(self.ScenarioInstanceID), tostring(self.NodeID))
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule and nil ~= self.BindID then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    ScenarioSys:UnRegisterOnPlayEndWithNodeHistory(self.ScenarioInstanceID, self.BindID)
    self.BindID = nil
  end
end

return lt_Common_TaskSystem_Action_OnScenarioPlayEndWithPlayedNode
