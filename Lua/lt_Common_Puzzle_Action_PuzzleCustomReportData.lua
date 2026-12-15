local lt_Common_Puzzle_Action_PuzzleCustomReportData = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_PuzzleCustomReportData:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.PuzzleInstance = PuzzleInstance
end

function lt_Common_Puzzle_Action_PuzzleCustomReportData:Execute()
  if self.PuzzleInstance and self.PuzzleInstance.PuzzleManager then
    for InstanceID, PuzzleID in pairs(self.PuzzleInstance.PuzzleManager.DynamicInstanceID2PuzzleID) do
      if PuzzleID == self.PuzzleInstance.PuzzleID then
        self.PuzzleInstance.PuzzleManager.OnPuzzleCustomReportDataEvent:Broadcast(InstanceID)
        break
      end
    end
  end
end

return lt_Common_Puzzle_Action_PuzzleCustomReportData
