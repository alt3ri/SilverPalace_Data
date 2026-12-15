local lt_Common_Puzzle_Action_SetObjectParameter = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_SetObjectParameter:OnConstruct(PuzzleInstance, PuzzleObject, ActionData, ...)
  self.Parameter = ActionData.Parameter
end

function lt_Common_Puzzle_Action_SetObjectParameter:Execute()
  local Handle = self:GetHandle()
  if nil ~= Handle then
    Handle:SetParamValue(self.Parameter)
  end
end

return lt_Common_Puzzle_Action_SetObjectParameter
