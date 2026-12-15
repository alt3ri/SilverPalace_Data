local ServerDirScheduler = {}
ServerDirScheduler.__index = ServerDirScheduler
local json = require("Util/Json/dkjson")
local REFRESH_INTERVAL_SECONDS = 30
local REQUEST_TIMEOUT_SECONDS = 20
local DIR_PROBE_TIMEOUT_SECONDS = 5
local DIR_PROBE_WATCHDOG_SECONDS = DIR_PROBE_TIMEOUT_SECONDS + 1
local PROBE_WEAK_VALUES = {__mode = "v"}

function ServerDirScheduler.New(owner)
  local self = setmetatable({}, ServerDirScheduler)
  self.owner = owner
  self.pending = nil
  self.loginRequest = nil
  self.generation = 0
  self.queue = {}
  self.bRoundRunning = false
  self.bRefreshEnabled = false
  self.elapsed = 0
  self.roundResult = nil
  self.lastRoundResult = nil
  self.trackRequests = {}
  self.cachedTrackRequests = {}
  self.trackEpoch = 0
  self.bBlockedByConnection = false
  return self
end

function ServerDirScheduler:Init()
  self.trackEpoch = self.trackEpoch + 1
  self.setDirCfgBindId = _SP.NetWork:RegisterSetDirCfgCallBackDelegate(self, self.OnSetDirCfgCallback)
end

function ServerDirScheduler:UnInit()
  self.trackEpoch = self.trackEpoch + 1
  self:ClearTrackCache()
  if self.setDirCfgBindId ~= nil then
    _SP.NetWork:UnRegisterSetDirCfgCallBackDelegate(self.setDirCfgBindId)
    self.setDirCfgBindId = nil
  end
  self:StopRefresh()
  self.loginRequest = nil
end

function ServerDirScheduler:ClearTrackCache()
  for _, request in ipairs(self.trackRequests) do
    request.trackCancelled = true
  end
  self.trackRequests = {}
  self.cachedTrackRequests = {}
  self.owner.LastDirProbePing = nil
end

function ServerDirScheduler:IsBlocked()
  return self.loginRequest ~= nil or self.bBlockedByConnection or self.owner:IsConnectionActive()
end

function ServerDirScheduler:Tick(delta)
  self:TickRequestTracks(delta)
  local pending = self.pending
  if nil ~= pending then
    pending.elapsed = pending.elapsed + delta
    if pending.elapsed >= REQUEST_TIMEOUT_SECONDS then
      _SP.Logger.LogWarn("[LoginProcedure] ServerDirScheduler:Tick Dir request timeout, kind=" .. tostring(pending.kind) .. ", region=" .. tostring(pending.region))
      self:OnResponse(nil, "Dir request timeout")
    end
    return
  end
  if not self.bRefreshEnabled or self.bRoundRunning then
    return
  end
  if self:IsBlocked() then
    self.elapsed = 0
    return
  end
  self.elapsed = self.elapsed + delta
  if self.elapsed >= REFRESH_INTERVAL_SECONDS then
    self:StartRound()
  end
end

function ServerDirScheduler:StartRefresh()
  self.bRefreshEnabled = true
  return self:StartRound()
end

function ServerDirScheduler:StopRefresh()
  self.bRefreshEnabled = false
  self:StopRound()
  self:InvalidateLoginDirRequest()
end

function ServerDirScheduler:StartRound()
  if not self.bRefreshEnabled or self.bRoundRunning or self:IsBlocked() then
    return false
  end
  local queue = self.owner:GetDisplayRegionOrder()
  _SP.Logger.Log("[LoginProcedure] ServerDirScheduler:StartRound regions=" .. table.concat(queue, ","))
  if 0 == #queue then
    return false
  end
  self.generation = self.generation + 1
  self.queue = queue
  self.roundResult = {
    generation = self.generation,
    total = #queue,
    succeeded = 0,
    failed = 0,
    regions = {},
    accountToken = _SP.VersionUpdateManager:GetServerSelectionData():GetAccountToken()
  }
  self.bRoundRunning = true
  self:ContinueRound()
  return true
end

function ServerDirScheduler:StopRound()
  if self.bRoundRunning then
    self.generation = self.generation + 1
  end
  self.bRoundRunning = false
  self.queue = {}
  self.roundResult = nil
  self.elapsed = 0
  if nil ~= self.pending and self.pending.kind == "display" then
    self.pending.cancelled = true
  end
end

function ServerDirScheduler:ContinueRound()
  while self.bRoundRunning and self.pending == nil do
    if self:IsBlocked() then
      self:StopRound()
      return
    end
    if 0 == #self.queue then
      self:FinishDisplayRound()
      return
    end
    local region = table.remove(self.queue, 1)
    if not self:Send(region, "display") then
      self:RecordDisplayResult(region, nil)
      self.owner:OnDisplayRegionReceived(region, nil)
    end
  end
end

function ServerDirScheduler:RecordDisplayResult(region, records)
  local result = self.roundResult
  if nil == result or nil ~= result.regions[region] then
    return
  end
  local success = type(records) == "table"
  result.regions[region] = success and "success" or "failed"
  local key = success and "succeeded" or "failed"
  result[key] = result[key] + 1
end

function ServerDirScheduler:FinishDisplayRound()
  local result = self.roundResult
  self:StopRound()
  self.lastRoundResult = result
  if nil ~= result then
    self.owner:OnDisplayRoundFinished(result)
  end
end

function ServerDirScheduler:BeginLogin(region, bWithConnect, target)
  if self.loginRequest ~= nil then
    self.loginRequest.bWithConnect = bWithConnect
    return
  end
  self.bBlockedByConnection = false
  self:StopRound()
  self.loginRequest = target or {}
  self.loginRequest.bWithConnect, self.loginRequest.region = bWithConnect, region
  self:ContinueLogin()
end

function ServerDirScheduler:ContinueLogin()
  if self.loginRequest ~= nil and nil == self.pending then
    local region = self.loginRequest.region
    if not self:Send(region, "login") then
      self:FinishLogin(region, nil)
    end
  end
end

function ServerDirScheduler:IsLoginPending()
  return self.loginRequest ~= nil
end

function ServerDirScheduler:InvalidateLoginDirRequest()
  self.loginRequest = nil
  if nil ~= self.pending and self.pending.kind == "login" then
    self.pending.cancelled = true
  end
end

function ServerDirScheduler:FinishLogin(region, records, rawRecords, errorCode)
  local request = self.loginRequest
  self.loginRequest = nil
  self.elapsed = 0
  self.owner:OnLoginDirReceived(region, records, request, rawRecords, errorCode)
end

function ServerDirScheduler:OnConnectionStarted()
  self.bBlockedByConnection = true
  self:StopRound()
end

function ServerDirScheduler:OnConnectionDown()
  self.bBlockedByConnection = false
  self.elapsed = 0
end

function ServerDirScheduler:OnResponse(records, trackMessage, rawRecords, errorCode)
  local pending = self.pending
  if nil == pending then
    _SP.Logger.LogWarn("[LoginProcedure] discard Dir response without pending request")
    return
  end
  self.pending = nil
  local current = self:IsRequestCurrent(pending)
  if current then
    pending.dirFinished = true
    pending.records = records
    pending.trackMessage = trackMessage or "Dir request failed"
    pending.recommendId = self.owner.RecommendWorldId
    self:CacheRequest(pending)
  end
  if not current then
    _SP.Logger.LogWarn("[LoginProcedure] discard cancelled/expired Dir response, region=" .. tostring(pending.region))
    if pending.kind == "login" and nil ~= pending.loginRequest and pending.loginRequest == self.loginRequest then
      self.owner:AbortSelectFailure(self.owner.SelectFailure.TargetLookupFailed)
    end
  elseif pending.kind == "login" then
    self:FinishLogin(pending.region, records, rawRecords, errorCode)
  elseif self.bRoundRunning and pending.generation == self.generation then
    self:RecordDisplayResult(pending.region, records)
    self.owner:OnDisplayRegionReceived(pending.region, records)
  else
    _SP.Logger.LogWarn("[LoginProcedure] discard Dir callback for old round, region=" .. tostring(pending.region))
  end
  self:ContinueLogin()
  self:ContinueRound()
end

local function FilterRecords(serverInfoList)
  local result = {}
  local packType = _SP.CPPUtil.GetPackageType()
  local version = _SP.SPUtil.split(_SP.CPPUtil.GetLastestVersion(), ".", true)
  for _, v in pairs(serverInfoList or {}) do
    local branch = v.branch ~= nil and v.branch ~= "" and _SP.SPUtil.split(v.branch, ".", true) or {}
    if #branch < 1 then
      _SP.SPUtil.print_a(v, "============>Dir server_info record is error")
    else
      if #version >= 2 and version[1] == branch[1] and version[2] == branch[2] and packType == v.tag then
        table.insert(result, v)
      end
      if _SP.IsShipping == false then
        local envValid, branchValid = false, false
        for _, filterEnv in pairs(_SP.CPPUtil.GetServerFilterEnvs()) do
          if filterEnv == v.tag then
            envValid = true
            break
          end
        end
        for _, filterBranch in pairs(_SP.CPPUtil.GetServerFilterBranches()) do
          local splited = _SP.SPUtil.split(filterBranch, ".", true)
          if #splited >= 2 and splited[1] == branch[1] and splited[2] == branch[2] then
            branchValid = true
            break
          end
        end
        if envValid and branchValid then
          table.insert(result, v)
        end
      end
    end
  end
  local order = {}
  for i, v in ipairs(result) do
    order[v] = i
  end
  table.sort(result, function(a, b)
    local pa, pb = tonumber(a.private) or 0, tonumber(b.private) or 0
    if pa ~= pb then
      return pa < pb
    end
    return order[a] < order[b]
  end)
  return result
end

local function BuildServerInfoTrack(records, recommendId)
  local list = {}
  for _, record in ipairs(records) do
    local addr = record.addr or record.addrs and record.addrs[1] or {}
    table.insert(list, {
      server = tostring(record.world_id),
      ip_address = tostring(addr.ip or ""),
      is_rec = nil ~= recommendId and tostring(record.world_id) == tostring(recommendId) and "1" or "0"
    })
  end
  return list
end

function ServerDirScheduler:IsRequestCurrent(request)
  local manager = _SP.VersionUpdateManager
  if request.cancelled or request.trackEpoch ~= self.trackEpoch or nil == manager then
    return false
  end
  local data = manager:GetServerSelectionData()
  return data.catalogGeneration == request.catalogGeneration and (not _SP.GEnv.AuthRequired or data:IsAccountTokenCurrent(request.accountToken))
end

function ServerDirScheduler:CreateRequest(region, kind, url)
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  local request = {
    kind = kind,
    region = region,
    generation = self.generation,
    elapsed = 0,
    accountToken = _SP.GEnv.AuthRequired and data:GetAccountToken() or nil,
    catalogGeneration = data.catalogGeneration,
    trackEpoch = self.trackEpoch,
    probeElapsed = 0,
    probeStartedAt = os.time(),
    probeFinished = false,
    ping = "",
    loginRequest = "login" == kind and self.loginRequest or nil
  }
  table.insert(self.trackRequests, request)
  local probe = UE and UE.USPHttpProbeLibrary
  if nil == probe then
    _SP.Logger.LogWarn("[LoginProcedure] Dir probe unavailable, region=" .. tostring(region))
    self:OnRequestProbed(request, false, 0)
  else
    local targets = setmetatable({scheduler = self, request = request}, PROBE_WEAK_VALUES)
    probe.Probe(url, DIR_PROBE_TIMEOUT_SECONDS, function(_, responded, milliseconds)
      local scheduler, trackedRequest = targets.scheduler, targets.request
      if scheduler and trackedRequest then
        scheduler:OnRequestProbed(trackedRequest, responded, milliseconds)
      end
    end)
  end
  return request
end

function ServerDirScheduler:OnRequestProbed(request, responded, milliseconds)
  if request.trackCancelled or request.probeFinished or not self:IsRequestCurrent(request) then
    return
  end
  request.probeFinished = true
  if responded then
    if type(milliseconds) == "number" and milliseconds == milliseconds and milliseconds >= 0 and milliseconds ~= math.huge then
      request.ping = tostring(milliseconds)
    else
      _SP.Logger.LogWarn("[LoginProcedure] invalid Dir probe milliseconds, region=" .. tostring(request.region))
    end
  end
  if request.dirFinished and request.records ~= nil then
    self.owner.LastDirProbePing = request.ping
  end
end

function ServerDirScheduler:CacheRequest(request)
  if request.trackCancelled then
    return
  end
  if request.records ~= nil then
    request.serverInfoTrack = BuildServerInfoTrack(request.records, request.recommendId)
  end
  self.cachedTrackRequests[request.region] = request
  if request.records == nil or request.probeFinished then
    self.owner.LastDirProbePing = request.ping
  end
end

function ServerDirScheduler:ReportCachedRequests()
  for region, request in pairs(self.cachedTrackRequests) do
    if self:IsRequestCurrent(request) then
      local serverInfo = request.serverInfoTrack
      if nil ~= serverInfo then
        for _, item in ipairs(serverInfo) do
          item.ping = request.ping
        end
        serverInfo = json.encode(serverInfo, {indent = false})
      end
      _SP.TrackSystem:ActiveAppLifecycleTrack({
        result = nil ~= request.records and 0 or 1,
        message = nil ~= request.records and "" or request.trackMessage,
        server_info = serverInfo
      }, 165)
    else
      self.cachedTrackRequests[region] = nil
    end
  end
end

function ServerDirScheduler:TickRequestTracks(delta)
  for i = #self.trackRequests, 1, -1 do
    local request = self.trackRequests[i]
    if request.dirFinished and request.probeFinished or not self:IsRequestCurrent(request) then
      table.remove(self.trackRequests, i)
    elseif not request.probeFinished then
      request.probeElapsed = request.probeElapsed + delta
      if request.probeElapsed >= DIR_PROBE_WATCHDOG_SECONDS or os.time() - request.probeStartedAt >= DIR_PROBE_WATCHDOG_SECONDS then
        _SP.Logger.LogWarn("[LoginProcedure] Dir probe timeout, region=" .. tostring(request.region))
        self:OnRequestProbed(request, false, 0)
      end
    end
  end
end

function ServerDirScheduler:OnSetDirCfgCallback(errorCode)
  local pending = self.pending
  if nil == pending then
    _SP.Logger.LogWarn("[LoginProcedure] discard Dir callback without pending request")
    return
  end
  if not self:IsRequestCurrent(pending) then
    self:OnResponse(nil)
    return
  end
  local records, rawRecords, message = nil, nil, ""
  if errorCode then
    _SP.Logger.Log("[LoginProcedure] ServerDirScheduler:OnSetDirCfgCallback region=" .. tostring(pending.region) .. ", errorCode = " .. tostring(errorCode))
    message = _SP.MultiLanguageManager:GetLanguageTransData(errorCode)
  else
    local payload = _SP.NetWork.ConnectObj:GetServerInfo()
    local data
    if pending.kind == "display" and "" == payload then
      _SP.Logger.LogWarn("[LoginProcedure] Dir display success with empty plugin payload, region=" .. tostring(pending.region))
      data = {
        server_info = {}
      }
    else
      data = json.decode(payload or "")
    end
    if type(data) == "table" and type(data.server_info) == "table" then
      _SP.SPUtil.print_a(data.server_info, "============>Dir server_info region=" .. tostring(pending.region))
      rawRecords = data.server_info
      records = _SP.GEnv.AuthRequired and FilterRecords(rawRecords) or rawRecords
    else
      _SP.Logger.LogWarn("[LoginProcedure] ServerDirScheduler:OnSetDirCfgCallback invalid Dir content, region=" .. tostring(pending.region))
      message = "invalid Dir content"
    end
  end
  self:OnResponse(records, message, rawRecords, errorCode)
end

local function UrlEncodeDirParam(value)
  if nil == value then
    return ""
  end
  return (tostring(value):gsub("([^%w%-_%.~])", function(c)
    return string.format("%%%02X", string.byte(c))
  end))
end

local function AppendDirParam(params, key, value)
  if nil == value or "" == value then
    return
  end
  table.insert(params, key .. "=" .. UrlEncodeDirParam(value))
end

function ServerDirScheduler:BuildLogURL(domain, authenticInfo, tag, branch, version, authVer, skipAuth)
  local params = {}
  if authenticInfo and authenticInfo.AppID ~= nil and authenticInfo.AppID ~= "" and nil ~= authenticInfo.ChannelName and "" ~= authenticInfo.ChannelName and nil ~= authenticInfo.HeiToken and "" ~= authenticInfo.HeiToken and nil ~= authenticInfo.ChannelToken and "" ~= authenticInfo.ChannelToken then
    AppendDirParam(params, "app_id", authenticInfo.AppID)
    AppendDirParam(params, "channel_name", authenticInfo.ChannelName)
    AppendDirParam(params, "hei_token", self.owner:MaskToken(authenticInfo.HeiToken))
    AppendDirParam(params, "channel_token", self.owner:MaskToken(authenticInfo.ChannelToken))
  end
  AppendDirParam(params, "sTag", tag)
  AppendDirParam(params, "sBranch", branch)
  AppendDirParam(params, "version", version)
  AppendDirParam(params, "auth_ver", authVer)
  if skipAuth then
    AppendDirParam(params, "skip_auth", "1")
  end
  if #params <= 0 then
    return domain
  end
  return domain .. "?" .. table.concat(params, "&")
end

function ServerDirScheduler:Send(region, kind)
  if self.pending ~= nil then
    _SP.Logger.LogWarn("[LoginProcedure] refuse overlapping Dir request, region=" .. tostring(region))
    return false
  end
  local NetConnector = UE.FNetExtension.GetNetCommon_CPP(_SP.GetWorld())
  if not NetConnector then
    _SP.Logger.Log("[LoginProcedure] ServerDirScheduler:Send, NetConnector is nil")
    return false
  end
  local Domain = _SP.CPPUtil.GetServerUrl(region)
  if type(Domain) ~= "string" or "" == Domain then
    _SP.Logger.LogWarn("[LoginProcedure] invalid Dir URL, region=" .. tostring(region) .. ", detail=" .. tostring(Domain))
    return false
  end
  local Config = _SP.NetWork.ConnectObj.Config
  if not _SP.GEnv.AuthRequired then
    NetConnector:Empty_CPP()
    self.pending = self:CreateRequest(region, kind, Domain)
    _SP.Logger.LogFormat("[LoginProcedure] ServerDirScheduler:Send region=%s final Dir URL before SetDirCfg_CPP: %s", region, Domain)
    NetConnector:SetDirCfg_CPP(Domain, "")
    self:InitConnector(NetConnector, Config)
    return true
  end
  local verStr = _SP.CPPUtil.GetLastestVersion()
  local version = _SP.SPUtil.split(verStr, ".", true)
  local tag = _SP.CPPUtil.GetPackageType()
  local Branch = version[1] .. "." .. version[2]
  local AuthenticInfo = _SP.VersionUpdateManager.AuthenticInfo
  local iPrivate = 0
  if not _SP.IsShipping then
    local ServerName = _SP.CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "ServerName")
    if "" ~= ServerName and nil ~= ServerName then
      iPrivate = -1
    end
    local tmpVer = _SP.CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "TestBackupServerVersion")
    if "" ~= tmpVer and nil ~= tmpVer then
      verStr = tmpVer
    end
  end
  if _SP.IsEditor then
    verStr = ""
  end
  NetConnector:Empty_CPP()
  self.pending = self:CreateRequest(region, kind, Domain)
  local authVer = AuthenticInfo.Version
  _SP.Logger.LogFormat("[LoginProcedure] ServerDirScheduler:Send region=%s final Dir URL before SetDirCfg_CPP: %s", region, self:BuildLogURL(Domain, AuthenticInfo, tag, Branch, verStr, authVer))
  NetConnector:SetDirCfg_CPP(Domain, "", tag, Branch, AuthenticInfo.AppID, AuthenticInfo.ChannelName, AuthenticInfo.ChannelToken, AuthenticInfo.HeiToken, iPrivate, verStr, authVer)
  self:InitConnector(NetConnector, Config)
  return true
end

function ServerDirScheduler:InitConnector(NetConnector, Config)
  NetConnector:Init_CPP(Config.Timeout, Config.EncryptType, Config.LoopInterval, Config.ClearBuffWhenReconnect, Config.MaxMsgPkgSize, Config.MaxSendBuffLen, Config.MaxRecvBuffLen, Config.HeartBeatOverSecond, Config.DisconnectOverSecond, Config.Wait1OverSecond, Config.ReconnectOverSecond, Config.ReconnectFailMaxCnt)
end

return ServerDirScheduler
