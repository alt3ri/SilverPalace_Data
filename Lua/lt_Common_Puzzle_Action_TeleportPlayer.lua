local lt_Common_Puzzle_Action_TeleportPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_TeleportPlayer:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  local RelativeLocation = ActionData.TargetTransform.Translation
  local RelativeRotation = ActionData.TargetTransform.Rotation:ToRotator()
  local WorldLocation = PuzzleInstance.PuzzleInstanceRotationUE:RotateVector(RelativeLocation) + PuzzleInstance.PuzzleInstanceLocationUE
  local WorldRotation = PuzzleInstance.PuzzleInstanceRotationUE + RelativeRotation
  self.TeleportLocation = _SP.TypeConversion.toLuaVector(WorldLocation)
  self.TeleportRotator = _SP.TypeConversion.toLuaRotator(WorldRotation)
end

function lt_Common_Puzzle_Action_TeleportPlayer:Execute()
  local PuzzleDataSystem = self.PuzzleInstance.ParentSubModule:GetSubModuleSystem("PuzzleDataSystem")
  if PuzzleDataSystem then
    PuzzleDataSystem:TeleportPlayer(self.TeleportLocation, self.TeleportRotator)
  end
end

return lt_Common_Puzzle_Action_TeleportPlayer
