local s_CSM_GSC_GameSettingCenter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local json = require("Util/Json/dkjson")
local NetWorkState = {
  None = 1,
  ResSetting = 2,
  ResSettingFinish = 3,
  SetSetting = 4,
  SetSettingFinish = 5
}
local LocalCacheInfo = {
  INIT_WAITING_LIST_KEY = "SM_Common_GameSetting_NetWorkData",
  LOCAL_CACHE_GAME_SETTING_SAVE_INDEX = 1,
  GAME_SETTING_VERSION = 1,
  LOCAL_CACHE_VERSION_SAVE_INDEX = 0,
  GAME_SETTING_VERSION_SAVE_KEY = "GameSettingVersion",
  LOCAL_COMMON_SAVE_KEY = "LocalCommonSetting",
  SERVER_USER_SAVE_KEY = "ServerUserSetting",
  CUSTOM_LOCAL_COMMON_SAVE_KEY = "CustomLocalCommonSetting",
  CUSTOM_SERVER_USER_SAVE_KEY = "CustomServerUserSetting"
}
local PLATFORM_DEFAULT_OVERRIDE = {
  [_SP.DataManager.DataEnumTypeConfig.ESettingID.VehicleSprintInputMode] = 1,
  [_SP.DataManager.DataEnumTypeConfig.ESettingID.DifficultySelection] = 1,
  [_SP.DataManager.DataEnumTypeConfig.ESettingID.DefenseAssist] = 2,
  [_SP.DataManager.DataEnumTypeConfig.ESettingID.OffensiveAssist] = 2,
  [_SP.DataManager.DataEnumTypeConfig.ESettingID.AutoExecute] = 2,
  [_SP.DataManager.DataEnumTypeConfig.ESettingID.AutoUltimate] = 2,
  [_SP.DataManager.DataEnumTypeConfig.ESettingID.AutoSwitch] = 2
}

function s_CSM_GSC_GameSettingCenter:OnConstruct(waitingList)
  self._defaultOption = nil
  self._serverUserSetting = nil
  self._customUserSetting = nil
  self._netWorkState = NetWorkState.None
  self._CurrentGameSettingVersion = 0
  self._CurrentServerSettingVersion = 0
  self._settingConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingConfig)
  self._settingTypeDiscreteDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingTypeDiscreteDisplay)
  self._settingTypeInputKeyDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingTypeInputKeyDisplay)
  self._coreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.ResServerUserSettingHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_SETTING.cmd, self, self._resServerUserSettingRsp)
  self.SetServerUserSettingHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_SET_SETTING.cmd, self, self._setServerUserSettingRsp)
  self.SetLanguageRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SET_LANGUAGE_RSP.cmd, self, self._onSetLanguageRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnectingEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.NetReconnectAckEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReconnectAck)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self:_checkGameSettingVersion()
  self:_calDefaultOption()
  self:_initDelegates()
end

function s_CSM_GSC_GameSettingCenter:OnInitializeNetworkData(waitingList)
  self:_loadServerUserSetting(waitingList)
end

function s_CSM_GSC_GameSettingCenter:OnInitialize(waitingList)
  self:_loadLocalCommonSetting()
  self:_loadCustomLocalCommonSetting()
  self:_saveLocalCommonSetting()
  self:_saveCustomLocalCommonSetting()
  self:_saveGameSettingVersion()
end

function s_CSM_GSC_GameSettingCenter:OnActive()
end

function s_CSM_GSC_GameSettingCenter:OnClear(waitingList)
  if self._coreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._coreTickHandle)
    self._coreTickHandle = nil
  end
  if self.ResServerUserSettingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ResServerUserSettingHandle)
    self.ResServerUserSettingHandle = nil
  end
  if self.SetServerUserSettingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SetServerUserSettingHandle)
    self.SetServerUserSettingHandle = nil
  end
  if self.SetLanguageRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SetLanguageRspHandle)
    self.SetLanguageRspHandle = nil
  end
  if self.NetReconnectingEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingEventID)
    self.NetReconnectingEventID = nil
  end
  if self.NetReconnectAckEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckEventID)
    self.NetReconnectAckEventID = nil
  end
  if self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
end

function s_CSM_GSC_GameSettingCenter:OnUnInitialize()
  self:_uninitDelegates()
end

function s_CSM_GSC_GameSettingCenter:OnCoreTick(DeltaTime)
  if self._netWorkState == NetWorkState.ResSettingFinish then
    self._netWorkState = NetWorkState.None
    self:_onGetServerUserSetting()
  elseif self._netWorkState == NetWorkState.SetSettingFinish then
    self._netWorkState = NetWorkState.None
    self:_saveServerUserSetting()
    self:_saveCustomServerUserSetting()
  end
end

function s_CSM_GSC_GameSettingCenter:_checkGameSettingVersion()
  local GameSettingVersion = _SP.LocalCacheManager:GetLCCommonSetting(LocalCacheInfo.LOCAL_CACHE_VERSION_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.GAME_SETTING_VERSION_SAVE_KEY)
  self._CurrentGameSettingVersion = "" == GameSettingVersion and 0 or GameSettingVersion
  _SP.GameSettingSystem:SetGameSettingVersion(self._CurrentGameSettingVersion)
end

function s_CSM_GSC_GameSettingCenter:_calDefaultOption()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_calDefaultOption")
  if self._defaultOption ~= nil then
    _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_calDefaultOption already cal default option")
    return
  end
  local DefaultOptions = {}
  for SettingID, SettingInfo in pairs(self._settingConfigTable) do
    local SettingType = SettingInfo.Type
    local OptionInfo
    if SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
      OptionInfo = self:_calDefaultOptionForDiscrete(SettingID, SettingInfo)
    elseif SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Float then
      OptionInfo = self:_calDefaultOptionForFloat(SettingID, SettingInfo)
    elseif SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.InputKey then
      OptionInfo = self:_calDefaultOptionForInputKey(SettingID, SettingInfo)
    end
    if OptionInfo then
      DefaultOptions[SettingID] = OptionInfo
    else
      _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOption SettingID: %d OptionInfo is nil!", SettingID)
    end
  end
  self._defaultOption = DefaultOptions
end

function s_CSM_GSC_GameSettingCenter:_calDefaultOptionForDiscrete(SettingID, SettingInfo)
  local OptionInfo
  local DefaultValue = math.tointeger(SettingInfo.Default)
  local PlatformDefault = PLATFORM_DEFAULT_OVERRIDE[SettingID]
  if PlatformDefault then
    DefaultValue = PlatformDefault
  end
  local DiscreteOptionConfig = SettingInfo.OptionID[1] and self._settingTypeDiscreteDisplayTable[SettingInfo.OptionID[1]] or nil
  if not DiscreteOptionConfig then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOptionForDiscrete SettingID: %d DiscreteOptionConfig is nil!", SettingID)
    return nil
  end
  if not DefaultValue then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOptionForDiscrete SettingID: %d DefaultValue is not integer!", SettingID)
    return nil
  end
  local Option = {}
  local OptionNumInConfig = #DiscreteOptionConfig.OptionDisplay
  for i = 1, OptionNumInConfig do
    Option[i] = 1
  end
  OptionInfo = {
    bEnable = SettingInfo.bEnable or 1,
    bValid = SettingInfo.bValid or 1,
    bReadOnly = SettingInfo.bReadOnly,
    bRestart = SettingInfo.bRestart or 0,
    Default = DefaultValue,
    Option = Option
  }
  return OptionInfo
end

function s_CSM_GSC_GameSettingCenter:_calDefaultOptionForFloat(SettingID, SettingInfo)
  local OptionInfo
  local DefaultValue = tonumber(SettingInfo.Default)
  if not DefaultValue then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOptionForFloat SettingID: %d DefaultValue is not number!", SettingID)
    return nil
  end
  local FloatRange = SettingInfo.FloatRange
  if #FloatRange < 2 then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOptionForFloat SettingID: %d FloatRange length invalid!", SettingID)
    return nil
  end
  local Min = FloatRange[1]
  local Max = FloatRange[2]
  OptionInfo = {
    bEnable = SettingInfo.bEnable or 1,
    bValid = SettingInfo.bValid or 1,
    bReadOnly = SettingInfo.bReadOnly,
    bRestart = SettingInfo.bRestart or 0,
    Default = DefaultValue,
    Option = {Min = Min, Max = Max}
  }
  return OptionInfo
end

function s_CSM_GSC_GameSettingCenter:_calDefaultOptionForInputKey(SettingID, SettingInfo)
  local OptionInfo
  local DefaultValue = SettingInfo.Default
  local CommonOptionBlacklist
  if SettingInfo.OptionID[1] and SettingInfo.OptionID[1] > 0 then
    local DisplayOptionConfig = self._settingTypeInputKeyDisplayTable[SettingInfo.OptionID[1]]
    if not DisplayOptionConfig then
      _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOptionForDiscrete SettingID: %d , DisplayOptionConfig OptionID index 1 is nil!", SettingID)
      return nil
    end
    CommonOptionBlacklist = DisplayOptionConfig.KeyList
  end
  local CommonOptionWhitelist
  if SettingInfo.OptionID[2] and SettingInfo.OptionID[2] > 0 then
    local DisplayOptionConfig = self._settingTypeInputKeyDisplayTable[SettingInfo.OptionID[2]]
    if not DisplayOptionConfig then
      _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOptionForDiscrete SettingID: %d , DisplayOptionConfig OptionID index 1 is nil!", SettingID)
      return nil
    end
    CommonOptionWhitelist = DisplayOptionConfig.KeyList
  end
  if not DefaultValue then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calDefaultOptionForDiscrete SettingID: %d DefaultValue is not integer!", SettingID)
    return nil
  end
  OptionInfo = {
    bEnable = SettingInfo.bEnable or 1,
    bValid = SettingInfo.bValid or 1,
    bReadOnly = SettingInfo.bReadOnly,
    bRestart = SettingInfo.bRestart or 0,
    Default = DefaultValue,
    OptionBlacklist = CommonOptionBlacklist,
    Option = CommonOptionWhitelist
  }
  return OptionInfo
end

function s_CSM_GSC_GameSettingCenter:_initDelegates()
  _SP.GameSettingSystem:BindSaveGameSettingDelegate(self, self._saveGameSetting)
  _SP.GameSettingSystem:BindGameCustomSettingSaveDelegate(self, self._saveGameCustomSetting)
  _SP.GameSettingSystem:BindCalSettingOptDelegate(self, self._calOptions)
  if not self.GameSettingChangedBindID then
    self.GameSettingChangedBindID = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self._onGameSettingChanged)
  end
end

function s_CSM_GSC_GameSettingCenter:_uninitDelegates()
  _SP.GameSettingSystem:UnBindSaveGameSettingDelegate()
  _SP.GameSettingSystem:UnBindGameCustomSettingSaveDelegate()
  _SP.GameSettingSystem:UnBindCalSettingOptDelegate()
  if self.GameSettingChangedBindID then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.GameSettingChangedBindID)
    self.GameSettingChangedBindID = nil
  end
  self._serverUserSetting = nil
  self._customUserSetting = nil
end

function s_CSM_GSC_GameSettingCenter:_parseSettingData(SettingData, bForceUpdate)
  local SettingValues = {}
  if not SettingData or "" == SettingData or bForceUpdate then
    for _, Type in pairs(_SP.DataManager.DataEnumTypeConfig.ESubSystemType) do
      local SettingValue = _SP.GameSettingSystem:GetEmptySetting()
      SettingValues[Type] = SettingValue
    end
    return SettingValues
  end
  for Key, Setting in pairs(SettingData) do
    if type(Setting) == "table" then
      local SettingValue = _SP.GameSettingSystem:GetEmptySetting()
      SettingValue.sub_version = Setting.sub_version or 0
      local SettingList = SettingValue.setting_list
      if Setting.setting_list then
        for SettingIDStr, SettingItem in pairs(Setting.setting_list) do
          local SettingID = tonumber(SettingIDStr)
          if SettingID then
            SettingList[SettingID] = SettingItem
          else
            _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_parseSettingData SettingID: %s is not number!", SettingIDStr)
          end
        end
      else
        _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_parseSettingData setting_list is nil!")
      end
      SettingValues[Key] = SettingValue
    else
      _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_parseSettingData invalid Setting, Key: %s, Type: %s", tostring(Key), type(Setting))
    end
  end
  return SettingValues
end

function s_CSM_GSC_GameSettingCenter:_parseCustomSettingData(SettingData, bForceUpdate)
  local SettingValues = {}
  if not SettingData or "" == SettingData or bForceUpdate then
    return SettingValues
  end
  for SettingIDStr, SettingItem in pairs(SettingData) do
    local SettingID = tonumber(SettingIDStr)
    if SettingID then
      SettingValues[SettingID] = SettingItem
    else
      _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_parseCustomSettingData SettingID: %s is not number!", SettingIDStr)
    end
  end
  return SettingValues
end

function s_CSM_GSC_GameSettingCenter:_loadServerUserSetting(WaitingList)
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_loadServerUserSetting")
  if _SP.GameSettingSystem:IsInitServerUserSetting() then
    _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_loadServerUserSetting init not already")
    return
  end
  self._CurrentServerSettingVersion = self._CurrentGameSettingVersion
  local LocalServerSettingJson = _SP.LocalCacheManager:GetLCUserSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.SERVER_USER_SAVE_KEY)
  self._serverUserSetting = self:_parseSettingData(LocalServerSettingJson, LocalCacheInfo.GAME_SETTING_VERSION > self._CurrentServerSettingVersion)
  local CustomServerUserSettingJson = _SP.LocalCacheManager:GetLCUserSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.CUSTOM_SERVER_USER_SAVE_KEY)
  self._customUserSetting = self:_parseCustomSettingData(CustomServerUserSettingJson, LocalCacheInfo.GAME_SETTING_VERSION > self._CurrentServerSettingVersion)
  if WaitingList then
    self.NetDataWaitingHandle = WaitingList:RegisterWaitingList(LocalCacheInfo.INIT_WAITING_LIST_KEY)
  end
  self:_resServerUserSettingReq()
end

function s_CSM_GSC_GameSettingCenter:_resServerUserSettingReq()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_resServerUserSettingReq")
  if _SP.NetWork:IsNetMode() then
    self._netWorkState = NetWorkState.ResSetting
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_SETTING, {}, false)
  else
    if self.NetDataWaitingHandle then
      self.NetDataWaitingHandle:OnWaitingOver()
      self.NetDataWaitingHandle = nil
    end
    self:_onGetServerUserSetting()
  end
end

function s_CSM_GSC_GameSettingCenter:_resServerUserSettingRsp(msg)
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_resServerUserSettingRsp")
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
    self.NetDataWaitingHandle = nil
  end
  self._netWorkState = NetWorkState.ResSettingFinish
  if msg and 0 == msg.result then
    local SettingMsg = {}
    for _, module in pairs(msg.modules) do
      local SettingList = {}
      for _, SettingInfo in pairs(module.settings) do
        local OptionValue = SettingInfo.value
        local OptionInfo = self._settingConfigTable[SettingInfo.key]
        if OptionInfo then
          if OptionInfo.Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
            OptionValue = tonumber(OptionValue)
          elseif OptionInfo.Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.Float then
            OptionValue = tonumber(OptionValue)
          elseif OptionInfo.Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.InputKey then
          end
        else
          _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_resServerUserSettingRsp SettingID: %d OptionInfo is nil!", SettingInfo.key)
        end
        local SettingItem = _SP.GameSettingSystem:GetEmptySettingItem()
        SettingItem.value = OptionValue
        SettingList[SettingInfo.key] = SettingItem
      end
      local SettingValue = _SP.GameSettingSystem:GetEmptySetting()
      SettingValue.sub_version = module.sub_version
      SettingValue.setting_list = SettingList
      SettingMsg[module.module_type] = SettingValue
    end
    self._CurrentServerSettingVersion = msg.version
    self._serverUserSetting = self:_parseSettingData(SettingMsg, LocalCacheInfo.GAME_SETTING_VERSION > self._CurrentServerSettingVersion)
    local CustomUserSetting = {}
    if msg.custom_settings and #msg.custom_settings > 0 then
      for _, entry in pairs(msg.custom_settings) do
        local decodedValue = entry.value
        if type(entry.value) == "string" and entry.value ~= "" then
          local jsonObj, _, err = json.decode(entry.value)
          if not err then
            decodedValue = jsonObj
          else
            decodedValue = tonumber(entry.value) or entry.value
          end
        end
        CustomUserSetting[entry.key] = {
          version = entry.version or 0,
          value = decodedValue
        }
      end
    end
    self._customUserSetting = self:_parseCustomSettingData(CustomUserSetting, LocalCacheInfo.GAME_SETTING_VERSION > self._CurrentServerSettingVersion)
  else
    _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_resServerUserSettingRsp msg Unknown")
  end
end

function s_CSM_GSC_GameSettingCenter:_onGetServerUserSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_onGetServerUserSetting")
  _SP.GameSettingSystem:InitServerUserSetting(self._serverUserSetting)
  _SP.GameSettingSystem:InitCustomUserSetting(self._customUserSetting)
  self:_setServerUserSettingReq(true, true)
end

function s_CSM_GSC_GameSettingCenter:_setServerUserSettingReq(bSendChanges, bSendCustoms)
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_setServerUserSettingReq bSendChanges: %s, bSendCustoms: %s", tostring(bSendChanges), tostring(bSendCustoms))
  if _SP.NetWork:IsNetMode() then
    self._netWorkState = NetWorkState.SetSetting
    self._CurrentServerSettingVersion = LocalCacheInfo.GAME_SETTING_VERSION
    local Settings
    if bSendChanges then
      Settings = {}
      local ServerSetting = _SP.GameSettingSystem:GetAllServerSettingConst()
      for key, value in pairs(ServerSetting) do
        local SettingList = {}
        for k, v in pairs(value.setting_list) do
          local SettingInfo = {}
          SettingInfo.key = k
          SettingInfo.value = tostring(v.value)
          table.insert(SettingList, SettingInfo)
        end
        local Setting = {
          module_type = key,
          sub_version = value.sub_version,
          settings = SettingList
        }
        table.insert(Settings, Setting)
      end
    end
    local customs
    if bSendCustoms then
      customs = {}
      local CustomUserSetting = _SP.GameSettingSystem:GetAllCustomUserSettingConst()
      if CustomUserSetting then
        for id, settingInfo in pairs(CustomUserSetting) do
          table.insert(customs, {
            key = id,
            value = json.encode(settingInfo.value),
            version = settingInfo.version or 0
          })
        end
      end
    end
    local Body = {
      changes = Settings,
      custom_settings = customs,
      version = self._CurrentServerSettingVersion
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_SET_SETTING, Body, false)
  else
    if bSendChanges then
      self:_saveServerUserSetting()
    end
    if bSendCustoms then
      self:_saveCustomServerUserSetting()
    end
  end
end

function s_CSM_GSC_GameSettingCenter:_setServerUserSettingRsp(msg)
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_setServerUserSettingRsp")
  self._netWorkState = NetWorkState.SetSettingFinish
  if msg and 0 == msg.result then
  else
    _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_setServerUserSettingRsp msg Unknown")
  end
end

function s_CSM_GSC_GameSettingCenter:_onSetLanguageRsp(msg)
  if nil == msg then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_onSetLanguageRsp msg is nil")
    return
  end
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_onSetLanguageRsp result: %s", tostring(msg.result))
    return
  end
  _SP.Logger.LogFormat("s_CSM_GSC_GameSettingCenter:_onSetLanguageRsp language: %s", tostring(msg.language))
end

function s_CSM_GSC_GameSettingCenter:_loadLocalCommonSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_loadLocalCommonSetting")
  if _SP.GameSettingSystem:IsInitLocalCommonSetting() then
    _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_loadLocalCommonSetting init already")
    return
  end
  local LocalCommonSettingJson = _SP.LocalCacheManager:GetLCCommonSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.LOCAL_COMMON_SAVE_KEY)
  local LocalCommonSetting = self:_parseSettingData(LocalCommonSettingJson, LocalCacheInfo.GAME_SETTING_VERSION > self._CurrentGameSettingVersion)
  _SP.GameSettingSystem:InitLocalCommonSetting(LocalCommonSetting)
end

function s_CSM_GSC_GameSettingCenter:_loadCustomLocalCommonSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_loadCustomLocalCommonSetting")
  if _SP.GameSettingSystem:IsInitCustomCommonSetting() then
    _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_loadCustomLocalCommonSetting init already")
    return
  end
  local CustomLocalCommonSettingJson = _SP.LocalCacheManager:GetLCCommonSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.CUSTOM_LOCAL_COMMON_SAVE_KEY)
  local CustomLocalCommonSetting = self:_parseCustomSettingData(CustomLocalCommonSettingJson, LocalCacheInfo.GAME_SETTING_VERSION > self._CurrentGameSettingVersion)
  _SP.GameSettingSystem:InitCustomCommonSetting(CustomLocalCommonSetting)
end

function s_CSM_GSC_GameSettingCenter:_saveGameSettingVersion()
  self._CurrentGameSettingVersion = LocalCacheInfo.GAME_SETTING_VERSION
  _SP.LocalCacheManager:SaveCommonSetting(LocalCacheInfo.LOCAL_CACHE_VERSION_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.GAME_SETTING_VERSION_SAVE_KEY, self._CurrentGameSettingVersion)
  _SP.GameSettingSystem:SetGameSettingVersion(self._CurrentGameSettingVersion)
end

function s_CSM_GSC_GameSettingCenter:_saveServerUserSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_saveServerUserSetting")
  local ServerSetting = _SP.GameSettingSystem:GetAllServerSettingConst()
  _SP.LocalCacheManager:SaveUserSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.SERVER_USER_SAVE_KEY, ServerSetting)
end

function s_CSM_GSC_GameSettingCenter:_saveLocalCommonSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_saveLocalCommonSetting")
  local LocalSetting = _SP.GameSettingSystem:GetAllLocalSettingConst()
  _SP.LocalCacheManager:SaveCommonSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.LOCAL_COMMON_SAVE_KEY, LocalSetting)
end

function s_CSM_GSC_GameSettingCenter:_saveCustomServerUserSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_saveCustomServerUserSetting")
  local CustomSetting = _SP.GameSettingSystem:GetAllCustomUserSettingConst()
  _SP.LocalCacheManager:SaveUserSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.CUSTOM_SERVER_USER_SAVE_KEY, CustomSetting)
end

function s_CSM_GSC_GameSettingCenter:_saveCustomLocalCommonSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_saveCustomLocalCommonSetting")
  local CustomSetting = _SP.GameSettingSystem:GetAllCustomCommonSettingConst()
  _SP.LocalCacheManager:SaveCommonSetting(LocalCacheInfo.LOCAL_CACHE_GAME_SETTING_SAVE_INDEX, _SP.LocalCacheManager.SystemType.GameSetting, LocalCacheInfo.CUSTOM_LOCAL_COMMON_SAVE_KEY, CustomSetting)
end

function s_CSM_GSC_GameSettingCenter:_saveGameSetting(SaveLevel)
  _SP.Logger.LogFormat("s_CSM_GSC_GameSettingCenter:_saveGameSetting SaveLevel: %s", tostring(SaveLevel))
  if SaveLevel == _SP.DataManager.DataEnumTypeConfig.ESettingSaveLevel.Local then
    self:_saveLocalCommonSetting()
  elseif SaveLevel == _SP.DataManager.DataEnumTypeConfig.ESettingSaveLevel.Server then
    self:_setServerUserSettingReq(true, false)
  else
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_saveGameSetting SaveLevel: %d not support!", SaveLevel)
    return
  end
end

function s_CSM_GSC_GameSettingCenter:_saveGameCustomSetting()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:_saveGameCustomSetting")
  self:_setServerUserSettingReq(false, true)
  self:_saveCustomLocalCommonSetting()
end

function s_CSM_GSC_GameSettingCenter:_onGameSettingChanged(ChangedIDs, ChangeSource)
  if "Load" == ChangeSource then
    return
  end
  if nil == ChangedIDs then
    return
  end
  if not ChangedIDs[_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage] then
    return
  end
  self:ReportLanguage()
end

function s_CSM_GSC_GameSettingCenter:ReportLanguage()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  local LanguageKey = _SP.MultiLanguageManager:GetLanguageKey(_SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage))
  if nil == LanguageKey then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:ReportLanguage language key is nil, skip")
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SET_LANGUAGE_REQ, {language = LanguageKey}, false)
  _SP.Logger.LogFormat("s_CSM_GSC_GameSettingCenter:ReportLanguage language: %s", tostring(LanguageKey))
  return true
end

function s_CSM_GSC_GameSettingCenter:_calOptions()
  local ConstDefaultOption = _SP.SPUtil.MakeDeepConst(self._defaultOption)
  local CalOptionSystem = self:GetSubModuleOtherSystem("SettingCalOption")
  if not CalOptionSystem.CalOption then
    _SP.Logger.LogWarn("s_CSM_GSC_GameSettingCenter:_calOptions Can't call CalOption!")
    return nil, nil
  end
  CalOptionSystem:CalOption(ConstDefaultOption)
end

function s_CSM_GSC_GameSettingCenter:SetCalOption(Options, SettingChanges)
  if not _SP.GameSettingSystem:SetSettingValueForce(SettingChanges) then
    return
  end
  if self._defaultOption then
    for SettingID, SettingInfo in pairs(self._defaultOption) do
      if not Options[SettingID] then
        Options[SettingID] = SettingInfo
      end
    end
  end
  _SP.GameSettingSystem:SetSettingOption(Options)
end

function s_CSM_GSC_GameSettingCenter:OnReconnecting()
end

function s_CSM_GSC_GameSettingCenter:ReconnectAck()
end

function s_CSM_GSC_GameSettingCenter:OnEstablish()
  _SP.Logger.Log("s_CSM_GSC_GameSettingCenter:OnEstablish")
  if self._netWorkState == NetWorkState.ResSetting then
    self:_resServerUserSettingReq()
  elseif self._netWorkState == NetWorkState.SetSetting then
    self:_setServerUserSettingReq(true, true)
  end
end

return s_CSM_GSC_GameSettingCenter
