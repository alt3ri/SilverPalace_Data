local ScenarioActionParallelOrbitalCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioActionBase")

function ScenarioActionParallelOrbitalCamera:Execute()
  local ScenarioMgr = self:GetPlayer():GetScenarioPlayerManager()
  if nil == ScenarioMgr then
    self:SetFinish()
    return
  end
  local ScenarioInstanceID = self:GetPlayer().ScenarioInstanceID
  if nil ~= self.Parameter and nil ~= self.Parameter.CameraCurveID and 0 ~= self.Parameter.CameraCurveID and nil ~= self.Parameter.BlendTime and nil ~= self.Parameter.BlendType then
    local bBlend = true
    local BlendTime = self.Parameter.BlendTime
    local BlendType = self.Parameter.BlendType
    local Player = self:GetPlayer()
    local ClapperTransform = _SP.TypeConversion.NewTransform(Player.ClapperPos, Player.ClapperRot)
    local CurveTime = ScenarioMgr:ActiveForbidInputOrbitalCameraByDT(ScenarioInstanceID, self.Parameter.CameraCurveID, ClapperTransform, 0, 100, false, true, bBlend, BlendTime, 1)
    if nil == CurveTime or CurveTime <= 0 then
      ScenarioMgr:DeactiveForbidInputOrbitalCamera(ScenarioInstanceID)
      self:SetFinish()
    else
      local POIFunc = self:GetPlayer().SwitchDisableStateCOneShotOut
      if nil ~= POIFunc then
        POIFunc(self:GetPlayer())
      end
      self:GetPlayer():OneShotOutPreStart(true)
      self:GetPlayer():OneShotOutEnd()
      ScenarioMgr:DeactiveForbidInputOrbitalCamera_WithBlendOutOverride(ScenarioInstanceID, BlendType, CurveTime)
      self:StartTimeoutTrigger(CurveTime)
    end
  else
    ScenarioMgr:DeactiveForbidInputOrbitalCamera(ScenarioInstanceID)
    self:SetFinish()
  end
end

return ScenarioActionParallelOrbitalCamera
