local RegionLatencyProbe = {}
RegionLatencyProbe.HttpCacheSeconds = 30
local HTTP_TIMEOUT_SECONDS = 5
local ICMP_MAX_CONCURRENT = 8
local ICMP_TIMEOUT_SECONDS = 1
local ICMP_CACHE_SECONDS = 30
local PROBE_WEAK_VALUES = {__mode = "v"}

function RegionLatencyProbe:OnInitialize()
  self.httpPending = 0
  self.httpGeneration = (self.httpGeneration or 0) + 1
  self.httpTargets = {}
  self.httpElapsed = 0
  self.networkPollElapsed = 0
  self.httpRoundTime = nil
  self.icmpRunning = 0
  self.icmpQueue = {}
  self.icmpRequests = {}
  self.icmpRoundTime = nil
  self.icmpResults = {}
end

function RegionLatencyProbe:OnUnInitialize()
  self.httpGeneration = (self.httpGeneration or 0) + 1
  self.httpTargets = {}
  self.httpPending = 0
  self.httpRoundTime = nil
  self.icmpQueue = {}
  self.icmpRequests = {}
  self.icmpRunning = 0
  self.icmpRoundTime = nil
end

function RegionLatencyProbe:StartHttpProbe(force)
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  local now = os.time()
  local networkType = UE.UVersionUpdateExt.Get():Dolphin_GetNetworkType()
  local sameScope = rawequal(self.httpCatalogSource, data.instanceKey) and self.httpCatalogGeneration == data.catalogGeneration and self.httpNetworkType == networkType
  if not force and sameScope then
    if self.httpPending > 0 then
      return false
    end
    if self.httpRoundTime ~= nil and now >= self.httpRoundTime and now - self.httpRoundTime < self.HttpCacheSeconds and self.httpDataRevision == data.latencyRevision then
      return false
    end
  end
  self.httpGeneration = (self.httpGeneration or 0) + 1
  self.httpCatalogSource = data.instanceKey
  self.httpCatalogGeneration = data.catalogGeneration
  self.httpNetworkType = networkType
  self.httpRoundTime = now
  self.httpElapsed = 0
  self.httpTargets = {}
  self.httpPending = 0
  data:ResetRegionProbes()
  local probe = UE.USPHttpProbeLibrary
  if nil == probe then
    _SP.Logger.LogWarn("[ServerSelection] RegionLatencyProbe:StartHttpProbe USPHttpProbeLibrary unavailable")
    for _, region in ipairs(data:GetRegions()) do
      local token = data:BeginRegionProbe(region)
      if nil ~= token then
        data:ApplyRegionProbe(token, "failed")
      end
    end
    self.httpDataRevision = data.latencyRevision
    return false
  end
  local targets = {}
  for _, region in ipairs(data:GetRegions()) do
    local url = _SP.CPPUtil.GetServerUrl(region)
    local token = data:BeginRegionProbe(region)
    if nil ~= token then
      if type(url) == "string" and "" ~= url then
        local target = {
          region = region,
          url = url,
          token = token,
          generation = self.httpGeneration
        }
        self.httpTargets[region] = target
        table.insert(targets, target)
      else
        _SP.Logger.LogWarn("[ServerSelection] invalid probe URL, region=" .. region .. ", detail=" .. tostring(url))
        data:ApplyRegionProbe(token, "failed")
      end
    end
  end
  self.httpPending = #targets
  self.httpDataRevision = data.latencyRevision
  _SP.Logger.Log("[ServerSelection] RegionLatencyProbe:StartHttpProbe count=" .. #targets)
  for _, target in ipairs(targets) do
    local targets = setmetatable({owner = self, request = target}, PROBE_WEAK_VALUES)
    probe.Probe(target.url, HTTP_TIMEOUT_SECONDS, function(_, bResponded, milliseconds)
      local owner, trackedTarget = targets.owner, targets.request
      if owner and trackedTarget then
        owner:OnHttpProbed(trackedTarget, bResponded, milliseconds, not bResponded and "native_failure" or nil)
      end
    end)
  end
  return #targets > 0
end

function RegionLatencyProbe:OnHttpProbed(target, bResponded, milliseconds, failureReason)
  if target.generation ~= self.httpGeneration or target.finished then
    _SP.Logger.LogWarn("[ServerSelection] discard old/duplicate HTTP probe callback, region=" .. tostring(target.region))
    return
  end
  target.finished = true
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  if bResponded then
    local accepted, reason = data:ApplyRegionProbe(target.token, "success", milliseconds)
    if not accepted and "invalid_probe" == reason then
      _SP.Logger.LogWarn("[ServerSelection] invalid probe milliseconds, region=" .. target.region .. ", ms=" .. tostring(milliseconds))
      data:ApplyRegionProbe(target.token, "failed")
      failureReason = "invalid_measurement"
    end
  else
    data:ApplyRegionProbe(target.token, "failed")
    failureReason = failureReason or "native_failure"
  end
  self.httpPending = math.max(self.httpPending - 1, 0)
  self.httpDataRevision = data.latencyRevision
  _SP.Logger.Log(string.format("[ServerSelection] region latency %s responded=%s ms=%s reason=%s", target.region, tostring(bResponded), tostring(milliseconds), failureReason or ""))
end

function RegionLatencyProbe:Tick(delta)
  if self.httpRoundTime == nil then
    return
  end
  local restarted = false
  self.networkPollElapsed = self.networkPollElapsed + delta
  if self.networkPollElapsed >= 1 then
    self.networkPollElapsed = 0
    local networkType = UE.UVersionUpdateExt.Get():Dolphin_GetNetworkType()
    if networkType ~= self.httpNetworkType then
      _SP.Logger.Log("[ServerSelection] network type changed, refresh HTTP probes")
      self:StartHttpProbe(true)
      restarted = true
    end
  end
  if self.httpPending > 0 and not restarted then
    self.httpElapsed = self.httpElapsed + delta
    if self.httpElapsed >= HTTP_TIMEOUT_SECONDS + 1 or os.time() - self.httpRoundTime >= HTTP_TIMEOUT_SECONDS + 1 then
      for _, target in pairs(self.httpTargets) do
        if not target.finished then
          self:OnHttpProbed(target, false, 0, "watchdog_timeout")
        end
      end
    end
  end
end

function RegionLatencyProbe:RefreshIcmp(force)
  local manager = _SP.VersionUpdateManager
  if not manager.RegionUtil:IsOverseaPkg() then
    return false
  end
  local now = os.time()
  if not force and self.icmpRoundTime ~= nil and now - self.icmpRoundTime < ICMP_CACHE_SECONDS then
    return false
  end
  self.icmpRoundTime = now
  self.icmpResults = {}
  self.icmpQueue = {}
  for _, target in ipairs(manager:GetServerSelectionData():GetProbeTargets()) do
    self.icmpResults[target.region] = {state = "loading"}
    table.insert(self.icmpQueue, {
      region = target.region,
      host = target.host,
      roundTime = now
    })
  end
  self:ContinueIcmp()
  return true
end

function RegionLatencyProbe:ContinueIcmp()
  while self.icmpRunning < ICMP_MAX_CONCURRENT and #self.icmpQueue > 0 do
    local probe = table.remove(self.icmpQueue, 1)
    self.icmpRunning = self.icmpRunning + 1
    self.icmpRequests[probe] = true
    local icmp = UE.USPIcmpLibrary
    if nil ~= icmp then
      local targets = setmetatable({owner = self, request = probe}, PROBE_WEAK_VALUES)
      icmp.Echo(probe.host, ICMP_TIMEOUT_SECONDS, function(_, status, milliseconds)
        local owner, trackedProbe = targets.owner, targets.request
        if owner and trackedProbe then
          owner:OnIcmpResult(trackedProbe, status, milliseconds)
        end
      end)
    else
      _SP.Logger.LogWarn("[ServerSelection] RegionLatencyProbe:ContinueIcmp USPIcmpLibrary unavailable")
      self:OnIcmpResult(probe, "Failed", 0)
    end
  end
end

function RegionLatencyProbe:OnIcmpResult(probe, status, milliseconds)
  if self.icmpRequests[probe] == nil then
    return
  end
  self.icmpRequests[probe] = nil
  self.icmpRunning = math.max(self.icmpRunning - 1, 0)
  if probe.roundTime == self.icmpRoundTime then
    local result = {state = "failed"}
    if "Success" == status then
      result = {state = "success", milliseconds = milliseconds}
    elseif "Timeout" == status then
      result = {state = "timeout"}
    end
    self.icmpResults[probe.region] = result
  end
  self:ContinueIcmp()
end

function RegionLatencyProbe:GetIcmpLatency(region)
  local result = self.icmpResults[region]
  if nil == result then
    return {
      state = "unrequested"
    }
  end
  return {
    state = result.state,
    milliseconds = result.milliseconds
  }
end

return RegionLatencyProbe
