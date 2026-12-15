local ProfileData = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfileData")
local FriendSearchResultData = {}
FriendSearchResultData.__metatable = false
FriendSearchResultData.__index = FriendSearchResultData

function FriendSearchResultData:__newindex(key, value)
  _SP.Logger.LogWarn("[FriendSearchResultData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function FriendSearchResultData:__tostring()
  return string.format("%s, bOnline: %s, LastOnlineTime: %s, bHasSentFriendApply: %s, bInMyBlacklist: %s", ProfileData.__tostring(self.Profile), tostring(self.bOnline), tostring(self.LastOnlineTime), tostring(self.bHasSentFriendApply), tostring(self.bInMyBlacklist))
end

function FriendSearchResultData.New(uid)
  local instance = setmetatable({
    Profile = ProfileData.New(uid),
    bOnline = false,
    LastOnlineTime = 0,
    bHasSentFriendApply = false,
    bInMyBlacklist = false
  }, FriendSearchResultData)
  return instance
end

function FriendSearchResultData.NewFromInstance(instance)
  local new_instance = FriendSearchResultData.New(instance.Profile.UID)
  new_instance.Profile = ProfileData.NewFromInstance(instance.Profile)
  new_instance.bOnline = instance.bOnline == true
  new_instance.LastOnlineTime = math.floor(tonumber(instance.LastOnlineTime) or 0)
  new_instance.bHasSentFriendApply = true == instance.bHasSentFriendApply
  new_instance.bInMyBlacklist = true == instance.bInMyBlacklist
  return new_instance
end

function FriendSearchResultData.NewFromProtocol(protocol_data)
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
    bHasSentFriendApply = true == protocol_data.has_sent_friend_apply,
    bInMyBlacklist = true == protocol_data.in_my_blacklist
  }, FriendSearchResultData)
  return instance
end

function FriendSearchResultData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

return FriendSearchResultData
