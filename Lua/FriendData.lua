local ProfileData = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfileData")
local FriendData = {}
FriendData.__metatable = false
FriendData.__index = FriendData

function FriendData:__newindex(key, value)
  _SP.Logger.LogWarn("[FriendData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function FriendData:__tostring()
  local display_character_string_list = {}
  for index, display_character_data in ipairs(self.Profile.DisplayCharacterList or {}) do
    local character_data = display_character_data.CharacterData
    display_character_string_list[#display_character_string_list + 1] = string.format("{Index: %s, InstID: %s, CharacterID: %s, Level: %s, BreakLevel: %s, Constellation: %s, bComplete: %s}", tostring(index), tostring(display_character_data:GetInstID()), tostring(display_character_data:GetCharacterID()), tostring(display_character_data:GetLevel()), tostring(character_data and character_data.break_level or 0), tostring(display_character_data:GetConstellation()), tostring(display_character_data:IsCompleteData()))
  end
  return string.format("%s, RemarkName: %s, bOnline: %s, LastOnlineTime: %s, AddFriendTime: %s, DisplayCharacterList: [%s]", ProfileData.__tostring(self.Profile), tostring(self.RemarkName), tostring(self.bOnline), tostring(self.LastOnlineTime), tostring(self.AddFriendTime), table.concat(display_character_string_list, ", "))
end

function FriendData.New(uid)
  local instance = setmetatable({
    Profile = ProfileData.New(uid),
    RemarkName = "",
    bOnline = false,
    LastOnlineTime = 0,
    AddFriendTime = 0
  }, FriendData)
  return instance
end

function FriendData.NewFromInstance(instance)
  local new_instance = FriendData.New(instance.Profile.UID)
  new_instance.Profile = ProfileData.NewFromInstance(instance.Profile)
  new_instance.RemarkName = type(instance.RemarkName) == "string" and instance.RemarkName or ""
  new_instance.bOnline = instance.bOnline == true
  new_instance.LastOnlineTime = math.floor(tonumber(instance.LastOnlineTime) or 0)
  new_instance.AddFriendTime = math.floor(tonumber(instance.AddFriendTime) or 0)
  return new_instance
end

function FriendData.NewFromProtocol(protocol_data)
  if nil == protocol_data or nil == protocol_data.profile_data then
    return nil
  end
  local profile = ProfileData.NewFromProtocol(protocol_data.profile_data)
  if nil == profile then
    return nil
  end
  local instance = setmetatable({
    Profile = profile,
    RemarkName = type(protocol_data.remark_name) == "string" and protocol_data.remark_name or "",
    bOnline = protocol_data.is_online == true,
    LastOnlineTime = math.floor(tonumber(protocol_data.last_online_time) or 0),
    AddFriendTime = math.floor(tonumber(protocol_data.add_friend_time) or 0)
  }, FriendData)
  return instance
end

function FriendData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function FriendData:GetDebugString()
  return FriendData.__tostring(self)
end

return FriendData
