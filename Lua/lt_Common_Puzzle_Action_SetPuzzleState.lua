local lt_Common_Puzzle_Action_SetPuzzleState = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_SetPuzzleState:OnConstruct(PuzzleInstance, PuzzleObject, ActionData, ...)
  self.TargetState = ActionData.TargetState
end

function lt_Common_Puzzle_Action_SetPuzzleState:Execute()
  return self.PuzzleObject:SetPuzzleState(self.TargetState)
end

return lt_Common_Puzzle_Action_SetPuzzleState
