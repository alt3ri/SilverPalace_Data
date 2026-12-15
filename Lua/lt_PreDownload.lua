local lt_PreDownload = {}
lt_PreDownload.__index = lt_PreDownload
local Utils = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUtils")
local HotUpdateZipInfo = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateZipInfo")
local json = require("Util/Json/dkjson")

function lt_PreDownload.New()
  return setmetatable({SnapshotRetryCount = 0}, lt_PreDownload)
end

function lt_PreDownload:Bind(manager, downloader)
  self.Manager = manager
  self.Downloader = downloader
  self.ErrorCodes = downloader.ErrorCodes
end

function lt_PreDownload:BeginVersionQuery(formalUrl, persistentPath)
  self.RequestUUID = nil
  self.RequestKind = nil
  self.RequestUrl = nil
  self.PendingContext = nil
  self.FormalInfo = nil
  self.FormalUrl = formalUrl
  self.PersistentPath = persistentPath
end

function lt_PreDownload:ClearPendingContext()
  self.PendingContext = nil
end

function lt_PreDownload:Reset()
  self.PendingContext = nil
  self.SnapshotRetryCount = 0
  self.RequestUUID = nil
  self.RequestKind = nil
  self.RequestUrl = nil
  self.FormalInfo = nil
end

function lt_PreDownload:SendRequest(kind, url)
  self.RequestUUID = nil
  self.RequestKind = nil
  self.RequestUrl = nil
  local uuid = UE.UHttpExt.Get():SendRequest(url, 10)
  if nil == uuid or uuid < 0 then
    return "version request could not be started", {
      error_code = self.ErrorCodes.PreDownloadRequestFailed,
      url = url
    }
  end
  self.RequestUUID = uuid
  self.RequestKind = kind
  self.RequestUrl = url
end

function lt_PreDownload:Request(formalInfo)
  self.PendingContext = nil
  self.FormalInfo = formalInfo
  self:SetPhase("Querying")
  return self:SendRequest("PreDownload", self.FormalUrl .. "&preDownload=1")
end

function lt_PreDownload:HandleResponse(uuid)
  if self.RequestUUID == nil or uuid ~= self.RequestUUID then
    return false
  end
  local kind = self.RequestKind
  local requestUrl = self.RequestUrl
  self.RequestUUID = nil
  self.RequestKind = nil
  self.RequestUrl = nil
  local http = UE.UHttpExt.Get()
  if http:GetState(uuid) ~= UE.EHttpState.Succeeded then
    local errorInfo = {
      error_code = self.ErrorCodes.PreDownloadRequestFailed,
      url = requestUrl
    }
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 1,
      message = "version request failed or timed out",
      error_code = tostring(errorInfo.error_code),
      request_id = tostring(uuid),
      request_kind = "PreDownload" == kind and "predownload" or "verify_formal",
      url = requestUrl
    }, 105)
    return true, "Failed", "version request failed or timed out", errorInfo
  end
  local data = json.decode(http:GetResponseContent(uuid), 1, json.null)
  local errorInfo = Utils.GetVersionResponseTrackData(data)
  errorInfo.url = requestUrl
  errorInfo.error_code = "PreDownload" == kind and self.ErrorCodes.PreDownloadResponseInvalid or self.ErrorCodes.FormalVerificationFailed
  local responseFailed = "Failed" == errorInfo.req_result
  if responseFailed and errorInfo.raw_error_code and errorInfo.raw_error_code ~= "NotInCdnWhitelist" then
    errorInfo.error_code = errorInfo.raw_error_code
  end
  _SP.Logger.Log("PreDownload: response UUID:" .. tostring(uuid) .. ", Version:" .. Utils.BuildRedactedVersionInfoLog(data))
  local trackData = Utils.GetVersionResponseTrackData(data)
  trackData.result, trackData.message = 0, "Success"
  trackData.request_id = tostring(uuid)
  trackData.request_kind = "PreDownload" == kind and "predownload" or "verify_formal"
  if nil ~= trackData.raw_error_code then
    trackData.raw_error_code = tostring(trackData.raw_error_code)
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack(trackData, 105)
  if not responseFailed then
    errorInfo.raw_error_code = nil
  end
  if type(data) ~= "table" then
    return true, "Failed", "invalid version response", errorInfo
  end
  if "table" == type(data.Data) and data.Data ~= json.null and Utils.IsCdnWhitelistBlocked(data) then
    errorInfo.error_code = "NotInCdnWhitelist"
    errorInfo.raw_error_code = data.ErrorCode
    return true, "Failed", "CDN whitelist blocked", errorInfo
  end
  if "NotInCdnWhitelist" == data.ErrorCode then
    _SP.Logger.LogError("PreDownload: inconsistent CDN whitelist response")
  end
  if "PreDownload" == kind then
    local accepted, reason, errorCode = self:AcceptInfo(data, self.FormalInfo, {
      persistentPath = self.PersistentPath,
      multiLanguage = self.Manager.MultiLanguage
    })
    if not accepted then
      if not responseFailed then
        errorInfo.error_code = errorCode
      end
      return true, "Failed", reason, errorInfo
    end
    local requestError
    reason, requestError = self:SendRequest("VerifyFormal", self.FormalUrl)
    if reason then
      return true, "Failed", reason, requestError
    end
    return true
  end
  local outcome, result, errorCode = self:VerifySnapshot(data, self.FormalInfo)
  if "Ready" == outcome then
    local previous = self.Manager.PreDownloadContext
    if previous and previous.version == result.version then
      result.DownloadProgressZips = {}
      for path, entry in pairs(previous.DownloadProgressZips or {}) do
        local zip = result.ZipsInfo[path]
        if zip and zip.size == entry.size and zip.fullMD5 == entry.fullMD5 then
          result.DownloadProgressZips[path] = entry
        end
      end
    end
    self.Manager.PreDownloadContext = result
    self:SetPhase("Checking")
    return true, outcome
  end
  if "Failed" == outcome then
    if not responseFailed then
      errorInfo.error_code = errorCode
    end
    return true, outcome, result, errorInfo
  end
  return true, outcome, result
end

local function ReadVersionData(data)
  if type(data) ~= "table" or data.ReqResult ~= "OK" or "table" ~= type(data.Data) or 1 ~= #data.Data or "table" ~= type(data.Data[1]) or type(data.Data[1].ver) ~= "string" then
    return nil
  end
  return data.Data[1]
end

function lt_PreDownload:AcceptInfo(data, formalInfo, options)
  self.PendingContext = nil
  local info = ReadVersionData(data)
  if not info then
    return false, "invalid predownload response", self.ErrorCodes.PreDownloadResponseInvalid
  end
  local context, reason = lt_PreDownload.BuildPreDownloadContext(info, options.persistentPath, options.multiLanguage)
  if not context then
    return false, reason, self.ErrorCodes.PreDownloadResponseInvalid
  end
  local valid
  valid, reason = lt_PreDownload.ValidateResourceCompatibility(formalInfo, info)
  if not valid then
    return false, reason, self.ErrorCodes.PreDownloadCompatibilityFailed
  end
  self.PendingContext = context
  return true
end

function lt_PreDownload:VerifySnapshot(data, formalInfo)
  local info = ReadVersionData(data)
  if not info then
    self:ClearPendingContext()
    return "Failed", "invalid formal version verification response", self.ErrorCodes.FormalVerificationFailed
  end
  if info.ver ~= formalInfo.ver or info.hasPreDownload ~= formalInfo.hasPreDownload or info.audit ~= formalInfo.audit or info.hot_update ~= formalInfo.hot_update then
    self:ClearPendingContext()
    self.SnapshotRetryCount = self.SnapshotRetryCount + 1
    if self.SnapshotRetryCount > 3 then
      return "Failed", "release state kept changing", self.ErrorCodes.ReleaseStateChanging
    end
    return "Requery"
  end
  local context = self.PendingContext
  self:ClearPendingContext()
  if not context then
    return "Failed", "predownload context is unavailable", self.ErrorCodes.PreDownloadContextMissing
  end
  self.SnapshotRetryCount = 0
  return "Ready", context
end

function lt_PreDownload.BuildPreDownloadContext(data, persistentPath, multiLanguage)
  if not (type(data) == "table" and type(data.ver) == "string" and data.ver:match("^%d+%.%d+%.%d+%.%d+$")) or "string" ~= type(data.addr) or data.addr == "" or "table" ~= type(data.fileinfo) or next(data.fileinfo) == nil then
    return nil, "invalid predownload version information"
  end
  local membership, errorMessage = HotUpdateZipInfo.ParseMembership(data.zipinfo)
  if nil == membership then
    return nil, errorMessage
  end
  local languages = setmetatable({
    TagMap = {},
    TextLanguageType = multiLanguage.TextLanguageType,
    AudioLanguageType = multiLanguage.AudioLanguageType,
    ChapterLanguageType = multiLanguage.ChapterLanguageType,
    ChapterNumbers = multiLanguage.ChapterNumbers
  }, {__index = multiLanguage})
  local paksInfo, names, chunks = {}, {}, {}
  for _, file in pairs(data.fileinfo) do
    if type(file) ~= "table" then
      return nil, "invalid predownload fileinfo entry"
    end
    local name = file.filename
    if type(name) ~= "string" or "" == name or name:find("[/\\]") then
      return nil, "invalid predownload filename"
    end
    if names[name:lower()] then
      return nil, "repeated predownload filename: " .. name
    end
    names[name:lower()] = true
    local base, extension = name:match("^(.*)%.([^.]+)$")
    extension = extension and extension:lower()
    if "pak" == extension or "utoc" == extension or "ucas" == extension then
      local chunkKey = tostring(file.language) .. "::" .. base
      chunks[chunkKey] = chunks[chunkKey] or {}
      chunks[chunkKey][extension] = true
    end
    if nil == membership[name] then
      return nil, "predownload pak not in any zip: " .. name
    end
    local size = tonumber(file.size)
    if not ("string" == type(file.full_md5) and 32 == #file.full_md5 and not file.full_md5:find("[^%da-fA-F]") and size) or size ~= size or size < 0 or size >= 9.223372036854776E18 or size ~= math.floor(size) then
      return nil, "invalid predownload file hash or size: " .. name
    end
    languages:TryParseLanguageTag(file.language)
    local downloadPath = membership[name] .. "/" .. name
    local localPath = Utils.NormalizeLocalPath(persistentPath .. "/" .. downloadPath)
    local pak = {
      filename = name,
      localPath = localPath,
      downloadPath = downloadPath,
      fullMD5 = file.full_md5,
      hash = file.hash,
      size = size,
      id = file.id,
      languageTag = file.language,
      tag = file.tag,
      isValid = false,
      isMounted = false
    }
    pak.shouldDownload = Utils.ShouldDownloadPakInfo(pak, languages)
    paksInfo[localPath] = pak
  end
  for chunk, extensions in pairs(chunks) do
    if (extensions.utoc or extensions.ucas) and (not (extensions.pak and extensions.utoc) or not extensions.ucas) then
      return nil, "incomplete predownload IoStore group: " .. chunk
    end
  end
  local zipsInfo
  zipsInfo, errorMessage = HotUpdateZipInfo.Build(data.zipinfo, paksInfo, {}, persistentPath, languages)
  if nil == zipsInfo then
    return nil, errorMessage
  end
  return {
    version = data.ver,
    versionInfo = data,
    PaksInfo = paksInfo,
    ZipsInfo = zipsInfo,
    MultiLanguage = languages
  }
end

function lt_PreDownload.RefreshPreDownloadSelection(context, multiLanguage)
  local languages = context.MultiLanguage
  languages.TextLanguageType = multiLanguage.TextLanguageType
  languages.AudioLanguageType = multiLanguage.AudioLanguageType
  languages.ChapterLanguageType = multiLanguage.ChapterLanguageType
  languages.ChapterNumbers = multiLanguage.ChapterNumbers
  for _, pak in pairs(context.PaksInfo) do
    pak.shouldDownload = Utils.ShouldDownloadPakInfo(pak, languages)
  end
end

function lt_PreDownload:GetLocalCheckPaksInfo()
  local checkPaks = {}
  local selectedCount, reusedCount, uncheckedCount = 0, 0, 0
  local versionExt = UE.UVersionUpdateExt.Get()
  for path, pak in pairs(self.Manager.PreDownloadContext.PaksInfo) do
    if pak.shouldDownload then
      selectedCount = selectedCount + 1
      local formalPak = self.Manager.PaksInfo[path]
      if formalPak and formalPak.isValid and versionExt:GetFileSize(path) == pak.size then
        self.Manager:SetPakValidity(formalPak, true)
        if pak.isValid then
          reusedCount = reusedCount + 1
        end
      end
      if not pak.isValid then
        checkPaks[path] = pak
        uncheckedCount = uncheckedCount + 1
      end
    end
  end
  _SP.Logger.Log(string.format("PreDownload: local check selected=%d reusedFormal=%d unverified=%d", selectedCount, reusedCount, uncheckedCount))
  return checkPaks
end

local function SameContent(a, b)
  return a and b and type(a.full_md5) == "string" and type(b.full_md5) == "string" and a.full_md5:lower() == b.full_md5:lower() and tonumber(a.size) == tonumber(b.size)
end

function lt_PreDownload.ValidateResourceCompatibility(formalInfo, preInfo)
  if not Utils.IsNewVersion(formalInfo.ver, preInfo.ver) then
    return false, "predownload target is not newer than formal version"
  end
  local formalMembers, reason = HotUpdateZipInfo.ParseMembership(formalInfo.zipinfo)
  if not formalMembers then
    return false, reason
  end
  local preMembers
  preMembers, reason = HotUpdateZipInfo.ParseMembership(preInfo.zipinfo)
  if not preMembers then
    return false, reason
  end
  local filesByVersion = {}
  for index, info in ipairs({formalInfo, preInfo}) do
    if type(info.fileinfo) ~= "table" then
      return false, "invalid version fileinfo"
    end
    local files = {}
    for _, file in pairs(info.fileinfo) do
      if type(file) ~= "table" or type(file.filename) ~= "string" or files[file.filename] then
        return false, "invalid or repeated version filename"
      end
      files[file.filename] = file
    end
    filesByVersion[index] = files
  end
  local formalDirectories = {}
  for _, zip in pairs(formalInfo.zipinfo) do
    formalDirectories[zip.zip_name:gsub("%.[^.]+$", ""):lower()] = zip
  end
  for _, zip in pairs(preInfo.zipinfo) do
    local dir = zip.zip_name:gsub("%.[^.]+$", "")
    local formalZip = formalDirectories[dir:lower()]
    if formalZip then
      if formalZip.zip_name ~= zip.zip_name or not SameContent(formalZip, zip) then
        return false, "shared zip content or name conflicts: " .. zip.zip_name
      end
      for name, owner in pairs(formalMembers) do
        if owner == dir and preMembers[name] ~= dir then
          return false, "shared zip members differ: " .. zip.zip_name
        end
      end
      for name, owner in pairs(preMembers) do
        if owner == dir and (formalMembers[name] ~= dir or not SameContent(filesByVersion[1][name], filesByVersion[2][name])) then
          return false, "shared zip file content differs: " .. name
        end
      end
    end
  end
  return true
end

function lt_PreDownload.GetPreDownloadProgress(context, versionExt, downloader)
  local snapshot = {
    hasPreDownload = true,
    targetVersion = context.version,
    planReady = true,
    downloadedBytes = 0,
    totalBytes = 0,
    downloadProgress = 0,
    verifyProgress = 0,
    speedBytesPerSec = 0
  }
  local planned = {}
  if downloader then
    for _, zip in ipairs(downloader.PlannedZips or {}) do
      planned[zip.localPath] = true
    end
  end
  local ready = true
  local selectedCount, verifiedCount = 0, 0
  context.DownloadProgressZips = context.DownloadProgressZips or {}
  for path, zip in pairs(context.ZipsInfo) do
    local selected = false
    for _, pak in ipairs(zip.paks) do
      selected = selected or pak.shouldDownload
      if pak.shouldDownload then
        selectedCount = selectedCount + 1
        if pak.isValid then
          verifiedCount = verifiedCount + 1
        end
      end
    end
    if selected then
      local missing = HotUpdateZipInfo.NeedsDownload(zip)
      ready = ready and not missing
      if missing then
        context.DownloadProgressZips[path] = {
          size = zip.size,
          fullMD5 = zip.fullMD5
        }
      end
      if context.DownloadProgressZips[path] then
        snapshot.totalBytes = snapshot.totalBytes + zip.size
        if not planned[path] then
          if not missing then
            snapshot.downloadedBytes = snapshot.downloadedBytes + zip.size
          elseif versionExt then
            local size = versionExt:GetFileSize(path .. ".temp")
            snapshot.downloadedBytes = snapshot.downloadedBytes + math.min(zip.size, math.max(0, size))
          end
        end
      end
    end
  end
  if downloader then
    snapshot.downloadedBytes = snapshot.downloadedBytes + downloader:GetPlannedDownloadedSize()
    snapshot.speedBytesPerSec = math.max(0, downloader:GetSpeed())
  end
  snapshot.downloadedBytes = math.min(snapshot.totalBytes, snapshot.downloadedBytes)
  snapshot.downloadProgress = snapshot.totalBytes > 0 and snapshot.downloadedBytes / snapshot.totalBytes or 1
  snapshot.verifyProgress = selectedCount > 0 and verifiedCount / selectedCount or 1
  snapshot.state = ready and "Ready" or "Idle"
  return snapshot
end

function lt_PreDownload:SetPhase(state, errorCode)
  local snapshot = self.Manager:GetPreDownloadProgress()
  snapshot.state = state
  snapshot.errorCode = errorCode
  snapshot.errorMessage = errorCode and "predownload failed" or nil
  snapshot.speedBytesPerSec = 0
  self.Manager:SetPreDownloadProgress(snapshot)
end

function lt_PreDownload:RefreshProgress(downloading)
  local context = self.Manager.PreDownloadContext
  if not context then
    return
  end
  local snapshot = lt_PreDownload.GetPreDownloadProgress(context, not downloading and UE.UVersionUpdateExt.Get() or nil, downloading and self.Downloader or nil)
  if downloading then
    snapshot.state = self.Downloader:IsTailProcessing() and "Verifying" or "Downloading"
  end
  self.Manager:SetPreDownloadProgress(snapshot)
end

function lt_PreDownload:OnLanguageChanged()
  if not self.Manager.PreDownloadContext then
    return
  end
  lt_PreDownload.RefreshPreDownloadSelection(self.Manager.PreDownloadContext, self.Manager.MultiLanguage)
  self:RefreshProgress()
end

function lt_PreDownload:Fail(reason, errorInfo)
  _SP.Logger.LogError("PreDownload: " .. tostring(reason))
  self.RequestUUID = nil
  self.RequestKind = nil
  self.RequestUrl = nil
  self.PendingContext = nil
  self:SetPhase("Failed", errorInfo.error_code)
end

function lt_PreDownload:Finish()
  local context = self.Manager.PreDownloadContext
  if not context then
    return "predownload context disappeared", {
      error_code = self.ErrorCodes.PreDownloadContextMissing
    }
  end
  local snapshot = lt_PreDownload.GetPreDownloadProgress(context)
  if snapshot.state ~= "Ready" then
    return "predownload resources are not verified", {
      error_code = self.ErrorCodes.PreDownloadNotReady
    }
  end
  self.Manager:SetPreDownloadProgress(snapshot)
end

return lt_PreDownload
