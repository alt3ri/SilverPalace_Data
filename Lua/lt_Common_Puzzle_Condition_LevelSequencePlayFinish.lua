local lt_Common_Puzzle_Condition_LevelSequencePlayFinish = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_LevelSequencePlayFinish:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.SequenceId = ConditionData.SequenceID
  self.bPlayFinish = false
  self.SequenceStopedHandle = nil
  local SPSequenceManager = self.PuzzleInstance.PuzzleManager:GetOtherSubModule("SPSequenceManager")
  if SPSequenceManager then
    self.SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
    if self.SPSequenceSystem then
      self.SequenceStopedHandle = self.SPSequenceSystem:RegisterSPSequenceStopedCallback(self, self.OnSequenceStopped)
    end
  end
end

function lt_Common_Puzzle_Condition_LevelSequencePlayFinish:OnSequenceStopped(sequence_id)
  if self.SequenceId == sequence_id and self.bPlayFinish == false then
    self.bPlayFinish = true
    self.SPSequenceSystem:UnRegisterSPSequenceStopedCallback(self.SequenceStopedHandle)
    self.SequenceStopedHandle = nil
  end
end

function lt_Common_Puzzle_Condition_LevelSequencePlayFinish:CheckMeet()
  return self.bPlayFinish
end

function lt_Common_Puzzle_Condition_LevelSequencePlayFinish:OnDestroy()
  if self.SequenceStopedHandle then
    self.SPSequenceSystem:UnRegisterSPSequenceStopedCallback(self.SequenceStopedHandle)
    self.SequenceStopedHandle = nil
  end
end

return lt_Common_Puzzle_Condition_LevelSequencePlayFinish
