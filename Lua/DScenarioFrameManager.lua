local ScenarioPriorityQueue = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Utility/ScenarioPriorityQueue")
local ScenarioCircularQueue = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Utility/ScenarioCircularQueue")
local ScenarioObjectPool = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Utility/ScenarioObjectPool")
local BaseType = require("Global/Common/BaseType")
local DScenarioFrameManager = _SP.LuaClass()
local CellPower = 9
local MoveThreshold = 2500
local PreciseMoveThreshold = 100
local CellSize = 1 << CellPower
local EScenarioStreamingState = {
  None = 0,
  Create = 1,
  Show = 2,
  Bubble = 4,
  Escape = 8,
  Excluded = -1
}
local Operation = {
  None = 0,
  Destroy = 1,
  Create = 2,
  Hide = 3,
  Show = 4,
  RadiusOut = 5,
  RadiusIn = 6,
  RestartOutFight = 7,
  Escape = 8
}
local OperationCost = {
  [Operation.Destroy] = 1,
  [Operation.Create] = 1,
  [Operation.Hide] = 0,
  [Operation.Show] = 0,
  [Operation.RadiusOut] = 0,
  [Operation.RadiusIn] = 0,
  [Operation.RestartOutFight] = 0,
  [Operation.Escape] = 0
}
local FRAME_TASK_BUDGET = 1
local SpeakerLimitConfig = {ENABLED = true, DEFAULT_ESTIMATE = 2}

local function _Log2(Value)
  local Rst = 0
  if 0 ~= Value & 4294901760 then
    Rst = Rst + 16
    Value = Value >> 16
  end
  if 0 ~= Value & 65280 then
    Rst = Rst + 8
    Value = Value >> 8
  end
  if 0 ~= Value & 240 then
    Rst = Rst + 4
    Value = Value >> 4
  end
  if 0 ~= Value & 12 then
    Rst = Rst + 2
    Value = Value >> 2
  end
  if 0 ~= Value & 2 then
    Rst = Rst + 1
  end
  return Rst
end

local function _CreateBound2D()
  return {
    MinX = math.maxinteger,
    MaxX = -math.maxinteger,
    MinY = math.maxinteger,
    MaxY = -math.maxinteger
  }
end

local function _ExpandBound(Bound, GridPosX, GridPosY)
  Bound.MinX = math.min(Bound.MinX, GridPosX)
  Bound.MaxX = math.max(Bound.MaxX, GridPosX)
  Bound.MinY = math.min(Bound.MinY, GridPosY)
  Bound.MaxY = math.max(Bound.MaxY, GridPosY)
end

local function _IsBoundValid(Bound)
  if nil == Bound then
    return false
  end
  return Bound.MinX <= Bound.MaxX and Bound.MinY <= Bound.MaxY
end

local function _CreateBox2D()
  return {
    MinX = math.maxinteger,
    MaxX = -math.maxinteger,
    MinY = math.maxinteger,
    MaxY = -math.maxinteger,
    CenterX = 0,
    CenterY = 0,
    Radius = 0
  }
end

local function _CopyBox2D(Dest, Src)
  Dest.MinX = Src.MinX
  Dest.MaxX = Src.MaxX
  Dest.MinY = Src.MinY
  Dest.MaxY = Src.MaxY
  Dest.CenterX = Src.CenterX
  Dest.CenterY = Src.CenterY
  Dest.Radius = Src.Radius
end

local function _IsBoxValid(Bound)
  if nil == Bound then
    return false
  end
  return Bound.MinX <= Bound.MaxX and Bound.MinY <= Bound.MaxY
end

local function _DisSq(PosX1, PosY1, PosX2, PosY2)
  return (PosX1 - PosX2) ^ 2 + (PosY1 - PosY2) ^ 2
end

local function _GetTracker(Mgr, ID)
  local T = Mgr.OscillationTracker[ID]
  if nil == T then
    T = {
      CreateCount = 0,
      DestroyCount = 0,
      EvictCount = 0
    }
    Mgr.OscillationTracker[ID] = T
  end
  return T
end

local function _SetBoundCenterAndRadius(Bound, CenterX, CenterY, Radius)
  Bound.CenterX = CenterX
  Bound.CenterY = CenterY
  Bound.Radius = Radius
  Bound.MinX = CenterX - Radius
  Bound.MaxX = CenterX + Radius
  Bound.MinY = CenterY - Radius
  Bound.MaxY = CenterY + Radius
end

local function _SetBoundCenter(Bound, CenterX, CenterY)
  Bound.CenterX = CenterX
  Bound.CenterY = CenterY
  Bound.MinX = CenterX - Bound.Radius
  Bound.MaxX = CenterX + Bound.Radius
  Bound.MinY = CenterY - Bound.Radius
  Bound.MaxY = CenterY + Bound.Radius
end

local function _SetBoundRadius(Bound, Radius)
  Bound.Radius = Radius
  Bound.MinX = Bound.CenterX - Radius
  Bound.MaxX = Bound.CenterX + Radius
  Bound.MinY = Bound.CenterY - Radius
  Bound.MaxY = Bound.CenterY + Radius
end

local function _IsInBound(Bound, GridPosX, GridPosY)
  if not _IsBoxValid(Bound) then
    return false
  end
  return GridPosX >= Bound.MinX and GridPosX <= Bound.MaxX and GridPosY >= Bound.MinY and GridPosY <= Bound.MaxY
end

local function _IsInBox(CenterX, CenterY, Radius, GridPosX, GridPosY)
  if nil == Radius then
    return false
  end
  return GridPosX >= CenterX - Radius and GridPosX <= CenterX + Radius and GridPosY >= CenterY - Radius and GridPosY <= CenterY + Radius
end

local function _IsOverlap(Bound1, Bound2)
  return Bound1.MaxX >= Bound2.MinX and Bound1.MinX <= Bound2.MaxX and Bound1.MaxY >= Bound2.MinY and Bound1.MinY <= Bound2.MaxY
end

local function _ExcludeBound(Bound1, Bound2)
  return math.max(Bound1.MinX, Bound2.MinX), math.min(Bound1.MaxX, Bound2.MaxX), math.max(Bound1.MinY, Bound2.MinY), math.min(Bound1.MaxY, Bound2.MaxY)
end

local function _ToGridPos(WorldPos)
  return WorldPos // CellSize
end

local function _PackGridPos(GridPosX, GridPosY)
  return GridPosX << 32 | GridPosY & 4294967295
end

local function _UnpackGridPos(GridPos)
  local x = GridPos >> 32
  local y = GridPos & 4294967295
  if x >= 2147483648 then
    x = x - 4294967296
  end
  if y >= 2147483648 then
    y = y - 4294967296
  end
  return x, y
end

local function _RegisterTaskFunc()
  local TaskFunctions = {}
  TaskFunctions[Operation.Create] = function(self, Info)
    local bSuccess = false
    do
      local Player = self.ScenarioSystem.DPlayers[Info.ScenarioInstanceID]
      if nil == Player or Player.Status ~= self.ScenarioSystem.PlayerTemplate.StatusEnum.Exit then
        local PlayerParams = self.ScenarioSystem.GetPlayerParams()
        PlayerParams.ScenarioInstanceID = Info.ScenarioInstanceID
        PlayerParams.IsAutoPlay = 0 ~= Info.StreamingState & EScenarioStreamingState.Show
        PlayerParams.WithBlackBoard = false
        if Info.bOverrideClapperPos then
          local GridInfo = self.AllScenarioInGridTable[Info.ScenarioInstanceID]
          if nil ~= GridInfo then
            PlayerParams.OverrideClapperPos = BaseType.FVector2D:new(GridInfo.PosX, GridInfo.PosY)
          end
        end
        self.ScenarioSystem:PrepareAssets(PlayerParams)
        local TickInfo = self.TickInfoObjectPool:Get()
        TickInfo.ScenarioID = Info.ScenarioInstanceID
        TickInfo.LastTickTime = self.TickTime or 0.0
        self.ScenarioTickQueue:Enqueue(TickInfo)
        bSuccess = true
      end
    end
    return bSuccess
  end
  TaskFunctions[Operation.Destroy] = function(self, Info)
    local bSuccess = false
    do
      local Player = self.ScenarioSystem.DPlayers[Info.ScenarioInstanceID]
      if nil == Player then
        Player = self.ScenarioSystem.Players and self.ScenarioSystem.Players[Info.ScenarioInstanceID]
      end
      if nil ~= Player then
        Player:Exit(false)
      end
      bSuccess = true
    end
    if Info.StreamingState == EScenarioStreamingState.Excluded and self.ScenarioStates[Info.ScenarioInstanceID] == Info then
      self:_DestroyScenarioState(Info)
    end
    return bSuccess
  end
  TaskFunctions[Operation.Show] = function(self, Info)
    local bSuccess = false
    do
      local Player = self.ScenarioSystem.DPlayers[Info.ScenarioInstanceID]
      if nil ~= Player then
        self.ScenarioShowQueue:Enqueue(Info.ScenarioInstanceID)
        bSuccess = true
      end
    end
    return bSuccess
  end
  TaskFunctions[Operation.Hide] = function(self, Info)
    local bSuccess = false
    do
      local Player = self.ScenarioSystem.DPlayers[Info.ScenarioInstanceID]
      if nil ~= Player and Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Playing then
        self.ScenarioSystem:PausePlayer(Info.ScenarioInstanceID)
        bSuccess = true
      end
    end
    return bSuccess
  end
  TaskFunctions[Operation.RadiusIn] = function(self, Info)
    self.ScenarioBubbleQueue:Enqueue(Info.ScenarioInstanceID)
    return true
  end
  TaskFunctions[Operation.RadiusOut] = function(self, Info)
    local bSuccess = self.DPlayerManager:FadeOutScenarioInstanceDBubble(Info.ScenarioInstanceID)
    return bSuccess
  end
  TaskFunctions[Operation.Escape] = function(self, Info)
    local bSuccess = false
    do
      local Player = self.ScenarioSystem.DPlayers[Info.ScenarioInstanceID]
      if nil ~= Player then
        if Player.Status ~= self.ScenarioSystem.PlayerTemplate.StatusEnum.Playing then
          self.ScenarioSystem:LogDetail("DScenarioFrameManager:Escape: " .. tostring(Info.ScenarioInstanceID))
        else
          Player:StartToEscape()
          bSuccess = true
        end
      end
    end
    return bSuccess
  end
  TaskFunctions[Operation.RestartOutFight] = function(self, Info)
    local bSuccess = false
    do
      local Player = self.ScenarioSystem.DPlayers[Info.ScenarioInstanceID]
      if nil ~= Player and Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Pause then
        self.ScenarioSystem:ResumePlayer(Info.ScenarioInstanceID)
        bSuccess = true
      end
    end
    return bSuccess
  end
  return TaskFunctions
end

local TaskFunctions = _RegisterTaskFunc()

function DScenarioFrameManager:OnConstruct(ScenarioSys, DPlayerManager)
  self.ScenarioSystem = ScenarioSys
  self.DPlayerManager = DPlayerManager
  self.Grid = {}
  self.AllScenarioInGridTable = {}
  self.ScenarioTasks = {}
  self.StatePendingTable = {}
  self.ScenarioStates = {}
  self.ScenarioTickQueue = ScenarioCircularQueue.New()
  self.ScenarioBubbleQueue = ScenarioCircularQueue.New()
  self.ScenarioShowQueue = ScenarioCircularQueue.New()
  self.StateInfoObjectPool = ScenarioObjectPool.New(function()
    return {}
  end)
  self.StatePendingObjectPool = ScenarioObjectPool.New(function()
    return {}
  end)
  self.TickInfoObjectPool = ScenarioObjectPool.New(function()
    return {}
  end)
  self.StreamInfoObjectPool = ScenarioObjectPool.New(function()
    return {}
  end)
  self.CurrentBound = {
    MinX = 0,
    MaxX = 0,
    MinY = 0,
    MaxY = 0,
    CenterX = 0,
    CenterY = 0,
    Radius = 0
  }
  self.LastUpdatePlayerPosX = nil
  self.LastUpdatePlayerPosY = nil
  self.LastPrecisePlayerPosX = 0
  self.LastPrecisePlayerPosY = 0
  self.PreciseUpdateSerial = 0
  self.OperationRadius = {}
  self.OperationRadiusSq_Create = 0
  self.OperationRadiusSq_Destroy = 0
  self.OperationRadiusSq_Show = 0
  self.OperationRadiusSq_Hide = 0
  self.OperationRadiusSq_RadiusIn = 0
  self.OperationRadiusSq_RadiusOut = 0
  self.bScenarioHiding = false
  local Platform = _SP.GEnv and _SP.GEnv.Platform
  self.bIsMobilePlatform = "IOS" == Platform or "Android" == Platform
  self.LoadingTickCost = self.bIsMobilePlatform and 1 or 2
  self.MaxTickCountPerFrame = self.bIsMobilePlatform and 4 or 8
  self.bNeedEnforceSpeakerLimit = false
  self.StateLimitCounts = {}
  self.OscillationTracker = {}
  self.CurrentBound = _CreateBox2D()
  self.LastBound = _CreateBox2D()
  self.GridBound = _CreateBound2D()
  self.LoadAllTableTasks = ScenarioPriorityQueue.New(function(a, b)
    return a.PlayerDisSq < b.PlayerDisSq
  end)
end

function DScenarioFrameManager:OnInitialize(VisibilityModule, RoleManager)
  self.VisibilityModule = VisibilityModule
  self.RoleManager = RoleManager
end

function DScenarioFrameManager:OnUninitialize()
  if self.FastTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
end

function DScenarioFrameManager:UpdateLevelConfig(ScaleLevelConfig, RadiusIn, RadiusOut)
  if nil == ScaleLevelConfig then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:UpdateLevelConfig: ScaleLevelConfig is nil")
    return
  end
  self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:UpdateLevelConfig: DestroyRadius = %d, CreateRadius = %d, HideRadius = %d, ShowRadius = %d, RadiusIn = %d, RadiusOut = %d", ScaleLevelConfig.DestroyRadius or 0, ScaleLevelConfig.CreateRadius or 0, ScaleLevelConfig.HideRadius or 0, ScaleLevelConfig.ShowRadius or 0, RadiusIn or 0, RadiusOut or 0))
  local DestroyRadiusInGrid = ScaleLevelConfig.DestroyRadius or 0
  local CreateRadiusInGrid = ScaleLevelConfig.CreateRadius or 0
  local HideRadiusInGrid = ScaleLevelConfig.HideRadius or 0
  local ShowRadiusInGrid = ScaleLevelConfig.ShowRadius or 0
  local RadiusOutInGrid = RadiusOut or 0
  local RadiusInInGrid = RadiusIn or 0
  if nil ~= ScaleLevelConfig.DPlayerPlotActorCreateMaxNum then
    local CurrentInfo = self.StateLimitCounts[EScenarioStreamingState.Create]
    if nil == CurrentInfo then
      self.StateLimitCounts[EScenarioStreamingState.Create] = {
        LimitCount = ScaleLevelConfig.DPlayerPlotActorCreateMaxNum,
        CurrentCount = 0
      }
    else
      local OldLimit = CurrentInfo.LimitCount
      CurrentInfo.LimitCount = ScaleLevelConfig.DPlayerPlotActorCreateMaxNum
      if OldLimit ~= CurrentInfo.LimitCount then
        self.bNeedEnforceSpeakerLimit = true
      end
    end
  end
  if nil ~= ScaleLevelConfig.DPlayerPlotActorShowMaxNum then
    local CurrentInfo = self.StateLimitCounts[EScenarioStreamingState.Show]
    if nil == CurrentInfo then
      self.StateLimitCounts[EScenarioStreamingState.Show] = {
        LimitCount = ScaleLevelConfig.DPlayerPlotActorShowMaxNum,
        CurrentCount = 0
      }
    else
      CurrentInfo.LimitCount = ScaleLevelConfig.DPlayerPlotActorShowMaxNum
    end
  end
  if nil ~= ScaleLevelConfig.DPlayerPlotActorBubbleMaxNum then
    local CurrentInfo = self.StateLimitCounts[EScenarioStreamingState.Bubble]
    if nil == CurrentInfo then
      self.StateLimitCounts[EScenarioStreamingState.Bubble] = {
        LimitCount = ScaleLevelConfig.DPlayerPlotActorBubbleMaxNum,
        CurrentCount = 0
      }
    else
      CurrentInfo.LimitCount = ScaleLevelConfig.DPlayerPlotActorBubbleMaxNum
    end
  end
  local bChange = false
  if DestroyRadiusInGrid ~= self.OperationRadius[Operation.Destroy] then
    bChange = true
    self.OperationRadius[Operation.Destroy] = DestroyRadiusInGrid
    self.OperationRadiusSq_Destroy = math.floor(DestroyRadiusInGrid * DestroyRadiusInGrid)
  end
  if CreateRadiusInGrid ~= self.OperationRadius[Operation.Create] then
    bChange = true
    self.OperationRadius[Operation.Create] = CreateRadiusInGrid
    self.OperationRadiusSq_Create = math.floor(CreateRadiusInGrid * CreateRadiusInGrid)
  end
  if HideRadiusInGrid ~= self.OperationRadius[Operation.Hide] then
    bChange = true
    self.OperationRadius[Operation.Hide] = HideRadiusInGrid
    self.OperationRadiusSq_Hide = math.floor(HideRadiusInGrid * HideRadiusInGrid)
  end
  if ShowRadiusInGrid ~= self.OperationRadius[Operation.Show] then
    bChange = true
    self.OperationRadius[Operation.Show] = ShowRadiusInGrid
    self.OperationRadiusSq_Show = math.floor(ShowRadiusInGrid * ShowRadiusInGrid)
  end
  if RadiusOutInGrid ~= self.OperationRadius[Operation.RadiusOut] then
    bChange = true
    self.OperationRadius[Operation.RadiusOut] = RadiusOutInGrid
    self.OperationRadiusSq_RadiusOut = math.floor(RadiusOutInGrid * RadiusOutInGrid)
  end
  if RadiusInInGrid ~= self.OperationRadius[Operation.RadiusIn] then
    bChange = true
    self.OperationRadius[Operation.RadiusIn] = RadiusInInGrid
    self.OperationRadiusSq_RadiusIn = math.floor(RadiusInInGrid * RadiusInInGrid)
  end
  if bChange then
    _SetBoundRadius(self.CurrentBound, (DestroyRadiusInGrid or 0) + CellSize - 1 >> CellPower)
    self:_IncrementUpdate()
  end
end

function DScenarioFrameManager:AddScenario(ScenarioInstanceID, WorldPosX, WorldPosY)
  if nil == ScenarioInstanceID then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:AddScenario: ScenarioInstanceID is nil")
    return
  end
  if nil == WorldPosX or nil == WorldPosY then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:AddScenario: WorldPosX or WorldPosY is nil")
    return
  end
  WorldPosX = math.floor(WorldPosX)
  WorldPosY = math.floor(WorldPosY)
  local Info = self:_AddToGrid(ScenarioInstanceID, WorldPosX, WorldPosY)
  if nil ~= Info and _IsInBound(self.CurrentBound, Info.GridPosX, Info.GridPosY) then
    self:_CreateScenarioState(ScenarioInstanceID, Info)
  end
end

function DScenarioFrameManager:UpdateScenario(ScenarioInstanceID, WorldPosX, WorldPosY)
  if nil == ScenarioInstanceID then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:UpdateScenario: ScenarioInstanceID is nil", self.ScenarioSystem.LogVerbosity.Warning)
    return
  end
  if nil == WorldPosX or nil == WorldPosY then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:UpdateScenario: WorldPosX or WorldPosY is nil, ScenarioInstanceID = %d", ScenarioInstanceID), self.ScenarioSystem.LogVerbosity.Warning)
    return
  end
  local GridInfo = self.AllScenarioInGridTable[ScenarioInstanceID]
  if nil == GridInfo then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:UpdateScenario: ScenarioInstanceID = %d is not in grid", ScenarioInstanceID), self.ScenarioSystem.LogVerbosity.Warning)
    return
  end
  WorldPosX = math.floor(WorldPosX)
  WorldPosY = math.floor(WorldPosY)
  self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:UpdateScenario: ScenarioInstanceID = %d, WorldPosX = %f, WorldPosY = %f", ScenarioInstanceID, WorldPosX, WorldPosY))
  local LastGridPosX = _ToGridPos(GridInfo.PosX)
  local LastGridPosY = _ToGridPos(GridInfo.PosY)
  local GridPosX = _ToGridPos(WorldPosX)
  local GridPosY = _ToGridPos(WorldPosY)
  if GridPosX == LastGridPosX and GridPosY == LastGridPosY then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:UpdateScenario: ScenarioInstanceID = %d is not moved, WorldPosX = %f, WorldPosY = %f", ScenarioInstanceID, WorldPosX, WorldPosY))
    return
  end
  self:_RemoveFromGrid(ScenarioInstanceID)
  local Info = self:_AddToGrid(ScenarioInstanceID, WorldPosX, WorldPosY)
  if nil ~= Info then
    local StateInfo = self.ScenarioStates[ScenarioInstanceID]
    if _IsInBound(self.CurrentBound, GridPosX, GridPosY) then
      if nil ~= StateInfo then
        self:_UpdateScenarioState(StateInfo)
      else
        StateInfo = self:_CreateScenarioState(ScenarioInstanceID, Info)
      end
      StateInfo.bOverrideClapperPos = true
    elseif nil ~= StateInfo then
      self:_AddOrUpdatePendingState(StateInfo, EScenarioStreamingState.Excluded)
    end
  end
end

function DScenarioFrameManager:RemoveScenario(ScenarioInstanceID)
  self:_RemoveFromGrid(ScenarioInstanceID)
  local StateInfo = self.ScenarioStates[ScenarioInstanceID]
  if nil ~= StateInfo then
    self:_AddOrUpdatePendingState(StateInfo, EScenarioStreamingState.Excluded)
  end
end

function DScenarioFrameManager:StartEscape()
  self.bScenarioHiding = true
  for _, Info in pairs(self.ScenarioStates) do
    self:_SetState(Info, EScenarioStreamingState.Escape, false)
  end
end

function DScenarioFrameManager:RestartOutFight()
  if self.bScenarioHiding == false then
    return
  end
  self.bScenarioHiding = false
  for _, Info in pairs(self.ScenarioStates) do
    local PendingInfo = self.StatePendingTable[Info.ScenarioInstanceID]
    if Info.StreamingState ~= EScenarioStreamingState.Excluded and (nil == PendingInfo or PendingInfo.NewState ~= EScenarioStreamingState.Excluded) then
      Info.StreamingState = Info.StreamingState & ~EScenarioStreamingState.Escape
      if nil ~= PendingInfo then
        PendingInfo.OldState = PendingInfo.OldState & ~EScenarioStreamingState.Escape
      end
      self:_SetState(Info, EScenarioStreamingState.Escape, true)
      self:_RemoveTask(Operation.Escape, Info)
      self:_RemoveTask(Operation.RestartOutFight, Info)
      local Player = self.ScenarioSystem.DPlayers[Info.ScenarioInstanceID]
      if nil ~= Player and Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Pause then
        self.ScenarioSystem:ResumePlayer(Info.ScenarioInstanceID)
      end
    end
  end
  self.bNeedEnforceSpeakerLimit = true
end

function DScenarioFrameManager:AddOnLoadAllTableTask(ScenarioInstanceID)
  if nil == ScenarioInstanceID then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:AddOnLoadAllTableTask: ScenarioInstanceID is nil")
    return
  end
  local Info = self.ScenarioStates[ScenarioInstanceID]
  if nil == Info then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:AddOnLoadAllTableTask: ScenarioInstanceID = %d is nil", ScenarioInstanceID))
    return
  end
  self.LoadAllTableTasks:Push(Info)
end

function DScenarioFrameManager:EnableDPlayerVisualDebug(Enable)
  self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:EnableDPlayerVisualDebug: Enable: %s", Enable))
  self.bEnableDPlayerVisualDebug = Enable
  if Enable then
    self:_CalcGridBound()
    if self.FastTickHandle == nil then
      self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
    end
  elseif self.FastTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
end

function DScenarioFrameManager:OnCoreTick(DeltaTime, bTickEnabled)
  if self.bForbidScenario then
    return
  end
  if nil == bTickEnabled then
    bTickEnabled = true
  end
  self.TickTime = (self.TickTime or 0.0) + DeltaTime
  if bTickEnabled and self.bScenarioHiding == false and self:_UpdatePlayerPos() then
    self:_IncrementUpdate()
  end
  if bTickEnabled and self.bScenarioHiding == false then
    self:_EnforceSpeakerLimit()
  end
  self:_ProcessPendingStates()
  self:_ProcessLoadAllTableTasks()
  self:_UpdateTaskQueuesOnce()
  self:_ProcessTasks()
  if bTickEnabled and self.bScenarioHiding == false then
    self:_ProcessTick()
    self:_ProcessShow()
    self:_ProcessBubble()
  end
end

function DScenarioFrameManager:OnFastTick(DeltaTime)
  if self.bEnableDPlayerVisualDebug then
    self:DrawGrid()
  end
end

function DScenarioFrameManager:DrawGrid()
  if not _IsBoundValid(self.GridBound) then
    return
  end
  local ScenarioPlayerManager = self.ScenarioSystem:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  local CanvasDrawTool = ScenarioPlayerManager:GetCanvasDrawTool()
  if not CanvasDrawTool then
    return
  end
  local Info = self.StateLimitCounts[EScenarioStreamingState.Create]
  if nil ~= Info then
    local SpeakerLimitText = string.format("DScenario CreateLimit=%d Current=%d", Info.LimitCount, Info.CurrentCount)
    CanvasDrawTool:DrawDebugText(UE.FVector2D(0, 0), SpeakerLimitText, 1, UE.FColor(0, 255, 0, 255))
  end
  local Bound = self.GridBound
  local MinX = Bound.MinX
  local MaxX = Bound.MaxX
  local MinY = Bound.MinY
  local MaxY = Bound.MaxY
  local DrawCellSize = CellSize
  local GridBoundWidth = (MaxX - MinX + 1) * DrawCellSize
  local GridBoundHeight = (MaxY - MinY + 1) * DrawCellSize
  local ScreenSize = UE.UWidgetLayoutLibrary.GetViewportSize(ScenarioPlayerManager)
  local ScaleX = ScreenSize.X / GridBoundWidth
  local ScaleY = ScreenSize.Y / GridBoundHeight
  local Scale = math.min(ScaleX, ScaleY) * 0.999
  local BoundLeft = 0
  local BoundTop = 0
  local BoundRight = GridBoundWidth * Scale
  local BoundBottom = GridBoundHeight * Scale
  local LeftTop = UE.FVector2D(BoundLeft, BoundTop)
  local RightTop = UE.FVector2D(BoundRight, BoundTop)
  local RightBottom = UE.FVector2D(BoundRight, BoundBottom)
  local LeftBottom = UE.FVector2D(BoundLeft, BoundBottom)
  local BorderConfig = UE.FCanvasDrawConfig()
  BorderConfig.MainColor = UE.FColor(255, 255, 255, 255)
  BorderConfig.LineThickness = 2
  CanvasDrawTool:DrawDebugLine(LeftTop, RightTop, BorderConfig)
  CanvasDrawTool:DrawDebugLine(RightTop, RightBottom, BorderConfig)
  CanvasDrawTool:DrawDebugLine(RightBottom, LeftBottom, BorderConfig)
  CanvasDrawTool:DrawDebugLine(LeftBottom, LeftTop, BorderConfig)
  local GridLineConfig = UE.FCanvasDrawConfig()
  GridLineConfig.MainColor = UE.FColor(128, 128, 128, 255)
  GridLineConfig.LineThickness = 1
  for GridY = MinY, MaxY + 1 do
    local RelativeY = (GridY - MinY) * DrawCellSize * Scale
    local StartPos = UE.FVector2D(BoundLeft, RelativeY)
    local EndPos = UE.FVector2D(BoundRight, RelativeY)
    CanvasDrawTool:DrawDebugLine(StartPos, EndPos, GridLineConfig)
  end
  for GridX = MinX, MaxX + 1 do
    local RelativeX = (GridX - MinX) * DrawCellSize * Scale
    local StartPos = UE.FVector2D(RelativeX, BoundTop)
    local EndPos = UE.FVector2D(RelativeX, BoundBottom)
    CanvasDrawTool:DrawDebugLine(StartPos, EndPos, GridLineConfig)
  end
  local CurrentBound = self.CurrentBound
  if _IsBoxValid(CurrentBound) then
    local CurrentBoundLeft = (CurrentBound.MinX - MinX) * DrawCellSize * Scale
    local CurrentBoundTop = (CurrentBound.MinY - MinY) * DrawCellSize * Scale
    local CurrentBoundRight = (CurrentBound.MaxX - MinX + 1) * DrawCellSize * Scale
    local CurrentBoundBottom = (CurrentBound.MaxY - MinY + 1) * DrawCellSize * Scale
    local CurrentBoundLeftTop = UE.FVector2D(CurrentBoundLeft, CurrentBoundTop)
    local CurrentBoundRightTop = UE.FVector2D(CurrentBoundRight, CurrentBoundTop)
    local CurrentBoundRightBottom = UE.FVector2D(CurrentBoundRight, CurrentBoundBottom)
    local CurrentBoundLeftBottom = UE.FVector2D(CurrentBoundLeft, CurrentBoundBottom)
    local CurrentBoundConfig = UE.FCanvasDrawConfig()
    CurrentBoundConfig.MainColor = UE.FColor(255, 0, 0, 255)
    CurrentBoundConfig.LineThickness = 3
    CurrentBoundConfig.bFillShape = false
    CanvasDrawTool:DrawDebugLine(CurrentBoundLeftTop, CurrentBoundRightTop, CurrentBoundConfig)
    CanvasDrawTool:DrawDebugLine(CurrentBoundRightTop, CurrentBoundRightBottom, CurrentBoundConfig)
    CanvasDrawTool:DrawDebugLine(CurrentBoundRightBottom, CurrentBoundLeftBottom, CurrentBoundConfig)
    CanvasDrawTool:DrawDebugLine(CurrentBoundLeftBottom, CurrentBoundLeftTop, CurrentBoundConfig)
    local OperationRadiusConfig = UE.FCanvasDrawConfig()
    OperationRadiusConfig.LineThickness = 2
    OperationRadiusConfig.bFillShape = false
    for i, Radius in ipairs(self.OperationRadius or {}) do
      if Radius > 0 then
        local Hue = (i - 1) * 60
        local Color = UE.FLinearColor()
        UE.UKismetMathLibrary.LinearColor_SetFromHSV(Color, Hue, 255, 255, 255)
        OperationRadiusConfig.MainColor = Color:ToFColor(true)
        local Center = UE.FVector2D((self.PlayerPosX - MinX * DrawCellSize) * Scale, (self.PlayerPosY - MinY * DrawCellSize) * Scale)
        CanvasDrawTool:DrawDebugCircle(Center, Radius * Scale, OperationRadiusConfig)
      end
    end
  end
  local CountTable = {}
  for _, Info in pairs(self.AllScenarioInGridTable) do
    local Count = 0
    local Index = _PackGridPos(Info.GridPosX, Info.GridPosY)
    if nil == CountTable[Index] then
      CountTable[Index] = 1
      Count = 1
    else
      Count = CountTable[Index] + 1
      CountTable[Index] = Count
    end
  end
  local TextScale = 0.7
  local TextColor = UE.FColor(0, 255, 0, 255)
  local ExcludeTextScale = 1.0
  local ExcludeTextColor = UE.FColor(255, 0, 0, 255)
  for Index, Count in pairs(CountTable) do
    local GridX, GridY = _UnpackGridPos(Index)
    local TextX = (GridX - MinX) * DrawCellSize * Scale
    local TextY = (GridY - MinY) * DrawCellSize * Scale
    local TextPosition = UE.FVector2D(TextX, TextY)
    if _IsInBound(CurrentBound, GridX, GridY) then
      local GridInfo = self.Grid[Index]
      local Text = string.format("%d:", Count)
      if nil ~= GridInfo then
        for ScenarioID, _ in pairs(GridInfo) do
          local StateInfo = self.ScenarioStates[ScenarioID]
          if nil ~= StateInfo then
            Text = string.format("%s%d,", Text, StateInfo.StreamingState)
          end
        end
        CanvasDrawTool:DrawDebugText(TextPosition, Text, TextScale, TextColor)
      end
    else
      CanvasDrawTool:DrawDebugText(TextPosition, tostring(-Count), ExcludeTextScale, ExcludeTextColor)
    end
  end
end

function DScenarioFrameManager:_ExecBoundIncrement(ExecFunc, Bound, MinX, MaxX, MinY, MaxY)
  for GridPosY = Bound.MinY, Bound.MaxY do
    if GridPosY < MinY or MaxY < GridPosY then
      for GridPosX = Bound.MinX, Bound.MaxX do
        ExecFunc(self, GridPosX, GridPosY)
      end
    else
      for GridPosX = Bound.MinX, MinX - 1 do
        ExecFunc(self, GridPosX, GridPosY)
      end
      for GridPosX = MaxX + 1, Bound.MaxX do
        ExecFunc(self, GridPosX, GridPosY)
      end
    end
  end
end

function DScenarioFrameManager:_ExecBound(ExecFunc, Bound)
  for GridPosY = Bound.MinY, Bound.MaxY do
    for GridPosX = Bound.MinX, Bound.MaxX do
      ExecFunc(self, GridPosX, GridPosY)
    end
  end
end

function DScenarioFrameManager:_AddToGrid(ScenarioInstanceID, WorldPosX, WorldPosY)
  local GridPosX = _ToGridPos(WorldPosX)
  local GridPosY = _ToGridPos(WorldPosY)
  local Index = _PackGridPos(GridPosX, GridPosY)
  local GridInfo = self.Grid[Index]
  if nil == GridInfo then
    GridInfo = {}
    self.Grid[Index] = GridInfo
  elseif nil ~= GridInfo[ScenarioInstanceID] then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:AddToGrid: ScenarioInstanceID %d already in grid, GridPosX = %d, GridPosY = %d", ScenarioInstanceID, GridPosX, GridPosY))
    return nil
  end
  local StreamingInfo = self.StreamInfoObjectPool:Get()
  StreamingInfo.PosX = WorldPosX
  StreamingInfo.PosY = WorldPosY
  StreamingInfo.GridPosX = GridPosX
  StreamingInfo.GridPosY = GridPosY
  GridInfo[ScenarioInstanceID] = StreamingInfo
  self.AllScenarioInGridTable[ScenarioInstanceID] = StreamingInfo
  if self.bEnableDPlayerVisualDebug then
    _ExpandBound(self.GridBound, GridPosX, GridPosY)
  end
  return StreamingInfo
end

function DScenarioFrameManager:_RemoveFromGrid(ScenarioInstanceID)
  local Info = self.AllScenarioInGridTable[ScenarioInstanceID]
  if nil == Info then
    return
  end
  local Index = _PackGridPos(Info.GridPosX, Info.GridPosY)
  local GridInfo = self.Grid[Index]
  if nil == GridInfo then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:RemoveFromGrid: GridInfo is nil, GridPosX = %d, GridPosY = %d, ScenarioInstanceID = %d", Info.GridPosX, Info.GridPosY, ScenarioInstanceID))
  else
    GridInfo[ScenarioInstanceID] = nil
    if nil == next(GridInfo) then
      self.Grid[Index] = nil
      if self.bEnableDPlayerVisualDebug then
        self:_CalcGridBound()
      end
    end
  end
  self.AllScenarioInGridTable[ScenarioInstanceID] = nil
  self.StreamInfoObjectPool:Recycle(Info)
end

function DScenarioFrameManager:_CalcGridBound()
  if self.GridBound == nil then
    self.GridBound = _CreateBound2D()
  else
    self.GridBound.MinX = math.maxinteger
    self.GridBound.MaxX = -math.maxinteger
    self.GridBound.MinY = math.maxinteger
    self.GridBound.MaxY = -math.maxinteger
  end
  for Packed, _ in pairs(self.Grid) do
    local GridPosX, GridPosY = _UnpackGridPos(Packed)
    _ExpandBound(self.GridBound, GridPosX, GridPosY)
  end
end

function DScenarioFrameManager:_CreateTask(InOperation, Info)
  local Task = self.ScenarioTasks[InOperation]
  if nil == Task then
    local Comparator
    if 0 == InOperation & 1 or InOperation == Operation.RestartOutFight then
      function Comparator(a, b)
        return a.PlayerDisSq < b.PlayerDisSq
      end
    else
      function Comparator(a, b)
        return a.PlayerDisSq > b.PlayerDisSq
      end
    end
    Task = ScenarioPriorityQueue.New(Comparator)
    self.ScenarioTasks[InOperation] = Task
  end
  Task:Push(Info)
end

function DScenarioFrameManager:_RemoveTask(Operation, Info)
  local Task = self.ScenarioTasks[Operation]
  if nil == Task then
    return
  end
  Task:Remove(Info)
end

function DScenarioFrameManager:_RemoveTaskAfterOperation(StartOp, Info)
  for Op, TaskQueue in pairs(self.ScenarioTasks) do
    if StartOp < Op and nil ~= TaskQueue then
      TaskQueue:Remove(Info)
    end
  end
end

function DScenarioFrameManager:_ProcessOperationTask(Operation, Queue)
  local TaskFunc = TaskFunctions[Operation]
  while not Queue:IsEmpty() do
    local Info = Queue:Pop()
    if TaskFunc(self, Info) then
      return true
    end
  end
  return false
end

function DScenarioFrameManager:_ProcessPendingState(ScenarioInstanceID, PendingInfo)
  if nil == PendingInfo then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:ProcessPendingState: PendingInfo is nil, ScenarioInstanceID = %d", ScenarioInstanceID), self.ScenarioSystem.LogVerbosity.Warning)
    return
  end
  if PendingInfo.OldState == PendingInfo.NewState then
    return
  end
  local ScenarioInfo = self.ScenarioStates[ScenarioInstanceID]
  if nil == ScenarioInfo then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:ProcessPendingState: ScenarioInfo is nil, ScenarioInstanceID = %d", ScenarioInstanceID), self.ScenarioSystem.LogVerbosity.Warning)
    return
  end
  ScenarioInfo.StreamingState = PendingInfo.NewState
  if SpeakerLimitConfig.ENABLED then
    local CreateLimitInfo = self.StateLimitCounts[EScenarioStreamingState.Create]
    if CreateLimitInfo then
      local bOldHasCreate = PendingInfo.OldState ~= EScenarioStreamingState.Excluded and 0 ~= PendingInfo.OldState & EScenarioStreamingState.Create
      local bNewHasCreate = PendingInfo.NewState ~= EScenarioStreamingState.Excluded and 0 ~= PendingInfo.NewState & EScenarioStreamingState.Create
      if not bOldHasCreate and bNewHasCreate then
        local Delta = ScenarioInfo.SpeakerCount > 0 and ScenarioInfo.SpeakerCount or SpeakerLimitConfig.DEFAULT_ESTIMATE
        CreateLimitInfo.CurrentCount = CreateLimitInfo.CurrentCount + Delta
      elseif bOldHasCreate and not bNewHasCreate then
        local Delta = ScenarioInfo.SpeakerCount > 0 and ScenarioInfo.SpeakerCount or SpeakerLimitConfig.DEFAULT_ESTIMATE
        CreateLimitInfo.CurrentCount = CreateLimitInfo.CurrentCount - Delta
        self.bNeedEnforceSpeakerLimit = true
      end
    end
  end
  if PendingInfo.NewState == EScenarioStreamingState.Excluded then
    self:_CreateTask(Operation.Destroy, ScenarioInfo)
    self:_RemoveTaskAfterOperation(Operation.Destroy, ScenarioInfo)
    return
  end
  self:_CreateTaskByState(ScenarioInfo, PendingInfo, EScenarioStreamingState.Create)
  self:_CreateTaskByState(ScenarioInfo, PendingInfo, EScenarioStreamingState.Show)
  self:_CreateTaskByState(ScenarioInfo, PendingInfo, EScenarioStreamingState.Bubble)
  self:_CreateTaskByState(ScenarioInfo, PendingInfo, EScenarioStreamingState.Escape)
end

function DScenarioFrameManager:_CreateTaskByState(ScenarioInfo, PendingInfo, State)
  local Old = PendingInfo.OldState & State
  local New = PendingInfo.NewState & State
  if Old ~= New then
    local Pow = _Log2(State)
    local Create, Remove = 2, 1
    if New ~= State then
      Create, Remove = Remove, Create
    end
    self:_CreateTask((Pow << 1) + Create, ScenarioInfo)
    self:_RemoveTask((Pow << 1) + Remove, ScenarioInfo)
  end
end

function DScenarioFrameManager:_CreateScenarioState(ScenarioInstanceID, Info)
  local StreamingInfo = self.ScenarioStates[ScenarioInstanceID]
  if nil == StreamingInfo then
    StreamingInfo = self.StateInfoObjectPool:Get()
    StreamingInfo.ScenarioInstanceID = ScenarioInstanceID
    StreamingInfo.PosX = Info.PosX
    StreamingInfo.PosY = Info.PosY
    StreamingInfo.GridPosX = Info.GridPosX
    StreamingInfo.GridPosY = Info.GridPosY
    StreamingInfo.StreamingState = EScenarioStreamingState.None
    StreamingInfo.PlayerDisSq = 0
    StreamingInfo.SpeakerCount = 0
    StreamingInfo.bSpeakerLimitSuppressed = false
    self.ScenarioStates[ScenarioInstanceID] = StreamingInfo
  else
    StreamingInfo.PosX = Info.PosX
    StreamingInfo.PosY = Info.PosY
    StreamingInfo.GridPosX = Info.GridPosX
    StreamingInfo.GridPosY = Info.GridPosY
    StreamingInfo.StreamingState = EScenarioStreamingState.None
    StreamingInfo.bSpeakerLimitSuppressed = false
  end
  self:_RestoreSpeakerCountFromCache(StreamingInfo)
  self:_UpdateScenarioState(StreamingInfo)
  return StreamingInfo
end

function DScenarioFrameManager:_RestoreSpeakerCountFromCache(StreamingInfo)
  local CachedSpeakerCount = self.SpeakerCountCache and self.SpeakerCountCache[StreamingInfo.ScenarioInstanceID]
  if nil == CachedSpeakerCount then
    return
  end
  StreamingInfo.SpeakerCount = CachedSpeakerCount
  local CreateLimitInfo = self.StateLimitCounts[EScenarioStreamingState.Create]
  if nil ~= CreateLimitInfo and CachedSpeakerCount > CreateLimitInfo.LimitCount then
    StreamingInfo.bSpeakerLimitSuppressed = true
  end
end

function DScenarioFrameManager:_DestroyScenarioState(StreamingInfo)
  if nil == StreamingInfo then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:_DestroyScenarioState: StreamingInfo is nil", self.ScenarioSystem.LogVerbosity.Warning)
    return
  end
  self.StateInfoObjectPool:Recycle(StreamingInfo)
  self.ScenarioStates[StreamingInfo.ScenarioInstanceID] = nil
end

function DScenarioFrameManager:_UpdateScenarioState(Info, bSkipPendingWhenSameState)
  if self.AllScenarioInGridTable[Info.ScenarioInstanceID] == nil then
    if nil == self.StatePendingTable[Info.ScenarioInstanceID] then
      self:_AddOrUpdatePendingState(Info, EScenarioStreamingState.Excluded)
    end
    return
  end
  if self.CurrentBound.Radius <= 0 then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:UpdateScenarioState: Radius is 0")
    return
  end
  local DisX = Info.PosX - (self.PlayerPosX or 0)
  local DisY = Info.PosY - (self.PlayerPosY or 0)
  local DisSq = DisX * DisX + DisY * DisY
  local Offset = Info.PlayerDisSq - DisSq
  if 0 ~= Offset or 0 == Info.PlayerDisSq and 0 == DisSq then
    Info.PlayerDisSq = DisSq
    self.NeedUpdateTaskQueue = true
  else
    return
  end
  local NewState = Info.StreamingState & ~EScenarioStreamingState.Escape
  if Info.PlayerDisSq <= self.OperationRadiusSq_Create then
    if not Info.bSpeakerLimitSuppressed then
      NewState = NewState | EScenarioStreamingState.Create
    end
  elseif Info.PlayerDisSq > self.OperationRadiusSq_Destroy then
    NewState = NewState & ~EScenarioStreamingState.Create
    if Info.bSpeakerLimitSuppressed then
      Info.bSpeakerLimitSuppressed = false
    end
  end
  if 0 == NewState & EScenarioStreamingState.Create then
    NewState = EScenarioStreamingState.None
  else
    if Info.PlayerDisSq <= self.OperationRadiusSq_Show then
      NewState = NewState | EScenarioStreamingState.Show
    elseif Info.PlayerDisSq > self.OperationRadiusSq_Hide then
      NewState = NewState & ~EScenarioStreamingState.Show
    end
    if 0 == NewState & EScenarioStreamingState.Show then
      NewState = NewState & ~EScenarioStreamingState.Bubble
      NewState = NewState & ~EScenarioStreamingState.Escape
    else
      local BubbleRadiusInSq = self.OperationRadiusSq_RadiusIn
      local BubbleRadiusOutSq = self.OperationRadiusSq_RadiusOut
      local DPlayers = self.ScenarioSystem and self.ScenarioSystem.DPlayers
      local Player = DPlayers and DPlayers[Info.ScenarioInstanceID]
      if nil ~= Player then
        if nil ~= Player.GetBubbleDistance then
          local BubbleDistance = Player:GetBubbleDistance() or 0
          if BubbleDistance > 0 then
            BubbleRadiusInSq = BubbleDistance * BubbleDistance
          end
        end
        if nil ~= Player.GetBubbleExitDistance then
          local BubbleExitDistance = Player:GetBubbleExitDistance() or 0
          if BubbleExitDistance > 0 then
            BubbleRadiusOutSq = BubbleExitDistance * BubbleExitDistance
          end
        end
      end
      if BubbleRadiusInSq >= Info.PlayerDisSq then
        NewState = NewState | EScenarioStreamingState.Bubble
      elseif BubbleRadiusOutSq < Info.PlayerDisSq then
        NewState = NewState & ~EScenarioStreamingState.Bubble
      end
    end
  end
  if Info.StreamingState == NewState and bSkipPendingWhenSameState then
    return
  end
  self:_AddOrUpdatePendingState(Info, NewState)
end

function DScenarioFrameManager:_SetState(Info, State, bClear)
  if nil == Info then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:_SetState: Info is nil")
    return
  end
  local PendingInfo = self.StatePendingTable[Info.ScenarioInstanceID]
  local NewState = PendingInfo and PendingInfo.NewState or Info.StreamingState
  if bClear then
    NewState = NewState & ~State
  else
    NewState = NewState | State
  end
  self:_AddOrUpdatePendingState(Info, NewState)
end

function DScenarioFrameManager:_AddOrUpdatePendingState(Info, NewState)
  if nil == Info then
    self.ScenarioSystem:LogDetail("DScenarioFrameManager:_AddOrUpdatePendingState: Info is nil")
    return
  end
  local PendingInfo = self.StatePendingTable[Info.ScenarioInstanceID]
  if nil == PendingInfo then
    if NewState ~= Info.StreamingState then
      PendingInfo = self.StatePendingObjectPool:Get()
      PendingInfo.OldState = Info.StreamingState
      PendingInfo.NewState = NewState
      self.StatePendingTable[Info.ScenarioInstanceID] = PendingInfo
    end
  elseif Info.StreamingState == NewState then
    self.StatePendingObjectPool:Recycle(PendingInfo)
    self.StatePendingTable[Info.ScenarioInstanceID] = nil
  else
    PendingInfo.NewState = NewState
  end
end

function DScenarioFrameManager._SortCandidates(a, b)
  if a.PlayerDisSq ~= b.PlayerDisSq then
    return a.PlayerDisSq < b.PlayerDisSq
  end
  return a.ScenarioInstanceID < b.ScenarioInstanceID
end

function DScenarioFrameManager:_EnforceSpeakerLimit()
  if not SpeakerLimitConfig.ENABLED then
    return
  end
  local LimitInfo = self.StateLimitCounts[EScenarioStreamingState.Create]
  if nil == LimitInfo then
    return
  end
  local LimitCount = LimitInfo.LimitCount
  if LimitCount < 0 then
    return
  end
  if not self.bNeedEnforceSpeakerLimit and nil == next(self.StatePendingTable) and LimitCount >= LimitInfo.CurrentCount then
    return
  end
  local bFromCorrection = self.bNeedEnforceSpeakerLimit
  self.bNeedEnforceSpeakerLimit = false
  local Candidates = {}
  local TotalActiveSpeakers = 0
  local bHasSuppressed = false
  for ID, State in pairs(self.ScenarioStates) do
    local PendingInfo = self.StatePendingTable[ID]
    local EffectiveState = PendingInfo and PendingInfo.NewState or State.StreamingState
    if EffectiveState ~= EScenarioStreamingState.Excluded then
      local bInCreateRadius = State.PlayerDisSq <= self.OperationRadiusSq_Create
      local bHasCreate = EffectiveState ~= EScenarioStreamingState.Excluded and 0 ~= EffectiveState & EScenarioStreamingState.Create
      if bInCreateRadius or bHasCreate then
        local Count = State.SpeakerCount > 0 and State.SpeakerCount or SpeakerLimitConfig.DEFAULT_ESTIMATE
        if bHasCreate then
          TotalActiveSpeakers = TotalActiveSpeakers + Count
        end
        Candidates[#Candidates + 1] = State
        if State.bSpeakerLimitSuppressed then
          bHasSuppressed = true
        end
      end
    end
  end
  if LimitCount >= TotalActiveSpeakers and not bFromCorrection and not bHasSuppressed then
    return
  end
  table.sort(Candidates, self._SortCandidates)
  local RunningCount = 0
  local PromoteCount = 0
  local SuppressCount = 0
  for _, State in ipairs(Candidates) do
    local SpeakerCount = State.SpeakerCount > 0 and State.SpeakerCount or SpeakerLimitConfig.DEFAULT_ESTIMATE
    if LimitCount >= RunningCount + SpeakerCount then
      RunningCount = RunningCount + SpeakerCount
      if State.bSpeakerLimitSuppressed then
        State.bSpeakerLimitSuppressed = false
        PromoteCount = PromoteCount + 1
      end
    else
      if not State.bSpeakerLimitSuppressed then
        State.bSpeakerLimitSuppressed = true
        SuppressCount = SuppressCount + 1
      end
      local PendingInfo = self.StatePendingTable[State.ScenarioInstanceID]
      local EffectiveState = PendingInfo and PendingInfo.NewState or State.StreamingState
      if 0 ~= EffectiveState & EScenarioStreamingState.Create then
        self:_AddOrUpdatePendingState(State, EScenarioStreamingState.None)
      end
    end
  end
end

function DScenarioFrameManager:_ProcessPendingStates()
  for ScenarioInstanceID, PendingInfo in pairs(self.StatePendingTable) do
    self:_ProcessPendingState(ScenarioInstanceID, PendingInfo)
    self.StatePendingTable[ScenarioInstanceID] = nil
  end
end

function DScenarioFrameManager:_ProcessTasks()
  local BudgetRemaining = FRAME_TASK_BUDGET
  for CurOperation, Task in pairs(self.ScenarioTasks) do
    local Cost = OperationCost[CurOperation] or 0
    if Cost <= 0 then
      self:_ProcessOperationTask(CurOperation, Task)
    elseif BudgetRemaining >= Cost and self:_ProcessOperationTask(CurOperation, Task) then
      BudgetRemaining = BudgetRemaining - Cost
    end
  end
end

function DScenarioFrameManager:_ProcessTick()
  local Count = math.min(self.ScenarioTickQueue:GetSize(), self.MaxTickCountPerFrame or 8)
  if _DisSq(self.LastPrecisePlayerPosX, self.LastPrecisePlayerPosY, self.PlayerPosX, self.PlayerPosY) > PreciseMoveThreshold then
    self.LastPrecisePlayerPosX = self.PlayerPosX
    self.LastPrecisePlayerPosY = self.PlayerPosY
    if self.PreciseUpdateSerial >= 2147483647 then
      self.PreciseUpdateSerial = 0
    else
      self.PreciseUpdateSerial = self.PreciseUpdateSerial + 1
    end
  end
  local UsedCount = 0
  local LoadingTickCost = self.LoadingTickCost or 2
  for i = 1, Count do
    if Count <= UsedCount then
      break
    end
    local bDestroy = true
    local TickInfo = self.ScenarioTickQueue:Dequeue()
    if nil ~= TickInfo then
      local StateInfo = self.ScenarioStates[TickInfo.ScenarioID]
      if nil ~= StateInfo and StateInfo.StreamingState ~= EScenarioStreamingState.None then
        bDestroy = false
        self.ScenarioTickQueue:Enqueue(TickInfo)
        local Player = self.ScenarioSystem.DPlayers[TickInfo.ScenarioID]
        if nil ~= Player then
          if StateInfo.PreciseUpdateSerial ~= self.PreciseUpdateSerial then
            if _IsInBound(self.CurrentBound, StateInfo.GridPosX, StateInfo.GridPosY) then
              self:_UpdateScenarioState(StateInfo)
            end
            StateInfo.PreciseUpdateSerial = self.PreciseUpdateSerial
          end
          if nil == self.ScenarioSystem.DPlayerManager.ScenarioIDSpeakerID2WidgetComponentID[TickInfo.ScenarioID] or 0 ~= StateInfo.StreamingState & EScenarioStreamingState.Bubble then
            local DeltaTime = self.TickTime - (TickInfo.LastTickTime or 0.0)
            Player:Tick(DeltaTime, DeltaTime)
            TickInfo.LastTickTime = self.TickTime
            if Player.Status <= self.ScenarioSystem.PlayerTemplate.StatusEnum.AssetsPrepared then
              UsedCount = UsedCount + LoadingTickCost
            else
              UsedCount = UsedCount + 1
            end
          end
        end
      end
    end
    if bDestroy and nil ~= TickInfo then
      self.TickInfoObjectPool:Recycle(TickInfo)
    end
  end
end

function DScenarioFrameManager:_ProcessShow()
  local Count = math.min(self.ScenarioShowQueue:GetSize(), 1)
  for i = 1, Count do
    local ScenarioInstanceID = self.ScenarioShowQueue:Dequeue()
    local bEnqueue = false
    if nil ~= ScenarioInstanceID then
      local Player = self.ScenarioSystem.DPlayers[ScenarioInstanceID]
      if nil ~= Player then
        local StateInfo = self.ScenarioStates[ScenarioInstanceID]
        if nil ~= StateInfo then
          local bVisible = true
          if StateInfo.StreamingState == EScenarioStreamingState.Excluded then
            bVisible = false
          elseif 0 == StateInfo.StreamingState & EScenarioStreamingState.Show then
            bVisible = false
          else
            bEnqueue = true
          end
          if bVisible and nil ~= self.VisibilityModule then
            bVisible = self.VisibilityModule:CheckStaticObjectVisibility(ScenarioInstanceID, self.ScenarioSystem.SystemNameIndex, self.PlayerPosX, self.PlayerPosY, self.PlayerPosZ, self.OperationRadius[Operation.Show] or 0)
          end
          if not bVisible then
            if Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Playing then
              self.ScenarioSystem:PausePlayer(ScenarioInstanceID)
            end
          elseif Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.AssetsPrepared then
            if not Player.IsAutoPlay then
              self.ScenarioSystem:Play(ScenarioInstanceID)
            end
          elseif Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Pause then
            self.ScenarioSystem:ResumePlayer(ScenarioInstanceID)
          end
        end
      end
    end
    if bEnqueue then
      self.ScenarioShowQueue:Enqueue(ScenarioInstanceID)
    end
  end
end

function DScenarioFrameManager:_ProcessBubble()
  local Count = math.min(self.ScenarioBubbleQueue:GetSize(), 2)
  for i = 1, Count do
    local ScenarioInstanceID = self.ScenarioBubbleQueue:Dequeue()
    if nil ~= ScenarioInstanceID then
      local StateInfo = self.ScenarioStates[ScenarioInstanceID]
      if nil ~= StateInfo then
        if StateInfo.StreamingState == EScenarioStreamingState.Excluded then
          self.DPlayerManager:FadeOutScenarioInstanceDBubble(ScenarioInstanceID)
        elseif 0 == StateInfo.StreamingState & EScenarioStreamingState.Bubble then
          self.DPlayerManager:FadeOutScenarioInstanceDBubble(ScenarioInstanceID)
        elseif not self.DPlayerManager:FadeInScenarioInstanceDBubble(ScenarioInstanceID) then
          self.ScenarioBubbleQueue:Enqueue(ScenarioInstanceID)
        end
      end
    end
  end
end

function DScenarioFrameManager:_ProcessLoadAllTableTasks()
  local Task = self.LoadAllTableTasks:Pop()
  if nil == Task then
    return
  end
  local Player = self.ScenarioSystem.DPlayers[Task.ScenarioInstanceID]
  if nil == Player then
    self.ScenarioSystem:LogDetail(string.format("DScenarioFrameManager:_ProcessLoadAllTableTasks: Player is nil, ScenarioInstanceID = %d", Task.ScenarioInstanceID))
    return
  end
  if SpeakerLimitConfig.ENABLED and nil ~= self.ScenarioStates[Task.ScenarioInstanceID] then
    local ScenarioState = self.ScenarioStates[Task.ScenarioInstanceID]
    local OldEstimate = ScenarioState.SpeakerCount > 0 and ScenarioState.SpeakerCount or SpeakerLimitConfig.DEFAULT_ESTIMATE
    local NewSpeakerCount = Player:GetSpeakerCount()
    ScenarioState.SpeakerCount = NewSpeakerCount
    self.SpeakerCountCache = self.SpeakerCountCache or {}
    self.SpeakerCountCache[Task.ScenarioInstanceID] = NewSpeakerCount
    local CreateLimitInfo = self.StateLimitCounts[EScenarioStreamingState.Create]
    if CreateLimitInfo then
      local CorrectionDelta = NewSpeakerCount - OldEstimate
      CreateLimitInfo.CurrentCount = CreateLimitInfo.CurrentCount + CorrectionDelta
      local bOverLimit = CreateLimitInfo.CurrentCount > CreateLimitInfo.LimitCount
      if bOverLimit then
        self.bNeedEnforceSpeakerLimit = true
        self:_EnforceSpeakerLimit()
        if ScenarioState.bSpeakerLimitSuppressed then
          self:_AddOrUpdatePendingState(ScenarioState, EScenarioStreamingState.None)
          self.ScenarioSystem:StopAndUnload(Task.ScenarioInstanceID)
          return
        end
      end
    end
  end
  Player:OnLoadAllTables()
end

function DScenarioFrameManager:_UpdatePlayerPos()
  local bUpdate = false
  do
    local PlayerPosX, PlayerPosY, PlayerPosZ = self.RoleManager:GetCharacterLocation_CPP()
    self.PlayerPosX = math.floor(PlayerPosX)
    self.PlayerPosY = math.floor(PlayerPosY)
    self.PlayerPosZ = math.floor(PlayerPosZ)
    local bInitialize = self.LastUpdatePlayerPosX == nil or nil == self.LastUpdatePlayerPosY
    if bInitialize or _DisSq(self.PlayerPosX, self.PlayerPosY, self.LastUpdatePlayerPosX, self.LastUpdatePlayerPosY) > MoveThreshold then
      self.LastUpdatePlayerPosX = self.PlayerPosX
      self.LastUpdatePlayerPosY = self.PlayerPosY
      local CenterX, CenterY = _ToGridPos(self.PlayerPosX), _ToGridPos(self.PlayerPosY)
      if bInitialize or CenterX ~= self.CurrentBound.CenterX or CenterY ~= self.CurrentBound.CenterY then
        _CopyBox2D(self.LastBound, self.CurrentBound)
        _SetBoundCenter(self.CurrentBound, CenterX, CenterY)
        bUpdate = true
      end
    end
  end
  return bUpdate
end

function DScenarioFrameManager:_ExecAdd(GridPosX, GridPosY)
  local Index = _PackGridPos(GridPosX, GridPosY)
  local GridInfo = self.Grid[Index]
  if nil == GridInfo then
    return
  end
  for ScenarioInstanceID, Info in pairs(GridInfo) do
    self:_CreateScenarioState(ScenarioInstanceID, Info)
  end
end

function DScenarioFrameManager:_IncrementUpdate()
  local MinX, MaxX, MinY, MaxY = _ExcludeBound(self.CurrentBound, self.LastBound)
  if MinX <= MaxX and MinY <= MaxY then
    local _ScenarioStates = self.ScenarioStates
    local _UpdateScenarioState = self._UpdateScenarioState
    local _AddOrUpdatePendingState = self._AddOrUpdatePendingState
    local _Excluded = EScenarioStreamingState.Excluded
    for _, ScenarioState in pairs(_ScenarioStates) do
      local gx = ScenarioState.GridPosX
      local gy = ScenarioState.GridPosY
      if MinX <= gx and MaxX >= gx and MinY <= gy and MaxY >= gy then
        _UpdateScenarioState(self, ScenarioState, true)
      else
        _AddOrUpdatePendingState(self, ScenarioState, _Excluded)
      end
    end
    self:_ExecBoundIncrement(self._ExecAdd, self.CurrentBound, MinX, MaxX, MinY, MaxY)
  else
    for _, ScenarioState in pairs(self.ScenarioStates) do
      self:_AddOrUpdatePendingState(ScenarioState, EScenarioStreamingState.Excluded)
    end
    self:_ExecBound(self._ExecAdd, self.CurrentBound)
  end
end

function DScenarioFrameManager:_UpdateTaskQueuesOnce()
  if self.NeedUpdateTaskQueue == false then
    return
  end
  self.NeedUpdateTaskQueue = false
  for _, TaskQueue in pairs(self.ScenarioTasks) do
    if TaskQueue and not TaskQueue:IsEmpty() then
      TaskQueue:ReHeap()
    end
  end
end

return DScenarioFrameManager
