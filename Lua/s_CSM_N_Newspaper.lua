local s_CSM_N_Newspaper = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

local function IsPositiveInteger(Value)
  return type(Value) == "number" and Value > 0 and 0 == Value % 1
end

local function IsNonNegativeInteger(Value)
  return type(Value) == "number" and Value >= 0 and 0 == Value % 1
end

local function IsDenseArray(Values)
  if type(Values) ~= "table" then
    return false
  end
  local Count = 0
  local MaxIndex = 0
  for Index in pairs(Values) do
    if not IsPositiveInteger(Index) then
      return false
    end
    Count = Count + 1
    if Index > MaxIndex then
      MaxIndex = Index
    end
  end
  return Count == MaxIndex
end

local function IsValidIDList(IDs, ExpectedCount)
  if not IsDenseArray(IDs) or #IDs ~= ExpectedCount then
    return false
  end
  for Index = 1, ExpectedCount do
    if not IsPositiveInteger(IDs[Index]) then
      return false
    end
  end
  return true
end

local function IsValidIssueArchive(Issue, SlotCount)
  return type(Issue) == "table" and IsNonNegativeInteger(Issue.period_id) and IsValidIDList(Issue.message_ids, SlotCount) and IsValidIDList(Issue.feedback_config_ids, SlotCount)
end

local function MakeEmptySlots(Config)
  local Slots = {}
  for Index = 1, Config.SlotCount do
    Slots[Index] = Config.EmptyMessageID
  end
  return Slots
end

function s_CSM_N_Newspaper:OnConstruct()
  self._Config = self.ParentSubModule.SubModuleConfig.NewspaperConfig
  self._Data = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.DataClassPath).New(self._Config)
  self._PeriodID = self._Config.InvalidID
  self._PeriodStartTimestamp = nil
  self._PeriodDurationSeconds = nil
  self._bPeriodConfigLoaded = false
  self._bPeriodConfigValid = false
  self._AvailableMessageIDs = {}
  self._AvailableMessageSet = {}
  self._History = {}
  self._Slots = MakeEmptySlots(self._Config)
  self._bCompositionActive = false
  self._bFullDataRequestPending = false
  self._NextPeriodSyncTimestamp = nil
  self._bExpiredNPCFlowCleared = false
  self._bNPCFlowNeedsTimeSync = false
  self._NextNPCFlowRetryTimestamp = nil
  self._LastNPCFlowSyncInfo = nil
  self._bPublishPending = false
  self._PendingPublishPayload = nil
  self._InitialDataWaitingHandle = nil
  self.OnMessageDataUpdatedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPeriodChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCompositionChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCommentResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPublishResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local MsgType = _SP.MsgInfo.MsgType
  self._AllRspHandler = _SP.NetWork:RegisterNetHandler(MsgType.SC_NEWSPAPER_ALL_RSP.cmd, self, self.OnAllDataRsp)
  self._MessageAddHandler = _SP.NetWork:RegisterNetHandler(MsgType.SC_NEWSPAPER_MESSAGE_ADD_NTF.cmd, self, self.OnMessageAddNtf)
  self._PublishRspHandler = _SP.NetWork:RegisterNetHandler(MsgType.SC_NEWSPAPER_PUBLISH_RSP.cmd, self, self.OnPublishRsp)
  self._ReconnectAckHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.OnReconnectAck)
  self._EstablishHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_N_Newspaper:OnInitializeNetworkData(WaitingList)
  local bFakeNet = type(_SP.NetWork.RegisterFakeNetHandler) == "function"
  if not _SP.NetWork:IsNetMode() and not bFakeNet then
    return
  end
  if nil ~= WaitingList and nil == self._InitialDataWaitingHandle then
    self._InitialDataWaitingHandle = WaitingList:RegisterWaitingList("NewspaperServerData")
  end
  self._bExpiredNPCFlowCleared = false
  self._bNPCFlowNeedsTimeSync = false
  self._NextNPCFlowRetryTimestamp = nil
  self._LastNPCFlowSyncInfo = nil
  if #self._History > 0 then
    self:_SyncNPCFlowFilter()
  end
  self:RequestAllData()
end

function s_CSM_N_Newspaper:OnClear()
  self:EndComposition()
end

function s_CSM_N_Newspaper:OnCoreTick(DeltaTime)
  local EndTimestamp = self:GetPeriodEndTimestamp(self._PeriodID)
  if nil == EndTimestamp or not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return
  end
  local _, ServerTimestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == ServerTimestamp then
    return
  end
  if (self._bNPCFlowNeedsTimeSync or EndTimestamp <= ServerTimestamp and not self._bExpiredNPCFlowCleared) and (nil == self._NextNPCFlowRetryTimestamp or ServerTimestamp >= self._NextNPCFlowRetryTimestamp) and not self:_SyncNPCFlowFilter(ServerTimestamp) then
    self._NextNPCFlowRetryTimestamp = ServerTimestamp + self._Config.Period.SyncRetrySeconds
  end
  if not (not (EndTimestamp > ServerTimestamp) and _SP.NetWork:IsNetMode()) or self._bFullDataRequestPending then
    return
  end
  if nil ~= self._NextPeriodSyncTimestamp and ServerTimestamp < self._NextPeriodSyncTimestamp then
    return
  end
  self._NextPeriodSyncTimestamp = ServerTimestamp + self._Config.Period.SyncRetrySeconds
  self:RequestAllData()
end

function s_CSM_N_Newspaper:OnUnInitialize()
  self:_FinishInitialDataWaiting()
  self:_UnRegisterNetHandler(self._AllRspHandler)
  self._AllRspHandler = nil
  self:_UnRegisterNetHandler(self._MessageAddHandler)
  self._MessageAddHandler = nil
  self:_UnRegisterNetHandler(self._PublishRspHandler)
  self._PublishRspHandler = nil
  self:_UnRegisterNetHandler(self._ReconnectAckHandler)
  self._ReconnectAckHandler = nil
  self:_UnRegisterNetHandler(self._EstablishHandler)
  self._EstablishHandler = nil
  self:_RemoveAllDelegateListeners()
  self._Slots = MakeEmptySlots(self._Config)
  self._bCompositionActive = false
  self._bFullDataRequestPending = false
  self._NextPeriodSyncTimestamp = nil
  self._bExpiredNPCFlowCleared = false
  self._bNPCFlowNeedsTimeSync = false
  self._NextNPCFlowRetryTimestamp = nil
  self._LastNPCFlowSyncInfo = nil
  self._bPublishPending = false
  self._PendingPublishPayload = nil
end

function s_CSM_N_Newspaper:_UnRegisterNetHandler(HandlerID)
  if nil ~= HandlerID then
    _SP.NetWork:UnRegisterNetHandler(HandlerID)
  end
end

function s_CSM_N_Newspaper:_RemoveAllDelegateListeners()
  if self.OnMessageDataUpdatedDelegate ~= nil then
    self.OnMessageDataUpdatedDelegate:RemoveAll()
  end
  if nil ~= self.OnPeriodChangedDelegate then
    self.OnPeriodChangedDelegate:RemoveAll()
  end
  if nil ~= self.OnCompositionChangedDelegate then
    self.OnCompositionChangedDelegate:RemoveAll()
  end
  if nil ~= self.OnCommentResultDelegate then
    self.OnCommentResultDelegate:RemoveAll()
  end
  if nil ~= self.OnPublishResultDelegate then
    self.OnPublishResultDelegate:RemoveAll()
  end
end

function s_CSM_N_Newspaper:_FinishInitialDataWaiting()
  if self._InitialDataWaitingHandle ~= nil then
    self._InitialDataWaitingHandle:OnWaitingOver()
    self._InitialDataWaitingHandle = nil
  end
end

function s_CSM_N_Newspaper:_LoadPeriodConfig()
  self._bPeriodConfigLoaded = true
  local PeriodConfig = self._Config.Period
  if type(PeriodConfig) ~= "table" then
    _SP.Logger.LogWarn("[Newspaper] Period configuration is missing")
    return false
  end
  local RefreshDurationDays = tonumber(self._Data:GetPublicConstValue(PeriodConfig.RefreshDurationKey))
  if nil == RefreshDurationDays or RefreshDurationDays <= 0 or RefreshDurationDays == math.huge or RefreshDurationDays ~= RefreshDurationDays then
    _SP.Logger.LogWarn("[Newspaper] Invalid P_Newspaper_Const value for %s", tostring(PeriodConfig.RefreshDurationKey))
    return false
  end
  local SecondsPerDay = PeriodConfig.SecondsPerDay
  if type(SecondsPerDay) ~= "number" or SecondsPerDay <= 0 then
    _SP.Logger.LogWarn("[Newspaper] Invalid period duration configuration")
    return false
  end
  local DurationSeconds = RefreshDurationDays * SecondsPerDay
  if DurationSeconds <= 0 or DurationSeconds == math.huge or DurationSeconds ~= DurationSeconds then
    _SP.Logger.LogWarn("[Newspaper] Invalid period duration configuration")
    return false
  end
  self._PeriodDurationSeconds = DurationSeconds
  self._bPeriodConfigValid = true
  return true
end

function s_CSM_N_Newspaper:RegisterOnMessageDataUpdated(LuaObject, Callback, ...)
  return self.OnMessageDataUpdatedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_N_Newspaper:UnRegisterOnMessageDataUpdated(BindID)
  self.OnMessageDataUpdatedDelegate:UnRegister(BindID)
end

function s_CSM_N_Newspaper:RegisterOnPeriodChanged(LuaObject, Callback, ...)
  return self.OnPeriodChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_N_Newspaper:UnRegisterOnPeriodChanged(BindID)
  self.OnPeriodChangedDelegate:UnRegister(BindID)
end

function s_CSM_N_Newspaper:RegisterOnCompositionChanged(LuaObject, Callback, ...)
  return self.OnCompositionChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_N_Newspaper:UnRegisterOnCompositionChanged(BindID)
  self.OnCompositionChangedDelegate:UnRegister(BindID)
end

function s_CSM_N_Newspaper:RegisterOnCommentResult(LuaObject, Callback, ...)
  return self.OnCommentResultDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_N_Newspaper:UnRegisterOnCommentResult(BindID)
  self.OnCommentResultDelegate:UnRegister(BindID)
end

function s_CSM_N_Newspaper:RegisterOnPublishResult(LuaObject, Callback, ...)
  return self.OnPublishResultDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_N_Newspaper:UnRegisterOnPublishResult(BindID)
  self.OnPublishResultDelegate:UnRegister(BindID)
end

function s_CSM_N_Newspaper:RequestAllData()
  if self._bFullDataRequestPending then
    return false
  end
  self._bFullDataRequestPending = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NEWSPAPER_ALL_REQ, {}, false)
  return true
end

function s_CSM_N_Newspaper:OnReconnectAck()
  self:EndComposition()
  self._bFullDataRequestPending = false
  self._NextPeriodSyncTimestamp = nil
  self:RequestAllData()
end

function s_CSM_N_Newspaper:OnEstablish(Info)
  if type(Info) == "table" and Info.NetEventType == "SessionResumed" then
    self:OnReconnectAck()
  end
end

function s_CSM_N_Newspaper:OnAllDataRsp(Msg)
  self._bFullDataRequestPending = false
  if type(Msg) ~= "table" or 0 ~= Msg.result then
    local Result = type(Msg) == "table" and Msg.result or -1
    self:_LogServerError("OnAllDataRsp", Result)
    self:_FinishInitialDataWaiting()
    self.OnMessageDataUpdatedDelegate:Broadcast("full", Result)
    return
  end
  local AvailableIDs = Msg.available_message_ids or {}
  local History = Msg.news_history or {}
  local StartTimestamp = Msg.start_time
  if nil == StartTimestamp then
    StartTimestamp = 0
  end
  if not (IsNonNegativeInteger(Msg.period_id) and IsNonNegativeInteger(StartTimestamp) and IsDenseArray(AvailableIDs)) or not IsDenseArray(History) then
    self:_LogServerError("OnAllDataRsp contains malformed period data or repeated fields", -1)
    self:_FinishInitialDataWaiting()
    self.OnMessageDataUpdatedDelegate:Broadcast("full", -1)
    return
  end
  local NewAvailableIDs = {}
  local NewAvailableSet = {}
  for _, MessageID in ipairs(AvailableIDs) do
    if not IsPositiveInteger(MessageID) then
      self:_LogServerError("OnAllDataRsp contains an invalid available message ID", -1)
      self:_FinishInitialDataWaiting()
      self.OnMessageDataUpdatedDelegate:Broadcast("full", -1)
      return
    end
    if not NewAvailableSet[MessageID] then
      NewAvailableIDs[#NewAvailableIDs + 1] = MessageID
      NewAvailableSet[MessageID] = true
    end
  end
  for _, Issue in ipairs(History) do
    if not IsValidIssueArchive(Issue, self._Config.SlotCount) then
      self:_LogServerError("OnAllDataRsp contains a malformed history issue", -1)
      self:_FinishInitialDataWaiting()
      self.OnMessageDataUpdatedDelegate:Broadcast("full", -1)
      return
    end
  end
  local NewHistory = _SP.DeepCopyTable(History, {})
  local NewPeriodID = Msg.period_id
  local NewStartTimestamp = StartTimestamp > 0 and StartTimestamp or nil
  local OldPeriodID = self._PeriodID
  if NewPeriodID ~= OldPeriodID or NewStartTimestamp ~= self._PeriodStartTimestamp then
    self._NextPeriodSyncTimestamp = nil
    self._bExpiredNPCFlowCleared = false
    self._bNPCFlowNeedsTimeSync = false
    self._NextNPCFlowRetryTimestamp = nil
  end
  self._PeriodID = NewPeriodID
  self._PeriodStartTimestamp = NewStartTimestamp
  self._AvailableMessageIDs = NewAvailableIDs
  self._AvailableMessageSet = NewAvailableSet
  self._History = NewHistory
  self:_RemoveUnavailableCompositionSlots()
  self:_ReconcilePendingPublishFromHistory(true)
  self:_SyncNPCFlowFilter()
  self:_FinishInitialDataWaiting()
  self.OnMessageDataUpdatedDelegate:Broadcast("full", 0)
  if OldPeriodID ~= self._Config.InvalidID and NewPeriodID ~= OldPeriodID then
    self.OnPeriodChangedDelegate:Broadcast(OldPeriodID, NewPeriodID)
  end
end

function s_CSM_N_Newspaper:OnMessageAddNtf(Msg)
  local MessageID = type(Msg) == "table" and Msg.message_id or self._Config.InvalidID
  if not IsPositiveInteger(MessageID) or self._AvailableMessageSet[MessageID] then
    return
  end
  self._AvailableMessageSet[MessageID] = true
  self._AvailableMessageIDs[#self._AvailableMessageIDs + 1] = MessageID
  self.OnMessageDataUpdatedDelegate:Broadcast("message_add", 0)
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  if not ItemsidePanelModule then
    _SP.Logger.LogWarn("[Newspaper] OnMessageAddNtf ItemsidePanel is unavailable for message ID %s", tostring(MessageID))
    return
  end
  ItemsidePanelModule:PushNewSideTip({
    {
      id = MessageID,
      TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.NewspaperMessage,
      Num = 1
    }
  })
end

function s_CSM_N_Newspaper:OnPublishRsp(Msg)
  local Result = type(Msg) == "table" and Msg.result or -1
  if 0 ~= Result then
    self:_LogServerError("OnPublishRsp", Result)
    self.OnPublishResultDelegate:Broadcast(false, Result, nil, nil)
    self._bFullDataRequestPending = false
    self:RequestAllData()
    return
  end
  local Issue = type(Msg) == "table" and Msg.issue or nil
  if not IsValidIssueArchive(Issue, self._Config.SlotCount) then
    _SP.Logger.LogWarn("[Newspaper] Publish succeeded without a valid archived issue; requesting full data")
    self.OnPublishResultDelegate:Broadcast(false, Result, nil, "invalid_issue")
    self._bFullDataRequestPending = false
    self:RequestAllData()
    return
  end
  local IssueCopy = _SP.DeepCopyTable(Issue, {})
  self:_UpsertHistoryIssue(IssueCopy)
  self:_RemoveAvailableMessageIDs(IssueCopy.message_ids or {})
  self:_ReconcilePendingPublishFromHistory()
  self:_RemoveUnavailableCompositionSlots()
  self:_SyncNPCFlowFilter()
  self.OnMessageDataUpdatedDelegate:Broadcast("publish", 0)
  if IssueCopy.period_id ~= self._PeriodID then
    self:RequestAllData()
  end
end

function s_CSM_N_Newspaper:_LogServerError(Context, Result)
  local ErrorMessage = _SP.NetWork:GetErrorMessage(Result)
  _SP.Logger.LogWarn("[Newspaper] %s failed: result=%s, message=%s", tostring(Context), tostring(Result), tostring(ErrorMessage))
end

function s_CSM_N_Newspaper:BeginComposition()
  if self._bPublishPending or self._PendingPublishPayload ~= nil then
    return false, "publish_pending"
  end
  self._Slots = MakeEmptySlots(self._Config)
  self._bCompositionActive = true
  self.OnCompositionChangedDelegate:Broadcast(_SP.DeepCopyTable(self._Slots, {}))
  return true
end

function s_CSM_N_Newspaper:PlaceMessage(Slot, MessageID)
  if not self._bCompositionActive then
    return false, "composition_not_active"
  end
  if not self:_IsValidSlot(Slot) then
    return false, "invalid_slot"
  end
  if self._Slots[Slot] ~= self._Config.EmptyMessageID then
    return false, "slot_occupied"
  end
  local bCanUse, Error = self:_CanUseMessage(MessageID, nil)
  if not bCanUse then
    return false, Error
  end
  self._Slots[Slot] = MessageID
  self:_BroadcastCompositionChanged()
  local Comment, CommentError = self:_GetCommentForMessage(MessageID)
  self.OnCommentResultDelegate:Broadcast(Slot, MessageID, Comment, CommentError)
  return true, Comment
end

function s_CSM_N_Newspaper:ReplaceMessage(Slot, MessageID)
  if not self._bCompositionActive then
    return false, "composition_not_active"
  end
  if not self:_IsValidSlot(Slot) then
    return false, "invalid_slot"
  end
  if self._Slots[Slot] == self._Config.EmptyMessageID then
    return false, "slot_empty"
  end
  if self._Slots[Slot] == MessageID then
    return false, "same_message"
  end
  local bCanUse, Error = self:_CanUseMessage(MessageID, Slot)
  if not bCanUse then
    return false, Error
  end
  self._Slots[Slot] = MessageID
  self:_BroadcastCompositionChanged()
  local Comment, CommentError = self:_GetCommentForMessage(MessageID)
  self.OnCommentResultDelegate:Broadcast(Slot, MessageID, Comment, CommentError)
  return true, Comment
end

function s_CSM_N_Newspaper:RemoveMessage(Slot)
  if not self._bCompositionActive then
    return false, "composition_not_active"
  end
  if not self:_IsValidSlot(Slot) then
    return false, "invalid_slot"
  end
  if self._Slots[Slot] == self._Config.EmptyMessageID then
    return false, "slot_empty"
  end
  self._Slots[Slot] = self._Config.EmptyMessageID
  self:_BroadcastCompositionChanged()
  return true
end

function s_CSM_N_Newspaper:SwapMessageSlots(FirstSlot, SecondSlot)
  if not self._bCompositionActive then
    return false, "composition_not_active"
  end
  if not self:_IsValidSlot(FirstSlot) or not self:_IsValidSlot(SecondSlot) then
    return false, "invalid_slot"
  end
  if FirstSlot == SecondSlot then
    return false, "same_slot"
  end
  self._Slots[FirstSlot], self._Slots[SecondSlot] = self._Slots[SecondSlot], self._Slots[FirstSlot]
  self:_BroadcastCompositionChanged()
  return true
end

function s_CSM_N_Newspaper:EndComposition()
  local bChanged = self._bCompositionActive
  for Slot = 1, self._Config.SlotCount do
    if self._Slots[Slot] ~= self._Config.EmptyMessageID then
      bChanged = true
    end
    self._Slots[Slot] = self._Config.EmptyMessageID
  end
  self._bCompositionActive = false
  if bChanged and self.OnCompositionChangedDelegate ~= nil then
    self.OnCompositionChangedDelegate:Broadcast(_SP.DeepCopyTable(self._Slots, {}))
  end
end

function s_CSM_N_Newspaper:_IsValidSlot(Slot)
  return type(Slot) == "number" and Slot >= 1 and Slot <= self._Config.SlotCount and 0 == Slot % 1
end

function s_CSM_N_Newspaper:_CanUseMessage(MessageID, ExcludedSlot)
  if not IsPositiveInteger(MessageID) then
    return false, "invalid_message_id"
  end
  if not self._AvailableMessageSet[MessageID] then
    return false, "message_unavailable"
  end
  if self._Data:GetMessageConfig(MessageID) == nil then
    return false, "message_config_missing"
  end
  for Slot = 1, self._Config.SlotCount do
    if Slot ~= ExcludedSlot and self._Slots[Slot] == MessageID then
      return false, "duplicate_message"
    end
  end
  return true
end

function s_CSM_N_Newspaper:_BroadcastCompositionChanged()
  self.OnCompositionChangedDelegate:Broadcast(_SP.DeepCopyTable(self._Slots, {}))
end

function s_CSM_N_Newspaper:_RemoveUnavailableCompositionSlots()
  local bChanged = false
  for Slot = 1, self._Config.SlotCount do
    local MessageID = self._Slots[Slot]
    if MessageID ~= self._Config.EmptyMessageID and not self._AvailableMessageSet[MessageID] then
      self._Slots[Slot] = self._Config.EmptyMessageID
      bChanged = true
    end
  end
  if bChanged then
    self:_BroadcastCompositionChanged()
  end
end

function s_CSM_N_Newspaper:_GetCommentForMessage(MessageID)
  local MessageTags = self._Data:GetOrderedMessageTags(MessageID)
  if 0 == #MessageTags then
    return nil, "message_tag_config_missing"
  end
  local TagCounts = {}
  for Slot = 1, self._Config.SlotCount do
    local SlotMessageID = self._Slots[Slot]
    if SlotMessageID ~= self._Config.EmptyMessageID then
      local SlotTags = self._Data:GetOrderedMessageTags(SlotMessageID)
      local SeenInMessage = {}
      for _, TagID in ipairs(SlotTags) do
        if not SeenInMessage[TagID] then
          SeenInMessage[TagID] = true
          TagCounts[TagID] = (TagCounts[TagID] or 0) + 1
        end
      end
    end
  end
  local CommentLevel = _SP.DataManager.DataEnumTypeConfig.NewspaperCommentLevel
  for _, TagID in ipairs(MessageTags) do
    if (TagCounts[TagID] or 0) >= self._Config.Comment.HighLevelMinMessageCount then
      local Comment = self._Data:GetGreenCommentConfig(TagID, CommentLevel.Level3)
      if nil ~= Comment then
        return _SP.DeepCopyTable(Comment, {})
      end
      return nil, "level3_comment_config_missing"
    end
  end
  local Comment = self._Data:GetGreenCommentConfig(MessageTags[self._Config.PrimaryTagIndex], CommentLevel.Level1)
  if nil ~= Comment then
    return _SP.DeepCopyTable(Comment, {})
  end
  return nil, "level1_comment_config_missing"
end

function s_CSM_N_Newspaper:Publish(bSkipConfigValidation)
  if self._PendingPublishPayload ~= nil then
    return false, "publish_pending"
  end
  if not self._bCompositionActive then
    return false, "composition_not_active"
  end
  if self._bFullDataRequestPending then
    return false, "data_sync_pending"
  end
  for Slot = 1, self._Config.SlotCount do
    local MessageID = self._Slots[Slot]
    if MessageID == self._Config.EmptyMessageID then
      return false, "composition_incomplete"
    end
    local bCanUse, Error = self:_CanUseMessage(MessageID, Slot)
    if not bCanUse then
      return false, Error
    end
  end
  if not bSkipConfigValidation and not self._Data:IsConfigValid() then
    return false, "newspaper_config_invalid"
  end
  local FeedbackIDs, FeedbackError = self:_DrawPublicationFeedbackIDs()
  if nil == FeedbackIDs then
    _SP.Logger.LogWarn("[Newspaper] Cannot prepare publication feedback: %s", tostring(FeedbackError))
    return false, FeedbackError
  end
  local MessageIDs = _SP.DeepCopyTable(self._Slots, {})
  self._PendingPublishPayload = {message_ids = MessageIDs, feedback_config_ids = FeedbackIDs}
  self._bPublishPending = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NEWSPAPER_PUBLISH_REQ, _SP.DeepCopyTable(self._PendingPublishPayload, {}), false)
  return true
end

function s_CSM_N_Newspaper:_DrawPublicationFeedbackIDs()
  local FeedbackConfig = self._Config.Feedback
  local UniqueTags = {}
  local SeenTags = {}
  for Slot = 1, self._Config.SlotCount do
    local MessageTags = self._Data:GetOrderedMessageTags(self._Slots[Slot])
    for _, TagID in ipairs(MessageTags) do
      if self._Data:GetTagConfig(TagID) ~= nil and not SeenTags[TagID] then
        SeenTags[TagID] = true
        UniqueTags[#UniqueTags + 1] = TagID
      end
    end
  end
  if 0 == #UniqueTags then
    return nil, "no_valid_tag"
  end
  local UsedTextIDs = {}
  local SelectedRows = {}
  if #UniqueTags >= FeedbackConfig.TagFeedbackCount then
    for _ = 1, FeedbackConfig.TagFeedbackCount do
      local SelectedTagIndex = math.random(1, #UniqueTags)
      local SelectedTag = table.remove(UniqueTags, SelectedTagIndex)
      local Row = self:_DrawWeightedFeedback(self._Data:GetFeedbackPool(SelectedTag), UsedTextIDs)
      if nil == Row then
        return nil, "tag_feedback_pool_insufficient"
      end
      SelectedRows[#SelectedRows + 1] = Row
    end
  else
    local TagPool = self._Data:GetFeedbackPool(UniqueTags[1])
    for _ = 1, FeedbackConfig.TagFeedbackCount do
      local Row = self:_DrawWeightedFeedback(TagPool, UsedTextIDs)
      if nil == Row then
        return nil, "tag_feedback_pool_insufficient"
      end
      SelectedRows[#SelectedRows + 1] = Row
    end
  end
  local GeneralPool = self._Data:GetFeedbackPool(FeedbackConfig.GeneralTagID)
  for _ = 1, FeedbackConfig.GeneralFeedbackCount do
    local Row = self:_DrawWeightedFeedback(GeneralPool, UsedTextIDs)
    if nil == Row then
      return nil, "general_feedback_pool_insufficient"
    end
    SelectedRows[#SelectedRows + 1] = Row
  end
  for Index = #SelectedRows, 2, -1 do
    local SwapIndex = math.random(1, Index)
    SelectedRows[Index], SelectedRows[SwapIndex] = SelectedRows[SwapIndex], SelectedRows[Index]
  end
  local FeedbackIDs = {}
  for Index = 1, self._Config.SlotCount do
    FeedbackIDs[Index] = SelectedRows[Index].ID
  end
  return FeedbackIDs
end

function s_CSM_N_Newspaper:_DrawWeightedFeedback(Pool, UsedTextIDs)
  local TotalWeight = 0
  for _, Row in ipairs(Pool) do
    if type(Row.Text) == "number" and Row.Text > 0 and "number" == type(Row.Weight) and Row.Weight > 0 and not UsedTextIDs[Row.Text] then
      TotalWeight = TotalWeight + Row.Weight
    end
  end
  if TotalWeight <= 0 then
    return nil
  end
  local RandomWeight = math.random(1, TotalWeight)
  local AccumulatedWeight = 0
  for _, Row in ipairs(Pool) do
    if type(Row.Text) == "number" and Row.Text > 0 and "number" == type(Row.Weight) and Row.Weight > 0 and not UsedTextIDs[Row.Text] then
      AccumulatedWeight = AccumulatedWeight + Row.Weight
      if RandomWeight <= AccumulatedWeight then
        UsedTextIDs[Row.Text] = true
        return Row
      end
    end
  end
  return nil
end

function s_CSM_N_Newspaper:_UpsertHistoryIssue(Issue)
  local PeriodID = Issue.period_id or self._Config.InvalidID
  for Index, ExistingIssue in ipairs(self._History) do
    if type(ExistingIssue) == "table" and ExistingIssue.period_id == PeriodID then
      self._History[Index] = _SP.DeepCopyTable(Issue, {})
      return
    end
  end
  for Index = #self._History, 1, -1 do
    self._History[Index + 1] = self._History[Index]
  end
  self._History[1] = _SP.DeepCopyTable(Issue, {})
end

function s_CSM_N_Newspaper:_RemoveAvailableMessageIDs(MessageIDs)
  if type(MessageIDs) ~= "table" then
    return
  end
  local RemoveSet = {}
  for _, MessageID in ipairs(MessageIDs) do
    RemoveSet[MessageID] = true
    self._AvailableMessageSet[MessageID] = nil
  end
  local RemainingIDs = {}
  for _, MessageID in ipairs(self._AvailableMessageIDs) do
    if not RemoveSet[MessageID] then
      RemainingIDs[#RemainingIDs + 1] = MessageID
    end
  end
  self._AvailableMessageIDs = RemainingIDs
end

function s_CSM_N_Newspaper:_ReconcilePendingPublishFromHistory(bFromFullData)
  local Pending = self._PendingPublishPayload
  if nil == Pending then
    return
  end
  local PendingIDs = Pending.message_ids or {}
  for _, Issue in ipairs(self._History) do
    if type(Issue) == "table" then
      local IssueIDs = Issue.message_ids or {}
      local IssueFeedbackIDs = Issue.feedback_config_ids or {}
      local PendingFeedbackIDs = Pending.feedback_config_ids or {}
      local SlotCount = self._Config.SlotCount
      local bMatches = IsValidIDList(PendingIDs, SlotCount) and IsValidIDList(PendingFeedbackIDs, SlotCount) and IsValidIDList(IssueIDs, SlotCount) and IsValidIDList(IssueFeedbackIDs, SlotCount)
      if bMatches then
        for Index = 1, SlotCount do
          if PendingIDs[Index] ~= IssueIDs[Index] or PendingFeedbackIDs[Index] ~= IssueFeedbackIDs[Index] then
            bMatches = false
            break
          end
        end
      end
      if bMatches then
        self._PendingPublishPayload = nil
        self._bPublishPending = false
        self:EndComposition()
        local IssueView = self._Data:BuildIssueView(Issue)
        self.OnPublishResultDelegate:Broadcast(true, 0, IssueView, nil)
        return
      end
    end
  end
  if not bFromFullData or not IsValidIDList(PendingIDs, self._Config.SlotCount) then
    return
  end
  for _, MessageID in ipairs(PendingIDs) do
    if not self._AvailableMessageSet[MessageID] then
      return
    end
  end
  self._PendingPublishPayload = nil
  self._bPublishPending = false
  self._Slots = _SP.DeepCopyTable(PendingIDs, {})
  self._bCompositionActive = true
  self:_BroadcastCompositionChanged()
end

function s_CSM_N_Newspaper:_IsCachedPeriodExpired(ServerTimestamp)
  local EndTimestamp = self:GetPeriodEndTimestamp(self._PeriodID)
  if nil == EndTimestamp then
    return false
  end
  if nil == ServerTimestamp then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      return nil
    end
    _, ServerTimestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  if nil == ServerTimestamp then
    return nil
  end
  return EndTimestamp <= ServerTimestamp
end

function s_CSM_N_Newspaper:_GetCurrentPeriodPublishedNPCID(ServerTimestamp)
  if self:_IsCachedPeriodExpired(ServerTimestamp) ~= false then
    return nil
  end
  for _, Issue in ipairs(self._History) do
    if IsValidIssueArchive(Issue, self._Config.SlotCount) and Issue.period_id == self._PeriodID then
      local MainMessageID = Issue.message_ids[self._Config.MainSlotIndex]
      local Tags = self._Data:GetOrderedMessageTags(MainMessageID)
      local MainTagID = Tags[self._Config.PrimaryTagIndex]
      local TagConfig = self._Data:GetTagConfig(MainTagID)
      local NPCID = nil ~= TagConfig and TagConfig.NpcId or nil
      if not IsPositiveInteger(NPCID) then
        _SP.Logger.LogWarn("[Newspaper] Current issue period %s has no valid main TAG NPC ID", tostring(Issue.period_id))
        return nil
      end
      return NPCID
    end
  end
  return nil
end

function s_CSM_N_Newspaper:_SyncNPCFlowFilter(ServerTimestamp, Source)
  local bExpired = self:_IsCachedPeriodExpired(ServerTimestamp)
  local NPCID = false == bExpired and self:_GetCurrentPeriodPublishedNPCID(ServerTimestamp) or nil
  local NPCIDs = nil ~= NPCID and {NPCID} or {}
  if not self:_UpdateNPCFlowFilter(NPCIDs, Source or "business", ServerTimestamp) then
    return false
  end
  self._bExpiredNPCFlowCleared = true == bExpired
  self._bNPCFlowNeedsTimeSync = nil == bExpired
  self._NextNPCFlowRetryTimestamp = nil
  return true
end

function s_CSM_N_Newspaper:_UpdateNPCFlowFilter(NPCIDs, Source, ServerTimestamp)
  if nil == ServerTimestamp and _SP.GameTimeClockSystem:IsServerTimeValid() then
    local _, Timestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    ServerTimestamp = Timestamp
  end
  local SyncInfo = {
    PeriodID = self._PeriodID,
    NPCIDs = _SP.DeepCopyTable(NPCIDs, {}),
    Source = Source,
    ServerTimestamp = ServerTimestamp,
    bSuccess = false
  }
  self._LastNPCFlowSyncInfo = SyncInfo
  local InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
  if nil == InstanceSystemModule then
    SyncInfo.Error = "instance_system_unavailable"
    _SP.Logger.LogWarn("[Newspaper] Cannot update NPC flow: InstanceSystemModule is unavailable")
    return false
  end
  if not InstanceSystemModule:UpdateExternalFilterInfo(UE.ESPLEExternalFilterType.Newspaper, NPCIDs) then
    SyncInfo.Error = "update_failed"
    _SP.Logger.LogWarn("[Newspaper] Failed to update NPC flow for period %s", tostring(self._PeriodID))
    return false
  end
  SyncInfo.bSuccess = true
  return true
end

function s_CSM_N_Newspaper:GetPeriodID()
  return self._PeriodID
end

function s_CSM_N_Newspaper:GetPeriodEndTimestamp(PeriodID)
  if not IsPositiveInteger(PeriodID) then
    return nil
  end
  if not self._bPeriodConfigLoaded then
    self._bPeriodConfigValid = false
    self._PeriodDurationSeconds = nil
    if not self:_LoadPeriodConfig() then
      return nil
    end
  end
  if not self._bPeriodConfigValid or not IsPositiveInteger(self._PeriodStartTimestamp) then
    return nil
  end
  return self._PeriodStartTimestamp + PeriodID * self._PeriodDurationSeconds
end

function s_CSM_N_Newspaper:GetCurrentPeriodCountdown()
  local EndTimestamp = self:GetPeriodEndTimestamp(self._PeriodID)
  if nil == EndTimestamp or not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return nil
  end
  local _, ServerTimestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == ServerTimestamp then
    return nil
  end
  return math.max(0, math.ceil(EndTimestamp - ServerTimestamp))
end

function s_CSM_N_Newspaper:GetAvailableMessageIDs()
  return _SP.DeepCopyTable(self._AvailableMessageIDs, {})
end

function s_CSM_N_Newspaper:GetAvailableMessages()
  local Result = {}
  for _, MessageID in ipairs(self._AvailableMessageIDs) do
    local DisplayData = self._Data:BuildMessageDisplayData(MessageID)
    if nil ~= DisplayData then
      Result[#Result + 1] = {
        ID = MessageID,
        Config = DisplayData.Config,
        SourceConfig = DisplayData.SourceConfig
      }
    else
      _SP.Logger.LogWarn("[Newspaper] Available message ID %s has no current client config", tostring(MessageID))
    end
  end
  return Result
end

function s_CSM_N_Newspaper:GetMessagePicSlots()
  return self._Data:GetMessagePicSlots()
end

function s_CSM_N_Newspaper:GetPublishRewardID()
  local Raw = self._Data ~= nil and self._Data:GetPublicConstValue(self._Config.RewardIdKey) or nil
  local Value = tonumber(Raw)
  if nil == Value or Value <= 0 then
    return nil
  end
  return math.floor(Value)
end

function s_CSM_N_Newspaper:GetGreenBubbleDuration()
  local Raw = self._Data ~= nil and self._Data:GetClientConstValue(self._Config.GreenBubbleDurationKey) or nil
  local Value = tonumber(Raw)
  if nil == Value or Value < 0 then
    if not self._bWarnedGreenBubbleDuration then
      self._bWarnedGreenBubbleDuration = true
      _SP.Logger.LogWarn("[Newspaper] %s key %s is missing or invalid, use %s", self._Config.Tables.ClientConst, tostring(self._Config.GreenBubbleDurationKey), tostring(self._Config.DefaultGreenBubbleDuration))
    end
    return self._Config.DefaultGreenBubbleDuration
  end
  return Value
end

function s_CSM_N_Newspaper:GetGreenAvatarPath()
  local Raw = self._Data ~= nil and self._Data:GetClientConstValue(self._Config.GreenAvatarPathKey) or nil
  if type(Raw) ~= "string" or "" == Raw then
    if not self._bWarnedGreenAvatarPath then
      self._bWarnedGreenAvatarPath = true
      _SP.Logger.LogWarn("[Newspaper] %s key %s is missing or invalid", self._Config.Tables.ClientConst, tostring(self._Config.GreenAvatarPathKey))
    end
    return nil
  end
  return Raw
end

function s_CSM_N_Newspaper:GetPublishNpcAvatarPath(Index)
  local Key
  if 1 == Index then
    Key = self._Config.PublishNpcAvatar1PathKey
  elseif 2 == Index then
    Key = self._Config.PublishNpcAvatar2PathKey
  elseif 3 == Index then
    Key = self._Config.PublishNpcAvatar3PathKey
  elseif 4 == Index then
    Key = self._Config.PublishNpcAvatar4PathKey
  end
  local Raw = self._Data ~= nil and nil ~= Key and self._Data:GetClientConstValue(Key) or nil
  if type(Raw) ~= "string" or "" == Raw then
    self._bWarnedPublishNpcAvatarPath = self._bWarnedPublishNpcAvatarPath or {}
    if nil ~= Key and not self._bWarnedPublishNpcAvatarPath[Index] then
      self._bWarnedPublishNpcAvatarPath[Index] = true
      _SP.Logger.LogWarn("[Newspaper] %s key %s is missing or invalid", self._Config.Tables.ClientConst, tostring(Key))
    end
    return nil
  end
  return Raw
end

function s_CSM_N_Newspaper:GetSlotComposition()
  return _SP.DeepCopyTable(self._Slots, {})
end

function s_CSM_N_Newspaper:IsCompositionActive()
  return self._bCompositionActive == true
end

function s_CSM_N_Newspaper:GetMessageConfig(MessageID)
  return self._Data:BuildMessageConfig(MessageID)
end

function s_CSM_N_Newspaper:GetMessageDisplayData(MessageID, Slot)
  return self._Data:BuildMessageDisplayData(MessageID, Slot)
end

function s_CSM_N_Newspaper:GetTagConfig(TagID)
  local Config = self._Data:GetTagConfig(TagID)
  return nil ~= Config and _SP.DeepCopyTable(Config, {}) or nil
end

function s_CSM_N_Newspaper:GetCommentResultForMessage(MessageID)
  local Comment = self:_GetCommentForMessage(MessageID)
  return Comment
end

function s_CSM_N_Newspaper:GetHistory()
  local Result = {}
  for _, Issue in ipairs(self._History) do
    local IssueView = self._Data:BuildIssueView(Issue)
    if not IssueView.bValid then
      _SP.Logger.LogWarn("[Newspaper] History issue period %s references missing current config", tostring(IssueView.PeriodID))
    end
    Result[#Result + 1] = IssueView
  end
  return Result
end

function s_CSM_N_Newspaper:GetPublicationState()
  local bPublished = false
  for _, Issue in ipairs(self._History) do
    if Issue.period_id == self._PeriodID then
      bPublished = true
      break
    end
  end
  return {
    PeriodID = self._PeriodID,
    bPublished = bPublished,
    bPublishing = self._bPublishPending
  }
end

function s_CSM_N_Newspaper:GetCompositionMainTagNpcID()
  local MainMessageID = self._Slots[self._Config.MainSlotIndex]
  if nil == MainMessageID or MainMessageID == self._Config.EmptyMessageID then
    return self._Config.InvalidID, self._Config.InvalidID
  end
  local Tags = self._Data:GetOrderedMessageTags(MainMessageID)
  local MainTagID = Tags[self._Config.PrimaryTagIndex] or self._Config.InvalidID
  local TagConfig = self._Data:GetTagConfig(MainTagID)
  return MainTagID, nil ~= TagConfig and TagConfig.NpcId or self._Config.InvalidID
end

function s_CSM_N_Newspaper:GetConfigValidationResult()
  return self._Data:IsConfigValid(), self._Data:GetConfigValidationErrors()
end

function s_CSM_N_Newspaper:GM_DumpState()
  local PublicationState = self:GetPublicationState()
  _SP.Logger.LogFormat("[Newspaper][GM] PeriodID=%s StartTimestamp=%s Published=%s Publishing=%s FullDataPending=%s CompositionActive=%s Slots=%s", tostring(PublicationState.PeriodID), tostring(self._PeriodStartTimestamp), tostring(PublicationState.bPublished), tostring(PublicationState.bPublishing), tostring(self._bFullDataRequestPending), tostring(self._bCompositionActive), _SP.TableToString(self._Slots))
  _SP.Logger.LogFormat("[Newspaper][GM] AvailableMessageIDs=%s", _SP.TableToString(self._AvailableMessageIDs))
  _SP.Logger.LogFormat("[Newspaper][GM] HistoryCount=%d", #self._History)
  for Index, Issue in ipairs(self._History) do
    _SP.Logger.LogFormat("[Newspaper][GM] History[%d] PeriodID=%s MessageIDs=%s FeedbackConfigIDs=%s", Index, tostring(Issue.period_id), _SP.TableToString(Issue.message_ids), _SP.TableToString(Issue.feedback_config_ids))
  end
  self:GM_ValidateConfig()
  return PublicationState
end

function s_CSM_N_Newspaper:GM_InspectHistory(HistoryIndexStr)
  local HistoryIndex = tonumber(HistoryIndexStr)
  if nil == HistoryIndex or HistoryIndex < 1 or 0 ~= HistoryIndex % 1 then
    _SP.Logger.LogWarn("[Newspaper][GM] Invalid history index: %s", tostring(HistoryIndexStr))
    return false
  end
  local Issue = self._History[HistoryIndex]
  if type(Issue) ~= "table" then
    _SP.Logger.LogWarn("[Newspaper][GM] History[%d] does not exist", HistoryIndex)
    return false
  end
  local IssueView = self._Data:BuildIssueView(Issue)
  _SP.Logger.LogFormat("[Newspaper][GM] History[%d] Archive=%s", HistoryIndex, _SP.TableToString(Issue))
  _SP.Logger.LogFormat("[Newspaper][GM] History[%d] ResolvedView=%s", HistoryIndex, _SP.TableToString(IssueView))
  return IssueView.bValid, IssueView
end

function s_CSM_N_Newspaper:GM_ValidateConfig()
  local bValid, Errors = self:GetConfigValidationResult()
  _SP.Logger.LogFormat("[Newspaper][GM] ConfigValid=%s ErrorCount=%d", tostring(bValid), #Errors)
  for Index, Error in ipairs(Errors) do
    _SP.Logger.LogWarn("[Newspaper][GM] ConfigError[%d]: %s", Index, tostring(Error))
  end
  return bValid, Errors
end

function s_CSM_N_Newspaper:GM_RequestAllData()
  local bRequested = self:RequestAllData()
  _SP.Logger.LogFormat("[Newspaper][GM] RequestAllData accepted=%s", tostring(bRequested))
  return bRequested
end

function s_CSM_N_Newspaper:GM_InspectNPCFlow()
  local ServerTimestamp
  if _SP.GameTimeClockSystem:IsServerTimeValid() then
    local _, Timestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    ServerTimestamp = Timestamp
  end
  local Info = {
    FilterType = "Newspaper",
    PeriodID = self._PeriodID,
    StartTimestamp = self._PeriodStartTimestamp,
    EndTimestamp = self:GetPeriodEndTimestamp(self._PeriodID),
    ServerTimestamp = ServerTimestamp,
    bFullDataPending = self._bFullDataRequestPending,
    bPublished = false
  }
  for _, Issue in ipairs(self._History) do
    if IsValidIssueArchive(Issue, self._Config.SlotCount) and Issue.period_id == self._PeriodID then
      Info.bPublished = true
      Info.MainMessageID = Issue.message_ids[self._Config.MainSlotIndex]
      local Tags = self._Data:GetOrderedMessageTags(Info.MainMessageID)
      Info.MainTagID = Tags[self._Config.PrimaryTagIndex]
      local TagConfig = self._Data:GetTagConfig(Info.MainTagID)
      Info.ConfiguredNPCID = nil ~= TagConfig and TagConfig.NpcId or nil
      break
    end
  end
  Info.ExpectedNPCID = self:_GetCurrentPeriodPublishedNPCID(ServerTimestamp)
  Info.ExpectedFilterIDs = nil ~= Info.ExpectedNPCID and {
    Info.ExpectedNPCID
  } or {}
  local bExpired = self:_IsCachedPeriodExpired(ServerTimestamp)
  Info.bServerTimeValid = nil ~= ServerTimestamp
  Info.bPeriodExpired = bExpired
  if self._PeriodID == self._Config.InvalidID then
    Info.SelectionState = "data_not_ready"
  elseif Info.EndTimestamp == nil then
    Info.SelectionState = "period_time_not_ready"
  elseif nil == bExpired then
    Info.SelectionState = "server_time_not_ready"
  elseif bExpired then
    Info.SelectionState = "period_expired"
  elseif not Info.bPublished then
    Info.SelectionState = "current_period_unpublished"
  elseif nil == Info.ExpectedNPCID then
    Info.SelectionState = "invalid_npc_config"
  else
    Info.SelectionState = "ready"
  end
  _SP.Logger.LogFormat("[Newspaper][GM][NPCFlow] Selection=%s", _SP.TableToString(Info))
  Info.LastSubmission = nil ~= self._LastNPCFlowSyncInfo and _SP.DeepCopyTable(self._LastNPCFlowSyncInfo, {}) or nil
  _SP.Logger.LogFormat("[Newspaper][GM][NPCFlow] LastSubmission=%s (interface result, not NPC load completion)", nil ~= Info.LastSubmission and _SP.TableToString(Info.LastSubmission) or "none")
  if nil ~= Info.LastSubmission then
    Info.bLastSubmissionMatchesExpected = true == Info.LastSubmission.bSuccess and Info.LastSubmission.PeriodID == Info.PeriodID and #Info.LastSubmission.NPCIDs == #Info.ExpectedFilterIDs and Info.LastSubmission.NPCIDs[1] == Info.ExpectedFilterIDs[1]
  end
  _SP.Logger.LogFormat("[Newspaper][GM][NPCFlow] LastSubmissionMatchesExpected=%s (submission only, not live filter or entity state)", tostring(Info.bLastSubmissionMatchesExpected))
  _SP.Logger.Log("[Newspaper][GM][NPCFlow] Use clear/refresh to compare the NPC in scene; streaming distance, environment and scene conditions still apply")
  return Info
end

function s_CSM_N_Newspaper:GM_RefreshNPCFlow()
  local bSuccess = self:_SyncNPCFlowFilter(nil, "gm_refresh")
  _SP.Logger.LogFormat("[Newspaper][GM][NPCFlow] Refresh accepted=%s; observe the NPC in scene after streaming updates", tostring(bSuccess))
  self:GM_InspectNPCFlow()
  return bSuccess
end

function s_CSM_N_Newspaper:GM_ClearNPCFlow()
  local bSuccess = self:_UpdateNPCFlowFilter({}, "gm_clear")
  _SP.Logger.LogFormat("[Newspaper][GM][NPCFlow] Clear accepted=%s; archives unchanged, later business sync restores the current selection", tostring(bSuccess))
  self:GM_InspectNPCFlow()
  return bSuccess
end

function s_CSM_N_Newspaper:GM_PutMessage(SlotStr, MessageIDStr)
  local Slot = tonumber(SlotStr)
  local MessageID = tonumber(MessageIDStr)
  if not self:_IsValidSlot(Slot) or not IsPositiveInteger(MessageID) then
    _SP.Logger.LogWarn("[Newspaper][GM] Invalid slot or message ID: slot=%s messageID=%s", tostring(SlotStr), tostring(MessageIDStr))
    return false, "invalid_slot_or_message_id"
  end
  if self._bPublishPending or self._PendingPublishPayload ~= nil then
    _SP.Logger.LogWarn("[Newspaper][GM] Cannot edit composition while publication is pending")
    return false, "publish_pending"
  end
  local bCanUse, UseError = self:_CanUseMessage(MessageID, Slot)
  if not bCanUse then
    _SP.Logger.LogWarn("[Newspaper][GM] Cannot use message %d: %s", MessageID, tostring(UseError))
    return false, UseError
  end
  if not self._bCompositionActive then
    local bBegan, BeginError = self:BeginComposition()
    if not bBegan then
      _SP.Logger.LogWarn("[Newspaper][GM] BeginComposition failed: %s", tostring(BeginError))
      return false, BeginError
    end
  end
  local bSuccess, Result
  if self._Slots[Slot] == self._Config.EmptyMessageID then
    bSuccess, Result = self:PlaceMessage(Slot, MessageID)
  else
    bSuccess, Result = self:ReplaceMessage(Slot, MessageID)
  end
  if bSuccess then
    local ResultText = type(Result) == "table" and _SP.TableToString(Result) or tostring(Result)
    _SP.Logger.LogFormat("[Newspaper][GM] PutMessage succeeded: slot=%d messageID=%d result=%s", Slot, MessageID, ResultText)
  else
    _SP.Logger.LogWarn("[Newspaper][GM] PutMessage failed: slot=%d messageID=%d error=%s", Slot, MessageID, tostring(Result))
  end
  return bSuccess, Result
end

function s_CSM_N_Newspaper:GM_PublishRandom()
  if self._bPublishPending or self._PendingPublishPayload ~= nil then
    _SP.Logger.LogWarn("[Newspaper][GM] Cannot publish random messages while publication is pending")
    return false, "publish_pending"
  end
  if self._bFullDataRequestPending or self._PeriodID == self._Config.InvalidID then
    _SP.Logger.LogWarn("[Newspaper][GM] Cannot publish random messages before current period data is ready")
    return false, "data_sync_pending"
  end
  if self:GetPublicationState().bPublished then
    _SP.Logger.LogWarn("[Newspaper][GM] Current period %s is already published", tostring(self._PeriodID))
    return false, "period_already_published"
  end
  local CandidateIDs = {}
  for _, MessageID in ipairs(self._AvailableMessageIDs) do
    if nil ~= self._Data:GetMessageConfig(MessageID) then
      CandidateIDs[#CandidateIDs + 1] = MessageID
    end
  end
  if #CandidateIDs < self._Config.SlotCount then
    _SP.Logger.LogWarn("[Newspaper][GM] Not enough available messages with config: need=%d valid=%d total=%d", self._Config.SlotCount, #CandidateIDs, #self._AvailableMessageIDs)
    return false, "available_messages_insufficient"
  end
  local bBegan, BeginError = self:BeginComposition()
  if not bBegan then
    _SP.Logger.LogWarn("[Newspaper][GM] BeginComposition failed: %s", tostring(BeginError))
    return false, BeginError
  end
  for Slot = 1, self._Config.SlotCount do
    local RandomIndex = math.random(Slot, #CandidateIDs)
    CandidateIDs[Slot], CandidateIDs[RandomIndex] = CandidateIDs[RandomIndex], CandidateIDs[Slot]
    local bPlaced, PlaceError = self:PlaceMessage(Slot, CandidateIDs[Slot])
    if not bPlaced then
      self:EndComposition()
      _SP.Logger.LogWarn("[Newspaper][GM] PlaceMessage failed: slot=%d messageID=%s error=%s", Slot, tostring(CandidateIDs[Slot]), tostring(PlaceError))
      return false, PlaceError
    end
  end
  local MessageIDs = _SP.DeepCopyTable(self._Slots, {})
  local bRequested, PublishError = self:Publish(true)
  if not bRequested then
    self:EndComposition()
    _SP.Logger.LogWarn("[Newspaper][GM] Publish request failed: %s", tostring(PublishError))
    return false, PublishError
  end
  _SP.Logger.LogFormat("[Newspaper][GM] Random publish requested: period=%s messageIDs=%s", tostring(self._PeriodID), _SP.TableToString(MessageIDs))
  return true
end

function s_CSM_N_Newspaper:GM_ClearComposition()
  if self._bPublishPending or self._PendingPublishPayload ~= nil then
    _SP.Logger.LogWarn("[Newspaper][GM] Cannot clear composition while publication is pending")
    return false
  end
  self:EndComposition()
  _SP.Logger.Log("[Newspaper][GM] Local composition cleared")
  return true
end

return s_CSM_N_Newspaper
