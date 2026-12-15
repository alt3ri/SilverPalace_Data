local ProfileData = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfileData")
local FriendApplyData = {}
FriendApplyData.__metatable = false
FriendApplyData.__index = FriendApplyData

function FriendApplyData:__newindex(key, value)
  _SP.Logger.LogWarn("[FriendApplyData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function FriendApplyData:__tostring()
  return string.format("%s, bOnline: %s, LastOnlineTime: %s, ApplyTime: %s, ExpireTime: %s", ProfileData.__tostring(self.Profile), tostring(self.bOnline), tostring(self.LastOnlineTime), tostring(self.ApplyTime), tostring(self.ExpireTime))
end

function FriendApplyData.New(uid)
  local instance = setmetatable({
    Profile = ProfileData.New(uid),
    bOnline = false,
    LastOnlineTime = 0,
    ApplyTime = 0,
    ExpireTime = 0
  }, FriendApplyData)
  return instance
end

function FriendApplyData.NewFromInstance(instance)
  local new_instance = FriendApplyData.New(instance.Profile.UID)
  new_instance.Profile = ProfileData.NewFromInstance(instance.Profile)
  new_instance.bOnline = instance.bOnline == true
  new_instance.LastOnlineTime = math.floor(tonumber(instance.LastOnlineTime) or 0)
  new_instance.ApplyTime = math.floor(tonumber(instance.ApplyTime) or 0)
  new_instance.ExpireTime = math.floor(tonumber(instance.ExpireTime) or 0)
  return new_instance
end

function FriendApplyData.NewFromProtocol(protocol_data)
  if nil == protocol_data or nil == protocol_data.profile_data then
    return nil
  end
  local profile = ProfileData.NewFromProtocol(protocol_data.profile_data)
  if nil == profile then
    return nil
  end
  local instance = setmetatable({
    Profile = profile,
    bOnline = protocol_data.is_online == true,
    LastOnlineTime = math.floor(tonumber(protocol_data.last_online_time) or 0),
    ApplyTime = math.floor(tonumber(protocol_data.apply_time) or 0),
    ExpireTime = math.floor(tonumber(protocol_data.expire_time) or 0)
  }, FriendApplyData)
  return instance
end

function FriendApplyData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

return FriendApplyData
