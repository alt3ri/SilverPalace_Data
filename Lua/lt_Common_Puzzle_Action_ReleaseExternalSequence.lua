local lt_Common_Puzzle_Action_ReleaseExternalSequence = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_ReleaseExternalSequence:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.SequenceID = ActionData.SequenceID
end

function lt_Common_Puzzle_Action_ReleaseExternalSequence:Execute()
  local SequenceID = tonumber(self.SequenceID)
  if nil == SequenceID or SequenceID <= 0 then
    _SP.Logger.LogWarn("lt_Common_Puzzle_Action_ReleaseExternalSequence:Execute, Invalid SequenceID: %s", tostring(self.SequenceID))
    return
  end
  local SPSequenceManager = self.PuzzleInstance.PuzzleManager:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager and SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  if nil == SPSequenceSystem then
    _SP.Logger.LogWarn("lt_Common_Puzzle_Action_ReleaseExternalSequence:Execute, SPSequenceManager system is unavailable, SequenceID: %s", tostring(SequenceID))
    return
  end
  SPSequenceSystem:UnLoadSPSequence(SequenceID)
end

return lt_Common_Puzzle_Action_ReleaseExternalSequence
