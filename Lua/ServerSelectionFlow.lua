local ServerSelectionFlow = {}
ServerSelectionFlow.__index = ServerSelectionFlow
local Data = require("Global/GlobalSystem/VersionSystem/ServerSelectionData")
local NormalizeId = Data.NormalizeId
local json = require("Util/Json/dkjson")
local ServerListBuilder = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/ServerSelect/ServerListBuilder")

function ServerSelectionFlow.New(owner)
  return setmetatable({owner = owner}, ServerSelectionFlow)
end

function ServerSelectionFlow:Init()
  local owner = self.owner
  owner.DirScheduler:Init()
  if not _SP.GEnv.AuthRequired then
    local mainModule = owner.ParentSubModule and owner.ParentSubModule.MainModule
    owner.UnauthUid = owner.UnauthUid or mainModule and mainModule.InputId
  end
  if _SP.GEnv.AuthRequired then
    _SP.VersionUpdateManager.RegionLatencyProbe:StartHttpProbe()
  end
  owner:RebuildServerList()
  owner:ApplyDefaultSelection()
  local scheduler = owner.DirScheduler
  if _SP.GEnv.AuthRequired then
    local authentic = _SP.VersionUpdateManager.Authentic
    owner.HeLoginBindID = authentic:RegisterHeLoginDelegate(owner, owner.OnSdkLoginSucceeded)
    owner.HeLogoutBindID = authentic:RegisterHeLogoutDelegate(owner, owner.OnSdkLogout)
    if _SP.VersionUpdateManager:IsOnHeLogin() then
      owner:OnSdkLoginSucceeded()
    end
  else
    scheduler:StartRefresh()
  end
end

function ServerSelectionFlow:UnInit()
  self.owner.bServerListRetryPending = false
  self.owner.DirScheduler:UnInit()
end

function ServerSelectionFlow:UnregisterAccountCallbacks()
  local owner = self.owner
  local authentic = _SP.VersionUpdateManager.Authentic
  if owner.HeLoginBindID ~= nil then
    authentic:UnRegisterHeLoginDelegate(owner.HeLoginBindID)
    owner.HeLoginBindID = nil
  end
  if nil ~= owner.HeLogoutBindID then
    authentic:UnRegisterHeLogoutDelegate(owner.HeLogoutBindID)
    owner.HeLogoutBindID = nil
  end
end

function ServerSelectionFlow:Tick(delta)
  local owner = self.owner
  local manager = _SP.VersionUpdateManager
  if not _SP.GEnv.AuthRequired then
    return
  end
  manager.RegionLatencyProbe:Tick(delta)
  local data = manager:GetServerSelectionData()
  if data.latencyRevision ~= owner.LastLatencyRevision then
    owner:RebuildServerList()
    if not owner:IsConnectionActive() and not owner.DirScheduler:IsLoginPending() then
      owner:RestoreSelection()
    end
    owner:BroadcastServerList()
  end
end

function ServerSelectionFlow:OnSdkLoginSucceeded()
  self:OnAccountReady(true)
end

function ServerSelectionFlow:OnAccountReady(startRefresh)
  local owner = self.owner
  owner.DirScheduler:StopRefresh()
  owner.bServerListRetryPending = false
  owner.Selection:ClearTarget()
  owner.Selection:ClearPlayerChoice()
  owner.SelectedWorldId = nil
  owner.selectedIndex = nil
  owner.bSelectedByDefault = true
  owner.LastDirRegion = nil
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  data:ResetDirStates()
  if _SP.GEnv.AuthRequired then
    _SP.VersionUpdateManager.RegionLatencyProbe:StartHttpProbe()
  end
  owner:RebuildServerList()
  owner:ApplyDefaultSelection()
  owner:BroadcastServerList()
  if startRefresh then
    owner.DirScheduler:StartRefresh()
  end
end

function ServerSelectionFlow:OnSdkLogout()
  local owner = self.owner
  owner.DirScheduler:StopRefresh()
  owner.bServerListRetryPending = false
  owner.Selection:ClearTarget()
  owner.Selection:ClearPlayerChoice()
  owner.SelectedWorldId = nil
  owner.selectedIndex = nil
  owner.bSelectedByDefault = true
  _SP.VersionUpdateManager:GetServerSelectionData():ResetDirStates()
  owner:RebuildServerList()
  owner:BroadcastServerList()
end

function ServerSelectionFlow:GetHistoryCacheKey()
  local owner = self.owner
  local manager = _SP.VersionUpdateManager
  if not _SP.GEnv.AuthRequired then
    local key = manager.RegionUtil:GetCacheKey("internal")
    return key and "lastConnectedServer:unauth:" .. key or nil
  end
  local uid, kind
  if _SP.GEnv.AuthRequired then
    uid, kind = manager:GetUserId(), "sdk:"
  else
    local mainModule = owner.ParentSubModule and owner.ParentSubModule.MainModule
    uid, kind = owner.UnauthUid or mainModule and mainModule.InputId, "unauth:"
  end
  if type(uid) ~= "string" and type(uid) ~= "number" or "" == uid then
    return nil
  end
  local accountKey = manager.RegionUtil:GetCacheKey(tostring(uid))
  return nil ~= accountKey and "lastLoginServer:" .. kind .. accountKey or nil
end

function ServerSelectionFlow:SaveLastLoginServerInfo(serverInfo)
  local key = self:GetHistoryCacheKey()
  local worldId = type(serverInfo) == "table" and NormalizeId(serverInfo.world_id) or nil
  if nil == key or nil == worldId or "-1" == worldId then
    _SP.Logger.LogWarn("[ServerSelection] cannot save last server without account/valid world_id")
    return false
  end
  local cache = _SP.LocalCacheManager
  local info = {
    world_id = worldId,
    name = type(serverInfo.name) == "string" and serverInfo.name or "",
    region = serverInfo.region
  }
  if not cache:SaveCommonSetting(1, cache.SystemType.Login, key, json.encode(info)) then
    _SP.Logger.LogWarn("[ServerSelection] failed to save account-specific last server")
    return false
  end
  return true
end

function ServerSelectionFlow:GetLocalLastLoginServerInfo()
  local key = self:GetHistoryCacheKey()
  if nil == key then
    return nil
  end
  local cache = _SP.LocalCacheManager
  local raw = cache:GetLCCommonSetting(1, cache.SystemType.Login, key)
  if nil == raw or "" == raw then
    return nil
  end
  local info = type(raw) == "string" and json.decode(raw) or nil
  local worldId = type(info) == "table" and NormalizeId(info.world_id) or nil
  if nil == worldId or "-1" == worldId then
    _SP.Logger.LogWarn("[ServerSelection] invalid account-specific last server cache")
    return nil
  end
  local entry
  if _SP.GEnv.AuthRequired then
    entry = _SP.VersionUpdateManager:GetServerSelectionData():GetEntry(worldId)
    if nil == entry then
      return nil
    end
  end
  return {
    world_id = worldId,
    name = entry and entry.displayName or "string" == type(info.name) and info.name or "",
    region = entry and entry.region or info.region
  }
end

function ServerSelectionFlow:GetLastLoginServerInfo()
  local history = self:GetLocalLastLoginServerInfo()
  if not _SP.GEnv.AuthRequired then
    return history
  end
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  local roles = data:GetRecentRoleServers(history and history.world_id)
  if type(roles) ~= "table" then
    _SP.Logger.LogWarn("[ServerSelection] GetRecentRoleServers returned invalid list: " .. type(roles))
    return history
  end
  local role = roles[1]
  if nil == role then
    return history
  end
  local entry = data:GetEntry(role.serverId)
  if nil == entry then
    _SP.Logger.LogWarn("[ServerSelection] recent role server missing from catalog: " .. tostring(role.serverId))
    return history
  end
  return {
    world_id = role.serverId,
    name = entry.displayName or role.serverName or "",
    region = entry.region
  }
end

function ServerSelectionFlow:RequestLastLoginServerInfo(luaobj, callback)
  local owner = self.owner
  if nil == luaobj or type(callback) ~= "function" then
    _SP.Logger.LogError("[LoginProcedure] s_Login_SystemV1:RequestLastLoginServerInfo requires luaobj and function callback")
    return
  end
  local serverInfo = owner:GetLastLoginServerInfo()
  if nil == serverInfo then
    callback(luaobj, -1, nil)
    return
  end
  local worldId = tonumber(serverInfo.world_id)
  if nil == worldId then
    _SP.Logger.LogWarn("[ServerSelection] non-numeric last server ID cannot be returned to UI")
    callback(luaobj, -1, nil)
    return
  end
  callback(luaobj, worldId, serverInfo.name)
end

function ServerSelectionFlow:RebuildServerList()
  local owner = self.owner
  local manager = _SP.VersionUpdateManager
  owner.LastLatencyRevision = manager:GetServerSelectionData().latencyRevision
  local list, recommendId, recommendSource
  if not _SP.GEnv.AuthRequired then
    list, recommendSource = {}, "disabled"
    for _, region in ipairs(manager:GetServerSelectionData():GetRegions()) do
      for _, info in ipairs((owner.DirServerLists or {})[region] or {}) do
        table.insert(list, info)
      end
    end
  else
    list, recommendId, recommendSource = ServerListBuilder.Build(manager:GetServerSelectionData(), {
      currentRegion = manager.RegionUtil:GetUserRegion(),
      accountRegion = manager.RegionUtil:GetRawUserInfoRegion(),
      recommendServerIds = owner.RecommendServerIds,
      isOversea = manager.RegionUtil:IsOverseaPkg(),
      bNoRecommend = not owner:IsServerSelectable() or owner:IsWhitelistRequired(),
      bWhitelistRequired = owner:IsWhitelistRequired(),
      bBypassWhitelist = owner:IsWhitelistBypassed()
    })
  end
  owner.listServerInfo = {server_info = list}
  if owner.RecommendWorldId ~= recommendId or owner.RecommendSource ~= recommendSource then
    _SP.Logger.Log("[ServerSelection] recommendation source=" .. tostring(recommendSource) .. ", worldId=" .. tostring(recommendId))
  end
  owner.RecommendWorldId = recommendId
  owner.RecommendSource = recommendSource
  owner.selectedIndex = owner:FindServerIndexByWorldId(owner.SelectedWorldId)
end

function ServerSelectionFlow:ApplyDefaultSelection(onlyRegion)
  local owner = self.owner
  local candidates = {}
  if not _SP.GEnv.AuthRequired then
    local history = owner:GetLastLoginServerInfo()
    if nil ~= history then
      table.insert(candidates, {
        worldId = history.world_id
      })
    end
    table.insert(candidates, {any = true})
    return owner:ApplyDefaultCandidates(candidates, onlyRegion)
  end
  if not owner:IsServerSelectable() then
    table.insert(candidates, {any = true})
    return owner:ApplyDefaultCandidates(candidates, onlyRegion)
  end
  local lastServer = self:GetLocalLastLoginServerInfo()
  local lastServerWorldId = lastServer and lastServer.world_id or nil
  _SP.Logger.Log(string.format("[ServerSelection] default_input history=%s region=%s recommend=%s", tostring(lastServerWorldId), tostring(lastServer and lastServer.region), tostring(owner.RecommendWorldId)))
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  for _, role in ipairs(data:GetRecentRoleServers(lastServerWorldId)) do
    table.insert(candidates, {
      worldId = role.serverId
    })
  end
  if nil ~= lastServerWorldId then
    table.insert(candidates, {worldId = lastServerWorldId})
  end
  local roleCandidates = {}
  for _, entry in ipairs(data:GetEntries()) do
    if data:HasRole(entry.serverId) then
      table.insert(roleCandidates, {
        id = entry.serverId,
        level = data:GetRole(entry.serverId).level
      })
    end
  end
  table.sort(roleCandidates, function(a, b)
    return a.level > b.level or a.level == b.level and a.id < b.id
  end)
  for _, role in ipairs(roleCandidates) do
    table.insert(candidates, {
      worldId = role.id
    })
  end
  local lastServerName = not _SP.GEnv.AuthRequired and lastServer and lastServer.name or ""
  if nil ~= lastServerName and "" ~= lastServerName then
    table.insert(candidates, {name = lastServerName})
  end
  if nil ~= owner.RecommendWorldId then
    table.insert(candidates, {
      worldId = owner.RecommendWorldId
    })
  end
  table.insert(candidates, {
    region = _SP.VersionUpdateManager.RegionUtil:GetUserRegion()
  })
  table.insert(candidates, {any = true})
  return owner:ApplyDefaultCandidates(candidates, onlyRegion)
end

function ServerSelectionFlow:ApplyDefaultCandidates(candidates, onlyRegion)
  local owner = self.owner
  if owner.SelectedWorldId ~= nil then
    return false
  end
  local list = owner:GetServerInfoList()
  local index = ServerListBuilder.FindDefaultIndex(list, candidates, onlyRegion)
  if nil == index and nil == onlyRegion then
    index = ServerListBuilder.FindDefaultIndex(list, candidates, nil, true)
  end
  if nil ~= index then
    owner.bSelectedByDefault = true
    owner:ApplySelectIndex(index)
    local info = list[index]
    _SP.Logger.Log(string.format("[ServerSelection] default_selected id=%s name=%s dir=%s recommend=%s onlyRegion=%s", tostring(info.world_id), tostring(info.name), tostring(info.dirState), tostring(owner.RecommendWorldId), tostring(onlyRegion)))
    return true
  end
  if nil == onlyRegion then
    owner.selectedIndex = nil
    owner.SelectedWorldId = nil
  end
  return false
end

function ServerSelectionFlow:EnsureServerRecommendation()
  local owner = self.owner
  if _SP.GEnv.AuthRequired then
    _SP.VersionUpdateManager.RegionLatencyProbe:StartHttpProbe()
  end
  owner:RebuildServerList()
  if not owner:IsConnectionActive() and not owner.DirScheduler:IsLoginPending() then
    owner:RestoreSelection()
  end
  owner:BroadcastServerList()
end

function ServerSelectionFlow:RefreshServerList()
  local owner = self.owner
  if _SP.GEnv.AuthRequired and not _SP.VersionUpdateManager:IsOnHeLogin() then
    return false, "auth_required"
  end
  local scheduler = owner.DirScheduler
  if scheduler:IsBlocked() then
    return false, "login_busy"
  end
  if scheduler.bRoundRunning then
    return false, "refreshing"
  end
  if not scheduler.bRefreshEnabled and not owner.bServerListRetryPending then
    return false, "not_ready"
  end
  local retry = owner.bServerListRetryPending == true
  owner.bServerListRetryPending = false
  scheduler.bRefreshEnabled = true
  if retry then
    _SP.VersionUpdateManager:GetServerSelectionData():ResetDirStates()
    owner:RebuildServerList()
    owner:RestoreSelection()
    owner:BroadcastServerList()
  end
  if not scheduler:StartRound() then
    return false, "no_regions"
  end
  return true
end

function ServerSelectionFlow:OnDisplayRoundFinished(result)
  local owner = self.owner
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  if not data:IsAccountTokenCurrent(result.accountToken) or 0 == result.total or result.failed ~= result.total or owner.bServerListRetryPending then
    return
  end
  if owner:IsConnectionActive() or owner.DirScheduler:IsLoginPending() then
    return
  end
  owner.bServerListRetryPending = true
  owner.DirScheduler:StopRefresh()
  local accountToken = result.accountToken
  local args = {
    title = _SP.MultiLanguageManager:GetLanguageTransData(1040),
    content = _SP.MultiLanguageManager:GetLanguageTransData(1010010009),
    ConfirmDescId = 1010300233,
    isNotShowClose = true,
    luaObject = owner,
    confirmCallBack = function(owner)
      if data:IsAccountTokenCurrent(accountToken) and owner.bServerListRetryPending then
        owner:RefreshServerList()
      end
    end
  }
  _SP.UIManager:ShowCommonDialogWidget_Hover(args)
end

return ServerSelectionFlow
