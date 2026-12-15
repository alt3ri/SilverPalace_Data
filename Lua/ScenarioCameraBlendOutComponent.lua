local ScenarioCameraBlendOutComponent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioTransitionComponentBase")

function ScenarioCameraBlendOutComponent:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioCameraBlendOutComponent.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
end

function ScenarioCameraBlendOutComponent:ConfigTransitionInActions()
end

function ScenarioCameraBlendOutComponent:ConfigTransitionOutActions()
  self:AddAction(self.ActionEnum.ParallelOrbitalCamera, {
    CameraCurveID = self:GetCameraTransitionOutCurveID(),
    BlendTime = 0.5,
    BlendType = self:GetPlayer().CameraBlendMode.POVOnly
  })
end

return ScenarioCameraBlendOutComponent
