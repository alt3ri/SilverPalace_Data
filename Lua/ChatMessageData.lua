local ChatMessageData = {}
ChatMessageData.MESSAGE_TYPE_TEXT = 1
ChatMessageData.MESSAGE_TYPE_EMOJI = 2
ChatMessageData.__metatable = false
ChatMessageData.__index = ChatMessageData

function ChatMessageData:__newindex(key, value)
  _SP.Logger.LogWarn("[ChatMessageData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ChatMessageData:__tostring()
  return string.format("Seq: %s, SenderRoleID: %s, ReceiverRoleID: %s, MessageType: %s, Content: %s, EmojiID: %s, SendTime: %s", tostring(self.Seq), tostring(self.SenderRoleID), tostring(self.ReceiverRoleID), tostring(self.MessageType), tostring(self.Content), tostring(self.EmojiID), tostring(self.SendTime))
end

local function ToNonZeroInteger(value)
  local NumberValue = tonumber(value)
  if nil == NumberValue or 0 == NumberValue then
    return nil
  end
  return math.floor(NumberValue)
end

function ChatMessageData.NewFromProtocol(protocol_data)
  if type(protocol_data) ~= "table" then
    return nil
  end
  local Seq = ToNonZeroInteger(protocol_data.seq)
  local SenderRoleID = ToNonZeroInteger(protocol_data.sender_role_id)
  local ReceiverRoleID = ToNonZeroInteger(protocol_data.receiver_role_id)
  local MessageType = math.floor(tonumber(protocol_data.msg_type) or 0)
  if nil == Seq or Seq < 1 or nil == SenderRoleID or nil == ReceiverRoleID then
    return nil
  end
  if MessageType ~= ChatMessageData.MESSAGE_TYPE_TEXT and MessageType ~= ChatMessageData.MESSAGE_TYPE_EMOJI then
    return nil
  end
  local Instance = setmetatable({
    Seq = Seq,
    SenderRoleID = SenderRoleID,
    ReceiverRoleID = ReceiverRoleID,
    MessageType = MessageType,
    Content = type(protocol_data.content) == "string" and protocol_data.content or "",
    EmojiID = math.max(0, math.floor(tonumber(protocol_data.emoji_id) or 0)),
    SendTime = math.max(0, math.floor(tonumber(protocol_data.send_time) or 0))
  }, ChatMessageData)
  return Instance
end

function ChatMessageData.NewFromInstance(instance)
  if type(instance) ~= "table" then
    return nil
  end
  return ChatMessageData.NewFromProtocol({
    seq = instance.Seq,
    sender_role_id = instance.SenderRoleID,
    receiver_role_id = instance.ReceiverRoleID,
    msg_type = instance.MessageType,
    content = instance.Content,
    emoji_id = instance.EmojiID,
    send_time = instance.SendTime
  })
end

function ChatMessageData:GetPeerRoleID(local_role_id)
  if self.SenderRoleID == local_role_id then
    return self.ReceiverRoleID
  end
  if self.ReceiverRoleID == local_role_id then
    return self.SenderRoleID
  end
  return nil
end

function ChatMessageData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function ChatMessageData:GetDebugString()
  return ChatMessageData.__tostring(self)
end

return ChatMessageData
