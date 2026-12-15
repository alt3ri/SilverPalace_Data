local GM4Performance = require("Global/GlobalSystem/AutomationSystem/Strategy/Performance/AutomationsGM4Performance")
local PerformanceHorseFlyingCore = {}
local math = require("math")
local FileComm = require("Global/GlobalSystem/PerformanceCollection/PerformanceAutomationComm")
local ANGLE_DELTA = 1
local TARGET_RANGE = 1000
local TRUN_SPEED = 120
local TRACE_MODE = {
  [0] = "llm",
  [1] = "trace",
  llm = 0,
  trace = 1
}
local PerformanceHorseFlyingState = {
  None = "None",
  Init = "Init",
  Started = "Started",
  Running = "Running",
  Done = "Done",
  Failed = "Failed"
}
PerformanceHorseFlyingCore.path_idx = 0
PerformanceHorseFlyingCore.lastTriggerTime = 0
PerformanceHorseFlyingCore.is_utrace = 0
PerformanceHorseFlyingCore.state = PerformanceHorseFlyingState.None
local PERFORMANCE_PATHS = {
  horse = "PerformanceConfig/Run_Path_Horse.txt"
}

function PerformanceHorseFlyingCore:Init()
  self.path_idx = 0
  self.rising = false
  self.state = PerformanceHorseFlyingState.Init
end

function PerformanceHorseFlyingCore:LoadPath(file_path)
  local lines = FileComm:LoadPathFindingFileLines(file_path)
  self.paths = FileComm:ParsePathFindingPositions(lines)
end

function PerformanceHorseFlyingCore:Start(trace_mode, node_id)
  if self.paths == nil then
    self:LoadPath({
      PERFORMANCE_PATHS.horse
    })
  end
  self:Init()
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManager then
    _SP.Logger.LogWarn("AutomationBaseFunction.TeleportToPosition RoleManager is nil")
  end
  self.move_vec = _SP.BaseType.FVector:new(0, 0, 0)
  GM4Performance.Performance_Horse_Flying_40000()
  self.rising = true
  self:CheckIsRuningTrace()
  self.path_idx = 1
  self.lastTriggerTime = UE.USPFunctionLibrary.GetPlatformTime()
  self:PopMessage("\229\188\128\229\167\139\233\163\158\233\169\172\232\183\145\229\155\190\227\128\130")
  self.node_id = node_id
  self.is_utrace = TRACE_MODE[trace_mode]
  if 1 == self.is_utrace then
    GM4Performance.StartTrace()
  else
    self:CallIntervalCallback()
  end
  GM4Performance.RecordLLMTimeStampStart()
  if nil ~= GM4Performance and nil ~= GM4Performance.SendPerfEvent then
    local node_name = self.node_id or "HorseFly"
    GM4Performance.SendPerfEvent("SCENE_START " .. node_name .. "\n")
  end
  self.state = PerformanceHorseFlyingState.Started
end

function PerformanceHorseFlyingCore:Landing()
  if self.rising then
    GM4Performance.Performance_Horse_Flying_20000()
    self.rising = false
  end
end

function PerformanceHorseFlyingCore:Stop()
  self.path_idx = 0
  self:PopMessage("\233\163\158\233\169\172\232\183\145\229\155\190\227\128\130")
  self:Landing()
  if 1 == self.is_utrace then
    GM4Performance.StopTrace()
  end
  GM4Performance.RecordLLMTimeStampEnd()
  if nil ~= GM4Performance and nil ~= GM4Performance.SendPerfEvent then
    local node_name = self.node_id or "HorseFly"
    GM4Performance.SendPerfEvent("SCENE_END " .. node_name .. "\n")
  end
  self.state = PerformanceHorseFlyingState.Done
end

function PerformanceHorseFlyingCore:Run(DeltaTime)
  if self.path_idx < 1 then
    return
  end
  if self.path_idx > #self.paths then
    if self.RoleManager ~= nil then
      local bIsRiding, bWithWings, bGrounded = self.RoleManager:Vr_GetRidingStateDetail()
      if not bGrounded then
        self:Landing()
        self:SimulateMoveInput(self.move_vec)
        return
      end
    end
    self:Stop()
    return
  end
  self.state = PerformanceHorseFlyingState.Running
  local now = UE.USPFunctionLibrary.GetPlatformTime()
  if now - self.lastTriggerTime >= 30.0 then
    self.lastTriggerTime = now
    self:CallIntervalCallback()
    FileComm:RecordStep("\233\163\158\233\169\172", true)
    FileComm:FlushResult()
  end
  local CurrentPosition = self:GetCharacterPosition()
  local CurrentTarget = self.paths[self.path_idx]
  local CloseToTarget = self:CheckPositionInRange(CurrentPosition, CurrentTarget, TARGET_RANGE)
  _SP.Logger.LogFormat("PerformanceHorseFlyingCore: CurrentTarget: %d %d", CurrentTarget.x, CurrentTarget.y)
  _SP.Logger.LogFormat("PerformanceHorseFlyingCore: CurrentTarget == CurrentPosition: %s", tostring(CloseToTarget))
  if not CloseToTarget then
    local ViewDirection = self:GetViewDirection()
    _SP.Logger.LogFormat("PerformanceHorseFlyingCore: ViewDirection: %f %f", ViewDirection.x, ViewDirection.y)
    local CurrentAngle = math.atan(ViewDirection.y, ViewDirection.x) * 180 / math.pi
    local CurrentPitch = math.atan(ViewDirection.z, math.sqrt(ViewDirection.x * ViewDirection.x + ViewDirection.y * ViewDirection.y)) * 180 / math.pi
    local TargetAngle = self:CalcMoveAngle(CurrentPosition, CurrentTarget)
    _SP.Logger.LogFormat("PerformanceHorseFlyingCore: CurrentAngle: %f, TargetAngle: %f difference: %f", self:normalizeAngle(CurrentAngle), self:normalizeAngle(TargetAngle), self:normalizeAngle(CurrentAngle) - self:normalizeAngle(TargetAngle))
    _SP.Logger.LogFormat("PerformanceHorseFlyingCore: CurrentPitch: %f", self:normalizeAngle(CurrentPitch))
    local y_direct = self:GetTurnDirection(CurrentAngle, TargetAngle, ANGLE_DELTA)
    if not self:CheckAngleInRange(CurrentAngle, TargetAngle, ANGLE_DELTA) then
      local LookDirection = _SP.BaseType.FVector:new(0, y_direct, 0)
      local turn_speed = 1
      if math.abs(self:AngleDelta(CurrentAngle, TargetAngle)) <= ANGLE_DELTA * 2 then
        turn_speed = 0.05
      end
      local moveAngle = LookDirection * DeltaTime * TRUN_SPEED * turn_speed
      _SP.Logger.LogFormat("PerformanceHorseFlyingCore: Turning: %f %f %f, ", moveAngle.x, moveAngle.y, moveAngle.z)
      self:SimulateLookInput(moveAngle)
      self.move_vec = self:GetMoveDirection(ViewDirection, CurrentPosition, CurrentTarget, 10)
      if nil == self.move_vec then
        self.move_vec = _SP.BaseType.FVector:new(0, 0, 0)
      end
      self:SimulateMoveInput(self.move_vec)
    end
    if CurrentPitch > -32 then
      local turn_speed = 1
      local x_direct = -0.25
      local LookDirection = _SP.BaseType.FVector:new(x_direct, 0, 0)
      local moveAngle = LookDirection * DeltaTime * TRUN_SPEED * turn_speed
      _SP.Logger.LogFormat("PerformanceHorseFlyingCore: Turning: %f %f %f, ", moveAngle.x, moveAngle.y, moveAngle.z)
      self:SimulateLookInput(moveAngle)
    end
  else
    self.path_idx = self.path_idx + 1
    _SP.Logger.LogFormat("PerformanceHorseFlyingCore: Turn to next: %d", self.path_idx)
    if self.path_idx <= #self.paths then
      self:PopMessage("\233\163\158\233\169\172\232\183\145\229\155\190\229\136\176\232\190\190\232\138\130\231\130\185\239\188\154" .. tostring(self.path_idx - 1) .. "\239\188\140\230\173\163\229\156\168\229\137\141\229\190\128\228\184\139\228\184\128\228\184\170\232\138\130\231\130\185\227\128\130")
    end
  end
end

function PerformanceHorseFlyingCore:CalcMoveAngle(currentPos, targetPos)
  return math.deg(math.atan(targetPos.y - currentPos.y, targetPos.x - currentPos.x))
end

function PerformanceHorseFlyingCore:CalcMoveAngle(currentPos, targetPos)
  local dx = targetPos.x - currentPos.x
  local dy = targetPos.y - currentPos.y
  local rad = math.atan(dy, dx)
  return math.deg(rad)
end

function PerformanceHorseFlyingCore:GetCharacterPosition()
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.Log("AutomationFacilityOperate CharacterInfo is nil")
    return nil
  end
  local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
  if not bSuccess or nil == Transform then
    _SP.Logger.Log("AutomationFacilityOperate GetCurrentCharacterTransform failed")
    return nil
  end
  return _SP.BaseType.FVector:new(Transform.Translation.X, Transform.Translation.Y, Transform.Translation.Z)
end

function PerformanceHorseFlyingCore:GetCharacterYaw()
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.Log("AutomationFacilityOperate CharacterInfo is nil")
    return nil
  end
  local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
  if not bSuccess or nil == Transform then
    _SP.Logger.Log("AutomationFacilityOperate GetCurrentCharacterTransform failed")
    return nil
  end
  return Transform.Rotation:ToRotator().Yaw
end

function PerformanceHorseFlyingCore:GetViewDirection()
  local CameraManager = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0)
  if nil == CameraManager then
    _SP.Logger.Log("AutomationFacilityOperate CameraManager is nil")
    return nil
  end
  local CameraForward = CameraManager:GetActorForwardVector()
  return _SP.BaseType.FVector:new(CameraForward.x, CameraForward.y, CameraForward.z)
end

function PerformanceHorseFlyingCore:GetMoveDirection(ViewDirection, CurrentPosition, TargetPosition, MoveThreshold)
  if nil == ViewDirection or nil == CurrentPosition or nil == TargetPosition then
    return nil
  end
  local Direction = TargetPosition - CurrentPosition
  if Direction:length() < (MoveThreshold or 0) then
    return _SP.BaseType.FVector:new(0, 0, 0)
  end
  ViewDirection.z = 0
  Direction.z = 0
  local NormalView = ViewDirection:GetNormalized()
  local NormalDirection = Direction:GetNormalized()
  local CameraRight = _SP.BaseType.FVector:new(-NormalView.y, NormalView.x, 0)
  local moveX = NormalDirection:dot(CameraRight)
  local moveY = NormalDirection:dot(NormalView)
  local Move = _SP.BaseType.FVector:new(moveX, moveY, 0)
  return Move:GetNormalized()
end

function PerformanceHorseFlyingCore:SimulateMoveInput(Move)
  local inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
  inputSys:SimulateMoveInput(Move.x, Move.y, true)
end

function PerformanceHorseFlyingCore:SimulateLookInput(Move)
  local inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
  inputSys:SimulateLookInput(Move.x, Move.y, true)
end

function PerformanceHorseFlyingCore:SimulateLogicKeyInput(Key)
  local inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
  inputSys:SimulateLogicKeyInput(Key, 1.0, 1.0, true)
end

function PerformanceHorseFlyingCore:normalizeAngle(angle)
  local a = angle % 360
  if a >= 180 then
    a = a - 360
  end
  if a < -180 then
    a = a + 360
  end
  return a
end

function PerformanceHorseFlyingCore:normalizeAngle360(angle)
  local a = angle % 360
  if a < 0 then
    a = a + 360
  end
  return a
end

function PerformanceHorseFlyingCore:CheckAngleInRange(CurrentAngle, TargetAngle, angleDelta)
  local minAngle = TargetAngle - angleDelta
  local maxAngle = TargetAngle + angleDelta
  local cur = self:normalizeAngle(CurrentAngle)
  local minA = self:normalizeAngle(minAngle)
  local maxA = self:normalizeAngle(maxAngle)
  if minA <= maxA then
    return cur >= minA and cur <= maxA
  end
  return cur >= minA or cur <= maxA
end

function PerformanceHorseFlyingCore:AngleDelta(CurrentAngle, TargetAngle)
  return self:normalizeAngle(TargetAngle - CurrentAngle)
end

function PerformanceHorseFlyingCore:GetTurnDirection(CurrentAngle, TargetAngle, angleDelta)
  if self:CheckAngleInRange(CurrentAngle, TargetAngle, angleDelta) then
    return 0
  end
  local delta = self:AngleDelta(CurrentAngle, TargetAngle)
  if delta > 0 then
    return 1
  elseif delta < 0 then
    return -1
  end
  return 0
end

function PerformanceHorseFlyingCore:CheckPositionInRange(CurrentPosition, TargetPosition, Range)
  local dx = CurrentPosition.x - TargetPosition.x
  local dy = CurrentPosition.y - TargetPosition.y
  local distSq = dx * dx + dy * dy
  local rangeSq = Range * Range
  _SP.Logger.LogFormat("PerformanceHorseFlyingCore: DX=%.2f DY=%.2f Dist=%.2f Range=%.2f", dx, dy, math.sqrt(distSq), Range)
  return dx * dx + dy * dy <= Range * Range
end

function PerformanceHorseFlyingCore:CallIntervalCallback()
  if 0 == self.is_utrace then
    self:PopMessage("\233\163\158\233\169\172\232\183\145\229\155\190\233\151\180\233\154\14820\231\167\146\228\186\134\239\188\140\231\142\176\229\156\168\230\137\167\232\161\140 MemoryReport\227\128\130")
    GM4Performance.ExecuteMemReport()
  end
end

function PerformanceHorseFlyingCore:PopMessage(tips)
  local main_module = _SP.ModuleManager and _SP.ModuleManager.CurrentModule or nil
  if nil == main_module then
    _SP.Logger.LogWarn("GMSystem:IgnoreGenderAndRoleName: Current main module not found !")
    return
  end
  local popup_module = main_module:GetSubModule("Popup")
  if nil ~= popup_module then
    popup_module:GetSubModuleSystem("PopupSystem"):ShowToastWidget(tips)
  end
end

function PerformanceHorseFlyingCore:CheckIsRuningTrace()
  local CommandParseSwitches = UE.USPFunctionLibrary.GetCommandParseSwitches()
  if nil ~= CommandParseSwitches then
    for i = 1, CommandParseSwitches:Num() do
      local Command = CommandParseSwitches:Get(i)
      _SP.Logger.LogFormat("PerformanceHorseFlyingCore:CheckIsRuningTrace: %s", Command)
      _SP.Logger.LogFormat("PerformanceHorseFlyingCore: string.find(Command): %s", tostring(string.find(Command, "llmcsv")))
      if string.find(Command, "^llmcsv") then
        self.is_utrace = 0
        _SP.Logger.LogFormat("PerformanceHorseFlyingCore: self.is_utrace: %d", self.is_utrace)
      else
        self.is_utrace = 1
        _SP.Logger.LogFormat("PerformanceHorseFlyingCore: self.is_utrace: %d", self.is_utrace)
      end
    end
  end
end

function PerformanceHorseFlyingCore:RunningMode(run_mode)
  self.is_utrace = run_mode
end

return PerformanceHorseFlyingCore
