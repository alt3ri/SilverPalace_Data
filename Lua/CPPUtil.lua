local CPPUtil = {}
local useServiceUrlDebugConfig = false
local NonOfficialPackageNames = {
  "com.happyelements.silverpalace.pc.bilibili",
  "com.happyelements.silverpalace.bilibili"
}

function CPPUtil.RegisterCPPSystem(SystemPath)
  local SystemClass = UE.LoadClass(SystemPath)
  UE.USPGameSystemManager.Get(_SP.OwningGameInstance):RegisterGameSystemFromLua(SystemClass)
end

function CPPUtil.UnRegisterCPPSystem(SystemPath)
  local SystemClass = UE.LoadClass(SystemPath)
  UE.USPGameSystemManager.Get(_SP.OwningGameInstance):UnregisterGameSystem(SystemClass)
end

function CPPUtil.GetModuleTypeOnGameInitialize()
  local world = _SP.GetWorld()
  local LevelPath = UE.USPGameLuaFunctionLibrary.GetCurrentLevelName(world)
  _SP.Logger.Log(name)
  if _SP.GDevSetting.LevelModuleTypeConfig[LevelPath] ~= nil then
    return _SP.GDevSetting.LevelModuleTypeConfig[LevelPath]
  else
    return require("Global/Common/CommonDefine").ModuleType.BigWorld
  end
end

function CPPUtil.GetP4UserInfo(fileName, Delegate)
  UE.USPHttpHelper.GetInst():HttpPost_CPP("http://10.160.2.66:8266/GetP4User?FileName=" .. fileName, "66666", Delegate)
end

function CPPUtil.UploadMemInfo()
  _SP.CPPUtil.ExecuteConsoleCommand("memreport -full -csv")
  local protoFilesStr = _SP.LoadManager:FindFiles("Profiling/MemReports/", "*.memreport", _SP.PathUtil.DirectoryType.Saved)
  local splitFlag = "*"
  string.gsub(protoFilesStr, "[^" .. splitFlag .. "]+", function(w)
    UE.FNetExtension.SendHttpPost_CPP(w, "http://10.160.2.66:8266/MemoryCheck?version=" .. tostring(_SP.VersionUpdateManager.Version))
  end)
  CPPUtil.RemoveDir("Profiling/MemReports/", _SP.PathUtil.DirectoryType.Saved)
end

function CPPUtil.GetIniInfo(configName, Section, Key, DirectoryType)
  if nil == DirectoryType then
    DirectoryType = _SP.PathUtil.DirectoryType.Configs
  end
  return UE.USPFunctionLibrary.GetIniConfig(configName, Section, Key, DirectoryType)
end

function CPPUtil.TargetType()
  local Platform = _SP.CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "TargetType")
  return Platform
end

function CPPUtil.GetPackageType()
  local env = CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "PackageEnv")
  if nil == env or "" == env then
    return "Daily"
  else
    return env
  end
end

function CPPUtil.IsInternalPackage()
  local packageType = CPPUtil.GetPackageType()
  return "Beta" ~= packageType and "Release" ~= packageType
end

function CPPUtil.ReadPackageName()
  local platform = _SP.GEnv.Platform
  if "Win64" == platform or "Editor" == platform then
    return CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "PackageName")
  end
  return nil, "unsupported platform"
end

function CPPUtil.IsOfficialPackage()
  local packageName, errorMessage = CPPUtil.ReadPackageName()
  if type(packageName) ~= "string" or "" == packageName then
    _SP.Logger.LogError(string.format("CPPUtil.IsOfficialPackage: %s, platform=%s", errorMessage or "package name is missing or invalid", tostring(_SP.GEnv.Platform)))
    return false
  end
  return not _SP.SPUtil.TableContains(NonOfficialPackageNames, packageName)
end

function CPPUtil.GetServerFilterEnvs()
  local cfg = CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "ServerFilterEnvs")
  local res = {}
  if nil ~= cfg then
    local splited = _SP.SPUtil.split(cfg, ";")
    if nil ~= splited then
      for _, v in pairs(splited) do
        table.insert(res, v)
      end
    end
  end
  return res
end

function CPPUtil.GetServerFilterBranches()
  local cfg = CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "ServerFilterBranch")
  local res = {}
  if nil ~= cfg then
    local splited = _SP.SPUtil.split(cfg, ";")
    if nil ~= splited then
      for _, v in pairs(splited) do
        table.insert(res, v)
      end
    end
  end
  return res
end

function CPPUtil.GetRegionType()
  local region = CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "Region")
  if nil == region or "" == region then
    _SP.Logger.LogError("CPPUtil.GetRegionType: region is nil or \"\" ")
    return "CN"
  else
    return region
  end
end

function CPPUtil.IsCNRegion()
  local IsCN = CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "IsCNRegion")
  if nil ~= IsCN and string.upper(IsCN) == "TRUE" then
    return true
  else
    return false
  end
end

function CPPUtil.AuthRequired()
  local env = CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "IsAuth")
  if "False" == env or nil == env or "" == env then
    return false
  else
    return true
  end
end

function CPPUtil.GetMappedChannelName(section, fallback)
  local buildChannel = UE.FTrackLibrary.GetDcPlatform()
  local channelName = CPPUtil.GetIniInfo("ChannelNameMapping.ini", section, buildChannel)
  if nil == channelName or "" == channelName then
    if nil ~= fallback and "" ~= fallback then
      channelName = fallback
    else
      channelName = buildChannel
    end
    _SP.Logger.LogError(string.format("CPPUtil.GetMappedChannelName missing config, Section = %s, BuildChannel = %s, fallback = %s", tostring(section), tostring(buildChannel), tostring(channelName)))
  end
  return channelName, buildChannel
end

function CPPUtil.GetLoginChannelName()
  return CPPUtil.GetMappedChannelName("LoginChannel", "onekey")
end

function CPPUtil.GetPaymentChannelName()
  return CPPUtil.GetMappedChannelName("PaymentChannel", "he")
end

function CPPUtil.GetStartUpProjectCL()
  return UE.USPFunctionLibrary.GetIniConfig("StartUpDev/Version.ini", "ClientVersion", "ProjectChangelist", _SP.PathUtil.DirectoryType.Content)
end

function CPPUtil.GetProjectCL()
  if CPPUtil.TargetType() == "Editor" then
    return CPPUtil.GetIniInfo("EditorVersion.ini", "EditorVersion", "ProjectChangelist")
  end
  return UE.USPVersionConfigManager.GetConfig("ClientVersion", "ProjectChangelist")
end

function CPPUtil.GetEngineCL()
  if CPPUtil.TargetType() == "Editor" then
    return CPPUtil.GetIniInfo("EditorVersion.ini", "EditorVersion", "EngineChangelist")
  end
  return UE.USPVersionConfigManager.GetConfig("ClientVersion", "EngineChangelist")
end

function CPPUtil.GetStream()
  local stream
  if CPPUtil.TargetType() == "Editor" then
    stream = CPPUtil.GetIniInfo("EditorVersion.ini", "EditorVersion", "Stream")
  else
    stream = UE.USPVersionConfigManager.GetConfig("ClientVersion", "Stream")
  end
  if nil ~= stream then
    stream = stream:match("^\"?(.-)\"?$")
  end
  return stream
end

function CPPUtil.IsServiceUrlPrefixEnabled()
  return CPPUtil.GetIniInfo("ServiceUrlPrefix.ini", "Control", "NoCLEnabled") == "True"
end

function CPPUtil.SplitVersion(version)
  local parts = {}
  for part in tostring(version):gmatch("%d+") do
    parts[#parts + 1] = tonumber(part)
  end
  return parts
end

function CPPUtil.GetHigherVersion(baseVersion, targetVersion)
  if nil == baseVersion or "" == baseVersion then
    return targetVersion
  end
  if nil == targetVersion or "" == targetVersion then
    return baseVersion
  end
  local baseParts = CPPUtil.SplitVersion(baseVersion)
  local targetParts = CPPUtil.SplitVersion(targetVersion)
  for index = 1, math.max(#baseParts, #targetParts) do
    local basePart = baseParts[index] or 0
    local targetPart = targetParts[index] or 0
    if basePart ~= targetPart then
      return basePart < targetPart and targetVersion or baseVersion
    end
  end
  return baseVersion
end

function CPPUtil.GetServiceUrlPrefix(overrideCL)
  local cl = "" == overrideCL and "0" or overrideCL or ""
  local prefix = UE.USPFunctionLibrary.GetServiceUrlPrefix(cl, useServiceUrlDebugConfig)
  return "" ~= prefix and prefix or nil
end

function CPPUtil.InsertServicePrefix(url, overrideCL)
  if nil == url or "" == url then
    return url
  end
  local prefix = CPPUtil.GetServiceUrlPrefix(overrideCL)
  if nil == prefix then
    return nil
  end
  local protocolEnd = url:find("://")
  if protocolEnd then
    local pathStart = url:find("/", protocolEnd + 3)
    if pathStart then
      return url:sub(1, pathStart - 1) .. prefix .. url:sub(pathStart)
    else
      return url .. prefix
    end
  else
    return url .. prefix
  end
end

function CPPUtil.GetStartUpVersion()
  return UE.USPFunctionLibrary.GetIniConfig("StartUpDev/Version.ini", "ClientVersion", "Version", _SP.PathUtil.DirectoryType.Content)
end

function CPPUtil.GetConfigVersion()
  return UE.USPVersionConfigManager.GetConfig("ClientVersion", "Version")
end

function CPPUtil.GetLastestVersion()
  if _SP.VersionUpdateManager.Version == nil then
    return CPPUtil.GetConfigVersion()
  end
  return _SP.VersionUpdateManager.Version
end

function CPPUtil.IsHotUpdate()
  local isHotUpdate = CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "IsHotUpdate")
  if "False" == isHotUpdate or nil == isHotUpdate or "" == isHotUpdate then
    return false
  else
    return true
  end
end

function CPPUtil.GetHotUpdateUrl()
  local rawStartupCL = CPPUtil.GetStartUpProjectCL()
  local rawConfigCL = CPPUtil.GetProjectCL()
  local startupNum = tonumber(rawStartupCL) or 581700
  local configNum = tonumber(rawConfigCL) or 581700
  local hotUpdateCL = startupNum < configNum and tostring(configNum) or tostring(startupNum)
  _SP.Logger.Log(string.format("CPPUtil.GetHotUpdateUrl: startupCL=%s configCL=%s -> hotUpdateCL=%s", tostring(rawStartupCL), tostring(rawConfigCL), hotUpdateCL))
  local region = _SP.VersionUpdateManager.RegionUtil:GetHotUpdateRegion()
  if not region then
    return nil, "invalid hot-update region from backend area"
  end
  local url = CPPUtil.GetURLWithRegion(region, "HotUpdate")
  if "string" ~= type(url) or "" == url then
    return nil, "missing hot-update URL for region: " .. region
  end
  local hotUpdateUrl = CPPUtil.InsertServicePrefix(url, hotUpdateCL)
  if not hotUpdateUrl then
    return nil, "failed to build hot-update service prefix for region: " .. region
  end
  return hotUpdateUrl
end

function CPPUtil.IsWindowsLauncher()
  local isWindows = CPPUtil.TargetType() == "Win64"
  local isLauncher = CPPUtil.GetIniInfo("WindowsLauncher.ini", "Control", "Enable") == "True"
  return isWindows and isLauncher
end

function CPPUtil.IsEarlyAccess()
  return CPPUtil.GetIniInfo("EarlyAccess.ini", "Control", "Enable") == "True"
end

function CPPUtil.IsCE()
  return CPPUtil.GetIniInfo("EarlyAccess.ini", "Control", "CE") == "True"
end

function CPPUtil.IsServerSelectEnabled()
  return string.lower(CPPUtil.GetIniInfo("ServerSelect.ini", "Control", "Enable")) == "true"
end

function CPPUtil.GetServerUrl(region)
  region = region or _SP.VersionUpdateManager.RegionUtil:GetUserRegion()
  return CPPUtil.InsertServicePrefix(CPPUtil.GetURLWithRegion(region, "Server"))
end

function CPPUtil.GetAnnouncementUrl()
  local url = CPPUtil.GetURLWithRegion(_SP.VersionUpdateManager.RegionUtil:GetUserRegion(), "Announcement")
  return CPPUtil.InsertServicePrefix(url)
end

function CPPUtil.GetGachaRecordUrl()
  return CPPUtil.GetURLWithRegion(_SP.VersionUpdateManager.RegionUtil:GetUserRegion(), "GachaRecord")
end

function CPPUtil.ExecuteConsoleCommand(command)
  local world = _SP.GetWorld()
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(world, command, UE.UGameplayStatics.GetPlayerController(world, 0))
end

function CPPUtil.RemoveDir(path, directoryType)
  _SP.LoadManager:DeleteDirectoryRecursively(path, directoryType)
end

function CPPUtil.GetClientUrlQueryUrl(env)
  local endpoint = UE.USPFunctionLibrary.GetClientUrlEndpoint(env or CPPUtil.GetPackageType(), CPPUtil.IsEarlyAccess(), "/query_client_url", useServiceUrlDebugConfig)
  if "" == endpoint then
    return nil, "invalid client URL endpoint configuration"
  end
  return endpoint
end

function CPPUtil.GetURLWithRegion(regionName, urlType)
  local urlMap = _SP.VersionUpdateManager.ClientUrlMap
  local regionUrls = urlMap and urlMap[regionName]
  local url = regionUrls and regionUrls[urlType .. "Url"]
  if type(url) ~= "string" or "" == url then
    _SP.Logger.LogError("CPPUtil.GetURLWithRegion: URL missing, regionName=" .. tostring(regionName) .. ", urlType=" .. tostring(urlType))
    return ""
  end
  _SP.Logger.Log("CPPUtil.GetURLWithRegion: regionName=" .. tostring(regionName) .. ", urlType=" .. tostring(urlType) .. ", url=" .. tostring(url))
  return url
end

function CPPUtil.IsMobilePlatform()
  local platform = _SP.GEnv.Platform
  return "IOS" == platform or "Android" == platform
end

return CPPUtil
