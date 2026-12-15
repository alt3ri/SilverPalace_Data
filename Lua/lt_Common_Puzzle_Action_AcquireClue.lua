local lt_Common_Puzzle_Action_AcquireClue = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_AcquireClue:OnConstruct(PuzzleInstance, PuzzleObject, ...)
  self.ClueID = nil
end

function lt_Common_Puzzle_Action_AcquireClue:Execute()
end

return lt_Common_Puzzle_Action_AcquireClue
