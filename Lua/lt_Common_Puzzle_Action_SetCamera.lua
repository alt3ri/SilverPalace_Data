local lt_Common_Puzzle_Action_SetCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_SetCamera:OnConstruct(PuzzleInstance, PuzzleObject, ...)
  self.CameraModeID = nil
end

function lt_Common_Puzzle_Action_SetCamera:Execute()
end

return lt_Common_Puzzle_Action_SetCamera
