local s_CSM_AS_3DAudioSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MusicDefine = require("Global/GlobalSystem/MusicManager/MusicDefine")
local STATE_OUTSIDE = "Outside"
local STATE_BETWEEN = "Between"
local STATE_INSIDE = "Inside"
local ENTER_RATIO = 1.0
local LEAVE_RATIO = 1.1
local RTPC_INSIDE = 0
local RTPC_BETWEEN = 100
local EMITTER_SMOOTH_ALPHA = 0.3
local AMBIENCE_DOOR_INDOOR = 30051
local AMBIENCE_DOOR_OUTDOOR = 30052
local AMBIENCE_SFXDOOR_INDOOR = 30191
local AMBIENCE_SFXDOOR_OUTDOOR = 30192
local AREA_LAST_EVENT_IDS = {
  [AMBIENCE_DOOR_INDOOR] = true,
  [AMBIENCE_DOOR_OUTDOOR] = true,
  [AMBIENCE_SFXDOOR_INDOOR] = true,
  [AMBIENCE_SFXDOOR_OUTDOOR] = true
}
local DEBUG_VERBOSE = false
local DEBUG_CULL = false
local DEBUG_TRANSITION = true
local DEBUG_SPAWN = false
local DEBUG_LIFECYCLE = false
local DEBUG_PAUSE = false
local DEBUG_POINT_GATE = false
local POINT_GATE_LOG_INTERVAL = 5
local POINT_GATE_INTERVAL = 1.0
local POINT_GATE_LOG_MAX_IDS = 8
local DEBUG_DRAW = false
local DEBUG_DRAW_VOLUME = false
local DEBUG_DRAW_AREA = false
local DEBUG_DRAW_POINT = false
local DEBUG_DRAW_CULL = false
local DEBUG_DRAW_RADIUS = 5000
local POINT_PREVIEW_INTERVAL = 0.1
local AUDIO_INSTANCE_VIS_REFRESH_TIME = 0.1
local AUDIO_INSTANCE_VIS_SPHERE_LIFE_TIME = 0.2
local DEFERRED_STATE_CHANGE_BUDGET = 8
local POINT_ACTIVATE_BUDGET = 3
local LOG_PREFIX = "[3DAudio:"
local g_bTestOverrideWarned = false

local function DBG(category, fmt, ...)
  local on
  if "verbose" == category then
    on = DEBUG_VERBOSE
  elseif "cull" == category then
    on = DEBUG_CULL
  elseif "transition" == category then
    on = DEBUG_TRANSITION
  elseif "spawn" == category then
    on = DEBUG_SPAWN
  elseif "lifecycle" == category then
    on = DEBUG_LIFECYCLE
  elseif "pause" == category then
    on = DEBUG_PAUSE
  elseif "pointgate" == category then
    on = DEBUG_POINT_GATE
  end
  if not on then
    return
  end
  _SP.Logger.Log(LOG_PREFIX .. category .. "] " .. string.format(fmt, ...))
end

local function INFO(category, fmt, ...)
  _SP.Logger.Log(LOG_PREFIX .. category .. "] " .. string.format(fmt, ...))
end

local function WARN(category, fmt, ...)
  _SP.Logger.LogWarn(LOG_PREFIX .. category .. "] " .. string.format(fmt, ...))
end

local AudioStatus = {}
AudioStatus.__index = AudioStatus

function AudioStatus.new()
  local self = setmetatable({}, AudioStatus)
  self.Config = nil
  self.bAsyncLoad = false
  self.playingID = nil
  self.bActive = false
  self.bInside = false
  self.State = STATE_OUTSIDE
  self.TransformAudioEmitterID = nil
  self.LastEmitterPoint = nil
  self.CullCenterX = 0
  self.CullCenterY = 0
  self.CullCenterZ = 0
  self.CullRadius = 0
  self.bCullReady = false
  return self
end

local function VecGet(v)
  return v.x or v.X or 0, v.y or v.Y or 0, v.z or v.Z or 0
end

local function SquaredDistance(a, b)
  local ax, ay, az = VecGet(a)
  local bx, by, bz = VecGet(b)
  local dx = ax - bx
  local dy = ay - by
  local dz = az - bz
  return dx * dx + dy * dy + dz * dz
end

local function MakeVec(x, y, z)
  return _SP.BaseType.FVector:new(x, y, z)
end

local MULTI_POSITION_DISABLED = 0
local MULTI_POSITION_SOURCES = 1
local MULTI_POSITION_DIRECTIONS = 2

local function GetPointMultiPositionMode(audioConfig)
  local mode = tonumber(audioConfig and audioConfig.MultiPositionMode)
  if nil == mode then
    return MULTI_POSITION_SOURCES
  end
  if mode < MULTI_POSITION_DISABLED or mode > MULTI_POSITION_DIRECTIONS then
    return MULTI_POSITION_SOURCES
  end
  return mode
end

local function IsControlledByTask(audioConfig)
  if nil == audioConfig then
    return false
  end
  return 1 == audioConfig.ControlledByTask
end

local function LerpVec(cur, target, alpha)
  local cx, cy, cz = VecGet(cur)
  local tx, ty, tz = VecGet(target)
  return MakeVec(cx + (tx - cx) * alpha, cy + (ty - cy) * alpha, cz + (tz - cz) * alpha)
end

function s_CSM_AS_3DAudioSystem:OnConstruct(waitingList)
  DBG("lifecycle", "OnConstruct")
  self.AccTime = 0
  self.TickInterval = 0.1
  self.ActivePauseTickFloors = {}
  self.PauseTickFloor = 0
  self.bForceTickNext = false
  self.HeightRTPCUpdateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHeightUpdatedForAudioRTPC, self, self.CPPCallback_OnHeightUpdatedForAudioRTPC)
  self.AudioStatusMap = {}
  self.ActiveList = {}
  self.ActiveIndex = {}
  self.ActivePointList = {}
  self.ActivePointIndex = {}
  self.PointPreviewModes = {
    [MULTI_POSITION_DISABLED] = true,
    [MULTI_POSITION_SOURCES] = true,
    [MULTI_POSITION_DIRECTIONS] = true
  }
  self.PointPreviewIgnoreDistance = false
  self.PointPreviewAudioID = nil
  self.PointPreviewShowAttenuation = true
  self.PointPreviewAccTime = 0
  self.bAudioInstanceVisualization = false
  self.bAudioInstanceAttenuation = false
  self.AudioInstanceVisualizationAccTime = 0
  self.AreaLeaveQueue = {}
  self.AreaEnterQueue = {}
  self.AreaDeferredQueue = {}
  self.PendingStateChanges = {}
  self.PendingStateChangeHead = 1
  self.PendingStateChangeTail = 0
  self.PendingStateByID = {}
  self.PendingPointActivations = {}
  self.PendingPointActivationHead = 1
  self.PendingPointActivationTail = 0
  self.PendingPointActivationByID = {}
  self.PointCullDistance = 0
  self.MaxPointPerAudioID = 0
  self.MaxActivePointNum = 0
  self.PointGateOnCount = 0
  self.PointGateOnByAudioID = {}
  self.bPointGateDirty = false
  self.PointGateAccTime = 0
  self.GatedPointList = {}
  self.GatedPointIndex = {}
  self.PointGateCandidates = {}
  self.PointGateGroupScratch = {}
  self.bHasPlayerLocation = false
  self.LastPlayerX, self.LastPlayerY, self.LastPlayerZ = 0, 0, 0
  self:ResetPointGateStats()
end

function s_CSM_AS_3DAudioSystem:ResetPointGateStats()
  self.PointGateStats = {
    AccTime = 0,
    Evals = 0,
    TotalMs = 0,
    MaxMs = 0,
    SumCandidates = 0,
    MaxCandidates = 0,
    Started = 0,
    Stopped = 0,
    Admitted = 0,
    Rejected = 0
  }
end

function s_CSM_AS_3DAudioSystem:LogPointGateSummary(DeltaTime)
  local stats = self.PointGateStats
  stats.AccTime = stats.AccTime + DeltaTime
  if stats.AccTime < POINT_GATE_LOG_INTERVAL then
    return
  end
  local groups = 0
  for _, count in pairs(self.PointGateOnByAudioID) do
    if count > 0 then
      groups = groups + 1
    end
  end
  local evals = stats.Evals
  DBG("pointgate", "summary %.1fs: dist=%.0f perID=%d max=%d activePoints=%d gated=%d on=%d groups=%d | evals=%d avgMs=%.3f maxMs=%.3f avgCand=%.1f maxCand=%d | started=%d stopped=%d admitted=%d rejected=%d", stats.AccTime, self.PointCullDistance, self.MaxPointPerAudioID, self.MaxActivePointNum, #self.ActivePointList, #self.GatedPointList, self.PointGateOnCount, groups, evals, evals > 0 and stats.TotalMs / evals or 0, stats.MaxMs, evals > 0 and stats.SumCandidates / evals or 0, stats.MaxCandidates, stats.Started, stats.Stopped, stats.Admitted, stats.Rejected)
  self:ResetPointGateStats()
end

function s_CSM_AS_3DAudioSystem:OnInitialize(waitingList)
  if not g_bTestOverrideWarned then
    WARN("test_override", "AttenuationDistance hardcoded to 2400 for testing (config table broken). This warning prints once per process.")
    g_bTestOverrideWarned = true
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.SPLEAudioEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.DeferredStateChangeTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  _SP.AudioUtil:OnInitialize(self.ParentSubModule.SubModuleConfig.DynamicScaleConfig)
  self:ApplyScaleLevelConfig(_SP.AudioUtil:GetAudioScaleLevelConfig())
end

function s_CSM_AS_3DAudioSystem:OnActive()
end

function s_CSM_AS_3DAudioSystem:OnClear(waitingList)
end

local function IsTaskPoint(audioStatus)
  return nil ~= audioStatus and nil ~= audioStatus.Config and IsControlledByTask(audioStatus.Config) and 0 == audioStatus.Config.VolumeType
end

function s_CSM_AS_3DAudioSystem:PlayTaskControlledAudio(InstanceID)
  local audioStatus = self.AudioStatusMap[InstanceID]
  if nil == audioStatus or nil == audioStatus.Config then
    INFO("task", "Play id=%s skipped: instance not loaded", tostring(InstanceID))
    return
  end
  if not IsTaskPoint(audioStatus) then
    _SP.Logger.LogError(string.format("3DAudioSystem:PlayTaskControlledAudio requires a ControlledByTask point, InstanceID=%s ControlledByTask=%s VolumeType=%s", tostring(InstanceID), tostring(audioStatus.Config.ControlledByTask), tostring(audioStatus.Config.VolumeType)))
    return
  end
  if audioStatus.bActive ~= true then
    INFO("task", "Play id=%s skipped: instance not Active (no catch-up)", tostring(InstanceID))
    return
  end
  self:StopPoint(InstanceID, audioStatus)
  local path = self:StartPoint(InstanceID, audioStatus)
  INFO("task", "Play id=%s event=%s path=%s", tostring(InstanceID), tostring(audioStatus.Config.EventID), path)
end

function s_CSM_AS_3DAudioSystem:StopTaskControlledAudio(InstanceID)
  local audioStatus = InstanceID and self.AudioStatusMap[InstanceID]
  if not IsTaskPoint(audioStatus) then
    INFO("task", "Stop id=%s skipped: not a loaded ControlledByTask point", tostring(InstanceID))
    return
  end
  INFO("task", "Stop id=%s active=%s multi=%s playingID=%s", tostring(InstanceID), tostring(audioStatus.bActive), tostring(audioStatus.bMultiPositionActive == true), tostring(audioStatus.playingID))
  self:StopPoint(InstanceID, audioStatus)
end

function s_CSM_AS_3DAudioSystem:StopAllTaskControlledAudio()
  local count = 0
  for id, audioStatus in pairs(self.AudioStatusMap) do
    if IsTaskPoint(audioStatus) then
      self:StopPoint(id, audioStatus)
      count = count + 1
    end
  end
  INFO("task", "StopAll stopped %d task points", count)
end

function s_CSM_AS_3DAudioSystem:StartPoint(id, audioStatus)
  if self:IsMultiPositionLoopPoint(id, audioStatus) and self:RegisterMultiPositionPoint(id, audioStatus) then
    _SP.AudioUtil.ActivateMultiPositionPoint(id)
    audioStatus.bMultiPositionActive = true
    return "MultiPosition"
  end
  self:QueuePendingPointActivation(id)
  return "SinglePointQueue"
end

function s_CSM_AS_3DAudioSystem:StopPoint(id, audioStatus)
  self:CancelPendingPointActivation(id)
  if audioStatus.bMultiPositionActive then
    _SP.AudioUtil.DeactivateMultiPositionPoint(id)
    audioStatus.bMultiPositionActive = nil
  end
  self:ExecuteActionByID(id)
end

local function ComparePointGateSortKey(a, b)
  return a.PointGateSortKey < b.PointGateSortKey
end

function s_CSM_AS_3DAudioSystem:IsPointGateEligible(audioStatus)
  local eligible = audioStatus.bPointGateEligible
  if nil == eligible then
    local cfg = audioStatus.Config
    local eventID = cfg and tonumber(cfg.EventID) or 0
    eligible = nil ~= cfg and 0 == cfg.VolumeType and not IsControlledByTask(cfg) and nil ~= cfg.Position and eventID > 0 and _SP.AudioUtil.IsAudioEventLoop(eventID) == true
    if eligible then
      audioStatus.PosX, audioStatus.PosY, audioStatus.PosZ = VecGet(cfg.Position)
      audioStatus.PointGateAudioID = eventID
    end
    audioStatus.bPointGateEligible = eligible
  end
  return eligible
end

function s_CSM_AS_3DAudioSystem:AddToGatedPointList(id, audioStatus)
  if self.GatedPointIndex[id] ~= nil then
    return
  end
  audioStatus.PointGateID = id
  local n = #self.GatedPointList + 1
  self.GatedPointList[n] = id
  self.GatedPointIndex[id] = n
end

function s_CSM_AS_3DAudioSystem:RemoveFromGatedPointList(id)
  local idx = self.GatedPointIndex[id]
  if nil == idx then
    return
  end
  local list = self.GatedPointList
  local lastId = list[#list]
  list[idx] = lastId
  self.GatedPointIndex[lastId] = idx
  list[#list] = nil
  self.GatedPointIndex[id] = nil
end

function s_CSM_AS_3DAudioSystem:CanAdmitGatedPoint(audioStatus)
  local maxNum = self.MaxActivePointNum
  if maxNum > 0 and maxNum <= self.PointGateOnCount then
    return false
  end
  local perID = self.MaxPointPerAudioID
  if perID > 0 and perID <= (self.PointGateOnByAudioID[audioStatus.PointGateAudioID] or 0) then
    return false
  end
  local cullDistance = self.PointCullDistance
  if cullDistance <= 0 or not self.bHasPlayerLocation then
    return true
  end
  local dx = self.LastPlayerX - audioStatus.PosX
  local dy = self.LastPlayerY - audioStatus.PosY
  local dz = self.LastPlayerZ - audioStatus.PosZ
  return dx * dx + dy * dy + dz * dz <= cullDistance * cullDistance
end

function s_CSM_AS_3DAudioSystem:ChangePointGateOnCount(audioStatus, delta)
  self.PointGateOnCount = math.max(self.PointGateOnCount + delta, 0)
  local audioID = audioStatus.PointGateAudioID
  if nil ~= audioID then
    local count = (self.PointGateOnByAudioID[audioID] or 0) + delta
    self.PointGateOnByAudioID[audioID] = count > 0 and count or nil
  end
end

function s_CSM_AS_3DAudioSystem:StartGatedPoint(id, audioStatus)
  if audioStatus.bPointGateOn then
    return
  end
  audioStatus.bPointGateOn = true
  self:ChangePointGateOnCount(audioStatus, 1)
  self:StartPoint(id, audioStatus)
end

function s_CSM_AS_3DAudioSystem:StopGatedPoint(id, audioStatus)
  if not audioStatus.bPointGateOn then
    return
  end
  audioStatus.bPointGateOn = false
  self:ChangePointGateOnCount(audioStatus, -1)
  self:StopPoint(id, audioStatus)
end

function s_CSM_AS_3DAudioSystem:ResetPointGate(id, audioStatus)
  self:RemoveFromGatedPointList(id)
  if audioStatus.bPointGateOn then
    audioStatus.bPointGateOn = false
    self:ChangePointGateOnCount(audioStatus, -1)
  end
end

function s_CSM_AS_3DAudioSystem:EvaluatePointGate(px, py, pz)
  local cullDistance = self.PointCullDistance
  local perID = self.MaxPointPerAudioID
  local maxNum = self.MaxActivePointNum
  if cullDistance <= 0 and perID <= 0 and maxNum <= 0 and not self.bPointGateDirty then
    return
  end
  self.bPointGateDirty = false
  local t0 = DEBUG_POINT_GATE and os.clock() or 0
  local enter2 = cullDistance * cullDistance
  local leaveDistance = cullDistance * LEAVE_RATIO
  local leave2 = leaveDistance * leaveDistance
  local onBias = 1 / (LEAVE_RATIO * LEAVE_RATIO)
  local bNoDistance = cullDistance <= 0
  local map = self.AudioStatusMap
  local list = self.GatedPointList
  local candidates = self.PointGateCandidates
  local n = 0
  for i = 1, #list do
    local audioStatus = map[list[i]]
    if nil ~= audioStatus then
      audioStatus.bPointGateWant = false
      local dx = px - audioStatus.PosX
      local dy = py - audioStatus.PosY
      local dz = pz - audioStatus.PosZ
      local d2 = dx * dx + dy * dy + dz * dz
      local bOn = audioStatus.bPointGateOn
      if bNoDistance or d2 <= (bOn and leave2 or enter2) then
        n = n + 1
        candidates[n] = audioStatus
        audioStatus.PointGateSortKey = bOn and d2 * onBias or d2
      end
    end
  end
  for i = #candidates, n + 1, -1 do
    candidates[i] = nil
  end
  local keep = 0
  if perID > 0 or maxNum > 0 and maxNum < n then
    table.sort(candidates, ComparePointGateSortKey)
    local groupCount = self.PointGateGroupScratch
    for i = 1, n do
      if maxNum > 0 and maxNum <= keep then
        break
      end
      local audioStatus = candidates[i]
      local audioID = audioStatus.PointGateAudioID
      local count = groupCount[audioID] or 0
      if perID <= 0 or perID > count then
        groupCount[audioID] = count + 1
        audioStatus.bPointGateWant = true
        keep = keep + 1
      end
    end
    for i = 1, n do
      groupCount[candidates[i].PointGateAudioID] = nil
    end
  else
    for i = 1, n do
      candidates[i].bPointGateWant = true
    end
    keep = n
  end
  local stopped, started = 0, 0
  local stopIDs, startIDs
  for i = 1, #list do
    local id = list[i]
    local audioStatus = map[id]
    if nil ~= audioStatus and audioStatus.bPointGateOn and not audioStatus.bPointGateWant then
      self:StopGatedPoint(id, audioStatus)
      stopped = stopped + 1
      if DEBUG_POINT_GATE and stopped <= POINT_GATE_LOG_MAX_IDS then
        local dx, dy, dz = px - audioStatus.PosX, py - audioStatus.PosY, pz - audioStatus.PosZ
        stopIDs = (stopIDs and stopIDs .. " " or "") .. string.format("%s(%s,%.0f)", tostring(id), tostring(audioStatus.PointGateAudioID), math.sqrt(dx * dx + dy * dy + dz * dz))
      end
    end
  end
  for i = 1, n do
    local audioStatus = candidates[i]
    if audioStatus.bPointGateWant and not audioStatus.bPointGateOn then
      local id = audioStatus.PointGateID
      self:StartGatedPoint(id, audioStatus)
      started = started + 1
      if DEBUG_POINT_GATE and started <= POINT_GATE_LOG_MAX_IDS then
        startIDs = (startIDs and startIDs .. " " or "") .. string.format("%s(%s,%.0f)", tostring(id), tostring(audioStatus.PointGateAudioID), math.sqrt(audioStatus.PointGateSortKey))
      end
    end
  end
  if DEBUG_POINT_GATE then
    local ms = (os.clock() - t0) * 1000
    local stats = self.PointGateStats
    stats.Evals = stats.Evals + 1
    stats.TotalMs = stats.TotalMs + ms
    if ms > stats.MaxMs then
      stats.MaxMs = ms
    end
    stats.SumCandidates = stats.SumCandidates + n
    if n > stats.MaxCandidates then
      stats.MaxCandidates = n
    end
    stats.Started = stats.Started + started
    stats.Stopped = stats.Stopped + stopped
    if stopped > 0 or started > 0 then
      DBG("pointgate", "change: gated=%d cand=%d keep=%d on=%d ms=%.3f | start=%d [%s] | stop=%d [%s]", #list, n, keep, self.PointGateOnCount, ms, started, startIDs or "", stopped, stopIDs or "")
    end
  end
end

function s_CSM_AS_3DAudioSystem:ApplyScaleLevelConfig(LevelConfig)
  if nil == LevelConfig then
    return
  end
  self.TickInterval = tonumber(LevelConfig.AudioTickInterval) or self.TickInterval
  local cullDistance = math.max(tonumber(LevelConfig.PointCullDistance) or 0, 0)
  local perID = math.max(math.floor(tonumber(LevelConfig.MaxPointPerAudioID) or 0), 0)
  local maxNum = math.max(math.floor(tonumber(LevelConfig.MaxActivePointNum) or 0), 0)
  if cullDistance ~= self.PointCullDistance or perID ~= self.MaxPointPerAudioID or maxNum ~= self.MaxActivePointNum then
    self.PointCullDistance = cullDistance
    self.MaxPointPerAudioID = perID
    self.MaxActivePointNum = maxNum
    self.bPointGateDirty = true
  end
  INFO("scale", "ApplyScaleLevelConfig tick=%.2f pointCullDistance=%.0f maxPointPerAudioID=%d maxActivePointNum=%d", self.TickInterval, self.PointCullDistance, self.MaxPointPerAudioID, self.MaxActivePointNum)
end

function s_CSM_AS_3DAudioSystem:OnUnInitialize()
  DBG("lifecycle", "OnUnInitialize")
  if self.DeferredStateChangeTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.DeferredStateChangeTickHandle)
    self.DeferredStateChangeTickHandle = nil
  end
  self:ClearCache()
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.HeightRTPCUpdateEventID)
  self.HeightRTPCUpdateEventID = nil
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  _SP.AudioUtil:OnUnInitialize()
end

function s_CSM_AS_3DAudioSystem:ClearCache()
  self:StopAll()
  self.AudioStatusMap = {}
  self.ActiveList = {}
  self.ActiveIndex = {}
  self.ActivePointList = {}
  self.ActivePointIndex = {}
  self.PointPreviewAccTime = 0
  self.AudioInstanceVisualizationAccTime = 0
  self.PendingStateChanges = {}
  self.PendingStateChangeHead = 1
  self.PendingStateChangeTail = 0
  self.PendingStateByID = {}
  self.PendingPointActivations = {}
  self.PendingPointActivationHead = 1
  self.PendingPointActivationTail = 0
  self.PendingPointActivationByID = {}
end

function s_CSM_AS_3DAudioSystem:LoadAudioConfig(TableType, id)
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus then
    audioStatus = AudioStatus.new()
  end
  if nil == audioStatus.Config then
    DBG("lifecycle", "LoadAudioConfig try id=%d", id)
    audioStatus.Config = _SP.DataManager:GetTableRowByID(TableType, id)
    self.AudioStatusMap[id] = audioStatus
    if nil ~= audioStatus.Config then
      DBG("lifecycle", "LoadAudioConfig ok id=%d", id)
      self:ValidateConfig(audioStatus, id)
    end
  end
end

function s_CSM_AS_3DAudioSystem:ValidateConfig(audioStatus, id)
  local cfg = audioStatus.Config
  if nil == cfg then
    return
  end
  local volumeType = cfg.VolumeType
  if 1 == volumeType or 2 == volumeType then
    local boxArray = cfg.BoxArray
    if nil == boxArray or 0 == #boxArray then
      WARN("config", "id=%s VolumeType=%d but BoxArray empty, disabled", tostring(id), volumeType)
    end
    if 2 == volumeType then
      local R = cfg.AttenuationDistance
      if nil == R or R <= 0 then
        WARN("config", "id=%s VolumeType=2 invalid AttenuationDistance=%s, disabled", tostring(id), tostring(R))
      end
    end
    local intoCount = cfg.IntoVolumeEventID and #cfg.IntoVolumeEventID or 0
    if 2 == volumeType and 0 == intoCount then
      WARN("config", "id=%s VolumeType=2 IntoVolumeEventID empty, ambience disabled", tostring(id))
    end
  end
end

function s_CSM_AS_3DAudioSystem:BuildCullSphere(audioStatus, id)
  if audioStatus.Config and 0 == audioStatus.Config.VolumeType then
    audioStatus.bCullReady = false
    return
  end
  local ok, cx, cy, cz, r = _SP.AudioUtil.GetAudioBoxBounds(id)
  if not ok then
    audioStatus.bCullReady = false
    DBG("cull", "id=%s, no box registered in C++ -> audio disabled", tostring(id))
    return
  end
  audioStatus.CullCenterX = cx
  audioStatus.CullCenterY = cy
  audioStatus.CullCenterZ = cz
  audioStatus.CullRadius = r
  audioStatus.bCullReady = true
  local cullR = self:GetCullRadius(audioStatus)
  audioStatus.CullRadiusSq = cullR * cullR
  if DEBUG_CULL then
    local boxArray = audioStatus.Config and audioStatus.Config.BoxArray
    DBG("cull", "id=%s, build sphere center=(%.1f,%.1f,%.1f) radius=%.1f boxes=%d", tostring(id), cx, cy, cz, r, boxArray and #boxArray or 0)
  end
end

function s_CSM_AS_3DAudioSystem:LoadAudioEvent(id)
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus or nil == audioStatus.Config then
    return
  end
  local volumeType = audioStatus.Config.VolumeType
  local AudioConfig = audioStatus.Config
  if 0 == volumeType then
    local eventID = tonumber(AudioConfig.EventID) or 0
    if eventID > 0 then
      _SP.AudioUtil.LoadAudioEventAssetAsync(eventID)
    end
  elseif 1 == volumeType or 2 == volumeType then
    if AudioConfig.IntoVolumeEventID then
      for i = 1, #AudioConfig.IntoVolumeEventID do
        local eventID = tonumber(AudioConfig.IntoVolumeEventID[i]) or 0
        if eventID > 0 then
          _SP.AudioUtil.LoadAudioEventAssetAsync(eventID)
        end
      end
    end
    if AudioConfig.LeaveVolumeEventID then
      for i = 1, #AudioConfig.LeaveVolumeEventID do
        local eventID = tonumber(AudioConfig.LeaveVolumeEventID[i]) or 0
        if eventID > 0 then
          _SP.AudioUtil.LoadAudioEventAssetAsync(eventID)
        end
      end
    end
  end
end

function s_CSM_AS_3DAudioSystem:ReleaseAudioEvent(id)
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus or nil == audioStatus.Config then
    return
  end
  local volumeType = audioStatus.Config.VolumeType
  local AudioConfig = audioStatus.Config
  if 0 == volumeType then
    local eventID = tonumber(AudioConfig.EventID) or 0
    if eventID > 0 then
      _SP.AudioUtil.ReleaseAudioEventAsset(eventID)
    end
  elseif 1 == volumeType or 2 == volumeType then
    if AudioConfig.IntoVolumeEventID then
      for i = 1, #AudioConfig.IntoVolumeEventID do
        local eventID = tonumber(AudioConfig.IntoVolumeEventID[i])
        if nil ~= eventID and eventID > 0 then
          _SP.AudioUtil.ReleaseAudioEventAsset(eventID)
        end
      end
    end
    if AudioConfig.LeaveVolumeEventID then
      for i = 1, #AudioConfig.LeaveVolumeEventID do
        local eventID = tonumber(AudioConfig.LeaveVolumeEventID[i])
        if nil ~= eventID and eventID > 0 then
          _SP.AudioUtil.ReleaseAudioEventAsset(eventID)
        end
      end
    end
  end
end

function s_CSM_AS_3DAudioSystem:AddAudioBox(id)
  local audioConfig = self.AudioStatusMap[id].Config
  if nil ~= audioConfig then
    _SP.AudioUtil.AddAudioBox(id, audioConfig.BoxArray)
  end
end

function s_CSM_AS_3DAudioSystem:RegisterMultiPositionPoint(id, audioStatus)
  local config = audioStatus and audioStatus.Config
  if nil == config or 0 ~= config.VolumeType then
    return false
  end
  local mode = GetPointMultiPositionMode(config)
  if mode == MULTI_POSITION_DISABLED then
    return false
  end
  local eventID = tonumber(config.EventID) or 0
  if eventID <= 0 or nil == config.Position then
    WARN("config", "MultiPosition Point id=%s invalid event/position, fallback to single point", tostring(id))
    return false
  end
  _SP.AudioUtil.RegisterMultiPositionPoint(id, eventID, config.Position, mode)
  return true
end

function s_CSM_AS_3DAudioSystem:IsMultiPositionLoopPoint(id, audioStatus)
  local config = audioStatus and audioStatus.Config
  if nil == config or 0 ~= config.VolumeType then
    return false
  end
  local mode = GetPointMultiPositionMode(config)
  if mode == MULTI_POSITION_DISABLED then
    return false
  end
  local eventID = tonumber(config.EventID) or 0
  if eventID <= 0 or not _SP.AudioUtil.IsAudioEventLoop(eventID) then
    WARN("config", "Point id=%s AudioID=%s is not a Loop Event; fallback to single-point path", tostring(id), tostring(config.EventID))
    return false
  end
  return true
end

function s_CSM_AS_3DAudioSystem:CleanupVolumeAudio(audioStatus, id, reason)
  local volumeType = audioStatus.Config.VolumeType
  if 1 == volumeType then
    if audioStatus.bInside then
      if DEBUG_TRANSITION then
        DBG("transition", "%s id=%s Area: forced Leave", reason, tostring(id))
      end
      self:PlayAreaLeave2D(audioStatus.Config)
      audioStatus.bInside = false
    end
  elseif 2 == volumeType then
    if audioStatus.TransformAudioEmitterID ~= nil then
      if DEBUG_TRANSITION then
        DBG("transition", "%s id=%s Volume: hard stop emitter=%s", reason, tostring(id), tostring(audioStatus.TransformAudioEmitterID))
      end
      if _SP.AudioUtil.IsEmitterIDValid(audioStatus.TransformAudioEmitterID) then
        _SP.AudioUtil.StopAudioOnTransform(audioStatus.TransformAudioEmitterID, "3DAudioSystem_Cleanup_" .. tostring(reason))
      end
      audioStatus.TransformAudioEmitterID = nil
    end
    audioStatus.State = STATE_OUTSIDE
    audioStatus.LastEmitterPoint = nil
  end
  audioStatus.bActive = false
  self:RemoveFromActiveList(id)
end

function s_CSM_AS_3DAudioSystem:ActivatePoint(id, audioStatus)
  local audioConfig = audioStatus.Config
  local eventID = tonumber(audioConfig.EventID) or 0
  local location = audioConfig.Position
  if eventID <= 0 or nil == location then
    WARN("config", "ActivatePoint id=%s invalid config (eventID=%s position=%s), skipped", tostring(id), tostring(audioConfig.EventID), tostring(location))
    return
  end
  if nil ~= audioStatus.playingID then
    DBG("lifecycle", "ActivatePoint skip: id=%s event=%d already playing", tostring(id), eventID)
    return
  end
  if not audioStatus.bAsyncLoad then
    self:LoadAudioEvent(id)
    audioStatus.bAsyncLoad = true
  end
  local PlayingID = self:PlayAudioAtLocationAsync(eventID, location)
  if 0 ~= PlayingID then
    audioStatus.playingID = PlayingID
  end
end

function s_CSM_AS_3DAudioSystem:AddToActiveList(id)
  if self.ActiveIndex[id] ~= nil then
    return
  end
  local n = #self.ActiveList + 1
  self.ActiveList[n] = id
  self.ActiveIndex[id] = n
end

function s_CSM_AS_3DAudioSystem:RemoveFromActiveList(id)
  local idx = self.ActiveIndex[id]
  if nil == idx then
    return
  end
  local list = self.ActiveList
  local n = #list
  local lastId = list[n]
  list[idx] = lastId
  self.ActiveIndex[lastId] = idx
  list[n] = nil
  self.ActiveIndex[id] = nil
end

function s_CSM_AS_3DAudioSystem:AddToActivePointList(id)
  if self.ActivePointIndex[id] ~= nil then
    return
  end
  local n = #self.ActivePointList + 1
  self.ActivePointList[n] = id
  self.ActivePointIndex[id] = n
end

function s_CSM_AS_3DAudioSystem:RemoveFromActivePointList(id)
  local idx = self.ActivePointIndex[id]
  if nil == idx then
    return
  end
  local list = self.ActivePointList
  local lastId = list[#list]
  list[idx] = lastId
  self.ActivePointIndex[lastId] = idx
  list[#list] = nil
  self.ActivePointIndex[id] = nil
end

function s_CSM_AS_3DAudioSystem:CancelPendingStateChange(id)
  local pending = self.PendingStateByID[id]
  if nil ~= pending then
    pending.cancelled = true
  end
end

function s_CSM_AS_3DAudioSystem:QueueDeferredStateChange(state, id)
  if nil == id then
    return
  end
  local pending = self.PendingStateByID[id]
  if nil ~= pending then
    pending.state = state
    pending.cancelled = false
    return
  end
  local tail = (self.PendingStateChangeTail or 0) + 1
  local entry = {
    id = id,
    state = state,
    cancelled = false
  }
  self.PendingStateChanges[tail] = entry
  self.PendingStateChangeTail = tail
  self.PendingStateByID[id] = entry
end

function s_CSM_AS_3DAudioSystem:CancelPendingPointActivation(id)
  local pending = self.PendingPointActivationByID[id]
  if nil ~= pending then
    pending.cancelled = true
  end
end

function s_CSM_AS_3DAudioSystem:QueuePendingPointActivation(id)
  if nil == id then
    return
  end
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus or nil == audioStatus.Config then
    return
  end
  if nil ~= audioStatus.playingID then
    return
  end
  local pending = self.PendingPointActivationByID[id]
  if nil ~= pending then
    pending.cancelled = false
    return
  end
  local tail = (self.PendingPointActivationTail or 0) + 1
  local entry = {id = id, cancelled = false}
  self.PendingPointActivations[tail] = entry
  self.PendingPointActivationTail = tail
  self.PendingPointActivationByID[id] = entry
end

function s_CSM_AS_3DAudioSystem:ProcessPendingPointActivations()
  local queue = self.PendingPointActivations
  local head = self.PendingPointActivationHead or 1
  local tail = self.PendingPointActivationTail or 0
  local processed = 0
  local scanned = 0
  local scanBudget = POINT_ACTIVATE_BUDGET * 4
  while head <= tail and processed < POINT_ACTIVATE_BUDGET and scanned < scanBudget do
    local entry = queue[head]
    queue[head] = nil
    head = head + 1
    scanned = scanned + 1
    if nil ~= entry and self.PendingPointActivationByID[entry.id] == entry then
      local audioStatus = self.AudioStatusMap[entry.id]
      local audioConfig = audioStatus and audioStatus.Config
      if entry.cancelled then
        self.PendingPointActivationByID[entry.id] = nil
      elseif nil == audioStatus then
        self.PendingPointActivationByID[entry.id] = nil
      elseif nil == audioConfig then
        self.PendingPointActivationByID[entry.id] = nil
      elseif 0 == audioConfig.VolumeType then
        self.PendingPointActivationByID[entry.id] = nil
        self:ActivatePoint(entry.id, audioStatus)
        processed = processed + 1
      else
        self.PendingPointActivationByID[entry.id] = nil
      end
    end
  end
  self.PendingPointActivationHead = head
  if tail < head and tail >= self.PendingPointActivationTail then
    self.PendingPointActivations = {}
    self.PendingPointActivationHead = 1
    self.PendingPointActivationTail = 0
  end
end

function s_CSM_AS_3DAudioSystem:ProcessDeferredStateChanges()
  local queue = self.PendingStateChanges
  local head = self.PendingStateChangeHead or 1
  local tail = self.PendingStateChangeTail or 0
  local processed = 0
  local scanned = 0
  local scanBudget = DEFERRED_STATE_CHANGE_BUDGET * 4
  local SwitchState = UE.ESPLEInstancesState
  while head <= tail and processed < DEFERRED_STATE_CHANGE_BUDGET and scanned < scanBudget do
    local entry = queue[head]
    queue[head] = nil
    head = head + 1
    scanned = scanned + 1
    if nil ~= entry and self.PendingStateByID[entry.id] == entry then
      self.PendingStateByID[entry.id] = nil
      if not entry.cancelled then
        if entry.state == SwitchState.Load then
          self:HandleLoad(entry.id)
        elseif entry.state == SwitchState.Active then
          self:HandleActive(entry.id)
        end
        processed = processed + 1
      end
    end
  end
  self.PendingStateChangeHead = head
  if tail < head and tail >= self.PendingStateChangeTail then
    self.PendingStateChanges = {}
    self.PendingStateChangeHead = 1
    self.PendingStateChangeTail = 0
  end
end

function s_CSM_AS_3DAudioSystem:OnFastCoreTick(DeltaTime)
  local head = self.PendingStateChangeHead or 1
  local tail = self.PendingStateChangeTail or 0
  if head <= tail then
    self:ProcessDeferredStateChanges()
  end
  local pointHead = self.PendingPointActivationHead or 1
  local pointTail = self.PendingPointActivationTail or 0
  if pointHead <= pointTail then
    self:ProcessPendingPointActivations()
  end
end

function s_CSM_AS_3DAudioSystem:ActivateVolume(id, audioStatus)
  if not audioStatus.bAsyncLoad then
    self:LoadAudioEvent(id)
    audioStatus.bAsyncLoad = true
  end
  self:AddAudioBox(id)
  self:BuildCullSphere(audioStatus, id)
  audioStatus.bActive = true
  self:AddToActiveList(id)
  if DEBUG_TRANSITION then
    DBG("transition", "Activate id=%s VolumeType=%d cullReady=%s R=%s", tostring(id), audioStatus.Config.VolumeType, tostring(audioStatus.bCullReady), tostring(audioStatus.Config.AttenuationDistance))
  end
end

function s_CSM_AS_3DAudioSystem:HandleLoad(id)
  DBG("lifecycle", "HandleLoad id=%s", tostring(id))
  self:LoadAudioConfig(_SP.DataManager.DBConfig.TableType.C_Audio3D, id)
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus or nil == audioStatus.Config then
    return
  end
  if not audioStatus.bAsyncLoad then
    self:LoadAudioEvent(id)
    audioStatus.bAsyncLoad = true
  end
end

function s_CSM_AS_3DAudioSystem:HandleActive(id)
  DBG("lifecycle", "HandleActive id=%s", tostring(id))
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus or nil == audioStatus.Config then
    self:LoadAudioConfig(_SP.DataManager.DBConfig.TableType.C_Audio3D, id)
    audioStatus = self.AudioStatusMap[id]
  end
  local audioConfig = audioStatus and audioStatus.Config
  if nil == audioConfig then
    return
  end
  local volumeType = audioConfig.VolumeType
  if 0 == volumeType then
    if self:IsPointGateEligible(audioStatus) then
      self:AddToGatedPointList(id, audioStatus)
      if self:CanAdmitGatedPoint(audioStatus) then
        self:StartGatedPoint(id, audioStatus)
        if DEBUG_POINT_GATE then
          self.PointGateStats.Admitted = self.PointGateStats.Admitted + 1
        end
      elseif DEBUG_POINT_GATE then
        self.PointGateStats.Rejected = self.PointGateStats.Rejected + 1
      end
    elseif not IsControlledByTask(audioConfig) then
      self:StartPoint(id, audioStatus)
    end
    audioStatus.bActive = true
    self:AddToActivePointList(id)
  elseif 1 == volumeType or 2 == volumeType then
    self:ActivateVolume(id, audioStatus)
  end
end

function s_CSM_AS_3DAudioSystem:HandleDeactive(id)
  DBG("lifecycle", "HandleDeactive id=%s", tostring(id))
  self:RemoveFromActivePointList(id)
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus or nil == audioStatus.Config then
    return
  end
  if 0 == audioStatus.Config.VolumeType then
    audioStatus.bActive = false
    self:ResetPointGate(id, audioStatus)
    self:StopPoint(id, audioStatus)
  else
    self:CleanupVolumeAudio(audioStatus, id, "Deactive")
  end
end

function s_CSM_AS_3DAudioSystem:HandleUnload(id)
  DBG("lifecycle", "HandleUnload id=%s", tostring(id))
  self:RemoveFromActivePointList(id)
  local audioStatus = self.AudioStatusMap[id]
  if nil == audioStatus or nil == audioStatus.Config then
    return
  end
  local volumeType = audioStatus.Config.VolumeType
  if 0 == volumeType then
    audioStatus.bActive = false
    audioStatus.bMultiPositionActive = nil
    self:ResetPointGate(id, audioStatus)
    self:CancelPendingPointActivation(id)
    if GetPointMultiPositionMode(audioStatus.Config) ~= MULTI_POSITION_DISABLED then
      _SP.AudioUtil.UnregisterMultiPositionPoint(id)
    end
    if nil ~= audioStatus.playingID then
      self:ExecuteActionByID(id)
      audioStatus.playingID = nil
    end
  else
    self:CleanupVolumeAudio(audioStatus, id, "Unload")
  end
  if audioStatus.bAsyncLoad then
    self:ReleaseAudioEvent(id)
    audioStatus.bAsyncLoad = false
  end
end

function s_CSM_AS_3DAudioSystem:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  if nil == InstanceIDs then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  for _, id in ipairs(InstanceIDs) do
    if InstanceState == SwitchState.Load then
      self:QueueDeferredStateChange(InstanceState, id)
    elseif InstanceState == SwitchState.Active then
      self:QueueDeferredStateChange(InstanceState, id)
    elseif InstanceState == SwitchState.Deactive then
      self:CancelPendingStateChange(id)
      self:CancelPendingPointActivation(id)
      self:HandleDeactive(id)
    elseif InstanceState == SwitchState.Unload then
      self:CancelPendingStateChange(id)
      self:CancelPendingPointActivation(id)
      self:HandleUnload(id)
    end
  end
end

function s_CSM_AS_3DAudioSystem:EvaluateVolumeRange(audioStatus, PlayerLocation, currentState, id)
  if not audioStatus.bCullReady then
    return false
  end
  local R = 2400
  if nil == R or R <= 0 then
    return false
  end
  local bInsideInner, nearestPoint = _SP.AudioUtil.FindNearestPoint(id, PlayerLocation)
  local d2 = bInsideInner and 0 or SquaredDistance(PlayerLocation, nearestPoint)
  local thresholdR = currentState == STATE_OUTSIDE and R * ENTER_RATIO or R * LEAVE_RATIO
  local thresholdR2 = thresholdR * thresholdR
  local bInsideOuter = d2 <= thresholdR2
  return true, bInsideInner, bInsideOuter, nearestPoint, d2, R
end

local function StateToRTPC(state)
  if state == STATE_INSIDE then
    return RTPC_INSIDE
  end
  if state == STATE_BETWEEN then
    return RTPC_BETWEEN
  end
  WARN("transition", "StateToRTPC unexpected state=%s, defaulting to BETWEEN", tostring(state))
  return RTPC_BETWEEN
end

function s_CSM_AS_3DAudioSystem:StartVolumeInstance(audioStatus, nearestPoint, nextState, id)
  if audioStatus.TransformAudioEmitterID ~= nil then
    if DEBUG_TRANSITION then
      DBG("transition", "Volume id=%s RESTART_GUARD stop old emitter=%s", tostring(id), tostring(audioStatus.TransformAudioEmitterID))
    end
    if _SP.AudioUtil.IsEmitterIDValid(audioStatus.TransformAudioEmitterID) then
      _SP.AudioUtil.StopAudioOnTransform(audioStatus.TransformAudioEmitterID, "3DAudioSystem_RestartGuard")
    end
    audioStatus.TransformAudioEmitterID = nil
  end
  local eventList = audioStatus.Config.IntoVolumeEventID
  if nil == eventList or 0 == #eventList then
    if DEBUG_TRANSITION then
      DBG("transition", "Volume id=%s START FAILED: IntoVolumeEventID empty", tostring(id))
    end
    return false
  end
  local EmitterID = _SP.AudioUtil.PlayMultipleAudioOnTransformSync(eventList, "3DAudioSystem", nearestPoint)
  if nil == EmitterID or 0 == EmitterID or not _SP.AudioUtil.IsEmitterIDValid(EmitterID) then
    WARN("transition", "Volume id=%s PlayMultipleAudioOnTransform FAILED EmitterID=%s", tostring(id), tostring(EmitterID))
    audioStatus.TransformAudioEmitterID = nil
    return false
  end
  audioStatus.TransformAudioEmitterID = EmitterID
  local sx, sy, sz = VecGet(nearestPoint)
  audioStatus.LastEmitterPoint = MakeVec(sx, sy, sz)
  local rtpc = StateToRTPC(nextState)
  _SP.AudioUtil.SetRTPCValueByEmitterID(EmitterID, rtpc)
  if DEBUG_TRANSITION then
    DBG("transition", "Volume id=%s CREATE EmitterID=%s state=%s rtpc=%d nearest=(%.1f,%.1f,%.1f) events=%d", tostring(id), tostring(EmitterID), nextState, rtpc, sx, sy, sz, #eventList)
  end
  return true
end

function s_CSM_AS_3DAudioSystem:LeaveVolumeNaturally(audioStatus, id)
  local EmitterID = audioStatus.TransformAudioEmitterID
  if nil ~= EmitterID then
    local eventList = audioStatus.Config and audioStatus.Config.LeaveVolumeEventID
    local bPostedLeave = false
    if eventList then
      for i = 1, #eventList do
        local AudioId = tonumber(eventList[i])
        if AudioId and AudioId > 0 then
          local PlayingID = _SP.AudioUtil.PostAudioOnTransformEmitterSync(EmitterID, AudioId, "3DAudioSystem_VolumeLeave")
          bPostedLeave = bPostedLeave or nil ~= PlayingID and 0 ~= PlayingID
        end
      end
    end
    if bPostedLeave then
      _SP.AudioUtil.ReleaseAudioOnTransformAfterPlayback(EmitterID, "3DAudioSystem_VolumeLeave")
      if DEBUG_TRANSITION then
        DBG("transition", "Volume id=%s LEAVE_NATURAL post Leave and release after playback EmitterID=%s", tostring(id), tostring(EmitterID))
      end
    else
      _SP.AudioUtil.StopAudioOnTransform(EmitterID, "3DAudioSystem_VolumeLeaveFallback")
      WARN("transition", "Volume id=%s LEAVE_NATURAL fallback hard stop EmitterID=%s", tostring(id), tostring(EmitterID))
    end
    audioStatus.TransformAudioEmitterID = nil
  end
  audioStatus.State = STATE_OUTSIDE
  audioStatus.LastEmitterPoint = nil
end

function s_CSM_AS_3DAudioSystem:ForceStopVolumeInstance(audioStatus, tag)
  if audioStatus.TransformAudioEmitterID ~= nil then
    if DEBUG_TRANSITION then
      DBG("transition", "Volume FORCE_STOP instance=%s tag=%s", tostring(audioStatus.TransformAudioEmitterID), tostring(tag))
    end
    _SP.AudioUtil.StopAudioOnTransform(audioStatus.TransformAudioEmitterID, tag or "3DAudioSystem_ForceStop")
    audioStatus.TransformAudioEmitterID = nil
  end
  audioStatus.State = STATE_OUTSIDE
  audioStatus.LastEmitterPoint = nil
end

function s_CSM_AS_3DAudioSystem:UpdateEmitterSmoothed(audioStatus, nearestPoint)
  local target = nearestPoint
  local cur = audioStatus.LastEmitterPoint
  local smoothed
  if nil == cur then
    local tx, ty, tz = VecGet(target)
    smoothed = MakeVec(tx, ty, tz)
  else
    smoothed = LerpVec(cur, target, EMITTER_SMOOTH_ALPHA)
  end
  audioStatus.LastEmitterPoint = smoothed
  _SP.AudioUtil.UpdateAudioTransform(audioStatus.TransformAudioEmitterID, smoothed)
  if DEBUG_VERBOSE then
    local nx, ny, nz = VecGet(nearestPoint)
    local sx, sy, sz = VecGet(smoothed)
    DBG("verbose", "UpdateEmitter instance=%s nearest=(%.1f,%.1f,%.1f) smoothed=(%.1f,%.1f,%.1f)", tostring(audioStatus.TransformAudioEmitterID), nx, ny, nz, sx, sy, sz)
  end
end

function s_CSM_AS_3DAudioSystem:CalculateArea(PlayerLocation, audioStatus, id, areaLeaveQueue, areaEnterQueue)
  local bInsideNow = _SP.AudioUtil.IsPointInBoxs(id, PlayerLocation)
  if DEBUG_VERBOSE then
    DBG("verbose", "Area id=%s bInsideNow=%s bInside=%s", tostring(id), tostring(bInsideNow), tostring(audioStatus.bInside))
  end
  if bInsideNow and not audioStatus.bInside then
    if DEBUG_TRANSITION then
      DBG("transition", "Area id=%s ENTER -> play IntoEvents=%d", tostring(id), audioStatus.Config.IntoVolumeEventID and #audioStatus.Config.IntoVolumeEventID or 0)
    end
    if nil ~= areaEnterQueue then
      areaEnterQueue[#areaEnterQueue + 1] = audioStatus.Config
    else
      self:PlayAreaEnter2D(audioStatus.Config)
    end
    audioStatus.bInside = true
  elseif audioStatus.bInside and not bInsideNow then
    if DEBUG_TRANSITION then
      DBG("transition", "Area id=%s LEAVE -> play LeaveEvents=%d", tostring(id), audioStatus.Config.LeaveVolumeEventID and #audioStatus.Config.LeaveVolumeEventID or 0)
    end
    if nil ~= areaLeaveQueue then
      areaLeaveQueue[#areaLeaveQueue + 1] = audioStatus.Config
    else
      self:PlayAreaLeave2D(audioStatus.Config)
    end
    audioStatus.bInside = false
  end
end

function s_CSM_AS_3DAudioSystem:FlushAreaTransitions(areaLeaveQueue, areaEnterQueue)
  if 0 == #areaLeaveQueue and 0 == #areaEnterQueue then
    return
  end
  local deferred = self.AreaDeferredQueue
  if next(deferred) ~= nil then
    deferred = {}
    self.AreaDeferredQueue = deferred
  end
  for i = 1, #areaLeaveQueue do
    self:PlayAreaLeave2D(areaLeaveQueue[i], deferred)
  end
  for i = 1, #areaEnterQueue do
    self:PlayAreaEnter2D(areaEnterQueue[i], deferred)
  end
  for i = 1, #deferred do
    _SP.AudioUtil.PlayAudioAt2DAsync(deferred[i], "s_CSM_AS_3DAudioSystem_AreaLast")
    deferred[i] = nil
  end
end

function s_CSM_AS_3DAudioSystem:CalculateVolume(PlayerLocation, audioStatus, id)
  local state = audioStatus.State
  if state ~= STATE_OUTSIDE then
    local EmitterID = audioStatus.TransformAudioEmitterID
    if nil == EmitterID or not _SP.AudioUtil.IsEmitterIDValid(EmitterID) then
      if DEBUG_TRANSITION then
        DBG("transition", "Volume id=%s EmitterID invalid (was %s, EmitterID=%s) -> reset to OUTSIDE", tostring(id), state, tostring(EmitterID))
      end
      audioStatus.TransformAudioEmitterID = nil
      audioStatus.State = STATE_OUTSIDE
      audioStatus.LastEmitterPoint = nil
      state = STATE_OUTSIDE
    end
  end
  local ok, bInsideInner, bInsideOuter, nearestPoint, d2, R = self:EvaluateVolumeRange(audioStatus, PlayerLocation, state, id)
  if not ok then
    if DEBUG_VERBOSE then
      DBG("verbose", "Volume id=%s skip: config invalid (cullReady=%s R=%s)", tostring(id), tostring(audioStatus.bCullReady), tostring(audioStatus.Config.AttenuationDistance))
    end
    if state ~= STATE_OUTSIDE then
      self:ForceStopVolumeInstance(audioStatus, "3DAudioSystem_ConfigInvalid")
    end
    return
  end
  if DEBUG_VERBOSE then
    local px, py, pz = VecGet(PlayerLocation)
    local nx, ny, nz = VecGet(nearestPoint)
    DBG("verbose", "Volume id=%s state=%s d=%.1f R=%.1f player=(%.1f,%.1f,%.1f) nearest=(%.1f,%.1f,%.1f) bInsideInner=%s bInsideOuter=%s instance=%s", tostring(id), state, math.sqrt(d2), R, px, py, pz, nx, ny, nz, tostring(bInsideInner), tostring(bInsideOuter), tostring(audioStatus.TransformAudioEmitterID))
  end
  if state == STATE_OUTSIDE then
    if bInsideOuter then
      local nextState = bInsideInner and STATE_INSIDE or STATE_BETWEEN
      if DEBUG_TRANSITION then
        DBG("transition", "Volume id=%s OUTSIDE -> %s (d=%.1f R=%.1f)", tostring(id), nextState, math.sqrt(d2), R)
      end
      local started = self:StartVolumeInstance(audioStatus, nearestPoint, nextState, id)
      if started then
        audioStatus.State = nextState
      end
    end
    return
  end
  if not bInsideOuter then
    if DEBUG_TRANSITION then
      DBG("transition", "Volume id=%s %s -> OUTSIDE (d=%.1f R*1.1=%.1f)", tostring(id), state, math.sqrt(d2), R * LEAVE_RATIO)
    end
    self:LeaveVolumeNaturally(audioStatus, id)
    return
  end
  if state == STATE_BETWEEN then
    if bInsideInner then
      if DEBUG_TRANSITION then
        DBG("transition", "Volume id=%s BETWEEN -> INSIDE rtpc=%d", tostring(id), RTPC_INSIDE)
      end
      _SP.AudioUtil.SetRTPCValueByEmitterID(audioStatus.TransformAudioEmitterID, RTPC_INSIDE)
      audioStatus.LastEmitterPoint = nil
      audioStatus.State = STATE_INSIDE
    else
      self:UpdateEmitterSmoothed(audioStatus, nearestPoint)
    end
    return
  end
  if state == STATE_INSIDE and not bInsideInner then
    if DEBUG_TRANSITION then
      DBG("transition", "Volume id=%s INSIDE -> BETWEEN rtpc=%d", tostring(id), RTPC_BETWEEN)
    end
    _SP.AudioUtil.SetRTPCValueByEmitterID(audioStatus.TransformAudioEmitterID, RTPC_BETWEEN)
    self:UpdateEmitterSmoothed(audioStatus, nearestPoint)
    audioStatus.State = STATE_BETWEEN
  end
end

function s_CSM_AS_3DAudioSystem:CalculatePosition(PlayerLocation, audioStatus, id, areaLeaveQueue, areaEnterQueue)
  if not (nil ~= audioStatus and audioStatus.bActive) or nil == audioStatus.Config then
    return
  end
  local volumeType = audioStatus.Config.VolumeType
  if 1 == volumeType then
    self:CalculateArea(PlayerLocation, audioStatus, id, areaLeaveQueue, areaEnterQueue)
  elseif 2 == volumeType then
    self:CalculateVolume(PlayerLocation, audioStatus, id)
  end
end

function s_CSM_AS_3DAudioSystem:GetCullRadius(audioStatus)
  if 2 == audioStatus.Config.VolumeType then
    return audioStatus.CullRadius + 2400 * LEAVE_RATIO
  end
  return audioStatus.CullRadius
end

function s_CSM_AS_3DAudioSystem:NeedsForceProcess(audioStatus)
  local volumeType = audioStatus.Config.VolumeType
  if 2 == volumeType then
    return audioStatus.State ~= STATE_OUTSIDE
  end
  if 1 == volumeType then
    return audioStatus.bInside
  end
  return false
end

function s_CSM_AS_3DAudioSystem:ShouldCullThisTick(audioStatus, px, py, pz)
  if self:NeedsForceProcess(audioStatus) then
    return false
  end
  local dx = px - audioStatus.CullCenterX
  local dy = py - audioStatus.CullCenterY
  local dz = pz - audioStatus.CullCenterZ
  local d2 = dx * dx + dy * dy + dz * dz
  return d2 > audioStatus.CullRadiusSq
end

function s_CSM_AS_3DAudioSystem:OnCoreTick(DeltaTime)
  local pendingHead = self.PendingStateChangeHead or 1
  local pendingTail = self.PendingStateChangeTail or 0
  if self.DeferredStateChangeTickHandle == nil and pendingHead <= pendingTail then
    self:ProcessDeferredStateChanges()
  end
  local pendingPointHead = self.PendingPointActivationHead or 1
  local pendingPointTail = self.PendingPointActivationTail or 0
  if self.DeferredStateChangeTickHandle == nil and pendingPointHead <= pendingPointTail then
    self:ProcessPendingPointActivations()
  end
  if DEBUG_POINT_GATE then
    self:LogPointGateSummary(DeltaTime)
  end
  self.PointGateAccTime = self.PointGateAccTime + DeltaTime
  if nil == self.AccTime then
    self.AccTime = 0
  end
  self.AccTime = self.AccTime + DeltaTime
  local tickInterval = self.TickInterval
  if tickInterval < self.PauseTickFloor then
    tickInterval = self.PauseTickFloor
  end
  local bForced = self.bForceTickNext
  if tickInterval > self.AccTime and not bForced then
    return
  end
  if DEBUG_PAUSE and (self.PauseTickFloor > 0 or bForced) then
    DBG("pause", "tick elapsed=%s interval=%.2f (base=%.2f floor=%.2f) activeVolume=%d", bForced and "forced(ExitPause)" or string.format("%.2f", self.AccTime), tickInterval, self.TickInterval, self.PauseTickFloor, #self.ActiveList)
  end
  self.bForceTickNext = false
  self.AccTime = 0
  local bSpatialEnabled, PlayerLocation = _SP.AudioUtil.GetAudioSpatialLocation()
  if not bSpatialEnabled or nil == PlayerLocation then
    return
  end
  local px, py, pz = VecGet(PlayerLocation)
  self.LastPlayerX, self.LastPlayerY, self.LastPlayerZ = px, py, pz
  self.bHasPlayerLocation = true
  if self.bPointGateDirty or self.PointGateAccTime >= POINT_GATE_INTERVAL then
    self.PointGateAccTime = 0
    self:EvaluatePointGate(px, py, pz)
  end
  local total, culled, processed = 0, 0, 0
  local areaLeaveQueue = self.AreaLeaveQueue
  local areaEnterQueue = self.AreaEnterQueue
  for i = #areaLeaveQueue, 1, -1 do
    areaLeaveQueue[i] = nil
  end
  for i = #areaEnterQueue, 1, -1 do
    areaEnterQueue[i] = nil
  end
  local activeList = self.ActiveList
  for i = 1, #activeList do
    local id = activeList[i]
    local audioStatus = self.AudioStatusMap[id]
    if nil ~= audioStatus then
      total = total + 1
      local config = audioStatus.Config
      if audioStatus.bCullReady and config and (1 == config.VolumeType or 2 == config.VolumeType) then
        if self:ShouldCullThisTick(audioStatus, px, py, pz) then
          culled = culled + 1
        else
          processed = processed + 1
          self:CalculatePosition(PlayerLocation, audioStatus, id, areaLeaveQueue, areaEnterQueue)
        end
      end
    end
  end
  self:FlushAreaTransitions(areaLeaveQueue, areaEnterQueue)
  if DEBUG_CULL and total > 0 then
    DBG("cull", "tick: total=%d processed=%d culled=%d (%.0f%% culled)", total, processed, culled, culled * 100.0 / total)
  end
end

local function GetPauseTypeConfigKey(PauseType)
  local ESPauseType = UE.ESPGameSystemPauseType
  if nil == ESPauseType then
    return nil
  end
  if PauseType == ESPauseType.UIOpen then
    return "UIOpen"
  elseif PauseType == ESPauseType.EnterBattle then
    return "EnterBattle"
  end
  return nil
end

function s_CSM_AS_3DAudioSystem:OnGlobalPauseChanged(PauseType, bEnter)
  if bEnter then
    local key = GetPauseTypeConfigKey(PauseType)
    local config = self.ParentSubModule.SubModuleConfig.PauseTickInterval
    self.ActivePauseTickFloors[PauseType] = key and config and tonumber(config[key]) or 0
  else
    self.ActivePauseTickFloors[PauseType] = nil
  end
  local floor = 0
  for _, interval in pairs(self.ActivePauseTickFloors) do
    if interval > floor then
      floor = interval
    end
  end
  self.PauseTickFloor = floor
  if not bEnter then
    self.bForceTickNext = true
  end
  INFO("pause", "%s PauseType=%s floor=%.2f base=%.2f", bEnter and "Enter" or "Exit", tostring(PauseType), floor, self.TickInterval)
end

local function PlayAreaEvents2D(EventIDs, Tag, DeferredOut)
  local deferred = DeferredOut
  for i = 1, #EventIDs do
    local AudioId = tonumber(EventIDs[i])
    if AudioId and AudioId > 0 then
      if AREA_LAST_EVENT_IDS[AudioId] then
        deferred = deferred or {}
        deferred[#deferred + 1] = AudioId
      else
        _SP.AudioUtil.PlayAudioAt2DAsync(AudioId, Tag)
      end
    end
  end
  if nil == DeferredOut and nil ~= deferred then
    for i = 1, #deferred do
      _SP.AudioUtil.PlayAudioAt2DAsync(deferred[i], Tag)
    end
  end
end

local function ReleaseMusicOnWorldChangeArea(EventIDs, Caller)
  local WorldChangeAreaEvents = MusicDefine.WorldChangeAreaEvents
  for i = 1, #EventIDs do
    local AudioId = tonumber(EventIDs[i])
    if AudioId and WorldChangeAreaEvents[AudioId] then
      _SP.MusicManager:ReleaseOnWorldChange(Caller, "AreaEvent:" .. tostring(AudioId))
      return
    end
  end
end

function s_CSM_AS_3DAudioSystem:PlayAreaEnter2D(AudioConfig, DeferredOut)
  if nil == AudioConfig or nil == AudioConfig.IntoVolumeEventID then
    return
  end
  ReleaseMusicOnWorldChangeArea(AudioConfig.IntoVolumeEventID, "3DAudio:AreaEnter")
  PlayAreaEvents2D(AudioConfig.IntoVolumeEventID, "s_CSM_AS_3DAudioSystem_AreaEnter", DeferredOut)
end

function s_CSM_AS_3DAudioSystem:PlayAreaLeave2D(AudioConfig, DeferredOut)
  if nil == AudioConfig or nil == AudioConfig.LeaveVolumeEventID then
    return
  end
  ReleaseMusicOnWorldChangeArea(AudioConfig.LeaveVolumeEventID, "3DAudio:AreaLeave")
  PlayAreaEvents2D(AudioConfig.LeaveVolumeEventID, "s_CSM_AS_3DAudioSystem_AreaLeave", DeferredOut)
end

function s_CSM_AS_3DAudioSystem:PlayAudioAtLocationAsync(AudioID, Location)
  if nil == AudioID then
    WARN("playback", "PlayAudioAtLocationAsync failed: AudioID is nil")
    return 0
  end
  if DEBUG_LIFECYCLE then
    local lx, ly, lz = VecGet(Location)
    DBG("lifecycle", "PlayAudioAtLocationAsync AudioID=%d location=(%.1f,%.1f,%.1f)", AudioID, lx, ly, lz)
  end
  local Orientation = _SP.BaseType.FVector:new(0, 0, 0)
  local PlayingID = _SP.AudioUtil.PlayAudioAtLocationSync(AudioID, Location, Orientation, "s_CSM_AS_3DAudioSystem")
  return PlayingID
end

function s_CSM_AS_3DAudioSystem:ExecuteActionByPlayingID(PlayingID)
  if nil == PlayingID then
    WARN("playback", "ExecuteActionByPlayingID failed: PlayingID is nil")
    return
  end
  _SP.AudioUtil.ExecuteActionByPlayingID(PlayingID, 0)
end

function s_CSM_AS_3DAudioSystem:ExecuteActionByID(ID)
  if nil == ID then
    WARN("playback", "ExecuteActionByID failed: ID is nil")
    return
  end
  local entry = self.AudioStatusMap[ID]
  if nil == entry then
    return
  end
  local PlayingID = entry.playingID
  if PlayingID and 0 ~= PlayingID then
    self:ExecuteActionByPlayingID(PlayingID)
    entry.playingID = nil
  end
end

function s_CSM_AS_3DAudioSystem:StopAll()
  _SP.AudioUtil.StopAllMultiPositionPoints()
  self.ActivePointList = {}
  self.ActivePointIndex = {}
  self.PointGateOnCount = 0
  self.PointGateOnByAudioID = {}
  self.GatedPointList = {}
  self.GatedPointIndex = {}
  self.PointGateCandidates = {}
  for id, audioStatus in pairs(self.AudioStatusMap) do
    if audioStatus.Config and 0 == audioStatus.Config.VolumeType then
      audioStatus.bActive = false
    end
    audioStatus.bPointGateOn = nil
    audioStatus.bMultiPositionActive = nil
    if nil ~= audioStatus.playingID then
      self:ExecuteActionByPlayingID(audioStatus.playingID)
      audioStatus.playingID = nil
    end
    if nil ~= audioStatus.TransformAudioEmitterID then
      _SP.AudioUtil.StopAudioOnTransform(audioStatus.TransformAudioEmitterID, "3DAudioSystem_StopAll")
      audioStatus.TransformAudioEmitterID = nil
    end
    audioStatus.State = STATE_OUTSIDE
    audioStatus.bInside = false
  end
end

function s_CSM_AS_3DAudioSystem:IsAudioEventContains(EventIDList, id)
  if nil == EventIDList then
    return false
  end
  for _, v in ipairs(EventIDList) do
    if tonumber(v) == id then
      return true
    end
  end
  return false
end

function s_CSM_AS_3DAudioSystem:AccumulateIndoorVote(summary, audioStatus)
  summary.bSpawnInsideAny = true
  local intoEvents = audioStatus.Config.IntoVolumeEventID
  if self:IsAudioEventContains(intoEvents, AMBIENCE_DOOR_INDOOR) then
    summary.bIndoorDoor = true
  end
  if self:IsAudioEventContains(intoEvents, AMBIENCE_SFXDOOR_INDOOR) then
    summary.bIndoorSFXDoor = true
  end
end

function s_CSM_AS_3DAudioSystem:EvaluateSpawnArea(audioStatus, id, SpawnLoc, summary)
  if not audioStatus.bCullReady then
    return
  end
  local bInside = _SP.AudioUtil.IsPointInBoxs(id, SpawnLoc)
  audioStatus.bInside = bInside
  if not bInside then
    return
  end
  self:PlayAreaEnter2D(audioStatus.Config)
  summary.areaInsideCount = summary.areaInsideCount + 1
  self:AccumulateIndoorVote(summary, audioStatus)
  if DEBUG_SPAWN then
    DBG("spawn", "Area id=%s spawned INSIDE -> play Into loop (events=%d)", tostring(id), audioStatus.Config.IntoVolumeEventID and #audioStatus.Config.IntoVolumeEventID or 0)
  end
end

function s_CSM_AS_3DAudioSystem:EvaluateSpawnVolume(audioStatus, id, SpawnLoc, summary)
  local ok, bInsideInner, bInsideOuter, nearestPoint, d2, R = self:EvaluateVolumeRange(audioStatus, SpawnLoc, STATE_OUTSIDE, id)
  if not ok or not bInsideOuter then
    return
  end
  local nextState = bInsideInner and STATE_INSIDE or STATE_BETWEEN
  if audioStatus.State ~= STATE_OUTSIDE and audioStatus.TransformAudioEmitterID ~= nil and _SP.AudioUtil.IsEmitterIDValid(audioStatus.TransformAudioEmitterID) then
    if audioStatus.State ~= nextState then
      _SP.AudioUtil.SetRTPCValueByEmitterID(audioStatus.TransformAudioEmitterID, StateToRTPC(nextState))
      audioStatus.State = nextState
    end
  else
    local started = self:StartVolumeInstance(audioStatus, nearestPoint, nextState, id)
    if started then
      audioStatus.State = nextState
    elseif DEBUG_SPAWN then
      DBG("spawn", "Volume id=%s spawn-create FAILED (in range but instance missing)", tostring(id))
    end
  end
  if bInsideInner then
    summary.volumeInsideCount = summary.volumeInsideCount + 1
    self:AccumulateIndoorVote(summary, audioStatus)
  else
    summary.volumeBetweenCount = summary.volumeBetweenCount + 1
  end
  if DEBUG_SPAWN then
    DBG("spawn", "Volume id=%s spawned %s d=%.1f R=%.1f", tostring(id), bInsideInner and "INSIDE" or "BETWEEN", math.sqrt(d2), R)
  end
end

function s_CSM_AS_3DAudioSystem:ResolveSpawnAmbience(summary)
  if not summary.bSpawnInsideAny then
    return AMBIENCE_DOOR_OUTDOOR, AMBIENCE_SFXDOOR_OUTDOOR
  end
  local doorEvent = summary.bIndoorDoor and AMBIENCE_DOOR_INDOOR or AMBIENCE_DOOR_OUTDOOR
  local sfxDoorEvent = summary.bIndoorSFXDoor and AMBIENCE_SFXDOOR_INDOOR or AMBIENCE_SFXDOOR_OUTDOOR
  return doorEvent, sfxDoorEvent
end

function s_CSM_AS_3DAudioSystem:InitEnterWorldState()
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if nil == WorldRegionSystemUE then
    return
  end
  if not WorldRegionSystemUE:IsSpawnInfoValid() then
    if DEBUG_SPAWN then
      DBG("spawn", "skip InitEnterWorldState: spawn info invalid")
    end
    return
  end
  local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
  if nil == SpawnTransform or nil == SpawnTransform.Translation then
    return
  end
  local SpawnLoc = SpawnTransform.Translation
  if DEBUG_SPAWN then
    local sx, sy, sz = VecGet(SpawnLoc)
    local n = 0
    for _ in pairs(self.AudioStatusMap) do
      n = n + 1
    end
    DBG("spawn", "InitEnterWorldState: SpawnLoc=(%.1f,%.1f,%.1f) audioStatus count=%d", sx, sy, sz, n)
  end
  local summary = {
    bSpawnInsideAny = false,
    bIndoorDoor = false,
    bIndoorSFXDoor = false,
    areaInsideCount = 0,
    volumeBetweenCount = 0,
    volumeInsideCount = 0
  }
  for id, audioStatus in pairs(self.AudioStatusMap) do
    if nil ~= audioStatus and audioStatus.bActive and nil ~= audioStatus.Config then
      local volumeType = audioStatus.Config.VolumeType
      if 1 == volumeType then
        self:EvaluateSpawnArea(audioStatus, id, SpawnLoc, summary)
      elseif 2 == volumeType then
        self:EvaluateSpawnVolume(audioStatus, id, SpawnLoc, summary)
      end
    end
  end
  if DEBUG_SPAWN then
    DBG("spawn", "Summary: AreaInside=%d VolumeBetween=%d VolumeInside=%d -> insideAny=%s", summary.areaInsideCount, summary.volumeBetweenCount, summary.volumeInsideCount, tostring(summary.bSpawnInsideAny))
  end
  local doorEvent, sfxDoorEvent = self:ResolveSpawnAmbience(summary)
  if DEBUG_SPAWN then
    DBG("spawn", "Play global ambience: door=%d sfxDoor=%d (insideAny=%s indoorDoor=%s indoorSFXDoor=%s)", doorEvent, sfxDoorEvent, tostring(summary.bSpawnInsideAny), tostring(summary.bIndoorDoor), tostring(summary.bIndoorSFXDoor))
  end
  _SP.AudioUtil.PlayAudioAt2DAsync(doorEvent, "s_CSM_AS_3DAudioSystem")
  _SP.AudioUtil.PlayAudioAt2DAsync(sfxDoorEvent, "s_CSM_AS_3DAudioSystem")
end

function s_CSM_AS_3DAudioSystem:CPPCallback_OnHeightUpdatedForAudioRTPC(InHeight)
  _SP.AudioUtil.SetHeigthRTPC(InHeight)
end

function s_CSM_AS_3DAudioSystem:SetDebug(category, enable)
  enable = enable and true or false
  if "verbose" == category then
    DEBUG_VERBOSE = enable
  elseif "cull" == category then
    DEBUG_CULL = enable
  elseif "transition" == category then
    DEBUG_TRANSITION = enable
  elseif "spawn" == category then
    DEBUG_SPAWN = enable
  elseif "lifecycle" == category then
    DEBUG_LIFECYCLE = enable
  elseif "pause" == category then
    DEBUG_PAUSE = enable
  elseif "pointgate" == category then
    DEBUG_POINT_GATE = enable
    self:ResetPointGateStats()
  elseif "all" == category then
    DEBUG_VERBOSE = enable
    DEBUG_CULL = enable
    DEBUG_TRANSITION = enable
    DEBUG_SPAWN = enable
    DEBUG_LIFECYCLE = enable
  elseif "draw" == category then
    DEBUG_DRAW = enable
  elseif "draw_volume" == category then
    DEBUG_DRAW_VOLUME = enable
  elseif "draw_area" == category then
    DEBUG_DRAW_AREA = enable
  elseif "draw_point" == category then
    DEBUG_DRAW_POINT = enable
    if enable then
      self.PointPreviewAccTime = POINT_PREVIEW_INTERVAL
    end
  elseif "draw_cull" == category then
    DEBUG_DRAW_CULL = enable
  elseif "draw_all" == category then
    DEBUG_DRAW = enable
    DEBUG_DRAW_VOLUME = enable
    DEBUG_DRAW_AREA = enable
    DEBUG_DRAW_POINT = enable
    if enable then
      self.PointPreviewAccTime = POINT_PREVIEW_INTERVAL
    end
    DEBUG_DRAW_CULL = enable
  else
    WARN("debug", "SetDebug unknown category=%s (use verbose/cull/transition/spawn/lifecycle/all/draw/draw_volume/draw_area/draw_point/draw_cull/draw_all)", tostring(category))
    return
  end
  INFO("debug", "SetDebug %s = %s", tostring(category), tostring(enable))
end

function s_CSM_AS_3DAudioSystem:SetAudioInstanceAttenuationEnabled(enable)
  self.bAudioInstanceAttenuation = enable and true or false
end

function s_CSM_AS_3DAudioSystem:SetAudioInstanceVisualizationEnabled(enable)
  enable = enable and true or false
  self.bAudioInstanceVisualization = enable
  if enable then
    self.AudioInstanceVisualizationAccTime = AUDIO_INSTANCE_VIS_REFRESH_TIME
  else
    self.AudioInstanceVisualizationAccTime = 0
  end
end

function s_CSM_AS_3DAudioSystem:SetPointPreviewEnabled(enable)
  enable = enable and true or false
  DEBUG_DRAW_POINT = enable
  if enable then
    DEBUG_DRAW = true
    self.PointPreviewAccTime = POINT_PREVIEW_INTERVAL
  elseif not DEBUG_DRAW_VOLUME and not DEBUG_DRAW_AREA and not DEBUG_DRAW_CULL then
    DEBUG_DRAW = false
  end
  INFO("debug", "SetPointPreviewEnabled = %s", tostring(enable))
end

function s_CSM_AS_3DAudioSystem:SetPointPreviewModeEnabled(mode, enable)
  mode = tonumber(mode)
  if nil == mode or nil == self.PointPreviewModes[mode] then
    WARN("debug", "SetPointPreviewModeEnabled invalid mode=%s", tostring(mode))
    return
  end
  self.PointPreviewModes[mode] = enable and true or false
  INFO("debug", "Point preview mode %d = %s", mode, tostring(enable))
end

function s_CSM_AS_3DAudioSystem:SetPointPreviewIgnoreDistanceEnabled(enable)
  self.PointPreviewIgnoreDistance = enable and true or false
  self.PointPreviewAccTime = POINT_PREVIEW_INTERVAL
  INFO("debug", "Point preview ignore distance = %s", tostring(self.PointPreviewIgnoreDistance))
end

function s_CSM_AS_3DAudioSystem:SetPointPreviewAudioID(audioID)
  if nil == audioID or type(audioID) == "string" and audioID:match("^%s*$") then
    self.PointPreviewAudioID = nil
  else
    local value = tonumber(audioID)
    if nil == value or value <= 0 or 0 ~= value % 1 then
      WARN("debug", "SetPointPreviewAudioID invalid AudioID=%s", tostring(audioID))
      return
    end
    self.PointPreviewAudioID = value
  end
  self.PointPreviewAccTime = POINT_PREVIEW_INTERVAL
  INFO("debug", "Point preview AudioID = %s", tostring(self.PointPreviewAudioID or "all"))
end

function s_CSM_AS_3DAudioSystem:SetPointPreviewShowAttenuationEnabled(enable)
  self.PointPreviewShowAttenuation = enable and true or false
  self.PointPreviewAccTime = POINT_PREVIEW_INTERVAL
  INFO("debug", "Point preview show attenuation = %s", tostring(self.PointPreviewShowAttenuation))
end

function s_CSM_AS_3DAudioSystem:SetDebugDrawRadius(radius)
  radius = tonumber(radius)
  if nil == radius or radius <= 0 then
    WARN("debug", "SetDebugDrawRadius invalid radius=%s", tostring(radius))
    return
  end
  DEBUG_DRAW_RADIUS = radius
  INFO("debug", "SetDebugDrawRadius = %.0f", radius)
end

function s_CSM_AS_3DAudioSystem:DumpStates()
  INFO("dump", "====== begin ======")
  INFO("dump", "PointGate dist=%.0f perID=%d max=%d on=%d gated=%d activePoints=%d", self.PointCullDistance, self.MaxPointPerAudioID, self.MaxActivePointNum, self.PointGateOnCount, #self.GatedPointList, #self.ActivePointList)
  for id, audioStatus in pairs(self.AudioStatusMap) do
    if audioStatus.Config then
      local vt = audioStatus.Config.VolumeType
      if 1 == vt then
        INFO("dump", "id=%s Area  active=%s bInside=%s", tostring(id), tostring(audioStatus.bActive), tostring(audioStatus.bInside))
      elseif 2 == vt then
        INFO("dump", "id=%s Vol   active=%s state=%s instance=%s R=%s", tostring(id), tostring(audioStatus.bActive), audioStatus.State, tostring(audioStatus.TransformAudioEmitterID), tostring(audioStatus.Config.AttenuationDistance))
      end
    end
  end
  INFO("dump", "======  end  ======")
end

return s_CSM_AS_3DAudioSystem
