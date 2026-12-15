local lt_Common_Puzzle_Action_InterruptPuzzle = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_InterruptPuzzle:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
end

function lt_Common_Puzzle_Action_InterruptPuzzle:Execute()
  if self.PuzzleInstance and self.PuzzleInstance:IsActive() then
    self.PuzzleInstance:FinishDeferred(false)
  end
end

return lt_Common_Puzzle_Action_InterruptPuzzle
