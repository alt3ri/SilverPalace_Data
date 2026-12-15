local s_WP_GD_GemChainSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GemModeType = {
  Normal = 1,
  Evolution = 2,
  Synthesis = 3
}
local GemChainEdgeType = {Evolve = "Evolve", Merge = "Merge"}
local GemChainLoadState = {
  ConfigNotReady = "ConfigNotReady",
  Requesting = "Requesting",
  Ready = "Ready",
  Failed = "Failed"
}
local ERROR_CONFIG_NOT_READY = -1
local DEFAULT_SORT_ID = 2147483647

local function NormalizePositiveInteger(Value)
  local NumberValue = tonumber(Value)
  if not NumberValue then
    return nil
  end
  local IntegerValue = math.tointeger(NumberValue)
  if not IntegerValue or IntegerValue <= 0 then
    return nil
  end
  return IntegerValue
end

local function BuildEvolveEdgeKey(SourceGemID, TargetGemID)
  return string.format("E:%d:%d", SourceGemID, TargetGemID)
end

local function BuildMergeEdgeKey(SourceGemID1, SourceGemID2, TargetGemID)
  local FirstSourceGemID = math.min(SourceGemID1, SourceGemID2)
  local SecondSourceGemID = math.max(SourceGemID1, SourceGemID2)
  return string.format("M:%d:%d:%d", FirstSourceGemID, SecondSourceGemID, TargetGemID)
end

local function CopyArray(SourceArray)
  local Result = {}
  for Index, Value in ipairs(SourceArray or {}) do
    Result[Index] = Value
  end
  return Result
end

local function CountTableEntries(Data)
  local Count = 0
  for _ in pairs(Data or {}) do
    Count = Count + 1
  end
  return Count
end

local function AddAffectedGemIDs(AffectedGemIDSet, EdgeData)
  if not EdgeData then
    return
  end
  for _, GemID in ipairs(EdgeData.SourceGemIDs or {}) do
    AffectedGemIDSet[GemID] = true
  end
end

function s_WP_GD_GemChainSystem:IsGemChainModuleInstance()
  local ModuleType = self.MainModuleConfig and self.MainModuleConfig.ModuleType
  return ModuleType == _SP.CommonDefine.ModuleType.BigWorld or ModuleType == _SP.CommonDefine.ModuleType.WantedPoster or ModuleType == _SP.CommonDefine.ModuleType.UINavigationTest
end

function s_WP_GD_GemChainSystem:IsGemChainNetworkLifecycleEnabled()
  if not self:IsGemChainModuleInstance() then
    return false
  end
  local ModuleType = self.MainModuleConfig and self.MainModuleConfig.ModuleType
  return _SP.NetWork:IsNetMode() or ModuleType == _SP.CommonDefine.ModuleType.UINavigationTest
end

function s_WP_GD_GemChainSystem:OnConstruct()
  self.GemChainEdgeMap = {}
  self.GemChainSourceIndex = {}
  self.GemIDToCompendiumID = {}
  self.CompendiumIDToGemID = {}
  self.GemChainUnlockedEdgeKeys = {}
  self.GemChainPendingUpdates = {}
  self.GemConfigTable = {}
  self.MissingCompendiumMappingWarned = {}
  self.bConfigReady = false
  self.bCompendiumIndexReady = false
  self.bServerSnapshotReady = false
  self.bWaitingForFullResponse = false
  self.bDisconnected = false
  self.LoadState = GemChainLoadState.ConfigNotReady
  self.ErrorCode = nil
  self.DataVersion = 0
  self.AffectedGemIDs = {}
  self.GemChainChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  if not self:IsGemChainNetworkLifecycleEnabled() then
    if self:IsGemChainModuleInstance() then
      _SP.Logger.Log("s_WP_GD_GemChainSystem:OnConstruct skipped network handlers in non-network mode")
    end
    return
  end
  self.GemChainRspHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_CHAIN_RSP.cmd, self, self.OnGemChainRsp)
  self.GemChainUpdateHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_CHAIN_UPDATE_NTF.cmd, self, self.OnGemChainUpdateNtf)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisconnectedHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisconnected)
  self.NetEstablishedHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_WP_GD_GemChainSystem:OnInitialize()
  if not self:IsGemChainNetworkLifecycleEnabled() then
    if self:IsGemChainModuleInstance() then
      _SP.Logger.Log("s_WP_GD_GemChainSystem:OnInitialize skipped in non-network mode")
    end
    return
  end
  self.bConfigReady = self:BuildGemChainConfigIndexes()
  self.bCompendiumIndexReady = self:BuildGemCompendiumIndexes()
  self:RequestGemChainIfNeed()
end

function s_WP_GD_GemChainSystem:OnUnInitialize()
  local HandlerNames = {
    "GemChainRspHandler",
    "GemChainUpdateHandler",
    "NetDisconnectedHandler",
    "NetEstablishedHandler"
  }
  for _, HandlerName in ipairs(HandlerNames) do
    local Handler = self[HandlerName]
    if Handler then
      _SP.NetWork:UnRegisterNetHandler(Handler)
      self[HandlerName] = nil
    end
  end
  if self.GemChainChangedEvent then
    self.GemChainChangedEvent:RemoveAll()
  end
  self.GemChainPendingUpdates = {}
  self.bWaitingForFullResponse = false
end

function s_WP_GD_GemChainSystem:BuildGemChainConfigIndexes()
  local GemConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  if type(GemConfigTable) ~= "table" or next(GemConfigTable) == nil then
    self.LoadState = GemChainLoadState.ConfigNotReady
    self.ErrorCode = ERROR_CONFIG_NOT_READY
    _SP.Logger.Log("s_WP_GD_GemChainSystem:BuildGemChainConfigIndexes P_WPGem is not ready")
    return false
  end
  local NewGemChainEdgeMap = {}
  local NewGemChainSourceIndex = {}
  local ValidGemIDs = {}
  for _, GemConfig in pairs(GemConfigTable) do
    local GemID = GemConfig and NormalizePositiveInteger(GemConfig.ID)
    if GemID then
      ValidGemIDs[GemID] = true
    end
  end
  for _, GemConfig in pairs(GemConfigTable) do
    self:TryBuildConfigEdge(GemConfig, ValidGemIDs, NewGemChainEdgeMap, NewGemChainSourceIndex)
  end
  self.GemChainEdgeMap = NewGemChainEdgeMap
  self.GemChainSourceIndex = NewGemChainSourceIndex
  self.GemConfigTable = GemConfigTable
  self.ErrorCode = nil
  _SP.Logger.Log("s_WP_GD_GemChainSystem:BuildGemChainConfigIndexes completed, gems=%s, edges=%s, source_gems=%s", tostring(CountTableEntries(ValidGemIDs)), tostring(CountTableEntries(self.GemChainEdgeMap)), tostring(CountTableEntries(self.GemChainSourceIndex)))
  return true
end

function s_WP_GD_GemChainSystem:TryBuildConfigEdge(GemConfig, ValidGemIDs, GemChainEdgeMap, GemChainSourceIndex)
  local TargetGemID = GemConfig and NormalizePositiveInteger(GemConfig.ID)
  local ModeType = GemConfig and tonumber(GemConfig.ModeType)
  local GemSource = GemConfig and GemConfig.GemSource or {}
  if not TargetGemID or type(GemSource) ~= "table" then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:TryBuildConfigEdge invalid target or GemSource, target=%s", tostring(TargetGemID))
    return
  end
  local SourceGemIDs = {}
  local SourceValueCount = #GemSource
  local bHasInvalidSource = false
  for _, SourceGemIDValue in ipairs(GemSource) do
    local SourceGemID = NormalizePositiveInteger(SourceGemIDValue)
    if SourceGemID then
      SourceGemIDs[#SourceGemIDs + 1] = SourceGemID
    else
      bHasInvalidSource = true
    end
  end
  if ModeType == GemModeType.Normal then
    if 0 ~= SourceValueCount then
      _SP.Logger.Log("s_WP_GD_GemChainSystem:TryBuildConfigEdge normal gem has sources, target=%s", tostring(TargetGemID))
    end
    return
  end
  if ModeType == GemModeType.Evolution then
    if 1 ~= SourceValueCount or bHasInvalidSource or 1 ~= #SourceGemIDs then
      _SP.Logger.Log("s_WP_GD_GemChainSystem:TryBuildConfigEdge evolve gem requires one source, target=%s", tostring(TargetGemID))
      return
    end
  elseif ModeType == GemModeType.Synthesis then
    if 2 ~= SourceValueCount or bHasInvalidSource or 2 ~= #SourceGemIDs or SourceGemIDs[1] == SourceGemIDs[2] then
      _SP.Logger.Log("s_WP_GD_GemChainSystem:TryBuildConfigEdge merge gem requires two distinct sources, target=%s", tostring(TargetGemID))
      return
    end
    table.sort(SourceGemIDs)
  else
    _SP.Logger.Log("s_WP_GD_GemChainSystem:TryBuildConfigEdge unknown ModeType=%s, target=%s", tostring(ModeType), tostring(TargetGemID))
    return
  end
  for _, SourceGemID in ipairs(SourceGemIDs) do
    if not ValidGemIDs[SourceGemID] or SourceGemID == TargetGemID then
      _SP.Logger.Log("s_WP_GD_GemChainSystem:TryBuildConfigEdge invalid source=%s, target=%s", tostring(SourceGemID), tostring(TargetGemID))
      return
    end
  end
  local EdgeType = ModeType == GemModeType.Evolution and GemChainEdgeType.Evolve or GemChainEdgeType.Merge
  local EdgeKey = EdgeType == GemChainEdgeType.Evolve and BuildEvolveEdgeKey(SourceGemIDs[1], TargetGemID) or BuildMergeEdgeKey(SourceGemIDs[1], SourceGemIDs[2], TargetGemID)
  if GemChainEdgeMap[EdgeKey] then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:TryBuildConfigEdge duplicate EdgeKey=%s", tostring(EdgeKey))
    return
  end
  local EdgeData = {
    EdgeKey = EdgeKey,
    EdgeType = EdgeType,
    SourceGemIDs = SourceGemIDs,
    TargetGemID = TargetGemID,
    TargetSortID = tonumber(GemConfig.SortID) or DEFAULT_SORT_ID
  }
  GemChainEdgeMap[EdgeKey] = EdgeData
  for _, SourceGemID in ipairs(SourceGemIDs) do
    local SourceEdgeKeys = GemChainSourceIndex[SourceGemID]
    if not SourceEdgeKeys then
      SourceEdgeKeys = {}
      GemChainSourceIndex[SourceGemID] = SourceEdgeKeys
    end
    SourceEdgeKeys[#SourceEdgeKeys + 1] = EdgeKey
  end
end

function s_WP_GD_GemChainSystem:BuildGemCompendiumIndexes()
  local bHadUsableIndex = self.bCompendiumIndexReady == true
  local NewGemIDToCompendiumID = {}
  local NewCompendiumIDToGemID = {}
  local CompendiumModule = self.ParentSubModule:GetOtherSubModule("Compendium")
  if not CompendiumModule then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:BuildGemCompendiumIndexes Compendium module is not ready")
    return bHadUsableIndex
  end
  local WantedGemType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem
  local WantedGemContentType = WantedGemType
  local ConfigSnapshot = CompendiumModule:GetWantedCompendiumConfigSnapshot(WantedGemType)
  local ValidationState = ConfigSnapshot and ConfigSnapshot.ValidationState or nil
  if "Valid" ~= ValidationState and "Blocked" ~= ValidationState then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:BuildGemCompendiumIndexes WantedGem index is unavailable, validation_state=%s", tostring(ValidationState))
    return bHadUsableIndex
  end
  for _, CompendiumID in ipairs(CompendiumModule:GetCompendiumIdsByType(WantedGemType)) do
    local Mapping = CompendiumModule:GetCompendiumContentMapping(CompendiumID)
    local GemID = Mapping and Mapping.CompendiumType == WantedGemType and Mapping.ContentType == WantedGemContentType and NormalizePositiveInteger(Mapping.ContentID) or nil
    if GemID and self.GemConfigTable[GemID] and not NewGemIDToCompendiumID[GemID] and not NewCompendiumIDToGemID[CompendiumID] then
      NewGemIDToCompendiumID[GemID] = CompendiumID
      NewCompendiumIDToGemID[CompendiumID] = GemID
    end
  end
  self.GemIDToCompendiumID = NewGemIDToCompendiumID
  self.CompendiumIDToGemID = NewCompendiumIDToGemID
  self.MissingCompendiumMappingWarned = {}
  _SP.Logger.Log("s_WP_GD_GemChainSystem:BuildGemCompendiumIndexes completed, mappings=%s", tostring(CountTableEntries(self.GemIDToCompendiumID)))
  return true
end

function s_WP_GD_GemChainSystem:RequestGemChainIfNeed(bForce)
  local ModuleType = self.MainModuleConfig and self.MainModuleConfig.ModuleType
  if not self:IsGemChainModuleInstance() or _SP.ModuleManager.CurrentModuleType ~= ModuleType then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:RequestGemChainIfNeed skipped for inactive module, instance_type=%s, current_type=%s", tostring(ModuleType), tostring(_SP.ModuleManager.CurrentModuleType))
    return false
  end
  if not self.bConfigReady then
    self.bConfigReady = self:BuildGemChainConfigIndexes()
  end
  if not self.bCompendiumIndexReady then
    self.bCompendiumIndexReady = self:BuildGemCompendiumIndexes()
  end
  if not self.bConfigReady then
    self.LoadState = GemChainLoadState.ConfigNotReady
    self.ErrorCode = ERROR_CONFIG_NOT_READY
    self:NotifyGemChainChanged({}, false)
    return false
  end
  if self.LoadState == GemChainLoadState.Requesting and true ~= bForce then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:RequestGemChainIfNeed skipped while requesting")
    return false
  end
  if self.LoadState == GemChainLoadState.Ready and true ~= bForce then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:RequestGemChainIfNeed skipped because snapshot is ready")
    return false
  end
  local PreviousLoadState = self.LoadState
  self.LoadState = GemChainLoadState.Requesting
  self.ErrorCode = nil
  self.bWaitingForFullResponse = true
  _SP.Logger.Log("s_WP_GD_GemChainSystem:RequestGemChainIfNeed sending full request, force=%s, previous_state=%s, pending_updates=%s", tostring(true == bForce), tostring(PreviousLoadState), tostring(#self.GemChainPendingUpdates))
  self:SendGemChainRequest()
  self:NotifyGemChainChanged({}, false)
  return true
end

function s_WP_GD_GemChainSystem:SendGemChainRequest()
  local ModuleType = self.MainModuleConfig and self.MainModuleConfig.ModuleType
  if not self:IsGemChainModuleInstance() or _SP.ModuleManager.CurrentModuleType ~= ModuleType then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:SendGemChainRequest skipped for inactive module, instance_type=%s, current_type=%s", tostring(ModuleType), tostring(_SP.ModuleManager.CurrentModuleType))
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_GEM_CHAIN_REQ, {}, false)
  return true
end

function s_WP_GD_GemChainSystem:OnDisconnected()
  if not self.bDisconnected then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:OnDisconnected retaining chain state, load_state=%s, unlocked_edges=%s, pending_updates=%s", tostring(self.LoadState), tostring(CountTableEntries(self.GemChainUnlockedEdgeKeys)), tostring(#self.GemChainPendingUpdates))
  end
  self.bDisconnected = true
end

function s_WP_GD_GemChainSystem:OnEstablished()
  if not self.bDisconnected then
    return
  end
  self.bDisconnected = false
  _SP.Logger.Log("s_WP_GD_GemChainSystem:OnEstablished reconnect detected, requesting full snapshot")
  self:RequestGemChainIfNeed(true)
end

function s_WP_GD_GemChainSystem:OnGemChainRsp(Msg)
  if not self.bWaitingForFullResponse then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:OnGemChainRsp ignored without pending request")
    return
  end
  local Result = Msg and tonumber(Msg.result)
  if 0 ~= Result then
    local ErrorCode = Result or ERROR_CONFIG_NOT_READY
    _SP.Logger.Log("s_WP_GD_GemChainSystem:OnGemChainRsp failed, result=%s, unlocked_edges=%s, pending_updates=%s", tostring(ErrorCode), tostring(CountTableEntries(self.GemChainUnlockedEdgeKeys)), tostring(#self.GemChainPendingUpdates))
    self:HandleFullRequestFailure(ErrorCode)
    return
  end
  local NewUnlockedEdgeKeys = {}
  local GemChain = Msg.gem_chain or {}
  for _, EvolveEdge in ipairs(GemChain.evolve_edges or {}) do
    local EdgeData = self:ResolveEvolveEdge(EvolveEdge, "full response")
    if EdgeData then
      NewUnlockedEdgeKeys[EdgeData.EdgeKey] = true
    end
  end
  for _, MergeEdge in ipairs(GemChain.merge_edges or {}) do
    local EdgeData = self:ResolveMergeEdge(MergeEdge, "full response")
    if EdgeData then
      NewUnlockedEdgeKeys[EdgeData.EdgeKey] = true
    end
  end
  local PreviousUnlockedEdgeKeys = self.GemChainUnlockedEdgeKeys
  local bHadServerSnapshot = self.bServerSnapshotReady
  local PendingUpdateCount = #self.GemChainPendingUpdates
  self.GemChainUnlockedEdgeKeys = NewUnlockedEdgeKeys
  self:ReplayPendingUpdates({}, true)
  local AffectedGemIDSet = {}
  for EdgeKey in pairs(PreviousUnlockedEdgeKeys) do
    if not self.GemChainUnlockedEdgeKeys[EdgeKey] then
      AddAffectedGemIDs(AffectedGemIDSet, self.GemChainEdgeMap[EdgeKey])
    end
  end
  for EdgeKey in pairs(self.GemChainUnlockedEdgeKeys) do
    if not PreviousUnlockedEdgeKeys[EdgeKey] then
      AddAffectedGemIDs(AffectedGemIDSet, self.GemChainEdgeMap[EdgeKey])
    end
  end
  local bCollectionChanged = next(AffectedGemIDSet) ~= nil
  local bIncrementVersion = not bHadServerSnapshot or bCollectionChanged
  self.LoadState = GemChainLoadState.Ready
  self.ErrorCode = nil
  self.bServerSnapshotReady = true
  self.bWaitingForFullResponse = false
  _SP.Logger.Log("s_WP_GD_GemChainSystem:OnGemChainRsp applied full snapshot, unlocked_edges=%s, pending_candidates=%s, affected_gems=%s, data_version_changed=%s", tostring(CountTableEntries(self.GemChainUnlockedEdgeKeys)), tostring(PendingUpdateCount), tostring(CountTableEntries(AffectedGemIDSet)), tostring(bIncrementVersion))
  self:NotifyGemChainChanged(AffectedGemIDSet, bIncrementVersion)
end

function s_WP_GD_GemChainSystem:HandleFullRequestFailure(ErrorCode)
  local AffectedGemIDSet = {}
  local bChanged = false
  if self.bServerSnapshotReady then
    bChanged = self:ReplayPendingUpdates(AffectedGemIDSet, true)
  end
  self.LoadState = GemChainLoadState.Failed
  self.ErrorCode = ErrorCode
  self.bWaitingForFullResponse = false
  self:NotifyGemChainChanged(AffectedGemIDSet, bChanged)
end

function s_WP_GD_GemChainSystem:OnGemChainUpdateNtf(Msg)
  local Candidates = self:CollectIncrementCandidates(Msg or {})
  if 0 == #Candidates then
    return
  end
  local bNeedCache = not self.bConfigReady or not self.bServerSnapshotReady or self.LoadState == GemChainLoadState.Requesting or self.bWaitingForFullResponse == true
  if bNeedCache then
    for _, Candidate in ipairs(Candidates) do
      self.GemChainPendingUpdates[#self.GemChainPendingUpdates + 1] = Candidate
    end
    _SP.Logger.Log("s_WP_GD_GemChainSystem:OnGemChainUpdateNtf cached candidates, added=%s, pending_updates=%s, load_state=%s", tostring(#Candidates), tostring(#self.GemChainPendingUpdates), tostring(self.LoadState))
    return
  end
  local AffectedGemIDSet = {}
  local bChanged = false
  for _, Candidate in ipairs(Candidates) do
    bChanged = self:ApplyIncrementCandidate(Candidate, AffectedGemIDSet) or bChanged
  end
  if bChanged then
    self:NotifyGemChainChanged(AffectedGemIDSet, true)
  end
end

function s_WP_GD_GemChainSystem:CollectIncrementCandidates(Msg)
  local Candidates = {}
  local bHasEvolveEdge = Msg.evolve_edge ~= nil
  local bHasMergeEdge = nil ~= Msg.merge_edge
  if bHasEvolveEdge and bHasMergeEdge then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:OnGemChainUpdateNtf ignored because both edge types are present")
    return Candidates
  elseif not bHasEvolveEdge and not bHasMergeEdge then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:OnGemChainUpdateNtf ignored because no edge is present")
    return Candidates
  end
  if bHasEvolveEdge then
    Candidates[#Candidates + 1] = {
      EdgeType = GemChainEdgeType.Evolve,
      EdgeData = {
        src_gem_id = Msg.evolve_edge.src_gem_id,
        target_gem_id = Msg.evolve_edge.target_gem_id
      }
    }
  end
  if bHasMergeEdge then
    Candidates[#Candidates + 1] = {
      EdgeType = GemChainEdgeType.Merge,
      EdgeData = {
        source_gem_ids = CopyArray(Msg.merge_edge.source_gem_ids),
        target_gem_id = Msg.merge_edge.target_gem_id
      }
    }
  end
  return Candidates
end

function s_WP_GD_GemChainSystem:ReplayPendingUpdates(AffectedGemIDSet, bClearPending)
  local bChanged = false
  for _, Candidate in ipairs(self.GemChainPendingUpdates) do
    bChanged = self:ApplyIncrementCandidate(Candidate, AffectedGemIDSet) or bChanged
  end
  if bClearPending then
    self.GemChainPendingUpdates = {}
  end
  return bChanged
end

function s_WP_GD_GemChainSystem:ApplyIncrementCandidate(Candidate, AffectedGemIDSet)
  local EdgeData
  if Candidate.EdgeType == GemChainEdgeType.Evolve then
    EdgeData = self:ResolveEvolveEdge(Candidate.EdgeData, "increment")
  elseif Candidate.EdgeType == GemChainEdgeType.Merge then
    EdgeData = self:ResolveMergeEdge(Candidate.EdgeData, "increment")
  end
  if not EdgeData or self.GemChainUnlockedEdgeKeys[EdgeData.EdgeKey] then
    return false
  end
  self.GemChainUnlockedEdgeKeys[EdgeData.EdgeKey] = true
  AddAffectedGemIDs(AffectedGemIDSet, EdgeData)
  _SP.Logger.Log("s_WP_GD_GemChainSystem:ApplyIncrementCandidate applied unlocked edge, type=%s, edge_key=%s", tostring(EdgeData.EdgeType), tostring(EdgeData.EdgeKey))
  return true
end

function s_WP_GD_GemChainSystem:ResolveEvolveEdge(EvolveEdge, SourceDescription)
  local SourceGemID = EvolveEdge and NormalizePositiveInteger(EvolveEdge.src_gem_id)
  local TargetGemID = EvolveEdge and NormalizePositiveInteger(EvolveEdge.target_gem_id)
  if not SourceGemID or not TargetGemID then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:ResolveEvolveEdge invalid edge from %s", tostring(SourceDescription))
    return nil
  end
  local EdgeKey = BuildEvolveEdgeKey(SourceGemID, TargetGemID)
  local EdgeData = self.GemChainEdgeMap[EdgeKey]
  if not EdgeData or EdgeData.EdgeType ~= GemChainEdgeType.Evolve then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:ResolveEvolveEdge unknown EdgeKey=%s from %s", tostring(EdgeKey), tostring(SourceDescription))
    return nil
  end
  return EdgeData
end

function s_WP_GD_GemChainSystem:ResolveMergeEdge(MergeEdge, SourceDescription)
  local TargetGemID = MergeEdge and NormalizePositiveInteger(MergeEdge.target_gem_id)
  local SourceGemIDValues = MergeEdge and MergeEdge.source_gem_ids
  if not TargetGemID or type(SourceGemIDValues) ~= "table" or 2 ~= #SourceGemIDValues then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:ResolveMergeEdge invalid edge from %s", tostring(SourceDescription))
    return nil
  end
  local SourceGemID1 = NormalizePositiveInteger(SourceGemIDValues[1])
  local SourceGemID2 = NormalizePositiveInteger(SourceGemIDValues[2])
  if not (SourceGemID1 and SourceGemID2) or SourceGemID1 == SourceGemID2 then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:ResolveMergeEdge invalid sources from %s", tostring(SourceDescription))
    return nil
  end
  local EdgeKey = BuildMergeEdgeKey(SourceGemID1, SourceGemID2, TargetGemID)
  local EdgeData = self.GemChainEdgeMap[EdgeKey]
  if not EdgeData or EdgeData.EdgeType ~= GemChainEdgeType.Merge then
    _SP.Logger.Log("s_WP_GD_GemChainSystem:ResolveMergeEdge unknown EdgeKey=%s from %s", tostring(EdgeKey), tostring(SourceDescription))
    return nil
  end
  return EdgeData
end

function s_WP_GD_GemChainSystem:IsOwnershipStateAvailable()
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.WantedPoster then
    return false
  end
  local GemSystem = self.ParentSubModule:GetGameplaySystem()
  return nil ~= GemSystem and GemSystem:IsGemDataReady()
end

function s_WP_GD_GemChainSystem:BuildNodeViewData(GemID, NodeRole, bAllowOwnership)
  if not self.bCompendiumIndexReady then
    self.bCompendiumIndexReady = self:BuildGemCompendiumIndexes()
  end
  local CompendiumID = self.GemIDToCompendiumID[GemID]
  if not CompendiumID and not self.MissingCompendiumMappingWarned[GemID] then
    self.MissingCompendiumMappingWarned[GemID] = true
    _SP.Logger.Log("s_WP_GD_GemChainSystem:BuildNodeViewData missing compendium mapping, GemID=%s", tostring(GemID))
  end
  local bOwnershipStateAvailable = true == bAllowOwnership and self:IsOwnershipStateAvailable()
  local bOwnedForChainDisplay = false
  local GemLevel, bMaxLevel
  if bOwnershipStateAvailable then
    local GemSystem = self.ParentSubModule:GetGameplaySystem()
    bOwnedForChainDisplay = GemSystem:IsGemOwnedForChainDisplay(GemID)
    if bOwnedForChainDisplay then
      GemLevel = GemSystem:GetGemLevel(GemID)
      if nil ~= GemLevel then
        bMaxLevel = GemSystem:IsGemLevelMax(GemID)
      end
    end
  end
  return {
    GemID = GemID,
    CompendiumID = CompendiumID,
    NodeRole = NodeRole,
    bOwnershipStateAvailable = bOwnershipStateAvailable,
    bOwnedForChainDisplay = bOwnedForChainDisplay,
    GemLevel = GemLevel,
    bMaxLevel = bMaxLevel
  }
end

function s_WP_GD_GemChainSystem:BuildEdgeViewData(EdgeData)
  local SourceNodes = {}
  local bOwnershipStateAvailable = self:IsOwnershipStateAvailable()
  local bAllMaterialsOwned = bOwnershipStateAvailable
  for _, SourceGemID in ipairs(EdgeData.SourceGemIDs) do
    local SourceNode = self:BuildNodeViewData(SourceGemID, "Source", true)
    SourceNodes[#SourceNodes + 1] = SourceNode
    bAllMaterialsOwned = bAllMaterialsOwned and SourceNode.bOwnedForChainDisplay
  end
  return {
    EdgeKey = EdgeData.EdgeKey,
    EdgeType = EdgeData.EdgeType,
    CurrentGemRole = "Source",
    SourceNodes = SourceNodes,
    TargetNode = self:BuildNodeViewData(EdgeData.TargetGemID, "Target", false),
    bAllMaterialsOwnedForChainDisplay = bAllMaterialsOwned
  }
end

function s_WP_GD_GemChainSystem:GetGemChainViewData(GemID)
  local NormalizedGemID = NormalizePositiveInteger(GemID) or 0
  local SourceEdgeKeys = self.GemChainSourceIndex[NormalizedGemID] or {}
  local UnlockedEdgeDataList = {}
  local UndiscoveredCount = 0
  for _, EdgeKey in ipairs(SourceEdgeKeys) do
    local EdgeData = self.GemChainEdgeMap[EdgeKey]
    if EdgeData then
      if self.GemChainUnlockedEdgeKeys[EdgeKey] then
        UnlockedEdgeDataList[#UnlockedEdgeDataList + 1] = EdgeData
      elseif self.bServerSnapshotReady then
        UndiscoveredCount = UndiscoveredCount + 1
      end
    end
  end
  table.sort(UnlockedEdgeDataList, function(LeftEdge, RightEdge)
    if LeftEdge.TargetSortID ~= RightEdge.TargetSortID then
      return LeftEdge.TargetSortID < RightEdge.TargetSortID
    end
    if LeftEdge.TargetGemID ~= RightEdge.TargetGemID then
      return LeftEdge.TargetGemID < RightEdge.TargetGemID
    end
    return LeftEdge.EdgeKey < RightEdge.EdgeKey
  end)
  local OrderedEdges = {}
  for _, EdgeData in ipairs(UnlockedEdgeDataList) do
    OrderedEdges[#OrderedEdges + 1] = self:BuildEdgeViewData(EdgeData)
  end
  local bHasUsableSnapshot = self.bConfigReady and self.bServerSnapshotReady
  return {
    CurrentGemID = NormalizedGemID,
    CurrentGem = self:BuildNodeViewData(NormalizedGemID, "Current", true),
    OrderedEdges = OrderedEdges,
    UndiscoveredCount = self.bServerSnapshotReady and UndiscoveredCount or nil,
    bOwnershipStateAvailable = self:IsOwnershipStateAvailable(),
    bConfigReady = self.bConfigReady,
    bServerSnapshotReady = self.bServerSnapshotReady,
    bHasUsableSnapshot = bHasUsableSnapshot,
    LoadState = self.LoadState,
    ErrorCode = self.ErrorCode,
    DataVersion = self.DataVersion,
    AffectedGemIDs = CopyArray(self.AffectedGemIDs)
  }
end

function s_WP_GD_GemChainSystem:GetGemChainBriefData(GemID)
  local ViewData = self:GetGemChainViewData(GemID)
  return {
    CurrentGemID = ViewData.CurrentGemID,
    MainEdge = ViewData.OrderedEdges[1],
    AdditionalUnlockedCount = math.max(#ViewData.OrderedEdges - 1, 0),
    UndiscoveredCount = ViewData.UndiscoveredCount,
    bConfigReady = ViewData.bConfigReady,
    bServerSnapshotReady = ViewData.bServerSnapshotReady,
    bHasUsableSnapshot = ViewData.bHasUsableSnapshot,
    LoadState = ViewData.LoadState,
    ErrorCode = ViewData.ErrorCode,
    DataVersion = ViewData.DataVersion,
    AffectedGemIDs = CopyArray(ViewData.AffectedGemIDs)
  }
end

function s_WP_GD_GemChainSystem:HasGemChainSource(GemID)
  local SourceEdgeKeys = self.GemChainSourceIndex[NormalizePositiveInteger(GemID) or 0]
  return nil ~= SourceEdgeKeys and #SourceEdgeKeys > 0
end

function s_WP_GD_GemChainSystem:HasGemChainRelation(GemID)
  return self:HasGemChainSource(GemID)
end

function s_WP_GD_GemChainSystem:GetCompendiumIDByGemID(GemID)
  local NormalizedGemID = NormalizePositiveInteger(GemID)
  if not NormalizedGemID then
    return nil
  end
  if not self.bCompendiumIndexReady then
    self.bCompendiumIndexReady = self:BuildGemCompendiumIndexes()
  end
  local CompendiumID = self.GemIDToCompendiumID[NormalizedGemID]
  if not CompendiumID and not self.MissingCompendiumMappingWarned[NormalizedGemID] then
    self.MissingCompendiumMappingWarned[NormalizedGemID] = true
    _SP.Logger.Log("s_WP_GD_GemChainSystem:GetCompendiumIDByGemID missing mapping, GemID=%s", tostring(NormalizedGemID))
  end
  return CompendiumID
end

function s_WP_GD_GemChainSystem:GetGemIDByCompendiumID(CompendiumID)
  if not self.bCompendiumIndexReady then
    self.bCompendiumIndexReady = self:BuildGemCompendiumIndexes()
  end
  return self.CompendiumIDToGemID[NormalizePositiveInteger(CompendiumID) or 0]
end

function s_WP_GD_GemChainSystem:RegisterGemChainChangedEvent(LuaObject, Callback)
  return self.GemChainChangedEvent:Register(LuaObject, Callback)
end

function s_WP_GD_GemChainSystem:UnRegisterGemChainChangedEvent(BindID)
  self.GemChainChangedEvent:UnRegister(BindID)
end

function s_WP_GD_GemChainSystem:NotifyGemChainChanged(AffectedGemIDSet, bIncrementVersion)
  if bIncrementVersion then
    self.DataVersion = self.DataVersion + 1
  end
  local AffectedGemIDs = {}
  for GemID in pairs(AffectedGemIDSet or {}) do
    AffectedGemIDs[#AffectedGemIDs + 1] = GemID
  end
  table.sort(AffectedGemIDs)
  self.AffectedGemIDs = AffectedGemIDs
  local Payload = {
    LoadState = self.LoadState,
    ErrorCode = self.ErrorCode,
    DataVersion = self.DataVersion,
    AffectedGemIDs = CopyArray(AffectedGemIDs),
    bConfigReady = self.bConfigReady,
    bServerSnapshotReady = self.bServerSnapshotReady,
    bHasUsableSnapshot = self.bConfigReady and self.bServerSnapshotReady
  }
  self.GemChainChangedEvent:Broadcast(Payload)
end

return s_WP_GD_GemChainSystem
