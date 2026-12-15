local PathUtil = {}
PathUtil.DirectoryType = {
  Root = 0,
  Content = 1,
  Saved = 2,
  Configs = 3,
  None = 4
}

function PathUtil.CombinePathByType(filePath, dirType)
  return UE.USPFunctionLibrary.GetCombineProjectPath(filePath, dirType, false)
end

function PathUtil.ConvertWidgetPathToLuaPath(WidgetPath)
  if string.sub(WidgetPath, 1, 7) == "StartUp" then
    string.gsub(WidgetPath, "/Game", "", 1)
  else
    string.gsub(WidgetPath, "/Game/UI", "Module", 1)
  end
end

function PathUtil.GetMoviePath(relativePath)
  local moviePath = "MoviesCri/"
  local movieExtension = ".usm"
  if _SP.IsEditor then
    local moviePlatform = "Editor"
    if UE.USPSystemFunctionLibrary.IsFeatureLevelPreviewActive() then
      local previewPlatform = UE.USPSystemFunctionLibrary.GetPreviewPlatformNameString()
      if "Android" == previewPlatform or "IOS" == previewPlatform then
        moviePlatform = previewPlatform
      else
        moviePlatform = "Win64"
      end
    end
    moviePath = moviePath .. moviePlatform .. "/"
  end
  local moviePath_com = moviePath .. relativePath .. movieExtension
  local full_path = PathUtil.CombinePathByType(moviePath_com, _SP.PathUtil.DirectoryType.Content)
  if UE.UBlueprintPathsLibrary.FileExists(full_path) then
    moviePath_com = "./" .. moviePath_com
    _SP.Logger.Log("PathUtil.GetMoviePath: " .. moviePath_com)
    return moviePath_com
  end
  _SP.Logger.LogWarn("PathUtil.GetMoviePath usm default path missing, fallback to language path, relativePath: " .. relativePath)
  local textSettingVal = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage) or ""
  local textLanguage = _SP.MultiLanguageManager:GetLanguageType(textSettingVal) or ""
  local languageText = _SP.MultiLanguageManager.Config.Short2Full[textLanguage] or ""
  local moviePath_lan = moviePath .. languageText .. "/" .. relativePath .. movieExtension
  local full_path = PathUtil.CombinePathByType(moviePath_lan, _SP.PathUtil.DirectoryType.Content)
  if UE.UBlueprintPathsLibrary.FileExists(full_path) then
    moviePath_lan = "./" .. moviePath_lan
    _SP.Logger.Log("PathUtil.GetMoviePath: " .. moviePath_lan)
    return moviePath_lan
  end
  local englishText = _SP.MultiLanguageManager.Config.Short2Full[_SP.MultiLanguageManager.Config.LanguageType.c_en] or ""
  if "" ~= languageText and "" ~= englishText and languageText ~= englishText then
    local moviePath_en = moviePath .. englishText .. "/" .. relativePath .. movieExtension
    local full_path_en = PathUtil.CombinePathByType(moviePath_en, _SP.PathUtil.DirectoryType.Content)
    if UE.UBlueprintPathsLibrary.FileExists(full_path_en) then
      moviePath_en = "./" .. moviePath_en
      _SP.Logger.Log("PathUtil.GetMoviePath: " .. moviePath_en)
      return moviePath_en
    end
  end
  _SP.Logger.LogWarn("PathUtil.GetMoviePath failed, relativePath: " .. relativePath)
  return ""
end

function PathUtil.GetUIMultiLanguagePath(relativePath)
  local textSettingVal = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  local textLanguage = _SP.MultiLanguageManager:GetLanguageType(textSettingVal)
  local languageText = _SP.MultiLanguageManager.Config.Short2Full[textLanguage]
  if not languageText then
    _SP.Logger.LogError("PathUtil.GetUIMultiLanguagePath: get languageText failed. textSettingVal: " .. tostring(textSettingVal) .. ", relativePath: " .. tostring(relativePath))
    return ""
  end
  local assetPath = "/Game/UI/MultiLanguage/" .. languageText .. "/" .. relativePath
  return assetPath
end

return PathUtil
