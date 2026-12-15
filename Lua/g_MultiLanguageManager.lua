local MultiLanguageManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
MultiLanguageManager.Config = require("Global.GlobalSystem.MultiLanguageManager.MultiLanguageManagerConfig")
MultiLanguageManager.LanguageType = {
  zh_CN = MultiLanguageManager.Config.LanguageType.c_zh,
  en_US = MultiLanguageManager.Config.LanguageType.c_en,
  ja_JP = MultiLanguageManager.Config.LanguageType.c_ja,
  ko_KR = MultiLanguageManager.Config.LanguageType.c_ko,
  zh_TW = MultiLanguageManager.Config.LanguageType.c_zhtw,
  de_DE = MultiLanguageManager.Config.LanguageType.c_de,
  fr_FR = MultiLanguageManager.Config.LanguageType.c_fr,
  ru_RU = MultiLanguageManager.Config.LanguageType.c_ru,
  th_TH = MultiLanguageManager.Config.LanguageType.c_th,
  es_LA = MultiLanguageManager.Config.LanguageType.c_es,
  id_ID = MultiLanguageManager.Config.LanguageType.c_id,
  pt_BR = MultiLanguageManager.Config.LanguageType.c_pt
}

function MultiLanguageManager:OnInitialize()
  self.profileName = "g_MultiLanguageManager"
  self.LanguageTable = nil
  self.ScenarioChapterTables = nil
  self.ScenarioChapterTablesLang = nil
  self.TableRef = nil
  self.CallBack = nil
  self.LanguageTypeIsID = false
  self.OnLanguageChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AllPakMountedHandle = _SP.VersionUpdateManager:RegisterOnAllPakMounted(self, self.OnVersionUpdateFinished)
  self.StartUpTable = "c_startup_zh"
  _SP.DataManager:LoadTable(self.StartUpTable)
  self.GameSettingChangedBindID = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnGameSettingChanged)
  self.GameSettingCalOptionBindId = _SP.GameSettingSystem:RegisterGameSettingCalOptionDelegate(self, self.OnGameSettingCalOption)
  self.SettingChangedFunctionTable = {
    [_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage] = self.OnLanguageSettingChanged,
    [_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage] = self.OnVoiceSettingChanged
  }
end

function MultiLanguageManager:OnPostInitialize()
end

function MultiLanguageManager:OnUnInitialize()
  self:UnLoadLanguageFile(true)
  self.LanguageTable = nil
  self.ScenarioChapterTables = nil
  self.ScenarioChapterTablesLang = nil
  self.LanguageTypeIsID = false
  self.StartUpTable = nil
  self.TableRef = nil
  self.CallBack = nil
  if nil ~= self.OnLanguageChangedDelegate then
    self.OnLanguageChangedDelegate:RemoveAll()
    self.OnLanguageChangedDelegate = nil
  end
  if self.GameSettingChangedBindID then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.GameSettingChangedBindID)
  end
  if self.GameSettingCalOptionBindId then
    _SP.GameSettingSystem:UnRegisterGameSettingCalOptionDelegate(self.GameSettingCalOptionBindId)
  end
  if self.AllPakMountedHandle then
    _SP.VersionUpdateManager:UnregisterOnAllPakMounted(self.AllPakMountedHandle)
    self.AllPakMountedHandle = nil
  end
end

function MultiLanguageManager:OnVersionUpdateFinished()
  local language_setting = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  local language_type = self:GetLanguageType(language_setting)
  self:LoadLanguageTable(language_type)
  local voice_setting = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  _SP.GameSettingSystem:SetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage, voice_setting, true)
  local audio_lang_type = self:GetVoiceType(voice_setting)
  if nil ~= audio_lang_type then
    _SP.AudioUtil.SetLanguage(audio_lang_type)
  end
  _SP.Logger.Log("MultiLanguageManager:OnVersionUpdateFinished() is called, Language setting is: " .. tostring(language_setting) .. " Voice Setting is: " .. tostring(voice_setting) .. " Voice type is: " .. tostring(audio_lang_type))
  self:PreloadScenarioChapterTables()
end

function MultiLanguageManager:OnLanguageTypeChanged(table_type, is_succeed)
  self.OnLanguageChangedDelegate:Broadcast(table_type)
  if self.TableRef ~= nil and nil ~= self.CallBack then
    self.CallBack(self.TableRef, table_type, is_succeed)
  end
  self.TableRef = nil
  self.CallBack = nil
end

local TextCultures = {
  c_zh = "zh-CN",
  c_zhtw = "zh-TW",
  c_zhhk = "zh-HK",
  c_en = "en-US",
  c_ja = "ja-JP",
  c_ko = "ko-KR",
  c_fr = "fr-FR",
  c_de = "de-DE",
  c_ru = "ru-RU",
  c_th = "th-TH",
  c_es = "es-419",
  c_pt = "pt-BR",
  c_id = "id-ID",
  c_vi = "vi-VN"
}

local function ApplyTextCulture(language_type)
  local culture = TextCultures[language_type]
  if not _SP.IsEditor and culture and not UE.UKismetInternationalizationLibrary.SetCurrentLanguageAndLocale(culture, false) then
    _SP.Logger.LogWarn("[MultiLang] Failed to apply text culture: %s", culture)
  end
end

function MultiLanguageManager:LoadStartUpLanguageTable(language_setting)
  local language_type = self:GetLanguageType(language_setting) or "c_zh"
  ApplyTextCulture(language_type)
  self.StartUpTable = "c_startup_" .. language_type:sub(3)
  _SP.DataManager:GetTable(self.StartUpTable)
end

function MultiLanguageManager:LanguageChangeTrack(NewLanguage, OldLanguage)
  local event_data = {}
  event_data.result = 0
  event_data.language_before = OldLanguage
  event_data.language = NewLanguage
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Language_Text_Change, config.SubCategoryType.Language_Text_Change, event_data)
end

function MultiLanguageManager:LoadLanguageTable(LanguageType, InTableRef, InCallBack)
  if self.LanguageTable ~= LanguageType then
    self.TableRef = InTableRef
    self.CallBack = InCallBack
    local OldLanguage = self.LanguageTable
    self:UnLoadLanguageFile()
    self.LanguageTable = LanguageType
    ApplyTextCulture(LanguageType)
    _SP.DataManager:GetTable(self.LanguageTable)
    self:OnLanguageTypeChanged(self.LanguageTable, true)
    local part1, part2 = string.match(self.LanguageTable, "([^_]+)_([^_]+)")
    if "zh" == part2 then
      local taskLanguageTable = "c_task_" .. part2
      _SP.DataManager:GetTable(taskLanguageTable)
    end
    self:LanguageChangeTrack(LanguageType, OldLanguage)
    if part1 and part2 then
      self.StartUpTable = table.concat({"c_startup_", part2})
      _SP.DataManager:GetTable(self.StartUpTable)
      self:OnLanguageTypeChanged(self.StartUpTable, true)
    end
    self:PreloadScenarioChapterTables()
  end
end

function MultiLanguageManager:UnLoadLanguageFile(is_unload_all)
  local chapter_tables = self:GetScenarioChapterTables()
  local old_language = self.LanguageTable
  if nil ~= old_language then
    _SP.DataManager:UnLoadTable(old_language)
    self.LanguageTable = nil
  end
  for _, table_name in ipairs(chapter_tables) do
    _SP.DataManager:UnLoadTable(table_name)
  end
  self.ScenarioChapterTables = nil
  self.ScenarioChapterTablesLang = nil
  if is_unload_all and self.StartUpTable then
    _SP.DataManager:UnLoadTable(self.StartUpTable)
    self.StartUpTable = nil
  end
end

function MultiLanguageManager:GetTransData(TransIndex, TransTable, need_find_startup, need_find_task)
  if nil == TransIndex then
    return "TransIndex is nil, please check!!!"
  end
  if nil == TransTable then
    return "TransTable is nil, please check!!!"
  end
  if self.LanguageTypeIsID == true then
    return tostring(TransIndex)
  end
  local row_data = _SP.DataManager:GetTableRowByID(TransTable, TransIndex)
  if nil == row_data or nil == row_data.TransInfo then
    if need_find_startup then
      return self:GetTransData(TransIndex, self.StartUpTable, false, true)
    end
    if need_find_task then
      local _, part2 = string.match(self.LanguageTable, "([^_]+)_([^_]+)")
      if "zh" == part2 then
        local taskLanguageTable = "c_task_" .. part2
        return self:GetTransData(TransIndex, taskLanguageTable, false, false)
      end
    end
    return string.format("TransInfo(%s) is empty, please check!!!", tostring(TransIndex))
  end
  return row_data.TransInfo
end

function MultiLanguageManager:BuildScenarioChapterTables(LanguageType)
  local table_names = {}
  local _, part2 = string.match(LanguageType or "", "([^_]+)_([^_]+)")
  if nil == part2 then
    return table_names
  end
  local prefix = self.Config.ScenarioChapterTablePrefix
  for i, chapter in ipairs(self.Config.ScenarioChapterIds) do
    table_names[i] = table.concat({
      prefix,
      chapter,
      "_",
      part2
    })
  end
  return table_names
end

function MultiLanguageManager:GetScenarioChapterTables()
  if self.ScenarioChapterTables == nil or self.ScenarioChapterTablesLang ~= self.LanguageTable then
    self.ScenarioChapterTables = self:BuildScenarioChapterTables(self.LanguageTable)
    self.ScenarioChapterTablesLang = self.LanguageTable
  end
  return self.ScenarioChapterTables
end

function MultiLanguageManager:IsScenarioChapterTableExported(TableName)
  local data_manager = _SP.DataManager
  if nil == data_manager or nil == data_manager.TableGroup then
    return false
  end
  local dbpath = data_manager:GetDBPath(TableName, data_manager.TableGroup.Client)
  if nil == dbpath then
    return false
  end
  local content_dir = UE.UKismetSystemLibrary.GetProjectContentDirectory()
  local full_path = UE.USPFunctionLibrary.CombinePath_CPP(content_dir, dbpath)
  return UE.UBlueprintPathsLibrary.FileExists(full_path)
end

function MultiLanguageManager:PreloadScenarioChapterTables()
  local all_tables = self:GetScenarioChapterTables()
  local missing_tables = {}
  for _, table_name in ipairs(all_tables) do
    if self:IsScenarioChapterTableExported(table_name) then
      _SP.DataManager:LoadTable(table_name, self, self.OnScenarioChapterTableLoaded)
    else
      missing_tables[#missing_tables + 1] = table_name
    end
  end
  if #missing_tables > 0 then
    _SP.Logger.Log(string.format("[MultiLang] scenario chapter tables not exported, skipped %d/%d: %s", #missing_tables, #all_tables, table.concat(missing_tables, ", ")))
  end
end

function MultiLanguageManager:OnScenarioChapterTableLoaded(TableName, bSucceed)
  if not bSucceed then
    _SP.Logger.Log("[MultiLang] scenario chapter table missing: %s", TableName)
  end
  if not self:IsCurrentScenarioChapterTable(TableName) then
    _SP.DataManager:UnLoadTable(TableName)
  end
end

function MultiLanguageManager:IsCurrentScenarioChapterTable(TableName)
  local table_names = self.ScenarioChapterTables
  if nil == table_names or self.ScenarioChapterTablesLang ~= self.LanguageTable then
    return false
  end
  for i = 1, #table_names do
    if table_names[i] == TableName then
      return true
    end
  end
  return false
end

function MultiLanguageManager.IsStartUpState()
  return _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate
end

function MultiLanguageManager.IsLoginState()
  return _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1
end

function MultiLanguageManager:GetLanguageTransData(TransIndex, bIgnoreRichTextConversion)
  if self.IsStartUpState() or self.IsLoginState() then
    local TransData = self:GetTransData(TransIndex, self.StartUpTable, false, true)
    if bIgnoreRichTextConversion then
      return TransData
    end
    local RichTextConversion = _SP.RichTextUtil.TryRichTextConversation(TransData, true)
    return RichTextConversion
  end
  local TransData = self:GetTransData(TransIndex, self.LanguageTable, true, true)
  if bIgnoreRichTextConversion then
    return TransData
  end
  local FormatTransText = UE.USPFunctionLibrary.NamedFormatText_CPP(TransData, _SP.LocalizeUtil.GetScenarioArgs())
  local RichTextConversion = _SP.RichTextUtil.TryRichTextConversation(FormatTransText, true)
  return RichTextConversion
end

function MultiLanguageManager:GetScenarioTransData(TransIndex)
  for _, table_name in ipairs(self:GetScenarioChapterTables()) do
    local row_data = _SP.DataManager:GetTableRowByID(table_name, TransIndex)
    if nil ~= row_data and nil ~= row_data.TransInfo then
      return row_data.TransInfo
    end
  end
  return string.format("TransInfo(%s) is empty, please check!!!", tostring(TransIndex))
end

function MultiLanguageManager:SetLanguageTypeToID()
  self.LanguageTypeIsID = not self.LanguageTypeIsID
  self.OnLanguageChangedDelegate:Broadcast(self.LanguageTable)
end

function MultiLanguageManager:SetLanguageType(LanguageType, InTableRef, InCallBack)
  self:LoadLanguageTable(LanguageType, InTableRef, InCallBack)
end

function MultiLanguageManager:RegisterLanguageChangedDelegate(luaobject, callback, ...)
  return self.OnLanguageChangedDelegate:Register(luaobject, callback, ...)
end

function MultiLanguageManager:UnRegisterLanguageChangedDelegate(BindID)
  self.OnLanguageChangedDelegate:UnRegister(BindID)
end

function MultiLanguageManager:GetLanguageType(index)
  for k, v in pairs(_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum) do
    if v == index then
      return tostring(k)
    end
  end
  _SP.Logger.Log("MultiLanguageManager:GetLanguageType: language is nil")
  return nil
end

function MultiLanguageManager:GetLanguageKey(language_setting)
  if nil == language_setting then
    language_setting = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  end
  if nil == language_setting then
    return nil
  end
  local language_type = self:GetLanguageType(language_setting)
  if nil == language_type then
    return nil
  end
  for key, value in pairs(self.LanguageType) do
    if value == language_type then
      return key
    end
  end
  return nil
end

function MultiLanguageManager:GetLanguageByHeSDKCode(language_code)
  local EHeSDKLang = UE.EHeSDKLanguageCode
  if language_code == EHeSDKLang.zh_Hans then
    return "c_zh"
  elseif language_code == EHeSDKLang.zh_Hant then
    return "c_zhtw"
  elseif language_code == EHeSDKLang.en then
    return "c_en"
  elseif language_code == EHeSDKLang.ja then
    return "c_ja"
  elseif language_code == EHeSDKLang.ko then
    return "c_ko"
  elseif language_code == EHeSDKLang.fr then
    return "c_fr"
  elseif language_code == EHeSDKLang.de then
    return "c_de"
  elseif language_code == EHeSDKLang.ru then
    return "c_ru"
  elseif language_code == EHeSDKLang.th then
    return "c_th"
  elseif language_code == EHeSDKLang.esla then
    return "c_es"
  elseif language_code == EHeSDKLang.pt_br then
    return "c_pt"
  elseif language_code == EHeSDKLang.id then
    return "c_id"
  end
  return nil
end

function MultiLanguageManager:GetHeSDKCodeByLanguageType(language_type)
  local EHeSDKLang = UE.EHeSDKLanguageCode
  if "c_zh" == language_type then
    return EHeSDKLang.zh_Hans
  elseif "c_zhtw" == language_type then
    return EHeSDKLang.zh_Hant
  elseif "c_en" == language_type then
    return EHeSDKLang.en
  elseif "c_ja" == language_type then
    return EHeSDKLang.ja
  elseif "c_ko" == language_type then
    return EHeSDKLang.ko
  elseif "c_fr" == language_type then
    return EHeSDKLang.fr
  elseif "c_de" == language_type then
    return EHeSDKLang.de
  elseif "c_ru" == language_type then
    return EHeSDKLang.ru
  elseif "c_th" == language_type then
    return EHeSDKLang.th
  elseif "c_es" == language_type then
    return EHeSDKLang.esla
  elseif "c_pt" == language_type then
    return EHeSDKLang.pt_br
  elseif "c_id" == language_type then
    return EHeSDKLang.id
  end
  return nil
end

function MultiLanguageManager:GetVoiceType(index)
  for k, v in pairs(_SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum) do
    if v == index then
      return tostring(k)
    end
  end
  _SP.Logger.Log("MultiLanguageManager:GetVoiceType: voice is nil")
  return nil
end

function MultiLanguageManager:GetVoiceIndex(VoiceType)
  local VoiceIndex = _SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum[VoiceType]
  if not VoiceIndex then
    _SP.Logger.Log("MultiLanguageManager:GetVoiceIndex: index is nil")
    return nil
  end
  return VoiceIndex
end

function MultiLanguageManager:IsAudioPakDownloaded(VoiceType)
  local language = self:GetVoiceType(VoiceType)
  if not language then
    _SP.Logger.Log("MultiLanguageManager:IsAudioPakDownloaded: voice is nil")
    return false
  end
  local authentic = _SP.VersionUpdateManager.Authentic
  if authentic:IsInAudit() == true then
    return true
  end
  local ret = _SP.VersionUpdateManager:IsAudioPakDownloaded(language)
  return ret
end

function MultiLanguageManager:GetAudioPakDownloadSize(VoiceType)
  local voice = self:GetVoiceType(VoiceType)
  if not voice then
    _SP.Logger.Log("MultiLanguageManager:GetAudioPakDownloadSize: voice is nil")
    return false
  end
  local authentic = _SP.VersionUpdateManager.Authentic
  if authentic:IsInAudit() == true then
    return 0
  end
  local ret = _SP.VersionUpdateManager:GetAudioPakDownloadSize(voice)
  return ret
end

function MultiLanguageManager:CanDownloadAudioPak(voice)
  local free = _SP.VersionUpdateManager:GetAudioPakFreeSpace()
  local size = self:GetAudioPakDownloadSize(voice)
  return free >= size
end

MultiLanguageManager.EAudioPakUninstallError = {
  InUse = 1,
  NotInstalled = 2,
  DeleteFailed = 3
}

function MultiLanguageManager:GetCurrentVoiceType()
  return _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
end

function MultiLanguageManager:IsVoiceInUse(VoiceType)
  return self:GetCurrentVoiceType() == VoiceType
end

function MultiLanguageManager:GetInstalledAudioPakList()
  local states = _SP.VersionUpdateManager:CollectAudioPakStates()
  local currentVoice = self:GetCurrentVoiceType()
  local result = {}
  for shortName, state in pairs(states) do
    if state.Installed then
      local VoiceIndex = self:GetVoiceIndex(shortName)
      if VoiceIndex then
        table.insert(result, {
          VoiceType = VoiceIndex,
          SizeBytes = state.DiskSize,
          InUse = VoiceIndex == currentVoice
        })
      end
    end
  end
  table.sort(result, function(a, b)
    return a.VoiceType < b.VoiceType
  end)
  return result
end

function MultiLanguageManager:UninstallAudioPak(VoiceType)
  local authentic = _SP.VersionUpdateManager.Authentic
  if authentic:IsInAudit() == true then
    return false, self.EAudioPakUninstallError.NotInstalled
  end
  if self:IsVoiceInUse(VoiceType) then
    return false, self.EAudioPakUninstallError.InUse
  end
  local voice = self:GetVoiceType(VoiceType)
  if not voice then
    return false, self.EAudioPakUninstallError.NotInstalled
  end
  local success, hadFiles = _SP.VersionUpdateManager:UninstallAudioPak(voice)
  if not success then
    if false == hadFiles then
      return false, self.EAudioPakUninstallError.NotInstalled
    end
    return false, self.EAudioPakUninstallError.DeleteFailed
  end
  return true
end

function MultiLanguageManager:SetVoiceSetting(VoiceType, voice)
  local old_audio_setting_val = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  local old_audio_lang_type = self:GetVoiceType(old_audio_setting_val)
  _SP.GameSettingSystem:SetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage, VoiceType)
  _SP.AudioUtil.SetLanguage(voice, old_audio_lang_type)
end

function MultiLanguageManager:SetVoiceSettingPendingDownload(VoiceType, voice)
  local old_audio_lang_type = self:GetVoiceType(self:GetCurrentVoiceType())
  _SP.GameSettingSystem:SetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage, VoiceType)
  _SP.AudioUtil.TrackVoiceLanguageChange(voice, old_audio_lang_type)
end

function MultiLanguageManager:SwitchAudioPak(VoiceType)
  local voice = self:GetVoiceType(VoiceType)
  if not voice then
    _SP.Logger.Log("MultiLanguageManager:SwitchAudioPak: voice is nil")
    return false
  end
  if self:IsAudioPakDownloaded(VoiceType) == true then
    self:SetVoiceSetting(VoiceType, voice)
    return true
  end
  return false
end

function MultiLanguageManager:DownLoadAudioPak(VoiceType)
  local voice = self:GetVoiceType(VoiceType)
  if not voice then
    _SP.Logger.Log("MultiLanguageManager:DownLoadAudioPak: voice is nil")
    return false
  end
  if self:IsAudioPakDownloaded(VoiceType) == true then
    self:SwitchAudioPak(VoiceType)
    return
  end
  self:SetVoiceSettingPendingDownload(VoiceType, voice)
  _SP.VersionUpdateManager:JumpToVersionUpdate(voice)
end

function MultiLanguageManager:SetAudioTypeInLogin(VoiceType)
  local voice = self:GetVoiceType(VoiceType)
  if not voice then
    _SP.Logger.Log("MultiLanguageManager:SetAudioTypeInLogin: voice is nil")
    return false
  end
  self:SetVoiceSetting(VoiceType, voice)
end

function MultiLanguageManager:OnGameSettingChanged(ChangedSettingId)
  for EachKey, bIsChanged in pairs(ChangedSettingId) do
    if self.SettingChangedFunctionTable[EachKey] and bIsChanged then
      self.SettingChangedFunctionTable[EachKey](self, EachKey)
    end
  end
end

function MultiLanguageManager:OnGameSettingCalOption(DefaultOption, LuaObj, OptionCallBack)
  if not OptionCallBack then
    return
  end
  local Type = _SP.DataManager.DataEnumTypeConfig.ESubSystemType.MultiLanguage
  local Options = {}
  local Changes = {}
  local LanguageEnum = _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum
  local VoiceEnum = _SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum
  local DefaultLanguage = LanguageEnum.c_zh
  local DefaultVoice = VoiceEnum.c_zh
  if not _SP.CPPUtil.IsCNRegion() then
    DefaultLanguage = LanguageEnum.c_en
    DefaultVoice = VoiceEnum.c_en
  end
  local LanguageOption = {}
  for _, LanguageIndex in pairs(LanguageEnum) do
    LanguageOption[LanguageIndex] = 1
  end
  local config = _SP.CPPUtil.GetIniInfo("LanguageEnabled.ini", "Language", "Enabled") or ""
  if config ~= self._languageEnabledConfig then
    local path = _SP.PathUtil.CombinePathByType("LanguageEnabled.ini", _SP.PathUtil.DirectoryType.Configs)
    _SP.Logger.LogFormat("\232\175\173\232\168\128\229\188\128\229\133\179\232\175\187\229\143\150\239\188\154\232\183\175\229\190\132=%s\239\188\140Enabled=[%s]", path, config)
    self._languageEnabledConfig = config
  end
  if config:match("%S") then
    local enabled = {}
    local firstEnabled
    for token in (config .. ","):gmatch("(.-),") do
      local index = tonumber(token:match("^%s*(%d+)%s*$"))
      if index and nil ~= LanguageOption[index] then
        enabled[index] = 1
        firstEnabled = firstEnabled and math.min(firstEnabled, index) or index
      else
        _SP.Logger.LogWarn("\232\175\173\232\168\128\229\188\128\229\133\179\233\133\141\231\189\174\229\140\133\229\144\171\230\151\160\230\149\136\231\188\150\229\143\183\239\188\154%s", token)
      end
    end
    if firstEnabled then
      for index in pairs(LanguageOption) do
        LanguageOption[index] = enabled[index] or 0
      end
      if 1 ~= LanguageOption[DefaultLanguage] then
        DefaultLanguage = firstEnabled
      end
    else
      _SP.Logger.LogWarn("\232\175\173\232\168\128\229\188\128\229\133\179\233\133\141\231\189\174\230\151\160\230\149\136\239\188\140\228\189\191\231\148\168\229\142\159\233\133\141\231\189\174")
    end
  end
  local VoiceOption = {}
  for _, VoiceIndex in pairs(VoiceEnum) do
    VoiceOption[VoiceIndex] = 1
  end
  local langue = {}
  langue = {
    bEnable = 1,
    bValid = 1,
    Default = DefaultLanguage,
    Option = LanguageOption
  }
  local voice = {}
  voice = {
    bEnable = 1,
    bValid = 1,
    Default = DefaultVoice,
    Option = VoiceOption
  }
  Options = {
    [_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage] = langue,
    [_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage] = voice
  }
  Changes = self:GetEmptySetting()
  OptionCallBack(LuaObj, Type, Options, Changes)
end

function MultiLanguageManager:GetEmptySetting()
  local EmptySetting = {
    sub_version = 1,
    setting_list = {
      [_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage] = self:GetEmptyMultiLanguageSettingItem(),
      [_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage] = self:GetEmptyMultiVoiceSettingItem()
    }
  }
  return EmptySetting
end

function MultiLanguageManager:GetEmptyMultiLanguageSettingItem()
  return 1
end

function MultiLanguageManager:GetEmptyMultiVoiceSettingItem()
  return 1
end

function MultiLanguageManager:OnLanguageSettingChanged(SettingKey)
  local SettingValue = _SP.GameSettingSystem:GetSettingValue(SettingKey)
  if not SettingValue then
    _SP.Logger.Log("MultiLanguageManager:OnLanguageSettingChanged: SettingValue is nil")
    return false
  end
  local language_type = self:GetLanguageType(SettingValue)
  _SP.UIManager:SwitchLanguageType(language_type)
  local hesdk_code = self:GetHeSDKCodeByLanguageType(language_type)
  if nil ~= hesdk_code then
    UE.FTrackLibrary.SetHeSDKDefaultLanguage(hesdk_code)
  else
    _SP.Logger.LogWarn("MultiLanguageManager:OnLanguageSettingChanged: skip HeSDK sync, unsupported LanguageType: " .. tostring(language_type))
  end
  return true
end

function MultiLanguageManager:OnVoiceSettingChanged(SettingKey)
  local SettingValue = _SP.GameSettingSystem:GetSettingValue(SettingKey)
  if not SettingValue then
    _SP.Logger.Log("MultiLanguageManager:OnVoiceSettingChanged: SettingValue is nil")
    return false
  end
  return true
end

local VMLocalizeArgs = {n = 0}

function MultiLanguageManager:TryGetLocalizedText(LocalizeID, LocalizeMark, ...)
  local LocalizedText = _SP.LocalizeUtil.GetLocalizeText(LocalizeID)
  local ArgsLength = select("#", ...)
  if ArgsLength > 0 then
    if not LocalizeMark then
      LocalizedText = _SP.LocalizeUtil.FormatText(LocalizedText, ...)
    else
      for i = 1, ArgsLength do
        local Arg = select(i, ...)
        local bNeedLocalize = _SP.LocalizeUtil.IsMarkedLocalize(LocalizeMark, i - 1)
        VMLocalizeArgs[i] = bNeedLocalize and _SP.LocalizeUtil.GetLocalizeText(Arg) or Arg
      end
      for i = ArgsLength + 1, VMLocalizeArgs.n do
        VMLocalizeArgs[i] = nil
      end
      VMLocalizeArgs.n = ArgsLength
      LocalizedText = _SP.LocalizeUtil.FormatText(LocalizedText, table.unpack(VMLocalizeArgs, 1, VMLocalizeArgs.n))
    end
  end
  return LocalizedText
end

function MultiLanguageManager:TryGetLocalizedTextForVM(LocalizeID, LocalizeMark, bIgnoreMultiLanRichTextConversion, ...)
  local LocalizedText = _SP.MultiLanguageManager:GetLanguageTransData(LocalizeID, bIgnoreMultiLanRichTextConversion)
  local ArgsLength = select("#", ...)
  if ArgsLength > 0 then
    if not LocalizeMark then
      LocalizedText = _SP.LocalizeUtil.FormatText(LocalizedText, ...)
    else
      for i = 1, ArgsLength do
        local Arg = select(i, ...)
        local bNeedLocalize = _SP.LocalizeUtil.IsMarkedLocalize(LocalizeMark, i - 1)
        VMLocalizeArgs[i] = bNeedLocalize and _SP.MultiLanguageManager:GetLanguageTransData(Arg, bIgnoreMultiLanRichTextConversion) or Arg
      end
      for i = ArgsLength + 1, VMLocalizeArgs.n do
        VMLocalizeArgs[i] = nil
      end
      VMLocalizeArgs.n = ArgsLength
      LocalizedText = _SP.LocalizeUtil.FormatText(LocalizedText, table.unpack(VMLocalizeArgs, 1, VMLocalizeArgs.n))
    end
  end
  return LocalizedText
end

function MultiLanguageManager:GetFormattedTransText(TransID, ...)
  local SourceStr = self:GetLanguageTransData(TransID)
  if type(SourceStr) ~= "string" then
    return tostring(TransID)
  end
  local Args = {
    ...
  }
  if 0 == #Args then
    return SourceStr
  end
  return (string.gsub(SourceStr, "{(%d+)}", function(Key)
    local Val = Args[tonumber(Key) + 1]
    return nil ~= Val and tostring(Val) or "{" .. Key .. "}"
  end))
end

return MultiLanguageManager
