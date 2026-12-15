local lt_Common_Puzzle_Action_BroadCastBPDelegate = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_BroadCastBPDelegate:OnConstruct(PuzzleInstance, PuzzleObject, ActionData, ...)
  self.Value = ActionData.Value
end

function lt_Common_Puzzle_Action_BroadCastBPDelegate:Execute()
  local Handle = self:GetHandle()
  if nil ~= Handle then
    Handle:NotifyBPDelegate(self.Value)
  end
end

return lt_Common_Puzzle_Action_BroadCastBPDelegate
