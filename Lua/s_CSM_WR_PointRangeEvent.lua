local s_CSM_WR_PointRangeEvent = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local POINT_RANGE_EVENT_SUB_TYPE = _SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_PointRange
local MAP_ID_WORLD_DIVISOR = 1.0E9

local function GetWorldIDByMapID(MapID)
  return math.floor(MapID / MAP_ID_WORLD_DIVISOR)
end

function s_CSM_WR_PointRangeEvent:Log(Format, ...)
  if not self.ParentSubModule or not self.ParentSubModule.bEnableDebug then
    return
  end
  _SP.Logger.LogFormat("[PointRangeEvent] " .. Format, ...)
end

function s_CSM_WR_PointRangeEvent:OnConstruct(WaitingList)
  self.PointRangeSnapshot = {
    MapID = 0,
    WorldID = 0,
    X = 0,
    Y = 0,
    Z = 0,
    Serial = 0
  }
  self.RegionTransitionSystem = self:GetSubModuleOtherSystem("RegionTransition")
  self:ResetEventState()
end

function s_CSM_WR_PointRangeEvent:OnActive(WaitingList)
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  if self:CanProcess() then
    self:EnsureEventSource()
  end
  self:Log("Active CanProcess=%s BudgetPerFrame=%s", tostring(self:CanProcess()), tostring(self.SubModuleConfig.PointRangeProcessCountPerFrame))
end

function s_CSM_WR_PointRangeEvent:OnClear(WaitingList)
  self:Log("Clear SnapshotSerial=%s BuildCursor=%s ScanWorldID=%s ScanCursor=%s", tostring(self.PointRangeSnapshot.Serial), tostring(self.BuildCursor), tostring(self.ScanWorldID), tostring(self.ScanCursor))
  self:ReleaseRuntimeHandles()
  self:ResetEventState()
  self:ResetSnapshot()
end

function s_CSM_WR_PointRangeEvent:OnUnInitialize()
  self:ReleaseRuntimeHandles()
  self:ResetEventState()
  self.PointRangeSnapshot = nil
  self.RegionTransitionSystem = nil
end

function s_CSM_WR_PointRangeEvent:ReleaseRuntimeHandles()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.GlobalEventModule and self.UnlockConditionChangeHandle then
    self.GlobalEventModule:UnregisterUnlockConditionChange(self.UnlockConditionChangeHandle)
  end
  self.UnlockConditionChangeHandle = nil
  self.GlobalEventModule = nil
end

function s_CSM_WR_PointRangeEvent:ResetEventState()
  self.EventList = {}
  self.BuildCursor = 1
  self.EventMapByWorldID = {}
  self.EventListByConditionID = {}
  self.ReachedConditionMap = {}
  self.IndexedEventCount = 0
  self.ScanWorldID = nil
  self.ScanCursor = 1
  self.bEventSourceReady = false
  self.bIndexReady = false
  self.bScanInProgress = false
end

function s_CSM_WR_PointRangeEvent:ResetSnapshot()
  if not self.PointRangeSnapshot then
    return
  end
  self.PointRangeSnapshot.MapID = 0
  self.PointRangeSnapshot.WorldID = 0
  self.PointRangeSnapshot.X = 0
  self.PointRangeSnapshot.Y = 0
  self.PointRangeSnapshot.Z = 0
  self.PointRangeSnapshot.Serial = 0
end

function s_CSM_WR_PointRangeEvent:CanProcess()
  local CurrentMapData = self.RegionTransitionSystem and self.RegionTransitionSystem.CurrentMapData
  return nil ~= CurrentMapData and 0 == CurrentMapData.bClientOnly
end

function s_CSM_WR_PointRangeEvent:EnsureEventSource()
  if self.bEventSourceReady then
    return true
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    return false
  end
  self.GlobalEventModule = GlobalEventModule
  self.BuildCursor = 1
  self.EventMapByWorldID = {}
  self.EventListByConditionID = {}
  self.ReachedConditionMap = {}
  self.ScanWorldID = nil
  self.ScanCursor = 1
  if not self.UnlockConditionChangeHandle then
    self.UnlockConditionChangeHandle = GlobalEventModule:RegisterUnlockConditionChange(self, self.OnUnlockConditionChanged)
  end
  self.EventList = GlobalEventModule:GetClientEventByType(POINT_RANGE_EVENT_SUB_TYPE)
  self.bIndexReady = 0 == #self.EventList
  self.bScanInProgress = false
  self.bEventSourceReady = true
  self:Log("EventSourceReady Total=%s", tostring(#self.EventList))
  return true
end

function s_CSM_WR_PointRangeEvent:OnUnlockConditionChanged(UnlockConditionID, bReached)
  if not bReached then
    return
  end
  self.ReachedConditionMap[UnlockConditionID] = true
  local EventList = self.EventListByConditionID[UnlockConditionID]
  local InvalidatedCount = #(EventList or {})
  for _, PointRangeEvent in ipairs(EventList or {}) do
    PointRangeEvent.bPending = false
  end
  self.EventListByConditionID[UnlockConditionID] = nil
  self:Log("UnlockConditionReached ConditionID=%s Invalidated=%s", tostring(UnlockConditionID), tostring(InvalidatedCount))
end

function s_CSM_WR_PointRangeEvent:AddEventToIndex(Event)
  local UnlockConditionID = Event.UnlockConditionID
  if not UnlockConditionID or self.ReachedConditionMap[UnlockConditionID] or self.GlobalEventModule:IsUnlockConditionReached(UnlockConditionID) then
    return
  end
  local Args = Event.Args
  local MapID = type(Args) == "table" and math.tointeger(tonumber(Args[1])) or nil
  local X = type(Args) == "table" and tonumber(Args[2]) or nil
  local Y = type(Args) == "table" and tonumber(Args[3]) or nil
  local Z = type(Args) == "table" and tonumber(Args[4]) or nil
  local Range = type(Args) == "table" and tonumber(Args[5]) or nil
  if not (MapID and X and Y and Z and Range) or Range < 0 then
    _SP.Logger.LogCfgError("P_GlobalEventFinish_Unlock", Event.ID, "Args", "s_CSM_WR_PointRangeEvent:AddEventToIndex invalid Args, expected numeric MapID,X,Y,Z,Range and Range >= 0")
    return
  end
  local WorldID = GetWorldIDByMapID(MapID)
  local EventList = self.EventMapByWorldID[WorldID]
  if not EventList then
    EventList = {}
    self.EventMapByWorldID[WorldID] = EventList
  end
  local PointRangeEvent = {
    EventID = Event.ID,
    UnlockConditionID = UnlockConditionID,
    bPending = true,
    MapID = MapID,
    X = X,
    Y = Y,
    Z = Z,
    RangeSquared = Range * Range,
    LastCheckedSnapshotSerial = 0
  }
  EventList[#EventList + 1] = PointRangeEvent
  self.IndexedEventCount = self.IndexedEventCount + 1
  local ConditionEventList = self.EventListByConditionID[UnlockConditionID]
  if not ConditionEventList then
    ConditionEventList = {}
    self.EventListByConditionID[UnlockConditionID] = ConditionEventList
  end
  ConditionEventList[#ConditionEventList + 1] = PointRangeEvent
end

function s_CSM_WR_PointRangeEvent:BuildIndex(ProcessBudget)
  local EventCount = #self.EventList
  local StartCursor = self.BuildCursor
  while ProcessBudget > 0 and EventCount >= self.BuildCursor do
    local Event = self.EventList[self.BuildCursor]
    self.BuildCursor = self.BuildCursor + 1
    ProcessBudget = ProcessBudget - 1
    if Event then
      self:AddEventToIndex(Event)
    end
  end
  local ProcessedCount = self.BuildCursor - StartCursor
  local RemainingCount = math.max(EventCount - self.BuildCursor + 1, 0)
  self:Log("BuildIndex Processed=%s Cursor=%s Total=%s Remaining=%s BudgetRemaining=%s Indexed=%s", tostring(ProcessedCount), tostring(self.BuildCursor), tostring(EventCount), tostring(RemainingCount), tostring(ProcessBudget), tostring(self.IndexedEventCount))
  if EventCount < self.BuildCursor then
    self.bIndexReady = true
    local WorldBucketCount = 0
    for _ in pairs(self.EventMapByWorldID) do
      WorldBucketCount = WorldBucketCount + 1
    end
    self:Log("IndexReady SourceTotal=%s Indexed=%s WorldBuckets=%s SnapshotSerial=%s", tostring(EventCount), tostring(self.IndexedEventCount), tostring(WorldBucketCount), tostring(self.PointRangeSnapshot.Serial))
    if self.PointRangeSnapshot.Serial > 0 then
      self:StartScan(self.PointRangeSnapshot.WorldID, false)
    end
  end
  return ProcessBudget
end

function s_CSM_WR_PointRangeEvent:StartScan(WorldID, bKeepCursor)
  local EventList = self.EventMapByWorldID[WorldID]
  self.ScanWorldID = WorldID
  if not bKeepCursor then
    self.ScanCursor = 1
  end
  if EventList and self.ScanCursor <= #EventList then
    self.bScanInProgress = true
  else
    self.ScanCursor = 1
    self.bScanInProgress = false
  end
end

function s_CSM_WR_PointRangeEvent:LogBacklog(NewMapID, NewSnapshotSerial)
  local NewWorldID = GetWorldIDByMapID(NewMapID)
  local Phase
  local MapID = self.PointRangeSnapshot.Serial > 0 and self.PointRangeSnapshot.MapID or NewMapID
  local WorldID = NewWorldID
  local Cursor = 1
  local Total = 0
  if not self.bIndexReady then
    Phase = "BuildIndex"
    Cursor = self.BuildCursor
    Total = #self.EventList
  elseif self.bScanInProgress then
    Phase = "RangeCheck"
    WorldID = self.ScanWorldID
    Cursor = self.ScanCursor
    Total = #(self.EventMapByWorldID[WorldID] or {})
  end
  if not Phase then
    return
  end
  local Remaining = math.max(Total - Cursor + 1, 0)
  _SP.Logger.LogWarn(string.format("s_CSM_WR_PointRangeEvent backlog, Phase=%s, MapID=%s, WorldID=%s, NewMapID=%s, NewWorldID=%s, Cursor=%s, Total=%s, Remaining=%s, SnapshotSerial=%s", tostring(Phase), tostring(MapID), tostring(WorldID), tostring(NewMapID), tostring(NewWorldID), tostring(Cursor), tostring(Total), tostring(Remaining), tostring(NewSnapshotSerial)))
end

function s_CSM_WR_PointRangeEvent:UpdatePositionSnapshot(SyncLocBody)
  local Snapshot = self.PointRangeSnapshot
  local NewMapID = SyncLocBody.map_id
  local NewWorldID = GetWorldIDByMapID(NewMapID)
  local NewSnapshotSerial = Snapshot.Serial + 1
  self:LogBacklog(NewMapID, NewSnapshotSerial)
  Snapshot.MapID = NewMapID
  Snapshot.WorldID = NewWorldID
  Snapshot.X = SyncLocBody.location.x
  Snapshot.Y = SyncLocBody.location.y
  Snapshot.Z = SyncLocBody.location.z
  Snapshot.Serial = NewSnapshotSerial
  if not self.bIndexReady then
    return
  end
  local bKeepCursor = self.bScanInProgress and self.ScanWorldID == NewWorldID
  self:StartScan(NewWorldID, bKeepCursor)
end

function s_CSM_WR_PointRangeEvent:ProcessEvents(ProcessBudget)
  local Snapshot = self.PointRangeSnapshot
  local EventList = self.EventMapByWorldID[self.ScanWorldID] or {}
  local StartCursor = self.ScanCursor
  local ReportedCount = 0
  local InvalidatedCount = 0
  while ProcessBudget > 0 and self.ScanCursor <= #EventList do
    local PointRangeEvent = EventList[self.ScanCursor]
    self.ScanCursor = self.ScanCursor + 1
    ProcessBudget = ProcessBudget - 1
    if PointRangeEvent.bPending and self.GlobalEventModule:IsUnlockConditionReached(PointRangeEvent.UnlockConditionID) then
      PointRangeEvent.bPending = false
      InvalidatedCount = InvalidatedCount + 1
    end
    if PointRangeEvent.bPending and PointRangeEvent.LastCheckedSnapshotSerial ~= Snapshot.Serial then
      PointRangeEvent.LastCheckedSnapshotSerial = Snapshot.Serial
      local DeltaX = Snapshot.X - PointRangeEvent.X
      local DeltaY = Snapshot.Y - PointRangeEvent.Y
      local DeltaZ = Snapshot.Z - PointRangeEvent.Z
      local DistanceSquared = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
      if DistanceSquared <= PointRangeEvent.RangeSquared then
        ReportedCount = ReportedCount + 1
        self:Log("Report EventID=%s SnapshotSerial=%s MapID=%s WorldID=%s EventMapID=%s DistanceSquared=%s RangeSquared=%s", tostring(PointRangeEvent.EventID), tostring(Snapshot.Serial), tostring(Snapshot.MapID), tostring(Snapshot.WorldID), tostring(PointRangeEvent.MapID), tostring(DistanceSquared), tostring(PointRangeEvent.RangeSquared))
        _SP.ReporterUtil:ReportEvent(POINT_RANGE_EVENT_SUB_TYPE, {
          tostring(PointRangeEvent.EventID)
        })
      end
    end
  end
  if self.ScanCursor > #EventList then
    self.ScanCursor = 1
    self.bScanInProgress = false
  end
end

function s_CSM_WR_PointRangeEvent:OnCoreTick(DeltaTime)
  if not self:CanProcess() then
    return
  end
  if not self:EnsureEventSource() then
    return
  end
  local ProcessBudget = math.floor(tonumber(self.SubModuleConfig.PointRangeProcessCountPerFrame) or 0)
  if ProcessBudget <= 0 then
    return
  end
  if not self.bIndexReady then
    ProcessBudget = self:BuildIndex(ProcessBudget)
  end
  if ProcessBudget > 0 and self.bScanInProgress then
    self:ProcessEvents(ProcessBudget)
  end
end

return s_CSM_WR_PointRangeEvent
