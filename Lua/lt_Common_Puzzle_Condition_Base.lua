local lt_Common_Puzzle_Condition_Base = {}

function lt_Common_Puzzle_Condition_Base:OnConstruct_Base(PuzzleInstance, PuzzleObject, ConditionData, ...)
  self.PuzzleInstance = PuzzleInstance
  self.PuzzleObject = PuzzleObject
  self.Identity = ConditionData and ConditionData.IdentityName or nil
  self:OnConstruct(self.PuzzleInstance, self.PuzzleObject, ConditionData, ...)
end

function lt_Common_Puzzle_Condition_Base:OnConstruct(PuzzleInstance, PuzzleObject, ...)
end

function lt_Common_Puzzle_Condition_Base:CheckMeet()
  return false
end

function lt_Common_Puzzle_Condition_Base:OnRuleEvaluated(RuleResult)
end

function lt_Common_Puzzle_Condition_Base:GetPuzzleObject()
  return self.PuzzleObject
end

function lt_Common_Puzzle_Condition_Base:GetHandle()
  if self.PuzzleObject == nil then
    return nil
  end
  return self.PuzzleObject:GetHandle()
end

function lt_Common_Puzzle_Condition_Base:RequireHandle(Operation)
  return self:GetHandle()
end

function lt_Common_Puzzle_Condition_Base:RequireTransform()
  if self.PuzzleObject == nil then
    return nil
  end
  return self.PuzzleObject:GetTransform()
end

function lt_Common_Puzzle_Condition_Base:DebugDraw()
end

function lt_Common_Puzzle_Condition_Base:OnDestroy()
end

return lt_Common_Puzzle_Condition_Base
