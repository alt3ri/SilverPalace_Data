local ScenarioActionDeactivateOrbitalCameraCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionDeactivateOrbitalCameraCamera:Execute()
  local ScenarioMgr = self:GetPlayer():GetScenarioPlayerManager()
  if nil == ScenarioMgr then
    self:SetFinish()
    return
  end
  local ScenarioInstanceID = self:GetPlayer().ScenarioInstanceID
  if nil ~= self.Parameter and self.Parameter.bBlend == true and nil ~= self.Parameter.BlendTime and nil ~= self.Parameter.BlendType then
    local BlendTime = self.Parameter.BlendTime
    local BlendType = self.Parameter.BlendType
    ScenarioMgr:DeactiveForbidInputOrbitalCamera_WithBlendOutOverride(ScenarioInstanceID, BlendType, BlendTime)
    self:StartTimeoutTrigger(BlendTime)
  else
    ScenarioMgr:DeactiveForbidInputOrbitalCamera(ScenarioInstanceID)
    self:SetFinish()
  end
end

return ScenarioActionDeactivateOrbitalCameraCamera
