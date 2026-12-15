local ScenarioCameraDollyComponent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioTransitionComponentBase")

function ScenarioCameraDollyComponent:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioCameraDollyComponent.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
end

function ScenarioCameraDollyComponent:ConfigTransitionInActions()
  self:AddAction(self.ActionEnum.ActivateOrbitalCamera, {
    CameraCurveID = self:GetCameraTransitionInCurveID(),
    BlendTime = 0.5
  })
end

function ScenarioCameraDollyComponent:ConfigTransitionOutActions()
  self:AddAction(self.ActionEnum.ActivateOrbitalCamera, {
    CameraCurveID = self:GetCameraTransitionOutCurveID(),
    BlendTime = 0
  })
  self:AddAction(self.ActionEnum.DeactivateOrbitalCamera, {
    bBlend = true,
    BlendTime = 0.5,
    BlendType = self:GetPlayer().CameraBlendMode.POVOnly_SnapShot
  })
end

function ScenarioCameraDollyComponent:EnablePlayerStatusHandler()
  local HaveTransitionInCurve = self:IsValidID(self:GetCameraTransitionInCurveID())
  local HaveTransitionOutCurve = self:IsValidID(self:GetCameraTransitionOutCurveID())
  local HaveCameraCurve = self:HasCameraCurveInNode()
  local Status = HaveTransitionInCurve and HaveTransitionOutCurve and HaveCameraCurve
  return Status
end

return ScenarioCameraDollyComponent
