local ChatConversationData = {}
ChatConversationData.__metatable = false
ChatConversationData.__index = ChatConversationData

function ChatConversationData:__newindex(key, value)
  _SP.Logger.LogWarn("[ChatConversationData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ChatConversationData:__tostring()
  return string.format("PeerRoleID: %s, LastRecvSeq: %s, LastReadSeq: %s, UnreadCount: %s, LastMessageTime: %s", tostring(self.PeerRoleID), tostring(self.LastRecvSeq), tostring(self.LastReadSeq), tostring(self.UnreadCount), tostring(self.LastMessageTime))
end

local function ToNonNegativeInteger(value)
  return math.max(0, math.floor(tonumber(value) or 0))
end

local function RefreshUnreadCount(instance)
  instance.UnreadCount = math.max(0, instance.LastRecvSeq - instance.LastReadSeq)
end

function ChatConversationData.New(peer_role_id)
  local PeerRoleID = tonumber(peer_role_id)
  if nil == PeerRoleID or 0 == PeerRoleID then
    return nil
  end
  local Instance = setmetatable({
    PeerRoleID = PeerRoleID,
    LastRecvSeq = 0,
    LastReadSeq = 0,
    UnreadCount = 0,
    LastMessageTime = 0
  }, ChatConversationData)
  return Instance
end

function ChatConversationData.NewFromInstance(instance)
  if type(instance) ~= "table" then
    return nil
  end
  local NewInstance = ChatConversationData.New(instance.PeerRoleID)
  if nil == NewInstance then
    return nil
  end
  NewInstance:UpdateUnreadSequence(instance.LastRecvSeq, instance.LastReadSeq)
  NewInstance.LastMessageTime = ToNonNegativeInteger(instance.LastMessageTime)
  return NewInstance
end

function ChatConversationData.NewFromProtocol(protocol_data)
  if type(protocol_data) ~= "table" then
    return nil
  end
  local Instance = ChatConversationData.New(protocol_data.peer_role_id)
  if nil == Instance then
    return nil
  end
  Instance:UpdateUnreadSequence(protocol_data.last_recv_seq, protocol_data.last_read_seq)
  Instance.LastMessageTime = ToNonNegativeInteger(protocol_data.last_msg_time)
  return Instance
end

function ChatConversationData:UpdateUnreadSequence(last_recv_seq, last_read_seq)
  self.LastRecvSeq = ToNonNegativeInteger(last_recv_seq)
  self.LastReadSeq = ToNonNegativeInteger(last_read_seq)
  RefreshUnreadCount(self)
end

function ChatConversationData:UpdateLastRecvSeq(last_recv_seq)
  local LastRecvSeq = ToNonNegativeInteger(last_recv_seq)
  if LastRecvSeq <= self.LastRecvSeq then
    return false
  end
  self.LastRecvSeq = LastRecvSeq
  RefreshUnreadCount(self)
  return true
end

function ChatConversationData:UpdateLastReadSeq(last_read_seq)
  local LastReadSeq = ToNonNegativeInteger(last_read_seq)
  if LastReadSeq <= self.LastReadSeq then
    return false
  end
  self.LastReadSeq = LastReadSeq
  RefreshUnreadCount(self)
  return true
end

function ChatConversationData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function ChatConversationData:GetDebugString()
  return ChatConversationData.__tostring(self)
end

return ChatConversationData
