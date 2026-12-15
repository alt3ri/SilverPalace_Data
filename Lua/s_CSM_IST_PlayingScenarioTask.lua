local PreInteractiveTaskBase = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IS_PreInteractiveTaskBase")
local PlayingScenarioTask = _SP.LuaClass(PreInteractiveTaskBase)

function PlayingScenarioTask:OnConstruct(InSystem, InPipeline)
  PlayingScenarioTask.Super.OnConstruct(self, InSystem, InPipeline)
  self.Name = "PlayingScenario"
  if not self.InteractiveSystem then
    _SP.Logger.LogError("PlayingScenarioTask:OnConstruct InteractiveSystem is nil")
  end
  local ScenarioModule = self.InteractiveSystem and self.InteractiveSystem:GetOtherSubModule("ScenarioModule") or nil
  if not ScenarioModule then
    _SP.Logger.LogError("PlayingScenarioTask:OnConstruct ScenarioModule is nil")
  end
  self.ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys") or nil
  if not self.ScenarioSys then
    _SP.Logger.LogError("PlayingScenarioTask:OnConstruct ScenarioSys is nil")
  end
  self.InteractingSubModule = self.InteractiveSystem and self.InteractiveSystem:GetOtherSubModule("InteractingObjectSubModule") or nil
  if not self.InteractingSubModule then
    _SP.Logger.LogError("PlayingScenarioTask:OnConstruct InteractingObjectSubModule is nil")
  end
  self.bFinished = false
  self.CallbackGeneration = 0
  self.ActiveCallbackGeneration = nil
  self.PendingScenarioID = nil
  if InPipeline then
    self.PendingScenarioID = InPipeline:ConsumeTaskBootParam("PlayingScenario", "ScenarioID")
    _SP.Logger.LogFormat("PlayingScenarioTask:OnConstruct consumed PendingScenarioID=%s", tostring(self.PendingScenarioID))
  else
    _SP.Logger.LogError("PlayingScenarioTask:OnConstruct InPipeline is nil, cannot consume ScenarioID")
  end
end

function PlayingScenarioTask:ShouldRun()
  local bRun = self.PendingScenarioID ~= nil and self.PendingScenarioID > 0
  _SP.Logger.LogFormat("PlayingScenarioTask:ShouldRun result=%s PendingScenarioID=%s", tostring(bRun), tostring(self.PendingScenarioID))
  return bRun
end

function PlayingScenarioTask:OnStart()
  _SP.Logger.LogFormat("PlayingScenarioTask:OnStart ScenarioID=%s", tostring(self.PendingScenarioID))
  self.bFinished = false
  if not self.ScenarioSys then
    _SP.Logger.LogError("PlayingScenarioTask:OnStart ScenarioSys is nil, mark finished")
    self.bFinished = true
    return
  end
  if not self.InteractiveSystem then
    _SP.Logger.LogError("PlayingScenarioTask:OnStart InteractiveSystem is nil, mark finished")
    self.bFinished = true
    return
  end
  local PlotHandle = -1
  local Transform
  if self.InteractingSubModule then
    local InstanceID = self.InteractiveSystem.ActiveBeInteractorInstanceID
    local PlotActorInstanceID = self.InteractingSubModule:GetInteractingObjectPlotActorInstanceID(InstanceID)
    if PlotActorInstanceID then
      PlotHandle = PlotActorInstanceID
      Transform = self.InteractingSubModule:GetInteractingObjectTransform(InstanceID)
    else
      _SP.Logger.LogWarn(string.format("PlayingScenarioTask:OnStart InteractingObjectActor missing or not AInteractingPlotActor, ID=%s", tostring(InstanceID)))
    end
  else
    _SP.Logger.LogWarn("PlayingScenarioTask:OnStart InteractingSubModule is nil, PlotHandle/Transform unavailable")
  end
  self.CallbackGeneration = self.CallbackGeneration + 1
  local CallbackGeneration = self.CallbackGeneration
  self.ActiveCallbackGeneration = CallbackGeneration
  local PlayerParams = {}
  PlayerParams.ScenarioInstanceIDs = {
    self.PendingScenarioID
  }
  PlayerParams.LuaObj = self
  
  function PlayerParams.LuaCallBack(Task)
    Task:OnScenarioPlayEnd(CallbackGeneration)
  end
  
  PlayerParams.PlayReason = "InteractiveSystem"
  PlayerParams.PlotActorHandles = {PlotHandle}
  PlayerParams.InteractionTransform = Transform
  PlayerParams.PrepareCompletionTime = 0
  self.ScenarioSys:ControllerPlay(PlayerParams)
  _SP.Logger.LogFormat("PlayingScenarioTask:OnStart ControllerPlay invoked, PlotHandle=%d", PlotHandle)
end

function PlayingScenarioTask:OnScenarioPlayEnd(CallbackGeneration)
  if self.ActiveCallbackGeneration ~= CallbackGeneration then
    _SP.Logger.LogFormat("PlayingScenarioTask:OnScenarioPlayEnd stale callback ignored, Generation=%s", tostring(CallbackGeneration))
    return
  end
  _SP.Logger.Log("PlayingScenarioTask:OnScenarioPlayEnd")
  self.ActiveCallbackGeneration = nil
  self.bFinished = true
end

function PlayingScenarioTask:IsFinished()
  return self.bFinished == true
end

function PlayingScenarioTask:OnFinish()
  _SP.Logger.Log("PlayingScenarioTask:OnFinish")
  self.ActiveCallbackGeneration = nil
  self.bFinished = true
end

return PlayingScenarioTask
