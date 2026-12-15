local ScenarioSimpleCameraPivotComponent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioTransitionComponentBase")

function ScenarioSimpleCameraPivotComponent:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  ScenarioSimpleCameraPivotComponent.Super.OnConstruct(self, ScenarioModule, ScenarioComponentExecutor)
  self.bDialogueCameraActive = false
  self.CameraPivotRelativeLocation = nil
end

function ScenarioSimpleCameraPivotComponent:ConfigTransitionInActions()
  local CustomRotator, OverrideRotator = self:GetCameraPivotRotator()
  self:AddAction(self.ActionEnum.ActivateDialogueCamera, {
    OriginTransform = self:GetCameraPivotTransform(),
    CustomRotator = CustomRotator,
    HalfStandHeight = self:GetTransitionInCameraHeight(),
    DefaultZoomPos = -1,
    OverrideRotator = OverrideRotator
  })
  self.bDialogueCameraActive = true
  self:UpdateDialogueCameraLoc()
end

function ScenarioSimpleCameraPivotComponent:ConfigTransitionOutActions()
  self:AddAction(self.ActionEnum.DeactivateDialogueCamera)
  self.bDialogueCameraActive = false
  local Player = self:GetPlayer()
  local ScenarioPlayerManager = Player and Player:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:ClearDialogueCameraPivotRelativeLocation(Player.ScenarioInstanceID)
  end
  self.CameraPivotRelativeLocation = nil
end

function ScenarioSimpleCameraPivotComponent:Tick(DeltaTime)
  ScenarioSimpleCameraPivotComponent.Super.Tick(self, DeltaTime)
end

function ScenarioSimpleCameraPivotComponent:IsNeedTick()
  return self.bDialogueCameraActive or self:HasPlayerStatusHandler()
end

function ScenarioSimpleCameraPivotComponent:EnablePlayerStatusHandler()
  local Player = self:GetPlayer()
  if not Player or not Player:GetEnableCameraPivot() then
    return false
  end
  return not self:HasCameraCurveInNode()
end

function ScenarioSimpleCameraPivotComponent:UpdateDialogueCameraLoc()
  if not self.bDialogueCameraActive then
    return
  end
  local Player = self:GetPlayer()
  if not Player then
    return
  end
  local ScenarioPlayerManager = Player:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if not self.CameraPivotRelativeLocation then
    local CameraPivotOffset = Player:GetTransitionInCameraPivotOffset()
    self.CameraPivotRelativeLocation = UE.FVector(tonumber(CameraPivotOffset.x) or 0, tonumber(CameraPivotOffset.y) or 0, tonumber(CameraPivotOffset.z) or 0)
  end
  ScenarioPlayerManager:SetDialogueCameraPivotRelativeLocation(Player.ScenarioInstanceID, self.CameraPivotRelativeLocation)
end

return ScenarioSimpleCameraPivotComponent
