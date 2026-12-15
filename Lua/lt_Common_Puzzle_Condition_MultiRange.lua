local lt_Common_Puzzle_Condition_MultiRange = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_MultiRange:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.bInOrOut = ConditionData.CheckInsideOrOutside
  self.IsInsideMultiBoxFunc = UE.USPPuzzleSystem.IsInsideMultiBox
  self.FoundIndex = 0
  local ComposeTransformsFunc = UE.UKismetMathLibrary.ComposeTransforms
  local InteractingObjectWorldTransform = _SP.TypeConversion.NewTransformX(self.PuzzleInstance.PuzzleInstanceLocationUE, self.PuzzleInstance.PuzzleInstanceRotationUE)
  self.WorldRangeArray = UE.TArray(UE.FTransform)
  local InstanceArray = ConditionData.Instances
  for i = 1, InstanceArray:Length() do
    local RangeInstance = InstanceArray:GetRef(i)
    local DeltaTrans = _SP.TypeConversion.NewTransformX(RangeInstance.Position, RangeInstance.Rotator)
    local FinalTrans = ComposeTransformsFunc(DeltaTrans, InteractingObjectWorldTransform)
    FinalTrans.Scale3D = RangeInstance.BoxExtent
    self.WorldRangeArray:Add(FinalTrans)
  end
end

function lt_Common_Puzzle_Condition_MultiRange:CheckMeet()
  local InteractingObjectWorldTransform = self:RequireTransform()
  if nil == InteractingObjectWorldTransform then
    return false
  end
  self.FoundIndex = self.IsInsideMultiBoxFunc(self.WorldRangeArray, InteractingObjectWorldTransform) + 1
  local InRange = 0 ~= self.FoundIndex
  if self.bInOrOut then
    return InRange
  else
    return not InRange
  end
end

function lt_Common_Puzzle_Condition_MultiRange:DebugDraw()
  local WorldRanges = self.WorldRangeArray:ToTable()
  local Color = UE.FLinearColor(0, 1, 0, 1)
  for _, WorldRange in ipairs(WorldRanges) do
    UE.UKismetSystemLibrary.DrawDebugBox(_SP.GetWorld(), WorldRange.Translation, WorldRange.Scale3D, Color, WorldRange.Rotation:ToRotator(), 9999, 0)
  end
end

return lt_Common_Puzzle_Condition_MultiRange
