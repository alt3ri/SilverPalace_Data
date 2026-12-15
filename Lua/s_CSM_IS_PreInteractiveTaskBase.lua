local PreInteractiveTaskBase = _SP.LuaClass()

function PreInteractiveTaskBase:OnConstruct(InSystem, InPipeline)
  self.InteractiveSystem = InSystem
  self.Pipeline = InPipeline
  self.Name = self.Name or ""
end

function PreInteractiveTaskBase:ShouldRun()
  return true
end

function PreInteractiveTaskBase:OnStart()
end

function PreInteractiveTaskBase:Update(DeltaTime)
end

function PreInteractiveTaskBase:IsFinished()
  return false
end

function PreInteractiveTaskBase:OnFinish()
end

return PreInteractiveTaskBase
