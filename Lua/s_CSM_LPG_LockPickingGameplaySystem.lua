local s_CSM_LPG_LockPickingGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RuntimeDataFloatTolerance = 1.0E-4
local LockPickingAudioTag = "LockPickingGameplay"
local LockPickingGameplayState = {
  NoGame = 0,
  Load = 1,
  Ready = 2,
  Gaming = 3,
  Rotating = 4,
  Waiting = 5,
  PreContinue = 6,
  Finish = 7
}
local LockPickingGameplayStateName = {
  [LockPickingGameplayState.NoGame] = "NoGame",
  [LockPickingGameplayState.Load] = "Load",
  [LockPickingGameplayState.Ready] = "Ready",
  [LockPickingGameplayState.Gaming] = "Gaming",
  [LockPickingGameplayState.Rotating] = "Rotating",
  [LockPickingGameplayState.Waiting] = "Waiting",
  [LockPickingGameplayState.PreContinue] = "PreContinue",
  [LockPickingGameplayState.Finish] = "Finish"
}
local AllowedStateTransitions = {
  [LockPickingGameplayState.NoGame] = {
    [LockPickingGameplayState.Load] = true
  },
  [LockPickingGameplayState.Load] = {
    [LockPickingGameplayState.Ready] = true,
    [LockPickingGameplayState.Finish] = true,
    [LockPickingGameplayState.NoGame] = true
  },
  [LockPickingGameplayState.Ready] = {
    [LockPickingGameplayState.Gaming] = true,
    [LockPickingGameplayState.Finish] = true
  },
  [LockPickingGameplayState.Gaming] = {
    [LockPickingGameplayState.Rotating] = true,
    [LockPickingGameplayState.Waiting] = true,
    [LockPickingGameplayState.Finish] = true
  },
  [LockPickingGameplayState.Rotating] = {
    [LockPickingGameplayState.Gaming] = true,
    [LockPickingGameplayState.Waiting] = true,
    [LockPickingGameplayState.Finish] = true
  },
  [LockPickingGameplayState.Waiting] = {
    [LockPickingGameplayState.PreContinue] = true,
    [LockPickingGameplayState.Finish] = true
  },
  [LockPickingGameplayState.PreContinue] = {
    [LockPickingGameplayState.Gaming] = true,
    [LockPickingGameplayState.Waiting] = true,
    [LockPickingGameplayState.Finish] = true
  },
  [LockPickingGameplayState.Finish] = {
    [LockPickingGameplayState.NoGame] = true
  }
}
local LockCylinderRotationState = {
  Default = 0,
  Forward = 1,
  Recovering = 2
}

local function IsGameplayActiveState(State)
  return State == LockPickingGameplayState.Ready or State == LockPickingGameplayState.Gaming or State == LockPickingGameplayState.Rotating or State == LockPickingGameplayState.Waiting or State == LockPickingGameplayState.PreContinue
end

local function IsLockpickInPerfectZone(LockPickingActor, LockpickAngle)
  local CorrectLockpickAngle = tonumber(LockPickingActor.CorrectLockpickAngle)
  local PerfectMargin = tonumber(LockPickingActor.PerfectMargin)
  return math.abs(LockpickAngle - CorrectLockpickAngle) <= PerfectMargin + RuntimeDataFloatTolerance
end

local LockVibrationAudioStartIDs = {
  [1] = 110550,
  [2] = 110551,
  [3] = 110552
}
local LockVibrationAudioStopIDs = {
  [1] = 110557,
  [2] = 110558,
  [3] = 110559
}

function s_CSM_LPG_LockPickingGameplaySystem:SetLockVibrationAudioLevel(Level)
  if self.LockVibrationAudioLevel == Level then
    return
  end
  local LockPickingActor = self:GetLockPickingActor()
  local PreviousLevel = self.LockVibrationAudioLevel or 0
  if PreviousLevel > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(LockVibrationAudioStopIDs[PreviousLevel], LockPickingAudioTag)
    LockPickingActor:StopGamepadForceFeedbackEffect()
    self.GamePadHandle = nil
  end
  self.LockVibrationAudioLevel = Level
  if Level > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(LockVibrationAudioStartIDs[Level], LockPickingAudioTag)
    if self.GamePadHandle then
      return
    end
    local GamePadShakeValue = self.GamePadShakeValues[Level]
    if nil ~= GamePadShakeValue then
      self.GamePadHandle = LockPickingActor:StartGamepadForceFeedbackEffect(tonumber(self.LockPickingGameplayConfig.GamePadShakeID), 60, true, GamePadShakeValue)
    end
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:UpdateLockVibrationAudio(LockPickingActor)
  local Level = 0
  local LockRotationAngle = tonumber(LockPickingActor.LockRotationY) or 0
  local JammedAngle = LockPickingActor:CalculateJammedAngle()
  if self.LockPickingGameplayState == LockPickingGameplayState.Rotating and self.LockCylinderRotationState == LockCylinderRotationState.Forward and LockPickingActor:CheckUnlockStatus() ~= UE.ESPLockpickStatus.Perfect and math.abs(LockRotationAngle - JammedAngle) <= RuntimeDataFloatTolerance then
    local VibrationCoefficient = tonumber(LockPickingActor.CurrentLockVibrationCoefficient) or 0
    if VibrationCoefficient > 0 and VibrationCoefficient < 0.33 then
      Level = 1
    elseif VibrationCoefficient >= 0.33 and VibrationCoefficient < 0.66 then
      Level = 2
    elseif VibrationCoefficient >= 0.66 then
      Level = 3
    end
  end
  self:SetLockVibrationAudioLevel(Level)
end

local function NormalizeSignedAngle(Angle)
  local NormalizedAngle = Angle % 360
  if NormalizedAngle > 180 then
    NormalizedAngle = NormalizedAngle - 360
  end
  return NormalizedAngle
end

function s_CSM_LPG_LockPickingGameplaySystem:UpdateLockpickTargetFromMouse(MousePosition, ScreenCenter, DeltaTime)
  if nil == MousePosition or nil == ScreenCenter or nil == DeltaTime or DeltaTime <= 0 then
    self.LastMouseAngle = nil
    return 0, 0, false, nil
  end
  local DeltaX = MousePosition.X - ScreenCenter.X
  local DeltaY = ScreenCenter.Y - MousePosition.Y
  if DeltaX * DeltaX + DeltaY * DeltaY <= RuntimeDataFloatTolerance then
    self.LastMouseAngle = nil
    return 0, 0, false, nil
  end
  local MouseAngle = math.deg(math.atan(DeltaX, DeltaY))
  local PreviousMouseAngle = self.LastMouseAngle
  local MouseAngularSpeed = 0
  if nil ~= PreviousMouseAngle then
    MouseAngularSpeed = math.abs(NormalizeSignedAngle(MouseAngle - PreviousMouseAngle)) / DeltaTime
  end
  self.LastMouseAngle = MouseAngle
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor then
    return MouseAngularSpeed, MouseAngle, false, PreviousMouseAngle
  end
  local RotationAngleMin = self.LockpickRotationAngleMin
  local RotationAngleMax = self.LockpickRotationAngleMax
  local TargetAngle = math.max(RotationAngleMin, math.min(RotationAngleMax, MouseAngle))
  local MouseSensitivity = tonumber(LockPickingActor.LockpickMouseSensitivity)
  if nil == MouseSensitivity or MouseSensitivity <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:UpdateLockpickTargetFromMouse, invalid LockpickMouseSensitivity")
    return MouseAngularSpeed, MouseAngle, false, PreviousMouseAngle
  end
  LockPickingActor:SyncLockpickTargetRotation()
  LockPickingActor:UpdateLockpickRotationFromMouseDelta((TargetAngle - (tonumber(LockPickingActor.LockpickPitch) or 0)) / MouseSensitivity, 0)
  return MouseAngularSpeed, MouseAngle, true, PreviousMouseAngle
end

function s_CSM_LPG_LockPickingGameplaySystem:UpdateLockpickTargetFromMobile(MousePosition, ScreenCenter, DeltaTime)
  if nil == MousePosition or nil == ScreenCenter or nil == DeltaTime or DeltaTime <= 0 then
    self.LastMobileMousePosition = nil
    self.LastMouseAngle = nil
    return 0, 0, false, nil
  end
  local bCurrentPositionIsZero = math.abs(MousePosition.X) <= RuntimeDataFloatTolerance and math.abs(MousePosition.Y) <= RuntimeDataFloatTolerance
  if bCurrentPositionIsZero then
    self.LastMobileMousePosition = UE.FVector2D(0, 0)
    self.LastMouseAngle = nil
    return 0, 0, false, nil
  end
  local CurrentDeltaX = MousePosition.X - ScreenCenter.X
  local CurrentDeltaY = ScreenCenter.Y - MousePosition.Y
  if CurrentDeltaX * CurrentDeltaX + CurrentDeltaY * CurrentDeltaY <= RuntimeDataFloatTolerance then
    self.LastMobileMousePosition = UE.FVector2D(MousePosition.X, MousePosition.Y)
    self.LastMouseAngle = nil
    return 0, 0, false, nil
  end
  local MouseAngle = math.deg(math.atan(CurrentDeltaX, CurrentDeltaY))
  local PreviousMousePosition = self.LastMobileMousePosition
  local bPreviousPositionIsZero = nil == PreviousMousePosition or math.abs(PreviousMousePosition.X) <= RuntimeDataFloatTolerance and math.abs(PreviousMousePosition.Y) <= RuntimeDataFloatTolerance
  if bPreviousPositionIsZero then
    self.LastMobileMousePosition = UE.FVector2D(MousePosition.X, MousePosition.Y)
    self.LastMouseAngle = MouseAngle
    return 0, MouseAngle, false, nil
  end
  local PreviousDeltaX = PreviousMousePosition.X - ScreenCenter.X
  local PreviousDeltaY = ScreenCenter.Y - PreviousMousePosition.Y
  local PreviousMouseAngle = math.deg(math.atan(PreviousDeltaX, PreviousDeltaY))
  local DeltaAngle = NormalizeSignedAngle(MouseAngle - PreviousMouseAngle)
  local MouseAngularSpeed = math.abs(DeltaAngle) / DeltaTime
  self.LastMobileMousePosition = UE.FVector2D(MousePosition.X, MousePosition.Y)
  self.LastMouseAngle = MouseAngle
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor then
    return MouseAngularSpeed, MouseAngle, false, PreviousMouseAngle
  end
  local MouseSensitivity = tonumber(LockPickingActor.LockpickMouseSensitivity)
  if nil == MouseSensitivity or MouseSensitivity <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:UpdateLockpickTargetFromMobile, invalid LockpickMouseSensitivity")
    return MouseAngularSpeed, MouseAngle, false, PreviousMouseAngle
  end
  LockPickingActor:SyncLockpickTargetRotation()
  LockPickingActor:UpdateLockpickRotationFromMouseDelta(DeltaAngle / MouseSensitivity, 0)
  return MouseAngularSpeed, MouseAngle, true, PreviousMouseAngle
end

function s_CSM_LPG_LockPickingGameplaySystem:UpdateLockpickTargetFromController(PushRatio, DeltaTime, LockpickMaxRotationSpeed)
  PushRatio = tonumber(PushRatio)
  LockpickMaxRotationSpeed = tonumber(LockpickMaxRotationSpeed)
  if nil == PushRatio or nil == DeltaTime or DeltaTime <= 0 or nil == LockpickMaxRotationSpeed or LockpickMaxRotationSpeed <= 0 then
    return 0, 0, false, nil
  end
  PushRatio = math.max(-1, math.min(1, PushRatio))
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor then
    return math.abs(PushRatio) * LockpickMaxRotationSpeed, 0, false, nil
  end
  local CurrentLockpickAngle = tonumber(LockPickingActor.LockpickPitch) or 0
  local RotationAngleMin = self.LockpickRotationAngleMin
  local RotationAngleMax = self.LockpickRotationAngleMax
  local RotationDelta = PushRatio * LockpickMaxRotationSpeed * DeltaTime
  local TargetAngle = math.max(RotationAngleMin, math.min(RotationAngleMax, CurrentLockpickAngle + RotationDelta))
  local AppliedRotationDelta = TargetAngle - CurrentLockpickAngle
  local MouseAngularSpeed = math.abs(AppliedRotationDelta) / DeltaTime
  local MouseSensitivity = tonumber(LockPickingActor.LockpickMouseSensitivity)
  if nil == MouseSensitivity or MouseSensitivity <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:UpdateLockpickTargetFromController, invalid LockpickMouseSensitivity")
    return MouseAngularSpeed, TargetAngle, false, CurrentLockpickAngle
  end
  LockPickingActor:SyncLockpickTargetRotation()
  if math.abs(AppliedRotationDelta) > RuntimeDataFloatTolerance then
    LockPickingActor:UpdateLockpickRotationFromMouseDelta(AppliedRotationDelta / MouseSensitivity, 0)
  end
  return MouseAngularSpeed, TargetAngle, math.abs(AppliedRotationDelta) > RuntimeDataFloatTolerance, CurrentLockpickAngle
end

function s_CSM_LPG_LockPickingGameplaySystem:RefreshLockScreenPosition()
  local LockPickingActor = self:GetLockPickingActor()
  local World = _SP.GetWorld()
  local LockLocation = LockPickingActor and LockPickingActor.LockLocation or nil
  if nil == LockLocation or nil == World then
    self.LockScreenPosition = nil
    self.LastMouseAngle = nil
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:RefreshLockScreenPosition, LockLocation or World is nil")
    return false
  end
  local bProjected, ScreenPosition = UE.USPGameLuaFunctionLibrary.ProjectWorldPositionToScreenPosition(World, LockLocation)
  if true ~= bProjected or nil == ScreenPosition then
    self.LockScreenPosition = nil
    self.LastMouseAngle = nil
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:RefreshLockScreenPosition, failed to project LockLocation")
    return false
  end
  self.LockScreenPosition = ScreenPosition
  self.LastMouseAngle = nil
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:RefreshLockScreenPosition, LockLocation3D=(%.2f, %.2f, %.2f), LockScreenPosition=(%.2f, %.2f)", LockLocation.X, LockLocation.Y, LockLocation.Z, ScreenPosition.X, ScreenPosition.Y))
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:OnConstruct(waitingList)
  self.LockPickingGameplayConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LockPickingConfig)
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.InteractingObjectSystem = nil
  self.CameraHandle = nil
  self.LockPickingCameraID = nil
  self.bCameraCurveLoadRequested = false
  self.bCameraCurveLoaded = false
  self.bInteractingObjectCreated = false
  self.LockPickingGameplayState = LockPickingGameplayState.NoGame
  self.LockCylinderRotationState = LockCylinderRotationState.Default
  self.PendingAnimationState = nil
  self.bLockPickInputEnabled = false
  self.bMobile = false
  self.ControllerPushRatio = 0
  self.bLockCylinderHeld = false
  self.FastCoreTickHandle = nil
  self.bLockPickDebugDrawEnabled = nil ~= self.ParentSubModule and self.ParentSubModule.bEnableDebug == true
  self.LockpickRotationAngleMin = -90
  self.LockpickRotationAngleMax = 90
  self.LightIntensity = nil
  self.LockPickingInfo = nil
  self.LockPickingInstanceID = nil
  self.TrackActionID = nil
  self.TrackStartTime = nil
  self.LoadWaitingListHandle = nil
  self.LockPickingEntranceCameraPlayTime = 1.5
  self.LockPickingEntranceTotalPlayTime = 1.5
  self.LockPickingEntranceMovePlayTime = 0
  self.bEntranceMeshesShown = false
  self.bBrokenNiagaraPending = false
  self.bRestartPresentationPending = false
  self.EntranceCameraElapsedTime = 0
  self.bEntranceCameraPlaying = false
  self.bWaitingLockPickRestartFinish = false
  self.LastBroadcastDurability = nil
  self.LastBroadcastVibrationCoefficient = nil
  self.LockScreenPosition = nil
  self.LastMouseAngle = nil
  self.LastMobileMousePosition = nil
  self.ViewportCenter = UE.FVector2D(0, 0)
  self.LastMouseAngularSpeed = 0
  self.LastLockpickAngularSpeed = 0
  self.LockpickAudioRate = 0
  self.LockpickAudioAngleAccumulator = 0
  self.LockCylinderAudioAngleAccumulator = 0
  self.LockVibrationAudioLevel = 0
  self.MouseDragPosition = nil
  self.OnGameplayResultChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLockPickingRuntimeDataChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:ClearLockPickAngleRanges()
  self.LockPickingOffsetCoefficientTable = {}
  local OffsetCoefficientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LockPickingOffsetCoefficient) or {}
  for _, Row in pairs(OffsetCoefficientTable) do
    local MinOffsetCoefficient = tonumber(Row.MinOffsetCoefficient)
    local MaxOffsetCoefficient = tonumber(Row.MaxOffsetCoefficient)
    local BaseDurabilityDrainRate = tonumber(Row.BaseDurabilityDrainRate)
    if nil ~= MinOffsetCoefficient and nil ~= MaxOffsetCoefficient and nil ~= BaseDurabilityDrainRate then
      table.insert(self.LockPickingOffsetCoefficientTable, {
        ID = Row.ID,
        MinOffsetCoefficient = MinOffsetCoefficient,
        MaxOffsetCoefficient = MaxOffsetCoefficient,
        BaseDurabilityDrainRate = BaseDurabilityDrainRate
      })
    end
  end
  table.sort(self.LockPickingOffsetCoefficientTable, function(Left, Right)
    return Left.MinOffsetCoefficient < Right.MinOffsetCoefficient
  end)
  self.LockPickSuccessEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnLockPickSuccess, self, self.OnLockPickSuccess)
  self.LockPickSuccessAnimFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnLockPickSuccessAnimFinish, self, self.OnLockPickSuccessAnimFinish)
  self.LockPickBrokenEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnLockPickBroken, self, self.OnLockPickBroken)
  self.LockPickRestartFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnLockPickRestartFinish, self, self.OnLockPickRestartFinish)
  _SP.Logger.Log("s_CSM_LPG_LockPickingGameplaySystem:OnConstruct, State=NoGame")
end

function s_CSM_LPG_LockPickingGameplaySystem:UpdateState(ToState)
  local FromState = self.LockPickingGameplayState
  if FromState == ToState then
    return true
  end
  local AllowedTargets = AllowedStateTransitions[FromState]
  if nil == AllowedTargets or true ~= AllowedTargets[ToState] then
    _SP.Logger.LogError(string.format("s_CSM_LPG_LockPickingGameplaySystem:UpdateState, invalid transition %s -> %s", tostring(LockPickingGameplayStateName[FromState] or FromState), tostring(LockPickingGameplayStateName[ToState] or ToState)))
    return false
  end
  self.LockPickingGameplayState = ToState
  if ToState == LockPickingGameplayState.Ready then
    self:SetInputEnable(false)
    self.PendingAnimationState = LockPickingGameplayState.Ready
    _SP.WorldStateSystem:OnLittleGameStart()
  elseif ToState == LockPickingGameplayState.PreContinue then
    self:SetInputEnable(false)
    self.PendingAnimationState = LockPickingGameplayState.PreContinue
  elseif ToState == LockPickingGameplayState.Waiting then
    self:SetInputEnable(false)
    self.PendingAnimationState = nil
  elseif ToState == LockPickingGameplayState.Finish then
    self:SetInputEnable(false)
    self.PendingAnimationState = nil
    if IsGameplayActiveState(FromState) then
      _SP.WorldStateSystem:OnLittleGameEnd()
    end
  elseif ToState == LockPickingGameplayState.NoGame then
    self:SetInputEnable(false)
    self.PendingAnimationState = nil
  end
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:UpdateState, %s -> %s", tostring(LockPickingGameplayStateName[FromState] or FromState), tostring(LockPickingGameplayStateName[ToState] or ToState)))
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:OnInitialize(waitingList)
  self.GamePadShakeValues = {}
  local LockPickingGameplayConfig = self.LockPickingGameplayConfig
  if nil == LockPickingGameplayConfig then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnInitialize, LockPickingGameplayConfig is nil")
    return
  end
  self.LockpickMaxRotationSpeedPC = tonumber(LockPickingGameplayConfig.LockpickMaxRotationSpeedPC)
  self.LockpickMaxRotationSpeedMobile = tonumber(LockPickingGameplayConfig.LockpickMaxRotationSpeedMobile)
  self.LockpickMaxRotationSpeedController = tonumber(LockPickingGameplayConfig.LockpickMaxRotationSpeedController)
  self.LockViberateMaxAngle = tonumber(LockPickingGameplayConfig.LockViberateMaxAngle)
  self.LockViberateFrequency = tonumber(LockPickingGameplayConfig.LockViberateFrequency)
  self.LockpickViberateMaxAngle = tonumber(LockPickingGameplayConfig.LockpickViberateMaxAngle)
  self.LockpickViberateFrequency = tonumber(LockPickingGameplayConfig.LockpickViberateFrequency)
  self.LockPickingEntranceCameraPlayTime = tonumber(LockPickingGameplayConfig.LockPickingEntranceCameraPlayTime) or 1.5
  self.LockPickingEntranceTotalPlayTime = tonumber(LockPickingGameplayConfig.LockPickingEntranceTotalPlayTime)
  if nil == self.LockPickingEntranceTotalPlayTime then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnInitialize, LockPickingEntranceTotalPlayTime is nil, fallback to camera time * 2")
    self.LockPickingEntranceTotalPlayTime = self.LockPickingEntranceCameraPlayTime * 2
  end
  self.LockPickingEntranceMovePlayTime = math.max(0, self.LockPickingEntranceTotalPlayTime - self.LockPickingEntranceCameraPlayTime)
  for Value in string.gmatch(LockPickingGameplayConfig.GamePadShakeValue, "[^#]+") do
    table.insert(self.GamePadShakeValues, tonumber(Value))
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:GetActiveLockpickMaxRotationSpeed()
  if self.bMobile == true then
    return self.LockpickMaxRotationSpeedMobile
  elseif 0 ~= self.ControllerPushRatio then
    return self.LockpickMaxRotationSpeedController
  else
    return self.LockpickMaxRotationSpeedPC
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockpickMaxRotationSpeedPC(Speed)
  Speed = tonumber(Speed)
  if nil == Speed or Speed <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetLockpickMaxRotationSpeedPC, invalid Speed")
    return false
  end
  self.LockpickMaxRotationSpeedPC = Speed
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockpickMaxRotationSpeedMobile(Speed)
  Speed = tonumber(Speed)
  if nil == Speed or Speed <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetLockpickMaxRotationSpeedMobile, invalid Speed")
    return false
  end
  self.LockpickMaxRotationSpeedMobile = Speed
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockpickMaxRotationSpeedController(Speed)
  Speed = tonumber(Speed)
  if nil == Speed or Speed <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetLockpickMaxRotationSpeedController, invalid Speed")
    return false
  end
  self.LockpickMaxRotationSpeedController = Speed
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockViberateMaxAngle(Angle)
  Angle = tonumber(Angle)
  if nil == Angle or Angle < 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetLockViberateMaxAngle, invalid Angle")
    return false
  end
  self.LockViberateMaxAngle = Angle
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    LockPickingActor.LockViberateMaxAngle = Angle
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockViberateFrequency(Frequency)
  Frequency = tonumber(Frequency)
  if nil == Frequency or Frequency < 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetLockViberateFrequency, invalid Frequency")
    return false
  end
  self.LockViberateFrequency = Frequency
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    LockPickingActor.LockViberateFrequency = Frequency
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockpickViberateMaxAngle(Angle)
  Angle = tonumber(Angle)
  if nil == Angle or Angle < 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetLockpickViberateMaxAngle, invalid Angle")
    return false
  end
  self.LockpickViberateMaxAngle = Angle
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    LockPickingActor.LockpickViberateMaxAngle = Angle
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockpickViberateFrequency(Frequency)
  Frequency = tonumber(Frequency)
  if nil == Frequency or Frequency < 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetLockpickViberateFrequency, invalid Frequency")
    return false
  end
  self.LockpickViberateFrequency = Frequency
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    LockPickingActor.LockpickViberateFrequency = Frequency
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:RegisterLockPickingFastCoreTick()
  if self.FastCoreTickHandle ~= nil then
    _SP.Logger.LogWarn("s_CSM_LPG_LockPickingGameplaySystem:RegisterLockPickingFastCoreTick, handle already exists")
    return true
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  if self.FastCoreTickHandle == nil then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:RegisterLockPickingFastCoreTick, failed to register CoreTick_FastTick")
    return false
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:UnRegisterLockPickingFastCoreTick()
  if self.FastCoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:OnLockPickSuccess()
  self:SetLockVibrationAudioLevel(0)
  _SP.AudioUtil.PlayAudioAt2DSync(110554, LockPickingAudioTag)
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    local LockPickingGameplayConfig = self.LockPickingGameplayConfig
    LockPickingActor:StartGamepadForceFeedbackEffect(tonumber(LockPickingGameplayConfig.SuccessGamePadShakeID), tonumber(LockPickingGameplayConfig.SuccessGamePadShakeTime), false, 1)
    LockPickingActor:SyncLockpickTargetRotation()
    if math.abs(tonumber(LockPickingActor.LockRotationY) or 0) > RuntimeDataFloatTolerance then
      self.LockCylinderRotationState = LockCylinderRotationState.Recovering
    else
      self.LockCylinderRotationState = LockCylinderRotationState.Default
    end
  end
  self:UpdateState(LockPickingGameplayState.Waiting)
  self:SyncLockPickingRuntimeData(false)
  _SP.Logger.Log("s_CSM_LPG_LockPickingGameplaySystem:OnLockPickSuccess")
end

function s_CSM_LPG_LockPickingGameplaySystem:OnLockPickSuccessAnimFinish()
  self:TrackLockPickingResult(1)
  local ResultLockPickingInfo = self.LockPickingInfo
  self.OnGameplayResultChange:Broadcast(true, ResultLockPickingInfo)
  _SP.Logger.Log("s_CSM_LPG_LockPickingGameplaySystem:OnLockPickSuccessAnimFinish")
end

function s_CSM_LPG_LockPickingGameplaySystem:OnLockPickBroken()
  local ResultLockPickingInfo = self.LockPickingInfo
  self:SetLockVibrationAudioLevel(0)
  _SP.AudioUtil.PlayAudioAt2DSync(110553, LockPickingAudioTag)
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    local LockPickingGameplayConfig = self.LockPickingGameplayConfig
    LockPickingActor:StartGamepadForceFeedbackEffect(tonumber(LockPickingGameplayConfig.BrokenGamePadShakeID), tonumber(LockPickingGameplayConfig.BrokenGamePadShakeTime), false, 1000)
    LockPickingActor:SyncLockpickTargetRotation()
    LockPickingActor:CaptureRestartTarget()
    if math.abs(tonumber(LockPickingActor.LockRotationY) or 0) > RuntimeDataFloatTolerance then
      self.LockCylinderRotationState = LockCylinderRotationState.Recovering
    else
      self.LockCylinderRotationState = LockCylinderRotationState.Default
    end
  end
  self:UpdateState(LockPickingGameplayState.Waiting)
  self:SyncLockPickingRuntimeData(false)
  self.bBrokenNiagaraPending = true
  self.OnGameplayResultChange:Broadcast(false, ResultLockPickingInfo)
  _SP.Logger.Log("s_CSM_LPG_LockPickingGameplaySystem:OnLockPickBroken")
end

function s_CSM_LPG_LockPickingGameplaySystem:OnLockPickRestartFinish()
  self.bWaitingLockPickRestartFinish = false
  self:ProcessPendingAnimation()
end

function s_CSM_LPG_LockPickingGameplaySystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_LPG_LockPickingGameplaySystem:OnActive()
end

function s_CSM_LPG_LockPickingGameplaySystem:ProcessPendingAnimation()
  local PendingState = self.PendingAnimationState
  if nil == PendingState or PendingState ~= self.LockPickingGameplayState then
    self.PendingAnimationState = nil
    return
  end
  self.PendingAnimationState = nil
  if PendingState == LockPickingGameplayState.Ready then
    self:OnReadyAnimationFinished()
  elseif PendingState == LockPickingGameplayState.PreContinue then
    self:OnPreContinueAnimationFinished()
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:OnReadyAnimationFinished()
  if self.LockPickingGameplayState == LockPickingGameplayState.Ready and self:UpdateState(LockPickingGameplayState.Gaming) then
    self:SetInputEnable(true)
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:OnPreContinueAnimationFinished()
  if self.LockPickingGameplayState == LockPickingGameplayState.PreContinue then
    self:TryEnterGamingFromPreContinue()
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:TryEnterGamingFromPreContinue()
  if self.LockPickingGameplayState ~= LockPickingGameplayState.PreContinue or self.PendingAnimationState ~= nil or self.LockCylinderRotationState ~= LockCylinderRotationState.Default then
    return
  end
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor or math.abs(tonumber(LockPickingActor.LockRotationY) or 0) > RuntimeDataFloatTolerance then
    return
  end
  if self:UpdateState(LockPickingGameplayState.Gaming) then
    self:SetInputEnable(true)
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:_DebugPrintInjectedInput()
  local DeviceText
  if self.bMobile == true then
    DeviceText = "\231\167\187\229\138\168"
  elseif 0 ~= self.ControllerPushRatio then
    DeviceText = "PC+\230\137\139\230\159\132"
  else
    DeviceText = "PC"
  end
  local PositionText = self.MouseDragPosition == nil and "nil" or string.format("(%.1f, %.1f)", self.MouseDragPosition.X, self.MouseDragPosition.Y)
  local CylinderText = self.bLockCylinderHeld and "\230\140\137\228\184\139" or "\230\138\172\232\181\183"
  UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), string.format("[\229\188\128\233\148\129\231\142\169\230\179\149\232\190\147\229\133\165]\n\232\174\190\229\164\135\239\188\154%s\n\228\189\141\231\189\174\239\188\154%s\n\230\142\168\230\157\134\239\188\154%.2f\n\233\148\129\232\138\175\239\188\154%s", DeviceText, PositionText, self.ControllerPushRatio or 0, CylinderText), true, false, UE.FLinearColor(0, 1, 0, 1), 1, "LockPickGameplay_Input")
end

function s_CSM_LPG_LockPickingGameplaySystem:OnCoreTick(DeltaTime)
  if self.bEntranceCameraPlaying == true then
    self.EntranceCameraElapsedTime = self.EntranceCameraElapsedTime + DeltaTime
    local CameraDuration = self.LockPickingEntranceCameraPlayTime
    local MoveDuration = self.LockPickingEntranceMovePlayTime
    if CameraDuration > 0 and CameraDuration > self.EntranceCameraElapsedTime then
      return
    end
    local MoveElapsedTime = self.EntranceCameraElapsedTime - CameraDuration
    local MoveAlpha = MoveDuration > 0 and math.min(1, MoveElapsedTime / MoveDuration) or 1
    local EntranceActor = self:GetLockPickingActor()
    if nil ~= EntranceActor then
      if true ~= self.bEntranceMeshesShown then
        self.bEntranceMeshesShown = true
        EntranceActor:ShowLockpickMeshes()
      end
      EntranceActor.EntranceAlpha = MoveAlpha
      EntranceActor:ApplyEntrancePresentation()
    end
    if MoveAlpha < 1 then
      return
    end
    self.EntranceCameraElapsedTime = 0
    self.bEntranceCameraPlaying = false
    if nil ~= EntranceActor then
      EntranceActor:EndEntrancePresentation()
    end
    self:ProcessPendingAnimation()
    return
  end
  if true == self.bBrokenNiagaraPending then
    local BrokenActor = self:GetLockPickingActor()
    if nil == BrokenActor or true ~= BrokenActor.PlayBrokenAnim then
      self.bBrokenNiagaraPending = false
    else
      local BrokenAnimTime = tonumber(BrokenActor.BrokenAnimTime) or 0
      local CurBrokenAnimTime = tonumber(BrokenActor.CurBrokenAnimTime) or 0
      if BrokenAnimTime > 0 and CurBrokenAnimTime >= BrokenAnimTime * 0.3 then
        self.bBrokenNiagaraPending = false
        BrokenActor:PlayBrokenNiagara()
      end
    end
  end
  if true == self.bRestartPresentationPending then
    local RestartActor = self:GetLockPickingActor()
    if nil == RestartActor or true ~= RestartActor.PlayBrokenAnim then
      self.bRestartPresentationPending = false
      if nil ~= RestartActor then
        RestartActor:BeginRestartPresentation()
        RestartActor:PlayLockPickRestartAnim()
      end
    end
  end
  if self.LockPickingGameplayState == LockPickingGameplayState.PreContinue and not self.bWaitingLockPickRestartFinish then
    self:ProcessPendingAnimation()
  end
  if nil ~= _SP.GMSystem and _SP.GMSystem:IsLockpickingDebugScreenInputEnabled() then
    self:_DebugPrintInjectedInput()
  end
  local bNeedViewportCenter = nil ~= self.MouseDragPosition
  local World, ViewportSize, ViewportCenter
  if bNeedViewportCenter then
    World = _SP.GetWorld()
  end
  if nil ~= World then
    ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(World)
    if nil ~= ViewportSize then
      self.ViewportCenter.X = ViewportSize.X * 0.5
      self.ViewportCenter.Y = ViewportSize.Y * 0.5
      ViewportCenter = self.ViewportCenter
    else
      self.MouseDragPosition = nil
      _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnCoreTick, failed to query viewport size")
    end
  end
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor then
    return
  end
  local LockPickingGameplayConfig = self.LockPickingGameplayConfig
  if nil == LockPickingGameplayConfig then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnCoreTick, LockPickingGameplayConfig is nil")
    self:SetInputEnable(false)
    return
  end
  local LockpickMaxRotationSpeed = self:GetActiveLockpickMaxRotationSpeed()
  if nil == LockpickMaxRotationSpeed or LockpickMaxRotationSpeed <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnCoreTick, LockpickMaxRotationSpeed is invalid")
    self:SetInputEnable(false)
    return
  end
  LockPickingActor.LockpickMaxRotationSpeed = LockpickMaxRotationSpeed
  local MouseAngularSpeed = 0
  local MouseAngle = self.LastMouseAngle or 0
  if self.LockPickingGameplayState == LockPickingGameplayState.Gaming and true == self.bLockPickInputEnabled and self.LockCylinderRotationState == LockCylinderRotationState.Default then
    if true == self.bMobile then
      MouseAngularSpeed, MouseAngle = self:UpdateLockpickTargetFromMobile(self.MouseDragPosition, ViewportCenter, DeltaTime)
    elseif 0 ~= self.ControllerPushRatio then
      self.MouseDragPosition = nil
      self.LastMouseAngle = nil
      self.LastMobileMousePosition = nil
      LockPickingActor:SyncLockpickTargetRotation()
      local ControllerAngularSpeed, ControllerAngle = self:UpdateLockpickTargetFromController(self.ControllerPushRatio, DeltaTime, LockpickMaxRotationSpeed)
      MouseAngularSpeed = math.max(MouseAngularSpeed, ControllerAngularSpeed)
      MouseAngle = ControllerAngle
    else
      MouseAngularSpeed, MouseAngle = self:UpdateLockpickTargetFromMouse(self.MouseDragPosition, ViewportCenter, DeltaTime)
      self.LastMobileMousePosition = nil
    end
  else
    self.LastMouseAngle = nil
    self.LastMobileMousePosition = nil
  end
  local PreviousLockpickAngle = tonumber(LockPickingActor.LockpickPitch) or 0
  local bPreviousLockpickInPerfectZone = IsLockpickInPerfectZone(LockPickingActor, PreviousLockpickAngle)
  if self.LockPickingGameplayState == LockPickingGameplayState.Gaming and true == self.bLockPickInputEnabled and self.LockCylinderRotationState == LockCylinderRotationState.Default then
    LockPickingActor:AdvanceLockpickRotation(DeltaTime)
  end
  local CurrentLockpickAngle = tonumber(LockPickingActor.LockpickPitch) or PreviousLockpickAngle
  if self.LockCylinderRotationState == LockCylinderRotationState.Default then
    local LockpickAudioAngleStep = tonumber(LockPickingGameplayConfig.LockpickAudioAngleAccumulator)
    if nil == LockpickAudioAngleStep or LockpickAudioAngleStep <= 0 then
      _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnCoreTick, LockpickAudioAngleAccumulator is invalid")
      self:SetInputEnable(false)
      return
    end
    self.LockpickAudioAngleAccumulator = self.LockpickAudioAngleAccumulator + math.abs(CurrentLockpickAngle - PreviousLockpickAngle)
    while LockpickAudioAngleStep <= self.LockpickAudioAngleAccumulator do
      self.LockpickAudioAngleAccumulator = self.LockpickAudioAngleAccumulator - LockpickAudioAngleStep
      _SP.AudioUtil.PlayAudioAt2DSync(110548, LockPickingAudioTag)
    end
  end
  local LockpickAngularSpeed = nil ~= DeltaTime and DeltaTime > 0 and math.abs(CurrentLockpickAngle - PreviousLockpickAngle) / DeltaTime or 0
  local MouseSpeedRate = math.max(0, math.min(1, MouseAngularSpeed / LockpickMaxRotationSpeed))
  local LockpickSpeedRate = math.max(0, math.min(1, LockpickAngularSpeed / LockpickMaxRotationSpeed))
  self.LastMouseAngularSpeed = MouseAngularSpeed
  self.LastLockpickAngularSpeed = LockpickAngularSpeed
  self.LockpickAudioRate = math.max(MouseSpeedRate, LockpickSpeedRate)
  if self.LockpickAudioRate > 0 and self.LockpickAudioRate < 0.001 then
    self.LockpickAudioRate = 0.001
  end
  local MouseDragPositionLog = nil == self.MouseDragPosition and "nil" or string.format("(%.2f, %.2f)", self.MouseDragPosition.X, self.MouseDragPosition.Y)
  if nil ~= _SP.GMSystem and _SP.GMSystem:IsLockpickingDebugScreenGameplayStateEnabled() then
    local StateName = LockPickingGameplayStateName[self.LockPickingGameplayState] or tostring(self.LockPickingGameplayState)
    local InputSource = self.bMobile and "\231\167\187\229\138\168\231\171\175" or 0 ~= self.ControllerPushRatio and "PC+\230\137\139\230\159\132" or "PC"
    UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), string.format("\231\142\169\230\179\149\231\138\182\230\128\129\239\188\154%s\n\232\190\147\229\133\165\231\171\175\239\188\154%s  InputEnable\239\188\154%s\nDrag\239\188\154%s  Push\239\188\154%.2f\n", StateName, InputSource, tostring(self.bLockPickInputEnabled), MouseDragPositionLog, self.ControllerPushRatio or 0), true, false, UE.FLinearColor(1, 0.85, 0, 1), 1, "LockpickingGameplay_State")
  end
  local ForwardRotationStepAngle = tonumber(LockPickingGameplayConfig.LockCylinderForwardRotationStepAngle)
  local BackwardRotationStepAngle = tonumber(LockPickingGameplayConfig.LockCylinderBackwardRotationStepAngle)
  local LockCylinderAudioAngleStep = tonumber(LockPickingGameplayConfig.LockCylinderAudioAngleAccumulator)
  if nil == ForwardRotationStepAngle or nil == BackwardRotationStepAngle or nil == LockCylinderAudioAngleStep or LockCylinderAudioAngleStep <= 0 then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnCoreTick, lock cylinder step angle config is invalid")
    self:SetInputEnable(false)
    return
  end
  if self.LockCylinderRotationState == LockCylinderRotationState.Forward then
    if self.LockPickingGameplayState ~= LockPickingGameplayState.Rotating then
      _SP.Logger.LogError(string.format("s_CSM_LPG_LockPickingGameplaySystem:OnCoreTick, Forward cylinder in invalid State=%s", tostring(LockPickingGameplayStateName[self.LockPickingGameplayState])))
      self.LockCylinderRotationState = LockCylinderRotationState.Recovering
      self:SetLockVibrationAudioLevel(0)
      return
    end
    local BaseDurabilityDrainRate = self:GetBaseDurabilityDrainRate(LockPickingActor)
    local DurabilityDrainPerSecond = BaseDurabilityDrainRate * self.LockPickDifficultyMultiplier
    local PreviousLockRotationAngle = tonumber(LockPickingActor.LockRotationY) or 0
    LockPickingActor:UpdateModifiedLockRotation(-ForwardRotationStepAngle, true, DurabilityDrainPerSecond, DeltaTime)
    self:UpdateLockVibrationAudio(LockPickingActor)
    self.LockCylinderAudioAngleAccumulator = self.LockCylinderAudioAngleAccumulator + math.abs((tonumber(LockPickingActor.LockRotationY) or PreviousLockRotationAngle) - PreviousLockRotationAngle)
    while LockCylinderAudioAngleStep <= self.LockCylinderAudioAngleAccumulator do
      self.LockCylinderAudioAngleAccumulator = self.LockCylinderAudioAngleAccumulator - LockCylinderAudioAngleStep
      _SP.AudioUtil.PlayAudioAt2DSync(110549, LockPickingAudioTag)
    end
    self:SyncLockPickingRuntimeData(false)
    return
  end
  if self.LockCylinderRotationState == LockCylinderRotationState.Recovering then
    LockPickingActor:UpdateModifiedLockRotation(BackwardRotationStepAngle, false, 0, DeltaTime)
    self:UpdateLockVibrationAudio(LockPickingActor)
    self:SyncLockPickingRuntimeData(false)
    if math.abs(tonumber(LockPickingActor.LockRotationY) or 0) <= RuntimeDataFloatTolerance then
      self.LockCylinderRotationState = LockCylinderRotationState.Default
      if self.LockPickingGameplayState == LockPickingGameplayState.Rotating then
        self:UpdateState(LockPickingGameplayState.Gaming)
      elseif self.LockPickingGameplayState == LockPickingGameplayState.PreContinue then
        self:TryEnterGamingFromPreContinue()
      end
    end
  elseif self.LockPickingGameplayState == LockPickingGameplayState.PreContinue then
    self:TryEnterGamingFromPreContinue()
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:GetBaseDurabilityDrainRate(LockPickingActor)
  local OffsetCoefficient = LockPickingActor:GetLockpickDeviationCoefficient()
  local ConfigCount = #self.LockPickingOffsetCoefficientTable
  for Index, Row in ipairs(self.LockPickingOffsetCoefficientTable) do
    local bInRange = OffsetCoefficient >= Row.MinOffsetCoefficient and (OffsetCoefficient < Row.MaxOffsetCoefficient or Index == ConfigCount and OffsetCoefficient <= Row.MaxOffsetCoefficient)
    if bInRange then
      return Row.BaseDurabilityDrainRate
    end
  end
  return 0
end

function s_CSM_LPG_LockPickingGameplaySystem:OnClear(waitingList)
  self:ResetLockPickingGameplay()
end

function s_CSM_LPG_LockPickingGameplaySystem:OnUnInitialize()
  self:UnRegisterLockPickingFastCoreTick()
  self:ResetLockPickingGameplay()
  if self.LockPickSuccessEventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.LockPickSuccessEventID)
    self.LockPickSuccessEventID = nil
  end
  if nil ~= self.LockPickSuccessAnimFinishEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.LockPickSuccessAnimFinishEventID)
    self.LockPickSuccessAnimFinishEventID = nil
  end
  if nil ~= self.LockPickBrokenEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.LockPickBrokenEventID)
    self.LockPickBrokenEventID = nil
  end
  if nil ~= self.LockPickRestartFinishEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.LockPickRestartFinishEventID)
    self.LockPickRestartFinishEventID = nil
  end
  if nil ~= self.OnGameplayResultChange then
    self.OnGameplayResultChange:RemoveAll()
  end
  if nil ~= self.OnLockPickingRuntimeDataChange then
    self.OnLockPickingRuntimeDataChange:RemoveAll()
  end
  self.InteractingObjectInstanceID = nil
end

function s_CSM_LPG_LockPickingGameplaySystem:LoadLockPickingGameplaySystem(Params, WaitingList)
  if self.LockPickingGameplayState ~= LockPickingGameplayState.NoGame then
    _SP.Logger.LogWarn(string.format("s_CSM_LPG_LockPickingGameplaySystem:LoadLockPickingGameplaySystem, duplicate load ignored, State=%s", tostring(LockPickingGameplayStateName[self.LockPickingGameplayState])))
    return false
  end
  local LockPickingInstanceID = tonumber(Params.LockInstanceID)
  self.InteractingObjectInstanceID = Params.InteractingObjectInstanceID
  if nil == LockPickingInstanceID or nil == WaitingList then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:LoadLockPickingGameplaySystem, invalid LockPickingInstanceID or WaitingList")
    return false
  end
  if nil ~= self.InteractingObjectLoadHandle or nil ~= self.InteractingObjectHandle then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:LoadLockPickingGameplaySystem, stale interacting object resource found in NoGame")
    self:ClearLockPickingResources()
  end
  if self:UpdateState(LockPickingGameplayState.Load) ~= true then
    return false
  end
  self.LoadWaitingListHandle = WaitingList:RegisterWaitingList("LockPickingGameplay_Load")
  if nil == self.LoadWaitingListHandle then
    self:FailLoadLockPickingGameplay("failed to register WaitingList")
    return false
  end
  local LockPickingInstance = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_LockInstanceTable, LockPickingInstanceID)
  if nil == LockPickingInstance or nil == LockPickingInstance.Difficulty then
    self:FailLoadLockPickingGameplay(string.format("instance config not found or Difficulty is nil, LockPickingInstanceID=%s", tostring(LockPickingInstanceID)))
    return false
  end
  self.LightIntensity = tonumber(LockPickingInstance.LightIntensity) or 0
  local LockPickingType
  local LockPickingTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LockPickingType) or {}
  for _, CandidateLockPickingType in pairs(LockPickingTypeTable) do
    if nil ~= CandidateLockPickingType and (CandidateLockPickingType.Difficulty == LockPickingInstance.Difficulty or tostring(CandidateLockPickingType.Difficulty) == tostring(LockPickingInstance.Difficulty)) then
      LockPickingType = CandidateLockPickingType
      break
    end
  end
  if nil == LockPickingType or nil == LockPickingType.InteractingEntityID then
    self:FailLoadLockPickingGameplay(string.format("type config not found for Difficulty, LockPickingInstanceID=%s, Difficulty=%s", tostring(LockPickingInstanceID), tostring(LockPickingInstance.Difficulty)))
    return false
  end
  local InteractingObjectSystem = self:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    self:FailLoadLockPickingGameplay("InteractingObjectSystem is nil")
    return false
  end
  self.LockPickDifficultyMultiplier = tonumber(LockPickingType.DifficultyMultiplier) or 1
  self.LockPickBasicShakeMultiplier = tonumber(LockPickingType.BasicShakeMultiplier) or 1
  if self:GenerateLockPickAngleRanges(LockPickingType) == false then
    self:FailLoadLockPickingGameplay("failed to generate lock-picking angle ranges")
    return false
  end
  local LockPickingGameplayConfig = self.LockPickingGameplayConfig
  if nil == LockPickingGameplayConfig or nil == LockPickingGameplayConfig.LockPickingInteractingObjectLoaderTag or LockPickingGameplayConfig.LockPickingInteractingObjectLoaderTag == "" then
    self:FailLoadLockPickingGameplay("LockPickingGameplayConfig or interacting object loader tag is nil")
    return false
  end
  if nil == _SP.CameraSystem or nil == _SP.CameraSystem.cppCameraSystem then
    self:FailLoadLockPickingGameplay("CameraSystem is nil")
    return false
  end
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(LockPickingType.InteractingEntityID, LockPickingGameplayConfig.LockPickingInteractingObjectLoaderTag)
  if nil == LoadingHandle then
    self:FailLoadLockPickingGameplay(string.format("failed to load interacting object, InteractingEntityID=%s", tostring(LockPickingType.InteractingEntityID)))
    return false
  end
  LoadingHandle.OnLoadingOver:Bind(self, self.OnLockPickInteractingObjectLoadOver)
  self.InteractingObjectLoadHandle = LoadingHandle
  self.LockPickingInstanceID = LockPickingInstanceID
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:FailLoadLockPickingGameplay(Reason)
  _SP.Logger.LogError(string.format("s_CSM_LPG_LockPickingGameplaySystem:FailLoadLockPickingGameplay, %s", tostring(Reason)))
  self:CompleteLoadWaiting()
  self:ClearLockPickingResources()
  if self.LockPickingGameplayState == LockPickingGameplayState.Load then
    self:UpdateState(LockPickingGameplayState.NoGame)
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:CompleteLoadWaiting()
  local WaitingListHandle = self.LoadWaitingListHandle
  self.LoadWaitingListHandle = nil
  if nil ~= WaitingListHandle then
    WaitingListHandle:OnWaitingOver()
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:GenerateLockPickAngleRanges(LockPickingType)
  local SweetZone = tonumber(LockPickingType.SweetZone)
  local ExploreZone = tonumber(LockPickingType.ExploreZone)
  if nil == SweetZone or SweetZone < 0 or SweetZone > 80 or nil == ExploreZone or ExploreZone < 0 then
    _SP.Logger.LogError(string.format("s_CSM_LPG_LockPickingGameplaySystem:GenerateLockPickAngleRanges, invalid config, SweetZone=%s, ExploreZone=%s", tostring(LockPickingType.SweetZone), tostring(LockPickingType.ExploreZone)))
    return false
  end
  local SweetAngleMin = math.ceil(-80 + SweetZone)
  local SweetAngleMax = math.floor(80 - SweetZone)
  if SweetAngleMin > SweetAngleMax then
    _SP.Logger.LogError(string.format("s_CSM_LPG_LockPickingGameplaySystem:GenerateLockPickAngleRanges, no valid sweet angle, SweetZone=%s", tostring(SweetZone)))
    return false
  end
  self.LockPickSweetAngle = math.random(SweetAngleMin, SweetAngleMax)
  self.LockPickSweetZone = SweetZone
  self.LockPickExploreZone = ExploreZone
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:GenerateLockPickAngleRanges, SweetAngleCandidateRange=[%s,%s], SweetAngle=%s, SweetZone=%s, ExploreZone=%s", tostring(SweetAngleMin), tostring(SweetAngleMax), tostring(self.LockPickSweetAngle), tostring(self.LockPickSweetZone), tostring(self.LockPickExploreZone)))
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:ClearLockPickAngleRanges()
  self.LockPickSweetAngle = nil
  self.LockPickSweetZone = nil
  self.LockPickExploreZone = nil
  self.LockPickDifficultyMultiplier = 1
  self.LockPickBasicShakeMultiplier = 1
end

function s_CSM_LPG_LockPickingGameplaySystem:StartLockPickingGameplay(LockPickingInfo)
  if self.LockPickingGameplayState ~= LockPickingGameplayState.Load then
    _SP.Logger.LogError(string.format("s_CSM_LPG_LockPickingGameplaySystem:StartLockPickingGameplay, invalid State=%s", tostring(LockPickingGameplayStateName[self.LockPickingGameplayState])))
    return false
  end
  local Durability = LockPickingInfo and LockPickingInfo.pin_info and LockPickingInfo.pin_info.durability or nil
  local LockPickingActor = self:GetLockPickingActor()
  if nil == Durability or nil == LockPickingActor then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:StartLockPickingGameplay, invalid LockPickingInfo or load is not complete")
    return false
  end
  self.LockPickingInfo = LockPickingInfo
  if self:UpdateState(LockPickingGameplayState.Ready) ~= true then
    return false
  end
  if true ~= self:ActivateLockPickCamera() then
    self:ResetLockPickingGameplay()
    return false
  end
  LockPickingActor:BeginEntrancePresentation()
  self.bEntranceMeshesShown = false
  if true ~= self:RegisterLockPickingFastCoreTick() then
    self:ResetLockPickingGameplay()
    return false
  end
  self:SetCurrentLockPickDurability(Durability, true)
  self.LockpickAudioAngleAccumulator = 0
  self.LockCylinderAudioAngleAccumulator = 0
  _SP.AudioUtil.PlayAudioAt2DSync(110546, LockPickingAudioTag)
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:StartLockPickingGameplay, Durability=%s", tostring(Durability)))
  self.TrackStartTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  self.TrackActionID = _SP.TrackSystem:UpdateActionID(_SP.TrackSystem.Config.CategoryType.World_Open_Lock)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.item_id = self.LockPickingInstanceID
  event_data.action_id = self.TrackActionID
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.World_Open_Lock, _SP.TrackSystem.Config.SubCategoryType.World_Open_Start, event_data)
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:ApplyAuthoritativePinInfo(LockPickingInfo, bContinue)
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:ApplyAuthoritativePinInfo, bContinue=%s", tostring(bContinue)))
  if true ~= bContinue then
    _SP.Logger.Log("s_CSM_LPG_LockPickingGameplaySystem:ApplyAuthoritativePinInfo, bContinue is false, keep Waiting")
    return true
  end
  if self.LockPickingGameplayState ~= LockPickingGameplayState.Waiting then
    _SP.Logger.LogError(string.format("s_CSM_LPG_LockPickingGameplaySystem:ApplyAuthoritativePinInfo, invalid State=%s", tostring(LockPickingGameplayStateName[self.LockPickingGameplayState])))
    return false
  end
  local Durability = LockPickingInfo and LockPickingInfo.pin_info and tonumber(LockPickingInfo.pin_info.durability) or nil
  local LockPickingActor = self:GetLockPickingActor()
  if nil == Durability or nil == LockPickingActor then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:ApplyAuthoritativePinInfo, invalid LockPickingInfo or LockPickingActor")
    return false
  end
  self.LockPickingInfo = LockPickingInfo
  if true ~= self:UpdateState(LockPickingGameplayState.PreContinue) then
    return false
  end
  self.bWaitingLockPickRestartFinish = true
  self.bRestartPresentationPending = true
  self:SetCurrentLockPickDurability(Durability, true)
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:CompleteSession()
  _SP.Logger.Log("s_CSM_LPG_LockPickingGameplaySystem:CompleteSession")
end

function s_CSM_LPG_LockPickingGameplaySystem:SetInputEnable(bEnabled)
  self.bLockPickInputEnabled = true == bEnabled
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:SetInputEnable, bEnabled=%s", tostring(self.bLockPickInputEnabled)))
end

function s_CSM_LPG_LockPickingGameplaySystem:SetMobile(bMobile)
  self.bMobile = true == bMobile
  self.ControllerPushRatio = 0
  self.LastMouseAngle = nil
  self.LastMobileMousePosition = nil
  self.MouseDragPosition = nil
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:SetMobile, bMobile=%s", tostring(self.bMobile)))
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:OnMobileDragEnd()
  self.MouseDragPosition = nil
  self.LastMobileMousePosition = nil
  self.LastMouseAngle = nil
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:OnMouseDrag(PositionX, PositionY, bMobile)
  PositionX = tonumber(PositionX)
  PositionY = tonumber(PositionY)
  if nil == PositionX or nil == PositionY then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnMouseDrag, invalid PositionX or PositionY")
    self.MouseDragPosition = nil
    return false
  end
  local bNextMobile = true == bMobile
  local bInputModeChanged = self.bMobile ~= bNextMobile
  if bInputModeChanged then
    self:SetMobile(bNextMobile)
  end
  if nil ~= self.MouseDragPosition and self.MouseDragPosition.X == PositionX and self.MouseDragPosition.Y == PositionY then
    self.MouseDragPosition = nil
    self.LastMouseAngle = nil
    local LockPickingActor = self:GetLockPickingActor()
    if nil ~= LockPickingActor then
      LockPickingActor:SyncLockpickTargetRotation()
    end
    return false
  end
  if nil == self.MouseDragPosition then
    self.MouseDragPosition = UE.FVector2D(PositionX, PositionY)
  else
    self.MouseDragPosition.X = PositionX
    self.MouseDragPosition.Y = PositionY
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:OnControllerPush(PushRatio)
  PushRatio = tonumber(PushRatio)
  if nil == PushRatio then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:OnControllerPush, invalid PushRatio")
    return false
  end
  _SP.Logger.Log(string.format("s_CSM_LPG_LockPickingGameplaySystem:OnControllerPush, bEnabled=%s", tostring(PushRatio)))
  PushRatio = math.max(-1, math.min(1, PushRatio))
  if 0 == PushRatio then
    self.ControllerPushRatio = 0
    return true
  end
  self.ControllerPushRatio = PushRatio
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:SetCurrentLockPickDurability(Durability, bForceBroadcast)
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:SetCurrentLockPickDurability, LockPickingActor is nil")
    return
  end
  LockPickingActor:SetCurrentLockpickDurability(Durability)
  self:SyncLockPickingRuntimeData(bForceBroadcast)
end

function s_CSM_LPG_LockPickingGameplaySystem:SyncLockPickingRuntimeData(bForceBroadcast)
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor then
    return
  end
  local Durability = tonumber(LockPickingActor.CurrentLockpickDurability) or 0
  local VibrationCoefficient = tonumber(LockPickingActor.CurrentLockVibrationCoefficient) or 0
  if nil ~= self.LockPickingInfo then
    self.LockPickingInfo.pin_info = self.LockPickingInfo.pin_info or {}
    self.LockPickingInfo.pin_info.durability = Durability
  end
  local bDurabilityChanged = nil == self.LastBroadcastDurability or math.abs(Durability - self.LastBroadcastDurability) > RuntimeDataFloatTolerance
  local bVibrationCoefficientChanged = nil == self.LastBroadcastVibrationCoefficient or math.abs(VibrationCoefficient - self.LastBroadcastVibrationCoefficient) > RuntimeDataFloatTolerance
  if true == bForceBroadcast or bDurabilityChanged or bVibrationCoefficientChanged then
    self.LastBroadcastDurability = Durability
    self.LastBroadcastVibrationCoefficient = VibrationCoefficient
    self.OnLockPickingRuntimeDataChange:Broadcast(Durability, VibrationCoefficient)
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:MoveMouse(DeltaX, DeltaY)
  return false
end

function s_CSM_LPG_LockPickingGameplaySystem:RotateCylinder(bStart)
  self.bLockCylinderHeld = true == bStart
  local LockPickingActor = self:GetLockPickingActor()
  if nil == LockPickingActor then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:RotateCylinder, LockPickingActor is nil")
    return false
  end
  if true == bStart then
    if self.LockPickingGameplayState ~= LockPickingGameplayState.Gaming or true ~= self.bLockPickInputEnabled or self.LockCylinderRotationState ~= LockCylinderRotationState.Default then
      return false
    end
    LockPickingActor:SyncLockpickTargetRotation()
    if true ~= self:UpdateState(LockPickingGameplayState.Rotating) then
      return false
    end
    self.LockCylinderRotationState = LockCylinderRotationState.Forward
    return true
  end
  if self.LockCylinderRotationState ~= LockCylinderRotationState.Forward and self.LockCylinderRotationState ~= LockCylinderRotationState.Recovering then
    return false
  end
  self:SetLockVibrationAudioLevel(0)
  LockPickingActor:SyncLockpickTargetRotation()
  if math.abs(tonumber(LockPickingActor.LockRotationY) or 0) > RuntimeDataFloatTolerance then
    self.LockCylinderRotationState = LockCylinderRotationState.Recovering
    LockPickingActor:UpdateModifiedLockRotation(0, false, 0, 0)
    self:SyncLockPickingRuntimeData(false)
  else
    self.LockCylinderRotationState = LockCylinderRotationState.Default
    if self.LockPickingGameplayState == LockPickingGameplayState.Rotating then
      self:UpdateState(LockPickingGameplayState.Gaming)
    elseif self.LockPickingGameplayState == LockPickingGameplayState.PreContinue then
      self:TryEnterGamingFromPreContinue()
    end
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:GetLockPickingActor()
  if self.InteractingObjectHandle == nil or nil == self.InteractingObjectHandle.StateFlowItem then
    return nil
  end
  return self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
end

function s_CSM_LPG_LockPickingGameplaySystem:SetLockPickDebugDrawEnabled(bEnabled)
  self.bLockPickDebugDrawEnabled = true == bEnabled
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    LockPickingActor:SetLockPickDebugDrawEnabled(self.bLockPickDebugDrawEnabled)
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:OnLockPickInteractingObjectLoadOver()
  if self.LockPickingGameplayState ~= LockPickingGameplayState.Load then
    _SP.Logger.LogWarn("s_CSM_LPG_LockPickingGameplaySystem:OnLockPickInteractingObjectLoadOver, stale callback ignored")
    return
  end
  if self.InteractingObjectLoadHandle == nil then
    self:FailLoadLockPickingGameplay("InteractingObjectLoadHandle is nil")
    return
  end
  self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
  local InteractingObjectSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  local bHasCameraTransform, CameraTransform = InteractingObjectSubModule:GetCurrentCameraTransform(self.InteractingObjectInstanceID)
  local SpawnTransform
  if true == bHasCameraTransform then
    local InteractingObjectTransform = InteractingObjectSubModule:GetInteractingObjectTransform(self.InteractingObjectInstanceID)
    local SpawnLocation = InteractingObjectTransform:TransformPosition(CameraTransform.Translation)
    local SpawnRotation = InteractingObjectTransform:TransformRotation(CameraTransform.Rotation)
    SpawnTransform = UE.FTransform(SpawnRotation, SpawnLocation)
  else
    local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
    local CharacterTransform = RoleManagerSubModule and RoleManagerSubModule:GetCharacterTransform() or nil
    if nil == CharacterTransform then
      self:FailLoadLockPickingGameplay("CharacterTransform is nil")
      return
    end
    local SpawnRotator = CharacterTransform.Rotation:ToRotator()
    local SpawnLocation = CharacterTransform.Translation
    SpawnTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z), _SP.BaseType.FRotator:new(SpawnRotator.Pitch, SpawnRotator.Yaw, SpawnRotator.Roll))
  end
  self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(SpawnTransform, 0)
  if nil == self.InteractingObjectHandle then
    self:FailLoadLockPickingGameplay("failed to create interacting object")
    return
  end
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnLockPickInteractingObjectCreateOver)
end

function s_CSM_LPG_LockPickingGameplaySystem:OnLockPickInteractingObjectCreateOver()
  if self.LockPickingGameplayState ~= LockPickingGameplayState.Load then
    _SP.Logger.LogWarn("s_CSM_LPG_LockPickingGameplaySystem:OnLockPickInteractingObjectCreateOver, stale callback ignored")
    return
  end
  if self.InteractingObjectHandle == nil then
    self:FailLoadLockPickingGameplay("InteractingObjectHandle is nil")
    return
  end
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  local LockPickingActor = self:GetLockPickingActor()
  local LockPickingGameplayConfig = self.LockPickingGameplayConfig
  if nil == LockPickingActor or nil == self.LockPickSweetAngle or nil == self.LockPickSweetZone or nil == self.LockPickExploreZone or nil == LockPickingGameplayConfig or nil == self.LockViberateMaxAngle or self.LockViberateMaxAngle < 0 or nil == self.LockViberateFrequency or self.LockViberateFrequency < 0 or nil == self.LockpickViberateMaxAngle or self.LockpickViberateMaxAngle < 0 or nil == self.LockpickViberateFrequency or self.LockpickViberateFrequency < 0 or nil == LockPickingGameplayConfig.LockpickMouseSensitivity or nil == self.LockpickMaxRotationSpeedPC or self.LockpickMaxRotationSpeedPC <= 0 or nil == self.LockpickMaxRotationSpeedMobile or self.LockpickMaxRotationSpeedMobile <= 0 or nil == self.LockpickMaxRotationSpeedController or self.LockpickMaxRotationSpeedController <= 0 or nil == self.LockPickBasicShakeMultiplier then
    self:FailLoadLockPickingGameplay("LockPickingActor or lock-picking config is invalid")
    return
  end
  LockPickingActor:InitializeLockPickGameplay(self.LockPickSweetAngle, self.LockPickSweetZone, self.LockPickExploreZone, self.LockPickBasicShakeMultiplier, self.LockViberateMaxAngle, self.LockViberateFrequency, self.LockpickViberateMaxAngle, self.LockpickViberateFrequency, tonumber(LockPickingGameplayConfig.LockpickMouseSensitivity), self.LockpickMaxRotationSpeedPC, self.LockpickRotationAngleMin, self.LockpickRotationAngleMax, self.LightIntensity, tonumber(LockPickingGameplayConfig.BrokenAnimTime), tonumber(LockPickingGameplayConfig.SuccessAnimTime), tonumber(LockPickingGameplayConfig.MaxRestartAnimTime))
  self:RefreshLockScreenPosition()
  LockPickingActor:SetLockPickDebugDrawEnabled(self.bLockPickDebugDrawEnabled)
  self:CompleteLoadWaiting()
end

function s_CSM_LPG_LockPickingGameplaySystem:ActivateLockPickCamera()
  if self.bGameplayCameraModeActive == true then
    return true
  end
  if _SP.CameraSystem == nil then
    self:FailLoadLockPickingGameplay("CameraSystem is nil")
    return false
  end
  if nil == self.InteractingObjectHandle then
    self:FailLoadLockPickingGameplay("InteractingObjectHandle is nil for camera activation")
    return false
  end
  local InteractingObjectTransform = self.InteractingObjectHandle:GetInteractingObjectActorTransform()
  if nil == InteractingObjectTransform then
    self:FailLoadLockPickingGameplay("Interacting object transform is nil for camera activation")
    return false
  end
  local InteractingObjectRotator = InteractingObjectTransform.Rotation:ToRotator()
  local CameraLocation = InteractingObjectTransform.Translation
  local LockPickingGameplayConfig = self.LockPickingGameplayConfig
  local LockPickingCameraDistance = tonumber(LockPickingGameplayConfig.LockPickingCameraDistance)
  local LockPickingCameraFOV = tonumber(LockPickingGameplayConfig.LockPickingCamera)
  local LockPickingEntranceCameraPlayTime = tonumber(LockPickingGameplayConfig.LockPickingEntranceCameraPlayTime)
  local SensorWidth = tonumber(LockPickingGameplayConfig.SensorWidth)
  local FocalDistance = tonumber(LockPickingGameplayConfig.FocalDistance)
  local StartCameraTransform = _SP.TypeConversion.NewTransform(CameraLocation - InteractingObjectRotator:GetForwardVector() * (LockPickingCameraDistance + 200), _SP.BaseType.FRotator:new(InteractingObjectRotator.Pitch, InteractingObjectRotator.Yaw, InteractingObjectRotator.Roll))
  local CameraTransform = _SP.TypeConversion.NewTransform(CameraLocation - InteractingObjectRotator:GetForwardVector() * LockPickingCameraDistance, _SP.BaseType.FRotator:new(InteractingObjectRotator.Pitch, InteractingObjectRotator.Yaw, InteractingObjectRotator.Roll))
  local PostProcessingSubModule = self:GetOtherSubModule("PostProcessing")
  if nil == PostProcessingSubModule then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:ActivateLockPickCamera, PostProcessing is nil")
    return false
  end
  _SP.CameraSystem:ActiveGameplayCameraMode(StartCameraTransform, LockPickingCameraFOV, CameraTransform, LockPickingCameraFOV, LockPickingEntranceCameraPlayTime, UE.FVector2D(0, 0))
  PostProcessingSubModule:RequestDOFEffectForOtherSystem(true, SensorWidth, FocalDistance)
  self.bEntranceCameraPlaying = true
  self.bGameplayCameraModeActive = true
  self:RefreshLockScreenPosition()
  _SP.Logger.Log("s_CSM_LPG_LockPickingGameplaySystem:ActivateLockPickCamera")
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:FinishLockPickingGameplay()
  self:UnRegisterLockPickingFastCoreTick()
  if self.LockPickingGameplayState == LockPickingGameplayState.NoGame then
    _SP.Logger.LogWarn("s_CSM_LPG_LockPickingGameplaySystem:FinishLockPickingGameplay, gameplay is already NoGame")
    return false
  end
  if self.LockPickingGameplayState == LockPickingGameplayState.Finish then
    _SP.Logger.LogWarn("s_CSM_LPG_LockPickingGameplaySystem:FinishLockPickingGameplay, finish is already in progress")
    return false
  end
  if self:UpdateState(LockPickingGameplayState.Finish) ~= true then
    return false
  end
  self:ClearLockPickingResources()
  if self:UpdateState(LockPickingGameplayState.NoGame) ~= true then
    _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:FinishLockPickingGameplay, failed to enter NoGame")
    return false
  end
  return true
end

function s_CSM_LPG_LockPickingGameplaySystem:ResetLockPickingGameplay()
  self:UnRegisterLockPickingFastCoreTick()
  if self.LockPickingGameplayState ~= LockPickingGameplayState.NoGame and self.LockPickingGameplayState ~= LockPickingGameplayState.Finish then
    self:UpdateState(LockPickingGameplayState.Finish)
  end
  self:ClearLockPickingResources()
  if self.LockPickingGameplayState == LockPickingGameplayState.Finish then
    self:UpdateState(LockPickingGameplayState.NoGame)
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:TrackLockPickingResult(Result)
  if self.TrackActionID == nil then
    return
  end
  local endTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == endTime or nil == self.TrackStartTime then
    self.TrackActionID = nil
    self.TrackStartTime = nil
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.item_id = self.LockPickingInstanceID
  event_data.action_id = self.TrackActionID
  event_data.result = Result
  event_data.duration = endTime - self.TrackStartTime
  self.TrackActionID = nil
  self.TrackStartTime = nil
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.World_Open_Lock, _SP.TrackSystem.Config.SubCategoryType.World_Open_Lock, event_data)
end

function s_CSM_LPG_LockPickingGameplaySystem:ClearLockPickingResources()
  self:TrackLockPickingResult(0)
  self:SetLockVibrationAudioLevel(0)
  local LockPickingActor = self:GetLockPickingActor()
  if nil ~= LockPickingActor then
    LockPickingActor:StopGamepadForceFeedbackEffect()
    LockPickingActor:EndEntrancePresentation()
  end
  self.EntranceCameraElapsedTime = 0
  self.bEntranceCameraPlaying = false
  self.bEntranceMeshesShown = false
  self.bBrokenNiagaraPending = false
  self.bRestartPresentationPending = false
  self:CompleteLoadWaiting()
  if self.bGameplayCameraModeActive == true and nil ~= _SP.CameraSystem then
    local BlendParam = UE.FSPCameraBlendParam_V2()
    BlendParam.BlendTime = tonumber(self.LockPickingGameplayConfig.LockPickingEntranceCameraPlayTime)
    BlendParam.BlendType = UE.ESPCameraBlendMode.POVOnly_SnapShot
    BlendParam.BlendEasingFuncOption = UE.ESPAlphaBlendOption.CubicInOut
    _SP.CameraSystem:DeactiveGameplayCameraMode()
    local PostProcessingSubModule = self:GetOtherSubModule("PostProcessing")
    if nil ~= PostProcessingSubModule then
      PostProcessingSubModule:RequestDOFEffectForOtherSystem(false, 0, 0)
    else
      _SP.Logger.LogError("s_CSM_LPG_LockPickingGameplaySystem:ClearLockPickingResources, PostProcessing is nil")
    end
  end
  self.bGameplayCameraModeActive = false
  self.bLockPickInputEnabled = false
  self.bWaitingLockPickRestartFinish = false
  self.ControllerPushRatio = 0
  self.PendingAnimationState = nil
  self.LockPickingInfo = nil
  self.LockPickingInstanceID = nil
  self.TrackActionID = nil
  self.TrackStartTime = nil
  self.LockCylinderRotationState = LockCylinderRotationState.Default
  self.LastBroadcastDurability = nil
  self.LastBroadcastVibrationCoefficient = nil
  self.LockScreenPosition = nil
  self.LastMouseAngle = nil
  self.LastMobileMousePosition = nil
  self.MouseDragPosition = nil
  self.LastMouseAngularSpeed = 0
  self.LastLockpickAngularSpeed = 0
  self.LockpickAudioRate = 0
  self.LockpickAudioAngleAccumulator = 0
  self.LockCylinderAudioAngleAccumulator = 0
  self.LightIntensity = nil
  self.GamePadHandle = nil
  self:ClearLockPickAngleRanges()
  if nil ~= self.InteractingObjectHandle then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle:DestroyInteractingObject()
    self.InteractingObjectHandle = nil
  end
  if nil ~= self.InteractingObjectLoadHandle then
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    self.InteractingObjectLoadHandle:Cancel()
    self.InteractingObjectLoadHandle:OnUnInitialize()
    self.InteractingObjectLoadHandle = nil
  end
end

function s_CSM_LPG_LockPickingGameplaySystem:GetInteractingObjectSystem()
  if self.InteractingObjectSystem ~= nil then
    return self.InteractingObjectSystem
  end
  local InteractingObjectSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if nil ~= InteractingObjectSubModule then
    self.InteractingObjectSystem = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingObjectSystem
end

return s_CSM_LPG_LockPickingGameplaySystem
