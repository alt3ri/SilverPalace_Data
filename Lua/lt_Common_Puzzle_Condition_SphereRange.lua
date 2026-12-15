local lt_Common_Puzzle_Condition_SphereRange = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_SphereRange:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.bInOrOut = ConditionData.CheckInsideOrOutside
  self.Center = _SP.TypeConversion.toLuaVector(ConditionData.Center)
  self.Radius = ConditionData.Radius
end

function lt_Common_Puzzle_Condition_SphereRange:CheckMeet()
  local InteractingObjectWorldTransform = self:RequireTransform()
  if nil == InteractingObjectWorldTransform then
    return false
  end
  local InteractingObjectWorldLocation = InteractingObjectWorldTransform.Translation
  local relativeLoc = InteractingObjectWorldLocation - self.PuzzleInstance.PuzzleInstanceLocationUE
  local LocalPoint = self.PuzzleInstance.PuzzleInstanceInvRotationUE:RotateVector(relativeLoc)
  local RelativeCenterLoc = self.Center - _SP.TypeConversion.toLuaVector(LocalPoint)
  local Distance = RelativeCenterLoc:length()
  local bInRange = Distance <= self.Radius
  if self.bInOrOut then
    return bInRange
  else
    return not bInRange
  end
end

function lt_Common_Puzzle_Condition_SphereRange:DebugDraw()
  local PuzzleInstanceLocation = _SP.TypeConversion.toLuaVector(self.PuzzleInstance.PuzzleInstanceLocationUE)
  local RangeLocalCenterUE = _SP.TypeConversion.toUEVector(self.Center)
  local RangeLocalCenterWithRotUE = self.PuzzleInstance.PuzzleInstanceRotationUE:RotateVector(RangeLocalCenterUE)
  local RangeCenter = _SP.TypeConversion.toLuaVector(RangeLocalCenterWithRotUE) + PuzzleInstanceLocation
  local Color = _SP.BaseType.FVector4:new(1, 0, 0, 1)
end

return lt_Common_Puzzle_Condition_SphereRange
