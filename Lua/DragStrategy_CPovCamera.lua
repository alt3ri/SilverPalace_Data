local DragStrategy_CPovCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategyBase")
local FloatClamp = _SP.BaseTypeUtil.FloatClamp
local FOV_REFERENCE_FPS = 30
DragStrategy_CPovCamera.bUseFastCoreTick = true

local function IntegrateFOVVelocity(Velocity, TargetVelocity, Rate, DeltaTime, Alpha)
  local Distance = TargetVelocity * DeltaTime + (Velocity - TargetVelocity) * Alpha / Rate
  return Velocity + (TargetVelocity - Velocity) * Alpha, Distance * FOV_REFERENCE_FPS
end

function DragStrategy_CPovCamera:OnInit()
  self.bDragRequiresPressedMouse = false
  self.bPressRightMouse = false
  self.bEnableMouseRight = self._context and self._context.bEnableCameraZoomFOV or false
  self.StartDrag = false
  self.bFOVActive = false
  self.ReleaseVelocity = 0
  self.FOV_DampK = 2.0
  self.FOV_Delta = 10
  self.Rot_MoveDelta = 0.03
  self.Hover_MoveDelta = self._context.Hover_MoveDelta or 0.005
  self.Rot_FollowSpeed = self._context.Rot_FollowSpeed or 2
  self.Rot_ReturnAccel = 20.0
  self.Rot_ReturnVelocity = 0
  self.Rot_ReturnDelta = 10
  self.CameraUIInputBlend = self._context.Camera_UIInputBlend
  self.TargetDeltaRot = UE.FRotator(0, 0, 0)
  self.CurrentDeltaRot = UE.FRotator(0, 0, 0)
  self.bIsHoverMode = false
end

function DragStrategy_CPovCamera:UpdateContext(context)
  self._context = context
  self.bEnableMouseRight = self._context and self._context.bEnableCameraZoomFOV or false
  if self.bBlendingOut or not self.bEnableMouseRight then
    self.bPressRightMouse = false
    self.PressVelocity = 0
    self.ReleaseVelocity = 0
  end
  self.bBlendingOut = false
  self.CameraUIInputBlend = self._context and self._context.Camera_UIInputBlend or false
  self:RefreshScenarioDialogueBindKeyState()
  if not self.bEnableMouseRight then
    self:UpdatePOVUIFOVActive(false)
  end
end

function DragStrategy_CPovCamera:OnDragStart(DelegateID, X, Y, Type)
  self.StartDrag = true
  self.bIsHoverMode = false
end

function DragStrategy_CPovCamera:OnDrag(DelegateID, X, Y, Type)
  if self.bBlendingOut then
    return
  end
  if self.bEnableMouseRight and self.bPressRightMouse then
    return
  end
  self.AxisDir = 1
  if Type == self.EDragReason.RightMouse then
    return
  elseif Type == self.EDragReason.HoverMouse then
    self.bIsHoverMode = true
    self.bPressRightMouse = false
    self.AxisDir = -1
  end
  local ScenarioUISys = self._dialogue.ParentSubModule.SubSystems.ScenarioUISys
  if nil == ScenarioUISys then
    return
  end
  ScenarioUISys:MoveCrosshair(X, -Y)
  local scenarioSys = self._dialogue.ParentSubModule.SubSystems.ScenarioSys
  if nil == scenarioSys then
    return
  end
  local playerManager = scenarioSys:GetScenarioPlayerManager()
  if nil == playerManager or nil == scenarioSys.OnlyPlayingPlayer or nil == self._context then
    return
  end
  if false == ScenarioUISys:IsGamepadCrosshairSnapped() then
    if Type == self.EDragReason.Key then
      local delta = Type == self.EDragReason.HoverMouse and self.Hover_MoveDelta or self.Rot_MoveDelta
      self.TargetDeltaRot.Pitch = FloatClamp(self.TargetDeltaRot.Pitch + -Y * delta * self.AxisDir, self._context.CameraPOVPitchLimitRange.x, self._context.CameraPOVPitchLimitRange.y)
      self.TargetDeltaRot.Yaw = FloatClamp(self.TargetDeltaRot.Yaw + X * delta * self.AxisDir, self._context.CameraPOVYawLimitRange.x, self._context.CameraPOVYawLimitRange.y)
    else
      local delta = Type == self.EDragReason.HoverMouse and self.Hover_MoveDelta or self.Rot_MoveDelta
      self.TargetDeltaRot.Pitch = FloatClamp(self.TargetDeltaRot.Pitch + Y * delta * self.AxisDir, self._context.CameraPOVPitchLimitRange.x, self._context.CameraPOVPitchLimitRange.y)
      self.TargetDeltaRot.Yaw = FloatClamp(self.TargetDeltaRot.Yaw + -X * delta * self.AxisDir, self._context.CameraPOVYawLimitRange.x, self._context.CameraPOVYawLimitRange.y)
    end
  end
end

function DragStrategy_CPovCamera:OnDragEnd(DelegateID, X, Y, Type)
  self.StartDrag = false
  self.Rot_ReturnVelocity = 0
end

function DragStrategy_CPovCamera:OnRightMouseStart(DelegateID, X, Y, Type)
  if not self.bEnableMouseRight or self.bBlendingOut then
    return
  end
  if Type == self.EDragReason.RightMouse or Type == self.EDragReason.Touch then
    self.bPressRightMouse = true
    self.ReleaseVelocity = 0
    local ScenarioUISys = self._dialogue.ParentSubModule.SubSystems.ScenarioUISys
    if ScenarioUISys then
      ScenarioUISys:HidePOVStateCursor()
    end
  end
end

function DragStrategy_CPovCamera:OnRightMouseEnd(DelegateID, X, Y, Type)
  if Type == self.EDragReason.RightMouse or Type == self.EDragReason.Touch then
    self.bPressRightMouse = false
    local ScenarioUISys = self._dialogue.ParentSubModule.SubSystems.ScenarioUISys
    if ScenarioUISys then
      ScenarioUISys:ShowPOVStateCursor()
    end
  end
end

function DragStrategy_CPovCamera:UpdatePOVUIFOVActive(bFOVActive)
  bFOVActive = true == bFOVActive
  if self.bFOVActive == bFOVActive then
    return
  end
  self.bFOVActive = bFOVActive
  local ScenarioUISys = self._dialogue and self._dialogue.ParentSubModule and self._dialogue.ParentSubModule.SubSystems and self._dialogue.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.SetPOVUIHiddenByFOV then
    ScenarioUISys:SetPOVUIHiddenByFOV(bFOVActive)
  end
end

function DragStrategy_CPovCamera:RefreshScenarioDialogueBindKeyState()
  local ScenarioUISys = self._dialogue and self._dialogue.ParentSubModule and self._dialogue.ParentSubModule.SubSystems and self._dialogue.ParentSubModule.SubSystems.ScenarioUISys
  if not (ScenarioUISys and ScenarioUISys.GetScenarioDialogue) or type(ScenarioUISys.GetScenarioDialogue) ~= "function" then
    return
  end
  local ScenarioDialogue = ScenarioUISys:GetScenarioDialogue(ScenarioUISys.nowScenarioType)
  if not (ScenarioDialogue and ScenarioDialogue.RefreshBindKeyState) or "function" ~= type(ScenarioDialogue.RefreshBindKeyState) then
    return
  end
  ScenarioDialogue:RefreshBindKeyState()
end

function DragStrategy_CPovCamera:OnCoreTick(DeltaTime)
  if DeltaTime <= 0 then
    return
  end
  local scenarioSys = self._dialogue.ParentSubModule.SubSystems.ScenarioSys
  if nil == scenarioSys then
    return
  end
  local playerManager = scenarioSys:GetScenarioPlayerManager()
  if nil == playerManager or nil == scenarioSys.OnlyPlayingPlayer or nil == self._context then
    return
  end
  local ScenarioUISys = self._dialogue.ParentSubModule.SubSystems.ScenarioUISys
  if nil == ScenarioUISys then
    return
  end
  if not self.bBlendingOut and ScenarioUISys:IsGamepadCrosshairSnapped() == false then
    local alpha = 1 - math.exp(-self.Rot_FollowSpeed * DeltaTime)
    self.CurrentDeltaRot.Pitch = self.CurrentDeltaRot.Pitch + (self.TargetDeltaRot.Pitch - self.CurrentDeltaRot.Pitch) * alpha
    self.CurrentDeltaRot.Yaw = self.CurrentDeltaRot.Yaw + (self.TargetDeltaRot.Yaw - self.CurrentDeltaRot.Yaw) * alpha
    playerManager:SetAdditionDeltaRotationAngle(scenarioSys.OnlyPlayingPlayer.ScenarioInstanceID, self.CurrentDeltaRot)
  end
  self.CurrentDeltaFov = self.CurrentDeltaFov or 0
  self.PressVelocity = self.PressVelocity or 0
  self.ReleaseVelocity = self.ReleaseVelocity or 0
  local InstanceID = scenarioSys.OnlyPlayingPlayer.ScenarioInstanceID
  local dampRate = self.FOV_DampK * self.FOV_Delta
  local dampAlpha = 1 - math.exp(-dampRate * DeltaTime)
  if self.bEnableMouseRight and self.bPressRightMouse then
    local FOV_Sensitivity = self._context.FOV_Sensitivity
    local FOV_MinFov = self._context.FOV_MinFov
    local FOV_Distance
    self.PressVelocity, FOV_Distance = IntegrateFOVVelocity(self.PressVelocity, FOV_Sensitivity, dampRate, DeltaTime, dampAlpha)
    self.CurrentDeltaFov = math.max(self.CurrentDeltaFov - FOV_Distance, FOV_MinFov)
    playerManager:SetAdditionDeltaFOV(InstanceID, self.CurrentDeltaFov)
  elseif self.CurrentDeltaFov < 0 then
    local FOV_ReturnSpeed = self._context.FOV_Sensitivity * 2
    local FOV_Distance
    self.ReleaseVelocity, FOV_Distance = IntegrateFOVVelocity(self.ReleaseVelocity, FOV_ReturnSpeed, dampRate, DeltaTime, dampAlpha)
    self.CurrentDeltaFov = math.min(self.CurrentDeltaFov + FOV_Distance, 0)
    if self.CurrentDeltaFov >= 0 then
      self.CurrentDeltaFov = 0
      self.PressVelocity = 0
      self.ReleaseVelocity = 0
    end
    playerManager:SetAdditionDeltaFOV(InstanceID, self.CurrentDeltaFov)
  end
  self:UpdatePOVUIFOVActive(self.bEnableMouseRight and (self.bPressRightMouse or self.CurrentDeltaFov < 0))
  if self.bBlendingOut then
    if self.CameraUIInputBlend then
      self.BlendOutElapsed = self.BlendOutElapsed + DeltaTime
      local number = math.min(self.BlendOutElapsed / self.BlendOutTime, 1)
      local alpha = 1 - math.exp(-self.Rot_FollowSpeed * DeltaTime)
      self.CurrentDeltaRot.Pitch = self.CurrentDeltaRot.Pitch + (0 - self.CurrentDeltaRot.Pitch) * alpha
      self.CurrentDeltaRot.Yaw = self.CurrentDeltaRot.Yaw + (0 - self.CurrentDeltaRot.Yaw) * alpha
      playerManager:SetAdditionDeltaRotationAngle(InstanceID, self.CurrentDeltaRot)
      self.CurrentDeltaFov = (self.CurrentDeltaFov or 0) + (0 - (self.CurrentDeltaFov or 0)) * alpha
      playerManager:SetAdditionDeltaFOV(InstanceID, self.CurrentDeltaFov)
      if number >= 1 and self.bBlendingOut then
        self.bBlendingOut = false
        self.CurrentDeltaRot = UE.FRotator(0, 0, 0)
        self.CurrentDeltaFov = 0
        self.TargetDeltaRot = UE.FRotator(0, 0, 0)
        self._dialogue:FinishBlendOut()
      end
    else
      self.bBlendingOut = false
      self.CurrentDeltaRot = UE.FRotator(0, 0, 0)
      self.CurrentDeltaFov = 0
      self.TargetDeltaRot = UE.FRotator(0, 0, 0)
      playerManager:SetAdditionDeltaRotationAngle(InstanceID, self.CurrentDeltaRot)
      playerManager:SetAdditionDeltaFOV(InstanceID, self.CurrentDeltaFov)
      self._dialogue:FinishBlendOut()
      self.bBlendingOut = false
      self.CameraUIInputBlend = true
    end
  end
end

function DragStrategy_CPovCamera:OnReset()
  self.bBlendingOut = false
  local scenarioSys = self._dialogue and self._dialogue.ParentSubModule and self._dialogue.ParentSubModule.SubSystems and self._dialogue.ParentSubModule.SubSystems.ScenarioSys
  if nil == scenarioSys then
    return
  end
  local playerManager = scenarioSys:GetScenarioPlayerManager()
  if nil == playerManager or nil == scenarioSys.OnlyPlayingPlayer or nil == self._context then
    return
  end
  self.CurrentDeltaRot.Pitch = 0
  self.CurrentDeltaRot.Yaw = 0
  playerManager:SetAdditionDeltaRotationAngle(scenarioSys.OnlyPlayingPlayer.ScenarioInstanceID, self.CurrentDeltaRot)
  self.CurrentDeltaFov = 0
  self.PressVelocity = 0
  self.ReleaseVelocity = 0
  self.bPressRightMouse = false
  playerManager:SetAdditionDeltaFOV(scenarioSys.OnlyPlayingPlayer.ScenarioInstanceID, self.CurrentDeltaFov)
end

function DragStrategy_CPovCamera:OnProactiveReset()
  self.bEnableMouseRight = false
  self.bPressRightMouse = false
  self.PressVelocity = 0
  self.ReleaseVelocity = 0
  self:UpdatePOVUIFOVActive(false)
  local scenarioSys = self._dialogue and self._dialogue.ParentSubModule and self._dialogue.ParentSubModule.SubSystems and self._dialogue.ParentSubModule.SubSystems.ScenarioSys
  if nil == scenarioSys then
    return
  end
  local playerManager = scenarioSys:GetScenarioPlayerManager()
  if nil == playerManager or nil == scenarioSys.OnlyPlayingPlayer or nil == self._context then
    return
  end
  local ScenarioConfig = _SP.DataManager.DBConfig.TableType.C_ScenarioConfig
  local CameraPOV_BlendOutTime = tonumber(_SP.DataManager:GetTablePairValue(ScenarioConfig, "CameraPOV_BlendOutTime")) or 1
  self.BlendOutElapsed = 0
  self.BlendOutTime = CameraPOV_BlendOutTime
  self.bBlendingOut = true
  self.CurrentDeltaRot = self.CurrentDeltaRot or UE.FRotator(0, 0, 0)
  self.CurrentDeltaFov = self.CurrentDeltaFov or 0
end

return DragStrategy_CPovCamera
