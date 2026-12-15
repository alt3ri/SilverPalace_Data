local lt_Common_Puzzle_Action_LogicEventKey = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_LogicEventKey:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.LogicEventKey = ConditionData.LogicKey
end

function lt_Common_Puzzle_Action_LogicEventKey:Execute()
  local Handle = self:GetHandle()
  if nil ~= Handle then
    Handle:SendLogicEvent(self.LogicEventKey)
  end
end

return lt_Common_Puzzle_Action_LogicEventKey
