local ScenarioPlayerManagerBase = _SP.LuaClass()

function ScenarioPlayerManagerBase:OnConstruct(ScenarioModule)
  self.ScenarioSystem = ScenarioModule.SubSystems.ScenarioSys
end

function ScenarioPlayerManagerBase:OnInitialize()
end

function ScenarioPlayerManagerBase:OnClear()
  self.ScenarioSystem = nil
end

function ScenarioPlayerManagerBase:OnCoreTick(DeltaTime)
end

function ScenarioPlayerManagerBase:Play(ScenarioInstanceID)
end

return ScenarioPlayerManagerBase
