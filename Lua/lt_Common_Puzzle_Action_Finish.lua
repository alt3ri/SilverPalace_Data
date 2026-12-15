local lt_Common_Puzzle_Action_Finish = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_Finish:OnConstruct(PuzzleInstance, PuzzleObject, ...)
end

function lt_Common_Puzzle_Action_Finish:Execute()
  self.PuzzleInstance:FinishDeferred(true)
end

return lt_Common_Puzzle_Action_Finish
