local lt_WP_WPG_RogueTransmitManager = {}
local string_format = string.format
local TransmitDoorUnlockStr = "Unlock"
local PortalOwnerModuleName = "WantedPoster"
local LogPrefixStr = "[RogueTransmitManager]"

local function IsValidBindID(BindID)
  return type(BindID) == "number" and BindID >= 0
end

local function ToUEVector(Value)
  if nil == Value then
    return nil
  end
  if nil ~= Value.X then
    return Value
  end
  return _SP.TypeConversion.toUEVector(Value)
end

local function ToUERotator(Value)
  if nil == Value then
    return nil
  end
  if nil ~= Value.Pitch then
    return Value
  end
  return _SP.TypeConversion.toUERotator(Value)
end

local function GetVectorComponents(Value)
  if nil == Value then
    return nil, nil, nil
  end
  if nil ~= Value.X then
    return Value.X, Value.Y, Value.Z
  end
  return Value.x, Value.y, Value.z
end

local function AddVectorOffset(Position, Offset)
  if nil == Position or nil == Offset then
    return Position
  end
  local PositionX, PositionY, PositionZ = GetVectorComponents(Position)
  local OffsetX, OffsetY, OffsetZ = GetVectorComponents(Offset)
  if type(PositionX) ~= "number" or type(PositionY) ~= "number" or type(PositionZ) ~= "number" or type(OffsetX) ~= "number" or type(OffsetY) ~= "number" or type(OffsetZ) ~= "number" then
    return Position
  end
  return _SP.BaseType.FVector:new(PositionX + OffsetX, PositionY + OffsetY, PositionZ + OffsetZ)
end

local function IsValidExtent(Value)
  local X, Y, Z = GetVectorComponents(Value)
  return type(X) == "number" and X > 0 and type(Y) == "number" and Y > 0 and type(Z) == "number" and Z > 0
end

function lt_WP_WPG_RogueTransmitManager:OnConstruct(Gameplay)
  self.Gameplay = Gameplay
  self.bPortalFeatureEnabled = false
  self.bWaitingLeaveBattleFinish = false
  self.PortalModule = nil
  self.PortalStateBindID = nil
  self.LoadingTransmitStartBindID = nil
  self.GameplayRoomsReadyBindID = nil
  self.StepRoleBattleStartBindID = nil
  self.StepRoleBattleLeaveBindID = nil
  self.SelectedNPCID = nil
  self.WantedNPCType = _SP.DataManager.DataEnumTypeConfig.WantedNPCType
  self.WantedPosterNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterNPC)
  self.RoomToPointData = {}
  self.RecordsByNPCID = {}
  self.PortalInstanceIDToNPCID = {}
  self.NPCInstanceIDToNPCID = {}
  self.PendingRegisterNPCInstanceIDs = {}
end

function lt_WP_WPG_RogueTransmitManager:GetEnableDebug()
end

function lt_WP_WPG_RogueTransmitManager:Initialize(bPortalFeatureEnabled)
  self.bPortalFeatureEnabled = true == bPortalFeatureEnabled
  if self.bPortalFeatureEnabled then
    self.PortalModule = self.Gameplay:GetOtherSubModule("PortalModule")
  end
  local GameplayModule = self.Gameplay.ParentSubModule
  if nil ~= GameplayModule then
    self.StepRoleBattleStartBindID = GameplayModule:RegisterStepRoleBattleStartEvent(self, self.OnStepRoleBattleStart)
    self.StepRoleBattleLeaveBindID = GameplayModule:RegisterStepRoleBattleLeaveEvent(self, self.OnStepRoleBattleLeave)
  end
  local WPRoomTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPRoomTable)
  for _, RoomData in pairs(WPRoomTable) do
    local RoomID = RoomData.RoomId
    local PointMap = self.RoomToPointData[RoomID]
    if nil == PointMap then
      PointMap = {}
      self.RoomToPointData[RoomID] = PointMap
    end
    PointMap[RoomData.Index] = {
      Pos = RoomData.BirthPos,
      PosOffset = RoomData.BirthPosOffset,
      Rot = RoomData.BirthRotation,
      Type = RoomData.Type,
      TemplateID = RoomData.TemplateID,
      DoorTriggerExtent = RoomData.DoorTriggerExtent,
      RoomID = RoomID,
      PointIndex = RoomData.Index
    }
  end
end

function lt_WP_WPG_RogueTransmitManager:Active()
  if not self.bPortalFeatureEnabled then
    return
  end
  if self.PortalModule == nil then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]PortalModule is nil.", self.Gameplay:GetLogPrefix()))
    return
  end
  if nil == self.PortalStateBindID then
    local BindID = self.PortalModule:RegisterOnPortalStateChanged(self, self.OnPortalStateChanged)
    if not IsValidBindID(BindID) then
      _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]RegisterOnPortalStateChanged failed.", self.Gameplay:GetLogPrefix()))
      return
    end
    self.PortalStateBindID = BindID
  else
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]self.PortalStateBindID is not reset!", self.Gameplay:GetLogPrefix()))
  end
  if nil == self.LoadingTransmitStartBindID then
    local BindID = self.PortalModule:RegisterOnLoadingTransmitStart(self, self.OnLoadingTransmitStart)
    if not IsValidBindID(BindID) then
      _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]RegisterOnLoadingTransmitStart failed.", self.Gameplay:GetLogPrefix()))
      return
    end
    self.LoadingTransmitStartBindID = BindID
  else
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]self.LoadingTransmitStartBindID is not reset!", self.Gameplay:GetLogPrefix()))
  end
  local GameplayModule = self.Gameplay and self.Gameplay.ParentSubModule or nil
  if nil == GameplayModule then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]GameplayModule is nil.", self.Gameplay:GetLogPrefix()))
    return
  end
  if nil == self.GameplayRoomsReadyBindID then
    local BindID = GameplayModule:RegisterGameplayRoomsReadyChangedEvent(self, self.OnGameplayRoomsReadyChanged)
    if not IsValidBindID(BindID) then
      _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]RegisterGameplayRoomsReadyChangedEvent failed.", self.Gameplay:GetLogPrefix()))
      return
    end
    self.GameplayRoomsReadyBindID = BindID
  else
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][Active]self.GameplayRoomsReadyBindID is not reset!", self.Gameplay:GetLogPrefix()))
  end
end

function lt_WP_WPG_RogueTransmitManager:CreateTransmit(NPCData)
  local NPCID = NPCData and NPCData.NPCTableID or nil
  if nil == NPCID or not self:IsTransmitDoor(NPCID) then
    return
  end
  local CurrentNPCArray = self.Gameplay:GetCurrentNPCInfos()
  if nil == CurrentNPCArray then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreateTransmit]CurrentNPCInfos is nil. NPCID:%d", self.Gameplay:GetLogPrefix(), NPCID))
    return
  end
  local NPCInfo
  for i = 1, #CurrentNPCArray do
    if CurrentNPCArray[i].id == NPCID then
      NPCInfo = CurrentNPCArray[i]
      break
    end
  end
  if nil == NPCInfo then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreateTransmit]NPC is not in CurrentNPCInfos. NPCID:%d", self.Gameplay:GetLogPrefix(), NPCID))
    return
  end
  local CurrentStepInfo = self.Gameplay:GetCurrentStepInfo()
  local EventID = CurrentStepInfo and CurrentStepInfo.EventID or -1
  self:CreateTransmitPortal(NPCInfo, CurrentNPCArray, EventID, NPCData)
end

function lt_WP_WPG_RogueTransmitManager:DestroyTransmit(NPCID)
  local Record = self.RecordsByNPCID[NPCID]
  if nil == Record then
    return
  end
  self:UnregisterNPCState(Record)
  self:CleanupPortal(Record)
  self.RecordsByNPCID[NPCID] = nil
end

function lt_WP_WPG_RogueTransmitManager:OnCoreTick(DeltaTime)
  if next(self.PendingRegisterNPCInstanceIDs) == nil then
    return
  end
  local FunctionalNPCModule = self.Gameplay:GetOtherSubModule("FunctionalNPCModule")
  if nil == FunctionalNPCModule then
    return
  end
  for NPCInstanceID in pairs(self.PendingRegisterNPCInstanceIDs) do
    self.PendingRegisterNPCInstanceIDs[NPCInstanceID] = nil
    local NPCID = self.NPCInstanceIDToNPCID[NPCInstanceID]
    local Record = NPCID and self.RecordsByNPCID[NPCID] or nil
    if nil ~= Record and nil == Record.NPCStateBindID then
      local BindID = FunctionalNPCModule:RegisterFunctionalNPCInnerStateChange(NPCInstanceID, self, self.OnNPCStateChange, NPCInstanceID)
      if IsValidBindID(BindID) then
        Record.NPCStateBindID = BindID
      else
        _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnCoreTick]RegisterFunctionalNPCInnerStateChange failed. RequestedNPCInstanceID:%d %s", self.Gameplay:GetLogPrefix(), NPCInstanceID, self:GetRecordLogString(Record)))
      end
      self:UpdateSingleNPCState(Record)
    end
  end
end

function lt_WP_WPG_RogueTransmitManager:UnInitialize()
  local GameplayModule = self.Gameplay and self.Gameplay.ParentSubModule
  if nil ~= GameplayModule then
    if nil ~= self.StepRoleBattleStartBindID then
      GameplayModule:UnRegisterStepRoleBattleStartEvent(self.StepRoleBattleStartBindID)
      self.StepRoleBattleStartBindID = nil
    end
    if nil ~= self.StepRoleBattleLeaveBindID then
      GameplayModule:UnRegisterStepRoleBattleLeaveEvent(self.StepRoleBattleLeaveBindID)
      self.StepRoleBattleLeaveBindID = nil
    end
  end
  if self.PortalModule and nil ~= self.PortalStateBindID then
    self.PortalModule:UnRegisterOnPortalStateChanged(self.PortalStateBindID)
    self.PortalStateBindID = nil
  end
  if self.PortalModule and nil ~= self.LoadingTransmitStartBindID then
    self.PortalModule:UnRegisterOnLoadingTransmitStart(self.LoadingTransmitStartBindID)
    self.LoadingTransmitStartBindID = nil
  end
  if nil ~= GameplayModule and nil ~= self.GameplayRoomsReadyBindID then
    GameplayModule:UnRegisterGameplayRoomsReadyChangedEvent(self.GameplayRoomsReadyBindID)
    self.GameplayRoomsReadyBindID = nil
  end
  self.SelectedNPCID = nil
  for NPCID in pairs(self.RecordsByNPCID) do
    self:DestroyTransmit(NPCID)
  end
  self.PendingRegisterNPCInstanceIDs = nil
  self.NPCInstanceIDToNPCID = nil
  self.PortalInstanceIDToNPCID = nil
  self.RecordsByNPCID = nil
  self.RoomToPointData = nil
  self.WantedPosterNPCTable = nil
  self.WantedNPCType = nil
  self.bPortalFeatureEnabled = nil
  self.PortalModule = nil
  self.Gameplay = nil
end

function lt_WP_WPG_RogueTransmitManager:OnNPCSpawnFinish(NPCID, NPCInstanceID, InteractingObjectInstanceID)
  local Record = self.RecordsByNPCID[NPCID]
  if nil == Record then
    return
  end
  if nil ~= Record.NPCInstanceID and Record.NPCInstanceID ~= NPCInstanceID then
    self.NPCInstanceIDToNPCID[Record.NPCInstanceID] = nil
  end
  Record.NPCInstanceID = NPCInstanceID
  Record.InteractingObjectInstanceID = InteractingObjectInstanceID
  self.NPCInstanceIDToNPCID[NPCInstanceID] = NPCID
  self.PendingRegisterNPCInstanceIDs[NPCInstanceID] = true
  self:SetNPCIconVisible(NPCInstanceID, false)
end

function lt_WP_WPG_RogueTransmitManager:UpdateNPCState()
  for _, Record in pairs(self.RecordsByNPCID) do
    if self.bPortalFeatureEnabled then
      self:SetPortalEnabled(Record, self:ShouldEnablePortal(Record))
    end
    self:UpdateSingleNPCState(Record)
  end
end

function lt_WP_WPG_RogueTransmitManager:OnStepRoleBattleStart()
  self.bWaitingLeaveBattleFinish = true
  self:UpdateNPCState()
end

function lt_WP_WPG_RogueTransmitManager:OnStepRoleBattleLeave()
  self.bWaitingLeaveBattleFinish = false
  self:UpdateNPCState()
end

function lt_WP_WPG_RogueTransmitManager:CanDestroyTransmit()
  if not self.bPortalFeatureEnabled then
    return true
  end
  return self.SelectedNPCID == nil
end

function lt_WP_WPG_RogueTransmitManager:IsPortalFeatureEnabled()
  return self.bPortalFeatureEnabled == true
end

function lt_WP_WPG_RogueTransmitManager:OnRespondTransmitSuccess(NPCID)
  if not self.bPortalFeatureEnabled then
    return false
  end
  if self.SelectedNPCID ~= NPCID then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnRespondTransmitSuccess]Response does not match selected Portal. NPCID:%d SelectedNPCID:%s", self.Gameplay:GetLogPrefix(), NPCID, tostring(self.SelectedNPCID)))
    return false
  end
  local Record = self.RecordsByNPCID[NPCID]
  if not (nil ~= Record and Record.bPortalCreated) or nil == Record.PortalInstanceID or nil == Record.TeleportWaitingHandle or Record.bConsumed then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnRespondTransmitSuccess]Portal is not ready. RequestedNPCID:%d %s", self.Gameplay:GetLogPrefix(), NPCID, self:GetRecordLogString(Record)))
    return false
  end
  self:CompleteWaitingHandle(Record)
  return true
end

function lt_WP_WPG_RogueTransmitManager:GetEventRebornTransform(EventID)
  local EventData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable, EventID)
  local RoomID = EventData and EventData.RoomId or -1
  if RoomID <= 0 then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetEventRebornTransform]EventID:%d has no valid RoomID.", self.Gameplay:GetLogPrefix(), EventID))
    return nil
  end
  local PointMap = self.RoomToPointData[RoomID]
  local PointData = PointMap and PointMap[1] or nil
  if nil == PointData or nil == PointData.Pos or nil == PointData.Rot then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetEventRebornTransform]RoomID:%d has no valid Index 1 point.", self.Gameplay:GetLogPrefix(), RoomID))
    return nil
  end
  return _SP.TypeConversion.NewTransform(PointData.Pos, PointData.Rot)
end

function lt_WP_WPG_RogueTransmitManager:GetTransmitTransform(NPCID)
  local CurrentNPCArray = self.Gameplay:GetCurrentNPCInfos()
  if nil == CurrentNPCArray then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetTransmitTransform]CurrentNPCInfos is nil. NPCID:%d", self.Gameplay:GetLogPrefix(), NPCID))
    return nil
  end
  local NPCInfo
  for i = 1, #CurrentNPCArray do
    if CurrentNPCArray[i].id == NPCID then
      NPCInfo = CurrentNPCArray[i]
      break
    end
  end
  if nil == NPCInfo then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetTransmitTransform]NPC is not in CurrentNPCInfos. NPCID:%d", self.Gameplay:GetLogPrefix(), NPCID))
    return nil
  end
  if type(NPCInfo.event_to) ~= "number" or NPCInfo.event_to <= 0 then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetTransmitTransform]Invalid target EventID. NPCID:%d EventTo:%s", self.Gameplay:GetLogPrefix(), NPCID, tostring(NPCInfo.event_to)))
    return nil
  end
  return self:GetEventRebornTransform(NPCInfo.event_to)
end

function lt_WP_WPG_RogueTransmitManager:OnNPCStateChange(LastState, CurrentState, NPCInstanceID)
  local NPCID = self.NPCInstanceIDToNPCID[NPCInstanceID]
  if nil == NPCID then
    return
  end
  _SP.Logger.Log(string_format("[%s][RogueTransmitManager][OnNPCStateChange]NPCID:%d LastState:%d CurrentState:%d InstanceID:%d", self.Gameplay:GetLogPrefix(), NPCID, LastState, CurrentState, NPCInstanceID))
  if 0 == LastState and 2 == CurrentState then
    self:SetNPCIconVisible(NPCInstanceID, true)
  end
end

function lt_WP_WPG_RogueTransmitManager:OnRegisterTeleportCondition(WaitingList, NPCID)
  local Record = self.RecordsByNPCID[NPCID]
  if nil == Record then
    _SP.Logger.LogWarn(string_format("[%s][RogueTransmitManager][OnRegisterTeleportCondition]Invalid Portal record. RequestedNPCID:%d %s", self.Gameplay:GetLogPrefix(), NPCID, self:GetRecordLogString(Record)))
    return
  end
  Record.TeleportWaitingHandle = WaitingList:RegisterWaitingList(string_format("WantedPosterRogueTransmit_%d", NPCID))
  _SP.Logger.Log(string_format("[%s][RogueTransmitManager][OnRegisterTeleportCondition]%s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
end

function lt_WP_WPG_RogueTransmitManager:OnRegisterLoadingTransmitCondition(WaitingList, NPCID)
  local Record = self.RecordsByNPCID[NPCID]
  if nil == Record then
    _SP.Logger.LogWarn(string_format("[%s][RogueTransmitManager][OnRegisterLoadingTransmitCondition]Invalid Portal record. RequestedNPCID:%d %s", self.Gameplay:GetLogPrefix(), NPCID, self:GetRecordLogString(Record)))
    return
  end
  Record.LoadingWaitingHandle = WaitingList:RegisterWaitingList(string_format("WantedPosterRogueRoom_%s", tostring(Record.PortalInstanceID)))
  _SP.Logger.Log(string_format("[%s][RogueTransmitManager][OnRegisterLoadingTransmitCondition]%s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
end

function lt_WP_WPG_RogueTransmitManager:OnLoadingTransmitStart(PortalInstanceID)
  local NPCID = self.PortalInstanceIDToNPCID[PortalInstanceID]
  if nil == NPCID then
    _SP.Logger.LogWarn(string_format("[%s][RogueTransmitManager][OnLoadingTransmitStart]Invalid Portal record. RequestedPortalInstanceID:%s", self.Gameplay:GetLogPrefix(), tostring(PortalInstanceID)))
    return
  end
  local Record = self.RecordsByNPCID[NPCID]
  if not (nil ~= Record and Record.bPortalCreated) or Record.bConsumed or Record.PortalInstanceID ~= PortalInstanceID or self.SelectedNPCID ~= NPCID or nil == Record.LoadingWaitingHandle or type(Record.TargetEventID) ~= "number" or Record.TargetEventID <= 0 then
    _SP.Logger.LogWarn(string_format("[%s][RogueTransmitManager][OnLoadingTransmitStart]Invalid selected Portal. RequestedNPCID:%s RequestedPortalInstanceID:%s SelectedNPCID:%s %s", self.Gameplay:GetLogPrefix(), tostring(NPCID), tostring(PortalInstanceID), tostring(self.SelectedNPCID), self:GetRecordLogString(Record)))
    return
  end
  _SP.Logger.Log(string_format("[%s][RogueTransmitManager][OnLoadingTransmitStart]%s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
  if not self.Gameplay:BeginLoadingRoomTransition(Record.LoadingWaitingHandle, Record.TargetEventID, PortalInstanceID) then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnLoadingTransmitStart]Room preparation failed. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
  end
end

function lt_WP_WPG_RogueTransmitManager:OnGameplayRoomsReadyChanged()
  _SP.Logger.Log(string_format("[%s][RogueTransmitManager][OnGameplayRoomsReadyChanged]Rooms ready state changed.", self.Gameplay:GetLogPrefix()))
  self:RefreshPortalEnabledState()
end

function lt_WP_WPG_RogueTransmitManager:OnPortalCreated(PortalInstanceID, bSuccess, Result, NPCID)
  local Record = self.RecordsByNPCID[NPCID]
  if nil == Record or Record.PortalInstanceID ~= PortalInstanceID then
    return
  end
  Record.PortalCreateHandle = nil
  Record.PortalCreateBindID = nil
  if not bSuccess then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnPortalCreated]Portal creation failed. Result:%s %s", self.Gameplay:GetLogPrefix(), tostring(Result), self:GetRecordLogString(Record)))
    self:CleanupPortal(Record)
    return
  end
  Record.bPortalCreated = true
  self:SetPortalEnabled(Record, false)
  if self:ShouldEnablePortal(Record) then
    self:SetPortalEnabled(Record, true)
  end
end

function lt_WP_WPG_RogueTransmitManager:OnPortalStateChanged(PortalInstanceID, State)
  local NPCID = self.PortalInstanceIDToNPCID[PortalInstanceID]
  local Record = NPCID and self.RecordsByNPCID[NPCID] or nil
  if nil == Record then
    return
  end
  Record.PortalState = State
  if State == UE.ESPPortalState.PendingTeleport then
    self:OnPortalPendingTeleport(Record)
  elseif State == UE.ESPPortalState.TeleportEnd then
    if self.SelectedNPCID ~= Record.NPCID then
      _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnPortalStateChanged]Unselected Portal reached TeleportEnd. RequestedPortalInstanceID:%s SelectedNPCID:%s %s", self.Gameplay:GetLogPrefix(), tostring(PortalInstanceID), tostring(self.SelectedNPCID), self:GetRecordLogString(Record)))
      return
    end
    if not Record.bConsumed then
      if not self.Gameplay:CommitRoomTransition(Record.TargetEventID) then
        _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnPortalStateChanged]Room commit failed. RequestedPortalInstanceID:%s %s", self.Gameplay:GetLogPrefix(), tostring(PortalInstanceID), self:GetRecordLogString(Record)))
      end
      Record.bConsumed = true
      _SP.Logger.Log(string_format("[%s][RogueTransmitManager][OnPortalStateChanged]Portal teleport completed. RequestedPortalInstanceID:%s %s", self.Gameplay:GetLogPrefix(), tostring(PortalInstanceID), self:GetRecordLogString(Record)))
      self.Gameplay:OnTransmitFinish(true)
    end
  elseif State == UE.ESPPortalState.None then
    if Record.bConsumed and self.SelectedNPCID == Record.NPCID then
      self.SelectedNPCID = nil
      self:RefreshPortalEnabledState()
    else
      self:SetPortalEnabled(Record, self:ShouldEnablePortal(Record))
    end
  end
end

function lt_WP_WPG_RogueTransmitManager:GetRecordLogString(Record)
  if nil == Record then
    return "Record:nil"
  end
  return string_format("NPCID:%s NPCInstanceID:%s PortalInstanceID:%s TargetEventID:%s PortalState:%s bPortalCreated:%s bConsumed:%s", tostring(Record.NPCID), tostring(Record.NPCInstanceID), tostring(Record.PortalInstanceID), tostring(Record.TargetEventID), tostring(Record.PortalState), tostring(Record.bPortalCreated), tostring(Record.bConsumed))
end

function lt_WP_WPG_RogueTransmitManager:IsTransmitDoor(NPCID)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
  return nil ~= WantedPosterNPCData and WantedPosterNPCData.NPCType == self.WantedNPCType.Transmit and nil == WantedPosterNPCData.Params
end

function lt_WP_WPG_RogueTransmitManager:IsStepUnlocked(CurrentStepInfo)
  return nil ~= CurrentStepInfo and CurrentStepInfo.Status >= _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_FINISHED
end

function lt_WP_WPG_RogueTransmitManager:IsCurrentStepUnlocked()
  return not self.bWaitingLeaveBattleFinish and self:IsStepUnlocked(self.Gameplay:GetCurrentStepInfo())
end

function lt_WP_WPG_RogueTransmitManager:ShouldEnablePortal(Record)
  if Record.bConsumed then
    return false
  end
  if self.SelectedNPCID ~= nil then
    return self.SelectedNPCID == Record.NPCID
  end
  if not self.Gameplay:AreGameplayRoomsReady() then
    return false
  end
  return self:IsCurrentStepUnlocked()
end

function lt_WP_WPG_RogueTransmitManager:GetTransmitNPCPointData(NPCInfo, NPCArray, EventID)
  local TransmitCount = 0
  local TransmitOrder = 0
  for i = 1, #NPCArray do
    if self:IsTransmitDoor(NPCArray[i].id) then
      TransmitCount = TransmitCount + 1
      if NPCArray[i].id == NPCInfo.id then
        TransmitOrder = TransmitCount
      end
    end
  end
  if 0 == TransmitOrder then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetTransmitNPCPointData]NPC is not in CurrentNPCIDs. NPCID:%d", self.Gameplay:GetLogPrefix(), NPCInfo.id))
    return nil
  end
  local EventData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable, EventID)
  local RoomID = EventData and EventData.RoomId or -1
  local PointMap = self.RoomToPointData[RoomID]
  if RoomID <= 0 or nil == PointMap then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetTransmitNPCPointData]Invalid source room. NPCID:%d EventID:%s RoomID:%s Count:%d", self.Gameplay:GetLogPrefix(), NPCInfo.id, tostring(EventID), tostring(RoomID), TransmitCount))
    return nil
  end
  local PointIndex
  if 1 == TransmitCount then
    PointIndex = 2
  elseif 2 == TransmitCount then
    PointIndex = TransmitOrder + 2
  elseif 3 == TransmitCount then
    PointIndex = TransmitOrder + 1
  else
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetTransmitNPCPointData]Unsupported TransmitNPC count:%d RoomID:%d", self.Gameplay:GetLogPrefix(), TransmitCount, RoomID))
    return nil
  end
  local PointData = PointMap[PointIndex]
  if nil == PointData then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][GetTransmitNPCPointData]Source point missing. NPCID:%d RoomID:%d Index:%d", self.Gameplay:GetLogPrefix(), NPCInfo.id, RoomID, PointIndex))
    return nil
  end
  _SP.Logger.Log(string_format("[%s][RogueTransmitManager][GetTransmitNPCPointData]NPCID:%d Order:%d Count:%d RoomID:%d Index:%d EventTo:%d", self.Gameplay:GetLogPrefix(), NPCInfo.id, TransmitOrder, TransmitCount, RoomID, PointIndex, NPCInfo.event_to))
  return PointData
end

function lt_WP_WPG_RogueTransmitManager:CreateTransmitPortal(NPCInfo, NPCArray, EventID, NPCData)
  if nil == NPCInfo then
    return
  end
  local NPCID = NPCInfo.id
  local ExistingRecord = self.RecordsByNPCID[NPCID]
  if nil ~= ExistingRecord then
    local ExistingPointData = ExistingRecord.SourcePointData
    if nil ~= ExistingPointData then
      self:ApplyTransmitNPCData(NPCData, ExistingPointData)
    end
    _SP.Logger.LogWarn(string_format("[%s][RogueTransmitManager][CreateTransmitPortal]NPC already managed. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(ExistingRecord)))
    return
  end
  local PointData = self:GetTransmitNPCPointData(NPCInfo, NPCArray, EventID)
  local Record = {
    NPCID = NPCID,
    TargetEventID = NPCInfo.event_to,
    SourcePointData = PointData,
    NPCInstanceID = nil,
    InteractingObjectInstanceID = nil,
    NPCStateBindID = nil,
    PortalInstanceID = nil,
    PortalCreateHandle = nil,
    PortalCreateBindID = nil,
    TeleportWaitingHandle = nil,
    LoadingWaitingHandle = nil,
    PortalState = UE.ESPPortalState.None,
    bPortalCreated = false,
    bConsumed = false
  }
  self.RecordsByNPCID[NPCID] = Record
  if nil == PointData then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreateTransmitPortal]Portal source point missing. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
  else
    self:ApplyTransmitNPCData(NPCData, PointData)
    if self.bPortalFeatureEnabled then
      self:CreatePortal(Record, NPCInfo, PointData)
    end
  end
end

function lt_WP_WPG_RogueTransmitManager:ApplyTransmitNPCData(NPCData, PointData)
  NPCData.Position = AddVectorOffset(PointData.Pos, PointData.PosOffset)
  NPCData.Rotation = PointData.Rot
  if not self.bPortalFeatureEnabled then
    if PointData.Type ~= nil and 0 ~= PointData.Type then
      NPCData.Type = PointData.Type
    end
    if nil ~= PointData.TemplateID and 0 ~= PointData.TemplateID then
      NPCData.TemplateID = PointData.TemplateID
    end
  end
end

function lt_WP_WPG_RogueTransmitManager:UpdateSingleNPCState(Record)
  if not self:IsCurrentStepUnlocked() or Record.InteractingObjectInstanceID == nil then
    return
  end
  local FunctionalNPCModule = self.Gameplay:GetOtherSubModule("FunctionalNPCModule")
  if nil == FunctionalNPCModule then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][UpdateSingleNPCState]FunctionalNPCModule is nil. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
    return
  end
  local InteractObjectHandle = FunctionalNPCModule:GetNormalConversationNPCObjectHandle(Record.InteractingObjectInstanceID)
  if InteractObjectHandle then
    InteractObjectHandle:SetInteractingObjectActive()
    InteractObjectHandle:SendLogicEvent(TransmitDoorUnlockStr)
    _SP.Logger.Log(string_format("[%s][RogueTransmitManager][UpdateSingleNPCState]NPC send switch state. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
  end
end

function lt_WP_WPG_RogueTransmitManager:SetNPCIconVisible(NPCInstanceID, bVisible)
  local FunctionalNPCModule = self.Gameplay:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    FunctionalNPCModule:AddOverrideFunctionalNPCIcon(NPCInstanceID, _, not bVisible)
  end
end

function lt_WP_WPG_RogueTransmitManager:GetPortalTemplateID(PointData)
  return PointData.TemplateID
end

function lt_WP_WPG_RogueTransmitManager:BuildPortalRuntimeData(NPCInfo, PointData)
  if PointData.Pos == nil or nil == PointData.Rot or not IsValidExtent(PointData.DoorTriggerExtent) then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][BuildPortalRuntimeData]Invalid DoorA data. NPCID:%d RoomID:%s Index:%s", self.Gameplay:GetLogPrefix(), NPCInfo.id, tostring(PointData.RoomID), tostring(PointData.PointIndex)))
    return nil
  end
  if type(NPCInfo.event_to) ~= "number" or NPCInfo.event_to <= 0 then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][BuildPortalRuntimeData]Invalid target EventID. NPCID:%d EventTo:%s", self.Gameplay:GetLogPrefix(), NPCInfo.id, tostring(NPCInfo.event_to)))
    return nil
  end
  local TargetEventData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable, NPCInfo.event_to)
  local TargetRoomID = TargetEventData and TargetEventData.RoomId or -1
  local TargetPointMap = self.RoomToPointData[TargetRoomID]
  local DoorBPointData = TargetPointMap and TargetPointMap[5] or nil
  local LandingPointData = TargetPointMap and TargetPointMap[1] or nil
  if TargetRoomID <= 0 or nil == DoorBPointData or DoorBPointData.Pos == nil or nil == DoorBPointData.Rot or nil == LandingPointData or LandingPointData.Pos == nil then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][BuildPortalRuntimeData]Invalid target data. NPCID:%d EventTo:%s RoomID:%s DoorBIndex:5 LandingIndex:1", self.Gameplay:GetLogPrefix(), NPCInfo.id, tostring(NPCInfo.event_to), tostring(TargetRoomID)))
    return nil
  end
  local TemplateID = self:GetPortalTemplateID(PointData)
  if type(TemplateID) ~= "number" or TemplateID <= 0 then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][BuildPortalRuntimeData]Invalid Portal TemplateID. NPCID:%d RoomID:%d Index:%d TemplateID:%s", self.Gameplay:GetLogPrefix(), NPCInfo.id, PointData.RoomID, PointData.PointIndex, tostring(TemplateID)))
    return nil
  end
  local TemplateData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_PortalTemplateTable, TemplateID)
  if nil == TemplateData or nil == TemplateData.BPAssetPath or TemplateData.BPAssetPath == "" then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][BuildPortalRuntimeData]Invalid Portal template. NPCID:%d RoomID:%d Index:%d TemplateID:%s", self.Gameplay:GetLogPrefix(), NPCInfo.id, PointData.RoomID, PointData.PointIndex, tostring(TemplateID)))
    return nil
  end
  local RuntimeData = UE.FSPPortalRuntimeData()
  RuntimeData.TemplateID = TemplateID
  RuntimeData.TemplateBPAssetPath = UE.UKismetSystemLibrary.MakeSoftClassPath(TemplateData.BPAssetPath)
  local DoorA = UE.FSPPortalDoorRuntimeData()
  DoorA.Position = ToUEVector(PointData.Pos)
  DoorA.Rotation = ToUERotator(PointData.Rot)
  DoorA.TriggerExtent = ToUEVector(PointData.DoorTriggerExtent)
  DoorA.LandingPosition = ToUEVector(PointData.Pos)
  RuntimeData.DoorA = DoorA
  local DoorB = UE.FSPPortalDoorRuntimeData()
  DoorB.Position = ToUEVector(DoorBPointData.Pos)
  DoorB.Rotation = ToUERotator(DoorBPointData.Rot)
  DoorB.TriggerExtent = ToUEVector(PointData.DoorTriggerExtent)
  DoorB.LandingPosition = ToUEVector(LandingPointData.Pos)
  RuntimeData.DoorB = DoorB
  RuntimeData.DirectionMode = UE.ESPPortalDirectionMode.OneWayAToB
  RuntimeData.bAddPortalHalfHeightToPosition = true
  return RuntimeData
end

function lt_WP_WPG_RogueTransmitManager:CreatePortal(Record, NPCInfo, PointData)
  if self.PortalModule == nil then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]PortalModule is nil. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
    return
  end
  if nil == self.PortalStateBindID then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]Portal state listener is not registered. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
    return
  end
  if nil == self.LoadingTransmitStartBindID then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]Loading transmit listener is not registered. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
    return
  end
  local RuntimeData = self:BuildPortalRuntimeData(NPCInfo, PointData)
  if nil == RuntimeData then
    return
  end
  local PortalInstanceID = self.PortalModule:GenerateInstanceID(PortalOwnerModuleName)
  if nil == PortalInstanceID or PortalInstanceID <= 0 then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]GenerateInstanceID failed. RoomID:%d Index:%d %s", self.Gameplay:GetLogPrefix(), PointData.RoomID, PointData.PointIndex, self:GetRecordLogString(Record)))
    return
  end
  RuntimeData.InstanceID = PortalInstanceID
  Record.PortalInstanceID = PortalInstanceID
  self.PortalInstanceIDToNPCID[PortalInstanceID] = Record.NPCID
  local CreateHandle = self.PortalModule:CreatePortalDynamic(RuntimeData)
  if nil == CreateHandle then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]CreatePortalDynamic failed. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
    self.PortalInstanceIDToNPCID[PortalInstanceID] = nil
    Record.PortalInstanceID = nil
    return
  end
  Record.PortalCreateHandle = CreateHandle
  local BindID = self.PortalModule:RegisterOnPortalCreated(CreateHandle, self, self.OnPortalCreated, Record.NPCID)
  if not IsValidBindID(BindID) then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]RegisterOnPortalCreated failed. CreateHandle:%s %s", self.Gameplay:GetLogPrefix(), tostring(CreateHandle), self:GetRecordLogString(Record)))
    self:CleanupPortal(Record)
    return
  end
  Record.PortalCreateBindID = BindID
  local bConditionRegistered = self.PortalModule:RegisterConditionForTeleport(PortalInstanceID, self, self.OnRegisterTeleportCondition, Record.NPCID)
  if not bConditionRegistered then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]RegisterConditionForTeleport failed. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
    self:CleanupPortal(Record)
    return
  end
  if self.PortalModule:IsLoadingTransmitPolicy() then
    local bLoadingConditionRegistered = self.PortalModule:RegisterConditionForLoadingTransmit(PortalInstanceID, self, self.OnRegisterLoadingTransmitCondition, Record.NPCID)
    if not bLoadingConditionRegistered or nil == Record.LoadingWaitingHandle then
      _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][CreatePortal]RegisterConditionForLoadingTransmit failed. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
      self:CleanupPortal(Record)
      return
    end
  end
end

function lt_WP_WPG_RogueTransmitManager:SetPortalEnabled(Record, bEnabled)
  if not Record.bPortalCreated or Record.PortalInstanceID == nil or nil == self.PortalModule then
    return false
  end
  local bSuccess = self.PortalModule:SetPortalEnabled(Record.PortalInstanceID, bEnabled)
  if not bSuccess then
    local bBusyDisable = not bEnabled and nil ~= Record.PortalState and Record.PortalState ~= UE.ESPPortalState.None
    if bBusyDisable then
      _SP.Logger.Log(string_format("[%s][SetPortalEnabled]deferred during portal transaction. Enabled:%s %s", self.Gameplay:GetLogPrefix(), tostring(bEnabled), self:GetRecordLogString(Record)))
    else
      _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][SetPortalEnabled]SetPortalEnabled failed. Enabled:%s %s", self.Gameplay:GetLogPrefix(), tostring(bEnabled), self:GetRecordLogString(Record)))
    end
  end
  return bSuccess
end

function lt_WP_WPG_RogueTransmitManager:CompleteWaitingHandle(Record)
  local WaitingHandle = Record.TeleportWaitingHandle
  if nil == WaitingHandle then
    return false
  end
  if WaitingHandle.ToAch then
    WaitingHandle:OnWaitingOver()
  end
  return true
end

function lt_WP_WPG_RogueTransmitManager:RefreshPortalEnabledState(SkipRecord)
  for _, Record in pairs(self.RecordsByNPCID) do
    if Record ~= SkipRecord then
      self:SetPortalEnabled(Record, self:ShouldEnablePortal(Record))
    end
  end
end

function lt_WP_WPG_RogueTransmitManager:OnPortalPendingTeleport(Record)
  if Record.bConsumed then
    _SP.Logger.LogError(string_format("[%s][RogueTransmitManager][OnPortalPendingTeleport]Consumed Portal entered Pending. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
    self:SetPortalEnabled(Record, false)
    return
  end
  if self.SelectedNPCID == nil then
    self.SelectedNPCID = Record.NPCID
    self.Gameplay:BeginRoomTransition(Record.TargetEventID)
    self:RefreshPortalEnabledState(Record)
    _SP.Logger.Log(string_format("[%s][RogueTransmitManager][OnPortalPendingTeleport]Portal selected. %s", self.Gameplay:GetLogPrefix(), self:GetRecordLogString(Record)))
  elseif self.SelectedNPCID ~= Record.NPCID then
    self:SetPortalEnabled(Record, false)
    _SP.Logger.LogWarn(string_format("[%s][RogueTransmitManager][OnPortalPendingTeleport]Rejected second Portal. SelectedNPCID:%d %s", self.Gameplay:GetLogPrefix(), self.SelectedNPCID, self:GetRecordLogString(Record)))
    return
  end
  if self.Gameplay:IsInTransmit() then
    self:CompleteWaitingHandle(Record)
  elseif self.Gameplay:IsInRequestTransmit() then
    return
  elseif self.Gameplay:IsInNormal() then
    self.Gameplay:RequestTransmit(Record.NPCID)
  else
    _SP.Logger.LogWarn(string_format("[%s][RogueTransmitManager][OnPortalPendingTeleport]Gameplay state rejects transmit. GameplayState:%d %s", self.Gameplay:GetLogPrefix(), self.Gameplay.State, self:GetRecordLogString(Record)))
  end
end

function lt_WP_WPG_RogueTransmitManager:UnregisterNPCState(Record)
  if Record.NPCInstanceID == nil then
    return
  end
  self.PendingRegisterNPCInstanceIDs[Record.NPCInstanceID] = nil
  self.NPCInstanceIDToNPCID[Record.NPCInstanceID] = nil
  if nil == Record.NPCStateBindID then
    return
  end
  local FunctionalNPCModule = self.Gameplay:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    FunctionalNPCModule:UnregisterFunctionalNPCInnerStateChange(Record.NPCInstanceID, Record.NPCStateBindID)
  end
  Record.NPCStateBindID = nil
end

function lt_WP_WPG_RogueTransmitManager:CleanupPortal(Record)
  self:CompleteWaitingHandle(Record)
  Record.TeleportWaitingHandle = nil
  local PortalInstanceID = Record.PortalInstanceID
  Record.LoadingWaitingHandle = nil
  if self.PortalModule and nil ~= Record.PortalCreateHandle and nil ~= Record.PortalCreateBindID then
    self.PortalModule:UnRegisterOnPortalCreated(Record.PortalCreateHandle, Record.PortalCreateBindID)
  end
  Record.PortalCreateHandle = nil
  Record.PortalCreateBindID = nil
  if nil ~= PortalInstanceID then
    self.PortalInstanceIDToNPCID[PortalInstanceID] = nil
    if self.PortalModule then
      self.PortalModule:DestroyPortal(PortalInstanceID)
    end
  end
  Record.PortalInstanceID = nil
  Record.bPortalCreated = false
end

return lt_WP_WPG_RogueTransmitManager
