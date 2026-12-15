local ServerListBuilder = {}
local ServerSelectionData = require("Global/GlobalSystem/VersionSystem/ServerSelectionData")
local NormalizeId = ServerSelectionData.NormalizeId
local DirState = ServerSelectionData.DirState

function ServerListBuilder.IsConnectable(serverInfo)
  return type(serverInfo) == "table" and serverInfo.addr ~= nil and nil ~= serverInfo.status
end

local NoRecommendRegions = {HMT = true}

local function ChooseRecommendServerId(data, entries, params)
  for _, entry in ipairs(entries) do
    if data:HasRole(entry.serverId) then
      return nil, "role"
    end
  end
  if not params.isOversea then
    return nil, "disabled"
  end
  local selected
  if params.recommendServerIds ~= nil then
    selected = {}
    for _, id in ipairs(params.recommendServerIds) do
      local normalized = NormalizeId(id)
      if nil ~= normalized then
        selected[normalized] = true
      end
    end
  end
  local eligibleIds = {}
  for _, entry in ipairs(entries) do
    if not NoRecommendRegions[entry.region] and (nil == selected or selected[entry.serverId]) then
      table.insert(eligibleIds, entry.serverId)
    end
  end
  return data:ChooseRecommendation({
    eligibleIds = eligibleIds,
    whitelistRequired = params.bWhitelistRequired,
    currentRegion = params.accountRegion or params.currentRegion,
    maxPingMs = 460
  })
end

function ServerListBuilder.Build(data, params)
  local entries = data:GetEntries()
  local recommendId, recommendSource = nil, "disabled"
  if not params.bNoRecommend then
    recommendId, recommendSource = ChooseRecommendServerId(data, entries, params)
  end
  local latencyOrder = data:GetLatencyOrder()
  local regionRank = {}
  for i, region in ipairs(latencyOrder) do
    regionRank[region] = i
  end
  local arrived = #latencyOrder
  
  local function Rank(entry)
    if not params.bNoRecommend and data:HasRole(entry.serverId) then
      return -2
    end
    if entry.serverId == recommendId then
      return -1
    end
    return regionRank[entry.region] or entry.region == params.currentRegion and arrived + 0.5 or arrived + 1
  end
  
  local bWhitelistRequired = params.bWhitelistRequired == true
  local ordered = {}
  for i, entry in ipairs(entries) do
    if bWhitelistRequired then
      local hasRole = data:HasRole(entry.serverId)
      ordered[i] = {
        entry = entry,
        rank = hasRole and 0 or 1,
        num = tonumber(entry.serverId) or math.huge,
        order = i
      }
    else
      ordered[i] = {
        entry = entry,
        rank = Rank(entry),
        order = i
      }
    end
  end
  table.sort(ordered, function(a, b)
    if a.rank ~= b.rank then
      return a.rank < b.rank
    end
    if bWhitelistRequired and a.num ~= b.num then
      return a.num < b.num
    end
    return a.order < b.order
  end)
  local list = {}
  for _, item in ipairs(ordered) do
    local entry = item.entry
    local serverInfo = {}
    for key, value in pairs(entry.dir or {}) do
      serverInfo[key] = value
    end
    serverInfo.world_id = entry.serverId
    serverInfo.name = entry.displayName or entry.serverId
    serverInfo.region = entry.region
    serverInfo.dirState = entry.dirState
    serverInfo.bRecommend = entry.serverId == recommendId
    serverInfo.recommendSource = serverInfo.bRecommend and recommendSource or nil
    serverInfo.bNoEntry = bWhitelistRequired and not params.bBypassWhitelist and not data:IsServerWhitelisted(entry.serverId)
    serverInfo.roleInfo = data:GetRole(entry.serverId)
    serverInfo.roleUpdatedAt = serverInfo.roleInfo.updatedAt
    serverInfo.roleLevel = serverInfo.roleInfo.state == ServerSelectionData.RoleState.Known and serverInfo.roleInfo.level or nil
    table.insert(list, serverInfo)
  end
  return list, recommendId, recommendSource
end

function ServerListBuilder.FindDefaultIndex(list, candidates, onlyRegion, allowUnavailable)
  for _, candidate in ipairs(candidates) do
    for i, v in ipairs(list) do
      local matched = true
      if candidate.worldId ~= nil then
        matched = NormalizeId(v.world_id) == candidate.worldId
      elseif nil ~= candidate.name then
        matched = v.name == candidate.name
      elseif nil ~= candidate.region then
        matched = v.region == candidate.region
      end
      local usable = true == allowUnavailable or v.dirState ~= DirState.Unavailable
      if nil ~= onlyRegion then
        usable = v.region == onlyRegion and (v.dirState == DirState.Available or v.dirState == DirState.Maintenance) and ServerListBuilder.IsConnectable(v)
      end
      if matched and usable then
        return i
      end
      if matched and (candidate.worldId ~= nil or nil ~= candidate.name) then
        break
      end
    end
  end
  return nil
end

return ServerListBuilder
