local lt_Common_Puzzle_Condition_Rotation = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_Rotation:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.TargetQuat = _SP.TypeConversion.toLuaQuat(ConditionData.TargetQuat)
  self.Threshold = ConditionData.Threshold
  self.InOrOut = ConditionData.CheckInsideOrOutside
end

function lt_Common_Puzzle_Condition_Rotation:CheckMeet()
  local TransformUE = self:RequireTransform()
  if nil == TransformUE then
    return false
  end
  local TargetQuatUE = _SP.TypeConversion.toUEQuat(self.TargetQuat)
  self.AngleDiff = UE.USPPuzzleSystem.CalculateDiffBetweenQuatAndTransform(TargetQuatUE, TransformUE)
  if self.AngleDiff <= self.Threshold and self.InOrOut then
    return true
  end
  if self.AngleDiff > self.Threshold and not self.InOrOut then
    return true
  end
  return false
end

function lt_Common_Puzzle_Condition_Rotation:DebugDraw()
end

return lt_Common_Puzzle_Condition_Rotation
