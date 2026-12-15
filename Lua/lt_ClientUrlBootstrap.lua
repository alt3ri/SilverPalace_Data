local lt_ClientUrlBootstrap = {}
local json = require("Util/Json/dkjson")
local RegionUtil = require("Global/GlobalSystem/VersionSystem/RegionUtil")
local Utils = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUtils")
local RequestTimeoutSeconds = 10
local MaxAttempts = 3
local RequiredUrlRegions = RegionUtil.RegionOrder
local RequiredUrlTypes = {
  "HotUpdateUrl",
  "ServerUrl",
  "AnnouncementUrl",
  "GachaRecordUrl"
}
lt_ClientUrlBootstrap.InvalidAreaReason = "invalid hot-update area"
lt_ClientUrlBootstrap.ErrorKind = {Configuration = 1, Network = 2}

local function ParseRegionUrls(region, entry)
  if type(entry) ~= "table" or "table" ~= type(entry.urls) or "table" ~= type(entry.worlds) then
    return nil, "missing region or worlds: " .. region
  end
  local worlds = entry.worlds
  local worldsMeta = getmetatable(worlds)
  if type(worldsMeta) ~= "table" or worldsMeta.__jsontype ~= "array" then
    return nil, "invalid worlds array: " .. region
  end
  for index, worldInfo in ipairs(worlds) do
    if type(worldInfo) ~= "table" or type(worldInfo.world) ~= "number" or worldInfo.world <= 0 or 0 ~= worldInfo.world % 1 or type(worldInfo.name) ~= "string" or worldInfo.name:match("^%s*$") then
      return nil, "invalid world: " .. region .. "/" .. tostring(index)
    end
  end
  local urls = {worlds = worlds}
  for _, urlType in ipairs(RequiredUrlTypes) do
    local value = entry.urls[urlType]
    if type(value) ~= "string" or value:match("^%s*$") then
      return nil, "missing URL: " .. region .. "/" .. urlType
    end
    urls[urlType] = value
  end
  return urls
end

function lt_ClientUrlBootstrap:OnConstruct()
  self.RequestCount = 0
  self.RequestUUID = nil
  self.Paused = false
end

function lt_ClientUrlBootstrap:Invalidate()
  self.RequestUUID = nil
  self.Paused = false
end

function lt_ClientUrlBootstrap:Reset()
  self:Invalidate()
  self.RequestCount = 0
end

function lt_ClientUrlBootstrap:CanRetry()
  return self.RequestCount < MaxAttempts
end

function lt_ClientUrlBootstrap:Pause()
  if not self.RequestUUID then
    return false
  end
  self:Invalidate()
  self.Paused = true
  return true
end

function lt_ClientUrlBootstrap:Resume()
  local wasPaused = self.Paused
  self.Paused = false
  return wasPaused
end

function lt_ClientUrlBootstrap:Request(plat, env, packageVersion, region)
  self.RequestCount = self.RequestCount + 1
  self.RequestUUID = nil
  local versionPrefix = type(packageVersion) == "string" and packageVersion:match("^(%d+%.%d+%.%d+)%.%d+$")
  if not versionPrefix then
    return self.ErrorKind.Configuration, "invalid config version", {
      error_code = self.ErrorCodes.ClientUrlConfigInvalid
    }
  end
  local endpoint, endpointReason = _SP.CPPUtil.GetClientUrlQueryUrl(env)
  if not endpoint then
    return self.ErrorKind.Configuration, endpointReason, {
      error_code = self.ErrorCodes.ClientUrlConfigInvalid
    }
  end
  if packageVersion ~= versionPrefix .. ".0" then
    _SP.Logger.LogWarn("lt_ClientUrlBootstrap:Request config version last part is not 0: %s", packageVersion)
    packageVersion = versionPrefix .. ".0"
  end
  local branch = packageVersion:match("^(%d+%.%d+)%.")
  local commonInfo = json.decode(UE.FTrackLibrary.GetCommonInfo())
  local userPlatform = type(commonInfo) == "table" and commonInfo.user_platform
  userPlatform = type(userPlatform) == "string" and userPlatform or ""
  local url = string.format("%s?branch=%s&tag=%s&plat=%s&env=%s&ver=%s&region=%s&platform=%s", endpoint, branch, env, plat, env, packageVersion, region, userPlatform)
  if _SP.CPPUtil.IsEarlyAccess() then
    url = url .. "&EA=1"
  end
  local uuid = UE.UHttpExt.Get():SendRequest(url, RequestTimeoutSeconds)
  _SP.Logger.Log("lt_ClientUrlBootstrap:Request UUID:" .. tostring(uuid) .. ", attempt:" .. self.RequestCount .. ", Url:" .. url)
  if uuid < 0 then
    return self.ErrorKind.Network, "request could not be started", {
      error_code = self.ErrorCodes.ClientUrlRequestFailed
    }
  end
  self.RequestUUID = uuid
  return nil
end

function lt_ClientUrlBootstrap:HandleResponse(UUID)
  if UUID ~= self.RequestUUID then
    return false
  end
  self.RequestUUID = nil
  local errorInfo = {
    error_code = self.ErrorCodes.ClientUrlRequestFailed
  }
  local httpExt = UE.UHttpExt.Get()
  if httpExt:GetState(UUID) ~= UE.EHttpState.Succeeded then
    return true, nil, "network error", self.ErrorKind.Network, errorInfo
  end
  local response = json.decode(httpExt:GetResponseContent(UUID), 1, json.null)
  errorInfo = Utils.GetVersionResponseTrackData(response)
  errorInfo.error_code = errorInfo.raw_error_code or self.ErrorCodes.ClientUrlResponseInvalid
  if type(response) ~= "table" or response.ReqResult ~= "OK" then
    return true, nil, "invalid response", nil, errorInfo
  end
  local data = response.Data
  if type(data) ~= "table" or type(data.audit) ~= "boolean" then
    return true, nil, "invalid response Data or audit", self.ErrorKind.Configuration, errorInfo
  end
  local isCN = _SP.CPPUtil.IsCNRegion()
  local isInternal = _SP.CPPUtil.IsInternalPackage()
  local area = data.area
  if rawequal(area, json.null) or isCN and type(area) ~= "string" then
    area = nil
  end
  local auditAreaMissing = data.audit and (nil == area or "" == area)
  errorInfo.error_code = errorInfo.raw_error_code or self.ErrorCodes.ClientUrlRegionInvalid
  if not isCN and (not ("CN" ~= area or isInternal) or not auditAreaMissing and not RegionUtil:CheckRegionValid(area)) then
    _SP.Logger.LogError("lt_ClientUrlBootstrap: invalid overseas hot-update area: " .. tostring(area))
    return true, nil, self.InvalidAreaReason, self.ErrorKind.Configuration, errorInfo
  end
  errorInfo.error_code = errorInfo.raw_error_code or self.ErrorCodes.ClientUrlConfigInvalid
  if "table" ~= type(data.urls) then
    return true, nil, "invalid urls", self.ErrorKind.Configuration, errorInfo
  end
  local urlMap = {}
  for _, region in ipairs(RequiredUrlRegions) do
    local entry = data.urls[region]
    if nil ~= entry then
      local urls, reason = ParseRegionUrls(region, entry)
      if not urls then
        return true, nil, reason, self.ErrorKind.Configuration, errorInfo
      end
      urlMap[region] = urls
    end
  end
  if not isCN and data.audit and "CN" ~= area and nil == urlMap[area] then
    local resolvedArea = RegionUtil:ResolveUserRegion(area, urlMap)
    if resolvedArea ~= area then
      _SP.Logger.LogWarn("lt_ClientUrlBootstrap: audit area fallback: " .. tostring(area) .. " -> " .. tostring(resolvedArea))
    end
    area = resolvedArea
  end
  if not isCN and nil == urlMap[area] then
    _SP.Logger.LogError("lt_ClientUrlBootstrap: hot-update area not delivered: " .. tostring(area))
    errorInfo.error_code = errorInfo.raw_error_code or self.ErrorCodes.ClientUrlRegionInvalid
    return true, nil, self.InvalidAreaReason, self.ErrorKind.Configuration, errorInfo
  end
  if isCN and nil == urlMap.CN then
    return true, nil, "no available URL region for package", self.ErrorKind.Configuration, errorInfo
  end
  errorInfo.error_code = nil
  return true, {
    audit = data.audit,
    area = area,
    urls = urlMap
  }, nil, nil, errorInfo
end

return lt_ClientUrlBootstrap
