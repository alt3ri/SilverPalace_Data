local lt_Common_Puzzle_Condition_Range = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_Range:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.bInOrOut = ConditionData.CheckInsideOrOutside
  local BoxExtent = _SP.TypeConversion.toLuaVector(ConditionData.BoxExtent)
  self.AABBBox = _SP.BaseType.AABB3D:new()
  self.AABBBox:Expand(BoxExtent)
  local RelativeBoxTransform = _SP.TypeConversion.NewTransformX(ConditionData.Center, ConditionData.Rotation)
  self.BoxTransform = RelativeBoxTransform * _SP.TypeConversion.NewTransformX(PuzzleInstance.PuzzleInstanceLocationUE, PuzzleInstance.PuzzleInstanceRotationUE)
end

function lt_Common_Puzzle_Condition_Range:CheckMeet()
  local InteractingObjectWorldTransform = self:RequireTransform()
  if nil == InteractingObjectWorldTransform then
    return false
  end
  local InteractingObjectWorldLocation = InteractingObjectWorldTransform.Translation
  local RelativePlayerPosUE = self.BoxTransform:InverseTransformPositionNoScale(InteractingObjectWorldLocation)
  local RelativePlayerPos = _SP.TypeConversion.toLuaVector(RelativePlayerPosUE)
  local bInRange = self.AABBBox:Contains(RelativePlayerPos)
  if self.bInOrOut then
    return bInRange
  else
    return not bInRange
  end
end

function lt_Common_Puzzle_Condition_Range:DebugDraw()
  local RangeExtent = self.AABBBox:Size()
  local Color = _SP.BaseType.FVector4:new(1, 0, 0, 1)
end

return lt_Common_Puzzle_Condition_Range
