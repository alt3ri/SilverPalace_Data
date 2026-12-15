local ScenarioPlayerBindingComponent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioTransitionComponentBase")

function ScenarioPlayerBindingComponent:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioPlayerBindingComponent.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
end

function ScenarioPlayerBindingComponent:ConfigTransitionInActions()
  self:AddAction(self.ActionEnum.RequestPlayerBinding)
end

function ScenarioPlayerBindingComponent:ConfigTransitionOutActions()
  self:AddAction(self.ActionEnum.RequestPlayerExitBinding)
end

return ScenarioPlayerBindingComponent
