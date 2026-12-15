local GM4Performance = require("Global/GlobalSystem/AutomationSystem/Strategy/Performance/AutomationsGM4Performance")
local PerformancePressHorseFlyingCore = {}
local math = require("math")
local FileComm = require("Global/GlobalSystem/PerformanceCollection/PerformanceAutomationComm")
local ANGLE_DELTA = 1
local TARGET_RANGE = 1000
local TRUN_SPEED = 120
local DEFAULT_LOW_FPS_THRESHOLD = 30
local DEFAULT_LOW_FPS_COUNT_TRIGGER = 10
local DEFAULT_TRACE_MAX_DURATION = 600
local PerformancePressHorseFlyingState = {
  None = "None",
  Init = "Init",
  Started = "Started",
  Running = "Running",
  Done = "Done",
  Failed = "Failed"
}
PerformancePressHorseFlyingCore.path_idx = 0
PerformancePressHorseFlyingCore.lastTriggerTime = 0
PerformancePressHorseFlyingCore.state = PerformancePressHorseFlyingState.None
local PERFORMANCE_PATHS = {
  horse = "PerformanceConfig/Run_Path_Horse.txt"
}

function PerformancePressHorseFlyingCore:Init()
  self.path_idx = 0
  self.rising = false
  self.state = PerformancePressHorseFlyingState.Init
  self.lowFpsCount = 0
  self.isTracing = false
  self.traceStartTime = 0
  self.subNodeIdx = 0
  self.subNodeStartTime = 0
end

function PerformancePressHorseFlyingCore:LoadPath(file_path)
  local lines = FileComm:LoadPathFindingFileLines(file_path)
  self.paths = FileComm:ParsePathFindingPositions(lines)
end

function PerformancePressHorseFlyingCore:ParseSubNodes(subNodesStr)
  local nodes = {}
  if nil == subNodesStr or "" == subNodesStr then
    return nodes
  end
  local parts = _SP.SPUtil.split(subNodesStr, ",", true)
  for _, part in ipairs(parts) do
    local kv = _SP.SPUtil.split(part, ":", true)
    local level = tonumber(kv[1])
    local duration = tonumber(kv[2])
    if level and duration then
      nodes[#nodes + 1] = {level = level, duration = duration}
    end
  end
  return nodes
end

function PerformancePressHorseFlyingCore:ApplyQualityLevel(level)
  if _SP.GameSettingSystem == nil then
    return
  end
  _SP.GameSettingSystem:SetSettingValue(100001, level, true)
  _SP.GameSettingSystem:SetSettingValue(100101, 3, true)
  _SP.GameSettingSystem:SetSettingValue(100103, 2, true)
  self:PopMessage("\229\136\135\230\141\162\231\148\187\232\180\168\231\173\137\231\186\167\239\188\154" .. tostring(level))
  _SP.Logger.LogFormat("PerformancePressHorseFlyingCore: Switch quality to level %d, FrameRatePolicy=MobileDefault_PCUnlimited", level)
end

function PerformancePressHorseFlyingCore:TickSubNodes()
  if self.subNodes == nil or 0 == #self.subNodes or 0 == self.subNodeIdx then
    return
  end
  if self.subNodeIdx > #self.subNodes then
    return
  end
  local now = UE.USPFunctionLibrary.GetPlatformTime()
  local elapsed = now - self.subNodeStartTime
  local currentNode = self.subNodes[self.subNodeIdx]
  if elapsed >= currentNode.duration then
    self.subNodeIdx = self.subNodeIdx + 1
    if self.subNodeIdx <= #self.subNodes then
      self.subNodeStartTime = now
      local nextNode = self.subNodes[self.subNodeIdx]
      self:ApplyQualityLevel(nextNode.level)
      if nil ~= GM4Performance and nil ~= GM4Performance.SendPerfEvent then
        GM4Performance.SendPerfEvent("SCENE_END " .. self.node_id .. "_Q" .. tostring(currentNode.level) .. "\n")
        GM4Performance.SendPerfEvent("SCENE_START " .. self.node_id .. "_Q" .. tostring(nextNode.level) .. "\n")
      end
    else
      self:PopMessage("\230\137\128\230\156\137\231\148\187\232\180\168\230\161\163\228\189\141\230\181\139\232\175\149\229\174\140\230\175\149\227\128\130")
      if nil ~= GM4Performance and nil ~= GM4Performance.SendPerfEvent then
        GM4Performance.SendPerfEvent("SCENE_END " .. self.node_id .. "_Q" .. tostring(currentNode.level) .. "\n")
      end
    end
  end
end

function PerformancePressHorseFlyingCore:Start(config)
  config = config or {}
  if self.paths == nil then
    self:LoadPath({
      PERFORMANCE_PATHS.horse
    })
  end
  self:Init()
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManager then
    _SP.Logger.LogWarn("PerformancePressHorseFlyingCore: RoleManager is nil")
  end
  self.move_vec = _SP.BaseType.FVector:new(0, 0, 0)
  self.node_id = config.node_id or "PressHorseFly"
  self.traceMaxDuration = config.trace_max_duration or DEFAULT_TRACE_MAX_DURATION
  self.lowFpsThreshold = config.low_fps_threshold or DEFAULT_LOW_FPS_THRESHOLD
  self.lowFpsCountTrigger = config.low_fps_count_trigger or DEFAULT_LOW_FPS_COUNT_TRIGGER
  self.subNodes = self:ParseSubNodes(config.sub_nodes)
  GM4Performance.Performance_Horse_Flying_40000()
  self.rising = true
  self.path_idx = 1
  self.lastTriggerTime = UE.USPFunctionLibrary.GetPlatformTime()
  if #self.subNodes > 0 then
    self.subNodeIdx = 1
    self.subNodeStartTime = self.lastTriggerTime
    self:ApplyQualityLevel(self.subNodes[1].level)
  end
  self:PopMessage("\229\188\128\229\167\139\230\128\167\232\131\189\229\142\139\229\138\155\233\163\158\233\169\172\232\183\145\229\155\190\227\128\130")
  if nil ~= GM4Performance and nil ~= GM4Performance.SendPerfEvent then
    GM4Performance.SendPerfEvent("SCENE_START " .. self.node_id .. "\n")
  end
  self.state = PerformancePressHorseFlyingState.Started
end

function PerformancePressHorseFlyingCore:Landing()
  if self.rising then
    GM4Performance.Performance_Horse_Flying_20000()
    self.rising = false
  end
end

function PerformancePressHorseFlyingCore:Stop()
  self.path_idx = 0
  self:PopMessage("\230\128\167\232\131\189\229\142\139\229\138\155\233\163\158\233\169\172\232\183\145\229\155\190\231\187\147\230\157\159\227\128\130")
  self:Landing()
  if self.isTracing then
    GM4Performance.StopTrace()
    self.isTracing = false
  end
  if nil ~= GM4Performance and nil ~= GM4Performance.SendPerfEvent then
    GM4Performance.SendPerfEvent("SCENE_END " .. (self.node_id or "PressHorseFly") .. "\n")
  end
  self.state = PerformancePressHorseFlyingState.Done
end

function PerformancePressHorseFlyingCore:CheckFpsAndTrace(DeltaTime)
  if DeltaTime <= 0 then
    return
  end
  local now = UE.USPFunctionLibrary.GetPlatformTime()
  if self.isTracing then
    if now - self.traceStartTime >= self.traceMaxDuration then
      GM4Performance.StopTrace()
      self.isTracing = false
      self.lowFpsCount = 0
      self:PopMessage("UTrace\229\189\149\229\136\182\229\183\178\232\190\190\230\156\128\229\164\167\230\151\182\233\149\191\239\188\140\229\183\178\229\129\156\230\173\162\227\128\130\228\184\139\230\172\161\228\189\142\229\184\167\229\143\175\229\134\141\230\172\161\232\167\166\229\143\145\227\128\130")
      _SP.Logger.LogFormat("PerformancePressHorseFlyingCore: StopTrace (max duration %ds reached)", self.traceMaxDuration)
    end
    return
  end
  local fps = 1.0 / DeltaTime
  local threshold = self.lowFpsThreshold or DEFAULT_LOW_FPS_THRESHOLD
  local countTrigger = self.lowFpsCountTrigger or DEFAULT_LOW_FPS_COUNT_TRIGGER
  if fps < threshold then
    self.lowFpsCount = self.lowFpsCount + 1
    if countTrigger <= self.lowFpsCount then
      GM4Performance.StartTrace()
      self.isTracing = true
      self.traceStartTime = now
      self.lowFpsCount = 0
      self:PopMessage("\229\184\167\231\142\135\228\189\142\228\186\142" .. tostring(threshold) .. "\239\188\140\229\183\178\229\188\128\229\144\175UTrace\229\189\149\229\136\182\227\128\130")
      _SP.Logger.LogFormat("PerformancePressHorseFlyingCore: FPS=%.1f, StartTrace", fps)
    end
  else
    self.lowFpsCount = 0
  end
end

function PerformancePressHorseFlyingCore:Run(DeltaTime)
  if self.path_idx < 1 then
    return
  end
  self:CheckFpsAndTrace(DeltaTime)
  self:TickSubNodes()
  if self.subNodes and #self.subNodes > 0 and self.subNodeIdx > #self.subNodes then
    self:Stop()
    return
  end
  if self.path_idx > #self.paths then
    if self.subNodes and #self.subNodes > 0 and self.subNodeIdx <= #self.subNodes then
      self.path_idx = 1
    else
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
  end
  self.state = PerformancePressHorseFlyingState.Running
  local now = UE.USPFunctionLibrary.GetPlatformTime()
  if now - self.lastTriggerTime >= 20.0 then
    self.lastTriggerTime = now
    FileComm:RecordStep("\229\142\139\229\138\155\233\163\158\233\169\172", true)
    FileComm:FlushResult()
  end
  local CurrentPosition = self:GetCharacterPosition()
  local CurrentTarget = self.paths[self.path_idx]
  local CloseToTarget = self:CheckPositionInRange(CurrentPosition, CurrentTarget, TARGET_RANGE)
  if not CloseToTarget then
    local ViewDirection = self:GetViewDirection()
    local CurrentAngle = math.atan(ViewDirection.y, ViewDirection.x) * 180 / math.pi
    local CurrentPitch = math.atan(ViewDirection.z, math.sqrt(ViewDirection.x * ViewDirection.x + ViewDirection.y * ViewDirection.y)) * 180 / math.pi
    local TargetAngle = self:CalcMoveAngle(CurrentPosition, CurrentTarget)
    local y_direct = self:GetTurnDirection(CurrentAngle, TargetAngle, ANGLE_DELTA)
    if not self:CheckAngleInRange(CurrentAngle, TargetAngle, ANGLE_DELTA) then
      local LookDirection = _SP.BaseType.FVector:new(0, y_direct, 0)
      local turn_speed = 1
      if math.abs(self:AngleDelta(CurrentAngle, TargetAngle)) <= ANGLE_DELTA * 2 then
        turn_speed = 0.05
      end
      local moveAngle = LookDirection * DeltaTime * TRUN_SPEED * turn_speed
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
      self:SimulateLookInput(moveAngle)
    end
  else
    self.path_idx = self.path_idx + 1
    if self.path_idx <= #self.paths then
      self:PopMessage("\229\142\139\229\138\155\233\163\158\233\169\172\229\136\176\232\190\190\232\138\130\231\130\185\239\188\154" .. tostring(self.path_idx - 1) .. "\239\188\140\230\173\163\229\156\168\229\137\141\229\190\128\228\184\139\228\184\128\228\184\170\232\138\130\231\130\185\227\128\130")
    end
  end
end

function PerformancePressHorseFlyingCore:CalcMoveAngle(currentPos, targetPos)
  local dx = targetPos.x - currentPos.x
  local dy = targetPos.y - currentPos.y
  local rad = math.atan(dy, dx)
  return math.deg(rad)
end

function PerformancePressHorseFlyingCore:GetCharacterPosition()
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.Log("PerformancePressHorseFlyingCore: CharacterInfo is nil")
    return nil
  end
  local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
  if not bSuccess or nil == Transform then
    _SP.Logger.Log("PerformancePressHorseFlyingCore: GetCurrentCharacterTransform failed")
    return nil
  end
  return _SP.BaseType.FVector:new(Transform.Translation.X, Transform.Translation.Y, Transform.Translation.Z)
end

function PerformancePressHorseFlyingCore:GetViewDirection()
  local CameraManager = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0)
  if nil == CameraManager then
    _SP.Logger.Log("PerformancePressHorseFlyingCore: CameraManager is nil")
    return nil
  end
  local CameraForward = CameraManager:GetActorForwardVector()
  return _SP.BaseType.FVector:new(CameraForward.x, CameraForward.y, CameraForward.z)
end

function PerformancePressHorseFlyingCore:GetMoveDirection(ViewDirection, CurrentPosition, TargetPosition, MoveThreshold)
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

function PerformancePressHorseFlyingCore:SimulateMoveInput(Move)
  local inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
  inputSys:SimulateMoveInput(Move.x, Move.y, true)
end

function PerformancePressHorseFlyingCore:SimulateLookInput(Move)
  local inputSys = _SP.ModuleManager.CurrentModule.SubModules.InputSystem.SubSystems.InputSystem
  inputSys:SimulateLookInput(Move.x, Move.y, true)
end

function PerformancePressHorseFlyingCore:normalizeAngle(angle)
  local a = angle % 360
  if a >= 180 then
    a = a - 360
  end
  if a < -180 then
    a = a + 360
  end
  return a
end

function PerformancePressHorseFlyingCore:CheckAngleInRange(CurrentAngle, TargetAngle, angleDelta)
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

function PerformancePressHorseFlyingCore:AngleDelta(CurrentAngle, TargetAngle)
  return self:normalizeAngle(TargetAngle - CurrentAngle)
end

function PerformancePressHorseFlyingCore:GetTurnDirection(CurrentAngle, TargetAngle, angleDelta)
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

function PerformancePressHorseFlyingCore:CheckPositionInRange(CurrentPosition, TargetPosition, Range)
  local dx = CurrentPosition.x - TargetPosition.x
  local dy = CurrentPosition.y - TargetPosition.y
  return dx * dx + dy * dy <= Range * Range
end

function PerformancePressHorseFlyingCore:PopMessage(tips)
  local main_module = _SP.ModuleManager and _SP.ModuleManager.CurrentModule or nil
  if nil == main_module then
    return
  end
  local popup_module = main_module:GetSubModule("Popup")
  if nil ~= popup_module then
    popup_module:GetSubModuleSystem("PopupSystem"):ShowToastWidget(tips)
  end
end

return PerformancePressHorseFlyingCore
