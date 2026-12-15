local ScenarioActionActivateDialogueCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionActivateDialogueCamera:Execute()
  self:SetFinish()
  local ScenarioMgr = self:GetPlayer():GetScenarioPlayerManager()
  if nil == ScenarioMgr then
    return
  end
  if nil ~= self.Parameter and nil ~= self.Parameter.OriginTransform and nil ~= self.Parameter.CustomRotator and nil ~= self.Parameter.HalfStandHeight and nil ~= self.Parameter.DefaultZoomPos and nil ~= self.Parameter.OverrideRotator then
    local ScenarioInstanceID = self:GetPlayer().ScenarioInstanceID
    ScenarioMgr:ActivateDialogueCamera(ScenarioInstanceID, self.Parameter.OriginTransform, self.Parameter.CustomRotator, self.Parameter.HalfStandHeight, self.Parameter.DefaultZoomPos, self.Parameter.OverrideRotator)
  end
end

return ScenarioActionActivateDialogueCamera
