local lt_BasePakUpdater = {}
local Stage = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateStage")
local RestartReason = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateRestartReason")

local function IsBaseResourceTag(tag)
  return "BaseResource" == tag or "BaseResource_PSO" == tag
end

local function ValidateMetadata(fileName, size, fullMD5)
  if type(fileName) ~= "string" or "" == fileName or fileName:find("[<>:\"/\\|%?%*%c%s]") then
    return false, "metadata-invalid: invalid flat filename " .. tostring(fileName)
  end
  local lowerName = fileName:lower()
  local stem, extension = lowerName:match("^(.*)%.([^.]+)$")
  local patch = stem and tonumber(stem:match("_(%d+)_p$"))
  if not (lowerName:find("-base-", 1, true) and ("pak" == extension or "utoc" == extension or "ucas" == extension) and patch) or patch > 2147483647 then
    return false, "metadata-invalid: invalid base container name " .. fileName
  end
  local expectedSize = tonumber(size)
  if not expectedSize or expectedSize ~= expectedSize or expectedSize < 0 or expectedSize >= 9.223372036854776E18 or expectedSize ~= math.floor(expectedSize) then
    return false, "metadata-invalid: invalid size for " .. fileName
  end
  if type(fullMD5) ~= "string" or 32 ~= #fullMD5 or fullMD5:find("[^0-9a-fA-F]") then
    return false, "metadata-invalid: invalid full_md5 for " .. fileName
  end
  return true
end

function lt_BasePakUpdater:ValidateFileInfoList(fileInfoList)
  if type(fileInfoList) ~= "table" then
    return false, "metadata-invalid: fileinfo is not a table"
  end
  local fileNames = {}
  for _, fileInfo in pairs(fileInfoList) do
    if type(fileInfo) ~= "table" then
      return false, "metadata-invalid: invalid fileinfo entry"
    end
    local fileName = fileInfo.filename
    local isBaseTag = IsBaseResourceTag(fileInfo.tag)
    local hasBaseName = type(fileName) == "string" and fileName:lower():find("-base-", 1, true) ~= nil
    if isBaseTag ~= hasBaseName then
      return false, "metadata-invalid: base tag/name mismatch for " .. tostring(fileName)
    end
    if isBaseTag then
      local valid, reason = ValidateMetadata(fileName, fileInfo.size, fileInfo.full_md5)
      if not valid then
        return false, reason
      end
      local nameKey = fileName:lower()
      if fileNames[nameKey] then
        return false, "metadata-invalid: duplicate base filename " .. fileName
      end
      fileNames[nameKey] = true
    end
  end
  return true
end

function lt_BasePakUpdater:OnConstruct()
  self:Reset()
end

function lt_BasePakUpdater:Reset()
  self.PakInfos = {}
  self.PSOPakInfos = {}
  self.LastFailureReason = nil
end

function lt_BasePakUpdater:TryRegister(fileInfo, pakInfo)
  if not IsBaseResourceTag(fileInfo.tag) then
    return false
  end
  table.insert(self.PakInfos, pakInfo)
  UE.UPakMountExt.Get():AddDeferredMountPak(pakInfo.localPath, "BasePak")
  if fileInfo.tag == "BaseResource_PSO" then
    table.insert(self.PSOPakInfos, pakInfo)
  end
  return true
end

function lt_BasePakUpdater:HasWork()
  return #self.PakInfos > 0
end

function lt_BasePakUpdater:BuildPSOFileLists()
  local fileNames = {}
  local fullMD5s = {}
  for _, pakInfo in ipairs(self.PSOPakInfos) do
    table.insert(fileNames, pakInfo.filename)
    table.insert(fullMD5s, pakInfo.fullMD5)
  end
  return fileNames, fullMD5s
end

function lt_BasePakUpdater:IsCurrent()
  if not self:HasWork() then
    return false
  end
  local versionExt = UE.UVersionUpdateExt.Get()
  local stateDir = versionExt:GetBasePakStateDir()
  if not versionExt:IsBasePakStartupMountValid() then
    return false
  end
  if versionExt:GetFileSize(stateDir .. "/basepaks.pending") >= 0 then
    return false
  end
  local manifestText = versionExt:LoadCacheFile(stateDir, "basepaks.txt")
  if not manifestText or "" == manifestText then
    return false
  end
  local fileNames = {}
  local expectedSizes = {}
  local expectedMD5s = {}
  for _, pakInfo in ipairs(self.PakInfos) do
    table.insert(fileNames, pakInfo.filename)
    table.insert(expectedSizes, tonumber(pakInfo.size))
    table.insert(expectedMD5s, pakInfo.fullMD5)
  end
  local psoFileNames, psoFileMD5s = self:BuildPSOFileLists()
  return versionExt:IsBasePakManifestCurrent(manifestText, fileNames, expectedSizes, expectedMD5s, psoFileNames, psoFileMD5s)
end

function lt_BasePakUpdater:GetLastFailureReason()
  return self.LastFailureReason
end

function lt_BasePakUpdater:LogStageFailure(fileName, reason)
  self.LastFailureReason = reason
  _SP.Logger.LogWarn("VersionUpdate:BasePakStage failed, continue without base pak. file=%s reason=%s", tostring(fileName), tostring(reason))
end

function lt_BasePakUpdater:Prepare()
  _SP.Logger.Log("VersionUpdate:Stage_BasePakStageStart")
  self.LastFailureReason = nil
  if not self:HasWork() then
    return Stage.RestartGate
  end
  local fileNames = {}
  for _, pakInfo in ipairs(self.PakInfos) do
    local fileName = pakInfo.filename
    local valid, reason = ValidateMetadata(fileName, pakInfo.size, pakInfo.fullMD5)
    if not valid then
      self:LogStageFailure(fileName, reason)
      return Stage.RestartGate
    end
    local nameKey = fileName:lower()
    if fileNames[nameKey] then
      self:LogStageFailure(fileName, "metadata-invalid: duplicate base filename " .. fileName)
      return Stage.RestartGate
    end
    fileNames[nameKey] = true
  end
  if self:IsCurrent() then
    _SP.Logger.Log("VersionUpdate:BasePakStage already current, skip staging")
    return Stage.RestartGate
  end
  return Stage.BasePakStaging
end

function lt_BasePakUpdater:Stage(targetVersion)
  _SP.Logger.Log("VersionUpdate:Stage_BasePakStaging")
  self.LastFailureReason = nil
  local versionExt = UE.UVersionUpdateExt.Get()
  table.sort(self.PakInfos, function(left, right)
    return tostring(left.filename) < tostring(right.filename)
  end)
  local sourcePaths = {}
  local fileNames = {}
  local expectedSizes = {}
  local fullMD5s = {}
  for _, pakInfo in ipairs(self.PakInfos) do
    if not pakInfo.isValid then
      self:LogStageFailure(pakInfo.filename, "source-unverified: " .. tostring(pakInfo.localPath))
      return Stage.RestartGate, nil
    end
    table.insert(sourcePaths, pakInfo.localPath)
    table.insert(fileNames, pakInfo.filename)
    table.insert(expectedSizes, tonumber(pakInfo.size))
    table.insert(fullMD5s, pakInfo.fullMD5)
  end
  local psoFileNames, psoFileMD5s = self:BuildPSOFileLists()
  if not versionExt:StageBasePakBatch(sourcePaths, fileNames, expectedSizes, fullMD5s, targetVersion, psoFileNames, psoFileMD5s) then
    local reason = versionExt:GetBasePakStagingError()
    if not reason or "" == reason then
      reason = "staging-failed: no native error detail"
    end
    self:LogStageFailure("<batch>", reason)
    return Stage.RestartGate, nil
  end
  return Stage.RestartGate, RestartReason.BasePak
end

return lt_BasePakUpdater
