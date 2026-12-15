local s_VU_VU_VersionUpdate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local json = require("Util/Json/dkjson")
local Stage = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateStage")
local UIStage = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUIStage")
local Utils = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUtils")
local RestartReason = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateRestartReason")
local ZipInfo = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateZipInfo")
local PreDownload = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/lt_PreDownload")
local ConnectTimeOut = 30000
local ReadTimeOut = 30000
local SendVersionMaxRetry = 1
local SoStagingTimeOut = 600
local MountPakFrameBudgetMs = 30.0
local LOCAL_CHECK_USE_SAMPLED_HASH = true

function s_VU_VU_VersionUpdate:OnConstruct(waitingList)
  self.ErrorCodes = self.SubModuleConfig.ErrorCodes
  _SP.Logger.Log("VersionUpdate:OnConstruct")
  self.Stages = {}
  self.Stages[Stage.None] = self.Stage_None
  self.Stages[Stage.Splash] = self.Stage_Splash
  self.Stages[Stage.SendClientUrl] = self.Stage_SendClientUrl
  self.Stages[Stage.SendVersion] = self.Stage_SendVersion
  self.Stages[Stage.ReceiveVersion] = self.Stage_ReceiveVersion
  self.Stages[Stage.QueryPreDownloadInfo] = self.Stage_QueryPreDownloadInfo
  self.Stages[Stage.CancelPreDownload] = self.Stage_CancelPreDownload
  self.Stages[Stage.LocalCheckStart] = self.Stage_LocalCheckStart
  self.Stages[Stage.LocalChecking] = self.Stage_LocalChecking
  self.Stages[Stage.LocalCheckComplete] = self.Stage_LocalCheckComplete
  self.Stages[Stage.FirstLaunchSetting] = self.Stage_FirstLaunchSetting
  self.Stages[Stage.Wait] = self.Stage_Wait
  self.Stages[Stage.Downloading] = self.Stage_Downloading
  self.Stages[Stage.DownloadComplete] = self.Stage_DownloadComplete
  self.Stages[Stage.MountPak] = self.Stage_MountPak
  self.Stages[Stage.MountPaking] = self.Stage_MountPaking
  self.Stages[Stage.SoHotUpdateStart] = self.Stage_SoHotUpdateStart
  self.Stages[Stage.SoHotUpdate] = self.Stage_SoHotUpdate
  self.Stages[Stage.SoHotUpdateComplete] = self.Stage_SoHotUpdateComplete
  self.Stages[Stage.BasePakStageStart] = self.Stage_BasePakStageStart
  self.Stages[Stage.BasePakStaging] = self.Stage_BasePakStaging
  self.Stages[Stage.RestartGate] = self.Stage_RestartGate
  self.Stages[Stage.PSOCompileStart] = self.Stage_PSOCompileStart
  self.Stages[Stage.PSOCompiling] = self.Stage_PSOCompiling
  self.Stages[Stage.PSOCompileComplete] = self.Stage_PSOCompileComplete
  self.Stages[Stage.SwitchModule] = self.Stage_SwitchModule
  self.Stages[Stage.SwitchTransition] = self.Stage_SwitchTransition
  self.Stages[Stage.CloseGame] = self.Stage_CloseGame
  self.Stages[Stage.NoticeUpdateApp] = self.Stage_NoticeUpdateApp
  self.Stages[Stage.BasePackageDownloadFailed] = self.Stage_BasePackageDownloadFailed
  self.Stages[Stage.Authenticate] = self.Stage_Authenticate
  self.Stages[Stage.CheckDisclaimerAgreed] = self.Stage_CheckDisclaimerAgreed
  self.Stages[Stage.ResVerGetFailed] = self.Stage_ResVerGetFailed
  self.Stages[Stage.ClientUrlGetFailed] = self.Stage_ClientUrlGetFailed
  self.Stages[Stage.WaitExitConfirm] = self.Stage_WaitExitConfirm
  self.Stages[Stage.CheckNetworkStatusStart] = self.Stage_CheckNetworkStatusStart
  self.Stage = Stage.Wait
  self.CellularDownloadAccepted = false
  self.BasePkgProbeToken = 0
  self.NeedUpdateBasePackage = false
  self.BasePkgLink = {
    main = {state = "NotSent", ok = false},
    backup = {state = "NotSent", ok = false}
  }
  self.BasePkgProbeStartTime = nil
  self.OnStageChanged_UI = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CloseGameMessage = ""
  self.NoticeMessage = ""
  self.ErrorMessage = ""
  self.ErrorInfo = nil
  self.VersionResponseInfo = nil
  self.RequestUrl = nil
  self.PendingVersionResponseUrl = nil
  self.GlobalSystemLoadOver = false
  self.IsGameLogoAnimEnd = false
  self.OnVersionInfoUpdateLock = false
  self.SendVersionRetryCount = 0
  self.ClientUrlBootstrap = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/lt_ClientUrlBootstrap").New()
  self.ClientUrlBootstrap.ErrorCodes = self.ErrorCodes
  self.PreDownload = PreDownload.New()
  self.ClientUrlFailed = false
  self.ClientUrlAreaInvalid = false
  self.RequeryClientUrlForPromotion = false
  self.Downloader = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/lt_HotUpdateDownloader").New()
  self.Downloader:Bind(self, {
    onSucceeded = self.OnDownloadSucceeded,
    onStarted = self.OnDownloadStarted,
    onFailed = self.HandleResourceFailure,
    onNeedVersionRefetch = self.OnDownloadNeedVersionRefetch,
    onAborted = self.OnDownloadAborted,
    onPlanReady = self.OnDownloadPlanReady
  })
  self.BasePakUpdater = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/lt_BasePakUpdater").New()
  self.PSOCompileStartTime = -1
  self.files2CheckNum = 0
  self.md5List = nil
  self.xxh3List = nil
  _SP.InitConfig:InitializeStartUpDevCppConfig()
  _SP.Logger.Log("VersionUpdate:OnConstruct complete")
end

function s_VU_VU_VersionUpdate:OnInitialize(waitingList)
  _SP.Logger.Log("VersionUpdate:OnInitialize")
  self.IsPreDownload = _SP.VersionUpdateManager.UpdateMode == "PreDownload"
  UE.UVersionUpdateExt.Get():Dolphin_Init(_SP.GetWorld())
  self.PersistentDownloadPath = UE.UVersionUpdateExt.Get():GetPersistentDownloadDir()
  self.Downloader.PersistentDownloadPath = self.PersistentDownloadPath
  self.PreDownload:Bind(_SP.VersionUpdateManager, self.Downloader)
  _SP.Logger.Log("VersionUpdate:OnInitialize PersistentDownloadPath: " .. self.PersistentDownloadPath)
  UE.UVersionUpdateExt.Get():Dolphin_SetDownloadConfig(ConnectTimeOut, ReadTimeOut, self.PersistentDownloadPath)
  Utils.CacheStartUpVersion()
  self.Version = self.IsPreDownload and _SP.VersionUpdateManager.Version or Utils.GetVersion()
  self.Plat = _SP.CPPUtil.TargetType()
  self.Env = _SP.CPPUtil.GetPackageType()
  self.Region = _SP.CPPUtil.GetRegionType()
  if _SP.VersionUpdateManager.Debug then
    self.Version = _SP.VersionUpdateManager.Debug_Version
    self.Plat = _SP.VersionUpdateManager.Debug_Plat
    self.Region = _SP.VersionUpdateManager.Debug_Region
    self.Env = _SP.VersionUpdateManager.Debug_Env
  end
  _SP.Logger.Log("VersionUpdate: RealClientVersion:" .. self.Version .. ", Plat:" .. self.Plat .. ", Env:" .. self.Env .. ", Region:" .. self.Region)
  self.OnRequestResponsedEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnHttpRequestResponsed, self, self.OnGetVersionResponsed)
  self.OnAppDeactiveID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnApplicationWillDeactive, self, self.OnBootstrapDeactive)
  self.OnAppReactiveID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnApplicationHasReactive, self, self.OnBootstrapReactive)
  self.OnDownloadStateChangedEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnHotUpdateDownloadStateChanged, self, self.OnDownLoadEvent)
  self.OnPSOCompileTimeOutEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnPSOCompileTimeOut, self, self.OnPSOCompileTimeOut)
  self.PSOResultReason = nil
  if not self.IsPreDownload then
    _SP.VersionUpdateManager.Version = self.Version
    _SP.VersionUpdateManager:ResetPaksInfo()
    _SP.VersionUpdateManager.MultiLanguage:InitLanguageType()
  end
  self.IsAndroidSoHotUpdatePlatform = _SP.GEnv.Platform == "Android"
  self.SoUpdatePakPath = nil
  self.IsSoStagingWaiting = false
  self.SoStagingStartTimeSec = nil
  self.BasePakUpdater:Reset()
  self.RestartRequests = {}
  self.RestartRequestOrder = {}
  self.bPSOCacheVersionRecorded = false
  if not self.IsPreDownload then
    UE.UVersionUpdateExt.Get():SetHeSDKHotfixVersion(self.Version)
  end
  if not self.IsPreDownload then
    _SP.NetWork:NewConnectObj()
  end
  local freeSpace = UE.UVersionUpdateExt.Get():GetFreeSpace(self.PersistentDownloadPath)
  _SP.Logger.Log("VersionUpdate: Free space: " .. freeSpace)
  _SP.Logger.Log("VersionUpdate:OnInitialize completed")
end

function s_VU_VU_VersionUpdate:RequestRestart(reason)
  if not self.RestartRequests[reason] then
    self.RestartRequests[reason] = true
    table.insert(self.RestartRequestOrder, reason)
    _SP.Logger.Log("VersionUpdate:RequestRestart reason=" .. tostring(reason))
  end
end

function s_VU_VU_VersionUpdate:OnActive(WaitingList)
  _SP.Logger.Log("VersionUpdate:OnActive")
  _SP.VersionUpdateManager.Resource:StartPlayUpdateLoopVid()
  if _SP.VersionUpdateManager.IsSkipSplash then
    self.IsGameLogoAnimEnd = true
    _SP.VersionUpdateManager.IsSkipSplash = false
  end
  if self.IsPreDownload then
    self.Stage = Stage.SendVersion
    return
  end
  if _SP.VersionUpdateManager.IsFormal then
    self.Stage = Stage.Splash
  end
end

function s_VU_VU_VersionUpdate:HandleAntiAddictionBlock()
  if self.AntiAddictionHandled then
    return
  end
  self.AntiAddictionHandled = true
  _SP.Logger.Log("VersionUpdate:HandleAntiAddictionBlock: cancel download, freeze state machine")
  UE.UVersionUpdateExt.Get():Dolphin_CancelDownload()
end

function s_VU_VU_VersionUpdate:OnCoreTick()
  self:CheckBasePkgProbeWatchdog()
  if _SP.VersionUpdateManager.Authentic.IsAntiAddictionBlocked then
    self:HandleAntiAddictionBlock()
    return
  else
    self.AntiAddictionHandled = false
  end
  if self.Stage and self.Stages[self.Stage] then
    self.Stages[self.Stage](self)
  else
    _SP.Logger.LogError("VersionUpdate:OnCoreTick: Invalid self.Stage.")
  end
end

function s_VU_VU_VersionUpdate:OnClear(waitingList)
  _SP.Logger.Log("VersionUpdate:OnClear")
end

function s_VU_VU_VersionUpdate:OnUnInitialize()
  self.RequestUUID = nil
  self.RequestUrl = nil
  self.ErrorInfo = nil
  self.VersionResponseInfo = nil
  self.PreDownload:Reset()
  self.ClientUrlBootstrap:Invalidate()
  _SP.Logger.Log("VersionUpdate:OnUnInitialize")
  UE.UVersionUpdateExt.Get():Dolphin_UnInit()
  self.Downloader:Unbind()
  self.BasePkgProbeToken = (self.BasePkgProbeToken or 0) + 1
  self.BasePkgProbeStartTime = nil
  self.PSOResultReason = nil
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnRequestResponsedEventID)
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnDownloadStateChangedEventID)
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAppDeactiveID)
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAppReactiveID)
  if nil ~= self.OnPSOCompileTimeOutEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnPSOCompileTimeOutEventID)
    self.OnPSOCompileTimeOutEventID = nil
  end
  if self.OnOnAuthenticDoneID then
    _SP.VersionUpdateManager.Authentic:UnRegisterAuthenticDoneDelegate(self.OnOnAuthenticDoneID)
    self.OnOnAuthenticDoneID = nil
  end
  if self.Plat == "Win64" and not self.IsPreDownload then
    local cacheFileDir = _SP.PathUtil.CombinePathByType("Version", _SP.PathUtil.DirectoryType.Saved)
    local cacheFileName = "Version.txt"
    local cacheStr = self.Version
    UE.UVersionUpdateExt.Get():SaveCache(cacheFileDir, cacheFileName, cacheStr)
  end
end

function s_VU_VU_VersionUpdate:OnDownloadSucceeded()
  self.ErrorInfo = nil
  self.PreDownload:RefreshProgress()
  self.Stage = Stage.DownloadComplete
end

function s_VU_VU_VersionUpdate:OnDownloadStarted()
  self.Stage = Stage.Downloading
end

function s_VU_VU_VersionUpdate:HandleResourceFailure(uiStage, failure)
  local code = failure.error_code
  self:TrackVersionUpdateAuth(1, 2, failure.message, true, {
    error_code = code,
    raw_error_code = failure.raw_error_code,
    ui_stage = uiStage,
    content_id = uiStage == UIStage.ClientVerErr and self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid or nil,
    show_raw_error_code = failure.raw_error_code ~= nil and failure.raw_error_code ~= code
  })
  if self.IsPreDownload then
    self.PreDownload:SetPhase("Failed", code)
  end
  self.OnStageChanged_UI:Broadcast(uiStage)
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:OnDownloadNeedVersionRefetch()
  self.OnVersionInfoUpdateLock = false
  self.SendVersionRetryCount = 0
  self.Stage = Stage.SendVersion
end

function s_VU_VU_VersionUpdate:OnDownloadAborted()
  if self.IsPreDownload then
    self:CancelPreDownload()
    return
  end
  self.Stage = Stage.CloseGame
end

function s_VU_VU_VersionUpdate:OnDownloadPlanReady(plannedTotalSize)
  return self:CheckAndHandleInsufficientDiskSpace()
end

function s_VU_VU_VersionUpdate:Stage_None()
  _SP.Logger.LogError("VersionUpdate:Stage_None: Invalid VersionUpdate Stage None")
end

function s_VU_VU_VersionUpdate:Stage_Splash()
  if self.IsGameLogoAnimEnd then
    self.OnStageChanged_UI:Broadcast(UIStage.Main)
    if _SP.VersionUpdateManager.IsFormal then
      self.Stage = Stage.CheckDisclaimerAgreed
      if not _SP.GEnv.AuthRequired then
        self.Stage = Stage.CheckNetworkStatusStart
      end
    else
      self.Stage = Stage.SendVersion
    end
  end
end

function s_VU_VU_VersionUpdate:OnBootstrapDeactive()
  if self.ClientUrlBootstrap:Pause() then
    self.Stage = Stage.Wait
  end
end

function s_VU_VU_VersionUpdate:OnBootstrapReactive()
  if self.ClientUrlBootstrap:Resume() then
    self:OnClientUrlFailed("background cancellation", nil, {
      error_code = self.ErrorCodes.ClientUrlRequestFailed
    })
  end
end

function s_VU_VU_VersionUpdate:Stage_SendClientUrl()
  self.RequestUUID = nil
  self.RequestUrl = nil
  self.ErrorInfo = nil
  self.VersionResponseInfo = nil
  local manager = _SP.VersionUpdateManager
  local packageVersion = manager.Debug and manager.Debug_Version or _SP.CPPUtil.GetConfigVersion()
  local errorKind, reason, errorInfo = self.ClientUrlBootstrap:Request(self.Plat, self.Env, packageVersion, self.Region)
  if errorKind then
    self:OnClientUrlFailed(reason, errorKind, errorInfo)
    return
  end
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:OnClientUrlFailed(reason, errorKind, errorInfo)
  _SP.Logger.LogError("VersionUpdate: client URL bootstrap failed: " .. tostring(reason))
  self.ClientUrlBootstrap:Invalidate()
  self.ClientUrlAreaInvalid = errorKind == self.ClientUrlBootstrap.ErrorKind.Configuration
  if not self.ClientUrlAreaInvalid and self.ClientUrlBootstrap:CanRetry() then
    self.Stage = Stage.SendClientUrl
    return
  end
  self.ClientUrlFailed = true
  self.VersionResponseInfo = errorInfo
  local rawCode = errorInfo.raw_error_code
  self:TrackVersionUpdateAuth(1, 2, "client URL bootstrap failed: " .. tostring(reason), true, {
    error_code = errorInfo.error_code,
    raw_error_code = rawCode,
    ui_stage = UIStage.ClientUrlGetFailed
  })
  self.Stage = Stage.ClientUrlGetFailed
end

function s_VU_VU_VersionUpdate:OnClientUrlReceived(data, responseInfo)
  if self.RequeryClientUrlForPromotion and data.audit ~= false then
    responseInfo.error_code = responseInfo.raw_error_code or self.ErrorCodes.ClientUrlResponseInvalid
    self:OnClientUrlFailed("promotion not yet reflected by URL service", nil, responseInfo)
    return
  end
  local manager = _SP.VersionUpdateManager
  manager.ClientUrlMap = data.urls
  local userId = manager:IsOnHeLogin() and manager:GetUserId() or nil
  if not manager.RegionUtil:SetUserRegion(data.area, userId) then
    responseInfo.error_code = responseInfo.raw_error_code or self.ErrorCodes.ClientUrlRegionInvalid
    self:OnClientUrlFailed("no available URL region for package", self.ClientUrlBootstrap.ErrorKind.Configuration, responseInfo)
    return
  end
  manager.IsAuditVersion = data.audit
  manager.AuditNoDownload = false
  self.ClientUrlFailed = false
  self.ClientUrlAreaInvalid = false
  self.ClientUrlBootstrap:Reset()
  if self.RequeryClientUrlForPromotion then
    self.RequeryClientUrlForPromotion = false
    self.OnVersionInfoUpdateLock = false
    self.Stage = Stage.SendVersion
  else
    self.Stage = Stage.Authenticate
  end
end

function s_VU_VU_VersionUpdate:FailPreDownloadInfo(reason, errorInfo)
  self.PreDownload:Fail(reason, errorInfo)
  self.OnVersionInfoUpdateLock = false
  self.VersionResponseInfo = errorInfo
  local cdnBlocked = errorInfo.error_code == "NotInCdnWhitelist"
  self:TrackVersionUpdateAuth(1, 2, "predownload failed: " .. tostring(reason), true, {
    error_code = errorInfo.error_code,
    raw_error_code = errorInfo.raw_error_code,
    url = errorInfo.url,
    ui_stage = cdnBlocked and UIStage.AccountForbidden or UIStage.ResVerGetFailed,
    content_id = cdnBlocked and self.ParentSubModule.SubModuleConfig.LocIDs.CdnWhitelist or self.ParentSubModule.SubModuleConfig.LocIDs.VersionRequestFailed
  })
  if cdnBlocked then
    self.OnStageChanged_UI:Broadcast(UIStage.AccountForbidden)
    self.Stage = Stage.Wait
  else
    self.Stage = Stage.ResVerGetFailed
  end
end

function s_VU_VU_VersionUpdate:Stage_QueryPreDownloadInfo()
  self.Stage = Stage.Wait
  local reason, errorInfo = self.PreDownload:Request(self.versionInfo)
  if reason then
    self:FailPreDownloadInfo(reason, errorInfo)
  end
end

function s_VU_VU_VersionUpdate:ContinueAfterVersionQuery()
  local manager = _SP.VersionUpdateManager
  self.TargetVersion = self.versionInfo.ver
  if self.IsPreDownload and (self.TargetVersion ~= manager.Version or manager.PreDownloadContext == nil) then
    self.IsPreDownload = false
    manager.UpdateMode = "Formal"
    manager.IsFormal = true
    manager:ResetPaksInfo()
    manager.MultiLanguage:InitLanguageType()
    _SP.NetWork:NewConnectObj()
    UE.UVersionUpdateExt.Get():SetHeSDKHotfixVersion(self.Version)
    self.Downloader:OnConstruct(self.PersistentDownloadPath)
  end
  if self.IsPreDownload then
    if self.VersionResponseInfo then
      self.VersionResponseInfo.url = nil
    end
    local context = manager.PreDownloadContext
    if nil == context then
      self:FailPreDownloadInfo("predownload context is unavailable", {
        error_code = self.ErrorCodes.PreDownloadContextMissing
      })
      return
    end
    self.TargetVersion = context.version
    self.versionInfo = context.versionInfo
    if not self.Downloader:SetResourceContext(context) then
      self:FailPreDownloadInfo("download pipeline is busy", {error_code = -20003})
      return
    end
    if self.Downloader:IsAwaitingVersion() then
      if self.Downloader:OnVersionRefetched(self.versionInfo) then
        self:CheckNetworkAndStartDownload()
      end
    else
      self.Stage = Stage.LocalCheckStart
    end
  else
    if not self.Downloader:SetResourceContext(nil) then
      self:FailPreDownloadInfo("formal download pipeline is busy", {error_code = -20003})
      return
    end
    self.Stage = Stage.ReceiveVersion
  end
end

function s_VU_VU_VersionUpdate:CancelPreDownload()
  if not self.IsPreDownload or self.Stage == Stage.CancelPreDownload or self.Stage == Stage.SwitchModule or self.Stage == Stage.SwitchTransition then
    return false
  end
  local checking = self.Stage == Stage.LocalChecking
  self.CancelWaitMD5 = self.Downloader.VerifyBatch ~= nil or checking and nil ~= self.md5List and self.md5List:Length() > 0
  self.CancelWaitXxh3 = checking and nil ~= self.xxh3List and self.xxh3List:Length() > 0
  if self.Stage == Stage.Downloading then
    self.PreDownload:RefreshProgress(true)
  end
  self.BasePkgProbeToken = (self.BasePkgProbeToken or 0) + 1
  self.BasePkgProbeStartTime = nil
  self.NeedUpdateBasePackage = false
  self.Stage = Stage.CancelPreDownload
  self.RequestUUID = nil
  self.RequestUrl = nil
  self.ErrorInfo = nil
  self.VersionResponseInfo = nil
  self.PreDownload:Reset()
  self.PreDownload:SetPhase("Canceled")
  self.Downloader:Cancel()
  UE.UVersionUpdateExt.Get():CancelAsyncFileVerification()
  return true
end

function s_VU_VU_VersionUpdate:Stage_CancelPreDownload()
  local ext = UE.UVersionUpdateExt.Get()
  if self.CancelWaitMD5 and not ext:IsAsyncCalculateMD5Complete() then
    return
  end
  if self.CancelWaitXxh3 and not ext:IsAsyncXxHash3Complete() then
    return
  end
  _SP.Logger.Log("VersionUpdate: predownload canceled, returning to login")
  self.Stage = Stage.SwitchModule
end

function s_VU_VU_VersionUpdate:FinishPreDownload()
  local reason, errorInfo = self.PreDownload:Finish()
  if reason then
    self:FailPreDownloadInfo(reason, errorInfo)
    return
  end
  _SP.VersionUpdateManager.PreDownloadCompleteToastVersion = _SP.VersionUpdateManager.PreDownloadContext.version
  self.OnStageChanged_UI:Broadcast(UIStage.DownloadComplete)
  self.Stage = Stage.SwitchModule
end

function s_VU_VU_VersionUpdate:Stage_SendVersion()
  self.RequestUUID = nil
  self.RequestUrl = nil
  self.ErrorInfo = nil
  self.VersionResponseInfo = nil
  _SP.Logger.Log("VersionUpdate:Stage_SendVersion")
  local hotUpdateUrl, reason = _SP.CPPUtil.GetHotUpdateUrl()
  self.HotUpdateUrl = hotUpdateUrl
  if not hotUpdateUrl then
    _SP.Logger.LogError("VersionUpdate:Stage_SendVersion failed to get hot-update URL: " .. tostring(reason))
    self:OnClientUrlFailed(reason, self.ClientUrlBootstrap.ErrorKind.Configuration, {
      error_code = self.ErrorCodes.ClientUrlConfigInvalid
    })
    return
  end
  self.OnVersionInfoUpdateLock = false
  local url, reason = Utils.BuildVersionQueryUrl(self.HotUpdateUrl, self.Version, self.Env, self.Plat, self.Region)
  if not url then
    _SP.Logger.LogError("VersionUpdate: SDK platform info unavailable: " .. tostring(reason))
    self:TrackVersionUpdateAuth(1, 2, "SDK platform info unavailable: " .. tostring(reason), true, {
      error_code = self.ErrorCodes.SdkPlatformUnavailable,
      ui_stage = UIStage.SdkPlatformUnavailable
    })
    self.Stage = Stage.Wait
    self.OnStageChanged_UI:Broadcast(UIStage.SdkPlatformUnavailable)
    return
  end
  self.PreDownload:BeginVersionQuery(url, self.PersistentDownloadPath)
  self.RequestUrl = url
  self.RequestUUID = UE.UHttpExt.Get():SendRequest(url, 10)
  if self.RequestUUID == nil or self.RequestUUID < 0 then
    self.RequestUUID = nil
    self.RequestUrl = nil
    self:RetryGetResVer(url)
    return
  end
  _SP.Logger.Log("VersionUpdate:Stage_SendVersion: SendVersion UUID:" .. self.RequestUUID .. ", Url:" .. url)
  self:StartBasePackageLinkProbe()
  self.Stage = Stage.Wait
end

local BASE_PKG_PROBE_WEAK_VALUES = {__mode = "v"}

function s_VU_VU_VersionUpdate:StartBasePackageLinkProbe()
  self.NeedUpdateBasePackage = false
  if not _SP.VersionUpdateManager.BasePackageLinkProbe.HasBackup() then
    _SP.Logger.Log("[BasePackageLinkProbe] arm skipped, no backup link configured")
    return
  end
  self.BasePkgProbeToken = (self.BasePkgProbeToken or 0) + 1
  local token = self.BasePkgProbeToken
  self.BasePkgLink = {
    main = {state = "InFlight", ok = false},
    backup = {state = "InFlight", ok = false}
  }
  _SP.Logger.Log("[BasePackageLinkProbe] arm token=" .. tostring(token) .. ", main/backup in flight")
  local weakOwner = setmetatable({self}, BASE_PKG_PROBE_WEAK_VALUES)
  _SP.VersionUpdateManager.BasePackageLinkProbe:StartAll(function(kind, reachable, milliseconds)
    local owner = weakOwner[1]
    if nil == owner or token ~= owner.BasePkgProbeToken then
      _SP.Logger.LogWarn("[BasePackageLinkProbe] discard stale callback, kind=" .. tostring(kind))
      return
    end
    owner:OnBasePkgLinkSettled(kind, reachable, milliseconds)
  end)
  self.BasePkgProbeStartTime = _SP.VersionUpdateManager.BasePackageLinkProbe.Now()
end

function s_VU_VU_VersionUpdate:OnBasePkgLinkSettled(kind, reachable, milliseconds)
  local link = self.BasePkgLink and self.BasePkgLink[kind]
  if nil == link or link.state ~= "InFlight" then
    _SP.Logger.LogWarn("[BasePackageLinkProbe] ignore duplicate/invalid callback, kind=" .. tostring(kind))
    return
  end
  link.state = "Arrived"
  link.ok = true == reachable
  _SP.Logger.Log("[BasePackageLinkProbe] arrived kind=" .. tostring(kind) .. " reachable=" .. tostring(link.ok) .. " elapsed=" .. string.format("%.0f", milliseconds or 0) .. "ms")
  self:TryEnterNoticeUpdateApp()
  if not self:HasPendingBasePkgLink(self.BasePkgLink) then
    self.BasePkgProbeStartTime = nil
  end
end

function s_VU_VU_VersionUpdate:HasPendingBasePkgLink(links)
  for _, link in pairs(links or {}) do
    if link.state == "InFlight" then
      return true
    end
  end
  return false
end

function s_VU_VU_VersionUpdate:CheckBasePkgProbeWatchdog()
  local timeout = _SP.VersionUpdateManager.BasePackageLinkProbe.WatchdogSeconds
  local now = _SP.VersionUpdateManager.BasePackageLinkProbe.Now()
  if self.BasePkgProbeStartTime ~= nil and timeout <= now - self.BasePkgProbeStartTime then
    self.BasePkgProbeStartTime = nil
    if self:HasPendingBasePkgLink(self.BasePkgLink) then
      _SP.Logger.LogWarn("[BasePackageLinkProbe] watchdog timeout, force settle")
      for kind, link in pairs(self.BasePkgLink or {}) do
        if link.state == "InFlight" then
          self:OnBasePkgLinkSettled(kind, false, 0)
        end
      end
    end
  end
end

function s_VU_VU_VersionUpdate:TryEnterNoticeUpdateApp()
  if not self.NeedUpdateBasePackage then
    _SP.Logger.Log("[BasePackageLinkProbe] enter check: needApp=false, skip")
    return
  end
  local pending = {}
  for name, link in pairs(self.BasePkgLink or {}) do
    if link.state == "InFlight" then
      pending[#pending + 1] = name
    end
  end
  if #pending > 0 then
    _SP.Logger.Log("[BasePackageLinkProbe] enter check: waiting " .. table.concat(pending, ","))
    return
  end
  local main = (self.BasePkgLink or {}).main or {}
  local backup = (self.BasePkgLink or {}).backup or {}
  _SP.Logger.Log("[BasePackageLinkProbe] enter NoticeUpdateApp: main=" .. tostring(main.state) .. "(" .. tostring(main.ok) .. ") backup=" .. tostring(backup.state) .. "(" .. tostring(backup.ok) .. ")")
  self.Stage = Stage.NoticeUpdateApp
end

local function ValidateIoStoreFileInfoTriplets(fileinfo)
  local extsByBase = {}
  for _, fileInfo in pairs(fileinfo) do
    local languageTag = fileInfo.language
    if "StartUp" ~= languageTag and fileInfo.filename then
      local base, ext = fileInfo.filename:match("^(.*)%.([^.]+)$")
      if base and ext then
        ext = ext:lower()
        if "pak" == ext or "utoc" == ext or "ucas" == ext then
          local groupKey = tostring(languageTag) .. "::" .. base
          local exts = extsByBase[groupKey] or {languageTag = languageTag, base = base}
          exts[ext] = true
          extsByBase[groupKey] = exts
        end
      end
    end
  end
  for _, exts in pairs(extsByBase) do
    if (exts.utoc or exts.ucas) and (not (exts.pak and exts.utoc) or not exts.ucas) then
      local found = {}
      if exts.pak then
        table.insert(found, "pak")
      end
      if exts.utoc then
        table.insert(found, "utoc")
      end
      if exts.ucas then
        table.insert(found, "ucas")
      end
      local errMsg = string.format("VersionUpdate:Stage_ReceiveVersion IoStore fileinfo format error: chunk '%s' (language=%s) missing one of .pak/.utoc/.ucas (found: %s)", exts.base, tostring(exts.languageTag), table.concat(found, ","))
      return false, errMsg
    end
  end
  return true
end

function s_VU_VU_VersionUpdate:TryRegisterSoUpdatePak(localPath, fileInfo)
  if self.SoUpdatePakPath then
    local errMsg = "VersionUpdate:Stage_ReceiveVersion duplicate SO update pak"
    _SP.Logger.LogError(errMsg)
    self:TrackVersionUpdateAuth(1, 2, errMsg, true, {
      error_code = self.ErrorCodes.DuplicateSoResource,
      ui_stage = UIStage.ClientVerErr,
      url = self.VersionResponseInfo and self.VersionResponseInfo.url,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return false
  end
  self.SoUpdatePakPath = localPath
  UE.UPakMountExt.Get():SetSoUpdatePakPath(localPath)
  _SP.Logger.Log("VersionUpdate:Stage_ReceiveVersion SO update pak: " .. tostring(fileInfo.filename))
  return true
end

function s_VU_VU_VersionUpdate:Stage_ReceiveVersion()
  local requestUrl = self.VersionResponseInfo and self.VersionResponseInfo.url
  _SP.Logger.Log("VersionUpdate:Stage_ReceiveVersion")
  _SP.Logger.Log("VersionUpdate: start calculate update file infos")
  _SP.VersionUpdateManager.PaksInfo = {}
  _SP.VersionUpdateManager.ZipsInfo = {}
  _SP.VersionUpdateManager.MultiLanguage:ClearLanguagePaks()
  local skippedFileNames = {}
  local pakMountExt = UE.UPakMountExt.Get()
  pakMountExt:ResetSoUpdateState()
  pakMountExt:ClearDeferredMountPaks()
  self.BasePakUpdater:Reset()
  local validFileInfoCount = 0
  if self.versionInfo.fileinfo == nil then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:Stage_ReceiveVersion: fileinfo is nil, check version.", true, {
      url = requestUrl,
      error_code = self.ErrorCodes.FileInfoMissing,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return
  end
  if not self.versionInfo.addr or self.versionInfo.addr == "" then
    local errMsg = "VersionUpdate:Stage_ReceiveVersion addr is nil or empty"
    _SP.Logger.LogError(errMsg)
    self:TrackVersionUpdateAuth(1, 2, errMsg, true, {
      url = requestUrl,
      error_code = self.ErrorCodes.CdnAddressInvalid,
      ui_stage = UIStage.ResVerGetFailed,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionRequestFailed
    })
    self.Stage = Stage.ResVerGetFailed
    return
  end
  local baseInfoValid, baseInfoError = self.BasePakUpdater:ValidateFileInfoList(self.versionInfo.fileinfo)
  if not baseInfoValid then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:Stage_ReceiveVersion " .. baseInfoError, true, {
      url = requestUrl,
      error_code = self.ErrorCodes.BaseMetadataInvalid,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return
  end
  local bTripletsValid, tripletsErrMsg = ValidateIoStoreFileInfoTriplets(self.versionInfo.fileinfo)
  if not bTripletsValid then
    _SP.Logger.LogError(tripletsErrMsg)
    self:TrackVersionUpdateAuth(1, 2, tripletsErrMsg, true, {
      url = requestUrl,
      error_code = self.ErrorCodes.IoStoreInvalid,
      ui_stage = UIStage.IoStoreFileInfoErr
    })
    self.OnStageChanged_UI:Broadcast(UIStage.IoStoreFileInfoErr)
    self.Stage = Stage.Wait
    return
  end
  self.SoUpdatePakPath = nil
  local zipInfoList = self.versionInfo[ZipInfo.ListField]
  local zipDirByPakName, zipErrMsg = ZipInfo.ParseMembership(zipInfoList)
  if nil == zipDirByPakName then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:Stage_ReceiveVersion zip info error: " .. tostring(zipErrMsg), true, {
      url = requestUrl,
      error_code = self.ErrorCodes.ZipInfoInvalid,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return
  end
  for _, fileInfo in pairs(self.versionInfo.fileinfo) do
    local languageTag = fileInfo.language
    local isSoTag = "SO" == languageTag
    local isSoUpdatePak = self.IsAndroidSoHotUpdatePlatform and isSoTag
    if "StartUp" == languageTag then
      _SP.Logger.Log("VersionUpdate:Stage_ReceiveVersion skip StartUp languageTag file: " .. tostring(fileInfo.filename))
      skippedFileNames[fileInfo.filename] = true
    elseif isSoTag and not self.IsAndroidSoHotUpdatePlatform then
      skippedFileNames[fileInfo.filename] = true
      _SP.Logger.LogError("VersionUpdate:Stage_ReceiveVersion skip SO update pak on non-Android platform: " .. tostring(fileInfo.filename))
    else
      validFileInfoCount = validFileInfoCount + 1
      local isLanguagePak = nil ~= languageTag and _SP.VersionUpdateManager.MultiLanguage:TryParseLanguageTag(languageTag)
      local zipDir = zipDirByPakName[fileInfo.filename]
      if nil == zipDir then
        self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:Stage_ReceiveVersion pak not in any zip: " .. tostring(fileInfo.filename), true, {
          url = requestUrl,
          error_code = self.ErrorCodes.ResourceMembershipInvalid,
          ui_stage = UIStage.ClientVerErr,
          content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
        })
        self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
        self.Stage = Stage.Wait
        return
      end
      local downloadPath = zipDir .. "/" .. fileInfo.filename
      local localPath = self.PersistentDownloadPath .. "/" .. downloadPath
      localPath = Utils.NormalizeLocalPath(localPath)
      if _SP.VersionUpdateManager.PaksInfo[localPath] then
        self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:Stage_ReceiveVersion repeated file: " .. tostring(fileInfo.filename), true, {
          url = requestUrl,
          error_code = self.ErrorCodes.DuplicateResource,
          ui_stage = UIStage.ClientVerErr,
          content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
        })
        self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
        self.Stage = Stage.Wait
        return
      end
      local pakInfo = {}
      pakInfo.isValid = false
      pakInfo.isMounted = false
      pakInfo.downloadPath = downloadPath
      pakInfo.localPath = localPath
      pakInfo.filename = fileInfo.filename
      pakInfo.hash = fileInfo.hash
      pakInfo.fullMD5 = fileInfo.full_md5
      pakInfo.languageTag = languageTag
      pakInfo.tag = fileInfo.tag
      pakInfo.size = fileInfo.size
      pakInfo.id = fileInfo.id
      pakInfo.shouldDownload = Utils.ShouldDownloadPakInfo(pakInfo, _SP.VersionUpdateManager.MultiLanguage)
      _SP.VersionUpdateManager.PaksInfo[localPath] = pakInfo
      if isLanguagePak then
        _SP.VersionUpdateManager.MultiLanguage:AddToLanguagePaks(pakInfo)
      end
      if isSoUpdatePak then
        local isSoUpdatePakFile = fileInfo.filename and fileInfo.filename:sub(-4):lower() == ".pak"
        if isSoUpdatePakFile and not self:TryRegisterSoUpdatePak(localPath, fileInfo) then
          return
        end
      end
      self.BasePakUpdater:TryRegister(fileInfo, pakInfo)
    end
  end
  if 0 == validFileInfoCount and not _SP.VersionUpdateManager.AuditNoDownload then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:Stage_ReceiveVersion: fileinfo empty after filtering StartUp languageTag, check version.", true, {
      url = requestUrl,
      error_code = self.ErrorCodes.EmptyResourceList,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return
  end
  local zipsInfo
  zipsInfo, zipErrMsg = ZipInfo.Build(zipInfoList, _SP.VersionUpdateManager.PaksInfo, skippedFileNames, self.PersistentDownloadPath, _SP.VersionUpdateManager.MultiLanguage)
  if nil == zipsInfo then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:Stage_ReceiveVersion zip info error: " .. tostring(zipErrMsg), true, {
      url = requestUrl,
      error_code = self.ErrorCodes.ZipBuildInvalid,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return
  end
  _SP.VersionUpdateManager.ZipsInfo = zipsInfo
  if self.VersionResponseInfo then
    self.VersionResponseInfo.url = nil
  end
  _SP.VersionUpdateManager:PublishFormalMountPaks(self.versionInfo.ver)
  if self.Downloader:IsAwaitingVersion() then
    if self.Downloader:OnVersionRefetched(self.versionInfo) then
      self:CheckNetworkAndStartDownload()
    else
      _SP.Logger.LogError("VersionUpdate: failed to prepare download after version refetch")
    end
  else
    self.Stage = Stage.LocalCheckStart
  end
end

function s_VU_VU_VersionUpdate:DeleteCheckedPak(pakPath, reason)
  if self.IsPreDownload and not self.Downloader:CheckPreDownloadWrite(pakPath) then
    self:HandleResourceFailure(UIStage.IoStoreFileInfoErr, {
      error_code = self.Downloader.LastFailureCode,
      message = "formal resource requires repair before replacement"
    })
    return false
  end
  local pakMountExt = UE.UPakMountExt.Get()
  local versionExt = UE.UVersionUpdateExt.Get()
  pakMountExt:UnmountPak(pakPath)
  versionExt:DeleteFile(pakPath)
  if _SP.VersionUpdateManager.AuditNoDownload and versionExt:FileExists(pakPath) then
    _SP.Logger.LogError("VersionUpdate: failed to remove " .. reason .. ": " .. tostring(pakPath))
    self:TrackVersionUpdateAuth(1, 2, "failed to remove local resource: " .. tostring(reason), true, {
      error_code = -20002,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.DownloadFailure.Cleanup
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return false
  end
  return true
end

function s_VU_VU_VersionUpdate:Stage_LocalCheckStart()
  _SP.Logger.Log("s_VU_VU_VersionUpdate:Stage_LocalCheckStart")
  _SP.Logger.Log("s_VU_VU_VersionUpdate:Stage_LocalCheckStart PersistentDownloadPath: " .. self.PersistentDownloadPath)
  local versionExt = UE.UVersionUpdateExt.Get()
  local pakMountExt = UE.UPakMountExt.Get()
  local retainedPaks, retainedZips = _SP.VersionUpdateManager:GetRetainedResourceMaps()
  self.LocalCheckPaksInfo = self.IsPreDownload and self.PreDownload:GetLocalCheckPaksInfo() or retainedPaks
  local allLocalFiles = versionExt:FindFilesRecursive(self.PersistentDownloadPath, "*.*")
  local TEMP_SUFFIX = ".temp"
  local oldPakFiles = {}
  local keptTempCount = 0
  local extraCount = 0
  for i = 1, allLocalFiles:Length() do
    local filePath = Utils.NormalizeLocalPath(allLocalFiles[i])
    local zipPath
    if #filePath > #TEMP_SUFFIX and filePath:sub(-#TEMP_SUFFIX) == TEMP_SUFFIX then
      zipPath = filePath:sub(1, #filePath - #TEMP_SUFFIX)
    end
    if nil ~= zipPath and nil ~= retainedZips[zipPath] then
      keptTempCount = keptTempCount + 1
    elseif nil == retainedPaks[filePath] then
      _SP.Logger.LogWarn("[HotUpdate.DeleteFile] VersionUpdate:Stage_LocalCheckStart reason=extra file path=%s", tostring(filePath))
      if not self:DeleteCheckedPak(filePath, "extra") then
        return
      end
      extraCount = extraCount + 1
    elseif self.LocalCheckPaksInfo[filePath] then
      oldPakFiles[#oldPakFiles + 1] = filePath
    end
  end
  if extraCount > 0 then
    _SP.Logger.Log(string.format("s_VU_VU_VersionUpdate:Stage_LocalCheckStart deleted %d extra files", extraCount))
  end
  if keptTempCount > 0 then
    _SP.Logger.Log(string.format("s_VU_VU_VersionUpdate:Stage_LocalCheckStart kept %d resume temp files of ZipList", keptTempCount))
  end
  _SP.Logger.Log(string.format("s_VU_VU_VersionUpdate:Stage_LocalCheckStart found %d local paks", #oldPakFiles))
  self.OnStageChanged_UI:Broadcast(UIStage.LocalCheckStart)
  if 0 == #oldPakFiles then
    _SP.Logger.Log("s_VU_VU_VersionUpdate:Stage_LocalCheckStart no local files require verification, skip to complete")
    local emptyCacheStr = json.encode({
      schema_version = 1,
      entries = {}
    }, {indent = false})
    if not self.IsPreDownload then
      versionExt:SaveCache(versionExt:GetFastCheckCacheDir(), "fast_check_cache.json", emptyCacheStr)
    end
    self.md5List = nil
    self.xxh3List = nil
    self.files2CheckNum = 0
    self.Stage = Stage.LocalCheckComplete
    return
  end
  local cacheDir = versionExt:GetFastCheckCacheDir()
  local cacheStr = versionExt:LoadCacheFile(cacheDir, "fast_check_cache.json")
  local cacheContext = string.format("cacheDir=%s, persistentPath=%s, version=%s, targetVersion=%s, env=%s, region=%s, plat=%s", tostring(cacheDir), tostring(self.PersistentDownloadPath), tostring(self.Version), tostring(self.TargetVersion), tostring(self.Env), tostring(self.Region), tostring(self.Plat))
  local cacheEntries = {}
  local completedVersion
  if cacheStr and "" ~= cacheStr then
    local parsed = json.decode(cacheStr)
    if type(parsed) == "table" and 1 == parsed.schema_version and type(parsed.entries) == "table" then
      cacheEntries = parsed.entries
      completedVersion = parsed.completed_version
    else
      _SP.Logger.LogWarn("VersionUpdate:Stage_LocalCheckStart invalid cache, treating as empty. %s, cacheSize=%d", cacheContext, string.len(cacheStr))
    end
  end
  local md5List = UE.TArray("")
  local xxh3List = UE.TArray("")
  local versionSame = "string" == type(completedVersion) and "" ~= completedVersion and completedVersion == self.TargetVersion and not _SP.VersionUpdateManager.AuditNoDownload
  _SP.Logger.Log(string.format("VersionUpdate:Stage_LocalCheckStart versionSame=%s selfVersion=%s targetVersion=%s completedVersion=%s", tostring(versionSame), tostring(self.Version), tostring(self.TargetVersion), tostring(completedVersion)))
  if not versionSame then
    _SP.Logger.Log(string.format("s_VU_VU_VersionUpdate:Stage_LocalCheckStart cache version not reusable, all %d files -> md5", #oldPakFiles))
    for i = 1, #oldPakFiles do
      md5List:Add(oldPakFiles[i])
    end
  elseif not LOCAL_CHECK_USE_SAMPLED_HASH then
    local trustedCount, extraCount = 0, 0
    for i = 1, #oldPakFiles do
      local pakPath = oldPakFiles[i]
      local pakInfo = self.LocalCheckPaksInfo[pakPath]
      if nil == pakInfo then
        _SP.Logger.LogWarn("[HotUpdate.DeleteFile] VersionUpdate:Stage_LocalCheckStart reason=extra file path=%s", tostring(pakPath))
        if not self:DeleteCheckedPak(pakPath, "extra") then
          return
        end
        extraCount = extraCount + 1
        _SP.Logger.Log("s_VU_VU_VersionUpdate:Stage_LocalCheckStart deleted extra file: " .. pakPath)
      else
        _SP.VersionUpdateManager:SetPakValidity(pakInfo, true)
        trustedCount = trustedCount + 1
      end
    end
    _SP.Logger.Log(string.format("VersionUpdate:Stage_LocalCheckStart skip check (switch off + version same): trusted=%d extra-deleted=%d", trustedCount, extraCount))
    self.md5List = nil
    self.xxh3List = nil
    self.files2CheckNum = 0
    self.Stage = Stage.LocalCheckComplete
    return
  else
    for i = 1, #oldPakFiles do
      local pakPath = oldPakFiles[i]
      local cached = cacheEntries[pakPath]
      local curMtime = versionExt:GetFileModTime(pakPath)
      if type(cached) ~= "table" or nil == cached.mtime then
        md5List:Add(pakPath)
      elseif tonumber(cached.mtime) == curMtime and curMtime > 0 then
        xxh3List:Add(pakPath)
      else
        md5List:Add(pakPath)
      end
    end
    _SP.Logger.Log(string.format("VersionUpdate:Stage_LocalCheckStart version same, split done: md5=%d xxh3=%d. %s", md5List:Length(), xxh3List:Length(), cacheContext))
  end
  self.md5List = md5List
  self.xxh3List = xxh3List
  self.files2CheckNum = md5List:Length() + xxh3List:Length()
  if md5List:Length() > 0 then
    versionExt:AsyncCalculateMD5(md5List)
  end
  if xxh3List:Length() > 0 then
    versionExt:AsyncCalculateXxHash3(xxh3List)
  end
  self.Stage = Stage.LocalChecking
end

local function LocalCheckEntry(filesToCheck, calculatedHashes, paksInfo, mode)
  local result = {
    valid = {},
    invalid = {},
    extra = {}
  }
  if nil == filesToCheck or nil == calculatedHashes then
    return result
  end
  for i = 1, filesToCheck:Length() do
    local pakPath = filesToCheck[i]
    local pakHash = calculatedHashes[i]
    local pakInfo = paksInfo[pakPath]
    if nil == pakInfo then
      table.insert(result.extra, pakPath)
    else
      local expectedHash = "xxh3" == mode and pakInfo.hash or pakInfo.fullMD5
      if pakHash == expectedHash or type(pakHash) == "string" and type(expectedHash) == "string" and pakHash:lower() == expectedHash:lower() then
        table.insert(result.valid, {path = pakPath, pakInfo = pakInfo})
      else
        table.insert(result.invalid, pakPath)
        _SP.Logger.Log(string.format("VersionUpdate:LocalCheckEntry [%s] invalid: %s LocalHash=%s InfoHash=%s", tostring(mode), tostring(pakPath), tostring(pakHash or "<nil>"), tostring(expectedHash or "<nil>")))
      end
    end
  end
  return result
end

function s_VU_VU_VersionUpdate:Stage_LocalChecking()
  self.OnStageChanged_UI:Broadcast(UIStage.LocalChecking)
  local versionExt = UE.UVersionUpdateExt.Get()
  local pakMountExt = UE.UPakMountExt.Get()
  local md5List = self.md5List
  local xxh3List = self.xxh3List
  if md5List:Length() > 0 and not versionExt:IsAsyncCalculateMD5Complete() then
    return
  end
  if xxh3List:Length() > 0 and not versionExt:IsAsyncXxHash3Complete() then
    return
  end
  local md5Hashes = md5List:Length() > 0 and versionExt:GetCalculatedMD5s() or nil
  local xxh3Hashes = xxh3List:Length() > 0 and versionExt:GetCalculatedXxHash3s() or nil
  local paksInfo = self.LocalCheckPaksInfo
  local md5Res = LocalCheckEntry(md5List, md5Hashes, paksInfo, "md5")
  local xxh3Res = LocalCheckEntry(xxh3List, xxh3Hashes, paksInfo, "xxh3")
  local validCount, invalidCount, extraCount = 0, 0, 0
  for _, res in ipairs({md5Res, xxh3Res}) do
    for _, v in ipairs(res.valid) do
      _SP.VersionUpdateManager:SetPakValidity(v.pakInfo, true)
      validCount = validCount + 1
    end
    for _, pakPath in ipairs(res.invalid) do
      _SP.VersionUpdateManager:SetPakValidity(paksInfo[pakPath], false)
      _SP.Logger.LogWarn("[HotUpdate.DeleteFile] VersionUpdate:Stage_LocalChecking reason=invalid hash path=%s", tostring(pakPath))
      if not self:DeleteCheckedPak(pakPath, "invalid") then
        return
      end
      invalidCount = invalidCount + 1
      _SP.Logger.Log("VersionUpdate:Stage_LocalChecking deleted invalid file: " .. pakPath)
    end
    for _, pakPath in ipairs(res.extra) do
      _SP.Logger.LogWarn("[HotUpdate.DeleteFile] VersionUpdate:Stage_LocalChecking reason=extra file path=%s", tostring(pakPath))
      if not self:DeleteCheckedPak(pakPath, "extra") then
        return
      end
      extraCount = extraCount + 1
      _SP.Logger.Log("VersionUpdate:Stage_LocalChecking deleted extra file: " .. pakPath)
    end
  end
  _SP.Logger.Log(string.format("VersionUpdate:Stage_LocalChecking done md5=%d xxh3=%d valid=%d invalid=%d extra=%d", md5List:Length(), xxh3List:Length(), validCount, invalidCount, extraCount))
  self.Stage = Stage.LocalCheckComplete
end

function s_VU_VU_VersionUpdate:RebuildDownloadInfo()
  return self.Downloader:BuildPlan(self.versionInfo)
end

function s_VU_VU_VersionUpdate:CheckAndHandleInsufficientDiskSpace()
  local freeSpace = UE.UVersionUpdateExt.Get():GetFreeSpace(self.PersistentDownloadPath)
  local plannedTotalSize = self.Downloader:GetPlannedDiskSize()
  _SP.Logger.Log("VersionUpdate: Free space: " .. freeSpace .. ", needed space: " .. plannedTotalSize)
  if plannedTotalSize > 0 and freeSpace <= plannedTotalSize then
    self:TrackVersionUpdateAuth(1, 0, "VersionUpdate: Free space not enough: " .. freeSpace .. ", needed space: " .. plannedTotalSize, true, {
      error_code = self.ErrorCodes.DiskSpaceInsufficient,
      ui_stage = UIStage.CloseGame
    })
    local freeSpaceStr = ""
    local downloadSizeStr = tostring(plannedTotalSize)
    if freeSpace < 1048576000 then
      freeSpaceStr = tostring(math.floor(freeSpace / 1048576)) .. " MB"
    else
      freeSpaceStr = tostring(math.floor(freeSpace / 1073741824)) .. " GB"
    end
    if plannedTotalSize < 1048576000 then
      downloadSizeStr = tostring(math.floor(plannedTotalSize / 1048576)) .. " MB"
    else
      downloadSizeStr = tostring(math.floor(plannedTotalSize / 1073741824)) .. " GB"
    end
    local message = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010000087), downloadSizeStr, freeSpaceStr)
    if self.IsPreDownload then
      self.ErrorInfo.ui_stage = UIStage.PreDownloadNoSpace
      self.PreDownloadNoSpaceMessage = message
      self.OnStageChanged_UI:Broadcast(UIStage.PreDownloadNoSpace)
    else
      self.CloseGameMessage = message
      self.OnStageChanged_UI:Broadcast(UIStage.CloseGame)
    end
    self.Stage = Stage.Wait
    return true
  end
  return false
end

function s_VU_VU_VersionUpdate:Stage_LocalCheckComplete()
  _SP.Logger.Log("VersionUpdate:Stage_LocalCheckComplete")
  self.OnStageChanged_UI:Broadcast(UIStage.LocalCheckComplete)
  self.PreDownload:RefreshProgress()
  if not _SP.VersionUpdateManager.AuditNoDownload and not self:RebuildDownloadInfo() then
    self.Downloader:OnPlanFailed(true)
    return
  end
  if not self.IsPreDownload and _SP.LocalCacheManager:GetIsFirstLaunch() then
    self.Stage = Stage.FirstLaunchSetting
    return
  end
  self:_ContinueFromLocalCheckComplete()
end

function s_VU_VU_VersionUpdate:Stage_FirstLaunchSetting()
  _SP.Logger.Log("VersionUpdate:Stage_FirstLaunchSetting")
  self.ParentSubModule:OpenFirstLaunchSetting()
  local system = _SP.ModuleManager.CurrentModule.SubModules.GameSettingUI.SubSystems.GameSettingUI
  self.OnFirstLaunchSettingDoneID = system:RegisterFirstLoginSetDone(self, self.OnFirstLaunchSettingDone)
  self.OnStageChanged_UI:Broadcast(UIStage.FirstLaunchSetting)
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:OnFirstLaunchSettingDone()
  _SP.Logger.Log("VersionUpdate:OnFirstLaunchSettingDone")
  local system = _SP.ModuleManager.CurrentModule.SubModules.GameSettingUI.SubSystems.GameSettingUI
  system:UnRegisterFirstLoginSetDone(self.OnFirstLaunchSettingDoneID)
  self.OnFirstLaunchSettingDoneID = nil
  _SP.LocalCacheManager:MarkFirstLaunchDone()
  self.ParentSubModule:CloseFirstLaunchSetting()
  local ESettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
  local voiceSettingVal = _SP.GameSettingSystem:GetSettingValue(ESettingID.VoiceLanguage)
  local voiceType = _SP.MultiLanguageManager:GetVoiceType(voiceSettingVal)
  if voiceType then
    _SP.VersionUpdateManager.MultiLanguage.AudioLanguageType = voiceType
    _SP.VersionUpdateManager.MultiLanguage.ChapterLanguageType = voiceType
  end
  local textSettingVal = _SP.GameSettingSystem:GetSettingValue(ESettingID.TextLanguage)
  local graphicSettingVal = _SP.GameSettingSystem:GetSettingValue(ESettingID.ImageQuality)
  local battleSettingVal = _SP.GameSettingSystem:GetSettingValue(ESettingID.DifficultySelection)
  local languageText = tostring(_SP.MultiLanguageManager:GetLanguageType(textSettingVal) or "")
  local languageAudio = tostring(voiceType or "")
  local graphicsSetting = tostring(graphicSettingVal or "")
  local battleDiffculty = tostring(battleSettingVal or "")
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    language_text = languageText,
    language_audio = languageAudio,
    graphics_setting = graphicsSetting,
    battle_diffculty = battleDiffculty,
    setting_info = json.encode({
      language_text = languageText,
      language_audio = languageAudio,
      graphics_setting = graphicsSetting,
      battle_diffculty = battleDiffculty
    }, {indent = false})
  }, 109)
  for _, pakInfo in pairs(_SP.VersionUpdateManager.PaksInfo) do
    pakInfo.shouldDownload = Utils.ShouldDownloadPakInfo(pakInfo, _SP.VersionUpdateManager.MultiLanguage)
  end
  self.PreDownload:OnLanguageChanged()
  if not _SP.VersionUpdateManager.AuditNoDownload and not self:RebuildDownloadInfo() then
    self.Downloader:OnPlanFailed(true)
    return
  end
  self:_ContinueFromLocalCheckComplete()
end

function s_VU_VU_VersionUpdate:_ContinueFromLocalCheckComplete()
  if self.IsPreDownload then
    if self:CheckAndHandleInsufficientDiskSpace() then
      return
    end
    if self.Downloader:GetPlannedTotalSize() > 0 then
      self:CheckNetworkAndStartDownload()
    else
      self:FinishPreDownload()
    end
    return
  end
  if _SP.VersionUpdateManager.AuditNoDownload then
    if not _SP.VersionUpdateManager.IsFormal then
      self.OnStageChanged_UI:Broadcast(UIStage.AuditResRestoreUnavailable)
      self.Stage = Stage.Wait
      return
    end
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 0,
      message = "audit whitelist checked"
    }, 155)
    self.Stage = Stage.MountPak
    return
  end
  if self:CheckAndHandleInsufficientDiskSpace() then
    return
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({result = 0, message = ""}, 155)
  if self.Downloader:GetPlannedTotalSize() > 0 then
    self:TrackVersionUpdateAuth(0, 0, "")
    self:CheckNetworkAndStartDownload()
    self.ResourceRepairID = _SP.TrackSystem:UpdateActionID("ResourceRepair")
    local track_event = {}
    track_event.resource_repair_id = self.ResourceRepairID
    track_event.type = 0
    local config = _SP.TrackSystem.Config
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Resource_Repair, config.SubCategoryType.Resource_Repair_Start, track_event)
  else
    self:TrackVersionUpdateAuth(0, 1, "")
    if _SP.VersionUpdateManager.IsFormal then
      _SP.Logger.Log("Formal hotupdate: on need to update file, load all and jump to SwitchModule")
      self.Stage = Stage.MountPak
    else
      _SP.Logger.Log("UnFormal hotupdate: on need to update file, wait for OnClickedResRestoreComplete")
      self.OnStageChanged_UI:Broadcast(UIStage.NoNeedToResRestore)
      self.Stage = Stage.Wait
    end
  end
end

function s_VU_VU_VersionUpdate:CheckNetworkAndStartDownload()
  if self.Downloader:GetPlannedTotalSize() <= 0 then
    self.Downloader:Start()
    return
  end
  local networkType = UE.UVersionUpdateExt.Get():Dolphin_GetNetworkType()
  if "WIFI" == networkType or "ETHERNET" == networkType or self.CellularDownloadAccepted then
    self.Downloader:Start()
  else
    self.Stage = Stage.Wait
    self.OnStageChanged_UI:Broadcast(UIStage.ReceiveVersion)
  end
end

function s_VU_VU_VersionUpdate:Stage_Wait()
end

function s_VU_VU_VersionUpdate:Stage_Downloading()
  self.Downloader:Tick()
  if self.IsPreDownload and self.Stage == Stage.Downloading then
    self.PreDownload:RefreshProgress(true)
  end
  if self.Stage == Stage.Downloading then
    self.OnStageChanged_UI:Broadcast(UIStage.Downloading)
  end
end

function s_VU_VU_VersionUpdate:Stage_DownloadComplete()
  if self.IsPreDownload then
    self:FinishPreDownload()
    return
  end
  _SP.Logger.Log("VersionUpdate:Stage_DownloadComplete")
  self.OnStageChanged_UI:Broadcast(UIStage.DownloadComplete)
  local track_event = {}
  track_event.resource_repair_id = self.ResourceRepairID
  track_event.type = 0
  track_event.result = 0
  track_event.package_size = self.Downloader:GetReportedTotalSize()
  track_event.dl_speed = self.Downloader:GetSpeed()
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Resource_Repair, config.SubCategoryType.Resource_Repair_End, track_event)
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 0,
    message = "res download complete",
    package_size = Utils.BytesToMB(self.Downloader:GetReportedTotalSize()),
    dl_speed = Utils.BytesToKB(self.Downloader:GetSpeed())
  }, 150)
  self.Stage = Stage.MountPak
end

function s_VU_VU_VersionUpdate:Stage_MountPak()
  _SP.Logger.Log("VersionUpdate:Stage_MountPak")
  local pakMountExt = UE.UPakMountExt.Get()
  self.MountPakStartTimeSec = UE.USPFunctionLibrary.GetPlatformTime()
  local mountedList = pakMountExt:TryMountStagePaks()
  local mountPakTotal = pakMountExt:GetMountPakTotalCount()
  for i = 1, mountedList:Length() do
    local pakPath = Utils.NormalizeLocalPath(mountedList[i])
    local pakInfo = _SP.VersionUpdateManager.PaksInfo[pakPath]
    if pakInfo then
      _SP.VersionUpdateManager:SetPakValidity(pakInfo, true)
      pakInfo.isMounted = true
    end
  end
  if 0 == mountPakTotal then
    self:OnMountPakAllDone()
    return
  end
  self.OnStageChanged_UI:Broadcast(UIStage.MountPak)
  self.Stage = Stage.MountPaking
end

function s_VU_VU_VersionUpdate:Stage_MountPaking()
  local pakMountExt = UE.UPakMountExt.Get()
  if not pakMountExt:TickMountPaks() then
    self.OnStageChanged_UI:Broadcast(UIStage.MountPaking)
    return
  end
  self.OnStageChanged_UI:Broadcast(UIStage.MountPaking)
  self:OnMountPakAllDone()
end

function s_VU_VU_VersionUpdate:OnMountPakAllDone()
  local versionExt = UE.UVersionUpdateExt.Get()
  local pakMountExt = UE.UPakMountExt.Get()
  if self.MountPakStartTimeSec then
    local elapsedMs = (UE.USPFunctionLibrary.GetPlatformTime() - self.MountPakStartTimeSec) * 1000
  end
  Utils.ReloadConfig_Package()
  if not self.bPSOCacheVersionRecorded then
    self.bPSOCacheVersionRecorded = true
    UE.UVersionUpdateExt.Get():RecordPSOCacheVersion()
  end
  self:SaveFastCheckCache()
  if _SP.VersionUpdateManager.Debug then
    self.Version = _SP.VersionUpdateManager.Debug_Version
  else
    self.Version = Utils.GetVersion()
  end
  _SP.Logger.Log("VersionUpdate:Stage_MountPak: RealClientVersion After MountPak: " .. self.Version)
  _SP.VersionUpdateManager.Version = self.Version
  versionExt:SetHeSDKHotfixVersion(self.Version)
  local mountPakFailed = pakMountExt:GetMountPakFailedCount()
  local mountPakTotal = pakMountExt:GetMountPakTotalCount()
  local mountFailed = mountPakFailed > 0
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = mountFailed and 1 or 0,
    message = mountFailed and string.format("mount failed: %d/%d paks", mountPakFailed, mountPakTotal) or "mount pak success"
  }, 160)
  self.MountPakStartTimeSec = nil
  if _SP.VersionUpdateManager.AuditNoDownload then
    self.Stage = Stage.RestartGate
  else
    self.Stage = Stage.SoHotUpdateStart
  end
  _SP.Logger.Log("VersionUpdate:Stage_MountPak Done")
end

function s_VU_VU_VersionUpdate:SaveFastCheckCache()
  local ext = UE.UVersionUpdateExt.Get()
  local manager = _SP.VersionUpdateManager
  local entries = {}
  local entryCount = 0
  local requiredReady = true
  local retainedPaks = manager:GetRetainedResourceMaps()
  for path, pakInfo in pairs(retainedPaks) do
    local mtime
    if pakInfo.isValid then
      mtime = ext:GetFileModTime(pakInfo.localPath)
      if mtime and mtime > 0 then
        entries[pakInfo.localPath] = {mtime = mtime}
        entryCount = entryCount + 1
      end
    end
    if manager.PaksInfo[path] and pakInfo.shouldDownload and (not mtime or mtime <= 0) then
      requiredReady = false
    end
  end
  local cache = {schema_version = 1, entries = entries}
  if requiredReady and type(self.TargetVersion) == "string" and self.TargetVersion ~= "" then
    cache.completed_version = self.TargetVersion
  end
  local cacheStr = json.encode(cache, {indent = false})
  ext:SaveCache(ext:GetFastCheckCacheDir(), "fast_check_cache.json", cacheStr)
  _SP.Logger.Log(string.format("VersionUpdate:SaveFastCheckCache entries=%d completedVersion=%s requiredReady=%s", entryCount, tostring(cache.completed_version), tostring(requiredReady)))
end

function s_VU_VU_VersionUpdate:TryUnmountSoUpdatePak()
  if not self.SoUpdatePakPath then
    return true
  end
  local soUpdatePakPath = self.SoUpdatePakPath
  if not UE.UPakMountExt.Get():UnmountPak(soUpdatePakPath) then
    _SP.Logger.LogError("VersionUpdate:TryUnmountSoUpdatePak failed: " .. tostring(soUpdatePakPath))
    self:TrackSoHotUpdateResult(false, "unmount SO update pak failed", self.ErrorCodes.SoUnmountFailed)
    self.OnStageChanged_UI:Broadcast(UIStage.SoHotUpdateFailed)
    self.Stage = Stage.Wait
    return false
  end
  local pakInfo = _SP.VersionUpdateManager.PaksInfo[soUpdatePakPath]
  if pakInfo then
    pakInfo.isMounted = false
  end
  self.SoUpdatePakPath = nil
  _SP.Logger.Log("VersionUpdate:TryUnmountSoUpdatePak success: " .. tostring(soUpdatePakPath))
  return true
end

function s_VU_VU_VersionUpdate:TrackSoHotUpdateResult(success, message, errorCode)
  if not self.IsAndroidSoHotUpdatePlatform or not self.SoUpdatePakPath then
    return
  end
  if not success and errorCode then
    self:TrackVersionUpdateAuth(1, 2, message or "SO hot update failed", true, {
      error_code = errorCode,
      ui_stage = UIStage.SoHotUpdateFailed
    })
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = success and 0 or 1,
    message = message or "",
    error_code = not success and errorCode and tostring(errorCode) or nil
  }, 157)
end

function s_VU_VU_VersionUpdate:Stage_SoHotUpdateStart()
  _SP.Logger.Log("VersionUpdate:Stage_SoHotUpdateStart")
  self.IsSoStagingWaiting = false
  self.SoStagingStartTimeSec = nil
  if self.IsAndroidSoHotUpdatePlatform then
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = self.SoUpdatePakPath and 1 or 0
    }, 156)
  end
  local pakMountExt = UE.UPakMountExt.Get()
  if self.IsAndroidSoHotUpdatePlatform and not self.SoUpdatePakPath and pakMountExt:TrySoRollbackCleanup() then
    self:RequestRestart(RestartReason.SoRollback)
  end
  if self.IsAndroidSoHotUpdatePlatform and self.SoUpdatePakPath then
    if pakMountExt:TryMountSoUpdatePak() then
      local soPakInfo = _SP.VersionUpdateManager.PaksInfo[self.SoUpdatePakPath]
      if soPakInfo then
        _SP.VersionUpdateManager:SetPakValidity(soPakInfo, true)
        soPakInfo.isMounted = true
      end
      self:SaveFastCheckCache()
      if not pakMountExt:TryStartSoStagingAsync() then
        _SP.Logger.LogError("VersionUpdate: failed to start async SO staging")
        self:TrackSoHotUpdateResult(false, "start async SO staging failed", self.ErrorCodes.SoStartFailed)
        self.OnStageChanged_UI:Broadcast(UIStage.SoHotUpdateFailed)
        self.Stage = Stage.Wait
        return
      end
      self.SoStagingStartTimeSec = UE.USPFunctionLibrary.GetPlatformTime()
    else
      _SP.Logger.LogError("VersionUpdate: failed to mount SO update pak: " .. tostring(self.SoUpdatePakPath))
      self:TrackSoHotUpdateResult(false, "mount SO update pak failed", self.ErrorCodes.SoMountFailed)
      self.OnStageChanged_UI:Broadcast(UIStage.SoHotUpdateFailed)
      self.Stage = Stage.Wait
      return
    end
  end
  self.Stage = Stage.SoHotUpdate
end

function s_VU_VU_VersionUpdate:Stage_SoHotUpdate()
  local pakMountExt = UE.UPakMountExt.Get()
  if self.IsAndroidSoHotUpdatePlatform and pakMountExt:IsSoStagingInProgress() then
    local elapsedSec = self.SoStagingStartTimeSec and UE.USPFunctionLibrary.GetPlatformTime() - self.SoStagingStartTimeSec or 0
    if elapsedSec >= SoStagingTimeOut then
      _SP.Logger.LogError(string.format("VersionUpdate: SO staging timeout after %.1fs", elapsedSec))
      self:TrackSoHotUpdateResult(false, string.format("SO staging timeout after %.1fs", elapsedSec), self.ErrorCodes.SoTimeout)
      self.SoStagingStartTimeSec = nil
      self.OnStageChanged_UI:Broadcast(UIStage.SoHotUpdateFailed)
      self.Stage = Stage.Wait
      return
    end
    if not self.IsSoStagingWaiting then
      self.IsSoStagingWaiting = true
      _SP.Logger.Log("VersionUpdate:Stage_SoHotUpdate waiting for async staging")
    end
    return
  end
  self.IsSoStagingWaiting = false
  self.SoStagingStartTimeSec = nil
  self.Stage = Stage.SoHotUpdateComplete
end

function s_VU_VU_VersionUpdate:Stage_SoHotUpdateComplete()
  _SP.Logger.Log("VersionUpdate:Stage_SoHotUpdateComplete")
  if self.IsAndroidSoHotUpdatePlatform then
    local pakMountExt = UE.UPakMountExt.Get()
    local soStageResult = pakMountExt:GetSoStageResult()
    _SP.Logger.Log("VersionUpdate:Stage_SoHotUpdateComplete result=" .. tostring(soStageResult))
    if soStageResult == UE.EUnrealSoStageResult.Staged then
      self:TrackSoHotUpdateResult(true, "staged")
      self:RequestRestart(RestartReason.SoStaged)
    elseif soStageResult == UE.EUnrealSoStageResult.AlreadyStaged then
      self:TrackSoHotUpdateResult(true, "already staged")
      if not self:TryUnmountSoUpdatePak() then
        return
      end
      _SP.Logger.Log("VersionUpdate: SO update succeeded, continue into the game")
    elseif soStageResult == UE.EUnrealSoStageResult.Failed then
      _SP.Logger.LogError("VersionUpdate:Stage_SoHotUpdateComplete staging failed")
      self:TrackSoHotUpdateResult(false, "staging failed", self.ErrorCodes.SoStageFailed)
      self.OnStageChanged_UI:Broadcast(UIStage.SoHotUpdateFailed)
      self.Stage = Stage.Wait
      return
    elseif self.SoUpdatePakPath then
      _SP.Logger.LogError("VersionUpdate:Stage_SoHotUpdateComplete unexpected result=" .. tostring(soStageResult) .. " for SO update pak: " .. tostring(self.SoUpdatePakPath))
      self:TrackSoHotUpdateResult(false, "unexpected stage result " .. tostring(soStageResult), self.ErrorCodes.SoResultInvalid)
      self.OnStageChanged_UI:Broadcast(UIStage.SoHotUpdateFailed)
      self.Stage = Stage.Wait
      return
    end
  end
  if self.BasePakUpdater:HasWork() then
    _SP.Logger.Log("VersionUpdate:Stage_SoHotUpdateComplete Goto Stage_BasePakStageStart")
    self.Stage = Stage.BasePakStageStart
  else
    _SP.Logger.Log("VersionUpdate:Stage_SoHotUpdateComplete Goto Stage_RestartGate")
    self.Stage = Stage.RestartGate
  end
end

function s_VU_VU_VersionUpdate:Stage_BasePakStageStart()
  _SP.TrackSystem:ActiveAppLifecycleTrack({result = 1}, 158)
  self.Stage = self.BasePakUpdater:Prepare()
  local failureReason = self.BasePakUpdater:GetLastFailureReason()
  if failureReason then
    self:TrackBasePakStageResult(false, failureReason)
  end
end

function s_VU_VU_VersionUpdate:TrackBasePakStageResult(succeeded, message)
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = succeeded and 0 or 1,
    message = message,
    failure_stage = not succeeded and (message:match("^([^:]+)") or "staging-failed") or "",
    error_code = not succeeded and tostring(self.ErrorCodes.BaseStageFailed) or nil
  }, 159)
end

function s_VU_VU_VersionUpdate:Stage_BasePakStaging()
  local nextStage, restartReason = self.BasePakUpdater:Stage(tostring(self.TargetVersion))
  local message = restartReason and "staged, restart required" or self.BasePakUpdater:GetLastFailureReason()
  self:TrackBasePakStageResult(nil ~= restartReason, message)
  if restartReason then
    self:RequestRestart(restartReason)
  end
  self.Stage = nextStage
end

function s_VU_VU_VersionUpdate:Stage_RestartGate()
  if #self.RestartRequestOrder > 0 then
    local pending = {}
    for _, reason in ipairs(self.RestartRequestOrder) do
      table.insert(pending, tostring(reason))
    end
    _SP.Logger.Log("VersionUpdate:RestartGate pending=" .. table.concat(pending, ","))
    self.OnStageChanged_UI:Broadcast(UIStage.NeedRestart)
    self.Stage = Stage.Wait
    return
  end
  if _SP.VersionUpdateManager.IsFormal then
    self.Stage = Stage.PSOCompileStart
  else
    self.OnStageChanged_UI:Broadcast(UIStage.ResRestoreComplete)
    self.Stage = Stage.Wait
  end
end

function s_VU_VU_VersionUpdate:Stage_PSOCompileStart()
  _SP.Logger.Log("VersionUpdate:Stage_PSOCompileStart")
  self.PSOResultReason = nil
  _SP.Logger.Log("s_VU_VU_VersionUpdate:Stage_PSOCompileStart open library first")
  UE.UPSOCompileExt.Get():OpenLibrary()
  local tryRes = UE.UPSOCompileExt.Get():CompilePSO()
  _SP.Logger.Log("s_VU_VU_VersionUpdate:Stage_PSOCompileStart call succeeded, res: " .. tostring(tryRes))
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    is_PSO = tryRes and "0" or "1"
  }, 161)
  self.PSOTimeoutSeconds = UE.UPSOCompileExt.Get():GetPSOCompileTimeoutSeconds()
  self.PSOCompileStartTime = os.time()
  self.PSOCompileTickCount = 0
  _SP.Logger.Log("s_VU_VU_VersionUpdate:Stage_PSOCompileStart PSOCompileStartTime: " .. tostring(self.PSOCompileStartTime))
  self.CurPSOStats = UE.UPSOCompileExt.Get():GetPSOCompileStats()
  self.OnStageChanged_UI:Broadcast(UIStage.PSOCompileStart)
  self.Stage = Stage.PSOCompiling
end

function s_VU_VU_VersionUpdate:Stage_PSOCompiling()
  self.CurPSOStats = UE.UPSOCompileExt.Get():GetPSOCompileStats()
  self.OnStageChanged_UI:Broadcast(UIStage.PSOCompiling)
  self.PSOCompileTickCount = self.PSOCompileTickCount + 1
  if self.PSOCompileTickCount > 5 and self.CurPSOStats ~= nil then
    local totalSize = self.CurPSOStats.TotalCompletedTasks + self.CurPSOStats.TotalActiveTasks + self.CurPSOStats.TotalWaitingTasks
    if totalSize <= self.CurPSOStats.TotalCompletedTasks then
      self.PSOResultReason = "completed"
      self.Stage = Stage.PSOCompileComplete
    end
  end
  if self.bSkipPSOCompile then
    self.bSkipPSOCompile = false
    self.PSOResultReason = "skipped"
    self.Stage = Stage.PSOCompileComplete
  end
  local nowTime = os.time()
  local timePassed = nowTime - self.PSOCompileStartTime
  if timePassed >= self.PSOTimeoutSeconds then
    _SP.Logger.LogError("s_VU_VU_VersionUpdate:Stage_PSOCompiling PSOCompiling time exceeded " .. tostring(self.PSOTimeoutSeconds) .. " , skipping")
    self.PSOResultReason = "timeout"
    self.Stage = Stage.PSOCompileComplete
  end
end

function s_VU_VU_VersionUpdate:Stage_PSOCompileComplete()
  _SP.Logger.Log("VersionUpdate:Stage_PSOCompileComplete")
  local pso_result = "0"
  local pso_message = ""
  if self.PSOResultReason == "skipped" then
    pso_result = "1"
    pso_message = "skipped"
  elseif self.PSOResultReason == "timeout" then
    pso_result = "1"
    pso_message = "timeout"
  elseif self.PSOResultReason == "completed" then
    pso_result = "0"
    pso_message = ""
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({result = pso_result, message = pso_message}, 162)
  self.CurPSOStats = UE.UPSOCompileExt.Get():GetPSOCompileStats()
  UE.UPSOCompileExt.Get():SavePSOCompileSuccessMarker()
  self.OnStageChanged_UI:Broadcast(UIStage.PSOCompileComplete)
  self.Stage = Stage.SwitchModule
end

function s_VU_VU_VersionUpdate:Stage_SwitchModule()
  if self.IsPreDownload then
    _SP.VersionUpdateManager.Resource:StartPlayUpdate2LoginVid()
    self.OnStageChanged_UI:Broadcast(UIStage.SwitchModule)
    self.Stage = Stage.SwitchTransition
    return
  end
  if self.GlobalSystemLoadOver then
    _SP.Logger.Log("VersionUpdate:Stage_SwitchModule: GlobalSystemLoadOver")
    _SP.VersionUpdateManager.OnVersionUpdateFinished:Broadcast()
    _SP.InitConfig:InitializeCppConfig()
    _SP.VersionUpdateManager.RegionLatencyProbe:StartHttpProbe()
    _SP.VersionUpdateManager.Resource:StartPlayUpdate2LoginVid()
    self.OnStageChanged_UI:Broadcast(UIStage.SwitchModule)
    self.Stage = Stage.SwitchTransition
  end
end

function s_VU_VU_VersionUpdate:RequestStartupPermission()
  if _SP.CPPUtil.IsEarlyAccess() then
    return
  end
  local HESDKExt = _SP.HESDKExt
  if nil == HESDKExt then
    return
  end
  HESDKExt:RequestPermission(HESDKExt.PermissionType.IDFA, function(Granted, States)
    if not Granted then
      _SP.Logger.LogWarn(string.format("VersionUpdate: IDFA permission not granted. States=%s", tostring(States)))
    end
  end)
end

function s_VU_VU_VersionUpdate:Stage_SwitchTransition()
  self.OnStageChanged_UI:Broadcast(UIStage.SwitchTransition)
end

function s_VU_VU_VersionUpdate:OnSwitchTransitionDone()
  if _SP.IsEditor then
    _SP.Logger.Log("VersionUpdate:OnSwitchTransitionDone")
  end
  if self.IsPreDownload then
    _SP.VersionUpdateManager.UpdateMode = "Formal"
  end
  _SP.ModuleManager:SwitchMainModule(_SP.CommonDefine.ModuleType.LoginV1)
end

function s_VU_VU_VersionUpdate:Stage_CloseGame()
  _SP.Logger.Log("VersionUpdate:Stage_CloseGame")
  self.Stage = Stage.Wait
  _SP.SPUtil.ExitGame()
end

function s_VU_VU_VersionUpdate:Stage_NoticeUpdateApp()
  _SP.Logger.Log("VersionUpdate:Stage_NoticeUpdateApp")
  self.OnStageChanged_UI:Broadcast(UIStage.NoticeUpdateApp)
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:Stage_BasePackageDownloadFailed()
  _SP.Logger.Log("VersionUpdate:Stage_BasePackageDownloadFailed")
  self.OnStageChanged_UI:Broadcast(UIStage.BasePackageDownloadFailed)
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:NoticeBasePackageDownloadFailed(reason, errorCode)
  self:TrackVersionUpdateAuth(1, 1, "base package download link failed: " .. tostring(reason), true, {
    error_code = errorCode or self.ErrorCodes.BaseDownloadUrlFailed,
    ui_stage = UIStage.BasePackageDownloadFailed
  })
  self.Stage = Stage.BasePackageDownloadFailed
end

function s_VU_VU_VersionUpdate:Stage_Authenticate()
  _SP.Logger.Log("VersionUpdate:Stage_Authenticate")
  if _SP.GEnv.AuthRequired then
    _SP.Logger.Log("VersionUpdate: Login with Authentic")
    self:PopUpLogin()
    self.OnOnAuthenticDoneID = _SP.VersionUpdateManager.Authentic:RegisterAuthenticDoneDelegate(self, self.OnAuthenticDone)
    self.Stage = Stage.Wait
  else
    _SP.Logger.Log("VersionUpdate: Login without Authentic")
    self:OnAuthenticDone()
  end
end

function s_VU_VU_VersionUpdate:Stage_CheckDisclaimerAgreed()
  _SP.Logger.Log("VersionUpdate:Stage_CheckDisclaimerAgreed")
  if self:CheckShouldPopupAnnouncement() then
    self.Stage = Stage.Wait
  else
    _SP.TrackSystem:SkipProcessPrivacy()
    self:RequestStartupPermission()
    self.Stage = Stage.CheckNetworkStatusStart
  end
end

function s_VU_VU_VersionUpdate:Stage_ResVerGetFailed()
  _SP.Logger.Log("VersionUpdate:Stage_ResVerGetFailed")
  self.OnStageChanged_UI:Broadcast(UIStage.ResVerGetFailed)
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:Stage_ClientUrlGetFailed()
  _SP.Logger.Log("VersionUpdate:Stage_ClientUrlGetFailed")
  self.OnStageChanged_UI:Broadcast(UIStage.ClientUrlGetFailed)
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:Stage_WaitExitConfirm()
  self.OnStageChanged_UI:Broadcast(UIStage.WaitExitConfirm)
  self.Stage = Stage.Wait
end

function s_VU_VU_VersionUpdate:Stage_CheckNetworkStatusStart()
  local networkType = UE.UVersionUpdateExt.Get():Dolphin_GetNetworkType()
  _SP.Logger.Log("VersionUpdate:Stage_CheckNetworkStatusStart net type: " .. networkType)
  if "NO" == networkType then
    self:TrackVersionUpdateAuth(1, 2, "network unavailable", true, {
      error_code = self.ErrorCodes.NetworkUnavailable,
      ui_stage = UIStage.CheckNetworkStatusFailed
    })
    self.OnStageChanged_UI:Broadcast(UIStage.CheckNetworkStatusFailed)
    self.Stage = Stage.Wait
  else
    _SP.Logger.Log("VersionUpdate: network check succeeded")
    if _SP.VersionUpdateManager.ClientUrlMap then
      self.Stage = Stage.Authenticate
    else
      self.Stage = Stage.SendClientUrl
    end
  end
end

function s_VU_VU_VersionUpdate:OnClickedBackToAuth()
  self.RequestUUID = nil
  self.RequestUrl = nil
  self.PreDownload:Reset()
  self.ErrorInfo = nil
  self.VersionResponseInfo = nil
  self.OnVersionInfoUpdateLock = false
  self.Stage = Stage.Authenticate
end

function s_VU_VU_VersionUpdate:CheckShouldPopupAnnouncement()
  local DisclaimerAgreeString = _SP.LocalCacheManager:GetLCCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "DisclaimerAgree")
  if "true" ~= DisclaimerAgreeString then
    self.ParentSubModule:OpenAgreementPopup("Disclaimer")
    return true
  end
  return false
end

function s_VU_VU_VersionUpdate:ContinueLogin()
  self:RequestStartupPermission()
  self.Stage = Stage.CheckNetworkStatusStart
end

function s_VU_VU_VersionUpdate:PopUpLogin()
  _SP.VersionUpdateManager.Authentic:HeLogin()
end

function s_VU_VU_VersionUpdate:RegisterCallback(OnStageChanged_UI)
  self.OnStageChanged_UI:Bind(OnStageChanged_UI)
end

function s_VU_VU_VersionUpdate:OnclickedResVerGetRetry()
  _SP.Logger.Log("VersionUpdate: user clicked Resource Version Get Retry")
  self.SendVersionRetryCount = 0
  self.RequestUUID = nil
  self.RequestUrl = nil
  self.PreDownload:Reset()
  self.OnVersionInfoUpdateLock = false
  if self.ClientUrlFailed then
    self.ClientUrlBootstrap:Reset()
    self.ClientUrlFailed = false
    self.ClientUrlAreaInvalid = false
    self.Stage = Stage.SendClientUrl
  else
    self.Stage = Stage.SendVersion
  end
end

function s_VU_VU_VersionUpdate:OnClickedResVerGetQuit()
  _SP.Logger.Log("VersionUpdate: user clicked Resource Version Get Quit")
  self.Stage = Stage.CloseGame
end

function s_VU_VU_VersionUpdate:OnClickedResRestore()
  _SP.Logger.Log("VersionUpdate: user clicked Resource Restore")
  _SP.VersionUpdateManager.IsFormal = false
  self.Stage = Stage.SendVersion
end

function s_VU_VU_VersionUpdate:OnClickedDownloadFailedContinue()
  _SP.Logger.Log("VersionUpdate: user clicked DownloadFailedContinue")
  self.Downloader:OnUserContinue()
end

function s_VU_VU_VersionUpdate:OnClickedDownloadFailedQuit()
  _SP.Logger.Log("VersionUpdate: user clicked DownloadFailedQuit")
  self.Downloader:OnUserQuit()
end

function s_VU_VU_VersionUpdate:OnAuthenticDone()
  _SP.Logger.Log("VersionUpdate:OnAuthenticDone: Authentic Done.")
  if _SP.VersionUpdateManager.IsHotUpdate then
    self.Stage = Stage.SendVersion
  elseif Utils.GetNeedManuallyBuildPSO() then
    self.Stage = Stage.PSOCompileStart
  else
    _SP.TrackSystem:ActiveAppLifecycleTrack({is_PSO = "1"}, 161)
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = "0",
      message = "not required"
    }, 162)
    self.Stage = Stage.SwitchModule
  end
  if self.OnOnAuthenticDoneID then
    _SP.VersionUpdateManager.Authentic:UnRegisterAuthenticDoneDelegate(self.OnOnAuthenticDoneID)
    self.OnOnAuthenticDoneID = nil
  end
end

function s_VU_VU_VersionUpdate:OnClickedAcceptDownload()
  self.CellularDownloadAccepted = true
  _SP.Logger.Log("s_VU_VU_VersionUpdate:OnClickedAcceptDownload: user clicked accept download, start download")
  self.Downloader:Start()
end

function s_VU_VU_VersionUpdate:OnClickedRefuse()
  self.Stage = Stage.CloseGame
end

function s_VU_VU_VersionUpdate:OnClickedDownloadConfirm()
  _SP.Logger.Log("VersionUpdate:OnClickedDownloadConfirm: user clicked download finish")
  self.Stage = Stage.MountPak
end

function s_VU_VU_VersionUpdate:OnClickedResNoNeed2Restore()
  _SP.Logger.Log("VersionUpdate:OnClickedResNoNeed2Restore: user clicked confirm")
  _SP.VersionUpdateManager.IsFormal = true
  self.Stage = Stage.MountPak
end

function s_VU_VU_VersionUpdate:OnClickedAuditResRestoreUnavailable()
  _SP.Logger.Log("VersionUpdate: audit resource restore unavailable, return to login")
  _SP.VersionUpdateManager.IsFormal = true
  self:_ContinueFromLocalCheckComplete()
end

function s_VU_VU_VersionUpdate:OnClickNetworkCheckRetry()
  _SP.Logger.Log("VersionUpdate:OnClickNetworkCheckRetry: user clicked network check retry")
  self.Stage = Stage.CheckNetworkStatusStart
end

function s_VU_VU_VersionUpdate:OnExitClicked()
  if self.Stage ~= Stage.WaitExitConfirm then
    self.LastStage = self.Stage
  end
  self.Stage = Stage.WaitExitConfirm
end

function s_VU_VU_VersionUpdate:OnExitCanceled()
  if self.Stage ~= Stage.Wait and self.Stage ~= Stage.WaitExitConfirm then
    _SP.Logger.Log("s_VU_VU_VersionUpdate:OnExitCanceled: Current Stage is not Wait, ignore restoring LastStage.")
    return
  end
  if _SP.VersionUpdateManager.IsHotUpdate then
    self.Stage = self.LastStage or Stage.SendVersion
  else
    self.Stage = self.LastStage or Stage.Wait
  end
  _SP.Logger.Log("s_VU_VU_VersionUpdate:OnExitCanceled LastStage: " .. tostring(self.LastStage) .. ", Current Stage: " .. tostring(self.Stage))
  local resUIStage = UIStage.None
  for k, v in pairs(Stage) do
    if v == self.Stage then
      resUIStage = UIStage[k]
      break
    end
  end
  self.OnStageChanged_UI:Broadcast(resUIStage)
end

function s_VU_VU_VersionUpdate:GetDownLoadTotalSize()
  return self.Downloader:GetTotalSize()
end

function s_VU_VU_VersionUpdate:GetDownLoadProcess()
  return self.Downloader:GetProgress()
end

function s_VU_VU_VersionUpdate:GetDownLoadFileSize()
  return self.Downloader:GetCurSize()
end

function s_VU_VU_VersionUpdate:GetFakeRecoveryDownloadProcess()
  return self.Downloader:GetFakeRecoveryProgress()
end

function s_VU_VU_VersionUpdate:GetFakeRecoveryDownloadedSize()
  return self.Downloader:GetFakeRecoveryCurSize()
end

function s_VU_VU_VersionUpdate:IsFakeRecoveryProgressActive()
  return self.Downloader:IsFakeRecoveryActive()
end

function s_VU_VU_VersionUpdate:IsDownloadTailProcessing()
  return self.Downloader:IsTailProcessing()
end

function s_VU_VU_VersionUpdate:GetDownloadTailProgress()
  return self.Downloader:GetTailProgress()
end

function s_VU_VU_VersionUpdate:WasDownloadTailProcessingAtCompletion()
  return self.Downloader:WasTailProcessingAtCompletion()
end

function s_VU_VU_VersionUpdate:GetDownloadFailureKind()
  return self.Downloader:GetFailureKind()
end

function s_VU_VU_VersionUpdate:GetDownloadSpeed()
  return self.Downloader:GetSpeed()
end

function s_VU_VU_VersionUpdate:GetTargetVersion()
  return self.TargetVersion
end

function s_VU_VU_VersionUpdate:GetPSOCurStats()
  return self.CurPSOStats
end

function s_VU_VU_VersionUpdate:GetCurCheckedMD5FilesNum()
  local ext = UE.UVersionUpdateExt.Get()
  local cur = 0
  if self.md5List and self.md5List:Length() > 0 then
    cur = cur + ext:GetCheckMD5FileNum()
  end
  if self.xxh3List and self.xxh3List:Length() > 0 then
    cur = cur + ext:GetCheckedXxHash3Num()
  end
  return cur
end

function s_VU_VU_VersionUpdate:GetMD5File2CheckTotalNum()
  return self.files2CheckNum
end

function s_VU_VU_VersionUpdate:GetMountPakCurCount()
  return UE.UPakMountExt.Get():GetMountPakCurCount()
end

function s_VU_VU_VersionUpdate:GetMountPakTotalCount()
  return UE.UPakMountExt.Get():GetMountPakTotalCount()
end

function s_VU_VU_VersionUpdate:OnGetVersionResponsed(UUID)
  local handled, data, reason, errorKind, errorInfo = self.ClientUrlBootstrap:HandleResponse(UUID)
  if handled then
    if data then
      self:OnClientUrlReceived(data, errorInfo)
    else
      self:OnClientUrlFailed(reason, errorKind, errorInfo)
    end
    return
  end
  local preHandled, outcome, preReason, preErrorInfo = self.PreDownload:HandleResponse(UUID)
  if preHandled then
    if "Ready" == outcome then
      self:ContinueAfterVersionQuery()
    elseif "Requery" == outcome then
      self.OnVersionInfoUpdateLock = false
      self.Stage = Stage.SendVersion
    elseif "Failed" == outcome then
      self:FailPreDownloadInfo(preReason, preErrorInfo)
    end
    return
  end
  if UUID ~= self.RequestUUID then
    return
  end
  local requestUrl = self.RequestUrl
  self.RequestUUID = nil
  self.RequestUrl = nil
  local state = UE.UHttpExt.Get():GetState(UUID)
  if state == UE.EHttpState.Succeeded then
    local content = UE.UHttpExt.Get():GetResponseContent(UUID)
    local versionInfo = json.decode(content, 1, json.null)
    _SP.Logger.Log("VersionUpdate:OnGetVersionResponsed: Responsed UUID:" .. UUID .. ", Version:" .. Utils.BuildRedactedVersionInfoLog(versionInfo))
    local msg = "Success"
    local trackData = Utils.GetVersionResponseTrackData(versionInfo)
    trackData.result, trackData.message = 0, msg
    trackData.request_id, trackData.request_kind = tostring(UUID), "formal"
    if nil ~= trackData.raw_error_code then
      trackData.raw_error_code = tostring(trackData.raw_error_code)
    end
    _SP.TrackSystem:ActiveAppLifecycleTrack(trackData, 105)
    self.PendingVersionResponseUrl = requestUrl
    self:OnVersionInfoUpdate(versionInfo)
  else
    self:RetryGetResVer(requestUrl)
    if state ~= UE.EHttpState.Failed then
      _SP.Logger.LogError("VersionUpdate: Invalid EHttpState.")
      local msg = "Invalid EHttpState."
      _SP.TrackSystem:ActiveAppLifecycleTrack({
        result = 1,
        message = msg,
        url = requestUrl
      }, 105)
    end
  end
end

function s_VU_VU_VersionUpdate:RetryGetResVer(requestUrl)
  self.SendVersionRetryCount = self.SendVersionRetryCount + 1
  if self.SendVersionRetryCount < SendVersionMaxRetry then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate: version response received: Failed, retry count: " .. self.SendVersionRetryCount .. ", retrying...", true, {
      error_code = self.ErrorCodes.VersionRequestFailed,
      ui_stage = UIStage.ResVerGetFailed,
      url = requestUrl
    })
    self.Stage = Stage.SendVersion
    return
  end
  self:TrackVersionUpdateAuth(1, 2, "VersionUpdate: version response received: Failed. RetryCount Reach Max.", true, {
    error_code = self.ErrorCodes.VersionRequestFailed,
    ui_stage = UIStage.ResVerGetFailed,
    url = requestUrl
  })
  self.OnStageChanged_UI:Broadcast(UIStage.ResVerGetFailed)
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 1,
    message = "Version server access failed.",
    url = requestUrl
  }, 105)
  self.Stage = Stage.ResVerGetFailed
end

function s_VU_VU_VersionUpdate:OnDownLoadEvent(State)
  self.Downloader:OnDownloadEvent(State)
end

function s_VU_VU_VersionUpdate:OnVersionInfoUpdate(data)
  local requestUrl = self.PendingVersionResponseUrl
  self.PendingVersionResponseUrl = nil
  if self.OnVersionInfoUpdateLock then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:OnVersionInfoUpdate OnVersionInfoUpdateLock is true, double init is not allow", true)
    return
  end
  self.OnVersionInfoUpdateLock = true
  self.ErrorInfo = nil
  self.VersionResponseInfo = Utils.GetVersionResponseTrackData(data)
  self.VersionResponseInfo.url = requestUrl
  _SP.VersionUpdateManager.MultiLanguage:InitLanguageType()
  if type(data) ~= "table" then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:OnVersionInfoUpdate Version Info is invalid", true, {
      url = requestUrl,
      error_code = self.ErrorCodes.VersionResponseInvalid,
      ui_stage = UIStage.VerUpdCommonFail,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionRequestFailed
    })
    self.OnStageChanged_UI:Broadcast(UIStage.VerUpdCommonFail)
    self.Stage = Stage.Wait
    return
  end
  if "table" == type(data.Data) and data.Data ~= json.null and Utils.IsCdnWhitelistBlocked(data) then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate: CDN whitelist blocked", true, {
      url = requestUrl,
      error_code = "NotInCdnWhitelist",
      raw_error_code = data.ErrorCode,
      ui_stage = UIStage.AccountForbidden,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.CdnWhitelist
    })
    self.OnStageChanged_UI:Broadcast(UIStage.AccountForbidden)
    self.Stage = Stage.Wait
    return
  elseif "NotInCdnWhitelist" == data.ErrorCode and data.ReqResult == "OK" and "table" == type(data.Data) and 1 == #data.Data and "table" == type(data.Data[1]) and type(data.Data[1].ver) == "string" then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate: inconsistent CDN whitelist response", true, {
      url = requestUrl,
      error_code = self.ErrorCodes.VersionDataInvalid,
      raw_error_code = data.ErrorCode
    })
  end
  if data.ReqResult == "Failed" then
    if data.ErrorCode == "Hotupdate forbidden for this account" then
      self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:OnVersionInfoUpdate: Hotupdate forbidden for this account", true, {
        url = requestUrl,
        error_code = data.ErrorCode,
        raw_error_code = data.ErrorCode,
        ui_stage = UIStage.AccountForbidden
      })
      self.OnStageChanged_UI:Broadcast(UIStage.AccountForbidden)
      return
    elseif data.ErrorCode == "DeviceIDNotMatch" then
      self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:OnVersionInfoUpdate: DeviceIDNotMatch", true, {
        url = requestUrl,
        error_code = data.ErrorCode,
        raw_error_code = data.ErrorCode,
        ui_stage = UIStage.DeviceIdError
      })
      self.OnStageChanged_UI:Broadcast(UIStage.DeviceIdError)
      self.Stage = Stage.Wait
      return
    else
      local rawCode = self.VersionResponseInfo.raw_error_code
      self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:OnVersionInfoUpdate: unknown service failure", true, {
        url = requestUrl,
        error_code = "NotInCdnWhitelist" ~= rawCode and rawCode or self.ErrorCodes.VersionServiceFailed,
        raw_error_code = rawCode,
        ui_stage = UIStage.VerUpdCommonFail,
        content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionRequestFailed
      })
      self.OnStageChanged_UI:Broadcast(UIStage.VerUpdCommonFail)
      self.Stage = Stage.Wait
      return
    end
  end
  if data.ReqResult ~= "OK" or "table" ~= type(data.Data) or 1 ~= #data.Data or "table" ~= type(data.Data[1]) or type(data.Data[1].ver) ~= "string" then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate:OnVersionInfoUpdate: invalid version list", true, {
      url = requestUrl,
      error_code = self.ErrorCodes.VersionDataInvalid,
      raw_error_code = self.VersionResponseInfo.raw_error_code,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return
  end
  local versionData = data.Data[1]
  local manager = _SP.VersionUpdateManager
  if manager.IsAuditVersion and versionData.audit == false then
    self.ClientUrlBootstrap:Reset()
    self.RequeryClientUrlForPromotion = true
    self.OnVersionInfoUpdateLock = false
    self.Stage = Stage.SendClientUrl
    return
  end
  local forceNoDownload = true == manager.IsAuditVersion and _SP.GEnv.Platform == "IOS" and not _SP.CPPUtil.IsEarlyAccess()
  if manager.IsAuditVersion and not forceNoDownload and type(versionData.hot_update) ~= "boolean" then
    self:TrackVersionUpdateAuth(1, 2, "VersionUpdate: missing audit hot_update flag", true, {
      url = requestUrl,
      error_code = self.ErrorCodes.AuditFlagInvalid,
      ui_stage = UIStage.ClientVerErr,
      content_id = self.ParentSubModule.SubModuleConfig.LocIDs.VersionInfoInvalid
    })
    self.OnStageChanged_UI:Broadcast(UIStage.ClientVerErr)
    self.Stage = Stage.Wait
    return
  end
  manager.AuditNoDownload = true == manager.IsAuditVersion and (forceNoDownload or false == versionData.hot_update)
  if manager.AuditNoDownload then
    self.Downloader:CancelForAuditNoDownload()
  end
  self.TargetVersion = data.Data[1].ver
  if Utils.IsNewApp(self.Version, self.TargetVersion) then
    _SP.Logger.Log("VersionUpdate: version is too low, need to update App")
    self.VersionResponseInfo.url = nil
    self:TrackVersionUpdateAuth(0, 1, "", true)
    self.NeedUpdateBasePackage = true
    self.Stage = Stage.Wait
    _SP.Logger.Log("[BasePackageLinkProbe] version callback: needApp=true, wait for link results")
    self:TryEnterNoticeUpdateApp()
    return
  end
  self.versionInfo = versionData
  if true == versionData.hasPreDownload and not manager.IsAuditVersion then
    self.Stage = Stage.QueryPreDownloadInfo
  else
    manager:ClearPreDownload()
    self:ContinueAfterVersionQuery()
  end
end

function s_VU_VU_VersionUpdate:TrackVersionUpdateAuth(Result, IsHotUpdate, Message, IsError, errorInfo)
  local response = self.VersionResponseInfo or {}
  local trackData = {
    result = tostring(Result),
    is_hot_update = IsHotUpdate,
    message = Message,
    server_ext = response.server_ext,
    req_result = response.req_result
  }
  if errorInfo then
    trackData.error_code = tostring(errorInfo.error_code)
    trackData.raw_error_code = errorInfo.raw_error_code ~= nil and tostring(errorInfo.raw_error_code) or nil
    trackData.url = errorInfo.url
    self.ErrorInfo = errorInfo
  end
  if IsError then
    self.ErrorMessage = Message
    _SP.Logger.LogError(Message)
  else
    _SP.Logger.Log(Message)
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack(trackData, 107)
end

function s_VU_VU_VersionUpdate:OnPSOCompileTimeOut(iPSOHash, strPSODetail)
  _SP.Logger.Log("s_VU_VU_VersionUpdate:OnPSOCompileTimeOut hash: " .. tostring(iPSOHash) .. " detail: " .. tostring(strPSODetail))
end

return s_VU_VU_VersionUpdate
