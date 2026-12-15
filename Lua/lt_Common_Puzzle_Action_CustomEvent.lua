local lt_Common_Puzzle_Action_CustomEvent = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_CustomEvent:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.EventName = ActionData.EventName
  self.EventParam = ActionData.EventParam
end

function lt_Common_Puzzle_Action_CustomEvent:Execute()
  self.PuzzleInstance:TriggerCustomEvent(self.EventName, self.EventParam, self.PuzzleObject)
end

return lt_Common_Puzzle_Action_CustomEvent
