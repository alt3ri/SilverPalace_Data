local AudioSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local TimeEnum = {
  "Dawn",
  "Noon",
  "Dusk",
  "Night",
  "Midnight"
}
local WeatherEnum = {
  "Sunny",
  "Rainy",
  "AfterRain",
  "Foggy"
}
local GenderConfig = {
  [1] = 30419,
  [2] = 30420
}

function AudioSystem:OnInitialize()
  self.profileName = "g_AudioSystem"
  self.bPlayerGenderSet = false
  self.VersionUpdateFinishedHandle = _SP.VersionUpdateManager:RegisterOnVersionUpdateFinished(self, self.OnVersionUpdateFinished)
  self.VolumeChangedHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self:LoadAudioLevelData()
  self:LoadAudioConversion()
  self._audioConversionLoaded = true
end

function AudioSystem:OnUnInitialize()
  if self.VersionUpdateFinishedHandle then
    _SP.VersionUpdateManager:UnregisterOnVersionUpdateFinished(self.VersionUpdateFinishedHandle)
    self.VersionUpdateFinishedHandle = nil
  end
  if self.VolumeChangedHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.VolumeChangedHandle)
    self.VolumeChangedHandle = nil
  end
  self.bPlayerGenderSet = false
end

function AudioSystem:OnVersionUpdateFinished()
  _SP.Logger.Log("[g_AudioSystem] OnVersionUpdateFinished called by VersionUpdateFinished handler start")
  local World = _SP.GetWorld()
  UE.USPAudioSystem.ClearExternalSourceCache_CPP(World)
  UE.USPAudioSystem.Clear3DAudioCache_CPP(World)
  self:LoadAudioConversion()
  UE.USPAudioSystem.ClearAudioLevelCache_CPP(World)
  self:LoadAudioLevelData()
  _SP.Logger.Log("[g_AudioSystem] OnVersionUpdateFinished complete")
end

function AudioSystem:LoadAudioLevelData()
  local AudioLevelData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AudioLevel)
  if AudioLevelData then
    for ID, Config in pairs(AudioLevelData) do
      local FilterAudioEventID = Config.EventID or {}
      if nil ~= ID and nil ~= next(FilterAudioEventID) then
        local luaArray = _SP.BaseType.TArray:new()
        for _, ID in pairs(FilterAudioEventID) do
          luaArray:Add(ID)
        end
        UE.USPSystemFunctionLibrary.AddAudioLevel(ID, _SP.TypeConversion.toUETArray(luaArray, _SP.TypeConversion.CppBaseType.int))
      end
    end
  end
end

function AudioSystem:LoadAudioConversion()
  _SP.Logger.Log("[g_AudioSystem] LoadAudioConversion")
  local AudioConversionData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AudioConversion)
  if AudioConversionData then
    for ID, config in pairs(AudioConversionData) do
      local DataStr = "Character" .. "Conversion"
      local CharacterConversionTestData = config.CharacterConversion
      local CharacterConversionData = config[DataStr]
      if nil == CharacterConversionData then
        _SP.Logger.LogWarn("C_AudioConversion config does not contain CharacterConversion slot")
      end
      local conversionMap = {}
      if nil ~= CharacterConversionData and nil ~= next(CharacterConversionData) then
        if 0 == #CharacterConversionData % 2 then
          for j = 1, #CharacterConversionData, 2 do
            conversionMap[CharacterConversionData[j]] = CharacterConversionData[j + 1]
          end
        else
          _SP.Logger.LogWarn("C_AudioConversion config format error AudioID=" .. tostring(ID))
        end
        UE.USPSystemFunctionLibrary.AddAudioConversion(ID, config.CD, conversionMap, 0)
      end
      for TimeKey, TimeValue in pairs(TimeEnum) do
        for WeatherKey, WeatherValue in pairs(WeatherEnum) do
          local Index = TimeKey * 10 + WeatherKey
          local DataString = TimeValue .. WeatherValue
          local CharacterConversionData = config[DataString]
          local ConversionMap = {}
          if nil ~= CharacterConversionData and nil ~= next(CharacterConversionData) then
            if 0 == #CharacterConversionData % 2 then
              for j = 1, #CharacterConversionData, 2 do
                ConversionMap[CharacterConversionData[j]] = CharacterConversionData[j + 1]
              end
            else
              _SP.Logger.LogWarn("C_AudioConversion config format error AudioID=" .. tostring(ID))
            end
            UE.USPSystemFunctionLibrary.AddAudioConversion(ID, config.CD, ConversionMap, Index)
          end
        end
      end
    end
  end
end

function AudioSystem:SetPlayerGender(Gender)
  if self.bPlayerGenderSet then
    _SP.Logger.Log(string.format("[g_AudioSystem] SetPlayerGender skipped, already set, gender=%s", tostring(Gender)))
    return
  end
  local AudioID = Gender and GenderConfig[Gender] or nil
  if nil == AudioID then
    _SP.Logger.LogWarn(string.format("[g_AudioSystem] SetPlayerGender skipped, gender=%s", tostring(Gender)))
    return
  end
  self.bPlayerGenderSet = true
  _SP.Logger.Log(string.format("[g_AudioSystem] SetPlayerGender gender=%s AudioID=%d", tostring(Gender), AudioID))
  _SP.AudioUtil.PlayAudioAt2DAsync(AudioID, "Audio_MainRoleGender")
end

function AudioSystem:OnSettingChanged(changed_setting_id)
  for k, v in pairs(changed_setting_id) do
    if true == v then
      self:ProcessSettingChanged(k)
    end
  end
end

function AudioSystem:ProcessSettingChanged(Key)
  if Key == _SP.DataManager.DataEnumTypeConfig.ESettingID.Volume then
    local SettingValue = _SP.GameSettingSystem:GetSettingValue(Key)
    if nil ~= SettingValue and SettingValue >= 0 and SettingValue <= 10 then
      local ModifiedSettingValue = 10 * SettingValue
      _SP.AudioUtil.SetRTPCValue(ModifiedSettingValue, "Volume_Master")
    end
  elseif Key == _SP.DataManager.DataEnumTypeConfig.ESettingID.Music then
    local SettingValue = _SP.GameSettingSystem:GetSettingValue(Key)
    if nil ~= SettingValue and SettingValue >= 0 and SettingValue <= 10 then
      local ModifiedSettingValue = 10 * SettingValue
      _SP.AudioUtil.SetRTPCValue(ModifiedSettingValue, "Volume_Mus")
    end
  elseif Key == _SP.DataManager.DataEnumTypeConfig.ESettingID.Voice then
    local SettingValue = _SP.GameSettingSystem:GetSettingValue(Key)
    if nil ~= SettingValue and SettingValue >= 0 and SettingValue <= 10 then
      local ModifiedSettingValue = 10 * SettingValue
      _SP.AudioUtil.SetRTPCValue(ModifiedSettingValue, "Volume_VO")
    end
  elseif Key == _SP.DataManager.DataEnumTypeConfig.ESettingID.Sound then
    local SettingValue = _SP.GameSettingSystem:GetSettingValue(Key)
    if nil ~= SettingValue and SettingValue >= 0 and SettingValue <= 10 then
      local ModifiedSettingValue = 10 * SettingValue
      _SP.AudioUtil.SetRTPCValue(ModifiedSettingValue, "Volume_SFX")
    end
  end
end

return AudioSystem
