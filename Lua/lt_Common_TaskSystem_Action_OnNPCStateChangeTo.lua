local lt_Common_TaskSystem_Action_OnNPCStateChangeTo = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnNPCStateChangeTo:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnNPCStateChangeTo:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnNPCStateChangeTo:OnConstruct_CallFromBase Error client_param1")
  end
  self.NPCID = math.floor(tonumber(ActionConfig.client_param1 or 0))
  if nil == ActionConfig.client_param2 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnNPCStateChangeTo:OnConstruct_CallFromBase Error client_param2")
  end
  self.StateID = math.floor(tonumber(ActionConfig.client_param2 or 0))
end

function lt_Common_TaskSystem_Action_OnNPCStateChangeTo:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnNPCStateChangeTo:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnNPCStateChangeTo:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnNPCStateChangeTo:StartAction_CallFromBase NPCID : %s, StateID : %s", tostring(self.NPCID), tostring(self.StateID))
  local FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    self.BindID = FunctionalNPCModule:RegisterFunctionalNPCInnerStateChange(self.NPCID, self, self.OnNPCStateChange)
    local InteractingObjectInstanceID = FunctionalNPCModule:GetInteractingObjectInstanceID(self.NPCID)
    local InteractingObjectModule = self.ParentSubModule:GetOtherSubModule("InteractingObjectSubModule")
    if nil ~= InteractingObjectInstanceID and nil ~= InteractingObjectModule then
      local StateFlow = InteractingObjectModule:GetInteractingObjectStateFlow(InteractingObjectInstanceID)
      if nil ~= StateFlow and StateFlow.CurrentState == self.StateID then
        self:OnNPCStateChange(nil, StateFlow.CurrentState)
      end
    end
  end
end

function lt_Common_TaskSystem_Action_OnNPCStateChangeTo:OnNPCStateChange(LastState, CurrentState)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnNPCStateChangeTo:StartAction_CallFromBase NPCID : %s, StateID : %s , CurrentState : %s", tostring(self.NPCID), tostring(self.StateID), tostring(CurrentState))
  if CurrentState == self.StateID then
    self:OnActionEnd_Base()
    if self.BindID ~= nil then
      local FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
      if nil ~= FunctionalNPCModule then
        FunctionalNPCModule:UnregisterFunctionalNPCInnerStateChange(self.NPCID, self.BindID)
      end
      self.BindID = nil
    end
  end
end

function lt_Common_TaskSystem_Action_OnNPCStateChangeTo:OnUnInitialize_CallFromBase()
  if self.BindID ~= nil then
    local FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
    if nil ~= FunctionalNPCModule then
      FunctionalNPCModule:UnregisterFunctionalNPCInnerStateChange(self.NPCID, self.BindID)
    end
    self.BindID = nil
  end
end

return lt_Common_TaskSystem_Action_OnNPCStateChangeTo
