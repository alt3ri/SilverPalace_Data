local lt_HotUpdateDownloader = {}
local json = require("Util/Json/dkjson")
local UIStage = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUIStage")
local Utils = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUtils")
local ZipInfo = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateZipInfo")
local DState = {
  Idle = 0,
  Running = 1,
  AwaitUserAck = 2,
  AwaitVersion = 3,
  Succeeded = 4,
  Aborted = 5,
  Blocked = 6
}
local bSerial = false
local bWifi = false
local ThreadCount = 3
local MinIntervalMillis = 3000
local PakVerifyFailedCode = -20001
local FileCleanupFailedCode = -20002
local SharedFormalResourceCode = -20004
local MaxSilentVerifyRetry = 1
local bHoldMaxDownloadProgress = false
local bEnableFakeRecoveryProgress = true
local FakeRecoveryDurationSeconds = 0.5
local HoldDownloadDisplaySpeedCap = 10000
local DefaultPostProcessBytesPerSecond = 83886080
local MinMeasuredVerifyBytes = 67108864
local DefaultVerifyBytesPerSecond = 104857600
local MinTailEstimateSeconds = 2
local MaxTailEstimateSeconds = 180
local TailProgressCap = 0.95
local TailCurveRate = 2.75

function lt_HotUpdateDownloader:OnConstruct(PersistentDownloadPath)
  self.ResourceContext = nil
  self.PersistentDownloadPath = PersistentDownloadPath
  self.State = DState.Idle
  self.VerifiedFullMD5ByPath = nil
  self.UpdateFileInfo = nil
  self.PlannedZips = {}
  self.DownloadCurSize = 0
  self.DisplayedDownloadCurSize = 0
  self.DownloadTotalSize = 0
  self.DownloadSpeed = 0
  self.TrackedSucceededPaths = {}
  self.SilentVerifyRetryCount = 0
  self.MeasuredVerifyBytes = 0
  self.MeasuredVerifySeconds = 0
  self.PostProcessBytesPerSecond = 0
  self.FakeRecoveryCurSize = 0
  self.FakeRecoveryProcess = 0
  self.FakeRecoveryStartTime = nil
  self.bFakeRecoveryPendingFirstFrame = false
  self.bFakeRecoveryActive = false
  self:ResetVerificationState()
end

function lt_HotUpdateDownloader:SetResourceContext(context)
  if self.State == DState.Running then
    _SP.Logger.LogError("HotUpdateDownloader: cannot replace a running resource context")
    return false
  end
  self.ResourceContext = context
  return true
end

function lt_HotUpdateDownloader:GetResourceContext()
  return self.ResourceContext or _SP.VersionUpdateManager
end

function lt_HotUpdateDownloader:Bind(owner, callbacks)
  self.ErrorCodes = owner.ErrorCodes
  self.owner = owner
  self.onSucceeded = callbacks.onSucceeded
  self.onStarted = callbacks.onStarted
  self.onFailed = callbacks.onFailed
  self.onNeedVersionRefetch = callbacks.onNeedVersionRefetch
  self.onAborted = callbacks.onAborted
  self.onPlanReady = callbacks.onPlanReady
end

function lt_HotUpdateDownloader:Unbind()
  self.owner = nil
  self.onSucceeded = nil
  self.onStarted = nil
  self.onFailed = nil
  self.onNeedVersionRefetch = nil
  self.onAborted = nil
  self.onPlanReady = nil
end

function lt_HotUpdateDownloader:UnmountAndDelete(localPath)
  if nil == localPath or "" == localPath then
    return false
  end
  if not self:CheckPreDownloadWrite(localPath) then
    return false
  end
  local pakMountExt = UE.UPakMountExt.Get()
  local versionExt = UE.UVersionUpdateExt.Get()
  pakMountExt:UnmountPak(localPath)
  _SP.Logger.LogWarn("[HotUpdate.DeleteFile] HotUpdateDownloader:UnmountAndDelete path=%s", tostring(localPath))
  versionExt:DeleteFile(localPath)
  if versionExt:GetFileSize(localPath) >= 0 then
    _SP.Logger.LogError("HotUpdateDownloader: failed to delete local file: " .. tostring(localPath))
    return false
  end
  return true
end

function lt_HotUpdateDownloader:CheckPreDownloadWrite(localPath)
  local manager = _SP.VersionUpdateManager
  if self.ResourceContext and (manager.PaksInfo[localPath] or manager.ZipsInfo[localPath:gsub("%.temp$", "")]) then
    self.SharedResourceBlocked = true
    self.LastFailureCode = SharedFormalResourceCode
    _SP.Logger.LogError("PreDownload: formal resource requires repair before replacement: " .. localPath)
    return false
  end
  return true
end

function lt_HotUpdateDownloader:CheckZipWrite(zipInfo)
  if not self.ResourceContext then
    return true
  end
  local manager = _SP.VersionUpdateManager
  for _, pak in ipairs(zipInfo.paks) do
    if manager.PaksInfo[pak.localPath] and UE.UVersionUpdateExt.Get():GetFileSize(pak.localPath) < 0 then
      manager:SetPakValidity(pak, false)
    end
  end
  if not self:CheckPreDownloadWrite(zipInfo.localPath) then
    return false
  end
  for _, pak in ipairs(zipInfo.paks) do
    if not self:CheckPreDownloadWrite(pak.localPath) then
      return false
    end
  end
  return true
end

function lt_HotUpdateDownloader:DeleteZipFiles(zipInfo, reason)
  if not self:CheckZipWrite(zipInfo) then
    return false
  end
  local versionExt = UE.UVersionUpdateExt.Get()
  local allDeleted = true
  local bLogged = false
  
  local function DeleteIfExists(localPath)
    if versionExt:GetFileSize(localPath) < 0 then
      return true
    end
    if not bLogged then
      bLogged = true
      _SP.Logger.LogWarn("[HotUpdate.DeleteFile] HotUpdateDownloader:DeleteZipFiles reason=%s zip=%s", tostring(reason), tostring(zipInfo.localPath))
    end
    return self:UnmountAndDelete(localPath)
  end
  
  if not DeleteIfExists(zipInfo.localPath) then
    allDeleted = false
  end
  for _, pakInfo in ipairs(zipInfo.paks) do
    local deleted = DeleteIfExists(pakInfo.localPath)
    _SP.VersionUpdateManager:SetPakValidity(pakInfo, false)
    if deleted then
      pakInfo.isMounted = false
    else
      allDeleted = false
    end
  end
  if not allDeleted then
    self.CleanupFailureMessage = "failed to remove resources of zip: " .. tostring(zipInfo.zipName)
  end
  return allDeleted
end

function lt_HotUpdateDownloader:ResetTailProcessing()
  self.bTailProcessing = false
  self.bTailProcessingAtCompletion = false
  self.TailStartTime = nil
end

function lt_HotUpdateDownloader:ResetVerificationState()
  self.SharedResourceBlocked = false
  self:ResetTailProcessing()
  self.VerifiedBytes = 0
  self.VerifyQueue = {}
  self.VerifyBatch = nil
  self.VerifyFailedZips = {}
  self.PendingResult = nil
  self.CleanupFailureMessage = nil
  self.LastFailureCode = nil
end

function lt_HotUpdateDownloader:UpdateTailProcessing()
  if self.State ~= DState.Running or 0 == self:GetVerifyTotalCount() or self.DownloadTotalSize <= 0 then
    self:ResetTailProcessing()
    return
  end
  local bWasProcessing = self.bTailProcessing
  self.bTailProcessing = self.DownloadCurSize >= self.DownloadTotalSize
  if self.bTailProcessing and not bWasProcessing then
    self:FinishFakeRecoveryProgress(false)
    self:BeginTailEstimate()
  end
end

local function NormalizeCdnBaseUrl(addr)
  if type(addr) ~= "string" or addr:find("[%s%c\\|?#]") then
    return nil
  end
  if not addr:lower():match("^https?://%w") then
    return nil
  end
  return (addr:gsub("/*$", "/"))
end

local function BuildCdnBaseUrls(versionInfo, baseAddr)
  local addrs = versionInfo.addrs
  if nil == addrs then
    return nil
  end
  local bases, seen = {baseAddr}, {
    [baseAddr] = true
  }
  local problem
  if type(addrs) ~= "table" then
    problem = "addrs: expected an array"
  elseif nil == next(addrs) then
    return nil
  else
    for i = 1, #addrs do
      local base = NormalizeCdnBaseUrl(addrs[i])
      if not base then
        if not problem then
          problem = string.format("addrs[%d]: invalid URL", i)
        end
      elseif not seen[base] then
        seen[base] = true
        bases[#bases + 1] = base
      end
    end
  end
  if problem or 1 == #bases then
    _SP.Logger.LogError("HotUpdateDownloader: ver=%s CDN config: %s", tostring(versionInfo.ver), problem or "addrs: no valid backup")
  end
  return bases
end

function lt_HotUpdateDownloader:BuildPlan(versionInfo)
  self.UpdateFileInfo = nil
  self.PlannedZips = {}
  self.TrackedSucceededPaths = {}
  self:ResetVerificationState()
  local baseAddr = NormalizeCdnBaseUrl(type(versionInfo) == "table" and versionInfo.addr)
  if not baseAddr then
    _SP.Logger.LogError("HotUpdateDownloader: BuildPlan called with invalid primary CDN addr")
    self.LastFailureCode = self.ErrorCodes.CdnAddressInvalid
    return false
  end
  if nil ~= self.VersionInfo and self.VersionInfo.ver ~= versionInfo.ver then
    self.DisplayedDownloadCurSize = 0
  end
  self.VersionInfo = versionInfo
  if self.ResourceContext then
    for _, zip in pairs(self:GetResourceContext().ZipsInfo) do
      if ZipInfo.NeedsDownload(zip) and not self:CheckZipWrite(zip) then
        return false
      end
    end
  end
  self.UpdateFileInfo = {
    TotalSize = 0,
    PakCount = 0,
    PakSize = 0,
    AllDownloadInfo = {
      DownloadInfo = {},
      CdnBaseUrls = BuildCdnBaseUrls(versionInfo, baseAddr),
      bSerial = bSerial,
      bWifi = bWifi,
      ThreadCount = ThreadCount,
      MinIntervalMillis = MinIntervalMillis,
      bEnableUrlVerify = false
    }
  }
  for _, zipInfo in pairs(self:GetResourceContext().ZipsInfo) do
    if ZipInfo.NeedsDownload(zipInfo) then
      if not self:DeleteZipFiles(zipInfo, "queued zip") then
        self.UpdateFileInfo = nil
        self.PlannedZips = {}
        return false
      end
      local singleFileInfo = {
        Url = baseAddr .. zipInfo.remotePath,
        Path = zipInfo.downloadPath,
        Tag = zipInfo.zipName,
        FullMD5 = zipInfo.fullMD5,
        Size = zipInfo.size,
        bUnzip = true
      }
      table.insert(self.UpdateFileInfo.AllDownloadInfo.DownloadInfo, singleFileInfo)
      table.insert(self.PlannedZips, zipInfo)
      self.UpdateFileInfo.TotalSize = self.UpdateFileInfo.TotalSize + zipInfo.size
      self.UpdateFileInfo.PakCount = self.UpdateFileInfo.PakCount + #zipInfo.paks
      self.UpdateFileInfo.PakSize = self.UpdateFileInfo.PakSize + ZipInfo.GetPaksSize(zipInfo)
    end
  end
  self.DownloadTotalSize = self.UpdateFileInfo.TotalSize
  _SP.Logger.Log(string.format("HotUpdateDownloader: BuildPlan finished, zips=%d totalSize=%s pakCount=%d pakSize=%s", #self.UpdateFileInfo.AllDownloadInfo.DownloadInfo, tostring(self.UpdateFileInfo.TotalSize), self.UpdateFileInfo.PakCount, tostring(self.UpdateFileInfo.PakSize)))
  return true
end

function lt_HotUpdateDownloader:UpdateDisplayedCurSize(curSize)
  if bHoldMaxDownloadProgress then
    self.DisplayedDownloadCurSize = math.max(self.DisplayedDownloadCurSize, curSize)
  else
    self.DisplayedDownloadCurSize = curSize
  end
end

function lt_HotUpdateDownloader:PrepareFakeRecoveryProgress()
  if not bHoldMaxDownloadProgress or not bEnableFakeRecoveryProgress then
    self:FinishFakeRecoveryProgress(false)
    return
  end
  self.FakeRecoveryCurSize = 0
  self.FakeRecoveryProcess = 0
  self.FakeRecoveryStartTime = nil
  self.bFakeRecoveryPendingFirstFrame = true
  self.bFakeRecoveryActive = true
end

function lt_HotUpdateDownloader:FinishFakeRecoveryProgress(bDownloadComplete)
  if bDownloadComplete then
    self.FakeRecoveryCurSize = self:GetCurSize()
    self.FakeRecoveryProcess = 100
  end
  self.FakeRecoveryStartTime = nil
  self.bFakeRecoveryPendingFirstFrame = false
  self.bFakeRecoveryActive = false
end

function lt_HotUpdateDownloader:UpdateFakeRecoveryProgress(curTimestamp)
  if not self.bFakeRecoveryActive then
    self.FakeRecoveryCurSize = self:GetCurSize()
    self.FakeRecoveryProcess = self:GetProgress()
    return
  end
  if self.bFakeRecoveryPendingFirstFrame then
    self.bFakeRecoveryPendingFirstFrame = false
    self.FakeRecoveryStartTime = curTimestamp
    return
  end
  local elapsed = math.max(0, curTimestamp - self.FakeRecoveryStartTime)
  local alpha = math.min(1, elapsed / FakeRecoveryDurationSeconds)
  local factor = 1 - (1 - alpha) ^ 3
  self.FakeRecoveryCurSize = math.max(self.FakeRecoveryCurSize, self.DisplayedDownloadCurSize * factor)
  local fakeRecoveryProcess = self.DownloadTotalSize > 0 and self.FakeRecoveryCurSize / self.DownloadTotalSize * 100 or 0
  self.FakeRecoveryProcess = math.min(100, fakeRecoveryProcess)
  if alpha >= 1 then
    self.FakeRecoveryCurSize = self:GetCurSize()
    self.FakeRecoveryProcess = self:GetProgress()
    self:FinishFakeRecoveryProgress(false)
  end
end

function lt_HotUpdateDownloader:CancelForAuditNoDownload()
  self:OnConstruct(self.PersistentDownloadPath)
  self.State = DState.Blocked
end

function lt_HotUpdateDownloader:Start(bSilentRetry)
  if self.State == DState.Running then
    return false
  end
  if self.UpdateFileInfo == nil then
    _SP.Logger.LogError("HotUpdateDownloader: Start called without a download plan")
    return false
  end
  self:ResetVerificationState()
  if 0 == #self.UpdateFileInfo.AllDownloadInfo.DownloadInfo then
    self:FinishFakeRecoveryProgress(false)
    self.State = DState.Succeeded
    if self.onSucceeded then
      self.onSucceeded(self.owner)
    end
    return true
  end
  local downloadInfoJson = json.encode(self.UpdateFileInfo.AllDownloadInfo)
  self.State = DState.Running
  if not bSilentRetry and self.onStarted then
    self.onStarted(self.owner)
  end
  UE.UVersionUpdateExt.Get():Dolphin_StartDownload(downloadInfoJson, self.UpdateFileInfo.TotalSize)
  if not bSilentRetry then
    _SP.TrackSystem:ActiveAppLifecycleTrack({}, 115)
    _SP.TrackSystem:ActiveAppLifecycleTrack({}, 140)
  end
  return true
end

function lt_HotUpdateDownloader:Tick()
  if self.State ~= DState.Running then
    return
  end
  local versionExt = UE.UVersionUpdateExt.Get()
  self.DownloadCurSize = versionExt:Dolphin_GetCurSize()
  self.DownloadTotalSize = versionExt:Dolphin_GetTotalSize()
  self.DownloadSpeed = versionExt:Dolphin_GetSpeed()
  local postProcessRate = versionExt:Dolphin_GetPostProcessBytesPerSecond()
  if postProcessRate > 0 then
    self.PostProcessBytesPerSecond = postProcessRate
  end
  self:UpdateDisplayedCurSize(self.DownloadCurSize)
  local curTimestamp = UE.USPFunctionLibrary.GetPlatformTime()
  self:UpdateFakeRecoveryProgress(curTimestamp)
  self:UpdateTailProcessing()
  self:CollectNewSucceededZips()
  self:TickVerify()
  self:TryFinishPendingResult()
end

function lt_HotUpdateDownloader:TrackZipDownloaded(zipInfo, result, message, errorCode, rawErrorCode)
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    zip_name = zipInfo and zipInfo.zipName or "",
    zip_md5 = zipInfo and zipInfo.fullMD5 or "",
    zip_version = zipInfo and zipInfo.version or "",
    result = result,
    message = message,
    package_size = Utils.BytesToMB(zipInfo and zipInfo.size or 0),
    dl_speed = Utils.BytesToKB(self.DownloadSpeed),
    error_code = 0 ~= result and nil ~= errorCode and tostring(errorCode) or nil,
    raw_error_code = 0 ~= result and nil ~= rawErrorCode and tostring(rawErrorCode) or nil
  }, 145)
end

function lt_HotUpdateDownloader:CollectNewSucceededZips()
  local zipsInfo = self:GetResourceContext().ZipsInfo
  local succeededPaths = UE.UVersionUpdateExt.Get():Dolphin_GetSucceededLocalPaths()
  for i = 1, succeededPaths:Length() do
    local localPath = Utils.NormalizeLocalPath(succeededPaths[i])
    if not self.TrackedSucceededPaths[localPath] then
      self.TrackedSucceededPaths[localPath] = true
      local zipInfo = zipsInfo[localPath]
      self:TrackZipDownloaded(zipInfo, 0, "")
      if zipInfo then
        for _, pakInfo in ipairs(zipInfo.paks) do
          table.insert(self.VerifyQueue, pakInfo)
        end
      else
        _SP.Logger.LogError("HotUpdateDownloader: succeeded zip not in ZipsInfo: " .. tostring(localPath))
      end
    end
  end
end

function lt_HotUpdateDownloader:TickVerify()
  local versionExt = UE.UVersionUpdateExt.Get()
  if self.VerifyBatch ~= nil then
    if not versionExt:IsAsyncCalculateMD5Complete() then
      return
    end
    self:ApplyVerifyBatch(self.VerifyBatch, versionExt:GetCalculatedMD5s())
    self.VerifyBatch = nil
  end
  if 0 == #self.VerifyQueue then
    return
  end
  local batch = {
    pakInfos = self.VerifyQueue,
    bytes = 0,
    startTime = UE.USPFunctionLibrary.GetPlatformTime()
  }
  self.VerifyQueue = {}
  local files = UE.TArray("")
  for _, pakInfo in ipairs(batch.pakInfos) do
    files:Add(pakInfo.localPath)
    batch.bytes = batch.bytes + (tonumber(pakInfo.size) or 0)
  end
  self.VerifyBatch = batch
  versionExt:AsyncCalculateMD5(files)
end

function lt_HotUpdateDownloader:ApplyVerifyBatch(batch, hashes)
  local zipsInfo = self:GetResourceContext().ZipsInfo
  local failedZips = {}
  for i, pakInfo in ipairs(batch.pakInfos) do
    local hash = i <= hashes:Length() and hashes[i] or nil
    local expected = pakInfo.fullMD5
    if nil ~= hash and "" ~= hash and nil ~= expected and "" ~= expected and string.lower(hash) == string.lower(expected) then
      _SP.VersionUpdateManager:SetPakValidity(pakInfo, true)
    else
      _SP.VersionUpdateManager:SetPakValidity(pakInfo, false)
      failedZips[pakInfo.zipLocalPath] = true
      _SP.Logger.LogError(string.format("HotUpdateDownloader: pak verify failed: %s LocalHash=%s InfoHash=%s", tostring(pakInfo.localPath), tostring(hash or "<nil>"), tostring(expected or "<nil>")))
    end
  end
  self.VerifiedBytes = self.VerifiedBytes + batch.bytes
  local elapsed = UE.USPFunctionLibrary.GetPlatformTime() - (batch.startTime or 0)
  if nil ~= batch.startTime and elapsed > 0 then
    self.MeasuredVerifyBytes = self.MeasuredVerifyBytes + batch.bytes
    self.MeasuredVerifySeconds = self.MeasuredVerifySeconds + elapsed
  end
  for zipLocalPath in pairs(failedZips) do
    local zipInfo = zipsInfo[zipLocalPath]
    if zipInfo then
      self.VerifyFailedZips[zipLocalPath] = zipInfo
      local deleted = self:DeleteZipFiles(zipInfo, "pak verify failed")
      self:TrackZipDownloaded(zipInfo, 1, "pak verify failed", deleted and PakVerifyFailedCode or FileCleanupFailedCode, PakVerifyFailedCode)
    end
  end
end

function lt_HotUpdateDownloader:IsVerifyIdle()
  return self.VerifyBatch == nil and 0 == #self.VerifyQueue
end

function lt_HotUpdateDownloader:TryFinishPendingResult()
  local result = self.PendingResult
  if nil == result or not self:IsVerifyIdle() then
    return
  end
  self.PendingResult = nil
  if result.bComplete then
    self:FinishComplete()
  else
    self:FinishFailed(result.errorCode, result.errorMsg)
  end
end

function lt_HotUpdateDownloader:FinishComplete()
  for _, zipInfo in ipairs(self.PlannedZips) do
    if self.VerifyFailedZips[zipInfo.localPath] == nil and ZipInfo.NeedsDownload(zipInfo) then
      _SP.Logger.LogError("HotUpdateDownloader: zip completed without valid paks: " .. tostring(zipInfo.localPath))
      self.VerifyFailedZips[zipInfo.localPath] = zipInfo
      self:DeleteZipFiles(zipInfo, "unverified after complete")
    end
  end
  if self.CleanupFailureMessage then
    self:FinishFailed(FileCleanupFailedCode, self.CleanupFailureMessage)
    return
  end
  if nil ~= next(self.VerifyFailedZips) then
    if self.SilentVerifyRetryCount < MaxSilentVerifyRetry then
      self.SilentVerifyRetryCount = self.SilentVerifyRetryCount + 1
      _SP.Logger.LogWarn("HotUpdateDownloader: pak verify failed, silent retry " .. tostring(self.SilentVerifyRetryCount))
      local reportedTotalSize = self:GetReportedTotalSize()
      self.State = DState.Idle
      if self:BuildPlan(self.VersionInfo) then
        self.UpdateFileInfo.ReportedTotalSize = reportedTotalSize
        self:Start(true)
      else
        self:OnPlanFailed()
      end
      return
    end
    self:FinishFailed(PakVerifyFailedCode, "pak verify failed")
    return
  end
  self:ResetTailProcessing()
  self.bTailProcessingAtCompletion = true
  self.LastFailureCode = nil
  local versionExt = UE.UVersionUpdateExt.Get()
  self.DownloadCurSize = versionExt:Dolphin_GetCurSize()
  self.DownloadTotalSize = versionExt:Dolphin_GetTotalSize()
  self:UpdateDisplayedCurSize(self.DownloadTotalSize)
  self:FinishFakeRecoveryProgress(true)
  self.State = DState.Succeeded
  if self.onSucceeded then
    self.onSucceeded(self.owner)
  end
end

function lt_HotUpdateDownloader:OnPlanFailed(bBeforeStart)
  self.UpdateFileInfo = nil
  self.PlannedZips = {}
  self.bRestartFromLocalCheck = true == bBeforeStart
  self:FinishFakeRecoveryProgress(false)
  self:ResetTailProcessing()
  if self.SharedResourceBlocked then
    self.LastFailureCode = SharedFormalResourceCode
    self.State = DState.Blocked
    if self.onFailed then
      self.onFailed(self.owner, UIStage.IoStoreFileInfoErr, {
        error_code = self.LastFailureCode,
        message = "formal resource requires repair before replacement"
      })
    end
    return
  end
  local cleanupFailed = nil ~= self.CleanupFailureMessage
  self.LastFailureCode = cleanupFailed and FileCleanupFailedCode or self.LastFailureCode or self.ErrorCodes.DownloadPlanFailed
  self.State = cleanupFailed and DState.AwaitUserAck or DState.Blocked
  if self.onFailed then
    self.onFailed(self.owner, cleanupFailed and UIStage.DownloadFailed or UIStage.ClientVerErr, {
      error_code = self.LastFailureCode,
      message = self.CleanupFailureMessage or "download plan preparation failed"
    })
  end
end

function lt_HotUpdateDownloader:FinishFailed(errorCode, errorMsg)
  local rawCode = Utils.GetErrorCode(errorCode)
  self.LastFailureCode = tonumber(rawCode) or self.ErrorCodes.UnknownDownloadFailed
  local message = errorMsg or "download failed"
  self:ResetTailProcessing()
  self:FinishFakeRecoveryProgress(false)
  self:CleanupFinalFailedFiles(tostring(errorMsg or ""), rawCode)
  if self.CleanupFailureMessage and self.LastFailureCode ~= 201 then
    self.LastFailureCode = FileCleanupFailedCode
    message = self.CleanupFailureMessage
  end
  local uiStage = self.LastFailureCode == 201 and UIStage.DownloadingNoSpace or UIStage.DownloadFailed
  if self.SharedResourceBlocked then
    self.LastFailureCode = SharedFormalResourceCode
    uiStage = UIStage.IoStoreFileInfoErr
  end
  self.State = self.SharedResourceBlocked and DState.Blocked or DState.AwaitUserAck
  if self.onFailed then
    self.onFailed(self.owner, uiStage, {
      error_code = self.LastFailureCode,
      raw_error_code = rawCode,
      message = message
    })
  end
end

function lt_HotUpdateDownloader:CleanupFinalFailedFiles(failMessage, rawErrorCode)
  local versionExt = UE.UVersionUpdateExt.Get()
  local zipsInfo = self:GetResourceContext().ZipsInfo
  local failedPaths = versionExt:Dolphin_GetFinalFailedLocalPaths()
  for i = 1, failedPaths:Length() do
    local localPath = Utils.NormalizeLocalPath(failedPaths[i])
    local zipInfo = zipsInfo[localPath]
    local deleted
    if zipInfo then
      deleted = self:DeleteZipFiles(zipInfo, "final failed")
    else
      deleted = self:UnmountAndDelete(localPath)
    end
    if nil ~= failMessage then
      local code = Utils.GetErrorCode(rawErrorCode, self.ErrorCodes.UnknownDownloadFailed)
      if not deleted and 201 ~= code then
        code = self.SharedResourceBlocked and SharedFormalResourceCode or FileCleanupFailedCode
      end
      self:TrackZipDownloaded(zipInfo, 1, failMessage, code, rawErrorCode)
    end
  end
end

function lt_HotUpdateDownloader:OnDownloadEvent(State)
  if self.State == DState.Aborted then
    return
  end
  if _SP.VersionUpdateManager.AuditNoDownload then
    _SP.Logger.LogError("HotUpdateDownloader: unexpected download event under audit no-download, state=" .. tostring(State))
    return
  end
  if State == UE.EDownloadState.Downloading then
    return
  end
  if State == UE.EDownloadState.Complete then
    self.PendingResult = {bComplete = true}
    self:CollectNewSucceededZips()
    return
  end
  if State ~= UE.EDownloadState.Failed and State ~= UE.EDownloadState.Canceled then
    self:FinishFakeRecoveryProgress(false)
    self:ResetTailProcessing()
    _SP.Logger.LogError("HotUpdateDownloader: unknown download state: " .. tostring(State))
    return
  end
  local versionExt = UE.UVersionUpdateExt.Get()
  self.PendingResult = {
    bComplete = false,
    errorCode = versionExt:Dolphin_GetErrorCode(),
    errorMsg = versionExt:Dolphin_GetErrorMsg()
  }
  self:CollectNewSucceededZips()
end

function lt_HotUpdateDownloader:SnapshotVerified()
  local snapshot = {}
  for localPath, pakInfo in pairs(self:GetResourceContext().PaksInfo) do
    if pakInfo.isValid and pakInfo.fullMD5 and pakInfo.fullMD5 ~= "" then
      snapshot[localPath] = pakInfo.fullMD5
    end
  end
  self.VerifiedFullMD5ByPath = snapshot
end

function lt_HotUpdateDownloader:Reconcile()
  self.CleanupFailureMessage = nil
  self.SharedResourceBlocked = false
  local versionExt = UE.UVersionUpdateExt.Get()
  local paksInfo = self:GetResourceContext().PaksInfo
  local zipsInfo = self:GetResourceContext().ZipsInfo
  local retainedPaks, retainedZips = _SP.VersionUpdateManager:GetRetainedResourceMaps()
  local onDisk = versionExt:FindFilesRecursive(self.PersistentDownloadPath, "*.*")
  local TEMP_SUFFIX = ".temp"
  for i = 1, onDisk:Length() do
    local localPath = Utils.NormalizeLocalPath(onDisk[i])
    local zipPath
    if #localPath > #TEMP_SUFFIX and localPath:sub(-#TEMP_SUFFIX) == TEMP_SUFFIX then
      zipPath = localPath:sub(1, #localPath - #TEMP_SUFFIX)
    end
    local bKeepResumeTemp = nil ~= zipPath and nil ~= retainedZips[zipPath]
    if nil == retainedPaks[localPath] and not bKeepResumeTemp and not self:UnmountAndDelete(localPath) then
      self.CleanupFailureMessage = "failed to remove orphan file: " .. tostring(localPath)
      return false
    end
  end
  for localPath, verifiedMD5 in pairs(self.VerifiedFullMD5ByPath or {}) do
    local newPakInfo = paksInfo[localPath]
    if newPakInfo then
      if newPakInfo.fullMD5 and newPakInfo.fullMD5 ~= "" and newPakInfo.fullMD5:lower() == verifiedMD5:lower() then
        _SP.VersionUpdateManager:SetPakValidity(newPakInfo, true)
      else
        _SP.VersionUpdateManager:SetPakValidity(newPakInfo, false)
        if not self:UnmountAndDelete(localPath) then
          self.CleanupFailureMessage = "failed to remove changed file: " .. tostring(localPath)
          return false
        end
        newPakInfo.isMounted = false
      end
    end
  end
  self.VerifiedFullMD5ByPath = nil
  return true
end

function lt_HotUpdateDownloader:OnUserContinue()
  if self.State ~= DState.AwaitUserAck then
    return
  end
  if self.bRestartFromLocalCheck then
    self.VerifiedFullMD5ByPath = nil
  elseif self.VerifiedFullMD5ByPath == nil then
    self:SnapshotVerified()
  end
  self:ResetTailProcessing()
  self.LastFailureCode = nil
  self.SilentVerifyRetryCount = 0
  self.State = self.bRestartFromLocalCheck and DState.Idle or DState.AwaitVersion
  self.bRestartFromLocalCheck = false
  if self.onNeedVersionRefetch then
    self.onNeedVersionRefetch(self.owner)
  end
end

function lt_HotUpdateDownloader:OnVersionRefetched(versionInfo)
  if self.State ~= DState.AwaitVersion then
    return
  end
  if not self:Reconcile() or not self:BuildPlan(versionInfo) then
    self:OnPlanFailed()
    return false
  end
  if self.onPlanReady and self.onPlanReady(self.owner, self:GetPlannedTotalSize()) then
    self:FinishFakeRecoveryProgress(false)
    self.State = DState.Blocked
    return false
  end
  if #self.UpdateFileInfo.AllDownloadInfo.DownloadInfo > 0 then
    self:PrepareFakeRecoveryProgress()
  end
  self.State = DState.Idle
  return true
end

function lt_HotUpdateDownloader:Cancel()
  self.State = DState.Aborted
  self:FinishFakeRecoveryProgress(false)
  self:ResetVerificationState()
  UE.UVersionUpdateExt.Get():Dolphin_CancelDownload()
end

function lt_HotUpdateDownloader:OnUserQuit()
  if self.State ~= DState.AwaitUserAck then
    return
  end
  self:FinishFakeRecoveryProgress(false)
  self:ResetTailProcessing()
  self.LastFailureCode = nil
  self.State = DState.Aborted
  if self.onAborted then
    self.onAborted(self.owner)
  end
end

function lt_HotUpdateDownloader:IsAwaitingVersion()
  return self.State == DState.AwaitVersion
end

function lt_HotUpdateDownloader:IsTailProcessing()
  return self.bTailProcessing
end

function lt_HotUpdateDownloader:GetVerifiedBytesNow()
  local verifiedBytes = self.VerifiedBytes
  local batch = self.VerifyBatch
  if nil ~= batch and #batch.pakInfos > 0 then
    local checkedNum = UE.UVersionUpdateExt.Get():GetCheckMD5FileNum()
    verifiedBytes = verifiedBytes + batch.bytes * math.min(1, checkedNum / #batch.pakInfos)
  end
  return verifiedBytes
end

function lt_HotUpdateDownloader:BeginTailEstimate()
  local startBytes = self:GetVerifiedBytesNow()
  local remainingBytes = math.max(0, (self.UpdateFileInfo and self.UpdateFileInfo.PakSize or 0) - startBytes)
  local maxZipBytes = 0
  for _, zipInfo in ipairs(self.PlannedZips) do
    if not self.TrackedSucceededPaths[zipInfo.localPath] then
      maxZipBytes = math.max(maxZipBytes, tonumber(zipInfo.size) or 0)
    end
  end
  local postProcessRate = self.PostProcessBytesPerSecond > 0 and self.PostProcessBytesPerSecond or DefaultPostProcessBytesPerSecond
  local verifyRate = DefaultVerifyBytesPerSecond
  if self.MeasuredVerifyBytes >= MinMeasuredVerifyBytes and self.MeasuredVerifySeconds > 0 then
    verifyRate = self.MeasuredVerifyBytes / self.MeasuredVerifySeconds
  end
  local estimate = maxZipBytes / postProcessRate + remainingBytes / verifyRate
  self.TailStartTime = UE.USPFunctionLibrary.GetPlatformTime()
  self.TailStartVerifiedBytes = startBytes
  self.TailRemainingBytes = remainingBytes
  self.TailEstimateSeconds = math.min(MaxTailEstimateSeconds, math.max(MinTailEstimateSeconds, estimate))
  _SP.Logger.Log(string.format("HotUpdateDownloader: tail begins, maxZip=%s postProcessRate=%.0fB/s remaining=%s verifyRate=%.0fB/s estimate=%.1fs", tostring(maxZipBytes), postProcessRate, tostring(remainingBytes), verifyRate, self.TailEstimateSeconds))
end

function lt_HotUpdateDownloader:GetTailProgress()
  if self.TailStartTime == nil then
    return 0
  end
  local real = 1
  if self.TailRemainingBytes > 0 then
    real = (self:GetVerifiedBytesNow() - self.TailStartVerifiedBytes) / self.TailRemainingBytes
  end
  local elapsed = math.max(0, UE.USPFunctionLibrary.GetPlatformTime() - self.TailStartTime)
  local timed = TailProgressCap * (1 - math.exp(-TailCurveRate * elapsed / self.TailEstimateSeconds))
  return math.min(TailProgressCap, math.max(real, timed))
end

function lt_HotUpdateDownloader:GetVerifyTotalCount()
  return self.UpdateFileInfo and self.UpdateFileInfo.PakCount or 0
end

function lt_HotUpdateDownloader:WasTailProcessingAtCompletion()
  return self.bTailProcessingAtCompletion
end

lt_HotUpdateDownloader.FailureKind = {
  Network = "Network",
  Verify = "Verify",
  Extract = "Extract",
  NotFound = "NotFound",
  Cleanup = "Cleanup",
  Unknown = "Unknown"
}
local Kind = lt_HotUpdateDownloader.FailureKind
local FailureKindByCode = {
  [20] = Kind.Network,
  [100] = Kind.Network,
  [105] = Kind.Network,
  [106] = Kind.Network,
  [107] = Kind.Network,
  [-10001] = Kind.Network,
  [300] = Kind.Network,
  [999] = Kind.Network,
  [101] = Kind.Verify,
  [102] = Kind.Verify,
  [PakVerifyFailedCode] = Kind.Verify,
  [108] = Kind.Extract,
  [200] = Kind.Extract,
  [103] = Kind.NotFound,
  [104] = Kind.NotFound,
  [FileCleanupFailedCode] = Kind.Cleanup,
  [SharedFormalResourceCode] = Kind.Verify
}

function lt_HotUpdateDownloader:GetFailureKind()
  return FailureKindByCode[self.LastFailureCode] or Kind.Unknown
end

function lt_HotUpdateDownloader:GetProgress()
  return self.DownloadTotalSize > 0 and self.DisplayedDownloadCurSize / self.DownloadTotalSize * 100 or 0
end

function lt_HotUpdateDownloader:GetFakeRecoveryProgress()
  return self.bFakeRecoveryActive and self.FakeRecoveryProcess or self:GetProgress()
end

function lt_HotUpdateDownloader:GetSpeed()
  if self.State == DState.Running and bHoldMaxDownloadProgress and not bEnableFakeRecoveryProgress and self.DownloadCurSize < self.DisplayedDownloadCurSize then
    return math.min(self.DownloadSpeed, HoldDownloadDisplaySpeedCap)
  end
  return self.DownloadSpeed
end

function lt_HotUpdateDownloader:GetCurSize()
  return self.DisplayedDownloadCurSize
end

function lt_HotUpdateDownloader:GetPlannedDownloadedSize()
  local plannedSize = self:GetPlannedTotalSize()
  local recordedSize = math.max(0, self.DownloadTotalSize - plannedSize)
  return math.min(plannedSize, math.max(0, self.DownloadCurSize - recordedSize))
end

function lt_HotUpdateDownloader:GetFakeRecoveryCurSize()
  return self.bFakeRecoveryActive and self.FakeRecoveryCurSize or self:GetCurSize()
end

function lt_HotUpdateDownloader:IsFakeRecoveryActive()
  return self.bFakeRecoveryActive
end

function lt_HotUpdateDownloader:GetTotalSize()
  return self.DownloadTotalSize
end

function lt_HotUpdateDownloader:GetPlannedTotalSize()
  return self.UpdateFileInfo and self.UpdateFileInfo.TotalSize or 0
end

function lt_HotUpdateDownloader:GetReportedTotalSize()
  local info = self.UpdateFileInfo
  return info and (info.ReportedTotalSize or info.TotalSize) or 0
end

function lt_HotUpdateDownloader:GetPlannedDiskSize()
  if self.UpdateFileInfo == nil then
    return 0
  end
  local downloadInfo = self.UpdateFileInfo.AllDownloadInfo
  local zipSizes = {}
  for i, fileInfo in ipairs(downloadInfo.DownloadInfo) do
    zipSizes[i] = fileInfo.Size
  end
  table.sort(zipSizes, function(a, b)
    return b < a
  end)
  local diskSize = self.UpdateFileInfo.PakSize
  for i = 1, math.min(downloadInfo.ThreadCount, #zipSizes) do
    diskSize = diskSize + zipSizes[i]
  end
  return diskSize
end

return lt_HotUpdateDownloader
