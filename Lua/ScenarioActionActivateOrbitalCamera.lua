local ScenarioActionActivateOrbitalCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionActivateOrbitalCamera:Execute()
  local Player = self:GetPlayer()
  local ScenarioMgr = Player:GetScenarioPlayerManager()
  if nil == ScenarioMgr then
    self:SetFinish()
    return
  end
  if nil ~= self.Parameter and nil ~= self.Parameter.CameraCurveID and 0 ~= self.Parameter.CameraCurveID and nil ~= self.Parameter.BlendTime then
    local bBlend = true
    local BlendTime = self.Parameter.BlendTime
    local ScenarioInstanceID = Player.ScenarioInstanceID
    local ClapperTransform = _SP.TypeConversion.NewTransform(Player.ClapperPos, Player.ClapperRot)
    local CurveTime = ScenarioMgr:ActiveForbidInputOrbitalCameraByDT(ScenarioInstanceID, self.Parameter.CameraCurveID, ClapperTransform, 0, 100, false, true, bBlend, BlendTime, 1)
    if nil == CurveTime or CurveTime <= 0 then
      self:SetFinish()
    else
      self:StartTimeoutTrigger(CurveTime)
    end
  else
    self:SetFinish()
  end
end

return ScenarioActionActivateOrbitalCamera
