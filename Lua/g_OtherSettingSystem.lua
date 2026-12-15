local OtherSettingSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local OtherSettingGroupID = 113
local SocialSettingConfigByID = {
  [160003] = {
    SettingTypeName = "FRIEND_SETTING_ALLOW_BE_APPLIED",
    UIToSocialValue = {
      [1] = 1,
      [2] = 0
    },
    SocialToUIValue = {
      [1] = 1,
      [0] = 2
    },
    DefaultSocialValue = 1,
    bDisableWhenSocialRestricted = true
  },
  [160004] = {
    SettingTypeName = "FRIEND_SETTING_PROFILE_VISIBILITY",
    UIToSocialValue = {
      [1] = 2,
      [2] = 1,
      [3] = 0
    },
    SocialToUIValue = {
      [2] = 1,
      [1] = 2,
      [0] = 3
    },
    DefaultSocialValue = 0,
    bDisableWhenSocialRestricted = true
  },
  [160005] = {
    SettingTypeName = "FRIEND_SETTING_PS_CROSS_PLAY_RESTRICTED",
    UIToSocialValue = {
      [1] = 1,
      [2] = 0
    },
    SocialToUIValue = {
      [1] = 1,
      [0] = 2
    },
    DefaultSocialValue = 0,
    bPSOnly = true
  },
  [160006] = {
    SettingTypeName = "FRIEND_SETTING_RECV_SYS_RECOMMEND",
    UIToSocialValue = {
      [1] = 1,
      [2] = 0
    },
    SocialToUIValue = {
      [1] = 1,
      [0] = 2
    },
    DefaultSocialValue = 1,
    bDisableWhenSocialRestricted = true
  },
  [160007] = {
    SettingTypeName = "FRIEND_SETTING_ALLOW_CHAT",
    UIToSocialValue = {
      [1] = 1,
      [2] = 0
    },
    SocialToUIValue = {
      [1] = 1,
      [0] = 2
    },
    DefaultSocialValue = 1,
    bDisableWhenSocialRestricted = true
  }
}

function OtherSettingSystem:OnInitialize()
end

function OtherSettingSystem:OnPostInitialize()
  self.SettingChangedHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self.CalOptionHandle = _SP.GameSettingSystem:RegisterGameSettingCalOptionDelegate(self, self.CalOption)
end

function OtherSettingSystem:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterGameSettingCalOptionDelegate(self.CalOptionHandle)
  _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangedHandle)
  self.CalOptionHandle = nil
  self.SettingChangedHandle = nil
end

function OtherSettingSystem:GetSettingIDs()
  local Groups = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingGroup)
  local Group = Groups and Groups[OtherSettingGroupID]
  return Group and Group.Setting
end

function OtherSettingSystem:IsManagedSetting(SettingID)
  local SettingIDs = self:GetSettingIDs()
  if nil == SettingIDs then
    return false
  end
  for _, ID in ipairs(SettingIDs) do
    if ID == SettingID then
      return true
    end
  end
  return false
end

function OtherSettingSystem:GetValue(SettingID)
  if not self:IsManagedSetting(SettingID) then
    return nil
  end
  return _SP.GameSettingSystem:GetSettingValue(SettingID)
end

function OtherSettingSystem:_GetSocialization()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  return CurrentModule and CurrentModule:GetSubModule("Socialization")
end

function OtherSettingSystem:_IsSocialSettingAvailable(SettingInfo)
  if SettingInfo.bPSOnly ~= true then
    return true
  end
  return false
end

function OtherSettingSystem:_GetSocialSettingUIValue(Socialization, SettingID, SettingInfo)
  if not self:_IsSocialSettingAvailable(SettingInfo) then
    return nil
  end
  local SettingType = Socialization:GetFriendSettingType(SettingInfo.SettingTypeName)
  if nil == SettingType then
    _SP.Logger.LogWarn("[OtherSettingSystem] Social setting type unavailable name=%s", tostring(SettingInfo.SettingTypeName))
    return nil
  end
  local SocialValue = Socialization:GetFriendSettingValue(SettingType)
  if nil == SocialValue then
    SocialValue = SettingInfo.DefaultSocialValue
  end
  local UIValue = SettingInfo.SocialToUIValue[SocialValue]
  if nil == UIValue then
    _SP.Logger.LogWarn("[OtherSettingSystem] Invalid social setting value id=%s value=%s; using default", tostring(SettingID), tostring(SocialValue))
    UIValue = SettingInfo.SocialToUIValue[SettingInfo.DefaultSocialValue]
  end
  return UIValue
end

function OtherSettingSystem:OnSyncSocialSettings()
  local Socialization = self:_GetSocialization()
  if nil == Socialization or type(Socialization.GetFriendSettingType) ~= "function" or "function" ~= type(Socialization.GetFriendSettingValue) then
    return false
  end
  for SettingID, SettingInfo in pairs(SocialSettingConfigByID) do
    local UIValue = self:_GetSocialSettingUIValue(Socialization, SettingID, SettingInfo)
    if nil ~= UIValue and nil ~= _SP.GameSettingSystem:GetSettingOption(SettingID) and _SP.GameSettingSystem:GetSettingValue(SettingID) ~= UIValue then
      _SP.GameSettingSystem:SetSettingValue(SettingID, UIValue, false)
    end
  end
  return true
end

function OtherSettingSystem:CalOption(DefaultOption, LuaObj, OptionCallback)
  local Options = {}
  local Socialization = self:_GetSocialization()
  local bSocialSettingRestricted = nil ~= Socialization and type(Socialization.IsFriendSettingModificationRestricted) == "function" and Socialization:IsFriendSettingModificationRestricted() == true
  local SettingIDs = self:GetSettingIDs()
  if nil ~= SettingIDs then
    for _, SettingID in ipairs(SettingIDs) do
      local DefaultSettingOption = DefaultOption[SettingID]
      if nil ~= DefaultSettingOption then
        local Option = {}
        _SP.DeepCopyTable(DefaultSettingOption, Option)
        local SocialSettingInfo = SocialSettingConfigByID[SettingID]
        if bSocialSettingRestricted and nil ~= SocialSettingInfo and true == SocialSettingInfo.bDisableWhenSocialRestricted then
          Option.bEnable = 0
          Option.bValid = 0
        end
        if nil ~= SocialSettingInfo and true == SocialSettingInfo.bPSOnly then
          Option.bValid = 0
        end
        Options[SettingID] = Option
      end
    end
  end
  OptionCallback(LuaObj, _SP.DataManager.DataEnumTypeConfig.ESubSystemType.Explore, Options, nil)
end

function OtherSettingSystem:OnSettingChanged(ChangedSettingIDs, ChangeSource)
  if "Runtime" ~= ChangeSource then
    return
  end
  local Socialization = self:_GetSocialization()
  if nil == Socialization or type(Socialization.GetFriendSettingType) ~= "function" or "function" ~= type(Socialization.GetFriendSettingValue) or "function" ~= type(Socialization.Request_FriendSettingUpdate) then
    _SP.Logger.LogWarn("[OtherSettingSystem] Socialization setting interface is unavailable")
    return
  end
  for SettingID, bChanged in pairs(ChangedSettingIDs) do
    local SettingInfo = SocialSettingConfigByID[SettingID]
    if true == bChanged and nil ~= SettingInfo and self:_IsSocialSettingAvailable(SettingInfo) then
      local SettingType = Socialization:GetFriendSettingType(SettingInfo.SettingTypeName)
      local UIValue = self:GetValue(SettingID)
      local SocialValue = SettingInfo.UIToSocialValue[UIValue]
      if nil == SettingType or nil == SocialValue then
        _SP.Logger.LogWarn("[OtherSettingSystem] Invalid social setting request id=%s value=%s", tostring(SettingID), tostring(UIValue))
      else
        local CurrentSocialValue = Socialization:GetFriendSettingValue(SettingType)
        if nil == CurrentSocialValue then
          CurrentSocialValue = SettingInfo.DefaultSocialValue
        end
        if SocialValue ~= CurrentSocialValue and not Socialization:Request_FriendSettingUpdate(SettingType, SocialValue) then
          self:OnSyncSocialSettings()
        end
      end
    end
  end
end

return OtherSettingSystem
