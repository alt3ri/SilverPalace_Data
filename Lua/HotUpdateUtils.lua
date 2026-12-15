local HotUpdateUtils = {}
local json = require("Util/Json/dkjson")

function HotUpdateUtils.GetErrorCode(errorCode, fallback)
  if type(errorCode) == "number" and 0 ~= errorCode or type(errorCode) == "string" and errorCode:find("%S") and 0 ~= tonumber(errorCode) then
    return errorCode
  end
  return fallback
end

function HotUpdateUtils.GetVersionResponseTrackData(data)
  if type(data) ~= "table" then
    return {}
  end
  return {
    raw_error_code = HotUpdateUtils.GetErrorCode(data.ErrorCode),
    server_ext = type(data.Ext) == "string" and data.Ext ~= "" and data.Ext or nil,
    req_result = "string" == type(data.ReqResult) and data.ReqResult or nil
  }
end

function HotUpdateUtils.IsCdnWhitelistBlocked(data)
  return data.ReqResult == "OK" and data.ErrorCode == "NotInCdnWhitelist" and 0 == #data.Data
end

local cachedStartUpVersion

function HotUpdateUtils.NormalizeLocalPath(localPath)
  if nil == localPath then
    return nil
  end
  return string.gsub(localPath, "\\", "/")
end

function HotUpdateUtils.CacheStartUpVersion()
  if nil ~= cachedStartUpVersion then
    return
  end
  cachedStartUpVersion = _SP.CPPUtil.GetStartUpVersion()
  _SP.Logger.Log("HotUpdateUtils: StartUpVersion cached: " .. tostring(cachedStartUpVersion))
end

function HotUpdateUtils.GetOriginalPackageVersion()
  return cachedStartUpVersion
end

function HotUpdateUtils.GetVersion()
  local startupVersion = cachedStartUpVersion or _SP.CPPUtil.GetStartUpVersion()
  local configVersion = _SP.CPPUtil.GetConfigVersion()
  if HotUpdateUtils.IsNewVersion(startupVersion, configVersion) then
    return configVersion
  end
  return startupVersion
end

function HotUpdateUtils.splitVersion(version)
  local parts = {}
  for part in string.gmatch(version, "%d+") do
    table.insert(parts, tonumber(part))
  end
  return parts
end

function HotUpdateUtils.IsNewVersion(BaseVersion, TargetVersion)
  return UE.UVersionHelper.IsNewVersion(BaseVersion, TargetVersion)
end

function HotUpdateUtils.IsNewApp(BaseVersion, TargetVersion)
  local v1Parts = HotUpdateUtils.splitVersion(BaseVersion)
  local v2Parts = HotUpdateUtils.splitVersion(TargetVersion)
  local v1a = v1Parts[1] or 0
  local v1b = v1Parts[2] or 0
  local v1c = v1Parts[3] or 0
  local v2a = v2Parts[1] or 0
  local v2b = v2Parts[2] or 0
  local v2c = v2Parts[3] or 0
  if v1a < v2a or v1b < v2b or v1c < v2c then
    return true
  end
  return false
end

function HotUpdateUtils.IsOverlayInstalled(baseVersion, cachedVersion)
  if type(baseVersion) ~= "string" or type(cachedVersion) ~= "string" then
    return false
  end
  local baseParts = HotUpdateUtils.splitVersion(baseVersion)
  local cachedParts = HotUpdateUtils.splitVersion(cachedVersion)
  if #baseParts < 2 or #cachedParts < 2 then
    return false
  end
  return baseParts[1] ~= cachedParts[1] or baseParts[2] ~= cachedParts[2]
end

local FAST_CHECK_CACHE_FILE = "fast_check_cache.json"

function HotUpdateUtils.GetFastCheckCompletedVersion()
  local ok, content = pcall(function()
    local versionExt = UE.UVersionUpdateExt.Get()
    if nil == versionExt then
      return nil
    end
    return versionExt:LoadCacheFile(versionExt:GetFastCheckCacheDir(), FAST_CHECK_CACHE_FILE)
  end)
  if not ok or nil == content or "" == content then
    return nil
  end
  local decodeOk, cache = pcall(json.decode, content)
  if not decodeOk or type(cache) ~= "table" then
    return nil
  end
  local completedVersion = cache.completed_version
  if type(completedVersion) ~= "string" or "" == completedVersion then
    return nil
  end
  return completedVersion
end

function HotUpdateUtils.GetDisplayVersion()
  if _SP == nil or nil == _SP.CPPUtil then
    return nil
  end
  if _SP.IsEditor or not _SP.CPPUtil.IsHotUpdate() then
    return _SP.CPPUtil.GetLastestVersion()
  end
  local baseVersion = HotUpdateUtils.GetVersion()
  local cachedVersion = HotUpdateUtils.GetFastCheckCompletedVersion()
  if nil == cachedVersion or "" == cachedVersion then
    return baseVersion
  end
  if HotUpdateUtils.IsOverlayInstalled(baseVersion, cachedVersion) then
    return baseVersion
  end
  if HotUpdateUtils.IsNewVersion(baseVersion, cachedVersion) then
    return cachedVersion
  end
  return baseVersion
end

function HotUpdateUtils.ReloadConfig_Package()
  if not _SP.IsEditor then
    UE.USPVersionConfigManager.Reload()
  end
end

function HotUpdateUtils.ShouldDownloadPakInfo(pakInfo, multiLanguage)
  local languageTag = pakInfo and pakInfo.languageTag
  if "SO" == languageTag then
    return true
  end
  if multiLanguage and multiLanguage:IsLanguageTag(languageTag) then
    return multiLanguage:ShouldDownload(languageTag)
  end
  return true
end

function HotUpdateUtils.IsDebugVerUpdate()
  local isDebugVerUpdate = _SP.CPPUtil.GetIniInfo("DebugVersionUpdate.ini", "Settings", "Enable") == "True"
  return isDebugVerUpdate
end

function HotUpdateUtils.GetDebugVerUpdateVersion()
  local version = _SP.CPPUtil.GetIniInfo("DebugVersionUpdate.ini", "Settings", "Version")
  if nil == version or "" == version then
    version = "1.07.21.0"
  end
  return version
end

function HotUpdateUtils.GetDebugVerUpdatePlat()
  local plat = _SP.CPPUtil.GetIniInfo("DebugVersionUpdate.ini", "Settings", "Plat")
  if nil == plat or "" == plat then
    plat = "Win64"
  end
  return plat
end

function HotUpdateUtils.GetDebugVerUpdateRegion()
  local region = _SP.CPPUtil.GetIniInfo("DebugVersionUpdate.ini", "Settings", "Region")
  if nil == region or "" == region then
    region = "Beta"
  end
  return region
end

function HotUpdateUtils.GetDebugVerUpdateEnv()
  local env = _SP.CPPUtil.GetIniInfo("DebugVersionUpdate.ini", "Settings", "Env")
  if nil == env or "" == env then
    env = "Test"
  end
  return env
end

function HotUpdateUtils.GetNeedManuallyBuildPSO()
  local res = true
  local config = _SP.CPPUtil.GetIniInfo("DefaultEngine.ini", "/Script/Engine.RendererSettings", "r.ManuallyPrecompilePSO")
  res = "False" ~= config
  return res
end

local NON_AUTH_UUID = "HotUpdate_User"

function HotUpdateUtils.BuildVersionQueryUrl(hotUpdateUrl, version, env, plat, region, preDownload)
  local url_list = {}
  table.insert(url_list, hotUpdateUrl)
  table.insert(url_list, "/queryversionres")
  table.insert(url_list, "?ver=" .. version)
  table.insert(url_list, "&env=" .. env)
  table.insert(url_list, "&plat=" .. plat)
  table.insert(url_list, "&region=" .. region)
  local commonInfo = json.decode(UE.FTrackLibrary.GetCommonInfo())
  if "table" ~= type(commonInfo) or type(commonInfo.user_platform) ~= "string" or commonInfo.user_platform == "" then
    return nil, "Failed to read SDK common_info.user_platform"
  end
  table.insert(url_list, "&platform=" .. commonInfo.user_platform)
  if true == preDownload then
    table.insert(url_list, "&preDownload=1")
  end
  table.insert(url_list, "&udid=" .. _SP.TrackSystem:GetDeviceUdid())
  if _SP.GEnv.AuthRequired then
    local auth = _SP.VersionUpdateManager.AuthenticInfo
    table.insert(url_list, "&app_id=" .. auth.AppID)
    table.insert(url_list, "&channel_name=" .. auth.ChannelName)
    table.insert(url_list, "&channel_token=" .. string.gsub(auth.ChannelToken, "%+", "%%2B"))
    table.insert(url_list, "&hei_token=" .. string.gsub(auth.HeiToken, "%+", "%%2B"))
    if auth.Version ~= nil and "" ~= auth.Version then
      table.insert(url_list, "&auth_ver=" .. auth.Version)
    end
  else
    table.insert(url_list, "&uuid=" .. NON_AUTH_UUID)
  end
  return table.concat(url_list)
end

function HotUpdateUtils.BuildRedactedVersionInfoLog(data)
  if type(data) ~= "table" then
    return "<unparsable>"
  end
  local parts = {}
  table.insert(parts, "ReqResult=" .. tostring(data.ReqResult))
  table.insert(parts, "ErrorCode=" .. tostring(data.ErrorCode))
  if type(data.Ext) == "string" then
    table.insert(parts, "Ext=" .. json.encode(data.Ext))
  elseif data.Ext ~= nil then
    table.insert(parts, "Ext=<invalid:" .. type(data.Ext) .. ">")
  end
  local dataList = data.Data
  if type(dataList) ~= "table" then
    table.insert(parts, "Data=absent")
    return table.concat(parts, " ")
  end
  table.insert(parts, "DataNum=" .. tostring(#dataList))
  local first = dataList[1]
  if type(first) ~= "table" then
    table.insert(parts, "Data[1]=invalid")
    return table.concat(parts, " ")
  end
  table.insert(parts, "ver=" .. tostring(first.ver))
  table.insert(parts, "fileinfo=" .. tostring("table" == type(first.fileinfo) and #first.fileinfo or 0))
  local keyList = first.keyDict
  if type(keyList) ~= "table" then
    table.insert(parts, "keyDict=absent")
    return table.concat(parts, " ")
  end
  local guids = {}
  for _, entry in ipairs(keyList) do
    local guid = type(entry) == "table" and entry.GUID or nil
    table.insert(guids, nil ~= guid and "" ~= guid and tostring(guid) or "<none>")
  end
  table.insert(parts, "keyDict=" .. tostring(#keyList))
  table.insert(parts, "guids=[" .. table.concat(guids, ",") .. "]")
  return table.concat(parts, " ")
end

function HotUpdateUtils.BytesToMB(bytes)
  return math.floor((tonumber(bytes) or 0) / 1048576)
end

function HotUpdateUtils.BytesToKB(bytes)
  return math.floor((tonumber(bytes) or 0) / 1024)
end

return HotUpdateUtils
