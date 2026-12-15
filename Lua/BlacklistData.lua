local ProfileData = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfileData")
local BlacklistData = {}
BlacklistData.__metatable = false
BlacklistData.__index = BlacklistData

function BlacklistData:__newindex(key, value)
  _SP.Logger.LogWarn("[BlacklistData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function BlacklistData:__tostring()
  return string.format("%s, bOnline: %s, LastOnlineTime: %s, AddTime: %s", ProfileData.__tostring(self.Profile), tostring(self.bOnline), tostring(self.LastOnlineTime), tostring(self.AddTime))
end

function BlacklistData.New(uid)
  local instance = setmetatable({
    Profile = ProfileData.New(uid),
    bOnline = false,
    LastOnlineTime = 0,
    AddTime = 0
  }, BlacklistData)
  return instance
end

function BlacklistData.NewFromInstance(instance)
  local new_instance = BlacklistData.New(instance.Profile.UID)
  new_instance.Profile = ProfileData.NewFromInstance(instance.Profile)
  new_instance.bOnline = instance.bOnline == true
  new_instance.LastOnlineTime = math.floor(tonumber(instance.LastOnlineTime) or 0)
  new_instance.AddTime = math.floor(tonumber(instance.AddTime) or 0)
  return new_instance
end

function BlacklistData.NewFromProtocol(protocol_data)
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
    AddTime = math.floor(tonumber(protocol_data.add_time) or 0)
  }, BlacklistData)
  return instance
end

function BlacklistData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function BlacklistData:GetDebugString()
  return BlacklistData.__tostring(self)
end

return BlacklistData
