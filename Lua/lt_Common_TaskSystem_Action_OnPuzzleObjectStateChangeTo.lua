local lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:OnConstruct_CallFromBase(ActionConfig, ...)
  self.PuzzleID = math.floor(tonumber(ActionConfig.client_param1 or -1) or -1)
  if self.PuzzleID <= 0 then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:OnConstruct_CallFromBase, invalid PuzzleID, action id: %d", self.ParentAction.ActionID)
  end
  self.PuzzleObjectID = math.floor(tonumber(ActionConfig.client_param2 or -1) or -1)
  if self.PuzzleObjectID <= 0 then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:OnConstruct_CallFromBase, invalid PuzzleObjectID, action id: %d", self.ParentAction.ActionID)
  end
  self.TargetStateID = math.floor(tonumber(ActionConfig.client_param3 or -1) or -1)
  if self.TargetStateID < 0 then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:OnConstruct_CallFromBase, invalid TargetStateID, action id: %d", self.ParentAction.ActionID)
  end
  self.OnPuzzleObjectStateChangeHandle = nil
end

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:StartAction_CallFromBase()
  local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if nil ~= PuzzleModule then
    local ActionTypes = self.ParentSystem.SubModuleConfig.ActionType
    local ActionType = self.ParentAction.ActionType
    local bNormalAction = ActionType == ActionTypes.StepAction or ActionType == ActionTypes.PostAction
    if bNormalAction and PuzzleModule:GetStaticPuzzleCompletion(self.PuzzleID) then
      _SP.Logger.LogWarn("[Task] Static puzzle already completed, skipping OnPuzzleObjectStateChangeTo. TaskID=%s StepID=%s ActionID=%s PuzzleID=%s PuzzleObjectID=%s TargetStateID=%s", self.ParentAction.ParentTaskID, self.ParentAction.ParentStepID, self.ParentAction.ActionID, self.PuzzleID, self.PuzzleObjectID, self.TargetStateID)
      self:OnActionEnd_Base()
      return
    end
    self.OnPuzzleObjectStateChangeHandle = PuzzleModule:RegisterPuzzleObjectStateChange(self, self.OnPuzzleObjectStateChange)
    local CurrentState = PuzzleModule:GetPuzzleObjectCurrentState(self.PuzzleID, self.PuzzleObjectID)
    self:TryFinishByPuzzleObjectState(self.PuzzleID, self.PuzzleObjectID, CurrentState)
  end
end

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:OnPuzzleObjectStateChange(PuzzleID, PuzzleObjectID, InstanceID, LastState, CurrentState)
  self:TryFinishByPuzzleObjectState(PuzzleID, PuzzleObjectID, CurrentState)
end

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:TryFinishByPuzzleObjectState(PuzzleID, PuzzleObjectID, CurrentState)
  if PuzzleID ~= self.PuzzleID or PuzzleObjectID ~= self.PuzzleObjectID or CurrentState ~= self.TargetStateID then
    return false
  end
  self:UnregisterPuzzleObjectStateChange()
  self:OnActionEnd_Base()
  return true
end

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:OnUnInitialize_CallFromBase()
  self:UnregisterPuzzleObjectStateChange()
end

function lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo:UnregisterPuzzleObjectStateChange()
  if self.OnPuzzleObjectStateChangeHandle then
    local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
    if PuzzleModule then
      PuzzleModule:UnregisterPuzzleObjectStateChange(self.OnPuzzleObjectStateChangeHandle)
    end
    self.OnPuzzleObjectStateChangeHandle = nil
  end
end

return lt_Common_TaskSystem_Action_OnPuzzleObjectStateChangeTo
