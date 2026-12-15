local ScenarioCameraDefaultComponent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioTransitionComponentBase")

function ScenarioCameraDefaultComponent:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioCameraDefaultComponent.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
end

function ScenarioCameraDefaultComponent:ConfigTransitionInActions()
end

function ScenarioCameraDefaultComponent:ConfigTransitionOutActions()
  self:AddAction(self.ActionEnum.DeactivateOrbitalCamera, {bBlend = false})
end

function ScenarioCameraDefaultComponent:EnablePlayerStatusHandler()
  local NotHaveTransitionInCurve = not self:IsValidID(self:GetCameraTransitionInCurveID())
  local NotHaveTransitionOutCurve = not self:IsValidID(self:GetCameraTransitionOutCurveID())
  local HaveCameraCurve = self:HasCameraCurveInNode()
  local Status = NotHaveTransitionInCurve and NotHaveTransitionOutCurve and HaveCameraCurve
  return Status
end

return ScenarioCameraDefaultComponent
