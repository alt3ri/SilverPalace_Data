local lt_Common_Puzzle_Condition_Message = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_Message:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.ConditionName = ConditionData.ConditionName
  self.MessageToken = nil
end

function lt_Common_Puzzle_Condition_Message:CheckMeet()
  if self.ConditionName == nil then
    return false
  end
  local RuleProcessor = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
  local InstanceObjectID = self.PuzzleObject:GetInteractingObjectInstanceID()
  if nil == InstanceObjectID then
    return false
  end
  self.MessageToken = RuleProcessor:FindMessageToken(InstanceObjectID, self.ConditionName)
  return nil ~= self.MessageToken
end

function lt_Common_Puzzle_Condition_Message:OnRuleEvaluated(bAllMet)
  local Token = self.MessageToken
  self.MessageToken = nil
  if nil ~= Token and true == bAllMet then
    local RuleProcessor = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
    RuleProcessor:ConsumeMessageToken(Token)
  end
end

return lt_Common_Puzzle_Condition_Message
