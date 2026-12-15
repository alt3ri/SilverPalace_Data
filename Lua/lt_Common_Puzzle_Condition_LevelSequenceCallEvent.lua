local lt_Common_Puzzle_Condition_LevelSequenceCallEvent = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_LevelSequenceCallEvent:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.EventID = ConditionData.EventID
  self.SequenceCallEventHandle = nil
  self.bEventCall = false
  local SPSequenceManager = self.PuzzleInstance.PuzzleManager:GetOtherSubModule("SPSequenceManager")
  if SPSequenceManager then
    local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
    if SPSequenceSystem then
      self.SequenceCallEventHandle = SPSequenceSystem:RegisterSequenceEventDelegate_Deprecated(self, self.OnEventCall)
    end
  end
end

function lt_Common_Puzzle_Condition_LevelSequenceCallEvent:OnEventCall(EventID)
  if self.EventID == EventID and self.bEventCall == false then
    self.bEventCall = true
  end
end

function lt_Common_Puzzle_Condition_LevelSequenceCallEvent:CheckMeet()
  if self.bEventCall == true then
    self.bEventCall = false
    return true
  end
  return self.bEventCall
end

function lt_Common_Puzzle_Condition_LevelSequenceCallEvent:OnDestroy()
  if self.SequenceCallEventHandle then
    local SequenceManager = self.PuzzleInstance.PuzzleManager:GetOtherSubModule("SPSequenceManager")
    local SequenceSystem = SequenceManager:GetSubModuleSystem("SPSequenceManager")
    SequenceSystem:UnRegisterSequenceEventDelegate_Deprecated(self.SequenceCallEventHandle)
  end
  self.SequenceCallEventHandle = nil
end

return lt_Common_Puzzle_Condition_LevelSequenceCallEvent
