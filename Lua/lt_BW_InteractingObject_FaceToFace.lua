local lt_BW_InteractingObject_FaceToFace = {}
lt_BW_InteractingObject_FaceToFace.__index = lt_BW_InteractingObject_FaceToFace
local DEFAULT_NPC_ANGLE_EPSILON = 0.1
local DEFAULT_NPC_ROTATE_ACTION_L = "RotateInPlace_L"
local DEFAULT_NPC_ROTATE_ACTION_R = "RotateInPlace_R"

local function NormalizeDeltaYaw(Angle)
  while Angle > 180 do
    Angle = Angle - 360
  end
  while Angle < -180 do
    Angle = Angle + 360
  end
  return Angle
end

function lt_BW_InteractingObject_FaceToFace.New(Params)
  if type(Params) ~= "table" then
    _SP.Logger.LogWarn("[InteractingObjectFaceToFace] New invalid params table")
    return nil
  end
  if Params.InteractingObjectSubModule == nil or nil == Params.InstanceID then
    _SP.Logger.LogWarn("[InteractingObjectFaceToFace] New invalid params, InteractingObjectSubModule/InstanceID is nil")
    return nil
  end
  local self = setmetatable({}, lt_BW_InteractingObject_FaceToFace)
  self.Params = Params
  self.InteractingObjectSubModule = Params.InteractingObjectSubModule
  self.InstanceID = Params.InstanceID
  self.LogTag = string.format("[FaceToFace:%s]", tostring(Params.LogTag or "Unknown"))
  self.NPCRotateLimit = tonumber(Params.NPCRotateLimit) or DEFAULT_NPC_ANGLE_EPSILON
  self.NPCRotateTime = tonumber(Params.NPCRotateTime) or 1
  self.NPCRotateBlendIn = tonumber(Params.NPCRotateBlendIn) or 0.25
  self.NPCRotateBlendOut = tonumber(Params.NPCRotateBlendOut) or 0.25
  self.NPCRotateBodyState = Params.NPCRotateBodyState
  self.PlayerRotateSource = Params.PlayerRotateSource or "FaceToFace"
  self.PlayerRotateDuration = tonumber(Params.PlayerRotateDuration) or 0
  self.bOwnPlayerRotate = Params.bOwnPlayerRotate == true
  self.bEnableNPCRotate = Params.bEnableNPCRotate ~= false
  self.bEnablePlayerRotate = false ~= Params.bEnablePlayerRotate
  self.bAllowLinearFallback = true == Params.bAllowLinearFallback
  self.PlotMgr = Params.PlotMgr
  self.PlotActorInstanceID = nil
  self.TargetRotator = nil
  self.TotalAngle = 0
  self.PlayerAngle = 0
  self.bNeedNPCRotate = false
  self.bNeedPlayerRotate = false
  self.WaitingRestore = nil
  self.bPlayerActivated = false
  self.Handle = nil
  self.bLinearFallback = false
  self.FallbackStartYaw = 0
  self.FallbackTargetYaw = 0
  self.FallbackDeltaYaw = 0
  self.DeltaTranslation = UE.FVector(0, 0, 0)
  self.DeltaRotation = UE.FQuat(0, 0, 0, 1)
  self.Elapsed = 0
  self.PlayerElapsed = 0
  self.bFinished = false
  return self
end

function lt_BW_InteractingObject_FaceToFace:InitNPCRotateTime()
  local SubModule = self.InteractingObjectSubModule
  local InstanceID = self.InstanceID
  local PlotActorInstanceID = SubModule:GetInteractingObjectPlotActorInstanceID(InstanceID)
  if not PlotActorInstanceID then
    _SP.Logger.LogWarn(string.format("%s _StartNPCTurn PlotActorInstanceID is nil InstanceID=%s", self.LogTag, tostring(InstanceID)))
    return false
  end
  local PlotMgr = self:_ResolvePlotMgr()
  if not PlotMgr then
    _SP.Logger.LogWarn(string.format("%s _StartNPCTurn PlotMgr is nil InstanceID=%s", self.LogTag, tostring(InstanceID)))
    return false
  end
  local BodyStateType = UE.FPlotActorBodyStateType()
  BodyStateType.ID = self.NPCRotateBodyState or "Natural"
  local ActionName = UE.FPlotActorBodyActionType()
  ActionName.ID = DEFAULT_NPC_ROTATE_ACTION_L
  local AnimTime = PlotMgr:PlotAnim_GetBodyActionLength(PlotActorInstanceID, BodyStateType, ActionName)
  if AnimTime > 0.01 then
    self.NPCRotateTime = AnimTime
    _SP.Logger.LogFormat("%s InitNPCRotateTime NPCRotateTime=%s", self.LogTag, tostring(self.NPCRotateTime))
  else
    _SP.Logger.LogFormat("%s InitNPCRotateTime Fail AnimTime=%s, NPCRotateTime=%s", self.LogTag, tostring(AnimTime), tostring(self.NPCRotateTime))
  end
end

function lt_BW_InteractingObject_FaceToFace:_ResolveActor()
  if self.Params.Actor ~= nil then
    return self.Params.Actor
  end
  return self.InteractingObjectSubModule:GetInteractingObjectActor(self.InstanceID)
end

function lt_BW_InteractingObject_FaceToFace:_ResolvePlotMgr()
  if self.Params.PlotMgr ~= nil then
    return self.Params.PlotMgr
  end
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
end

function lt_BW_InteractingObject_FaceToFace:_GetPendingRestore()
  local RestoreFacing = self.Params.RestoreFacing
  if not RestoreFacing or not RestoreFacing.GetPending then
    return nil
  end
  return RestoreFacing.GetPending(self.InstanceID)
end

function lt_BW_InteractingObject_FaceToFace:ShouldRun()
  local SubModule = self.InteractingObjectSubModule
  local InstanceID = self.InstanceID
  local bIsPlotActor = SubModule:IsInteractingPlotActor(InstanceID)
  local TotalAngle = bIsPlotActor and SubModule:GetInteractingObjectAngleFromActorFrontToPlayer(InstanceID) or 0
  local PlayerAngle = math.abs(SubModule:GetInteractingObjectAngleFromPlayerFrontToActor(InstanceID))
  self.TotalAngle = TotalAngle
  self.PlayerAngle = PlayerAngle
  self.bNeedNPCRotate = self.bEnableNPCRotate and bIsPlotActor and math.abs(TotalAngle) > self.NPCRotateLimit
  self.bNeedPlayerRotate = self.bEnablePlayerRotate and PlayerAngle > self.NPCRotateLimit
  self.WaitingRestore = self.bEnableNPCRotate and self:_GetPendingRestore() or nil
  if self.WaitingRestore then
    self.bNeedNPCRotate = true
  end
  _SP.Logger.LogFormat("%s ShouldRun InstanceID=%s TotalAngle=%.2f PlayerAngle=%.2f Limit=%.2f NeedNPC=%s NeedPlayer=%s WaitingRestore=%s", self.LogTag, tostring(InstanceID), TotalAngle, PlayerAngle, self.NPCRotateLimit, tostring(self.bNeedNPCRotate), tostring(self.bNeedPlayerRotate), tostring(self.WaitingRestore ~= nil))
  if not self.bNeedPlayerRotate then
    local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    if not RoleManager then
      _SP.Logger.LogWarn(string.format("%s ShouldRun RoleManager is nil InstanceID=%s", self.LogTag, tostring(self.InstanceID)))
      return false
    end
    local TargetLocation = self.InteractingObjectSubModule:GetInteractingObjectActorLocation(self.InstanceID)
    if TargetLocation then
      local Message = UE.UPSM_InPerformance.MakeScenarioInteractActivateMessage(TargetLocation, false, self.PlayerRotateSource)
      RoleManager:AddCurrentCharacterPostureGameplayMessage(Message)
      RoleManager:AddCurrentCharacterPostureGameplayMessage(UE.UPSM_InPerformance.MakeScenarioInteractDeactivateMessage(self.PlayerRotateSource))
    end
  end
  local bShouldRun = self.bNeedNPCRotate or self.bNeedPlayerRotate
  if bShouldRun then
    self:InitNPCRotateTime()
  end
  return bShouldRun
end

function lt_BW_InteractingObject_FaceToFace:Start()
  self.bFinished = false
  self.Elapsed = 0
  self.PlayerElapsed = 0
  if self.bNeedNPCRotate then
    if self.WaitingRestore then
      self.TotalAngle = 0
      self.TargetRotator = nil
    elseif not self:_StartNPCTurn(self.TotalAngle) then
      _SP.Logger.LogWarn(string.format("%s NPC turn unavailable InstanceID=%s", self.LogTag, tostring(self.InstanceID)))
    end
  end
  if self.bNeedPlayerRotate and not self:_StartPlayerTurn() then
    self.bNeedPlayerRotate = false
  end
end

function lt_BW_InteractingObject_FaceToFace:_StartNPCTurn(TotalAngle)
  local SubModule = self.InteractingObjectSubModule
  local InstanceID = self.InstanceID
  local PlotActorInstanceID = SubModule:GetInteractingObjectPlotActorInstanceID(InstanceID)
  if not PlotActorInstanceID then
    _SP.Logger.LogWarn(string.format("%s _StartNPCTurn PlotActorInstanceID is nil InstanceID=%s", self.LogTag, tostring(InstanceID)))
    return false
  end
  local PlotMgr = self:_ResolvePlotMgr()
  if not PlotMgr then
    _SP.Logger.LogWarn(string.format("%s _StartNPCTurn PlotMgr is nil InstanceID=%s", self.LogTag, tostring(InstanceID)))
    return false
  end
  local Rotator = SubModule:GetInteractingObjectActorRotation(InstanceID)
  if not Rotator then
    _SP.Logger.LogWarn(string.format("%s _StartNPCTurn actor rotation is nil InstanceID=%s", self.LogTag, tostring(InstanceID)))
    return false
  end
  self.PlotMgr = PlotMgr
  self.PlotActorInstanceID = PlotActorInstanceID
  Rotator.Yaw = TotalAngle + Rotator.Yaw
  self.TargetRotator = Rotator
  if not self:_BeginMotion() then
    return false
  end
  self:_PlayNPCRotateAnim(TotalAngle)
  SubModule:SetInteractingObjectActorRotation(InstanceID, Rotator, false)
  local RestoreFacing = self.Params.RestoreFacing
  if RestoreFacing and RestoreFacing.OnNPCRotateStarted then
    RestoreFacing.OnNPCRotateStarted(InstanceID)
  end
  return true
end

function lt_BW_InteractingObject_FaceToFace:_PlayNPCRotateAnim(TotalAngle)
  local ActionName = TotalAngle < 0 and DEFAULT_NPC_ROTATE_ACTION_L or DEFAULT_NPC_ROTATE_ACTION_R
  if self.NPCRotateBodyState then
    local Actor = self:_ResolveActor()
    if Actor then
      Actor:DoAnimBodyStateActionByString(self.NPCRotateBodyState, ActionName)
    end
    return
  end
  local PlayParam = UE.FPlotAnimPlayBasicParam()
  PlayParam.BlendIn.BlendTime = self.NPCRotateBlendIn
  PlayParam.BlendOut.BlendTime = self.NPCRotateBlendOut
  self.InteractingObjectSubModule:DoInteractingObjectAnimActionByString(self.InstanceID, ActionName, PlayParam, true)
end

function lt_BW_InteractingObject_FaceToFace:_StartPlayerTurn()
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    _SP.Logger.LogWarn(string.format("%s _StartPlayerTurn RoleManager is nil InstanceID=%s", self.LogTag, tostring(self.InstanceID)))
    return false
  end
  local Actor = self:_ResolveActor()
  local TargetLocation = self.InteractingObjectSubModule:GetInteractingObjectActorLocation(self.InstanceID) or Actor and Actor:K2_GetActorLocation()
  if not TargetLocation then
    _SP.Logger.LogWarn(string.format("%s _StartPlayerTurn target location is nil InstanceID=%s", self.LogTag, tostring(self.InstanceID)))
    return false
  end
  local Message = UE.UPSM_InPerformance.MakeScenarioInteractActivateMessage(TargetLocation, true, self.PlayerRotateSource)
  if not RoleManager:AddCurrentCharacterPostureGameplayMessage(Message) then
    _SP.Logger.LogWarn(string.format("%s _StartPlayerTurn activate failed InstanceID=%s Source=%s", self.LogTag, tostring(self.InstanceID), self.PlayerRotateSource))
    return false
  end
  self.bPlayerActivated = true
  _SP.Logger.LogWithGFrameNumber("%s player turn activated InstanceID=%s Source=%s Target=%s", self.LogTag, tostring(self.InstanceID), self.PlayerRotateSource, tostring(TargetLocation))
  return true
end

function lt_BW_InteractingObject_FaceToFace:_FinishPlayerTurn()
  if not self.bPlayerActivated then
    return
  end
  self.bPlayerActivated = false
  if not self.bOwnPlayerRotate then
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    _SP.Logger.LogWarn(string.format("%s _FinishPlayerTurn RoleManager is nil, skip deactivate InstanceID=%s", self.LogTag, tostring(self.InstanceID)))
    return
  end
  RoleManager:AddCurrentCharacterPostureGameplayMessage(UE.UPSM_InPerformance.MakeScenarioInteractDeactivateMessage(self.PlayerRotateSource))
  _SP.Logger.LogWithGFrameNumber("%s player turn deactivated InstanceID=%s Source=%s", self.LogTag, tostring(self.InstanceID), self.PlayerRotateSource)
end

function lt_BW_InteractingObject_FaceToFace:_BeginMotion()
  self.bLinearFallback = false
  if self:_StartCurveTurn() then
    return true
  end
  if not self.bAllowLinearFallback then
    return false
  end
  local ObserveInfo = self.PlotMgr and self.PlotMgr:GetObserveInfo(self.PlotActorInstanceID)
  if not ObserveInfo or not self.TargetRotator then
    return false
  end
  self.bLinearFallback = true
  self.FallbackStartYaw = ObserveInfo.WorldTransform.Rotation:ToRotator().Yaw
  self.FallbackTargetYaw = self.TargetRotator.Yaw
  self.FallbackDeltaYaw = NormalizeDeltaYaw(self.FallbackTargetYaw - self.FallbackStartYaw)
  _SP.Logger.LogWarn(string.format("%s curve missing, fallback to linear turn PlotActorInstanceID=%s DeltaYaw=%.2f", self.LogTag, tostring(self.PlotActorInstanceID), self.FallbackDeltaYaw))
  return true
end

function lt_BW_InteractingObject_FaceToFace:_UpdateLinearTurn()
  local ObserveInfo = self.PlotMgr and self.PlotMgr:GetObserveInfo(self.PlotActorInstanceID)
  if not ObserveInfo then
    _SP.Logger.LogWarn(string.format("%s linear turn ObserveInfo is nil, mark finished PlotActorInstanceID=%s", self.LogTag, tostring(self.PlotActorInstanceID)))
    self.bFinished = true
    return
  end
  local Alpha = math.min(1, self.Elapsed / math.max(self.NPCRotateTime, 0.001))
  local Transform = ObserveInfo.WorldTransform
  local Rotator = Transform.Rotation:ToRotator()
  Rotator.Yaw = self.FallbackStartYaw + self.FallbackDeltaYaw * Alpha
  Transform.Rotation = UE.UKismetMathLibrary.Conv_RotatorToQuaternion(Rotator)
  self.PlotMgr:SetPlotActorTransform(self.PlotActorInstanceID, Transform, true)
end

function lt_BW_InteractingObject_FaceToFace:_StartCurveTurn()
  local Actor = self:_ResolveActor()
  if not Actor then
    _SP.Logger.LogWarn(string.format("%s _StartCurveTurn Actor is nil InstanceID=%s", self.LogTag, tostring(self.InstanceID)))
    return false
  end
  if not self.TargetRotator then
    _SP.Logger.LogWarn(string.format("%s _StartCurveTurn TargetRotator is nil InstanceID=%s", self.LogTag, tostring(self.InstanceID)))
    return false
  end
  local ObserveInfo = self.PlotMgr and self.PlotMgr:GetObserveInfo(self.PlotActorInstanceID)
  if not ObserveInfo then
    _SP.Logger.LogWarn(string.format("%s _StartCurveTurn ObserveInfo is nil PlotActorInstanceID=%s", self.LogTag, tostring(self.PlotActorInstanceID)))
    return false
  end
  local StartRotation = ObserveInfo.WorldTransform.Rotation
  local DeltaYaw = NormalizeDeltaYaw(self.TargetRotator.Yaw - StartRotation:ToRotator().Yaw)
  local RotationCurve
  if DeltaYaw < 0 then
    RotationCurve = Actor.PlotRotRotationCurveL
  else
    RotationCurve = Actor.PlotRotRotationCurveR
  end
  if nil == RotationCurve or nil == Actor.PlotRotPositionCurve then
    _SP.Logger.LogWarn(string.format("%s required curve is missing, PlotActorInstanceID=%s DeltaYaw=%.2f", self.LogTag, tostring(self.PlotActorInstanceID), DeltaYaw))
    return false
  end
  local TargetRotation = UE.UKismetMathLibrary.Conv_RotatorToQuaternion(self.TargetRotator)
  local Handle = self.PlotMgr:K2_NotifyControlledLocomotionActivated(Actor.PlotRotPositionCurve, RotationCurve, StartRotation, TargetRotation:GetForwardVector(), self.NPCRotateTime)
  if nil == Handle then
    _SP.Logger.LogWarn(string.format("%s K2_NotifyControlledLocomotionActivated failed, PlotActorInstanceID=%s", self.LogTag, tostring(self.PlotActorInstanceID)))
    return false
  end
  self.Handle = Handle
  _SP.Logger.LogWithGFrameNumber("%s curve turn started PlotActorInstanceID=%s DeltaYaw=%.2f Duration=%.2f", self.LogTag, tostring(self.PlotActorInstanceID), DeltaYaw, self.NPCRotateTime)
  return true
end

function lt_BW_InteractingObject_FaceToFace:_UpdateCurveTurn(DeltaTime)
  if self.Handle == nil or nil == self.PlotMgr then
    return
  end
  local ObserveInfo = self.PlotMgr:GetObserveInfo(self.PlotActorInstanceID)
  if not ObserveInfo then
    _SP.Logger.LogWarn(string.format("%s ObserveInfo is nil, mark finished PlotActorInstanceID=%s", self.LogTag, tostring(self.PlotActorInstanceID)))
    self:_FinishCurveTurn()
    self.bFinished = true
    return
  end
  local Transform = ObserveInfo.WorldTransform
  if self.PlotMgr:K2_UpdateSampleControlledLocomotion(self.Handle, DeltaTime, self.DeltaTranslation, self.DeltaRotation) then
    Transform.Translation = Transform.Translation + self.DeltaTranslation
    Transform.Rotation = self.DeltaRotation * Transform.Rotation
    self.PlotMgr:SetPlotActorTransform(self.PlotActorInstanceID, Transform, true)
  end
end

function lt_BW_InteractingObject_FaceToFace:_FinishCurveTurn()
  if self.Handle ~= nil and nil ~= self.PlotMgr then
    self.PlotMgr:K2_NotifyControlledLocomotionDeactivated(self.Handle)
    _SP.Logger.LogWithGFrameNumber("%s curve turn finished PlotActorInstanceID=%s", self.LogTag, tostring(self.PlotActorInstanceID))
  end
  self.Handle = nil
end

function lt_BW_InteractingObject_FaceToFace:_ResumeNPCTurnAfterRestore()
  local SubModule = self.InteractingObjectSubModule
  local InstanceID = self.InstanceID
  local TotalAngle = SubModule:GetInteractingObjectAngleFromActorFrontToPlayer(InstanceID)
  local PlotActorInstanceID = SubModule:GetInteractingObjectPlotActorInstanceID(InstanceID)
  local Rotator = SubModule:GetInteractingObjectActorRotation(InstanceID)
  if not (TotalAngle and PlotActorInstanceID) or not Rotator then
    self.bFinished = true
    return
  end
  self.TotalAngle = TotalAngle
  _SP.Logger.LogFormat("%s restore finished, realtime TotalAngle=%.2f Limit=%.2f", self.LogTag, TotalAngle, self.NPCRotateLimit)
  if math.abs(TotalAngle) <= self.NPCRotateLimit then
    self.bNeedNPCRotate = false
  else
    self.PlotActorInstanceID = PlotActorInstanceID
    self.PlotMgr = self:_ResolvePlotMgr()
    Rotator.Yaw = TotalAngle + Rotator.Yaw
    self.TargetRotator = Rotator
    if self.PlotMgr and self:_BeginMotion() then
      self:_PlayNPCRotateAnim(TotalAngle)
      SubModule:SetInteractingObjectActorRotation(InstanceID, Rotator, false)
      local RestoreFacing = self.Params.RestoreFacing
      if RestoreFacing and RestoreFacing.OnNPCRotateStarted then
        RestoreFacing.OnNPCRotateStarted(InstanceID)
      end
    end
  end
  self.Elapsed = 0
end

function lt_BW_InteractingObject_FaceToFace:Update(DeltaTime)
  if self.bFinished then
    return
  end
  if self.WaitingRestore then
    local Pending = self:_GetPendingRestore()
    if Pending == self.WaitingRestore and not self.WaitingRestore:IsFinished() then
      self.Elapsed = self.Elapsed + DeltaTime
      return
    end
    self.WaitingRestore = nil
    self:_ResumeNPCTurnAfterRestore()
    if self.bFinished then
      return
    end
  end
  self.Elapsed = self.Elapsed + DeltaTime
  if self.bPlayerActivated and self.bOwnPlayerRotate then
    self.PlayerElapsed = self.PlayerElapsed + DeltaTime
    if self.PlayerElapsed >= self.PlayerRotateDuration then
      self:_FinishPlayerTurn()
    end
  end
  if self.bLinearFallback then
    self:_UpdateLinearTurn()
  else
    self:_UpdateCurveTurn(DeltaTime)
  end
  if self.bFinished then
    return
  end
  if self:_EvaluateFinished() then
    self.TotalAngle = 0
    self.bFinished = true
    _SP.Logger.LogWithGFrameNumber("%s finished InstanceID=%s Elapsed=%.2f", self.LogTag, tostring(self.InstanceID), self.Elapsed)
  end
end

function lt_BW_InteractingObject_FaceToFace:_EvaluateFinished()
  local bNPCDone = not self.bNeedNPCRotate or self.Elapsed >= self.NPCRotateTime
  if not self.bOwnPlayerRotate then
    return self.Elapsed >= self.NPCRotateTime
  end
  local bPlayerDone = not self.bNeedPlayerRotate or self.PlayerElapsed >= self.PlayerRotateDuration
  return bNPCDone and bPlayerDone
end

function lt_BW_InteractingObject_FaceToFace:IsFinished()
  return self.bFinished == true
end

function lt_BW_InteractingObject_FaceToFace:Finish()
  if self.bFinished and self.Handle == nil and not self.bPlayerActivated then
    return
  end
  self.bFinished = true
  self:_FinishCurveTurn()
  if self.bOwnPlayerRotate then
    self:_FinishPlayerTurn()
  end
end

return lt_BW_InteractingObject_FaceToFace
