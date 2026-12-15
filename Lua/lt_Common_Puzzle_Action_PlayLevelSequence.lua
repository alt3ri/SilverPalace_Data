local lt_Common_Puzzle_Action_PlayLevelSequence = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_PlayLevelSequence:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.PlaySequenceID = ActionData.PlaySequenceID
  self.bNeedMoveToAnchor = ActionData.bNeedMoveToAnchor
  local SPSequenceManager = self.PuzzleInstance.PuzzleManager:GetOtherSubModule("SPSequenceManager")
  if SPSequenceManager then
    self.SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  end
end

function lt_Common_Puzzle_Action_PlayLevelSequence:Execute()
  if tonumber(self.PlaySequenceID) and tonumber(self.PlaySequenceID) > 0 and self.SPSequenceSystem then
    local Handle = self:GetHandle()
    if nil == Handle then
      return
    end
    local Actor = Handle.StateFlowItem and Handle.StateFlowItem.InteractingObjectActor
    if not Actor then
      _SP.Logger.LogWarn("lt_Common_Puzzle_Action_PlayLevelSequence:Execute, Invalid Actor")
      return
    end
    if Actor:IsA(UE.AInteractingLevelSequenceActor.StaticClass()) then
      self.SPSequenceSystem:StopSPSequence(Actor.PlayingSequenceID)
      self.PuzzleInstance:SetPlayingSeqenceID(self.PlaySequenceID)
      if self.bNeedMoveToAnchor == true then
        local Loc = Actor:K2_GetActorLocation()
        local Rot = Actor:K2_GetActorRotation()
        self.SPSequenceSystem:PlaySPSequence(self.PlaySequenceID, Loc, Rot)
      else
        self.SPSequenceSystem:PlaySPSequence(self.PlaySequenceID)
      end
      Actor.PlayingSequenceID = self.PlaySequenceID
    end
  end
end

return lt_Common_Puzzle_Action_PlayLevelSequence
