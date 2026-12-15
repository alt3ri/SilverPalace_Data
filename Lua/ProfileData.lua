local ProfileDisplayCharacterData = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfileDisplayCharacterData")
local ProfilePlatformData = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfilePlatformData")
local ProfileData = {}
ProfileData.__metatable = false
ProfileData.__index = ProfileData

function ProfileData:__newindex(key, value)
  _SP.Logger.LogWarn("[ProfileData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ProfileData:__tostring()
  return string.format("UID: %s, Name: %s, NameCode: %s, Gender: %s, Level: %s, HeadIconID: %s, HeadFrameID: %s, TitleID: %s, DecorationID: %s, ShowGameProgress: %s, WorldLevel: %s, CharacterUnlockCount: %s, MotiveUnlockCount: %s, IntelCenterLevel: %s, RealtyLevel: %s, AchievementLowCount: %s, AchievementMiddleCount: %s, AchievementHighCount: %s, PlatformData: %s, ProfileVisibility: %s", tostring(self.UID), tostring(self.Name), tostring(self.NameCode), tostring(self.Gender), tostring(self.Level), tostring(self.HeadIconID), tostring(self.HeadFrameID), tostring(self.TitleID), tostring(self.DecorationID), tostring(self.ShowGameProgress), tostring(self.WorldLevel), tostring(self.CharacterUnlockCount), tostring(self.MotiveUnlockCount), tostring(self.IntelCenterLevel), tostring(self.RealtyLevel), tostring(self.AchievementLowCount), tostring(self.AchievementMiddleCount), tostring(self.AchievementHighCount), ProfilePlatformData.__tostring(self.PlatformData), tostring(self.ProfileVisibility))
end

function ProfileData.New(uid)
  local instance = setmetatable({
    _data_timestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0,
    UID = uid or 0,
    Name = "",
    NameCode = 0,
    Level = 1,
    Gender = _SP.MsgEnum.EnmGender.ENM_GENDER_INVALID,
    HeadIconID = 0,
    HeadFrameID = 0,
    TitleID = 0,
    DecorationID = 0,
    Introduction = "",
    DisplayCharacterList = {},
    ShowGameProgress = true,
    WorldLevel = 0,
    CharacterUnlockCount = 0,
    MotiveUnlockCount = 0,
    IntelCenterLevel = 0,
    RealtyLevel = 0,
    AchievementLowCount = 0,
    AchievementMiddleCount = 0,
    AchievementHighCount = 0,
    PlatformData = ProfilePlatformData.New(),
    ProfileVisibility = 0
  }, ProfileData)
  return instance
end

function ProfileData.NewFromInstance(instance)
  local new_instance = ProfileData.New(instance.UID)
  new_instance._data_timestamp = instance._data_timestamp
  new_instance.Name = instance.Name
  new_instance.NameCode = instance.NameCode
  new_instance.Level = instance.Level
  new_instance.Gender = instance.Gender
  new_instance.HeadIconID = instance.HeadIconID
  new_instance.HeadFrameID = instance.HeadFrameID
  new_instance.TitleID = instance.TitleID
  new_instance.DecorationID = instance.DecorationID
  new_instance.Introduction = instance.Introduction
  new_instance.ShowGameProgress = instance.ShowGameProgress
  new_instance.WorldLevel = instance.WorldLevel
  new_instance.CharacterUnlockCount = instance.CharacterUnlockCount
  new_instance.MotiveUnlockCount = instance.MotiveUnlockCount
  new_instance.IntelCenterLevel = instance.IntelCenterLevel
  new_instance.RealtyLevel = instance.RealtyLevel
  new_instance.AchievementLowCount = instance.AchievementLowCount
  new_instance.AchievementMiddleCount = instance.AchievementMiddleCount
  new_instance.AchievementHighCount = instance.AchievementHighCount
  new_instance.PlatformData = ProfilePlatformData.NewFromInstance(instance.PlatformData)
  new_instance.ProfileVisibility = instance.ProfileVisibility
  for index, display_character_data in ipairs(instance.DisplayCharacterList) do
    new_instance.DisplayCharacterList[index] = ProfileDisplayCharacterData.NewFromInstance(display_character_data)
    new_instance.DisplayCharacterList[index]:SetOwnerProfileData(new_instance)
  end
  return new_instance
end

function ProfileData.NewFromProtocol(protocol_data)
  if nil == protocol_data then
    return nil
  end
  local instance = ProfileData.New(protocol_data.uid or 0)
  instance:ParseFromProtocol(protocol_data)
  return instance
end

function ProfileData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function ProfileData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function ProfileData:ParseFromProtocol(protocol_data)
  if nil == protocol_data then
    return
  end
  self._data_timestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0
  local field_map = {
    Name = "name",
    NameCode = "name_code",
    Level = "level",
    Gender = "gender",
    HeadIconID = "head_icon_id",
    HeadFrameID = "head_frame_id",
    TitleID = "title_id",
    DecorationID = "decoration_id",
    Introduction = "introduction",
    ShowGameProgress = "show_game_progress",
    WorldLevel = "world_level",
    CharacterUnlockCount = "character_unlock_count",
    MotiveUnlockCount = "motive_unlock_count",
    IntelCenterLevel = "intel_center_level",
    RealtyLevel = "realty_level",
    AchievementLowCount = "achievement_low_count",
    AchievementMiddleCount = "achievement_middle_count",
    AchievementHighCount = "achievement_high_count",
    ProfileVisibility = "profile_visibility"
  }
  for field_name, protocol_field_name in pairs(field_map) do
    local value = protocol_data[protocol_field_name]
    if nil ~= value then
      self[field_name] = value
    end
  end
  local EnmGender = _SP.MsgEnum.EnmGender
  if type(self.Gender) ~= "number" or self.Gender <= EnmGender.ENM_GENDER_INVALID or self.Gender >= EnmGender.ENM_GENDER_MAX then
    self.Gender = EnmGender.ENM_GENDER_INVALID
  end
  if nil ~= protocol_data.display_character_list then
    local old_display_character_map = {}
    for _, display_character_data in ipairs(self.DisplayCharacterList) do
      old_display_character_map[display_character_data:GetInstID()] = display_character_data
    end
    local retained_display_character_map = {}
    local display_character_list = {}
    for _, brief_protocol_data in ipairs(protocol_data.display_character_list) do
      local display_character_data = old_display_character_map[brief_protocol_data.inst_id]
      if nil == display_character_data then
        display_character_data = ProfileDisplayCharacterData.NewFromBriefProtocol(brief_protocol_data)
      elseif not display_character_data:IsCompleteData() then
        display_character_data:ParseFromBriefProtocol(brief_protocol_data)
      end
      if nil ~= display_character_data then
        display_character_data:SetOwnerProfileData(self)
        retained_display_character_map[display_character_data] = true
        display_character_list[#display_character_list + 1] = display_character_data
      end
    end
    for _, display_character_data in ipairs(self.DisplayCharacterList) do
      if not retained_display_character_map[display_character_data] then
        display_character_data:SetOwnerProfileData(nil)
      end
    end
    self.DisplayCharacterList = display_character_list
  end
  if nil ~= protocol_data.platform_data then
    self.PlatformData:ParseFromProtocol(protocol_data.platform_data)
  end
  self:_ClearConstSelf()
end

function ProfileData:FindDisplayCharacterData(inst_id)
  for _, display_character_data in ipairs(self.DisplayCharacterList) do
    if display_character_data:GetInstID() == inst_id then
      return display_character_data
    end
  end
  return nil
end

function ProfileData:GetNameWithCode()
  return string.format("%s#%04d", self.Name, self.NameCode)
end

function ProfileData:IsExpired()
  local cache_secs = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_ProfileConstConfig, "ProfileCacheSeconds"))
  if nil == cache_secs then
    return false
  end
  return self._data_timestamp + cache_secs < (_SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or math.huge)
end

function ProfileData:GetDebugString()
  return ProfileData.__tostring(self)
end

return ProfileData
