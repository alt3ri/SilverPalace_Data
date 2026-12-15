local Player = require("Module.CommonSubModule.SubModule_Scenario.ModuleSystem.Component.ScenarioComponentExecutor").Player
local lt_Common_Puzzle_Action_PlayScenarioWithParam = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")

function lt_Common_Puzzle_Action_PlayScenarioWithParam:OnConstruct(PuzzleInstance, PuzzleObject, ActionData)
  self.ScenarioID = ActionData.PlayScenarioID
end

function lt_Common_Puzzle_Action_PlayScenarioWithParam:Execute()
  local ScenarioSubModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if nil == ScenarioSubModule then
    _SP.Logger.LogWarn(string.format("lt_Common_Puzzle_Action_PlayScenarioWithParam:Execute, ScenarioSubModule is nil"))
    return
  end
  local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  if nil == ScenarioSystem then
    _SP.Logger.LogWarn(string.format("lt_Common_Puzzle_Action_PlayScenarioWithParam:Execute, ScenarioSystem is nil"))
    return
  end
  local Handle = self:GetHandle()
  if nil == Handle then
    return
  end
  local Actor = Handle.StateFlowItem and Handle.StateFlowItem.InteractingObjectActor
  if not Actor then
    _SP.Logger.LogWarn("lt_Common_Puzzle_Action_PlayScenarioWithParam:Execute, Invalid Actor")
    return
  end
  if Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    _SP.Logger.Log(string.format("lt_Common_Puzzle_Action_PlayScenarioWithParam:Execute, PlotActorHandles:[%d], ScenarioID:[%d]", Actor.PlotActorInstanceID, self.ScenarioID))
    local PuzzleRuleProcessor = self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
    if PuzzleRuleProcessor then
      if PuzzleRuleProcessor:ShouldSuppressScenarioPlayback(self.PuzzleInstance.InstanceUID, self.ScenarioID, "PuzzleAction_PlayScenarioWithParam") then
        return
      end
      PuzzleRuleProcessor:RegisterPlayingScenario(self.PuzzleInstance.InstanceUID, self.ScenarioID)
    end
    local ActorTransformUE = Handle.StateFlowItem.SpawnTransform
    local PlayerParams = ScenarioSystem:GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {
      self.ScenarioID
    }
    PlayerParams.PlayReason = "PuzzleAction_PlayScenarioWithParam"
    PlayerParams.bAllowCPlotActorReplace = true
    PlayerParams.PlotActorHandles = {
      Actor.PlotActorInstanceID
    }
    PlayerParams.PlotActorSlots = {1}
    PlayerParams.OverrideClapperPos = _SP.TypeConversion.toLuaVector(ActorTransformUE.Translation)
    PlayerParams.OverrideClapperRot = _SP.TypeConversion.toLuaRotator(ActorTransformUE.Rotation:ToRotator())
    _SP.Logger.Log(string.format("lt_Common_Puzzle_Action_PlayScenarioWithParam:Pos,x:[%s],y:[%s],z:[%s]", PlayerParams.OverrideClapperPos.x, PlayerParams.OverrideClapperPos.y, PlayerParams.OverrideClapperPos.z))
    _SP.Logger.Log(string.format("lt_Common_Puzzle_Action_PlayScenarioWithParam:Rot,pitch:[%s],yaw:[%s],roll:[%s]", PlayerParams.OverrideClapperRot.pitch, PlayerParams.OverrideClapperRot.yaw, PlayerParams.OverrideClapperRot.roll))
    ScenarioSystem:ControllerPlay(PlayerParams)
  else
    _SP.Logger.Log(string.format("lt_Common_Puzzle_Action_PlayScenarioWithParam:Execute, is not a AInteractingPlotActor"))
  end
end

return lt_Common_Puzzle_Action_PlayScenarioWithParam
