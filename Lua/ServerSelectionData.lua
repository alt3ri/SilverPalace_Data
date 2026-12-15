local ServerSelectionData = {}
ServerSelectionData.__index = ServerSelectionData
local json = require("Util/Json/dkjson")
local MAX_ID_BYTES = 128
local MAX_IDS = 256
local MAX_RAW_BYTES = MAX_IDS * (MAX_ID_BYTES + 1)
local UNSAFE_NUMBER = 9007199254740992
ServerSelectionData.MAX_IDS = MAX_IDS
ServerSelectionData.DirState = {
  Pending = "pending",
  Available = "available",
  Maintenance = "maintenance",
  Unavailable = "unavailable"
}
local DirState = ServerSelectionData.DirState
ServerSelectionData.RoleState = {
  Known = "known",
  Absent = "absent",
  Unknown = "unknown",
  Missing = "missing",
  Invalid = "invalid"
}
local RoleState = ServerSelectionData.RoleState
ServerSelectionData.RoleQueryState = {
  Unrequested = "unrequested",
  Loading = "loading",
  Success = "success",
  Partial = "partial",
  Failed = "failed"
}
local RoleQueryState = ServerSelectionData.RoleQueryState
ServerSelectionData.DirResult = {Success = "success", Failed = "failed"}
local DirResult = ServerSelectionData.DirResult
ServerSelectionData.RegionOrder = require("Global/GlobalSystem/VersionSystem/RegionUtil").RegionOrder

local function Trim(text)
  local first = text:find("%S")
  if nil == first then
    return ""
  end
  local last = #text
  while text:find("^%s", last) do
    last = last - 1
  end
  return text:sub(first, last)
end

local function NormalizeId(value)
  local valueType = type(value)
  if "number" == valueType then
    if value ~= value or value < 0 or value >= UNSAFE_NUMBER then
      return nil
    end
    local integer = math.tointeger(value)
    if nil == integer then
      return nil
    end
    return string.format("%d", integer)
  elseif "string" == valueType then
    if #value > MAX_RAW_BYTES then
      return nil
    end
    local id = Trim(value)
    if "" == id or #id > MAX_ID_BYTES or id:find("[%s%c,%[%]{}\"]") then
      return nil
    end
    return id
  end
  return nil
end

ServerSelectionData.NormalizeId = NormalizeId

local function ReadArray(value)
  local meta = getmetatable(value)
  if nil ~= meta and (type(meta) ~= "table" or not rawequal(rawget(meta, "__jsontype"), "array")) then
    return nil
  end
  local count = 0
  for key in next, value, nil, nil do
    if math.type(key) ~= "integer" or key < 1 then
      return nil
    end
    count = count + 1
    if count > MAX_IDS then
      return nil
    end
  end
  local items = {}
  for index = 1, count do
    local item = rawget(value, index)
    if nil == item then
      return nil
    end
    items[index] = item
  end
  return items
end

local function MakeParseResult(state, ids)
  return {
    state = state,
    ids = ids or {}
  }
end

local function ReadStringItems(raw)
  if #raw > MAX_RAW_BYTES then
    return nil
  end
  local text = Trim(raw)
  if "" == text then
    return {}
  end
  local first = text:sub(1, 1)
  if "[" == first or "{" == first or "\"" == first or "null" == text or "true" == text or "false" == text then
    local ok, decoded, nextPos = pcall(json.decode, text, 1, json.null)
    if not ok or nil == decoded or type(nextPos) ~= "number" or not text:find("^%s*$", nextPos) then
      return nil
    end
    local decodedType = type(decoded)
    if "table" == decodedType then
      return ReadArray(decoded)
    elseif "string" == decodedType or "number" == decodedType then
      return {decoded}
    end
    return nil
  end
  if text:find(",", 1, true) then
    local items = {}
    for part in (text .. ","):gmatch("(.-),") do
      if #items >= MAX_IDS then
        return nil
      end
      table.insert(items, part)
    end
    return items
  end
  return {text}
end

function ServerSelectionData.ParseIds(raw)
  if rawequal(raw, nil) then
    return MakeParseResult("missing")
  end
  local rawType = type(raw)
  local items
  if "number" == rawType then
    items = {raw}
  elseif "string" == rawType then
    items = ReadStringItems(raw)
  elseif "table" == rawType then
    items = ReadArray(raw)
  end
  if nil == items then
    return MakeParseResult("invalid")
  end
  if 0 == #items then
    return MakeParseResult("empty")
  end
  local ids, seen = {}, {}
  for _, item in ipairs(items) do
    local id = NormalizeId(item)
    if nil == id then
      return MakeParseResult("invalid")
    end
    if not seen[id] then
      seen[id] = true
      table.insert(ids, id)
    end
  end
  return MakeParseResult("valid", ids)
end

function ServerSelectionData.New()
  local self = setmetatable({}, ServerSelectionData)
  self.instanceKey = {}
  self.accountGeneration = 0
  self.catalogGeneration = 0
  self.sdkUid = nil
  self.sdkRecommend = MakeParseResult("missing")
  self.whitelist = MakeParseResult("missing")
  self:ClearCatalog()
  self:ClearRoles()
  return self
end

function ServerSelectionData:SetAccount(uid, serverIdRaw, whiteListRaw)
  local recommend = ServerSelectionData.ParseIds(serverIdRaw)
  local whitelist = ServerSelectionData.ParseIds(whiteListRaw)
  self.accountGeneration = self.accountGeneration + 1
  self.sdkUid = type(uid) == "string" and uid or nil
  self.sdkRecommend = recommend
  self.whitelist = whitelist
  self.sdkRoleRecords = nil
  self.sdkRoleServerIds = nil
  self:ClearRoles()
  _SP.Logger.Log(string.format("[ServerSelection] SetAccount recommend=%s(%d) whitelist=%s(%d)", recommend.state, #recommend.ids, whitelist.state, #whitelist.ids))
end

function ServerSelectionData:ResetAccount()
  self.accountGeneration = self.accountGeneration + 1
  self.sdkUid = nil
  self.sdkRecommend = MakeParseResult("missing")
  self.whitelist = MakeParseResult("missing")
  self.sdkRoleRecords = nil
  self.sdkRoleServerIds = nil
  self:ClearRoles()
end

function ServerSelectionData:GetAccountToken()
  return {
    source = self.instanceKey,
    accountGeneration = self.accountGeneration
  }
end

function ServerSelectionData:IsAccountTokenCurrent(token)
  return type(token) == "table" and rawequal(rawget(token, "source"), self.instanceKey) and rawget(token, "accountGeneration") == self.accountGeneration
end

function ServerSelectionData:GetSdkRecommendIds()
  if self.sdkRecommend.state ~= "valid" then
    return {}
  end
  return {
    table.unpack(self.sdkRecommend.ids)
  }
end

function ServerSelectionData:GetWhitelistState()
  return self.whitelist.state, #self.whitelist.ids
end

local function WhitelistContains(whitelist, ...)
  if whitelist.state ~= "valid" then
    return false
  end
  for i = 1, select("#", ...) do
    local key = NormalizeId((select(i, ...)))
    if nil ~= key then
      for _, allowed in ipairs(whitelist.ids) do
        if allowed == key then
          return true
        end
      end
    end
  end
  return false
end

function ServerSelectionData:IsServerWhitelisted(serverId, serverName)
  if nil == serverName then
    local entry = self:GetEntry(serverId)
    if nil ~= entry then
      return WhitelistContains(self.whitelist, entry.dir and entry.dir.name, entry.displayName, entry.serverId)
    end
  end
  return WhitelistContains(self.whitelist, serverName, serverId)
end

function ServerSelectionData:ClearCatalog()
  self.regions = {}
  self.regionSet = {}
  self.regionHosts = {}
  self.entries = {}
  self.byId = {}
  self.dirResult = {}
  self.latency = {}
  self.latencyRevision = (self.latencyRevision or 0) + 1
  self.probeSeq = {}
  self.latencyOrder = {}
  self.bLatencyOrderFrozen = false
end

local function ParseHost(url)
  if type(url) ~= "string" then
    return nil
  end
  return url:match("^%a[%w+%.%-]*://([^/:%?#]+)")
end

function ServerSelectionData:UpdateCatalog(urlMap, regions)
  self:ClearCatalog()
  self.catalogGeneration = self.catalogGeneration + 1
  for _, region in ipairs(regions or {}) do
    local regionInfo = type(urlMap) == "table" and urlMap[region] or nil
    if not self.regionSet[region] then
      self.regionSet[region] = true
      table.insert(self.regions, region)
    end
    if type(regionInfo) == "table" then
      self.regionHosts[region] = ParseHost(regionInfo.ServerUrl)
      for _, world in ipairs("table" == type(regionInfo.worlds) and regionInfo.worlds or {}) do
        local id = type(world) == "table" and NormalizeId(world.world) or nil
        if nil ~= id and nil == self.byId[id] then
          local entry = {
            serverId = id,
            region = region,
            displayName = type(world.name) == "string" and world.name or nil,
            source = "url",
            dirState = DirState.Pending,
            dir = nil
          }
          self.byId[id] = entry
          table.insert(self.entries, entry)
        end
      end
    end
  end
  self:ClearRoles()
  self:ReplaySdkRoles()
  _SP.Logger.Log(string.format("[ServerSelection] UpdateCatalog regions=%d servers=%d generation=%d", #self.regions, #self.entries, self.catalogGeneration))
end

function ServerSelectionData:GetRegions()
  return {
    table.unpack(self.regions)
  }
end

function ServerSelectionData:HasRegion(region)
  return self.regionSet[region] == true
end

function ServerSelectionData:ResetDirStates()
  for i = #self.entries, 1, -1 do
    local entry = self.entries[i]
    if entry.source == "dir" then
      self.byId[entry.serverId] = nil
      table.remove(self.entries, i)
    else
      entry.dirState = DirState.Pending
      entry.dir = nil
    end
  end
  self.dirResult = {}
end

local function DirStateOfRecord(record)
  return 1 == record.status and DirState.Available or DirState.Maintenance
end

function ServerSelectionData:ApplyDirRegion(region, records, allowDirOnly)
  if not self.regionSet[region] then
    return false
  end
  if type(records) == "table" or true ~= allowDirOnly then
    for i = #self.entries, 1, -1 do
      local entry = self.entries[i]
      if entry.source == "dir" and entry.region == region then
        self.byId[entry.serverId] = nil
        table.remove(self.entries, i)
      end
    end
  end
  local matched = {}
  if type(records) == "table" then
    for _, record in ipairs(records) do
      local id = type(record) == "table" and NormalizeId(record.world_id) or nil
      local entry = nil ~= id and self.byId[id] or nil
      if nil == entry and nil ~= id and true == allowDirOnly then
        entry = {
          serverId = id,
          region = region,
          displayName = type(record.name) == "string" and record.name or id,
          source = "dir"
        }
        self.byId[id] = entry
        table.insert(self.entries, entry)
      end
      if nil ~= entry and entry.region == region and nil == matched[id] then
        matched[id] = record
      end
    end
  end
  for _, entry in ipairs(self.entries) do
    if entry.region == region then
      local record = matched[entry.serverId]
      entry.dir = record
      entry.dirState = nil ~= record and DirStateOfRecord(record) or DirState.Unavailable
    end
  end
  self.dirResult[region] = type(records) == "table" and DirResult.Success or DirResult.Failed
  if true == allowDirOnly then
    self:ReplaySdkRoles()
  end
  return true
end

function ServerSelectionData:GetDirResult(region)
  return self.dirResult[region]
end

function ServerSelectionData:GetEntries()
  return {
    table.unpack(self.entries)
  }
end

function ServerSelectionData:GetEntry(serverId)
  local id = NormalizeId(serverId)
  return nil ~= id and self.byId[id] or nil
end

function ServerSelectionData:GetOptions(policy)
  if type(policy) ~= "table" or "table" ~= type(policy.eligibleIds) then
    return nil, "policy_missing"
  end
  local eligible = {}
  for _, id in ipairs(policy.eligibleIds) do
    local normalized = NormalizeId(id)
    if nil ~= normalized then
      eligible[normalized] = true
    end
  end
  local whitelistRequired = true == policy.whitelistRequired
  local options, anyEnter = {}, false
  for _, entry in ipairs(self:GetEntries()) do
    local canEnter = true == eligible[entry.serverId] and (not whitelistRequired or self:IsServerWhitelisted(entry.serverId))
    anyEnter = anyEnter or canEnter
    table.insert(options, {
      serverId = entry.serverId,
      region = entry.region,
      displayName = entry.displayName,
      dirState = entry.dirState,
      canEnter = canEnter,
      latency = self:GetRegionLatency(entry.region),
      role = self:GetRole(entry.serverId)
    })
  end
  if not anyEnter then
    return options, true == policy.whitelistRequired and self.whitelist.state ~= "valid" and "not_authorized" or "no_eligible_server"
  end
  return options, nil
end

function ServerSelectionData:ChooseRecommendation(policy)
  local options, reason = self:GetOptions(policy)
  if nil == options then
    return nil, reason
  end
  local eligible, byId, regionMs = {}, {}, {}
  local maxPingMs = type(policy.maxPingMs) == "number" and policy.maxPingMs or 460
  local loading = false
  for _, option in ipairs(options) do
    if option.canEnter and option.dirState ~= DirState.Unavailable and option.dirState ~= DirState.Maintenance then
      table.insert(eligible, option)
      byId[option.serverId] = option
      local latency = option.latency
      loading = loading or latency.state == "loading"
      if latency.state == "success" and "number" == type(latency.milliseconds) and latency.milliseconds > 0 and maxPingMs >= latency.milliseconds then
        regionMs[option.region] = latency.milliseconds
      end
    end
  end
  local bestRegion, bestMs, tied = nil, nil, false
  for _, region in ipairs(self.regions) do
    local ms = regionMs[region]
    if nil ~= ms then
      if nil == bestMs or bestMs > ms then
        bestRegion, bestMs, tied = region, ms, false
      elseif ms == bestMs then
        tied = true
      end
    end
  end
  if not loading and nil ~= bestRegion and not tied then
    for _, option in ipairs(eligible) do
      if option.region == bestRegion then
        return option.serverId, "ping"
      end
    end
  end
  for _, id in ipairs(self:GetSdkRecommendIds()) do
    if nil ~= byId[id] then
      return id, "region"
    end
  end
  for _, option in ipairs(eligible) do
    if option.region == policy.currentRegion then
      return option.serverId, "region"
    end
  end
  if nil ~= eligible[1] then
    return eligible[1].serverId, "config"
  end
  return nil, reason or "no_recommendation"
end

function ServerSelectionData:MakeToken(seq, region)
  return {
    source = self.instanceKey,
    accountGeneration = self.accountGeneration,
    catalogGeneration = self.catalogGeneration,
    seq = seq,
    region = region
  }
end

function ServerSelectionData:IsTokenCurrent(token, seq)
  return type(token) == "table" and rawequal(rawget(token, "source"), self.instanceKey) and rawget(token, "accountGeneration") == self.accountGeneration and rawget(token, "catalogGeneration") == self.catalogGeneration and rawget(token, "seq") == seq
end

function ServerSelectionData:ClearRoles()
  self.roles = {}
  self.roleQueryState = RoleQueryState.Unrequested
  self.roleSeq = (self.roleSeq or 0) + 1
end

function ServerSelectionData:BeginRoleQuery()
  self.roleSeq = self.roleSeq + 1
  self.roleQueryState = RoleQueryState.Loading
  return self:MakeToken(self.roleSeq)
end

local function ReadRoleLevel(level)
  if nil == level then
    return {
      state = RoleState.Missing
    }
  end
  local integer = type(level) == "number" and level == level and math.tointeger(level) or nil
  if nil == integer or integer < 0 then
    return {
      state = RoleState.Invalid
    }
  end
  return {
    state = RoleState.Known,
    level = integer
  }
end

local function CopyRoleRecord(record)
  local result = {}
  for key, value in next, record, nil, nil do
    local valueType = type(value)
    if type(key) == "string" and ("string" == valueType or "number" == valueType or "boolean" == valueType) then
      result[key] = value
    end
  end
  return result
end

local function ReadRoleUpdatedAt(value)
  if nil == value or 0 == value then
    return nil
  end
  local integer = type(value) == "number" and value == value and value < UNSAFE_NUMBER and math.tointeger(value) or nil
  if nil == integer or integer <= 0 then
    _SP.Logger.LogWarn("[ServerSelection] invalid role UpdatedAt; excluded from activity ordering")
    return nil
  end
  return integer
end

function ServerSelectionData:ApplyRoleResult(token, records, complete)
  if not self:IsTokenCurrent(token, self.roleSeq) or self.roleQueryState ~= RoleQueryState.Loading then
    return false, "stale_role_result"
  end
  local roles, state = {}, RoleQueryState.Failed
  if not rawequal(records, nil) then
    local items = type(records) == "table" and ReadArray(records) or nil
    local partial = true ~= complete or nil == items
    local conflicted = {}
    for _, item in ipairs(items or {}) do
      local id = type(item) == "table" and NormalizeId(rawget(item, "serverId")) or nil
      if nil == id or nil == self.byId[id] then
        partial = true
      else
        local levelInfo = ReadRoleLevel(rawget(item, "level"))
        local role = CopyRoleRecord(item)
        role.state, role.level, role.ambiguous = levelInfo.state, levelInfo.level, nil
        role.serverId = id
        role.updatedAt = ReadRoleUpdatedAt(rawget(item, "updatedAt"))
        local previous = roles[id]
        if nil ~= role.updatedAt then
          if nil == previous or nil == previous.updatedAt or role.updatedAt > previous.updatedAt then
            roles[id] = role
            conflicted[id] = nil
          end
        elseif nil == previous and not conflicted[id] then
          roles[id] = role
        elseif nil == previous or nil == previous.updatedAt then
          roles[id] = nil
          conflicted[id] = true
        end
      end
    end
    for id in pairs(conflicted) do
      partial = true
      roles[id] = {
        state = RoleState.Unknown,
        ambiguous = true
      }
    end
    state = partial and RoleQueryState.Partial or RoleQueryState.Success
  end
  for _, entry in ipairs(self.entries) do
    if nil == roles[entry.serverId] then
      roles[entry.serverId] = {
        state = state == RoleQueryState.Success and RoleState.Absent or RoleState.Unknown
      }
    end
  end
  self.roles = roles
  self.roleQueryState = state
  _SP.Logger.Log("[ServerSelection] ApplyRoleResult state=" .. state)
  return true
end

function ServerSelectionData:SetSdkRoles(roleList)
  local items = nil == roleList and {} or type(roleList) == "table" and roleList or roleList:ToTable()
  local records, filtered, details = {}, 0, {}
  local serverIds = nil ~= roleList and {} or nil
  for _, role in ipairs(items) do
    local serverId = NormalizeId(role.ServerId)
    if nil ~= serverId then
      serverIds[serverId] = true
    end
    local level = role.Level
    if type(level) == "number" and level >= 0 then
      table.insert(records, {
        serverId = role.ServerId,
        level = level,
        updatedAt = ReadRoleUpdatedAt(role.UpdatedAt),
        appId = role.AppId,
        appName = role.AppName,
        serverKeyName = role.ServerKeyName,
        serverName = role.ServerName,
        roleUid = role.RoleUid,
        roleName = role.RoleName,
        headImg = role.HeadImg,
        serverType = role.ServerType,
        bindingType = role.BindingType,
        bindAt = role.BindAt,
        channelName = role.ChannelName,
        roleStatus = role.RoleStatus,
        extParams = role.ExtParams
      })
    else
      filtered = filtered + 1
    end
    table.insert(details, string.format("{ServerId=%s,RoleUid=%s,RoleName=%s,ServerType=%s,Level=%s}", tostring(role.ServerId), tostring(role.RoleUid), tostring(role.RoleName), tostring(role.ServerType), tostring(level)))
  end
  _SP.Logger.Log(string.format("[ServerSelection] SetSdkRoles listType=%s raw=%d kept=%d filteredInvalidLevel=%d roles=[%s]", type(roleList), #items, #records, filtered, table.concat(details, ",")))
  self.sdkRoleRecords = records
  self.sdkRoleServerIds = serverIds
  self:ReplaySdkRoles()
end

function ServerSelectionData:ReplaySdkRoles()
  if self.sdkRoleRecords ~= nil then
    self:ApplyRoleResult(self:BeginRoleQuery(), self.sdkRoleRecords, true)
  end
end

function ServerSelectionData:IsFirstLogin()
  if self.sdkRoleServerIds == nil then
    _SP.Logger.Log("[ServerSelection] IsFirstLogin result=nil reason=sdk_roles_not_ready")
    return nil
  end
  local hasUrlServer = false
  for _, entry in ipairs(self.entries) do
    if entry.source == "url" then
      hasUrlServer = true
      if self.sdkRoleServerIds[entry.serverId] then
        _SP.Logger.Log("[ServerSelection] IsFirstLogin result=false matchedServerId=" .. entry.serverId)
        return false
      end
    end
  end
  if not hasUrlServer then
    _SP.Logger.Log("[ServerSelection] IsFirstLogin result=nil reason=url_catalog_not_ready")
    return nil
  end
  _SP.Logger.Log("[ServerSelection] IsFirstLogin result=true reason=no_matching_role_server")
  return true
end

function ServerSelectionData:HasRole(serverId)
  return self:GetRole(serverId).state == RoleState.Known
end

function ServerSelectionData:GetRoleQueryState()
  return self.roleQueryState
end

function ServerSelectionData:GetRole(serverId)
  local role = self.roles[NormalizeId(serverId) or ""]
  if nil == role then
    return {
      state = RoleState.Unknown
    }
  end
  return CopyRoleRecord(role)
end

function ServerSelectionData:GetRecentRoleServers(localHistoryId)
  local historyId = NormalizeId(localHistoryId)
  local result = {}
  for _, entry in ipairs(self.entries) do
    local role = self:GetRole(entry.serverId)
    if role.state == RoleState.Known and role.updatedAt ~= nil then
      table.insert(result, role)
    end
  end
  table.sort(result, function(a, b)
    if a.updatedAt ~= b.updatedAt then
      return a.updatedAt > b.updatedAt
    end
    if a.serverId == historyId ~= (b.serverId == historyId) then
      return a.serverId == historyId
    end
    return a.level > b.level or a.level == b.level and a.serverId < b.serverId
  end)
  return result
end

function ServerSelectionData:GetProbeTargets()
  local targets = {}
  for _, region in ipairs(self.regions) do
    local host = self.regionHosts[region]
    if nil ~= host then
      table.insert(targets, {region = region, host = host})
    end
  end
  return targets
end

function ServerSelectionData:ResetRegionProbes()
  self.latency = {}
  self.latencyOrder = {}
  self.bLatencyOrderFrozen = false
  self.latencyRevision = (self.latencyRevision or 0) + 1
  for _, region in ipairs(self.regions) do
    self.probeSeq[region] = (self.probeSeq[region] or 0) + 1
  end
end

function ServerSelectionData:BeginRegionProbe(region)
  if not self.regionSet[region] or self.regionHosts[region] == nil then
    return nil
  end
  local seq = (self.probeSeq[region] or 0) + 1
  self.probeSeq[region] = seq
  self.latency[region] = {state = "loading"}
  self.latencyRevision = self.latencyRevision + 1
  return self:MakeToken(seq, region)
end

function ServerSelectionData:ApplyRegionProbe(token, status, milliseconds)
  local region = type(token) == "table" and rawget(token, "region") or nil
  if not (type(region) == "string" and rawequal(rawget(token, "source"), self.instanceKey)) or rawget(token, "catalogGeneration") ~= self.catalogGeneration or rawget(token, "seq") ~= self.probeSeq[region] or self.latency[region] == nil or self.latency[region].state ~= "loading" then
    return false, "stale_probe"
  end
  if "success" == status then
    if type(milliseconds) ~= "number" or milliseconds ~= milliseconds or milliseconds < 0 or milliseconds == math.huge then
      return false, "invalid_probe"
    end
    self.latency[region] = {state = "success", milliseconds = milliseconds}
    if not self.bLatencyOrderFrozen then
      table.insert(self.latencyOrder, region)
      _SP.Logger.Log(string.format("[ServerSelection] region latency arrived #%d %s ms=%s", #self.latencyOrder, region, tostring(milliseconds)))
    end
  elseif "failed" == status or "timeout" == status then
    self.latency[region] = {state = status}
  else
    return false, "invalid_probe"
  end
  self.latencyRevision = self.latencyRevision + 1
  return true
end

function ServerSelectionData:GetRegionLatency(region)
  local latency = self.latency[region]
  if nil == latency then
    return {
      state = "unrequested"
    }
  end
  return {
    state = latency.state,
    milliseconds = latency.milliseconds
  }
end

function ServerSelectionData:FreezeLatencyOrder()
  if not self.bLatencyOrderFrozen then
    self.bLatencyOrderFrozen = true
    _SP.Logger.Log("[ServerSelection] FreezeLatencyOrder order=" .. table.concat(self.latencyOrder, ","))
  end
end

function ServerSelectionData:IsLatencyOrderFrozen()
  return self.bLatencyOrderFrozen
end

function ServerSelectionData:GetLatencyRegion()
  return self:GetLatencyOrder()[1]
end

function ServerSelectionData:GetLatencyOrder()
  local ordered = {}
  for i, region in ipairs(self.regions) do
    local latency = self:GetRegionLatency(region)
    if latency.state == "success" and latency.milliseconds > 0 then
      table.insert(ordered, {
        region = region,
        ms = latency.milliseconds,
        order = i
      })
    end
  end
  table.sort(ordered, function(a, b)
    return a.ms < b.ms or a.ms == b.ms and a.order < b.order
  end)
  local result = {}
  for _, item in ipairs(ordered) do
    table.insert(result, item.region)
  end
  return result
end

return ServerSelectionData
