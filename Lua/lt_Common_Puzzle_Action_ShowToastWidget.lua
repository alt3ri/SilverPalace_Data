local lt_Common_Puzzle_Action_ShowToastWidget = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_ShowToastWidget:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.bShowUI = ConditionData.bShowUI
  self.TransIndex = ConditionData.TransIndex
end

function lt_Common_Puzzle_Action_ShowToastWidget:Execute()
  local PuzzleDataSystem = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleDataSystem
  if self.PuzzleInstance and PuzzleDataSystem then
    PuzzleDataSystem:SetTipWidget(self.PuzzleInstance.InstanceUID, self.bShowUI, self.TransIndex)
  end
end

return lt_Common_Puzzle_Action_ShowToastWidget
