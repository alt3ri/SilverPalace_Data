local lt_Common_Puzzle_Action_PlayScenario = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_PlayScenario:OnConstruct(PuzzleInstance, PuzzleObject)
  self.ScenarioID = nil
  local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
  if ScenarioSubModule then
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  end
end

function lt_Common_Puzzle_Action_PlayScenario:Execute()
  if self.ScenarioID ~= nil and nil ~= self.ScenarioSystem then
    _SP.Logger.Log(string.format("lt_Common_Puzzle_Action_PlayScenario:ScenarioID:[%d]", self.ScenarioID))
    local PuzzleRuleProcessor = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
    if PuzzleRuleProcessor then
      PuzzleRuleProcessor:RegisterPlayingScenario(self.PuzzleInstance.InstanceUID, self.ScenarioID)
    end
    local PlayerParams = self.ScenarioSystem.GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {
      self.ScenarioID
    }
    PlayerParams.PlayReason = "PuzzleAction_PlayScenario"
    self.ScenarioSystem:ControllerPlay(PlayerParams)
  end
end

return lt_Common_Puzzle_Action_PlayScenario
