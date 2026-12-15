local lt_Common_Puzzle_Condition_ScenarioFinish = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_ScenarioFinish:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.ScenarioID = ConditionData.ScenarioID
end

function lt_Common_Puzzle_Condition_ScenarioFinish:CheckMeet()
  local RuleProcessor = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
  if RuleProcessor then
    return RuleProcessor:CheckScenarioPlayOver(self.PuzzleInstance.InstanceUID, self.ScenarioID)
  end
  return false
end

return lt_Common_Puzzle_Condition_ScenarioFinish
