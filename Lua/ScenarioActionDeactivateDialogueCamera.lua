local ScenarioActionDeactivateDialogueCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionDeactivateDialogueCamera:Execute()
  self:SetFinish()
  local ScenarioMgr = self:GetPlayer():GetScenarioPlayerManager()
  if nil == ScenarioMgr then
    return
  end
  ScenarioMgr:DeactivateDialogueCamera(self:GetPlayer().ScenarioInstanceID)
end

return ScenarioActionDeactivateDialogueCamera
