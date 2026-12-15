local lt_Common_Puzzle_Action_SetPostProcess = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_SetPostProcess:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.PostProcessID = ActionData.PostProcessID
  self.PuzzlePostProcess = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzlePostProcess
end

function lt_Common_Puzzle_Action_SetPostProcess:Execute()
  local PostProcessID = tonumber(self.PostProcessID)
  if nil == PostProcessID then
    _SP.Logger.LogError(string.format("lt_Common_Puzzle_Action_SetPostProcess:SetPostProcess, PostProcessID is nil!"))
    return
  end
  local Handle = self:GetHandle()
  if nil == Handle then
    return
  end
  if Handle:IsInteractingObjectCreated() == false then
    return
  end
  local CurrentInteracting = Handle:GetCurrentInteractingObjectState()
  if self.PuzzlePostProcess then
    self.PuzzlePostProcess:SetPostProcess(self.PuzzleInstance.InstanceUID, CurrentInteracting, PostProcessID)
  end
end

return lt_Common_Puzzle_Action_SetPostProcess
