local s_WP_WPG_RogueSubLevelSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local string_format = string.format
local LogPrefixStr = "[RogueSubLevelSystem]"
local LoadingRoomPhase = {
  WaitingSourceUnloaded = "WaitingSourceUnloaded",
  WaitingTargetReady = "WaitingTargetReady",
  Ready = "Ready",
  Failed = "Failed"
}

local function IsValidID(ID)
  return type(ID) == "number" and ID > 0 and 0 == ID % 1
end

function s_WP_WPG_RogueSubLevelSystem:OnConstruct()
  self.EntryID = nil
  self.RoomLoadPolicy = nil
  self.SubLevelStreamingModule = nil
  self.SubLevelStateChangeBindID = nil
  self.InitialRoomWaitingHandle = nil
  self.EventToSubLevelID = {}
  self.RoomToSubLevelID = {}
  self.ManagedSubLevelIDs = {}
  self.ReadySubLevelIDs = {}
  self.CurrentRoomSubLevelID = nil
  self.CurrentTargetSubLevelIDs = {}
  self.bCurrentTargetSnapshotValid = false
  self.RoomTransitionRecord = nil
  self.GameplayRoomsReadyChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bGameplayRoomsReady = nil
  self:InitializeRoomLoadPolicy()
end

function s_WP_WPG_RogueSubLevelSystem:InitializeRoomLoadPolicy()
  local PolicyEnum = self.SubModuleConfig.ERogueRoomLoadPolicy
  self.RoomLoadPolicy = PolicyEnum.MultiRoom
  local PortalModule = self:GetOtherSubModule("PortalModule")
  if nil == PortalModule then
    _SP.Logger.LogError("[RogueSubLevelSystem][InitializeRoomLoadPolicy]PortalModule is nil, using MultiRoom.")
  elseif PortalModule:IsLoadingTransmitPolicy() then
    self.RoomLoadPolicy = PolicyEnum.SingleRoom
  end
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][InitializeRoomLoadPolicy]Policy:%s", tostring(self.RoomLoadPolicy))
end

function s_WP_WPG_RogueSubLevelSystem:IsMultiRoomPolicy()
  return self.RoomLoadPolicy == self.SubModuleConfig.ERogueRoomLoadPolicy.MultiRoom
end

function s_WP_WPG_RogueSubLevelSystem:IsSingleRoomPolicy()
  return self.RoomLoadPolicy == self.SubModuleConfig.ERogueRoomLoadPolicy.SingleRoom
end

function s_WP_WPG_RogueSubLevelSystem:OnInitializeNetworkData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self.SubLevelStreamingModule = self:GetOtherSubModule("SubLevelStreaming")
  if self.SubLevelStreamingModule == nil then
    _SP.Logger.LogError("[RogueSubLevelSystem][OnInitializeNetworkData]SubLevelStreaming module is nil.")
    return
  end
  local BindID = self.SubLevelStreamingModule:RegisterSubLevelStateChange(self, self.OnSubLevelStateChange)
  if type(BindID) ~= "number" or BindID <= 0 then
    _SP.Logger.LogError("[RogueSubLevelSystem][OnInitializeNetworkData]RegisterSubLevelStateChange failed.")
    return
  end
  self.SubLevelStateChangeBindID = BindID
  self.InitialRoomWaitingHandle = WaitingList:RegisterWaitingList("WaitForWantedPosterRogueInitialRoomReady")
end

function s_WP_WPG_RogueSubLevelSystem:OnUnInitialize()
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][OnUnInitialize]EntryID:%s CurrentSubLevelID:%s %s", tostring(self.EntryID), tostring(self.CurrentRoomSubLevelID), self:GetRecordLogString(self.RoomTransitionRecord))
  self:ClearPendingTransition()
  self.InitialRoomWaitingHandle = nil
  if nil ~= self.SubLevelStreamingModule and nil ~= self.SubLevelStateChangeBindID then
    self.SubLevelStreamingModule:UnregisterSubLevelStateChange(self.SubLevelStateChangeBindID)
  end
  self.SubLevelStateChangeBindID = nil
  self.EntryID = nil
  self.GameplayRoomsReadyChangedDelegate = nil
  self.bGameplayRoomsReady = nil
  self.CurrentRoomSubLevelID = nil
  self.RoomLoadPolicy = nil
  self.SubLevelStreamingModule = nil
  self.EventToSubLevelID = nil
  self.RoomToSubLevelID = nil
  self.ManagedSubLevelIDs = nil
  self.ReadySubLevelIDs = nil
  self.CurrentTargetSubLevelIDs = nil
  self.bCurrentTargetSnapshotValid = nil
end

function s_WP_WPG_RogueSubLevelSystem:OnSubLevelStateChange(IntentStateType, SubLevelID)
  local Record = self.RoomTransitionRecord
  if nil ~= Record and Record.UnloadSubLevelIDs[SubLevelID] then
    self:OnPendingRoomUnloadStateChange(IntentStateType, SubLevelID)
  end
  if nil == self.ManagedSubLevelIDs then
    return
  end
  if not self.ManagedSubLevelIDs[SubLevelID] then
    return
  end
  if IntentStateType == UE.ESPStreamingIntentStateType.Visible then
    self.ReadySubLevelIDs[SubLevelID] = true
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][OnSubLevelStateChange]SubLevel visible. EntryID:%s SubLevelID:%d", tostring(self.EntryID), SubLevelID)
  else
    self.ReadySubLevelIDs[SubLevelID] = nil
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][OnSubLevelStateChange]SubLevel not ready. EntryID:%s SubLevelID:%d IntentState:%s", tostring(self.EntryID), SubLevelID, tostring(IntentStateType))
  end
  self:TryFinishRoomWaiting()
  self:RefreshGameplayRoomsReady()
end

function s_WP_WPG_RogueSubLevelSystem:BeginGameplay(EntryID, CurrentStepInfo, NPCInfos)
  self.EntryID = EntryID
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][BeginGameplay]EntryID:%d", EntryID)
  if nil ~= CurrentStepInfo and 0 ~= CurrentStepInfo.Step and IsValidID(CurrentStepInfo.EventID) then
    self:SetInitialRoomEvent(CurrentStepInfo.EventID)
  end
  if nil ~= NPCInfos and #NPCInfos > 0 then
    self:UpdatePortalTargets(NPCInfos)
  else
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][BeginGameplay]No NPC data yet, waiting for OnUpdateWantedNPCData. EntryID:%d", EntryID)
  end
end

function s_WP_WPG_RogueSubLevelSystem:SetInitialRoomEvent(EventID)
  if self.CurrentRoomSubLevelID ~= nil then
    _SP.Logger.LogWithGFrameNumber("SetInitialRoomEvent already set. EntryID:%s EventID:%s SubLevelID:%d", tostring(self.EntryID), tostring(EventID), self.CurrentRoomSubLevelID)
    self:TryFinishRoomWaiting()
    return true
  end
  local SubLevelID = self:ResolveEventSubLevelID(EventID)
  if nil == SubLevelID then
    return false
  end
  self.CurrentRoomSubLevelID = SubLevelID
  if not self:RequestActiveSubLevel(SubLevelID, "InitialRoom") then
    if self.CurrentRoomSubLevelID == SubLevelID then
      self.CurrentRoomSubLevelID = nil
    end
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][SetInitialRoomEvent]Initial room requested. EntryID:%s EventID:%d SubLevelID:%d", tostring(self.EntryID), EventID, SubLevelID)
  self:TryFinishRoomWaiting()
  return true
end

function s_WP_WPG_RogueSubLevelSystem:UpdatePortalTargets(NPCInfos)
  local TargetSubLevelIDs, bSnapshotValid = self:BuildTargetSubLevelIDs(NPCInfos)
  if self:IsMultiRoomPolicy() then
    for SubLevelID in pairs(TargetSubLevelIDs) do
      if not self:RequestActiveSubLevel(SubLevelID, "PortalTarget") then
        bSnapshotValid = false
      end
    end
  end
  local TargetCount = 0
  for _ in pairs(TargetSubLevelIDs) do
    TargetCount = TargetCount + 1
  end
  local Record = self.RoomTransitionRecord
  if nil ~= Record then
    Record.TargetSubLevelIDs = TargetSubLevelIDs
    Record.bTargetSnapshotValid = bSnapshotValid
    Record.bTargetSnapshotReceived = true
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][UpdatePortalTargets]Pending snapshot received. EntryID:%s TargetCount:%d %s", tostring(self.EntryID), TargetCount, self:GetRecordLogString(Record))
    self:TryFinalizeRoomTransition()
  else
    self.CurrentTargetSubLevelIDs = TargetSubLevelIDs
    self.bCurrentTargetSnapshotValid = bSnapshotValid
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][UpdatePortalTargets]Current snapshot updated. EntryID:%s TargetCount:%d Valid:%s", tostring(self.EntryID), TargetCount, tostring(bSnapshotValid))
  end
  self:RefreshGameplayRoomsReady()
  return bSnapshotValid
end

function s_WP_WPG_RogueSubLevelSystem:AreGameplayRoomsReady()
  local Record = self.RoomTransitionRecord
  if nil ~= Record and not Record.bCommitted then
    return false
  end
  if self:IsMultiRoomPolicy() and (nil ~= Record or not self.bCurrentTargetSnapshotValid) then
    return false
  end
  if nil == self.CurrentRoomSubLevelID then
    return false
  end
  local RequiredSubLevelIDs = self:BuildRequiredRoomSubLevelIDs(self.CurrentRoomSubLevelID, self.CurrentTargetSubLevelIDs)
  for SubLevelID in pairs(RequiredSubLevelIDs) do
    if not self:IsSubLevelReady(SubLevelID) then
      return false
    end
  end
  return true
end

function s_WP_WPG_RogueSubLevelSystem:RegisterOnGameplayRoomsReadyChanged(LuaObject, Callback)
  if self.GameplayRoomsReadyChangedDelegate == nil then
    return nil
  end
  return self.GameplayRoomsReadyChangedDelegate:Register(LuaObject, Callback)
end

function s_WP_WPG_RogueSubLevelSystem:UnRegisterOnGameplayRoomsReadyChanged(BindID)
  if self.GameplayRoomsReadyChangedDelegate ~= nil then
    self.GameplayRoomsReadyChangedDelegate:UnRegister(BindID)
  end
end

function s_WP_WPG_RogueSubLevelSystem:RefreshGameplayRoomsReady()
  local bReady = self:AreGameplayRoomsReady()
  if bReady == self.bGameplayRoomsReady then
    return
  end
  self.bGameplayRoomsReady = bReady
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][RefreshGameplayRoomsReady]EntryID:%s Ready:%s CurrentSubLevelID:%s %s", tostring(self.EntryID), tostring(bReady), tostring(self.CurrentRoomSubLevelID), self:GetRecordLogString(self.RoomTransitionRecord))
  if self.GameplayRoomsReadyChangedDelegate ~= nil then
    self.GameplayRoomsReadyChangedDelegate:Broadcast()
  end
end

function s_WP_WPG_RogueSubLevelSystem:BeginRoomTransition(TargetEventID)
  local Record = self.RoomTransitionRecord
  if nil ~= Record then
    if Record.TargetEventID == TargetEventID then
      return true
    end
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginRoomTransition]Another transition is pending. EntryID:%s RequestedTargetEventID:%s %s", tostring(self.EntryID), tostring(TargetEventID), self:GetRecordLogString(Record)))
    return false
  end
  local TargetSubLevelID = self:ResolveEventSubLevelID(TargetEventID)
  if nil == TargetSubLevelID then
    return false
  end
  if nil == self.CurrentRoomSubLevelID then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginRoomTransition]Current room is not established. EntryID:%s EventID:%s", tostring(self.EntryID), tostring(TargetEventID)))
    return false
  end
  Record = {
    TargetEventID = TargetEventID,
    SourceSubLevelID = self.CurrentRoomSubLevelID,
    TargetSubLevelID = TargetSubLevelID,
    UnloadSubLevelIDs = {},
    TargetSubLevelIDs = {},
    bTargetSnapshotReceived = false,
    bTargetSnapshotValid = false,
    bCommitted = false
  }
  self.RoomTransitionRecord = Record
  if self:IsMultiRoomPolicy() and TargetSubLevelID ~= Record.SourceSubLevelID and not self:RequestActiveSubLevel(TargetSubLevelID, "SelectedRoom") then
    self:ClearPendingTransition()
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][BeginRoomTransition]EntryID:%s Policy:%s %s", tostring(self.EntryID), tostring(self.RoomLoadPolicy), self:GetRecordLogString(Record))
  return true
end

function s_WP_WPG_RogueSubLevelSystem:BeginLoadingRoomTransition(Handle, TargetEventID, PortalInstanceID)
  local Record = self.RoomTransitionRecord
  if type(Handle) ~= "table" or type(Handle.OnWaitingOver) ~= "function" then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginLoadingRoomTransition]Invalid handle. EntryID:%s RequestedTargetEventID:%s RequestedPortalInstanceID:%s %s", tostring(self.EntryID), tostring(TargetEventID), tostring(PortalInstanceID), self:GetRecordLogString(Record)))
    return false
  end
  if self:IsMultiRoomPolicy() then
    if Handle.ToAch then
      Handle:OnWaitingOver()
    end
    return true
  end
  if not self:IsSingleRoomPolicy() then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginLoadingRoomTransition]Room policy is not set. EntryID:%s RequestedTargetEventID:%s RequestedPortalInstanceID:%s %s", tostring(self.EntryID), tostring(TargetEventID), tostring(PortalInstanceID), self:GetRecordLogString(Record)))
    return false
  end
  if nil == Record then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginLoadingRoomTransition]Room transition is not established. EntryID:%s RequestedTargetEventID:%s RequestedPortalInstanceID:%s %s", tostring(self.EntryID), tostring(TargetEventID), tostring(PortalInstanceID), self:GetRecordLogString(Record)))
    return false
  end
  if nil ~= Record.LoadingPhase then
    if Record.LoadingWaitingHandle == Handle and Record.PortalInstanceID == PortalInstanceID and Record.TargetEventID == TargetEventID then
      _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][BeginLoadingRoomTransition]Duplicate. EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record))
      return Record.LoadingPhase ~= LoadingRoomPhase.Failed
    end
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginLoadingRoomTransition]Another loading wait is registered. EntryID:%s RequestedTargetEventID:%s RequestedPortalInstanceID:%s %s", tostring(self.EntryID), tostring(TargetEventID), tostring(PortalInstanceID), self:GetRecordLogString(Record)))
    return false
  end
  if not Handle.ToAch then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginLoadingRoomTransition]Handle is already complete. EntryID:%s RequestedTargetEventID:%s RequestedPortalInstanceID:%s %s", tostring(self.EntryID), tostring(TargetEventID), tostring(PortalInstanceID), self:GetRecordLogString(Record)))
    return false
  end
  Record.LoadingWaitingHandle = Handle
  Record.PortalInstanceID = PortalInstanceID
  Record.LoadingPhase = LoadingRoomPhase.Failed
  local Source = Record.SourceSubLevelID
  local Target = Record.TargetSubLevelID
  if not (Record.TargetEventID == TargetEventID and not Record.bCommitted and IsValidID(TargetEventID) and IsValidID(PortalInstanceID) and IsValidID(Source) and IsValidID(Target)) or self.CurrentRoomSubLevelID ~= Source then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginLoadingRoomTransition]Invalid transition. EntryID:%s RequestedTargetEventID:%s RequestedPortalInstanceID:%s CurrentSubLevelID:%s %s", tostring(self.EntryID), tostring(TargetEventID), tostring(PortalInstanceID), tostring(self.CurrentRoomSubLevelID), self:GetRecordLogString(Record)))
    return false
  end
  if not self.ManagedSubLevelIDs[Source] then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][BeginLoadingRoomTransition]Source room is not managed. EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record)))
    return false
  end
  if Source == Target then
    Record.LoadingPhase = LoadingRoomPhase.WaitingTargetReady
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][BeginLoadingRoomTransition]Reuse same room. EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record))
    self:TryFinishRoomWaiting()
    return true
  end
  Record.LoadingPhase = LoadingRoomPhase.WaitingSourceUnloaded
  Record.UnloadSubLevelIDs[Source] = true
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][BeginLoadingRoomTransition]EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record))
  if not self:RequestUnLoadSubLevel(Source, "LoadingRoomTransition") then
    Record.LoadingPhase = LoadingRoomPhase.Failed
    Record.UnloadSubLevelIDs[Source] = nil
    return false
  end
  return true
end

function s_WP_WPG_RogueSubLevelSystem:OnPendingRoomUnloadStateChange(IntentStateType, SubLevelID)
  local Record = self.RoomTransitionRecord
  if nil == Record or nil == Record.LoadingWaitingHandle or Record.LoadingPhase ~= LoadingRoomPhase.WaitingSourceUnloaded or Record.SourceSubLevelID ~= SubLevelID or not Record.UnloadSubLevelIDs[SubLevelID] then
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][OnPendingRoomUnloadStateChange]Ignored. EntryID:%s SubLevelID:%s IntentState:%s %s", tostring(self.EntryID), tostring(SubLevelID), tostring(IntentStateType), self:GetRecordLogString(Record))
    return
  end
  if IntentStateType ~= UE.ESPStreamingIntentStateType.Unloaded then
    return
  end
  Record.UnloadSubLevelIDs[SubLevelID] = nil
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][OnPendingRoomUnloadStateChange]Source unloaded. EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record))
  self:ActivatePendingRoom()
end

function s_WP_WPG_RogueSubLevelSystem:ActivatePendingRoom()
  local Record = self.RoomTransitionRecord
  if nil == Record or nil == Record.LoadingWaitingHandle or Record.LoadingPhase ~= LoadingRoomPhase.WaitingSourceUnloaded or nil ~= next(Record.UnloadSubLevelIDs) then
    return
  end
  local Target = Record.TargetSubLevelID
  Record.LoadingPhase = LoadingRoomPhase.WaitingTargetReady
  if not self:RequestActiveSubLevel(Target, "LoadingRoomTransition") then
    Record.LoadingPhase = LoadingRoomPhase.Failed
    return
  end
  self:TryFinishRoomWaiting()
end

function s_WP_WPG_RogueSubLevelSystem:CommitRoomTransition(TargetEventID)
  local Record = self.RoomTransitionRecord
  if nil == Record or Record.TargetEventID ~= TargetEventID then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][CommitRoomTransition]Target event mismatch. EntryID:%s RequestedTargetEventID:%s %s", tostring(self.EntryID), tostring(TargetEventID), self:GetRecordLogString(Record)))
    return false
  end
  if self:IsSingleRoomPolicy() and (Record.LoadingPhase ~= LoadingRoomPhase.Ready or not self:IsSubLevelReady(Record.TargetSubLevelID)) then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][CommitRoomTransition]Room preparation is not complete. EntryID:%s RequestedTargetEventID:%s %s", tostring(self.EntryID), tostring(TargetEventID), self:GetRecordLogString(Record)))
    return false
  end
  self.CurrentRoomSubLevelID = Record.TargetSubLevelID
  Record.bCommitted = true
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][CommitRoomTransition]EntryID:%s CurrentSubLevelID:%s %s", tostring(self.EntryID), tostring(self.CurrentRoomSubLevelID), self:GetRecordLogString(Record))
  self:TryFinalizeRoomTransition()
  return true
end

function s_WP_WPG_RogueSubLevelSystem:ResolveEventSubLevelID(EventID)
  if not IsValidID(EventID) then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][ResolveEventSubLevelID]Invalid EventID. EntryID:%s EventID:%s RoomID:nil SubLevelID:nil", tostring(self.EntryID), tostring(EventID)))
    return nil
  end
  local CachedSubLevelID = self.EventToSubLevelID[EventID]
  if nil ~= CachedSubLevelID then
    return CachedSubLevelID
  end
  local EventRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable, EventID)
  local RoomID = EventRow and EventRow.RoomId or nil
  if not IsValidID(RoomID) then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][ResolveEventSubLevelID]Invalid event room mapping. EntryID:%s EventID:%d RoomID:%s SubLevelID:nil", tostring(self.EntryID), EventID, tostring(RoomID)))
    return nil
  end
  local SubLevelID = self.RoomToSubLevelID[RoomID]
  if nil == SubLevelID then
    local RoomRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPRoomSubLevel, RoomID)
    SubLevelID = RoomRow and RoomRow.SubLevel or nil
  end
  if not IsValidID(SubLevelID) then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][ResolveEventSubLevelID]Invalid room sublevel mapping. EntryID:%s EventID:%d RoomID:%d SubLevelID:%s", tostring(self.EntryID), EventID, RoomID, tostring(SubLevelID)))
    return nil
  end
  self.RoomToSubLevelID[RoomID] = SubLevelID
  self.EventToSubLevelID[EventID] = SubLevelID
  return SubLevelID
end

function s_WP_WPG_RogueSubLevelSystem:BuildTargetSubLevelIDs(NPCInfos)
  local TargetSubLevelIDs = {}
  local bAllResolved = true
  local WantedNPCType = _SP.DataManager.DataEnumTypeConfig.WantedNPCType
  local WantedPosterNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterNPC)
  for i = 1, #NPCInfos do
    local NPCInfo = NPCInfos[i]
    local NPCRow = NPCInfo and WantedPosterNPCTable[NPCInfo.id] or nil
    if nil ~= NPCRow and NPCRow.NPCType == WantedNPCType.Transmit and IsValidID(NPCInfo.event_to) then
      local SubLevelID = self:ResolveEventSubLevelID(NPCInfo.event_to)
      if nil == SubLevelID then
        bAllResolved = false
      else
        TargetSubLevelIDs[SubLevelID] = true
      end
    end
  end
  return TargetSubLevelIDs, bAllResolved
end

function s_WP_WPG_RogueSubLevelSystem:BuildRequiredRoomSubLevelIDs(RoomSubLevelID, TargetSubLevelIDs)
  local RequiredSubLevelIDs = {}
  if nil ~= RoomSubLevelID then
    RequiredSubLevelIDs[RoomSubLevelID] = true
  end
  if self:IsMultiRoomPolicy() then
    for SubLevelID in pairs(TargetSubLevelIDs) do
      RequiredSubLevelIDs[SubLevelID] = true
    end
  end
  return RequiredSubLevelIDs
end

function s_WP_WPG_RogueSubLevelSystem:RequestActiveSubLevel(SubLevelID, Reason)
  if self.ManagedSubLevelIDs == nil then
    return false
  end
  if self.ManagedSubLevelIDs[SubLevelID] then
    return true
  end
  if nil == self.SubLevelStreamingModule then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][RequestActiveSubLevel]SubLevelStreaming module is nil. EntryID:%s SubLevelID:%d Reason:%s", tostring(self.EntryID), SubLevelID, Reason))
    return false
  end
  local ManagedSubLevelIDs = self.ManagedSubLevelIDs
  local ReadySubLevelIDs = self.ReadySubLevelIDs
  local StreamingModule = self.SubLevelStreamingModule
  ManagedSubLevelIDs[SubLevelID] = true
  ReadySubLevelIDs[SubLevelID] = nil
  local bRequested = StreamingModule:RequestActiveSubLevel(SubLevelID)
  if not bRequested then
    ManagedSubLevelIDs[SubLevelID] = nil
    ReadySubLevelIDs[SubLevelID] = nil
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][RequestActiveSubLevel]Request failed. EntryID:%s SubLevelID:%d Reason:%s", tostring(self.EntryID), SubLevelID, Reason))
    return false
  end
  if StreamingModule:CheckSubLevelReady(SubLevelID) then
    ReadySubLevelIDs[SubLevelID] = true
  end
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][RequestActiveSubLevel]EntryID:%s SubLevelID:%d Reason:%s Ready:%s", tostring(self.EntryID), SubLevelID, Reason, tostring(true == ReadySubLevelIDs[SubLevelID]))
  return true
end

function s_WP_WPG_RogueSubLevelSystem:RequestUnLoadSubLevel(SubLevelID, Reason)
  if self.ManagedSubLevelIDs == nil then
    return false
  end
  if not self.ManagedSubLevelIDs[SubLevelID] then
    return true
  end
  if nil == self.SubLevelStreamingModule then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][RequestUnLoadSubLevel]SubLevelStreaming module is nil. EntryID:%s SubLevelID:%d Reason:%s", tostring(self.EntryID), SubLevelID, Reason))
    return false
  end
  local ManagedSubLevelIDs = self.ManagedSubLevelIDs
  local ReadySubLevelIDs = self.ReadySubLevelIDs
  local bWasReady = ReadySubLevelIDs[SubLevelID]
  ManagedSubLevelIDs[SubLevelID] = nil
  ReadySubLevelIDs[SubLevelID] = nil
  local bRequested = self.SubLevelStreamingModule:RequestUnLoadSubLevel(SubLevelID)
  if not bRequested then
    ManagedSubLevelIDs[SubLevelID] = true
    ReadySubLevelIDs[SubLevelID] = bWasReady
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][RequestUnLoadSubLevel]Request failed. EntryID:%s SubLevelID:%d Reason:%s", tostring(self.EntryID), SubLevelID, Reason))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][RequestUnLoadSubLevel]EntryID:%s SubLevelID:%d Reason:%s", tostring(self.EntryID), SubLevelID, Reason)
  return true
end

function s_WP_WPG_RogueSubLevelSystem:IsSubLevelReady(SubLevelID)
  return self.ManagedSubLevelIDs ~= nil and self.ManagedSubLevelIDs[SubLevelID] == true and nil ~= self.SubLevelStreamingModule and self.SubLevelStreamingModule:CheckSubLevelReady(SubLevelID)
end

function s_WP_WPG_RogueSubLevelSystem:TryFinishRoomWaiting()
  if self.InitialRoomWaitingHandle ~= nil then
    local Handle = self.InitialRoomWaitingHandle
    local RoomID = self.CurrentRoomSubLevelID
    if nil == RoomID or not self:IsSubLevelReady(RoomID) then
      return
    end
    if self.InitialRoomWaitingHandle ~= Handle then
      return
    end
    self.InitialRoomWaitingHandle = nil
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][TryFinishRoomWaiting]Initial room ready. EntryID:%s SubLevelID:%d", tostring(self.EntryID), RoomID)
    Handle:OnWaitingOver()
    return
  end
  local Record = self.RoomTransitionRecord
  if nil == Record or nil == Record.LoadingWaitingHandle or Record.LoadingPhase ~= LoadingRoomPhase.WaitingTargetReady then
    return
  end
  local Handle = Record.LoadingWaitingHandle
  local RoomID = Record.TargetSubLevelID
  if nil == RoomID or not self:IsSubLevelReady(RoomID) then
    return
  end
  if Record.LoadingWaitingHandle ~= Handle or Record.TargetSubLevelID ~= RoomID or Record.LoadingPhase ~= LoadingRoomPhase.WaitingTargetReady then
    return
  end
  Record.LoadingPhase = LoadingRoomPhase.Ready
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][TryFinishRoomWaiting]Loading room ready. EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record))
  Handle:OnWaitingOver()
end

function s_WP_WPG_RogueSubLevelSystem:TryFinalizeRoomTransition()
  local Record = self.RoomTransitionRecord
  if nil == Record then
    return
  end
  if not (Record.bCommitted and Record.bTargetSnapshotReceived) or not Record.bTargetSnapshotValid then
    _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][TryFinalizeRoomTransition]Waiting. EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record))
    return
  end
  if self:IsSingleRoomPolicy() and (Record.LoadingPhase ~= LoadingRoomPhase.Ready or not self:IsSubLevelReady(self.CurrentRoomSubLevelID)) then
    _SP.Logger.LogError(string_format("[RogueSubLevelSystem][TryFinalizeRoomTransition]Single room is not ready. EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record)))
    return
  end
  local NewRequiredSubLevelIDs = self:BuildRequiredRoomSubLevelIDs(self.CurrentRoomSubLevelID, Record.TargetSubLevelIDs)
  for SubLevelID in pairs(NewRequiredSubLevelIDs) do
    local bRequested = true
    if not self.ManagedSubLevelIDs[SubLevelID] then
      bRequested = self:RequestActiveSubLevel(SubLevelID, "FinalizeTransition")
    end
    if not bRequested then
      _SP.Logger.LogWarn(string_format("[RogueSubLevelSystem][TryFinalizeRoomTransition]Aborted, RequestActiveSubLevel failed. EntryID:%s SubLevelID:%d %s", tostring(self.EntryID), SubLevelID, self:GetRecordLogString(Record)))
      Record.bTargetSnapshotValid = false
      return
    end
  end
  local OldManagedSubLevelIDs = {}
  for SubLevelID in pairs(self.ManagedSubLevelIDs) do
    OldManagedSubLevelIDs[#OldManagedSubLevelIDs + 1] = SubLevelID
  end
  for _, SubLevelID in ipairs(OldManagedSubLevelIDs) do
    if not NewRequiredSubLevelIDs[SubLevelID] and not self:RequestUnLoadSubLevel(SubLevelID, "FinalizeTransition") then
      return
    end
  end
  self.CurrentTargetSubLevelIDs = Record.TargetSubLevelIDs
  self.bCurrentTargetSnapshotValid = true
  _SP.Logger.LogWithGFrameNumber("[RogueSubLevelSystem][TryFinalizeRoomTransition]EntryID:%s %s", tostring(self.EntryID), self:GetRecordLogString(Record))
  self:ClearPendingTransition()
  self:RefreshGameplayRoomsReady()
end

function s_WP_WPG_RogueSubLevelSystem:ClearPendingTransition()
  self.RoomTransitionRecord = nil
end

function s_WP_WPG_RogueSubLevelSystem:GetRecordLogString(Record)
  if nil == Record then
    return "Record:nil"
  end
  return string_format("TargetEventID:%s SourceSubLevelID:%s TargetSubLevelID:%s PortalInstanceID:%s LoadingPhase:%s bCommitted:%s bTargetSnapshotReceived:%s bTargetSnapshotValid:%s", tostring(Record.TargetEventID), tostring(Record.SourceSubLevelID), tostring(Record.TargetSubLevelID), tostring(Record.PortalInstanceID), tostring(Record.LoadingPhase), tostring(Record.bCommitted), tostring(Record.bTargetSnapshotReceived), tostring(Record.bTargetSnapshotValid))
end

return s_WP_WPG_RogueSubLevelSystem
