local lt_Common_Puzzle_Action_SetPhysicsState = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_SetPhysicsState:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.bActivePhysics = ActionData.bActivePhysics
end

function lt_Common_Puzzle_Action_SetPhysicsState:Execute()
  local Handle = self:GetHandle()
  if nil == Handle then
    return
  end
  if self.bActivePhysics == true then
    Handle:ActivePhysics()
  else
    Handle:DeActivePhysics()
  end
end

return lt_Common_Puzzle_Action_SetPhysicsState
