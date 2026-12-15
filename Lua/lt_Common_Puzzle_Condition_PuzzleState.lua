local lt_Common_Puzzle_Condition_PuzzleState = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_PuzzleState:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.TargetState = ConditionData.TargetState
end

function lt_Common_Puzzle_Condition_PuzzleState:CheckMeet()
  local CurrentState = self.PuzzleObject:GetPuzzleState()
  if nil ~= CurrentState and CurrentState == self.TargetState then
    return true
  else
    return false
  end
end

return lt_Common_Puzzle_Condition_PuzzleState
