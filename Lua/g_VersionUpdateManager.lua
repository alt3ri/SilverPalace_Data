local VersionUpdateManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
VersionUpdateManager.Authentic = require("Global/GlobalSystem/VersionSystem/Authentic")
VersionUpdateManager.MultiLanguage = require("Global/GlobalSystem/VersionSystem/MultiLanguage")
VersionUpdateManager.Resource = require("Global/GlobalSystem/VersionSystem/Resource")
VersionUpdateManager.RegionUtil = require("Global/GlobalSystem/VersionSystem/RegionUtil")
VersionUpdateManager.VersionQuery = require("Global/GlobalSystem/VersionSystem/VersionQuery")
VersionUpdateManager.RegionLatencyProbe = require("Global/GlobalSystem/VersionSystem/RegionLatencyProbe")
VersionUpdateManager.BasePackageLinkProbe = require("Global/GlobalSystem/VersionSystem/BasePackageLinkProbe")
VersionUpdateManager.HotUpdateUtils = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUtils")
local ServerSelectionData = require("Global/GlobalSystem/VersionSystem/ServerSelectionData")
local WebsiteCN = ""
local WebsiteOverseas = ""
local AppStoreCN = "https://apps.apple.com/app/id6758292180"
local AppStoreOverseas = "https://apps.apple.com/us/app/silver-palace/id6758292278"
local AppStoreTestFlight = "https://testflight.apple.com/join/"

function VersionUpdateManager:OnInitialize()
  _SP.Logger.Log("[StartupUpdate] update succeeded")
  _SP.VersionUpdateManager = self
  self.UpdateMode = "Formal"
  self.PreDownloadContext = nil
  self.PreDownloadProgress = {
    state = "Unknown",
    planReady = false,
    downloadedBytes = 0,
    totalBytes = 0,
    downloadProgress = 0,
    verifyProgress = 0,
    speedBytesPerSec = 0
  }
  self.IsHotUpdate = _SP.CPPUtil.IsHotUpdate() and not _SP.IsEditor
  self.ClientUrlMap = nil
  self.IsAuditVersion = nil
  self.AuditNoDownload = false
  self.ServerSelectionData = ServerSelectionData.New()
  self.ServerSelectionUrlMap = false
  self.OnVersionUpdateFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAllPakMounted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAllPakMountedEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnAllPakMounted, self, self.OnAllPakMountedFromCpp)
  self.OnPakMountBlocked = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPakMountBlockedEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnPakMountBlocked, self, self.OnPakMountBlockedFromCpp)
  self.bWorldPakMountDone = false
  self.bWorldPakMountBlocked = false
  self.WorldPakMountBlockReason = 0
  self.Version = _SP.CPPUtil.GetConfigVersion()
  if _SP.LocalCacheManager then
    local settingStr = _SP.LocalCacheManager:GetLCCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "IsSkipSplash")
    self.IsSkipSplash = "true" == settingStr
  else
    self.IsSkipSplash = false
  end
  self.IsFormal = true
  self.AuthenticInfo = {
    AppID = "silver",
    ChannelName = "",
    ChannelToken = "",
    HeiToken = "",
    ChannelUid = "",
    UserId = "",
    Version = "",
    bOnHeLogin = false,
    bInAntiAddiction = false
  }
  self:ResetPaksInfo()
  self.Authentic:OnInitialize()
  self.MultiLanguage:OnInitialize()
  self.Resource:OnInitialize()
  self.RegionUtil:OnInitialize()
  self.VersionQuery:OnInitialize()
  self.RegionLatencyProbe:OnInitialize()
  self.BasePackageLinkProbe:OnInitialize()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnCoreTick)
end

function VersionUpdateManager:OnUnInitialize()
  self.Authentic:OnUnInitialize()
  self.MultiLanguage:OnUnInitialize()
  self.Resource:OnUnInitialize()
  self.RegionUtil:OnUnInitialize()
  self.VersionQuery:OnUnInitialize()
  self.RegionLatencyProbe:OnUnInitialize()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.OnAllPakMountedEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAllPakMountedEventID)
    self.OnAllPakMountedEventID = nil
  end
  if self.OnPakMountBlockedEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnPakMountBlockedEventID)
    self.OnPakMountBlockedEventID = nil
  end
  if self.OnAllPakMounted then
    self.OnAllPakMounted:RemoveAll()
    self.OnAllPakMounted = nil
  end
  if self.OnPakMountBlocked then
    self.OnPakMountBlocked:RemoveAll()
    self.OnPakMountBlocked = nil
  end
  self.bWorldPakMountDone = false
  self.bWorldPakMountBlocked = false
  self.WorldPakMountBlockReason = 0
end

function VersionUpdateManager:OnCoreTick(DeltaTime)
  if self.bJumpToVersionUpdate then
    self.bJumpToVersionUpdate = false
    self:JumpToVersionUpdateInner(self.argsJumpToVersionUpdate)
    self.argsJumpToVersionUpdate = nil
  end
end

function VersionUpdateManager:RegisterOnVersionUpdateFinished(obj, func, ...)
  return self.OnVersionUpdateFinished:Register(obj, func, ...)
end

function VersionUpdateManager:UnregisterOnVersionUpdateFinished(bindId)
  self.OnVersionUpdateFinished:UnRegister(bindId)
end

function VersionUpdateManager:RegisterOnAllPakMounted(obj, func, ...)
  return self.OnAllPakMounted:Register(obj, func, ...)
end

function VersionUpdateManager:UnregisterOnAllPakMounted(bindId)
  self.OnAllPakMounted:UnRegister(bindId)
end

function VersionUpdateManager:RegisterOnPakMountBlocked(obj, func, ...)
  return self.OnPakMountBlocked:Register(obj, func, ...)
end

function VersionUpdateManager:UnregisterOnPakMountBlocked(bindId)
  self.OnPakMountBlocked:UnRegister(bindId)
end

function VersionUpdateManager:OnAllPakMountedFromCpp()
  _SP.Logger.Log("[VersionUpdateManager] OnAllPakMountedFromCpp: all world paks mounted, broadcasting")
  local ext = UE.UVersionUpdateExt.Get()
  local updatedCount = 0
  for _, pakInfo in pairs(self.PaksInfo) do
    if pakInfo.shouldDownload and not pakInfo.isValid and pakInfo.localPath and ext:GetFileSize(pakInfo.localPath) > 0 then
      self:SetPakValidity(pakInfo, true)
      updatedCount = updatedCount + 1
    end
  end
  if updatedCount > 0 then
    _SP.Logger.Log("[VersionUpdateManager] OnAllPakMountedFromCpp: updated isValid for " .. updatedCount .. " paks")
  end
  self.bWorldPakMountDone = true
  self.bWorldPakMountBlocked = false
  self.WorldPakMountBlockReason = 0
  self.OnAllPakMounted:Broadcast()
end

function VersionUpdateManager:OnPakMountBlockedFromCpp(Reason)
  self.bWorldPakMountDone = false
  self.bWorldPakMountBlocked = true
  self.WorldPakMountBlockReason = Reason or 0
  _SP.Logger.LogError("[LoginProcedure] VersionUpdateManager:OnPakMountBlockedFromCpp reason=" .. tostring(self.WorldPakMountBlockReason))
  self.OnPakMountBlocked:Broadcast(self.WorldPakMountBlockReason)
end

function VersionUpdateManager:IsWorldPakMountDone()
  return self.bWorldPakMountDone == true
end

function VersionUpdateManager:IsWorldPakMountBlocked()
  return self.bWorldPakMountBlocked == true
end

function VersionUpdateManager:GetWorldPakMountBlockReason()
  return self.WorldPakMountBlockReason or 0
end

function VersionUpdateManager:ResetWorldPakMountState()
  self.bWorldPakMountDone = false
  self.bWorldPakMountBlocked = false
  self.WorldPakMountBlockReason = 0
end

function VersionUpdateManager:GetPakFreeSpace()
  local downloadPath = UE.UVersionUpdateExt.Get():GetPersistentDownloadDir()
  return UE.UVersionUpdateExt.Get():GetFreeSpace(downloadPath)
end

function VersionUpdateManager:GetAudioPakFreeSpace()
  return self:GetPakFreeSpace()
end

function VersionUpdateManager:JumpToVersionUpdate(args)
  local mode = args and args.type
  if "PreDownload" == mode then
    if self.bJumpToVersionUpdate or self.PreDownloadContext == nil or _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.LoginV1 then
      return false
    end
    self.UpdateMode = "PreDownload"
  else
    self.UpdateMode = "ResRestore" == mode and "Repair" or "Formal"
  end
  self.IsFormal = self.UpdateMode ~= "Repair"
  self.bJumpToVersionUpdate = true
  self.argsJumpToVersionUpdate = args
  return true
end

function VersionUpdateManager:JumpToVersionUpdateInner(args)
  if _SP.ModuleManager.CurrentModule ~= nil and _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.LoginV1 and _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.VersionUpdate then
    if _SP.IsEditor then
      _SP.Logger.Log("VersionUpdateManager:Jump2VersionUpdate: In World, SwitchToStartUpLevel")
    end
    _SP.SceneManager:BackToStartUp()
  else
    self.IsSkipSplash = true
    if _SP.IsEditor then
      _SP.Logger.Log("VersionUpdateManager:Jump2VersionUpdate: not In World SwitchTo VersionUpdate Module")
    end
    if nil ~= args and nil ~= args.type and args.type == "ResRestore" then
      _SP.VersionUpdateManager.IsFormal = false
    end
    _SP.ModuleManager:SwitchMainModule(_SP.CommonDefine.ModuleType.VersionUpdate)
    if nil ~= args and nil ~= args.type and args.type == "ResRestore" then
      local versionSystem = _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate.SubSystems.VersionUpdate
      if versionSystem then
        versionSystem:OnClickedResRestore()
      end
    end
  end
end

function VersionUpdateManager:ResetPaksInfo()
  self.PaksInfo = {}
  self.ZipsInfo = {}
  UE.UPakMountExt.Get():SetAllowedMountPaks(UE.TArray(""))
  _SP.VersionUpdateManager.MultiLanguage:ResetPaksInfo()
  UE.UPakMountExt.Get():ResetSoUpdateState()
end

function VersionUpdateManager:GetPreDownloadProgress()
  local result = {}
  for key, value in pairs(self.PreDownloadProgress or {}) do
    result[key] = value
  end
  return result
end

function VersionUpdateManager:SetPreDownloadProgress(snapshot)
  self.PreDownloadProgress = {}
  for key, value in pairs(snapshot) do
    self.PreDownloadProgress[key] = value
  end
end

function VersionUpdateManager:SetPakValidity(pakInfo, valid)
  pakInfo.isValid = valid
  local pre = self.PreDownloadContext
  for _, info in pairs({
    self.PaksInfo[pakInfo.localPath],
    pre and pre.PaksInfo[pakInfo.localPath]
  }) do
    if info.fullMD5 and pakInfo.fullMD5 and info.fullMD5:lower() == pakInfo.fullMD5:lower() and tonumber(info.size) == tonumber(pakInfo.size) then
      info.isValid = valid
    end
  end
end

function VersionUpdateManager:GetRetainedResourceMaps()
  local paks, zips = {}, {}
  for path, info in pairs(self.PaksInfo or {}) do
    paks[path] = info
  end
  for path, info in pairs(self.ZipsInfo or {}) do
    zips[path] = info
  end
  local pre = self.PreDownloadContext
  if pre then
    for path, info in pairs(pre.PaksInfo) do
      if nil == paks[path] then
        paks[path] = info
      end
    end
    for path, info in pairs(pre.ZipsInfo) do
      if nil == zips[path] then
        zips[path] = info
      end
    end
  end
  return paks, zips
end

function VersionUpdateManager:PublishFormalMountPaks(formalVersion)
  local paths = UE.TArray("")
  for path, info in pairs(self.PaksInfo or {}) do
    if info.filename and info.filename:sub(-4):lower() == ".pak" then
      paths:Add(path)
    end
  end
  UE.UPakMountExt.Get():SetAllowedMountPaks(paths)
  local pre = self.PreDownloadContext
  local excludedCount = 0
  for path, info in pairs(pre and pre.PaksInfo or {}) do
    if info.filename and info.filename:sub(-4):lower() == ".pak" and not self.PaksInfo[path] then
      excludedCount = excludedCount + 1
    end
  end
  _SP.Logger.Log(string.format("[PakMountFilter] formalVersion=%s formalManifestPaks=%d preDownloadVersion=%s excludedPreDownloadPaks=%d", tostring(formalVersion), paths:Length(), pre and pre.version or "none", excludedCount))
end

function VersionUpdateManager:ClearPreDownload()
  self.PreDownloadContext = nil
  self:SetPreDownloadProgress({
    state = "Unavailable",
    hasPreDownload = false,
    planReady = false,
    downloadedBytes = 0,
    totalBytes = 0,
    downloadProgress = 0,
    verifyProgress = 0,
    speedBytesPerSec = 0
  })
end

function VersionUpdateManager:IsAudioPakDownloaded(languageType)
  return self.MultiLanguage:IsAudioPakDownloaded(languageType)
end

function VersionUpdateManager:GetAudioPakDownloadSize(languageType)
  return self.MultiLanguage:GetAudioPakDownloadSize(languageType)
end

function VersionUpdateManager:CollectAudioPakStates()
  return self.MultiLanguage:CollectAudioPakStates()
end

function VersionUpdateManager:GetAudioPakInfos(languageType)
  return self.MultiLanguage:GetAudioPakInfos(languageType)
end

function VersionUpdateManager:UninstallAudioPak(languageType)
  return self.MultiLanguage:UninstallAudioPaks(languageType)
end

function VersionUpdateManager:UpdateAuthenticInfo(inChannelName, inChannelToken, inHeiToken, inChannelUid, inVersion)
  self.AuthenticInfo.ChannelName = inChannelName or self.AuthenticInfo.ChannelName
  self.AuthenticInfo.ChannelToken = inChannelToken or self.AuthenticInfo.ChannelToken
  self.AuthenticInfo.HeiToken = inHeiToken or self.AuthenticInfo.HeiToken
  self.AuthenticInfo.ChannelUid = inChannelUid or self.AuthenticInfo.ChannelUid
  self.AuthenticInfo.Version = inVersion or self.AuthenticInfo.Version
end

function VersionUpdateManager:ClearAuthenticInfo()
  self.AuthenticInfo.ChannelName = ""
  self.AuthenticInfo.ChannelToken = ""
  self.AuthenticInfo.HeiToken = ""
  self.AuthenticInfo.ChannelUid = ""
  self.AuthenticInfo.UserId = ""
  self.AuthenticInfo.Version = ""
  self.AuthenticInfo.bOnHeLogin = false
  self.AuthenticInfo.bInAntiAddiction = false
  self.ServerSelectionData:ResetAccount()
  self.RegionUtil.sdkUserId = nil
  self.RegionUtil.userRegion = nil
end

function VersionUpdateManager:SetUserId(inUserId)
  self.AuthenticInfo.UserId = inUserId
end

function VersionUpdateManager:GetUserId()
  return self.AuthenticInfo.UserId
end

function VersionUpdateManager:GetLoginChannel()
  if not self.AuthenticInfo or not self.AuthenticInfo.bOnHeLogin then
    return ""
  end
  local channelName = self.AuthenticInfo.ChannelName or ""
  if "" == channelName then
    _SP.Logger.LogError("VersionUpdateManager:GetLoginChannel channel is empty after login")
    return ""
  end
  if "mobile" == channelName or "email" == channelName then
    local platform = _SP.CPPUtil.TargetType()
    if "Editor" == platform then
      return "Win64"
    end
    if "Win64" == platform or "IOS" == platform or "Android" == platform then
      return platform
    end
    _SP.Logger.LogError("VersionUpdateManager:GetLoginChannel official channel is unsupported on platform: " .. tostring(platform))
    return ""
  end
  return channelName
end

function VersionUpdateManager:SetOnHeLogin(inbOnHeLogin)
  self.AuthenticInfo.bOnHeLogin = inbOnHeLogin
end

function VersionUpdateManager:IsOnHeLogin()
  return self.AuthenticInfo.bOnHeLogin
end

function VersionUpdateManager:GetServerSelectionData()
  local urlMap = self.ClientUrlMap
  if not rawequal(urlMap, self.ServerSelectionUrlMap) then
    self.ServerSelectionUrlMap = urlMap
    self.ServerSelectionData:UpdateCatalog(urlMap, self.RegionUtil:GetAvailableRegions())
  end
  return self.ServerSelectionData
end

function VersionUpdateManager:IsInLoginProcedure()
  return _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1 or _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate
end

function VersionUpdateManager:GetVersionUpdateChannel()
  local buildChannel = string.lower(tostring(UE.FTrackLibrary.GetDcPlatform() or ""))
  return {
    IsBilibili = string.find(buildChannel, "bilibili", 1, true) ~= nil,
    IsTapTap = nil ~= string.find(buildChannel, "taptap", 1, true),
    IsEpic = nil ~= string.find(buildChannel, "epic", 1, true),
    IsGoogle = nil ~= string.find(buildChannel, "google", 1, true)
  }
end

function VersionUpdateManager.BuildAndroidBasePackageUrl(targetVersion, dcPlatform, isCNRegion)
  if type(targetVersion) ~= "string" or "" == targetVersion then
    return nil, "empty target version"
  end
  if type(dcPlatform) ~= "string" or "" == dcPlatform then
    return nil, "empty dc platform"
  end
  local versionPrefix = targetVersion:match("^(%d+%.%d+%.%d+)%.%d+$")
  if nil == versionPrefix then
    return nil, "invalid target version"
  end
  local versionForUrl = versionPrefix .. ".0"
  local baseUrl = "https://apksp.leyuansu.com/apk/"
  if VersionUpdateManager.BasePackageLinkProbe.UsingOfficialAOSDownloadLink() then
    baseUrl = "https://apksilvercdn.leyuansu.com/apkv2/"
  end
  return baseUrl .. string.format("silverpalace-%s-%s-%s.apk", isCNRegion and "cn" or "global", versionForUrl, string.lower(dcPlatform)), nil
end

function VersionUpdateManager.PickBasePackageKind(links)
  local main = links and links.main
  if nil == main or main.state ~= "Arrived" then
    return "main"
  end
  if main.ok then
    return "main"
  end
  local backup = links.backup
  if nil ~= backup and backup.state == "Arrived" and backup.ok then
    return "backup"
  end
  return "main"
end

function VersionUpdateManager.BuildBasePackageUrl(kind, targetVersion, dcPlatform, isCNRegion)
  local validated, reason = VersionUpdateManager.BuildAndroidBasePackageUrl(targetVersion, dcPlatform, isCNRegion)
  if nil == validated then
    return nil, reason
  end
  local fileName = string.match(validated, "([^/]+)$")
  if nil == fileName then
    return nil, "invalid base package file name"
  end
  local baseUrl = VersionUpdateManager.BasePackageLinkProbe.MainBaseUrl
  if "backup" == kind then
    baseUrl = VersionUpdateManager.BasePackageLinkProbe.BackupBaseUrl
  end
  return baseUrl .. fileName, nil
end

function VersionUpdateManager.AppendTfLaunchParams(url, dcPlatform)
  if string.lower(tostring(dcPlatform or "")) ~= "tf" then
    return url
  end
  if not VersionUpdateManager.BasePackageLinkProbe.UsingOfficialAOSDownloadLink() then
    return url
  end
  local encode = UE.USPFunctionLibrary and UE.USPFunctionLibrary.EncodeToUrlSafeBase64
  if type(encode) ~= "function" then
    return nil, "EncodeToUrlSafeBase64 unavailable"
  end
  local commonInfo = _SP.TrackSystem and _SP.TrackSystem:GetDecodedCommonInfo()
  if type(commonInfo) ~= "table" then
    return nil, "dc common info unavailable"
  end
  local raw = "(" .. (commonInfo.channel_id or "") .. "|" .. (commonInfo.user_platform or "") .. "|" .. (commonInfo.sub_platform or "") .. ")"
  local base64 = encode(raw)
  if "string" ~= type(base64) or "" == base64 then
    return nil, "empty base64"
  end
  local separator = string.find(url, "?", 1, true) and "&" or "?"
  _SP.Logger.LogFormat("[VersionUpdate] tf link params: raw=%s, base64=%s", raw, base64)
  return string.format("%s%splatform=tf&source=%s&comment=%s", url, separator, base64, base64)
end

function VersionUpdateManager:TryLaunchAndroidBasePackageDownload(links)
  if string.lower(_SP.GEnv.Platform or "") ~= "android" then
    _SP.Logger.Log("[VersionUpdate] android base download skipped, platform=" .. (_SP.GEnv.Platform or ""))
    return true
  end
  local subModules = _SP.ModuleManager and _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules
  local vuModule = subModules and subModules.VersionUpdate
  local vuSystem = vuModule and vuModule.SubSystems and vuModule.SubSystems.VersionUpdate
  local targetVersion = vuSystem and vuSystem:GetTargetVersion()
  local dcPlatform = _SP.TrackSystem and _SP.TrackSystem:GetDcPlatform()
  local isCNRegion = _SP.CPPUtil.IsCNRegion()
  _SP.Logger.LogFormat("[VersionUpdate] android base download: version=%s, channel=%s, isCNRegion=%s", tostring(targetVersion), tostring(dcPlatform), tostring(isCNRegion))
  local url, reason
  local probe = VersionUpdateManager.BasePackageLinkProbe
  if probe.HasBackup() then
    local picked = links or vuSystem and vuSystem.BasePkgLink
    local kind = VersionUpdateManager.PickBasePackageKind(picked)
    if "main" == kind and picked and picked.main and picked.main.state == "Arrived" and not picked.main.ok then
      _SP.Logger.LogWarn("[VersionUpdate] main and backup link both unreachable, fallback to main")
    end
    url, reason = VersionUpdateManager.BuildBasePackageUrl(kind, targetVersion, dcPlatform, isCNRegion)
  else
    url, reason = VersionUpdateManager.BuildAndroidBasePackageUrl(targetVersion, dcPlatform, isCNRegion)
  end
  if nil == url then
    _SP.Logger.LogWarn("[VersionUpdate] android base download build failed: " .. tostring(reason))
    return false, reason, vuSystem.ErrorCodes.BaseDownloadUrlFailed
  end
  url, reason = VersionUpdateManager.AppendTfLaunchParams(url, dcPlatform)
  if nil == url then
    _SP.Logger.LogWarn("[VersionUpdate] android base download params failed: " .. tostring(reason))
    return false, reason, vuSystem.ErrorCodes.BaseDownloadParamsFailed
  end
  _SP.Logger.Log("[VersionUpdate] android base download url: " .. url)
  UE.USPUIFunctionLibrary.LaunchURLByHeSDK(url)
  return true
end

function VersionUpdateManager:VersionUpdateJump()
  local platform = string.lower(tostring(_SP.GEnv.Platform or ""))
  local channel = self:GetVersionUpdateChannel()
  _SP.Logger.LogFormat("[VersionUpdate] VersionUpdateJump: platform=%s, dcPlatform=%s, bilibili=%s, taptap=%s, epic=%s, google=%s", tostring(_SP.GEnv.Platform), tostring(UE.FTrackLibrary.GetDcPlatform()), tostring(channel.IsBilibili), tostring(channel.IsTapTap), tostring(channel.IsEpic), tostring(channel.IsGoogle))
  if "win64" == platform or "windows" == platform or "editor" == platform then
    if channel.IsBilibili then
      UE.UKismetSystemLibrary.RestartApplication()
    else
      if channel.IsTapTap or channel.IsEpic then
      else
      end
    end
  elseif "android" == platform then
    if channel.IsBilibili then
      UE.UKismetSystemLibrary.RestartApplication()
    elseif channel.IsTapTap or channel.IsGoogle then
      UE.USPGameLuaFunctionLibrary.GameUpdateByHeSDK(true, "", false, function()
      end)
    else
      return self:TryLaunchAndroidBasePackageDownload()
    end
  elseif "ios" == platform then
    local appStore
    if _SP.CPPUtil.IsEarlyAccess() then
      appStore = AppStoreTestFlight
    else
      appStore = AppStoreOverseas
      if _SP.CPPUtil.IsCNRegion() then
        appStore = AppStoreCN
      end
    end
    UE.USPGameLuaFunctionLibrary.GameUpdateByHeSDK(true, appStore, false, function()
    end)
  end
  return true
end

return VersionUpdateManager
