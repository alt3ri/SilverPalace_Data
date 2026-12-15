local lt_Common_Puzzle_Action_SetCameraLimit = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_SetCameraLimit:OnConstruct(PuzzleInstance, PuzzleObject, ActionData, ...)
  self.PlaneCenter = ActionData.PlaneCenter
  self.PlaneNormal = ActionData.PlaneNormal
  self.PlaneSize = ActionData.PlaneSize
  self.MaxAllowAngle = ActionData.MaxAllowAngle
  self.PullBackInterpSpeed = ActionData.PullBackInterpSpeed
  local PuzzleTransform = PuzzleInstance:GetInstanceTransform()
  self.WorldPlaneCenter = PuzzleTransform:TransformPosition(self.PlaneCenter)
  self.WorldPlaneNormal = PuzzleTransform:TransformVectorNoScale(self.PlaneNormal)
end

function lt_Common_Puzzle_Action_SetCameraLimit:Execute()
  local Handle = self:GetHandle()
  if nil ~= Handle then
    Handle:SetCameraLimit(self.WorldPlaneCenter, self.WorldPlaneNormal, self.PlaneSize, self.MaxAllowAngle, self.PullBackInterpSpeed)
  end
end

return lt_Common_Puzzle_Action_SetCameraLimit
