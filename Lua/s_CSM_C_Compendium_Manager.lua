local s_CSM_C_Compendium_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local UnlockState = _SP.MsgEnum.EnmCompendiumUnlockState
local ValidUnlockStates = {
  [UnlockState.ENM_CUS_LOCKED] = true,
  [UnlockState.ENM_CUS_COLLECTING] = true,
  [UnlockState.ENM_CUS_UNLOCKED] = true
}
local CompendiumLoadState = {
  ConfigNotReady = "ConfigNotReady",
  Requesting = "Requesting",
  Ready = "Ready",
  Failed = "Failed"
}
local ERROR_CONFIG_NOT_READY = -1
local ERROR_NETWORK_SYSTEM_NOT_READY = -2
local ERROR_INVALID_FULL_DATA = -3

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

function s_CSM_C_Compendium_Manager:OnConstruct()
  self.CompendiumDataMap = {}
  self.PendingCompendiumStateMap = {}
  self.CompendiumDataNetWork = nil
  self.InitWaitingHandle = nil
  self.bConfigReady = false
  self.bDataReady = false
  self.bWaitingForFullResponse = false
  self.bDisconnected = false
  self.LoadState = CompendiumLoadState.ConfigNotReady
  self.LastRequestErrorCode = nil
  self.DataVersion = 0
  self.bConfigReady = self:_InitCompendiumData()
  if not self.bConfigReady then
    self.LastRequestErrorCode = ERROR_CONFIG_NOT_READY
  end
end

function s_CSM_C_Compendium_Manager:OnInitializeNetworkData(WaitingList)
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:OnInitializeNetworkData skipped in non-network mode")
    return
  end
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:OnInitializeNetworkData, Key = CompendiumDataInit")
  if WaitingList then
    self.InitWaitingHandle = WaitingList:RegisterWaitingList("CompendiumDataInit")
  end
  self.CompendiumDataNetWork = self.ParentSubModule:GetSubModuleSystem("Compendium_NetWork")
  if not self.CompendiumDataNetWork then
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:OnInitializeNetworkData Compendium_NetWork is nil")
    self:HandleFullRequestFailure(ERROR_NETWORK_SYSTEM_NOT_READY)
    return
  end
  if not self:RequestCompendiumDataIfNeed() then
    self:_CompleteInitialRequestWait()
  end
end

function s_CSM_C_Compendium_Manager:OnUnInitialize()
  self:_CompleteInitialRequestWait()
  self.CompendiumDataMap = {}
  self.PendingCompendiumStateMap = {}
  self.CompendiumDataNetWork = nil
  self.InitWaitingHandle = nil
  self.bConfigReady = false
  self.bDataReady = false
  self.bWaitingForFullResponse = false
  self.bDisconnected = false
  self.LoadState = CompendiumLoadState.ConfigNotReady
  self.LastRequestErrorCode = nil
  self.DataVersion = 0
end

function s_CSM_C_Compendium_Manager:_CompleteInitialRequestWait()
  if not self.InitWaitingHandle then
    return
  end
  self.InitWaitingHandle:OnWaitingOver()
  self.InitWaitingHandle = nil
end

function s_CSM_C_Compendium_Manager:IsDataReady()
  return self.bDataReady == true
end

function s_CSM_C_Compendium_Manager:IsWaitingForFullResponse()
  return self.bWaitingForFullResponse == true
end

function s_CSM_C_Compendium_Manager:GetLastRequestErrorCode()
  return self.LastRequestErrorCode
end

function s_CSM_C_Compendium_Manager:GetLoadSnapshot()
  return {
    LoadState = self.LoadState,
    ErrorCode = self.LastRequestErrorCode,
    DataVersion = self.DataVersion,
    bHasUsableSnapshot = self.bDataReady == true
  }
end

function s_CSM_C_Compendium_Manager:RequestCompendiumDataIfNeed(bForce)
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:RequestCompendiumDataIfNeed skipped outside network lifecycle")
    return false
  end
  if not self.bConfigReady then
    self.bConfigReady = self:_InitCompendiumData()
  end
  if not self.bConfigReady then
    self.LoadState = CompendiumLoadState.ConfigNotReady
    self.LastRequestErrorCode = ERROR_CONFIG_NOT_READY
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:RequestCompendiumDataIfNeed config is not ready")
    self.ParentSubModule:NotifyCompendiumLoadSnapshotChanged(self:GetLoadSnapshot())
    return false
  end
  if not self.CompendiumDataNetWork then
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:RequestCompendiumDataIfNeed Compendium_NetWork is nil")
    self:HandleFullRequestFailure(ERROR_NETWORK_SYSTEM_NOT_READY)
    return false
  end
  if self.bWaitingForFullResponse then
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:RequestCompendiumDataIfNeed skipped while requesting, force=%s", tostring(true == bForce))
    return false
  end
  if self.LoadState == CompendiumLoadState.Ready and true ~= bForce then
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:RequestCompendiumDataIfNeed skipped because snapshot is ready")
    return false
  end
  local bRequestSent = self.CompendiumDataNetWork:RequestGetCompendiumData()
  if not bRequestSent then
    self:HandleFullRequestFailure(ERROR_NETWORK_SYSTEM_NOT_READY)
    return false
  end
  return true
end

function s_CSM_C_Compendium_Manager:BeginFullRequest()
  self.bWaitingForFullResponse = true
  self.LoadState = CompendiumLoadState.Requesting
  self.LastRequestErrorCode = nil
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:BeginFullRequest data_version=%s, has_usable_snapshot=%s, pending_batches=%s", tostring(self.DataVersion), tostring(true == self.bDataReady), tostring(self:_GetPendingCompendiumUpdateCount()))
  self.ParentSubModule:NotifyCompendiumLoadSnapshotChanged(self:GetLoadSnapshot())
end

function s_CSM_C_Compendium_Manager:HandleFullRequestFailure(ErrorCode)
  self.LastRequestErrorCode = tonumber(ErrorCode)
  self.bWaitingForFullResponse = false
  self.LoadState = CompendiumLoadState.Failed
  local PendingCount = self:_GetPendingCompendiumUpdateCount()
  if self.bDataReady and PendingCount > 0 then
    self:_ReplayPendingCompendiumUpdates()
  end
  self.ParentSubModule:NotifyCompendiumLoadSnapshotChanged(self:GetLoadSnapshot())
  self:_CompleteInitialRequestWait()
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:HandleFullRequestFailure error=%s, pending_count=%s", tostring(self.LastRequestErrorCode), tostring(PendingCount))
end

function s_CSM_C_Compendium_Manager:ReplaceCompendiumDataByNetWork(CompendiumList)
  local FullUpdates, bValid = self:_NormalizeCompendiumUpdates(CompendiumList, "full response", true)
  if not bValid then
    self:HandleFullRequestFailure(ERROR_INVALID_FULL_DATA)
    return false
  end
  local FullCompendiumStateMap = {}
  for CompendiumID in pairs(self.CompendiumDataMap) do
    FullCompendiumStateMap[CompendiumID] = UnlockState.ENM_CUS_LOCKED
  end
  for _, CompendiumInfo in ipairs(FullUpdates) do
    FullCompendiumStateMap[CompendiumInfo.compendium_id] = CompendiumInfo.unlock_state
  end
  local PendingCount = self:_OverlayPendingCompendiumStates(FullCompendiumStateMap)
  local bFirstSnapshot = not self.bDataReady
  local bStateChanged = false
  for CompendiumID, State in pairs(FullCompendiumStateMap) do
    local CompendiumData = self.CompendiumDataMap[CompendiumID]
    if CompendiumData and CompendiumData.State ~= State then
      bStateChanged = true
      break
    end
  end
  self.LastRequestErrorCode = nil
  self.bDataReady = true
  self.bWaitingForFullResponse = false
  self.LoadState = CompendiumLoadState.Ready
  if bFirstSnapshot or bStateChanged then
    self.DataVersion = self.DataVersion + 1
  end
  self:_ApplyCompendiumStateMap(FullCompendiumStateMap, self.DataVersion, false)
  self.ParentSubModule:NotifyCompendiumLoadSnapshotChanged(self:GetLoadSnapshot())
  if bFirstSnapshot then
    self.ParentSubModule:NotifyCompendiumDataReady()
  end
  self:_CompleteInitialRequestWait()
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:ReplaceCompendiumDataByNetWork applied full snapshot, response_count=%s, data_version=%s, pending_batches=%s", tostring(#FullUpdates), tostring(self.DataVersion), tostring(PendingCount))
  return true
end

function s_CSM_C_Compendium_Manager:UpdateCompendiumDataByNetWork(CompendiumList)
  local ValidUpdates = self:_NormalizeCompendiumUpdates(CompendiumList, "increment")
  if 0 == #ValidUpdates then
    return
  end
  if not self.bDataReady or self.bWaitingForFullResponse then
    self:_CachePendingCompendiumUpdates(ValidUpdates)
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:UpdateCompendiumDataByNetWork cached before full response, count=%s", tostring(#ValidUpdates))
    return
  end
  self:_ApplyCompendiumUpdates(ValidUpdates)
end

function s_CSM_C_Compendium_Manager:GetCompendiumData(CompendiumID)
  return self.CompendiumDataMap[CompendiumID]
end

function s_CSM_C_Compendium_Manager:_InitCompendiumData()
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:_InitCompendiumData")
  local CompendiumTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumContentTable)
  if type(CompendiumTable) ~= "table" then
    _SP.Logger.LogCfgError("P_CompendiumContentTable", nil, nil, "s_CSM_C_Compendium_Manager:_InitCompendiumData CompendiumTable is nil")
    return false
  end
  local TypeToCompendiumData = {}
  local SeenCompendiumIDs = {}
  for _, CompendiumRow in pairs(CompendiumTable) do
    local CompendiumID = NormalizePositiveInteger(CompendiumRow and CompendiumRow.ID)
    if not CompendiumID then
      _SP.Logger.LogCfgError("P_CompendiumContentTable", nil, "ID", "s_CSM_C_Compendium_Manager:_InitCompendiumData invalid CompendiumID")
    elseif SeenCompendiumIDs[CompendiumID] then
      _SP.Logger.LogCfgError("P_CompendiumContentTable", CompendiumID, "ID", "s_CSM_C_Compendium_Manager:_InitCompendiumData duplicate CompendiumID=%s", tostring(CompendiumID))
    else
      SeenCompendiumIDs[CompendiumID] = true
      local CompendiumData = self:_BuildCompendiumData(CompendiumID, CompendiumRow)
      local CompendiumType = NormalizePositiveInteger(CompendiumData and CompendiumData.CompendiumType)
      if not CompendiumData or not CompendiumData:IsValid() then
        _SP.Logger.LogCfgError("P_CompendiumContentTable", CompendiumID, nil, "s_CSM_C_Compendium_Manager:_InitCompendiumData invalid entry")
      elseif not self.ParentSubModule:IsCompendiumTypeSupported(CompendiumType) then
        _SP.Logger.LogCfgError("P_CompendiumContentTable", CompendiumID, "CompendiumTypeId", "s_CSM_C_Compendium_Manager:_InitCompendiumData unsupported CompendiumType=%s from CompendiumTypeId=%s", tostring(CompendiumType), tostring(CompendiumData.CompendiumTypeId))
      else
        self.CompendiumDataMap[CompendiumID] = CompendiumData
        local CompendiumDataList = TypeToCompendiumData[CompendiumType]
        if not CompendiumDataList then
          CompendiumDataList = {}
          TypeToCompendiumData[CompendiumType] = CompendiumDataList
        end
        CompendiumDataList[#CompendiumDataList + 1] = CompendiumData
      end
    end
  end
  for CompendiumType, CompendiumDataList in pairs(TypeToCompendiumData) do
    local HandleSystem = self.ParentSubModule:FindHandleSystemByCompendiumType(CompendiumType)
    if HandleSystem then
      HandleSystem:InitCompendiumDataList(CompendiumDataList)
    end
  end
  return true
end

function s_CSM_C_Compendium_Manager:_BuildCompendiumData(CompendiumID, CompendiumRow)
  return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CompendiumDataClassPath).New(CompendiumID, CompendiumRow)
end

function s_CSM_C_Compendium_Manager:_NormalizeCompendiumUpdates(CompendiumList, SourceDescription, bStrict)
  local ValidUpdateMap = {}
  if type(CompendiumList) ~= "table" then
    _SP.Logger.Log("s_CSM_C_Compendium_Manager:_NormalizeCompendiumUpdates invalid list from %s", tostring(SourceDescription))
    return {}, false
  end
  local SeenCompendiumIDs = {}
  local bValid = true
  for _, CompendiumInfo in ipairs(CompendiumList) do
    local CompendiumID = NormalizePositiveInteger(CompendiumInfo and CompendiumInfo.compendium_id)
    local State = CompendiumInfo and tonumber(CompendiumInfo.unlock_state)
    if not CompendiumID then
      bValid = false
      _SP.Logger.Log("s_CSM_C_Compendium_Manager:_NormalizeCompendiumUpdates invalid CompendiumID from %s", tostring(SourceDescription))
    elseif SeenCompendiumIDs[CompendiumID] then
      if bStrict then
        bValid = false
      end
      _SP.Logger.Log("s_CSM_C_Compendium_Manager:_NormalizeCompendiumUpdates duplicate CompendiumID=%s from %s, latest valid state wins", tostring(CompendiumID), tostring(SourceDescription))
      if ValidUnlockStates[State] then
        ValidUpdateMap[CompendiumID] = State
      else
        bValid = false
      end
    else
      SeenCompendiumIDs[CompendiumID] = true
      if not self.CompendiumDataMap[CompendiumID] then
        bValid = false
        _SP.Logger.Log("s_CSM_C_Compendium_Manager:_NormalizeCompendiumUpdates unknown CompendiumID=%s from %s", tostring(CompendiumID), tostring(SourceDescription))
      elseif not ValidUnlockStates[State] then
        bValid = false
        _SP.Logger.Log("s_CSM_C_Compendium_Manager:_NormalizeCompendiumUpdates invalid state=%s, CompendiumID=%s from %s", tostring(State), tostring(CompendiumID), tostring(SourceDescription))
      else
        ValidUpdateMap[CompendiumID] = State
      end
    end
  end
  local CompendiumIDs = {}
  for CompendiumID in pairs(ValidUpdateMap) do
    CompendiumIDs[#CompendiumIDs + 1] = CompendiumID
  end
  table.sort(CompendiumIDs)
  local ValidUpdates = {}
  for _, CompendiumID in ipairs(CompendiumIDs) do
    ValidUpdates[#ValidUpdates + 1] = {
      compendium_id = CompendiumID,
      unlock_state = ValidUpdateMap[CompendiumID]
    }
  end
  return ValidUpdates, bValid
end

function s_CSM_C_Compendium_Manager:OnDisconnected()
  self.bDisconnected = true
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:OnDisconnected retaining compendium state, load_state=%s, data_version=%s", tostring(self.LoadState), tostring(self.DataVersion))
end

function s_CSM_C_Compendium_Manager:OnEstablished()
  if not self.bDisconnected then
    return
  end
  self.bDisconnected = false
  self.bWaitingForFullResponse = false
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:OnEstablished reconnect detected, requesting full snapshot")
  self:RequestCompendiumDataIfNeed(true)
end

function s_CSM_C_Compendium_Manager:_ApplyCompendiumStateMap(CompendiumStateMap, DataVersion, bNotifyDetailedChanges)
  local CompendiumIDs = {}
  for CompendiumID in pairs(CompendiumStateMap) do
    CompendiumIDs[#CompendiumIDs + 1] = CompendiumID
  end
  table.sort(CompendiumIDs)
  local CompendiumUpdates = {}
  for _, CompendiumID in ipairs(CompendiumIDs) do
    CompendiumUpdates[#CompendiumUpdates + 1] = {
      compendium_id = CompendiumID,
      unlock_state = CompendiumStateMap[CompendiumID]
    }
  end
  self:_ApplyCompendiumUpdates(CompendiumUpdates, DataVersion, bNotifyDetailedChanges)
end

function s_CSM_C_Compendium_Manager:_ApplyCompendiumUpdates(CompendiumUpdates, DataVersion, bNotifyDetailedChanges)
  local TypeToDirtyCompendiumIds = {}
  local DirtyCompendiumIdsAll = {}
  local EntryChanges = {}
  for _, CompendiumInfo in ipairs(CompendiumUpdates) do
    local CompendiumData = self.CompendiumDataMap[CompendiumInfo.compendium_id]
    local OldState = CompendiumData and CompendiumData.State or nil
    if CompendiumData and CompendiumData:SetState(CompendiumInfo.unlock_state) then
      local CompendiumType = CompendiumData.CompendiumType
      local DirtyCompendiumIds = TypeToDirtyCompendiumIds[CompendiumType]
      if not DirtyCompendiumIds then
        DirtyCompendiumIds = {}
        TypeToDirtyCompendiumIds[CompendiumType] = DirtyCompendiumIds
      end
      DirtyCompendiumIds[#DirtyCompendiumIds + 1] = CompendiumData.CompendiumID
      DirtyCompendiumIdsAll[#DirtyCompendiumIdsAll + 1] = CompendiumData.CompendiumID
      EntryChanges[#EntryChanges + 1] = {
        CompendiumID = CompendiumData.CompendiumID,
        CompendiumType = CompendiumData.CompendiumType,
        CompendiumTypeId = CompendiumData.CompendiumTypeId,
        OldState = OldState,
        NewState = CompendiumData.State
      }
    end
  end
  if 0 == #EntryChanges then
    return false
  end
  if nil == DataVersion then
    self.DataVersion = self.DataVersion + 1
    DataVersion = self.DataVersion
  end
  for _, EntryChange in ipairs(EntryChanges) do
    EntryChange.DataVersion = DataVersion
  end
  local DirtyCompendiumTypes = {}
  for CompendiumType, DirtyCompendiumIds in pairs(TypeToDirtyCompendiumIds) do
    local HandleSystem = self.ParentSubModule:FindHandleSystemByCompendiumType(CompendiumType)
    if HandleSystem then
      HandleSystem:OnCompendiumStateUpdate(DirtyCompendiumIds)
    end
    DirtyCompendiumTypes[#DirtyCompendiumTypes + 1] = CompendiumType
  end
  table.sort(DirtyCompendiumIdsAll)
  table.sort(DirtyCompendiumTypes)
  table.sort(EntryChanges, function(Left, Right)
    return Left.CompendiumID < Right.CompendiumID
  end)
  if false ~= bNotifyDetailedChanges then
    self.ParentSubModule:NotifyCompendiumEntriesDetailedChanged(EntryChanges)
  end
  self.ParentSubModule:NotifyCompendiumEntriesChanged(DirtyCompendiumIdsAll)
  self.ParentSubModule:NotifyCompendiumTypeProgressChanged(DirtyCompendiumTypes)
  _SP.Logger.Log("s_CSM_C_Compendium_Manager:_ApplyCompendiumUpdates applied changes, changed_entries=%s, affected_types=%s, data_version=%s", tostring(#EntryChanges), tostring(#DirtyCompendiumTypes), tostring(DataVersion))
  return true
end

function s_CSM_C_Compendium_Manager:_CachePendingCompendiumUpdates(CompendiumUpdates)
  for _, CompendiumInfo in ipairs(CompendiumUpdates or {}) do
    local CompendiumData = self.CompendiumDataMap[CompendiumInfo.compendium_id]
    local CompendiumTypeId = CompendiumData and CompendiumData.CompendiumTypeId or nil
    if CompendiumTypeId then
      local GroupStateMap = self.PendingCompendiumStateMap[CompendiumTypeId]
      if not GroupStateMap then
        GroupStateMap = {}
        self.PendingCompendiumStateMap[CompendiumTypeId] = GroupStateMap
      end
      GroupStateMap[CompendiumInfo.compendium_id] = CompendiumInfo.unlock_state
    end
  end
end

function s_CSM_C_Compendium_Manager:_OverlayPendingCompendiumStates(CompendiumStateMap)
  local PendingCount = 0
  for _, GroupStateMap in pairs(self.PendingCompendiumStateMap) do
    for CompendiumID, State in pairs(GroupStateMap) do
      CompendiumStateMap[CompendiumID] = State
      PendingCount = PendingCount + 1
    end
  end
  self.PendingCompendiumStateMap = {}
  return PendingCount
end

function s_CSM_C_Compendium_Manager:_ReplayPendingCompendiumUpdates()
  local PendingStateMap = {}
  self:_OverlayPendingCompendiumStates(PendingStateMap)
  if next(PendingStateMap) then
    self:_ApplyCompendiumStateMap(PendingStateMap, nil, true)
  end
end

function s_CSM_C_Compendium_Manager:_GetPendingCompendiumUpdateCount()
  local Count = 0
  for _, GroupStateMap in pairs(self.PendingCompendiumStateMap) do
    for _ in pairs(GroupStateMap) do
      Count = Count + 1
    end
  end
  return Count
end

return s_CSM_C_Compendium_Manager
