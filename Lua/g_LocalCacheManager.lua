local LocalCacheManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
LocalCacheManager.ChgType = {Common = 1, User = 2}
LocalCacheManager.SystemType = {
  Login = "Login",
  Region = "Region",
  FirstLaunch = "FirstLaunch",
  GameSetting = "GameSetting",
  Announcement = "Announcement",
  RepeatableDungeonsGroup = "RepeatableDungeonsGroup",
  WantedPosterLastEnter = "WantedPosterLastEnter",
  CaseBoardEnter = "CaseBoardEnter",
  ShopSkipSeq = "ShopSkipSeq",
  Guide = "Guide",
  Scenario = "Scenario",
  SkinBlindBox = "SkinBlindBox"
}

function LocalCacheManager:OnInitialize()
  _SP.Logger.Log("LocalCacheManager:OnUnInitialize()")
  self.profileName = "g_LocalCacheManager"
  self.UserSetting = {}
  self.CommonSetting = {}
  self.CurUserId = nil
  self.json = require("Util/Json/dkjson")
  self.CommonJsonPath = "LocalCache/Common.json"
  self.UserJsonPath = "LocalCache/"
  self:InitCommonSetting()
  self:InitFirstLaunchState()
  self.MultiCastDelegate_OnSystemChg = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnUserChg = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function LocalCacheManager:OnUnInitialize()
  _SP.Logger.Log("LocalCacheManager:OnUnInitialize()")
end

function LocalCacheManager:InitCommonSetting()
  self.CommonSetting = _SP.FileLoaderHelper.LoadJsonFile(self.CommonJsonPath, "LocalCacheManager", _SP.PathUtil.DirectoryType.Saved) or {}
end

function LocalCacheManager:InitFirstLaunchState()
  local value = self:GetLCCommonSetting(1, self.SystemType.FirstLaunch, "IsFirstLaunch")
  if "false" == value then
    self.IsFirstLaunch = false
  else
    self.IsFirstLaunch = true
  end
end

function LocalCacheManager:GetIsFirstLaunch()
  return self.IsFirstLaunch
end

function LocalCacheManager:MarkFirstLaunchDone()
  self.IsFirstLaunch = false
  self:SaveCommonSetting(1, self.SystemType.FirstLaunch, "IsFirstLaunch", "false")
end

function LocalCacheManager:LoadUserConfig()
  self.UserSetting = _SP.FileLoaderHelper.LoadJsonFile(self.UserJsonPath .. tostring(self.CurUserId) .. ".json", "LocalCacheManager", _SP.PathUtil.DirectoryType.Saved) or {}
end

function LocalCacheManager:SaveSetting(path, config)
  _SP.FileLoaderHelper.SaveJsonFile(path, config, _SP.PathUtil.DirectoryType.Saved)
end

function LocalCacheManager:RegisterTemporaryLiquidPoolChangeDelegate(luaObj, func, ...)
  return self.MultiCastDelegate_OnSystemChg:Register(luaObj, func, ...)
end

function LocalCacheManager:UnRegisterSatietyValueChangeDelegate(bindID)
  self.MultiCastDelegate_OnSystemChg:UnRegister(bindID)
end

function LocalCacheManager:RegisterOnUserChgDelegate(luaObj, func, ...)
  return self.MultiCastDelegate_OnUserChg:Register(luaObj, func, ...)
end

function LocalCacheManager:UnRegisterOnUserChgDelegate(bindID)
  self.MultiCastDelegate_OnUserChg:UnRegister(bindID)
end

function LocalCacheManager:GetBaseArg(pIsCommon)
  local RecordPath = self.UserJsonPath .. tostring(self.CurUserId) .. ".json"
  local TargetTable = self.UserSetting
  local ChangeType = self.ChgType.User
  if pIsCommon then
    RecordPath = self.CommonJsonPath
    TargetTable = self.CommonSetting
    ChangeType = self.ChgType.Common
  end
  return RecordPath, TargetTable, ChangeType
end

function LocalCacheManager:SaveNewSysSetting(pSystem, pValue, pIsCommon)
  local RecordPath, TargetTable, ChangeType = self:GetBaseArg(pIsCommon)
  if nil == RecordPath or "" == RecordPath or nil == TargetTable then
    _SP.Logger.LogError("LocalCacheManager:SaveNewSetting error, RecordPath or TargetTable need to be check")
    return false
  end
  for key, value in pairs(TargetTable) do
    if nil ~= value and nil ~= value.system and value.system == pSystem then
      for tkey, tvalue in pairs(value.versions) do
        if tvalue.version == pValue.version then
          tvalue = pValue
          self:SaveSetting(RecordPath, TargetTable)
          self.MultiCastDelegate_OnSystemChg:Broadcast(ChangeType, pSystem)
          return true
        end
      end
      table.insert(value.versions, 1, pValue)
      self:SaveSetting(RecordPath, TargetTable)
      self.MultiCastDelegate_OnSystemChg:Broadcast(ChangeType, pSystem)
      return true
    end
  end
  local sysTable = {
    system = pSystem,
    versions = {}
  }
  table.insert(sysTable.versions, 1, pValue)
  table.insert(TargetTable, 1, sysTable)
  self:SaveSetting(RecordPath, TargetTable)
  self.MultiCastDelegate_OnSystemChg:Broadcast(ChangeType, pSystem)
  return true
end

function LocalCacheManager:SaveNewSetting(pVsrsion, pSystem, pName, pValue, pIsCommon)
  local RecordPath, TargetTable, ChangeType = self:GetBaseArg(pIsCommon)
  if nil == RecordPath or "" == RecordPath or nil == TargetTable then
    _SP.Logger.LogError("LocalCacheManager:SaveNewSetting error, RecordPath or TargetTable need to be check")
    return false
  end
  for key, value in pairs(TargetTable) do
    if nil ~= value and nil ~= value.system and value.system == pSystem then
      for tkey, tvalue in pairs(value.versions) do
        if tvalue.version == pVsrsion then
          for fkey, fvalue in pairs(tvalue.params) do
            if fvalue.param == pName then
              fvalue.paramValue = pValue
              self:SaveSetting(RecordPath, TargetTable)
              self.MultiCastDelegate_OnSystemChg:Broadcast(ChangeType, pSystem)
              return true
            end
          end
          table.insert(tvalue.params, {param = pName, paramValue = pValue})
          self:SaveSetting(RecordPath, TargetTable)
          self.MultiCastDelegate_OnSystemChg:Broadcast(ChangeType, pSystem)
          return true
        end
      end
      local VersionInfo = {
        version = pVsrsion,
        params = {}
      }
      table.insert(VersionInfo.params, 1, {param = pName, paramValue = pValue})
      table.insert(value.versions, 1, VersionInfo)
      self:SaveSetting(RecordPath, TargetTable)
      self.MultiCastDelegate_OnSystemChg:Broadcast(ChangeType, pSystem)
      return true
    end
  end
  local sysTable = {
    system = pSystem,
    versions = {}
  }
  local VersionInfo = {
    version = pVsrsion,
    params = {}
  }
  table.insert(VersionInfo.params, 1, {param = pName, paramValue = pValue})
  table.insert(sysTable.versions, 1, VersionInfo)
  table.insert(TargetTable, 1, sysTable)
  self:SaveSetting(RecordPath, TargetTable)
  return true
end

function LocalCacheManager:GetSysSetting(pVersion, pSystem, pIsCommon)
  local TargetTable = self.UserSetting
  if pIsCommon then
    TargetTable = self.CommonSetting
  end
  if nil == TargetTable then
    _SP.Logger.Log("LocalCacheManager:GetSetting error ,TargetTable is nil")
    return nil
  end
  if nil == pSystem then
    _SP.Logger.Log("LocalCacheManager:GetSetting error ,pSystem is nil")
    return nil
  end
  for key, value in pairs(TargetTable) do
    if nil ~= value and nil ~= value.system and value.system == pSystem then
      for tkey, tvalue in pairs(value.versions) do
        if tvalue.version == pVersion then
          return tvalue
        end
      end
    end
  end
  _SP.Logger.Log("LocalCacheManager:GetSetting error ,result is nil, check input")
  return nil
end

function LocalCacheManager:GetSetting(pVersion, pSystem, pName, pIsCommon)
  local TargetTable = self.UserSetting
  if pIsCommon then
    TargetTable = self.CommonSetting
  end
  if nil == TargetTable then
    _SP.Logger.Log("LocalCacheManager:Cannot get setting from local cached json files, TargetTable is nil. This is normal for first launch or first setting action")
    return ""
  end
  if nil == pSystem then
    _SP.Logger.Log("LocalCacheManager:Cannot get setting from local cached json files, pSystem is nil. There is no such config in the json cache. This is normal for first launch or first setting action")
    return ""
  end
  if nil == pName then
    _SP.Logger.Log("LocalCacheManager:Cannot get setting from local cached json files, pName is nil. There is no such setting name in the json cache. This is normal for first launch or first setting action")
    return ""
  end
  for key, value in pairs(TargetTable) do
    if nil ~= value and nil ~= value.system and value.system == pSystem then
      for tkey, tvalue in pairs(value.versions) do
        if tvalue.version == pVersion then
          for fkey, fvalue in pairs(tvalue.params) do
            if fvalue.param == pName then
              return fvalue.paramValue
            end
          end
        end
      end
    end
  end
  _SP.Logger.Log("LocalCacheManager:GetSetting error ,result is nil, check input")
  return ""
end

function LocalCacheManager:SaveCommonSetting(pVsrsion, pSystem, pName, pValue)
  if self.CommonSetting == nil then
    _SP.Logger.Log("LocalCacheManager:SaveCommonSetting error ,self.CommonSetting is nil")
    return false
  end
  return self:SaveNewSetting(pVsrsion, pSystem, pName, pValue, true)
end

function LocalCacheManager:SaveCommonSysSetting(pSystem, pValue)
  if self.CommonSetting == nil then
    _SP.Logger.Log("LocalCacheManager:SaveCommonSetting error ,self.CommonSetting is nil")
    return false
  end
  return self:SaveNewSysSetting(pSystem, pValue, true)
end

function LocalCacheManager:SaveUserSetting(pVsrsion, pSystem, pName, pValue)
  if self.UserSetting == nil then
    _SP.Logger.Log("LocalCacheManager:SaveUserSetting error ,self.UserSetting is nil")
    return false
  end
  return self:SaveNewSetting(pVsrsion, pSystem, pName, pValue, false)
end

function LocalCacheManager:SaveUserSysSetting(pSystem, pValue)
  if self.UserSetting == nil then
    _SP.Logger.Log("LocalCacheManager:SaveUserSetting error ,self.UserSetting is nil")
    return false
  end
  return self:SaveNewSysSetting(pSystem, pValue, false)
end

function LocalCacheManager:GetLCUserSetting(pVsersion, pSystem, pName)
  return self:GetSetting(pVsersion, pSystem, pName, false)
end

function LocalCacheManager:GetLCUserSysSetting(pVsersion, pSystem)
  return self:GetSysSetting(pVsersion, pSystem, false)
end

function LocalCacheManager:GetLCCommonSetting(pVsersion, pSystem, pName)
  return self:GetSetting(pVsersion, pSystem, pName, true)
end

function LocalCacheManager:GetLCCommonSysSetting(pVsersion, pSystem)
  return self:GetSysSetting(pVsersion, pSystem, true)
end

function LocalCacheManager:SetUser(userId)
  if nil == userId or "" == userId then
    _SP.Logger.Log("LocalCacheManager:SetUser error , userId = nil or userId = '' , check input")
    return false
  end
  if self.CurUserId == userId then
    _SP.Logger.Log("LocalCacheManager:SetUser error , self.CurUserId == userId , check input")
    return false
  end
  self.CurUserId = userId
  self:LoadUserConfig()
  self.MultiCastDelegate_OnUserChg:Broadcast()
  return true
end

function LocalCacheManager:DeleteUserConfig(userId)
  if nil == userId or "" == userId then
    _SP.Logger.Log("LocalCacheManager:DeleteUserConfig error , userId = nil or userId = '' , check input")
    return false
  end
  if self.CurUserId == userId then
    self.UserSetting = {}
  end
  _SP.FileLoaderHelper.DeleteJsonFile(self.UserJsonPath .. tostring(userId) .. ".json")
  return true
end

return LocalCacheManager
