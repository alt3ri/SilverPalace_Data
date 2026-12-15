local ScenarioCameraPivotComponent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioTransitionComponentBase")

function ScenarioCameraPivotComponent:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioCameraPivotComponent.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
end

function ScenarioCameraPivotComponent:ConfigTransitionInActions()
  local CustomRotator, OverrideRotator = self:GetCameraPivotRotator()
  self:AddAction(self.ActionEnum.ActivateDialogueCamera, {
    OriginTransform = self:GetCameraPivotTransform(),
    CustomRotator = CustomRotator,
    HalfStandHeight = self:GetTransitionInCameraHeight(),
    DefaultZoomPos = -1,
    OverrideRotator = OverrideRotator
  })
end

function ScenarioCameraPivotComponent:ConfigTransitionOutActions()
  self:AddAction(self.ActionEnum.DeactivateDialogueCamera)
end

function ScenarioCameraPivotComponent:EnablePlayerStatusHandler()
  if self:GetDisablePivotCamera() then
    return false
  end
  local NotHaveTransitionInCurve = not self:IsValidID(self:GetCameraTransitionInCurveID())
  local NotHaveTransitionOutCurve = not self:IsValidID(self:GetCameraTransitionOutCurveID())
  local NotHaveCameraCurve = not self:HasCameraCurveInNode()
  local Status = NotHaveTransitionInCurve and NotHaveTransitionOutCurve and NotHaveCameraCurve
  return Status
end

return ScenarioCameraPivotComponent
