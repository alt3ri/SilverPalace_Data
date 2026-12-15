local lt_Common_TaskSystem_Action_ActivePuzzle = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ActivePuzzle:OnConstruct_CallFromBase(ActionConfig, ...)
  self.PuzzleID = math.floor(tonumber(ActionConfig.client_param1 or -1) or -1)
  if self.PuzzleID <= 0 then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_ActivePuzzle:OnConstruct_CallFromBase, invalid puzzle id, action id: %d", self.ParentAction.ActionID)
  end
  self.PuzzleStateChangeHandle = nil
end

function lt_Common_TaskSystem_Action_ActivePuzzle:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ActivePuzzle:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ActivePuzzle:OnUnInitialize_CallFromBase()
  if self.PuzzleStateChangeHandle ~= nil then
    local PuzzleModule = _SP.ModuleManager:GetSubModule("PuzzleModule")
    if PuzzleModule then
      PuzzleModule:UnregisterPuzzleStateChange(self.PuzzleStateChangeHandle)
    end
    self.PuzzleStateChangeHandle = nil
  end
end

function lt_Common_TaskSystem_Action_ActivePuzzle:StartAction_CallFromBase(...)
  local bFinishAction = true
  if self.PuzzleID ~= nil and self.PuzzleID > 0 then
    local PuzzleModule = _SP.ModuleManager:GetSubModule("PuzzleModule")
    if PuzzleModule then
      if PuzzleModule:GetStaticPuzzleCompletion(self.PuzzleID) then
        _SP.Logger.LogWarn("[Task] Static puzzle already completed, skipping ActivePuzzle. TaskID=%s StepID=%s ActionID=%s PuzzleID=%s", self.ParentAction.ParentTaskID, self.ParentAction.ParentStepID, self.ParentAction.ActionID, self.PuzzleID)
        self:OnActionEnd_Base()
        return
      end
      if nil ~= PuzzleModule:GetPuzzleInstance(self.PuzzleID) then
        PuzzleModule:ActivatePuzzle(self.PuzzleID)
      else
        bFinishAction = false
        self.PuzzleStateChangeHandle = PuzzleModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChange)
      end
    else
      _SP.Logger.LogError("lt_Common_TaskSystem_Action_ActivePuzzle:StartAction_CallFromBase, invalid puzzle module")
    end
  end
  if bFinishAction then
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_ActivePuzzle:OnPuzzleStateChange(InPuzzleID, InNewState)
  if self.PuzzleID ~= InPuzzleID then
    return
  end
  local PuzzleState = require("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle").PuzzleState
  if InNewState ~= PuzzleState.Create then
    return
  end
  local PuzzleModule = _SP.ModuleManager:GetSubModule("PuzzleModule")
  if PuzzleModule then
    PuzzleModule:UnregisterPuzzleStateChange(self.PuzzleStateChangeHandle)
    PuzzleModule:ActivatePuzzle(self.PuzzleID)
  end
  self.PuzzleStateChangeHandle = nil
  _SP.Logger.Log("lt_Common_TaskSystem_Action_ActivePuzzle:OnPuzzleStateChange, wait for puzzle and active")
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_ActivePuzzle
