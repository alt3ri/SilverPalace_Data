local lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnConstruct_CallFromBase Error client_param1")
  end
  self.PuzzleID = math.floor(tonumber(ActionConfig.client_param1))
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnConstruct_CallFromBase client_param1 : %s, self.PuzzleID : %d ", tostring(ActionConfig.client_param1), self.PuzzleID)
  if nil == ActionConfig.client_param2 then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnConstruct_CallFromBase Error client_param2")
  end
  self.TargetStateID = math.floor(tonumber(ActionConfig.client_param2 or 0))
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnConstruct_CallFromBase client_param2 : %s, self.TargetStateID : %d ", tostring(ActionConfig.client_param2), self.TargetStateID)
end

function lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:StartAction_CallFromBase(...)
  local PuzzleSubModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if nil ~= PuzzleSubModule then
    self.DelegateHandle_PuzzleStateChange = PuzzleSubModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChange)
    local CurrentExternalState = PuzzleSubModule:GetPuzzleExternalState(self.PuzzleID)
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:StartAction_CallFromBase, PuzzleID=%s, TargetState=%s, CurrentExternalState=%s", tostring(self.PuzzleID), tostring(self.TargetStateID), tostring(CurrentExternalState))
    self:TryFinishByPuzzleState(self.PuzzleID, CurrentExternalState, "StartAction")
  else
    self:LevelActionLogWarn("StartAction_CallFromBase PuzzleSubModule is nil")
  end
end

function lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnPuzzleStateChange(PuzzleID, PuzzleState)
  if not self:TryFinishByPuzzleState(PuzzleID, PuzzleState, "StateChange") and PuzzleID == self.PuzzleID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnPuzzleStateChange PuzzleID : %s , PuzzleState : %s", tostring(PuzzleID), tostring(PuzzleState))
  end
end

function lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:TryFinishByPuzzleState(PuzzleID, PuzzleState, Reason)
  if PuzzleID ~= self.PuzzleID or PuzzleState ~= self.TargetStateID then
    return false
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:TryFinishByPuzzleState, finish action, PuzzleID=%s, PuzzleState=%s", tostring(PuzzleID), tostring(PuzzleState))
  local PuzzleSubModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if nil ~= PuzzleSubModule and nil ~= self.DelegateHandle_PuzzleStateChange then
    PuzzleSubModule:UnregisterPuzzleStateChange(self.DelegateHandle_PuzzleStateChange)
    self.DelegateHandle_PuzzleStateChange = nil
  end
  self:OnActionEnd_Base()
  return true
end

function lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo:OnUnInitialize_CallFromBase()
  if self.DelegateHandle_PuzzleStateChange ~= nil then
    local PuzzleSubModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
    if nil ~= PuzzleSubModule and self.DelegateHandle_PuzzleStateChange ~= nil then
      PuzzleSubModule:UnregisterPuzzleStateChange(self.DelegateHandle_PuzzleStateChange)
      self.DelegateHandle_PuzzleStateChange = nil
    end
  end
end

return lt_Common_TaskSystem_Action_OnPuzzleStateChangeTo
