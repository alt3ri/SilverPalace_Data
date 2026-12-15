local lt_Common_Puzzle_Action_TryResetObject = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")
local InteractingObjectResetReason = UE.EInteractingObjectResetReason

function lt_Common_Puzzle_Action_TryResetObject:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
end

function lt_Common_Puzzle_Action_TryResetObject:Execute()
  return self.PuzzleObject:Reset(nil, true, InteractingObjectResetReason.PuzzleAction)
end

return lt_Common_Puzzle_Action_TryResetObject
