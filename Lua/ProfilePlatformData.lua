local ProfilePlatformData = {}
ProfilePlatformData.__metatable = false
ProfilePlatformData.__index = ProfilePlatformData

function ProfilePlatformData:__newindex(key, value)
  _SP.Logger.LogWarn("[ProfilePlatformData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ProfilePlatformData:__tostring()
  return string.format("PlatID: %s, ChannelName: %s, ChannelUID: %s, ChannelUsername: %s", tostring(self.PlatID), tostring(self.ChannelName), tostring(self.ChannelUID), tostring(self.ChannelUsername))
end

function ProfilePlatformData.New()
  return setmetatable({
    PlatID = "",
    ChannelName = "",
    ChannelUID = "",
    ChannelUsername = ""
  }, ProfilePlatformData)
end

function ProfilePlatformData.NewFromInstance(instance)
  local new_instance = ProfilePlatformData.New()
  if type(instance) ~= "table" then
    return new_instance
  end
  new_instance.PlatID = type(instance.PlatID) == "string" and instance.PlatID or ""
  new_instance.ChannelName = "string" == type(instance.ChannelName) and instance.ChannelName or ""
  new_instance.ChannelUID = "string" == type(instance.ChannelUID) and instance.ChannelUID or tostring(instance.ChannelUID or "")
  new_instance.ChannelUsername = "string" == type(instance.ChannelUsername) and instance.ChannelUsername or ""
  return new_instance
end

function ProfilePlatformData.NewFromProtocol(protocol_data)
  local instance = ProfilePlatformData.New()
  instance:ParseFromProtocol(protocol_data)
  return instance
end

function ProfilePlatformData:ParseFromProtocol(protocol_data)
  if type(protocol_data) ~= "table" then
    return
  end
  if protocol_data.plat_id ~= nil then
    self.PlatID = tostring(protocol_data.plat_id)
  end
  if nil ~= protocol_data.channel_name then
    self.ChannelName = tostring(protocol_data.channel_name)
  end
  if nil ~= protocol_data.channel_uid then
    self.ChannelUID = tostring(protocol_data.channel_uid)
  end
  if nil ~= protocol_data.channel_username then
    self.ChannelUsername = tostring(protocol_data.channel_username)
  end
  self:_ClearConstSelf()
end

function ProfilePlatformData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function ProfilePlatformData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function ProfilePlatformData:GetDebugString()
  return ProfilePlatformData.__tostring(self)
end

return ProfilePlatformData
