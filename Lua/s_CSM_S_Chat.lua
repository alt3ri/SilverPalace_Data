local s_CSM_S_Chat = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
local DEFAULT_TEXT_LENGTH_LIMIT = 100
local DEFAULT_INITIAL_HISTORY_MESSAGE_COUNT = 50
local DEFAULT_HISTORY_PAGE_MESSAGE_COUNT = 20
local DEFAULT_SEND_MESSAGE_COOLDOWN_SECONDS = 0.5
local DEFAULT_PULL_MESSAGE_COOLDOWN_SECONDS = 1
local CHAT_GET_CONVERSATION_LIST_COMMAND = "CS_CHAT_GET_CONV_LIST"
local CHAT_CREATE_CONVERSATION_COMMAND = "CS_CHAT_CREATE_CONV"
local CHAT_DELETE_CONVERSATION_COMMAND = "CS_CHAT_DEL_CONV"
local CHAT_GET_MESSAGE_LIST_COMMAND = "CS_CHAT_GET_MSG_LIST"
local CHAT_SEND_MESSAGE_COMMAND = "CS_CHAT_SEND_MSG"
local CHAT_CLEAR_UNREAD_COMMAND = "CS_CHAT_CLEAR_UNREAD"

local function SortConversationData(left, right)
  if left.LastMessageTime ~= right.LastMessageTime then
    return left.LastMessageTime > right.LastMessageTime
  end
  return left.PeerRoleID < right.PeerRoleID
end

local function ToNonZeroInteger(value)
  local NumberValue = tonumber(value)
  if nil == NumberValue or 0 == NumberValue then
    return nil
  end
  return math.floor(NumberValue)
end

local function RemoveAllDelegate(delegate)
  if nil ~= delegate then
    delegate:RemoveAll()
  end
end

function s_CSM_S_Chat:OnConstruct()
  self:_ResetCaches()
  self:_Mock_ResetServerData()
  self:_ResetConfigDefaults()
  self.bFormalNetworkAvailable = true
  self.bReconnectRecoveryPending = false
  self.OnChatConversationListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChatMessageListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChatCreateConversationResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChatDeleteConversationResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChatHistoryResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChatSendMessageResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._RedDotUIModule = nil
  self._ChatRedDotPeerRoleIDSet = {}
  self.bChatUISystemDisabled = false
  self.SystemHandle = nil
  self.ChatUIEnableHandle = nil
  self.ChatUIDisableHandle = nil
  self._ChatNetHandlerIDList = {
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_GET_CONV_LIST.cmd, self, self.ApplyChatConversationListResponse),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_CREATE_CONV.cmd, self, self._Response_CreateChatConversation),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_DEL_CONV.cmd, self, self.ApplyDeleteChatConversationResponse),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_DEL_CONV_NTF.cmd, self, self.ApplyDeleteChatConversationNotify),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_GET_MSG_LIST.cmd, self, self.ApplyChatMessageListResponse),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_SEND_MSG.cmd, self, self.ApplySendChatMessageResponse),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_MSG_NTF.cmd, self, self.ApplyChatMessageNotify),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHAT_CLEAR_UNREAD.cmd, self, self.ApplyClearChatUnreadResponse),
    _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnFormalNetworkUnavailable),
    _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self._OnFormalNetworkUnavailable),
    _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnFormalNetworkEstablished)
  }
end

function s_CSM_S_Chat:OnInitializeNetworkData()
  if _SP.NetWork:IsNetMode() then
    self:Request_ChatConversationList()
  end
end

function s_CSM_S_Chat:OnInitialize()
  self._TextLengthLimit = self:_ReadChatConstConfig("TextLengthLimit", DEFAULT_TEXT_LENGTH_LIMIT, true, true)
  self._InitialHistoryMessageCount = self:_ReadChatConstConfig("InitialHistoryMessageCount", DEFAULT_INITIAL_HISTORY_MESSAGE_COUNT, true, true)
  self._HistoryPageMessageCount = self:_ReadChatConstConfig("HistoryPageMessageCount", DEFAULT_HISTORY_PAGE_MESSAGE_COUNT, true, true)
  self._SendMessageCooldownSeconds = self:_ReadChatConstConfig("SendMessageCooldownSeconds", DEFAULT_SEND_MESSAGE_COOLDOWN_SECONDS, false, false)
  self._PullMessageCooldownSeconds = self:_ReadChatConstConfig("PullMessageCooldownSeconds", DEFAULT_PULL_MESSAGE_COOLDOWN_SECONDS, false, false)
  self:_LoadChatMuteReasonConfig()
  self:_BindChatUISystemFunctionObserver()
  self._RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if self._RedDotUIModule == nil then
    _SP.Logger.LogWarn("s_CSM_S_Chat:OnInitialize: RedDotUI is unavailable, skip chat unread red-dot binding")
  else
    self:_RefreshChatRedDot()
  end
end

function s_CSM_S_Chat:OnUnInitialize()
  if self.SystemHandle ~= nil then
    if nil ~= self.ChatUIDisableHandle then
      self.SystemHandle:UnRegisterOnSystemFunctionDisable(self.ChatUIDisableHandle)
      self.ChatUIDisableHandle = nil
    end
    if nil ~= self.ChatUIEnableHandle then
      self.SystemHandle:UnRegisterOnSystemFunctionEnable(self.ChatUIEnableHandle)
      self.ChatUIEnableHandle = nil
    end
    self.SystemHandle = nil
  end
  self.bChatUISystemDisabled = false
  self:_ClearChatRedDot()
  self._RedDotUIModule = nil
  for _, HandlerID in ipairs(self._ChatNetHandlerIDList) do
    _SP.NetWork:UnRegisterNetHandler(HandlerID)
  end
  self._ChatNetHandlerIDList = {}
  RemoveAllDelegate(self.OnChatConversationListChanged)
  RemoveAllDelegate(self.OnChatMessageListChanged)
  RemoveAllDelegate(self.OnChatCreateConversationResult)
  RemoveAllDelegate(self.OnChatDeleteConversationResult)
  RemoveAllDelegate(self.OnChatHistoryResult)
  RemoveAllDelegate(self.OnChatSendMessageResult)
  self._RequestSender = nil
  self.bFormalNetworkAvailable = false
  self.bReconnectRecoveryPending = false
  self:_Mock_ResetServerData()
  self:_ResetCaches()
  self._ChatMuteReasonLocIDMap = {}
end

function s_CSM_S_Chat:_OnFormalNetworkUnavailable()
  self.bFormalNetworkAvailable = false
  self.bReconnectRecoveryPending = true
  self._PendingCreatePeerRoleIDList = {}
  self._LastSendRequestTimeMap = {}
  self._LastPullRequestTimeMap = {}
end

function s_CSM_S_Chat:_OnFormalNetworkEstablished()
  self.bFormalNetworkAvailable = true
  if not self.bReconnectRecoveryPending then
    return
  end
  self.bReconnectRecoveryPending = false
  self:Request_ChatConversationList()
end

function s_CSM_S_Chat:_ResetCaches()
  self._ConversationDataMap = {}
  self._ConversationPeerRoleIDList = {}
  self._MessageCacheMap = {}
  self._LastSendRequestTimeMap = {}
  self._LastPullRequestTimeMap = {}
  self._PendingCreatePeerRoleIDList = {}
  self.bConversationListReady = false
end

function s_CSM_S_Chat:_ResetConfigDefaults()
  self._TextLengthLimit = DEFAULT_TEXT_LENGTH_LIMIT
  self._InitialHistoryMessageCount = DEFAULT_INITIAL_HISTORY_MESSAGE_COUNT
  self._HistoryPageMessageCount = DEFAULT_HISTORY_PAGE_MESSAGE_COUNT
  self._SendMessageCooldownSeconds = DEFAULT_SEND_MESSAGE_COOLDOWN_SECONDS
  self._PullMessageCooldownSeconds = DEFAULT_PULL_MESSAGE_COOLDOWN_SECONDS
  self._ChatMuteReasonLocIDMap = {}
end

function s_CSM_S_Chat:_RebuildConversationOrder()
  local ConversationDataList = {}
  for _, ConversationData in pairs(self._ConversationDataMap) do
    ConversationDataList[#ConversationDataList + 1] = ConversationData
  end
  table.sort(ConversationDataList, SortConversationData)
  local PeerRoleIDList = {}
  for _, ConversationData in ipairs(ConversationDataList) do
    PeerRoleIDList[#PeerRoleIDList + 1] = ConversationData.PeerRoleID
  end
  self._ConversationPeerRoleIDList = PeerRoleIDList
end

function s_CSM_S_Chat:_ReplaceConversationList(protocol_list)
  local NewConversationDataMap = {}
  local ConversationDataClass = self.ParentSubModule.SubModuleConfig.ChatConversationDataClass
  for _, ProtocolData in ipairs(protocol_list) do
    local ConversationData = ConversationDataClass.NewFromProtocol(ProtocolData)
    if nil ~= ConversationData then
      NewConversationDataMap[ConversationData.PeerRoleID] = ConversationData
    end
  end
  local NewMessageCacheMap = {}
  local NewLastSendRequestTimeMap = {}
  local NewLastPullRequestTimeMap = {}
  for PeerRoleID, _ in pairs(NewConversationDataMap) do
    if nil ~= self._MessageCacheMap[PeerRoleID] then
      NewMessageCacheMap[PeerRoleID] = self._MessageCacheMap[PeerRoleID]
    end
    if nil ~= self._LastSendRequestTimeMap[PeerRoleID] then
      NewLastSendRequestTimeMap[PeerRoleID] = self._LastSendRequestTimeMap[PeerRoleID]
    end
    if nil ~= self._LastPullRequestTimeMap[PeerRoleID] then
      NewLastPullRequestTimeMap[PeerRoleID] = self._LastPullRequestTimeMap[PeerRoleID]
    end
  end
  self._ConversationDataMap = NewConversationDataMap
  self._MessageCacheMap = NewMessageCacheMap
  self._LastSendRequestTimeMap = NewLastSendRequestTimeMap
  self._LastPullRequestTimeMap = NewLastPullRequestTimeMap
  self:_RebuildConversationOrder()
end

function s_CSM_S_Chat:_UpsertConversation(protocol_data)
  local ConversationDataClass = self.ParentSubModule.SubModuleConfig.ChatConversationDataClass
  local ConversationData = ConversationDataClass.NewFromProtocol(protocol_data)
  if nil == ConversationData then
    return nil
  end
  self._ConversationDataMap[ConversationData.PeerRoleID] = ConversationData
  self:_RebuildConversationOrder()
  return ConversationData
end

function s_CSM_S_Chat:_EnsureConversation(peer_role_id, last_message_time, last_message_seq)
  local ConversationData = self._ConversationDataMap[peer_role_id]
  if nil == ConversationData then
    local ConversationDataClass = self.ParentSubModule.SubModuleConfig.ChatConversationDataClass
    ConversationData = ConversationDataClass.New(peer_role_id)
    if nil == ConversationData then
      return nil
    end
    if nil ~= last_message_seq then
      ConversationData:UpdateLastReadSeq(last_message_seq - 1)
    end
    self._ConversationDataMap[peer_role_id] = ConversationData
  end
  local LastMessageTime = math.max(0, math.floor(tonumber(last_message_time) or 0))
  if LastMessageTime > ConversationData.LastMessageTime then
    ConversationData.LastMessageTime = LastMessageTime
  end
  self:_RebuildConversationOrder()
  return ConversationData
end

function s_CSM_S_Chat:_RemoveConversation(peer_role_id)
  if self._ConversationDataMap[peer_role_id] == nil then
    return false
  end
  self._ConversationDataMap[peer_role_id] = nil
  self._MessageCacheMap[peer_role_id] = nil
  self._LastSendRequestTimeMap[peer_role_id] = nil
  self._LastPullRequestTimeMap[peer_role_id] = nil
  self:_RebuildConversationOrder()
  return true
end

function s_CSM_S_Chat:_GetOrCreateMessageCache(peer_role_id)
  local MessageCache = self._MessageCacheMap[peer_role_id]
  if nil == MessageCache then
    MessageCache = {
      MessageDataMap = {},
      MessageSeqList = {}
    }
    self._MessageCacheMap[peer_role_id] = MessageCache
  end
  return MessageCache
end

function s_CSM_S_Chat:_InsertMessageData(peer_role_id, message_data)
  local MessageCache = self:_GetOrCreateMessageCache(peer_role_id)
  if MessageCache.MessageDataMap[message_data.Seq] ~= nil then
    return false
  end
  MessageCache.MessageDataMap[message_data.Seq] = message_data
  local MessageSeqList = MessageCache.MessageSeqList
  local InsertIndex = #MessageSeqList + 1
  while InsertIndex > 1 and MessageSeqList[InsertIndex - 1] > message_data.Seq do
    MessageSeqList[InsertIndex] = MessageSeqList[InsertIndex - 1]
    InsertIndex = InsertIndex - 1
  end
  MessageSeqList[InsertIndex] = message_data.Seq
  return true
end

function s_CSM_S_Chat:_MergeMessageList(peer_role_id, protocol_list)
  local AddedCount = 0
  local LatestMessageTime = 0
  local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
  for _, ProtocolData in ipairs(protocol_list) do
    local MessageData = MessageDataClass.NewFromProtocol(ProtocolData)
    if nil ~= MessageData and self:_MessageBelongsToPeer(MessageData, peer_role_id) then
      if self:_InsertMessageData(peer_role_id, MessageData) then
        AddedCount = AddedCount + 1
      end
      LatestMessageTime = math.max(LatestMessageTime, MessageData.SendTime)
    end
  end
  if LatestMessageTime > 0 then
    self:_EnsureConversation(peer_role_id, LatestMessageTime)
  end
  return AddedCount
end

function s_CSM_S_Chat:_MessageBelongsToPeer(message_data, peer_role_id)
  local LocalRoleID = self:_GetLocalRoleID()
  if nil == LocalRoleID then
    return message_data.SenderRoleID == peer_role_id or message_data.ReceiverRoleID == peer_role_id
  end
  return message_data.SenderRoleID == peer_role_id and message_data.ReceiverRoleID == LocalRoleID or message_data.ReceiverRoleID == peer_role_id and message_data.SenderRoleID == LocalRoleID
end

function s_CSM_S_Chat:_ResolveMessagePeerRoleID(message_data)
  local LocalRoleID = self:_GetLocalRoleID()
  if nil == LocalRoleID then
    return nil
  end
  return message_data:GetPeerRoleID(LocalRoleID)
end

function s_CSM_S_Chat:_GetLocalRoleID()
  if self.ParentSubModule == nil or type(self.ParentSubModule.GetPlayerUID) ~= "function" then
    return nil
  end
  return ToNonZeroInteger(self.ParentSubModule:GetPlayerUID())
end

function s_CSM_S_Chat:_RefreshChatRedDot()
  if self.bChatUISystemDisabled then
    return
  end
  if self._RedDotUIModule == nil then
    return
  end
  local ConversationRedDotConfig = RedDotClientConfigType.Socialization_Chat_ConversationTab
  local CurrentPeerRoleIDSet = {}
  for PeerRoleID, ConversationData in pairs(self._ConversationDataMap) do
    CurrentPeerRoleIDSet[PeerRoleID] = true
    self._RedDotUIModule:AddDynamicRedDotNode(ConversationRedDotConfig, PeerRoleID)
    self._RedDotUIModule:SetRedDotActiveCount(ConversationRedDotConfig, PeerRoleID, ConversationData.UnreadCount, "Chat:RefreshUnread")
  end
  for PeerRoleID, _ in pairs(self._ChatRedDotPeerRoleIDSet) do
    if not CurrentPeerRoleIDSet[PeerRoleID] then
      self._RedDotUIModule:SetRedDotActiveCount(ConversationRedDotConfig, PeerRoleID, 0, "Chat:RemoveConversation")
    end
  end
  self._ChatRedDotPeerRoleIDSet = CurrentPeerRoleIDSet
end

function s_CSM_S_Chat:_ClearChatRedDot(LogReason)
  local ClearReason = LogReason or "Chat:UnInitialize"
  if self._RedDotUIModule ~= nil then
    local ConversationRedDotConfig = RedDotClientConfigType.Socialization_Chat_ConversationTab
    for PeerRoleID, _ in pairs(self._ChatRedDotPeerRoleIDSet) do
      self._RedDotUIModule:SetRedDotActiveCount(ConversationRedDotConfig, PeerRoleID, 0, ClearReason)
    end
  end
  self._ChatRedDotPeerRoleIDSet = {}
end

function s_CSM_S_Chat:_BindChatUISystemFunctionObserver()
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(SystemFunctionType.ChatUI)
  if self.SystemHandle == nil then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_BindChatUISystemFunctionObserver: ChatUI observer handle is unavailable, chat red dot keeps regular publishing")
    return
  end
  self.ChatUIDisableHandle = self.SystemHandle:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
  self.ChatUIEnableHandle = self.SystemHandle:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
  self.bChatUISystemDisabled = _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType.ChatUI) and not _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType.ChatUI)
end

function s_CSM_S_Chat:OnSystemFunctionDisable()
  self.bChatUISystemDisabled = true
  self:_ClearChatRedDot("Chat:SystemDisable")
end

function s_CSM_S_Chat:OnSystemFunctionEnable()
  self.bChatUISystemDisabled = false
  self:_RefreshChatRedDot()
end

function s_CSM_S_Chat:_BroadcastConversationListChanged()
  self:_RefreshChatRedDot()
  self.OnChatConversationListChanged:Broadcast()
end

function s_CSM_S_Chat:GetChatConversationList()
  local ConversationList = {}
  for _, PeerRoleID in ipairs(self._ConversationPeerRoleIDList) do
    local ConversationData = self._ConversationDataMap[PeerRoleID]
    if nil ~= ConversationData then
      ConversationList[#ConversationList + 1] = ConversationData:Const()
    end
  end
  return _SP.SPUtil.MakeConst(ConversationList)
end

function s_CSM_S_Chat:GetChatConversationData(peer_role_id)
  local ConversationData = self._ConversationDataMap[peer_role_id]
  return nil ~= ConversationData and ConversationData:Const() or nil
end

function s_CSM_S_Chat:GetChatMessageList(peer_role_id)
  local MessageList = {}
  local MessageCache = self._MessageCacheMap[peer_role_id]
  if nil ~= MessageCache then
    for _, Seq in ipairs(MessageCache.MessageSeqList) do
      local MessageData = MessageCache.MessageDataMap[Seq]
      if nil ~= MessageData then
        MessageList[#MessageList + 1] = MessageData:Const()
      end
    end
  end
  return _SP.SPUtil.MakeConst(MessageList)
end

function s_CSM_S_Chat:GetOldestChatMessageSeq(peer_role_id)
  local MessageCache = self._MessageCacheMap[peer_role_id]
  if nil == MessageCache or 0 == #MessageCache.MessageSeqList then
    return 0
  end
  return MessageCache.MessageSeqList[1]
end

function s_CSM_S_Chat:GetChatHistoryHasMore(peer_role_id)
  local MessageCache = self._MessageCacheMap[peer_role_id]
  if nil == MessageCache then
    return nil
  end
  return MessageCache.bHasMore
end

function s_CSM_S_Chat:IsChatConversationListReady()
  return self.bConversationListReady
end

function s_CSM_S_Chat:_LoadChatMuteReasonConfig()
  self._ChatMuteReasonLocIDMap = {}
  local DataManager = _SP.DataManager
  local DBConfig = DataManager and DataManager.DBConfig
  local TableTypeMap = DBConfig and DBConfig.TableType
  local TableType = TableTypeMap and TableTypeMap.C_ChatMuteLocMap
  local ConfigTable = nil ~= TableType and type(DataManager.GetTable) == "function" and DataManager:GetTable(TableType) or nil
  if type(ConfigTable) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_LoadChatMuteReasonConfig: C_ChatMuteLocMap is unavailable")
    return
  end
  for RowID, Row in pairs(ConfigTable) do
    local Reason = type(Row) == "table" and Row.Reason or nil
    local DescID = type(Row) == "table" and Row.DescID or nil
    if nil == Reason or nil == DescID or self._ChatMuteReasonLocIDMap[Reason] ~= nil then
      _SP.Logger.LogWarn("s_CSM_S_Chat:_LoadChatMuteReasonConfig: invalid mute reason row, ID = %s", tostring(RowID))
    else
      self._ChatMuteReasonLocIDMap[Reason] = DescID
    end
  end
end

function s_CSM_S_Chat:_ReadChatConstConfig(key, default_value, integer_only, positive_only)
  local DBConfig = _SP.DataManager and _SP.DataManager.DBConfig
  local TableTypeMap = DBConfig and DBConfig.TableType
  local TableType = TableTypeMap and TableTypeMap.P_ChatConstConfig
  if nil == TableType then
    _SP.Logger.LogError("s_CSM_S_Chat:_ReadChatConstConfig: P_ChatConstConfig is unavailable, Key = %s, Default = %s", tostring(key), tostring(default_value))
    return default_value
  end
  local RawValue = _SP.DataManager:GetTablePairValue(TableType, key)
  local Value = tonumber(RawValue)
  local bInvalid = nil == Value or Value < 0
  if integer_only and nil ~= Value and Value ~= math.floor(Value) then
    bInvalid = true
  end
  if positive_only and nil ~= Value and Value <= 0 then
    bInvalid = true
  end
  if bInvalid then
    _SP.Logger.LogError("s_CSM_S_Chat:_ReadChatConstConfig: Invalid P_ChatConstConfig value, Key = %s, Value = %s, Default = %s", tostring(key), tostring(RawValue), tostring(default_value))
    return default_value
  end
  return Value
end

function s_CSM_S_Chat:_GetCooldownCurrentTime()
  local GameTimeClockSystem = _SP.GameTimeClockSystem
  local CurrentTime
  if GameTimeClockSystem:IsServerTimeValid() then
    CurrentTime = GameTimeClockSystem:GetGameServerTimeInSeconds()
  else
    CurrentTime = GameTimeClockSystem:GetCurrentTimeInSeconds()
  end
  return tonumber(CurrentTime) or 0
end

function s_CSM_S_Chat:_GetCooldownRemaining(last_request_time, cooldown_seconds)
  if nil == last_request_time or cooldown_seconds <= 0 then
    return 0
  end
  local Elapsed = self:_GetCooldownCurrentTime() - last_request_time
  if Elapsed < 0 then
    return cooldown_seconds
  end
  return math.max(0, cooldown_seconds - Elapsed)
end

function s_CSM_S_Chat:GetChatTextLengthLimit()
  return self._TextLengthLimit
end

function s_CSM_S_Chat:GetInitialHistoryMessageCount()
  return self._InitialHistoryMessageCount
end

function s_CSM_S_Chat:GetHistoryPageMessageCount()
  return self._HistoryPageMessageCount
end

function s_CSM_S_Chat:GetSendMessageCooldownSeconds()
  return self._SendMessageCooldownSeconds
end

function s_CSM_S_Chat:GetPullMessageCooldownSeconds()
  return self._PullMessageCooldownSeconds
end

function s_CSM_S_Chat:GetSendMessageCooldownRemaining(peer_role_id)
  return self:_GetCooldownRemaining(self._LastSendRequestTimeMap[peer_role_id], self._SendMessageCooldownSeconds)
end

function s_CSM_S_Chat:GetPullMessageCooldownRemaining(peer_role_id)
  return self:_GetCooldownRemaining(self._LastPullRequestTimeMap[peer_role_id], self._PullMessageCooldownSeconds)
end

function s_CSM_S_Chat:SetRequestSenderForTesting(request_sender)
  if nil ~= request_sender and type(request_sender.SendChatRequest) ~= "function" then
    return false
  end
  self._RequestSender = request_sender
  return true
end

function s_CSM_S_Chat:_SendRequest(command_name, payload)
  if self._RequestSender ~= nil then
    return self._RequestSender:SendChatRequest(command_name, payload) == true
  end
  if self:_Mock_IsRequestEnabled() then
    return self:_Mock_SendChatRequest(command_name, payload)
  end
  if not self.bFormalNetworkAvailable then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_SendRequest: Chat formal network is unavailable, Command = %s", tostring(command_name))
    return false
  end
  local MsgType = _SP.MsgInfo.MsgType[command_name]
  if nil == MsgType then
    _SP.Logger.LogError("s_CSM_S_Chat:_SendRequest: Chat MsgType is unavailable, Command = %s", tostring(command_name))
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_SendRequest: Chat network is unavailable, Command = %s", tostring(command_name))
    return false
  end
  _SP.NetWork:SendPak(MsgType, payload, false)
  return true
end

function s_CSM_S_Chat:_ValidatePeerRoleID(request_name, peer_role_id)
  local PeerRoleID = ToNonZeroInteger(peer_role_id)
  if nil == PeerRoleID then
    _SP.Logger.LogWarn("s_CSM_S_Chat:%s: Invalid PeerRoleID = %s", tostring(request_name), tostring(peer_role_id))
  end
  return PeerRoleID
end

function s_CSM_S_Chat:Request_ChatConversationList()
  return self:_SendRequest(CHAT_GET_CONVERSATION_LIST_COMMAND, {})
end

function s_CSM_S_Chat:Request_CreateChatConversation(peer_role_id)
  local PeerRoleID = self:_ValidatePeerRoleID("Request_CreateChatConversation", peer_role_id)
  if nil == PeerRoleID then
    return false
  end
  local bSent = self:_SendRequest(CHAT_CREATE_CONVERSATION_COMMAND, {peer_role_id = PeerRoleID})
  if bSent and nil == self._RequestSender and not self:_Mock_IsRequestEnabled() and _SP.NetWork:IsNetMode() then
    self._PendingCreatePeerRoleIDList[#self._PendingCreatePeerRoleIDList + 1] = PeerRoleID
  end
  return bSent
end

function s_CSM_S_Chat:Request_DeleteChatConversation(peer_role_id)
  local PeerRoleID = self:_ValidatePeerRoleID("Request_DeleteChatConversation", peer_role_id)
  if nil == PeerRoleID then
    return false
  end
  return self:_SendRequest(CHAT_DELETE_CONVERSATION_COMMAND, {peer_role_id = PeerRoleID})
end

function s_CSM_S_Chat:Request_ClearChatUnread(peer_role_id)
  local PeerRoleID = self:_ValidatePeerRoleID("Request_ClearChatUnread", peer_role_id)
  if nil == PeerRoleID then
    return false
  end
  return self:_SendRequest(CHAT_CLEAR_UNREAD_COMMAND, {peer_role_id = PeerRoleID})
end

function s_CSM_S_Chat:Request_ChatMessageList(peer_role_id, from_seq, count)
  local PeerRoleID = self:_ValidatePeerRoleID("Request_ChatMessageList", peer_role_id)
  local FromSeq = tonumber(from_seq)
  local Count = tonumber(count)
  if nil == PeerRoleID or nil == FromSeq or FromSeq < 0 or FromSeq ~= math.floor(FromSeq) then
    return false
  end
  if nil == Count or Count <= 0 or Count ~= math.floor(Count) then
    return false
  end
  if self:GetPullMessageCooldownRemaining(PeerRoleID) > 0 then
    return false
  end
  local bSent = self:_SendRequest(CHAT_GET_MESSAGE_LIST_COMMAND, {
    peer_role_id = PeerRoleID,
    from_seq = FromSeq,
    count = Count
  })
  if bSent then
    self._LastPullRequestTimeMap[PeerRoleID] = self:_GetCooldownCurrentTime()
  end
  return bSent
end

function s_CSM_S_Chat:Request_InitialChatMessageList(peer_role_id)
  return self:Request_ChatMessageList(peer_role_id, 0, self._InitialHistoryMessageCount)
end

function s_CSM_S_Chat:Request_OlderChatMessageList(peer_role_id)
  local PeerRoleID = self:_ValidatePeerRoleID("Request_OlderChatMessageList", peer_role_id)
  if nil == PeerRoleID then
    return false
  end
  local MessageCache = self._MessageCacheMap[PeerRoleID]
  if nil ~= MessageCache and MessageCache.bHasMore == false then
    return false
  end
  local OldestSeq = self:GetOldestChatMessageSeq(PeerRoleID)
  if 0 == OldestSeq then
    return false
  end
  return self:Request_ChatMessageList(PeerRoleID, OldestSeq, self._HistoryPageMessageCount)
end

function s_CSM_S_Chat:_ValidateChatText(text)
  if type(text) ~= "string" or "" == text then
    return false
  end
  if utf8.len(text) == nil then
    return false
  end
  return not self:CheckChatTextTooLong(text)
end

function s_CSM_S_Chat:CheckChatTextTooLong(text)
  if type(text) ~= "string" then
    return false
  end
  local CharacterCount = self.ParentSubModule:GetStringLength(text)
  return CharacterCount > self._TextLengthLimit
end

function s_CSM_S_Chat:CanSendChat()
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  local bChatUIUsable = _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType.ChatUI) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType.ChatUI)
  local bChatInitiateUIUsable = _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType.ChatInitiateUI) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType.ChatInitiateUI)
  return bChatUIUsable and bChatInitiateUIUsable
end

function s_CSM_S_Chat:_RequestSendMessage(peer_role_id, message_type, content, emoji_id, bIgnoreCooldown)
  if not self:CanSendChat() then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_RequestSendMessage: chat disabled")
    return false
  end
  if true ~= bIgnoreCooldown and self:GetSendMessageCooldownRemaining(peer_role_id) > 0 then
    return false
  end
  local bSent = self:_SendRequest(CHAT_SEND_MESSAGE_COMMAND, {
    peer_role_id = peer_role_id,
    msg_type = message_type,
    content = content,
    emoji_id = emoji_id
  })
  if bSent then
    self._LastSendRequestTimeMap[peer_role_id] = self:_GetCooldownCurrentTime()
  end
  return bSent
end

function s_CSM_S_Chat:Request_SendChatText(peer_role_id, content)
  local PeerRoleID = self:_ValidatePeerRoleID("Request_SendChatText", peer_role_id)
  if nil == PeerRoleID or not self:_ValidateChatText(content) then
    return false
  end
  local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
  return self:_RequestSendMessage(PeerRoleID, MessageDataClass.MESSAGE_TYPE_TEXT, content, 0)
end

function s_CSM_S_Chat:Request_SendChatEmoji(peer_role_id, emoji_id)
  local PeerRoleID = self:_ValidatePeerRoleID("Request_SendChatEmoji", peer_role_id)
  local EmojiID = ToNonZeroInteger(emoji_id)
  if nil == PeerRoleID or nil == EmojiID then
    return false
  end
  local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
  return self:_RequestSendMessage(PeerRoleID, MessageDataClass.MESSAGE_TYPE_EMOJI, "", EmojiID)
end

function s_CSM_S_Chat:_GetResponseResult(msg)
  if type(msg) ~= "table" then
    return -1
  end
  return math.floor(tonumber(msg.result) or 0)
end

function s_CSM_S_Chat:_HandleProtocolErrorCode(result)
  if 0 == result then
    return false
  end
  self.ParentSubModule:OnProtocolErrorCode(result)
  return true
end

function s_CSM_S_Chat:_Response_CreateChatConversation(msg)
  local PeerRoleID = self._PendingCreatePeerRoleIDList[1]
  if nil ~= PeerRoleID then
    table.remove(self._PendingCreatePeerRoleIDList, 1)
  end
  return self:ApplyCreateChatConversationResponse(msg, PeerRoleID)
end

function s_CSM_S_Chat:ApplyChatConversationListResponse(msg)
  if type(msg) ~= "table" or "table" ~= type(msg.convs) then
    return false
  end
  self:_ReplaceConversationList(msg.convs)
  self.bConversationListReady = true
  self:_BroadcastConversationListChanged()
  return true
end

function s_CSM_S_Chat:ApplyCreateChatConversationResponse(msg, request_peer_role_id)
  local Result = self:_GetResponseResult(msg)
  local ConversationData
  local PeerRoleID = ToNonZeroInteger(request_peer_role_id) or type(msg) == "table" and ToNonZeroInteger(msg.peer_role_id) or nil
  if 0 == Result and type(msg) == "table" and "table" == type(msg.conv) then
    ConversationData = self:_UpsertConversation(msg.conv)
    PeerRoleID = nil ~= ConversationData and ConversationData.PeerRoleID or PeerRoleID
    if nil ~= ConversationData then
      self:_BroadcastConversationListChanged()
    end
  end
  self.OnChatCreateConversationResult:Broadcast(Result, PeerRoleID or 0, nil ~= ConversationData and ConversationData:Const() or nil)
  self:_HandleProtocolErrorCode(Result)
  return 0 == Result and nil ~= ConversationData
end

function s_CSM_S_Chat:ApplyDeleteChatConversationResponse(msg)
  local Result = self:_GetResponseResult(msg)
  local PeerRoleID = type(msg) == "table" and ToNonZeroInteger(msg.peer_role_id) or nil
  if 0 == Result and nil ~= PeerRoleID then
    self:_RemoveConversation(PeerRoleID)
    self:_BroadcastConversationListChanged()
  end
  self.OnChatDeleteConversationResult:Broadcast(Result, PeerRoleID or 0)
  self:_HandleProtocolErrorCode(Result)
  return 0 == Result and nil ~= PeerRoleID
end

function s_CSM_S_Chat:ApplyChatMessageListResponse(msg)
  local Result = self:_GetResponseResult(msg)
  local PeerRoleID = type(msg) == "table" and ToNonZeroInteger(msg.peer_role_id) or nil
  local AddedCount = 0
  if 0 == Result and nil ~= PeerRoleID then
    local MessageList = "table" == type(msg.msgs) and msg.msgs or {}
    local MessageCache = self:_GetOrCreateMessageCache(PeerRoleID)
    local bPreviousHasMore = MessageCache.bHasMore
    MessageCache.bHasMore = msg.has_more == true
    AddedCount = self:_MergeMessageList(PeerRoleID, MessageList)
    if AddedCount > 0 or bPreviousHasMore ~= MessageCache.bHasMore then
      self.OnChatMessageListChanged:Broadcast(PeerRoleID)
    end
    if AddedCount > 0 then
      self:_BroadcastConversationListChanged()
    end
  end
  self.OnChatHistoryResult:Broadcast(Result, PeerRoleID or 0, AddedCount)
  self:_HandleProtocolErrorCode(Result)
  return 0 == Result and nil ~= PeerRoleID
end

function s_CSM_S_Chat:ApplySendChatMessageResponse(msg, request_peer_role_id)
  local Result = self:_GetResponseResult(msg)
  local PeerRoleID = ToNonZeroInteger(request_peer_role_id) or type(msg) == "table" and ToNonZeroInteger(msg.peer_role_id) or nil
  local MessageData
  if 0 == Result and type(msg) == "table" and "table" == type(msg.msg) then
    MessageData = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass.NewFromProtocol(msg.msg)
    if nil ~= MessageData and not PeerRoleID then
      PeerRoleID = self:_ResolveMessagePeerRoleID(MessageData)
    end
    if nil ~= MessageData and nil ~= PeerRoleID and self:_MessageBelongsToPeer(MessageData, PeerRoleID) then
      local bInserted = self:_InsertMessageData(PeerRoleID, MessageData)
      local ConversationData = self:_EnsureConversation(PeerRoleID, MessageData.SendTime)
      local LocalRoleID = self:_GetLocalRoleID()
      local bReadCursorChanged = nil ~= ConversationData and MessageData.SenderRoleID == LocalRoleID and ConversationData:UpdateLastReadSeq(MessageData.Seq) or false
      if bInserted then
        self.OnChatMessageListChanged:Broadcast(PeerRoleID)
      end
      if bInserted or bReadCursorChanged then
        self:_BroadcastConversationListChanged()
      end
    else
      MessageData = nil
    end
  end
  self.OnChatSendMessageResult:Broadcast(Result, PeerRoleID or 0, nil ~= MessageData and MessageData:Const() or nil)
  local TextCode = _SP.MsgEnum and _SP.MsgEnum.EnmTextCode
  local bMuted = nil ~= TextCode and Result == TextCode.ENM_TEXT_CHAT_MUTED
  if not bMuted or not self:_TryShowChatMuteToast(msg) then
    self:_HandleProtocolErrorCode(Result)
  end
  return 0 == Result and nil ~= MessageData
end

function s_CSM_S_Chat:_TryShowChatMuteToast(msg)
  local MuteInfo = type(msg) == "table" and msg.mute_info or nil
  if type(MuteInfo) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_TryShowChatMuteToast: mute_info is unavailable")
    return false
  end
  local Reason = MuteInfo.reason
  local ReasonLocID = nil ~= Reason and self._ChatMuteReasonLocIDMap[Reason] or nil
  if nil == ReasonLocID then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_TryShowChatMuteToast: unmapped mute reason = %s", tostring(Reason))
    return false
  end
  local EndTime = MuteInfo.end_time
  if type(EndTime) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_TryShowChatMuteToast: end_time is invalid")
    return false
  end
  local Config = self.ParentSubModule.SubModuleConfig
  local LocIDs = Config and Config.LocIDs
  local TemplateID
  if type(LocIDs) == "table" then
    if -1 == EndTime then
      TemplateID = LocIDs.ChatMutePermanentToast
    else
      TemplateID = LocIDs.ChatMuteUntilToast
    end
  end
  local PopupModule = self.ParentSubModule.PopupModule
  if nil == TemplateID or nil == PopupModule or type(PopupModule.ShowToastWidgetByID) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_TryShowChatMuteToast: mute template or Popup is unavailable")
    return false
  end
  if -1 == EndTime then
    PopupModule:ShowToastWidgetByID(TemplateID, 1, ReasonLocID)
    return true
  end
  local GameTimeClockSystem = _SP.GameTimeClockSystem
  if nil == GameTimeClockSystem or "function" ~= type(GameTimeClockSystem.GetFormattedTimeData) then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_TryShowChatMuteToast: time formatter is unavailable")
    return false
  end
  local bFormatted, TimeText = pcall(GameTimeClockSystem.GetFormattedTimeData, GameTimeClockSystem, EndTime + GameTimeClockSystem.TimeZoneOffset)
  if not bFormatted or type(TimeText) ~= "string" or "" == TimeText or "invalid" == TimeText then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_TryShowChatMuteToast: invalid formatted end_time = %s", tostring(EndTime))
    return false
  end
  PopupModule:ShowToastWidgetByID(TemplateID, 1, ReasonLocID, TimeText)
  return true
end

function s_CSM_S_Chat:ApplyDeleteChatConversationNotify(msg)
  local PeerRoleID = type(msg) == "table" and ToNonZeroInteger(msg.peer_role_id) or nil
  if nil == PeerRoleID then
    return false
  end
  self:_RemoveConversation(PeerRoleID)
  self:_BroadcastConversationListChanged()
  return true
end

function s_CSM_S_Chat:ApplyChatMessageNotify(msg)
  if type(msg) ~= "table" or "table" ~= type(msg.msg) then
    return false
  end
  local MessageData = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass.NewFromProtocol(msg.msg)
  if nil == MessageData then
    return false
  end
  local PeerRoleID = self:_ResolveMessagePeerRoleID(MessageData)
  if nil == PeerRoleID then
    return false
  end
  local bInserted = self:_InsertMessageData(PeerRoleID, MessageData)
  local ConversationData = self:_EnsureConversation(PeerRoleID, MessageData.SendTime, MessageData.Seq)
  local LocalRoleID = self:_GetLocalRoleID()
  local bReceiveCursorChanged = false
  if nil ~= ConversationData and MessageData.ReceiverRoleID == LocalRoleID then
    bReceiveCursorChanged = ConversationData:UpdateLastRecvSeq(MessageData.Seq)
  end
  if bInserted then
    self.OnChatMessageListChanged:Broadcast(PeerRoleID)
  end
  if bInserted or bReceiveCursorChanged then
    self:_BroadcastConversationListChanged()
  end
  return true
end

function s_CSM_S_Chat:_ClearChatUnread(peer_role_id, last_read_seq)
  local PeerRoleID = ToNonZeroInteger(peer_role_id)
  local LastReadSeq = tonumber(last_read_seq)
  local ConversationData = nil ~= PeerRoleID and self._ConversationDataMap[PeerRoleID] or nil
  if nil == ConversationData or nil == LastReadSeq or LastReadSeq < 0 or LastReadSeq ~= math.floor(LastReadSeq) then
    return false
  end
  if ConversationData:UpdateLastReadSeq(LastReadSeq) then
    self:_BroadcastConversationListChanged()
  end
  return true
end

function s_CSM_S_Chat:ApplyClearChatUnreadResponse(msg)
  if type(msg) ~= "table" then
    return false
  end
  local Result = self:_GetResponseResult(msg)
  if self:_HandleProtocolErrorCode(Result) then
    return false
  end
  return self:_ClearChatUnread(msg.peer_role_id, msg.last_read_seq)
end

function s_CSM_S_Chat:RegisterOnChatConversationListChangedDelegate(LuaObject, Callback, ...)
  return self.OnChatConversationListChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Chat:UnRegisterOnChatConversationListChangedDelegate(BindID)
  self.OnChatConversationListChanged:UnRegister(BindID)
end

function s_CSM_S_Chat:RegisterOnChatMessageListChangedDelegate(LuaObject, Callback, ...)
  return self.OnChatMessageListChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Chat:UnRegisterOnChatMessageListChangedDelegate(BindID)
  self.OnChatMessageListChanged:UnRegister(BindID)
end

function s_CSM_S_Chat:RegisterOnChatCreateConversationResultDelegate(LuaObject, Callback, ...)
  return self.OnChatCreateConversationResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Chat:UnRegisterOnChatCreateConversationResultDelegate(BindID)
  self.OnChatCreateConversationResult:UnRegister(BindID)
end

function s_CSM_S_Chat:RegisterOnChatDeleteConversationResultDelegate(LuaObject, Callback, ...)
  return self.OnChatDeleteConversationResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Chat:UnRegisterOnChatDeleteConversationResultDelegate(BindID)
  self.OnChatDeleteConversationResult:UnRegister(BindID)
end

function s_CSM_S_Chat:RegisterOnChatHistoryResultDelegate(LuaObject, Callback, ...)
  return self.OnChatHistoryResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Chat:UnRegisterOnChatHistoryResultDelegate(BindID)
  self.OnChatHistoryResult:UnRegister(BindID)
end

function s_CSM_S_Chat:RegisterOnChatSendMessageResultDelegate(LuaObject, Callback, ...)
  return self.OnChatSendMessageResult:Register(LuaObject, Callback, ...)
end

function s_CSM_S_Chat:UnRegisterOnChatSendMessageResultDelegate(BindID)
  self.OnChatSendMessageResult:UnRegister(BindID)
end

function s_CSM_S_Chat:GM_BatchSendChatText(peer_role_id, content, count)
  local PeerRoleID = math.tointeger(peer_role_id)
  local Count = math.tointeger(count)
  if nil == PeerRoleID or PeerRoleID <= 0 or nil == Count or Count <= 0 then
    _SP.Logger.LogWarn("[Socialization][Chat][GM] BatchSend: RoleID and Count must be positive integers")
    return false, 0
  end
  if not self:_ValidateChatText(content) then
    _SP.Logger.LogWarn("[Socialization][Chat][GM] BatchSend: invalid text or text exceeds chat length limit")
    return false, 0
  end
  local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
  local AcceptedCount = 0
  for Index = 1, Count do
    if not self:_RequestSendMessage(PeerRoleID, MessageDataClass.MESSAGE_TYPE_TEXT, content, 0, true) then
      _SP.Logger.LogWarn("[Socialization][Chat][GM] BatchSend request_rejected RoleID=%s accepted=%s/%s", tostring(PeerRoleID), tostring(AcceptedCount), tostring(Count))
      return false, AcceptedCount
    end
    AcceptedCount = AcceptedCount + 1
  end
  _SP.Logger.LogFormat("[Socialization][Chat][GM] BatchSend completed RoleID=%s accepted=%s/%s", tostring(PeerRoleID), tostring(AcceptedCount), tostring(Count))
  return true, AcceptedCount
end

local MOCK_DEFAULT_PEER_ROLE_ID = 900101
local MOCK_CONVERSATION_COUNT = 15
local MOCK_CONVERSATION_TIME_STEP_SECONDS = 60
local MOCK_MESSAGE_TIME_STEP_SECONDS = 5
local MOCK_LOCAL_ROLE_ID_CONFLICT_OFFSET = 1000

function s_CSM_S_Chat:_Mock_ResetServerData()
  self._bMockRequestEnabled = false
  self._MockServerConversationList = nil
  self._MockServerMessageListMap = nil
end

function s_CSM_S_Chat:_Mock_IsRequestEnabled()
  return self._bMockRequestEnabled == true
end

function s_CSM_S_Chat:_Mock_GetCurrentTime()
  local GameTimeClockSystem = _SP.GameTimeClockSystem
  local CurrentTime
  if GameTimeClockSystem:IsServerTimeValid() then
    CurrentTime = GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  CurrentTime = CurrentTime or GameTimeClockSystem:GetCurrentTimeInSeconds()
  return math.max(1, math.floor(tonumber(CurrentTime) or 1))
end

function s_CSM_S_Chat:_Mock_GetLocalRoleID()
  local LocalRoleID = self:_GetLocalRoleID()
  if nil == LocalRoleID then
    _SP.Logger.LogWarn("s_CSM_S_Chat:_Mock_GetLocalRoleID: Local role ID is unavailable")
  end
  return LocalRoleID
end

function s_CSM_S_Chat:_Mock_GetNextMessageSeq(peer_role_id)
  if self:_Mock_IsRequestEnabled() then
    local ServerMessageList = self._MockServerMessageListMap[peer_role_id]
    if nil == ServerMessageList or 0 == #ServerMessageList then
      return 1
    end
    return ServerMessageList[#ServerMessageList].seq + 1
  end
  local MessageCache = self._MessageCacheMap[peer_role_id]
  if nil == MessageCache or 0 == #MessageCache.MessageSeqList then
    return 1
  end
  return MessageCache.MessageSeqList[#MessageCache.MessageSeqList] + 1
end

function s_CSM_S_Chat:Mock_MakeChatConversationProtocolData(peer_role_id, last_recv_seq, last_read_seq, last_message_time)
  local PeerRoleID = ToNonZeroInteger(peer_role_id)
  if nil == PeerRoleID or PeerRoleID < 1 then
    return nil
  end
  return {
    peer_role_id = PeerRoleID,
    last_recv_seq = math.max(0, math.floor(tonumber(last_recv_seq) or 0)),
    last_read_seq = math.max(0, math.floor(tonumber(last_read_seq) or 0)),
    last_msg_time = math.max(0, math.floor(tonumber(last_message_time) or 0))
  }
end

function s_CSM_S_Chat:Mock_MakeChatMessageProtocolData(peer_role_id, seq, b_incoming, message_type, content, emoji_id, send_time)
  local PeerRoleID = ToNonZeroInteger(peer_role_id)
  local Seq = tonumber(seq)
  local MessageType = math.floor(tonumber(message_type) or 0)
  local LocalRoleID = self:_Mock_GetLocalRoleID()
  if nil == PeerRoleID or PeerRoleID < 1 or nil == LocalRoleID then
    return nil
  end
  if nil == Seq or Seq < 1 or Seq ~= math.floor(Seq) then
    return nil
  end
  local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
  if MessageType ~= MessageDataClass.MESSAGE_TYPE_TEXT and MessageType ~= MessageDataClass.MESSAGE_TYPE_EMOJI then
    return nil
  end
  return {
    seq = Seq,
    sender_role_id = b_incoming and PeerRoleID or LocalRoleID,
    receiver_role_id = b_incoming and LocalRoleID or PeerRoleID,
    msg_type = MessageType,
    content = type(content) == "string" and content or "",
    emoji_id = math.max(0, math.floor(tonumber(emoji_id) or 0)),
    send_time = math.max(1, math.floor(tonumber(send_time) or self:_Mock_GetCurrentTime()))
  }
end

function s_CSM_S_Chat:_Mock_FindServerConversation(peer_role_id)
  for _, ConversationData in ipairs(self._MockServerConversationList or {}) do
    if ConversationData.peer_role_id == peer_role_id then
      return ConversationData
    end
  end
  return nil
end

function s_CSM_S_Chat:_Mock_EnsureServerConversation(peer_role_id, last_message_time)
  local ConversationData = self:_Mock_FindServerConversation(peer_role_id)
  if nil == ConversationData then
    ConversationData = self:Mock_MakeChatConversationProtocolData(peer_role_id, 0, 0, last_message_time)
    if nil == ConversationData then
      return nil
    end
    self._MockServerConversationList[#self._MockServerConversationList + 1] = ConversationData
    self._MockServerMessageListMap[peer_role_id] = self._MockServerMessageListMap[peer_role_id] or {}
  end
  local LastMessageTime = math.max(0, math.floor(tonumber(last_message_time) or 0))
  if LastMessageTime > ConversationData.last_msg_time then
    ConversationData.last_msg_time = LastMessageTime
  end
  return ConversationData
end

function s_CSM_S_Chat:_Mock_RemoveServerConversation(peer_role_id)
  local NewConversationList = {}
  for _, ConversationData in ipairs(self._MockServerConversationList) do
    if ConversationData.peer_role_id ~= peer_role_id then
      NewConversationList[#NewConversationList + 1] = ConversationData
    end
  end
  self._MockServerConversationList = NewConversationList
  self._MockServerMessageListMap[peer_role_id] = nil
end

function s_CSM_S_Chat:_Mock_AppendServerMessage(peer_role_id, message_data, b_incoming)
  local MessageList = self._MockServerMessageListMap[peer_role_id]
  if nil == MessageList then
    MessageList = {}
    self._MockServerMessageListMap[peer_role_id] = MessageList
  end
  for _, ExistingMessage in ipairs(MessageList) do
    if ExistingMessage.seq == message_data.seq then
      return false
    end
  end
  local InsertIndex = #MessageList + 1
  while InsertIndex > 1 and MessageList[InsertIndex - 1].seq > message_data.seq do
    MessageList[InsertIndex] = MessageList[InsertIndex - 1]
    InsertIndex = InsertIndex - 1
  end
  MessageList[InsertIndex] = message_data
  local ConversationData = self:_Mock_EnsureServerConversation(peer_role_id, message_data.send_time)
  if nil == ConversationData then
    return false
  end
  if b_incoming then
    ConversationData.last_recv_seq = math.max(ConversationData.last_recv_seq, message_data.seq)
  else
    ConversationData.last_read_seq = math.max(ConversationData.last_read_seq, message_data.seq)
  end
  return true
end

function s_CSM_S_Chat:_Mock_RequestConversationList()
  return self:ApplyChatConversationListResponse({
    convs = self._MockServerConversationList
  })
end

function s_CSM_S_Chat:_Mock_RequestCreateConversation(payload)
  local PeerRoleID = ToNonZeroInteger(payload.peer_role_id)
  if nil == PeerRoleID or PeerRoleID < 1 then
    return false
  end
  local ConversationData = self:_Mock_EnsureServerConversation(PeerRoleID, 0)
  if nil == ConversationData then
    return false
  end
  return self:ApplyCreateChatConversationResponse({result = 0, conv = ConversationData}, PeerRoleID)
end

function s_CSM_S_Chat:_Mock_RequestDeleteConversation(payload)
  local PeerRoleID = ToNonZeroInteger(payload.peer_role_id)
  if nil == PeerRoleID or PeerRoleID < 1 then
    return false
  end
  self:_Mock_RemoveServerConversation(PeerRoleID)
  return self:ApplyDeleteChatConversationResponse({result = 0, peer_role_id = PeerRoleID})
end

function s_CSM_S_Chat:_Mock_RequestMessageList(payload)
  local PeerRoleID = ToNonZeroInteger(payload.peer_role_id)
  local FromSeq = tonumber(payload.from_seq)
  local Count = tonumber(payload.count)
  if nil == PeerRoleID or PeerRoleID < 1 or nil == FromSeq or FromSeq < 0 or FromSeq ~= math.floor(FromSeq) or nil == Count or Count < 1 or Count ~= math.floor(Count) then
    return false
  end
  local ServerMessageList = self._MockServerMessageListMap[PeerRoleID] or {}
  local EndIndex = #ServerMessageList
  if FromSeq > 0 then
    EndIndex = 0
    for Index = #ServerMessageList, 1, -1 do
      if FromSeq > ServerMessageList[Index].seq then
        EndIndex = Index
        break
      end
    end
  end
  local StartIndex = math.max(1, EndIndex - Count + 1)
  local ResponseMessageList = {}
  for Index = StartIndex, EndIndex do
    ResponseMessageList[#ResponseMessageList + 1] = ServerMessageList[Index]
  end
  return self:ApplyChatMessageListResponse({
    result = 0,
    peer_role_id = PeerRoleID,
    msgs = ResponseMessageList,
    has_more = EndIndex > 0 and StartIndex > 1
  })
end

function s_CSM_S_Chat:_Mock_RequestSendMessage(payload)
  local PeerRoleID = ToNonZeroInteger(payload.peer_role_id)
  if nil == PeerRoleID or PeerRoleID < 1 then
    return false
  end
  local Seq = self:_Mock_GetNextMessageSeq(PeerRoleID)
  local MessageData = self:Mock_MakeChatMessageProtocolData(PeerRoleID, Seq, false, payload.msg_type, payload.content, payload.emoji_id, self:_Mock_GetCurrentTime())
  if nil == MessageData or not self:_Mock_AppendServerMessage(PeerRoleID, MessageData, false) then
    return false
  end
  return self:ApplySendChatMessageResponse({result = 0, msg = MessageData}, PeerRoleID)
end

function s_CSM_S_Chat:_Mock_RequestClearUnread(payload)
  local PeerRoleID = ToNonZeroInteger(payload.peer_role_id)
  local ConversationData = nil ~= PeerRoleID and self:_Mock_FindServerConversation(PeerRoleID) or nil
  if nil == ConversationData then
    return false
  end
  ConversationData.last_read_seq = math.max(ConversationData.last_read_seq, ConversationData.last_recv_seq)
  return self:ApplyClearChatUnreadResponse({
    result = 0,
    peer_role_id = PeerRoleID,
    last_read_seq = ConversationData.last_read_seq
  })
end

function s_CSM_S_Chat:_Mock_SendChatRequest(command_name, payload)
  if command_name == CHAT_GET_CONVERSATION_LIST_COMMAND then
    return self:_Mock_RequestConversationList()
  end
  if command_name == CHAT_CREATE_CONVERSATION_COMMAND then
    return self:_Mock_RequestCreateConversation(payload)
  end
  if command_name == CHAT_DELETE_CONVERSATION_COMMAND then
    return self:_Mock_RequestDeleteConversation(payload)
  end
  if command_name == CHAT_GET_MESSAGE_LIST_COMMAND then
    return self:_Mock_RequestMessageList(payload)
  end
  if command_name == CHAT_SEND_MESSAGE_COMMAND then
    return self:_Mock_RequestSendMessage(payload)
  end
  if command_name == CHAT_CLEAR_UNREAD_COMMAND then
    return self:_Mock_RequestClearUnread(payload)
  end
  return false
end

function s_CSM_S_Chat:Mock_LoadDefaultChatData(base_peer_role_id)
  local BasePeerRoleID
  if nil == base_peer_role_id then
    BasePeerRoleID = MOCK_DEFAULT_PEER_ROLE_ID
  else
    BasePeerRoleID = ToNonZeroInteger(base_peer_role_id)
  end
  local LocalRoleID = self:_Mock_GetLocalRoleID()
  if nil == BasePeerRoleID or BasePeerRoleID < 1 or nil == LocalRoleID then
    return false
  end
  local CurrentTime = self:_Mock_GetCurrentTime()
  local GameTimeClockSystem = _SP.GameTimeClockSystem
  local TodayMidnight = GameTimeClockSystem:GetMidnightTimestamp(CurrentTime) or CurrentTime
  local YesterdayMidnight = TodayMidnight - 86400
  local StartTimeForMock = math.max(1, YesterdayMidnight - 3600)
  local ConversationList = {}
  local ServerMessageListMap = {}
  local MockMessageCountByConversation = {
    [1] = 200,
    [2] = 0,
    [3] = 150,
    [4] = 80,
    [5] = 50,
    [6] = 30,
    [7] = 20,
    [8] = 10,
    [9] = 5,
    [10] = 3,
    [11] = 1,
    [12] = 100,
    [13] = 60,
    [14] = 40,
    [15] = 25
  }
  for ConversationIndex = 1, MOCK_CONVERSATION_COUNT do
    local PeerRoleID = BasePeerRoleID + ConversationIndex - 1
    if PeerRoleID == LocalRoleID then
      PeerRoleID = PeerRoleID + MOCK_LOCAL_ROLE_ID_CONFLICT_OFFSET
    end
    local MessageCount = math.max(0, math.floor(tonumber(MockMessageCountByConversation[ConversationIndex]) or 0))
    local ConversationLastMessageTime = MessageCount > 0 and math.max(1, CurrentTime - (ConversationIndex - 1) * MOCK_CONVERSATION_TIME_STEP_SECONDS) or 0
    local LastRecvSeq = MessageCount
    local LastReadSeq = MessageCount > 0 and (1 == ConversationIndex and 2 or 3 == ConversationIndex and 3 or ConversationIndex >= 4 and 1 or LastRecvSeq) or 0
    local ConversationData = self:Mock_MakeChatConversationProtocolData(PeerRoleID, LastRecvSeq, LastReadSeq, ConversationLastMessageTime)
    if nil == ConversationData then
      return false
    end
    ConversationList[#ConversationList + 1] = ConversationData
    local MessageList = {}
    for MessageIndex = 1, MessageCount do
      local bIncoming = 0 == MessageIndex % 2
      local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
      local MessageType = 0 == MessageIndex % 6 and MessageDataClass.MESSAGE_TYPE_EMOJI or MessageDataClass.MESSAGE_TYPE_TEXT
      local Content = MessageType == MessageDataClass.MESSAGE_TYPE_TEXT and string.format("Mock chat %d text %03d", ConversationIndex, MessageIndex) or ""
      local EmojiID = MessageType == MessageDataClass.MESSAGE_TYPE_EMOJI and ConversationIndex or 0
      local SendTime
      if MessageCount <= 1 then
        SendTime = math.max(1, ConversationLastMessageTime)
      else
        local Ratio = (MessageIndex - 1) / (MessageCount - 1)
        SendTime = math.max(1, math.floor(StartTimeForMock + Ratio * (ConversationLastMessageTime - StartTimeForMock) + 0.5))
      end
      local MessageData = self:Mock_MakeChatMessageProtocolData(PeerRoleID, MessageIndex, bIncoming, MessageType, Content, EmojiID, SendTime)
      if nil == MessageData then
        return false
      end
      MessageList[#MessageList + 1] = MessageData
    end
    ServerMessageListMap[PeerRoleID] = MessageList
  end
  if not self:ApplyChatConversationListResponse({
    convs = {}
  }) then
    return false
  end
  self._MockServerConversationList = ConversationList
  self._MockServerMessageListMap = ServerMessageListMap
  self._bMockRequestEnabled = true
  if not self:ApplyChatConversationListResponse({convs = ConversationList}) then
    self:_Mock_ResetServerData()
    return false
  end
  return true
end

function s_CSM_S_Chat:Mock_NotifyIncomingChatText(peer_role_id, content)
  local PeerRoleID = ToNonZeroInteger(peer_role_id)
  if nil == PeerRoleID or PeerRoleID < 1 then
    return false
  end
  local Seq = self:_Mock_GetNextMessageSeq(PeerRoleID)
  local Content = content
  if nil == Content then
    Content = string.format("Mock incoming text %02d", Seq)
  end
  if "string" ~= type(Content) or "" == Content then
    return false
  end
  local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
  local MessageData = self:Mock_MakeChatMessageProtocolData(PeerRoleID, Seq, true, MessageDataClass.MESSAGE_TYPE_TEXT, Content, 0, self:_Mock_GetCurrentTime())
  if nil == MessageData then
    return false
  end
  if self:_Mock_IsRequestEnabled() and not self:_Mock_AppendServerMessage(PeerRoleID, MessageData, true) then
    return false
  end
  return self:ApplyChatMessageNotify({msg = MessageData})
end

function s_CSM_S_Chat:Mock_NotifyIncomingChatEmoji(peer_role_id, emoji_id)
  local PeerRoleID = ToNonZeroInteger(peer_role_id)
  local EmojiID = nil == emoji_id and 1 or tonumber(emoji_id)
  if nil == PeerRoleID or PeerRoleID < 1 then
    return false
  end
  if nil == EmojiID or EmojiID < 1 or EmojiID ~= math.floor(EmojiID) then
    return false
  end
  local Seq = self:_Mock_GetNextMessageSeq(PeerRoleID)
  local MessageDataClass = self.ParentSubModule.SubModuleConfig.ChatMessageDataClass
  local MessageData = self:Mock_MakeChatMessageProtocolData(PeerRoleID, Seq, true, MessageDataClass.MESSAGE_TYPE_EMOJI, "", EmojiID, self:_Mock_GetCurrentTime())
  if nil == MessageData then
    return false
  end
  if self:_Mock_IsRequestEnabled() and not self:_Mock_AppendServerMessage(PeerRoleID, MessageData, true) then
    return false
  end
  return self:ApplyChatMessageNotify({msg = MessageData})
end

function s_CSM_S_Chat:Mock_ClearChatData()
  self:_Mock_ResetServerData()
  return self:ApplyChatConversationListResponse({
    convs = {}
  })
end

return s_CSM_S_Chat
