local lt_Common_Puzzle_Action_Countdown = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_Countdown:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.CountdownTime = ConditionData.CountdownTime
  self.bShowUI = ConditionData.bShowUI
end

function lt_Common_Puzzle_Action_Countdown:Execute()
  local PuzzleDataSystem = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleDataSystem
  if self.PuzzleInstance and PuzzleDataSystem then
    PuzzleDataSystem:RefreshTimer(self.PuzzleInstance.InstanceUID, self.CountdownTime, self.bShowUI)
  end
end

return lt_Common_Puzzle_Action_Countdown
