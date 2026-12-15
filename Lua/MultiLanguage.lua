local MultiLanguage = {}

function MultiLanguage:OnInitialize()
end

function MultiLanguage:OnUnInitialize()
end

function MultiLanguage:ResetPaksInfo()
  self:ClearLanguagePaks()
  self.AudioLanguageType = nil
  self.TextLanguageType = nil
  self.ChapterLanguageType = nil
  self.ChapterNumbers = {}
end

function MultiLanguage:ClearLanguagePaks()
  self.TagMap = {}
  self.AudioLanguagePaks = {}
end

function MultiLanguage:InitLanguageType()
  local textSettingVal = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  _SP.MultiLanguageManager:LoadStartUpLanguageTable(textSettingVal)
  self.TextLanguageType = _SP.MultiLanguageManager:GetLanguageType(textSettingVal)
  local audioSettingVal = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  self.AudioLanguageType = _SP.MultiLanguageManager:GetVoiceType(audioSettingVal)
  self.ChapterLanguageType = self.AudioLanguageType
  self.ChapterNumbers = {
    "000",
    "001",
    "800",
    "999"
  }
end

function MultiLanguage:TryParseLanguageTag(tag)
  if type(tag) ~= "string" then
    return false
  end
  local parts = {}
  for p in string.gmatch(tag, "[^_]+") do
    table.insert(parts, p)
  end
  if 3 ~= #parts then
    return false
  end
  local typeName = parts[2]
  if "Text" ~= typeName and "Audio" ~= typeName and "Chapter" ~= typeName then
    return false
  end
  self.TagMap[tag] = {
    language = parts[1],
    type = parts[2],
    number = parts[3]
  }
  return true
end

function MultiLanguage:IsLanguageTag(tag)
  return nil ~= tag and nil ~= self.TagMap[tag]
end

function MultiLanguage:ShouldDownload(tag)
  local tagInfo = self.TagMap[tag]
  if nil == tagInfo then
    _SP.Logger.LogError("MultiLanguage:ShouldDownload: cannot find tagInfo in self.TagMap, call jinghong.xu. tag: " .. tag)
    return false
  end
  local languageCheck = false
  if tagInfo.language == "Common" then
    languageCheck = true
  else
    local languageType
    if tagInfo.type == "Text" then
      languageType = self.TextLanguageType
    elseif tagInfo.type == "Audio" then
      languageType = self.AudioLanguageType
    elseif tagInfo.type == "Chapter" then
      languageType = self.ChapterLanguageType
    end
    if nil ~= languageType then
      languageCheck = tagInfo.language == _SP.MultiLanguageManager.Config.Short2Full[languageType]
    end
  end
  local charpterNumberCheck = false
  if tagInfo.number == "None" then
    charpterNumberCheck = true
  else
    charpterNumberCheck = true
  end
  if tagInfo.type == "Text" then
    languageCheck = true
  end
  return languageCheck and charpterNumberCheck
end

function MultiLanguage:AddToLanguagePaks(pakInfo)
  local tagInfo = self.TagMap[pakInfo.languageTag]
  if nil == tagInfo then
    _SP.Logger.LogError("MultiLanguage:AddToLanguagePaks: cannot find tagInfo in self.TagMap, call jinghong.xu. tag: " .. pakInfo.languageTag)
    return
  end
  if tagInfo.type == "Audio" or tagInfo.type == "Chapter" then
    if nil == self.AudioLanguagePaks[tagInfo.language] then
      self.AudioLanguagePaks[tagInfo.language] = {}
    end
    self.AudioLanguagePaks[tagInfo.language][pakInfo.localPath] = pakInfo
  end
end

function MultiLanguage:IsAudioPakDownloaded(languageType)
  if not _SP.VersionUpdateManager.IsHotUpdate then
    return true
  end
  local languageName = _SP.MultiLanguageManager.Config.Short2Full[languageType]
  if not languageName then
    _SP.Logger.LogError("MultiLanguage:IsAudioPakDownloaded wrong languageType: " .. languageType)
    return false
  end
  local languagePaks = self.AudioLanguagePaks[languageName]
  if type(languagePaks) ~= "table" or next(languagePaks) == nil then
    _SP.Logger.LogWarn("MultiLanguage:IsAudioPakDownloaded: languagePaks has no element")
    return false
  end
  for _, pakInfo in pairs(languagePaks) do
    local tagInfo = pakInfo and self.TagMap[pakInfo.languageTag]
    if nil == tagInfo then
      _SP.Logger.LogError("MultiLanguage:IsAudioPakDownloaded invalid languageTag: " .. tostring(pakInfo and pakInfo.languageTag) .. ", path: " .. tostring(pakInfo and pakInfo.localPath))
      return false
    end
    if pakInfo.isValid == false then
      _SP.Logger.Log("MultiLanguage:IsAudioPakDownloaded incomplete or not downloaded: " .. tostring(languageType))
      return false
    end
  end
  return true
end

function MultiLanguage:GetAudioPakDownloadSize(languageType)
  if not _SP.VersionUpdateManager.IsHotUpdate then
    return 0
  end
  local languageName = _SP.MultiLanguageManager.Config.Short2Full[languageType]
  if not languageName then
    _SP.Logger.LogError("MultiLanguage:GetAudioPakDownloadSize wrong languageType: " .. languageType)
    return false
  end
  local languagePaks = self.AudioLanguagePaks[languageName]
  if type(languagePaks) ~= "table" or next(languagePaks) == nil then
    _SP.Logger.LogWarn("MultiLanguage:GetAudioPakDownloadSize: languagePaks has no element")
    return 0
  end
  local result = 0
  for _, pakInfo in pairs(languagePaks) do
    result = result + pakInfo.size
  end
  return result
end

function MultiLanguage:CollectAudioPakStates()
  local versionExt = UE.UVersionUpdateExt.Get()
  local states = {}
  for _, pakInfo in pairs(_SP.VersionUpdateManager.PaksInfo or {}) do
    local tagInfo = pakInfo.languageTag and self.TagMap[pakInfo.languageTag] or nil
    if tagInfo and (tagInfo.type == "Audio" or tagInfo.type == "Chapter") then
      local shortName = _SP.MultiLanguageManager.Config.Full2Short[tagInfo.language]
      if shortName then
        local state = states[shortName]
        if not state then
          state = {DiskSize = 0}
          states[shortName] = state
        end
        local fileSize = versionExt:GetFileSize(pakInfo.localPath)
        if fileSize > 0 then
          state.DiskSize = state.DiskSize + fileSize
        end
      end
    end
  end
  for shortName, state in pairs(states) do
    state.Installed = self:IsAudioPakDownloaded(shortName)
  end
  return states
end

function MultiLanguage:GetAudioPakInfos(languageType)
  local languageName = _SP.MultiLanguageManager.Config.Short2Full[languageType]
  if not languageName then
    _SP.Logger.LogError("MultiLanguage:GetAudioPakInfos wrong languageType: " .. tostring(languageType))
    return {}
  end
  local result = {}
  for _, pakInfo in pairs(_SP.VersionUpdateManager.PaksInfo or {}) do
    local tagInfo = pakInfo.languageTag and self.TagMap[pakInfo.languageTag] or nil
    if tagInfo and tagInfo.language == languageName and (tagInfo.type == "Audio" or tagInfo.type == "Chapter") then
      table.insert(result, pakInfo)
    end
  end
  return result
end

function MultiLanguage:UninstallAudioPaks(languageType)
  local infos = self:GetAudioPakInfos(languageType)
  if 0 == #infos or not self:IsAudioPakDownloaded(languageType) then
    _SP.Logger.LogError("[AudioPakUninstall] reject, not fully downloaded: " .. tostring(languageType))
    return false, false
  end
  local versionExt = UE.UVersionUpdateExt.Get()
  _SP.Logger.Log(string.format("[AudioPakUninstall] start %s fileCount=%d", tostring(languageType), #infos))
  local pakMountExt = UE.UPakMountExt.Get()
  for _, pakInfo in ipairs(infos) do
    if pakInfo.filename:sub(-4):lower() == ".pak" and versionExt:GetFileSize(pakInfo.localPath) >= 0 then
      local unmountResult = pakMountExt:UnmountPak(pakInfo.localPath)
      _SP.Logger.Log(string.format("[AudioPakUninstall] unmount %s result=%s", tostring(pakInfo.filename), tostring(unmountResult)))
    end
  end
  local allDeleted = true
  local deletedCount = 0
  for _, pakInfo in ipairs(infos) do
    if versionExt:GetFileSize(pakInfo.localPath) >= 0 then
      versionExt:DeleteFile(pakInfo.localPath)
    end
    local sizeAfter = versionExt:GetFileSize(pakInfo.localPath)
    if sizeAfter >= 0 then
      allDeleted = false
      _SP.Logger.LogError(string.format("[AudioPakUninstall] delete failed sizeAfter=%s path=%s", tostring(sizeAfter), tostring(pakInfo.localPath)))
    else
      deletedCount = deletedCount + 1
      pakInfo.isValid = false
      pakInfo.isMounted = false
    end
  end
  _SP.Logger.Log(string.format("[AudioPakUninstall] done %s deleted=%d/%d allDeleted=%s", tostring(languageType), deletedCount, #infos, tostring(allDeleted)))
  return allDeleted, true
end

return MultiLanguage
