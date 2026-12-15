local s_CSM_V_VehicleSequenceManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_V_VehicleSequenceManager:OnConstruct(waitingList)
  self._SPSequenceSystem = nil
  self._LoadedSequenceHandleMap = {}
  self._LoadWaitingHandleMap = {}
  self._UnloadedSequenceHandleMap = {}
  self._UnloadWaitingHandleMap = {}
  self._ManagedSequenceIDMap = {}
  self._SequenceUseCountMap = {}
  self._PendingPlaySequenceID = nil
  self._CurrentPlayingSequenceID = nil
end

function s_CSM_V_VehicleSequenceManager:OnInitialize(waitingList)
end

function s_CSM_V_VehicleSequenceManager:OnInitializeNetworkData(waitingList)
end

function s_CSM_V_VehicleSequenceManager:OnActive()
end

function s_CSM_V_VehicleSequenceManager:OnClear(waitingList)
  self:_FinishAllSequenceLoads()
  _SP.SPUtil.ResetTable(self._SequenceUseCountMap)
  self._PendingPlaySequenceID = nil
  self:_StopCurrentSequence()
  self:_UnloadManagedSequences(waitingList)
end

function s_CSM_V_VehicleSequenceManager:OnUnInitialize()
  self:_FinishAllSequenceLoads()
  _SP.SPUtil.ResetTable(self._SequenceUseCountMap)
  self:_StopCurrentSequence()
  self:_UnloadManagedSequences(nil)
  self:_FinishAllSequenceUnloads()
  self._PendingPlaySequenceID = nil
  self._SPSequenceSystem = nil
end

function s_CSM_V_VehicleSequenceManager:_GetSequenceID()
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  return SubModuleConfig and SubModuleConfig.SequenceID or nil
end

function s_CSM_V_VehicleSequenceManager:_GetSPSequenceSystem()
  if self._SPSequenceSystem ~= nil then
    return self._SPSequenceSystem
  end
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  if nil ~= SPSequenceManager then
    self._SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  end
  return self._SPSequenceSystem
end

function s_CSM_V_VehicleSequenceManager:_ResolveSequenceID(SequenceID)
  if type(SequenceID) == "number" and SequenceID > 0 and 0 == SequenceID % 1 then
    return SequenceID
  end
  return self:_GetSequenceID()
end

function s_CSM_V_VehicleSequenceManager:PreloadVehicleSequence(WaitingList, SequenceID)
  SequenceID = self:_ResolveSequenceID(SequenceID)
  if not self:_PreloadSequence(WaitingList, SequenceID) then
    return false
  end
  self._SequenceUseCountMap[SequenceID] = (self._SequenceUseCountMap[SequenceID] or 0) + 1
  return true
end

function s_CSM_V_VehicleSequenceManager:UnloadVehicleSequence(WaitingList, SequenceID)
  SequenceID = self:_ResolveSequenceID(SequenceID)
  if nil == SequenceID or SequenceID <= 0 then
    _SP.Logger.LogError("s_CSM_V_VehicleSequenceManager:UnloadVehicleSequence invalid Sequence config")
    return false
  end
  local UseCount = self._SequenceUseCountMap[SequenceID] or 0
  if UseCount <= 0 then
    _SP.Logger.LogWarn("s_CSM_V_VehicleSequenceManager:UnloadVehicleSequence unmatched preload: %s", tostring(SequenceID))
    return false
  end
  if UseCount > 1 then
    self._SequenceUseCountMap[SequenceID] = UseCount - 1
    return true
  end
  self._SequenceUseCountMap[SequenceID] = nil
  self:_FinishSequenceLoad(SequenceID)
  if self._PendingPlaySequenceID == SequenceID then
    self._PendingPlaySequenceID = nil
  end
  if self._CurrentPlayingSequenceID == SequenceID then
    self:_StopCurrentSequence()
  end
  if not self._ManagedSequenceIDMap[SequenceID] then
    return true
  end
  self:_UnloadSequence(WaitingList, SequenceID)
  return true
end

function s_CSM_V_VehicleSequenceManager:_PreloadSequence(waitingList, SequenceID)
  SequenceID = self:_ResolveSequenceID(SequenceID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SequenceID or SequenceID <= 0 or nil == SPSequenceSystem then
    _SP.Logger.LogError("s_CSM_V_VehicleSequenceManager:_PreloadSequence invalid Sequence config or SPSequenceSystem")
    return false
  end
  if SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
    return true
  end
  if nil ~= self._LoadedSequenceHandleMap[SequenceID] then
    if nil ~= waitingList then
      local WaitingHandleList = self._LoadWaitingHandleMap[SequenceID]
      if nil == WaitingHandleList then
        WaitingHandleList = {}
        self._LoadWaitingHandleMap[SequenceID] = WaitingHandleList
      end
      WaitingHandleList[#WaitingHandleList + 1] = waitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. "LoadVehicleSequence" .. tostring(SequenceID))
    end
    return true
  end
  local bAlreadyLoading = SPSequenceSystem:IsSPSequenceLoading(SequenceID)
  local LoadedSequenceHandleID = SPSequenceSystem:RegisterSPSequenceLoadedCallback(SequenceID, self, self.OnSPSequenceLoaded)
  if nil == LoadedSequenceHandleID then
    _SP.Logger.LogError("s_CSM_V_VehicleSequenceManager:_PreloadSequence failed to register loaded callback")
    return false
  end
  self._LoadedSequenceHandleMap[SequenceID] = LoadedSequenceHandleID
  if nil ~= waitingList then
    self._LoadWaitingHandleMap[SequenceID] = {
      waitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. "LoadVehicleSequence" .. tostring(SequenceID))
    }
  end
  if bAlreadyLoading then
    return true
  end
  self._ManagedSequenceIDMap[SequenceID] = true
  if not SPSequenceSystem:LoadSPSequence(SequenceID, self.ParentSubModule.SubModulePath) then
    self._ManagedSequenceIDMap[SequenceID] = nil
    self:_FinishSequenceLoad(SequenceID)
    if self._PendingPlaySequenceID == SequenceID then
      if SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
        self:_PlaySequence(SequenceID)
      else
        self._PendingPlaySequenceID = nil
      end
    end
    return SPSequenceSystem:HasSPSequenceLoaded(SequenceID)
  end
  return true
end

function s_CSM_V_VehicleSequenceManager:OnSPSequenceLoaded(SequenceID)
  self:_FinishSequenceLoad(SequenceID)
  if self._PendingPlaySequenceID == SequenceID then
    self:_PlaySequence(SequenceID)
  end
end

function s_CSM_V_VehicleSequenceManager:_FinishSequenceLoad(SequenceID)
  local LoadWaitingHandleList = self._LoadWaitingHandleMap[SequenceID]
  if nil ~= LoadWaitingHandleList then
    for _, LoadWaitingHandle in ipairs(LoadWaitingHandleList) do
      LoadWaitingHandle:OnWaitingOver()
    end
    self._LoadWaitingHandleMap[SequenceID] = nil
  end
  local LoadedSequenceHandleID = self._LoadedSequenceHandleMap[SequenceID]
  if nil ~= LoadedSequenceHandleID then
    local SPSequenceSystem = self:_GetSPSequenceSystem()
    if nil ~= SPSequenceSystem then
      SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(SequenceID, LoadedSequenceHandleID)
    end
    self._LoadedSequenceHandleMap[SequenceID] = nil
  end
end

function s_CSM_V_VehicleSequenceManager:_FinishAllSequenceLoads()
  local SequenceIDList = {}
  for SequenceID in pairs(self._LoadedSequenceHandleMap) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:_FinishSequenceLoad(SequenceID)
  end
end

function s_CSM_V_VehicleSequenceManager:_UnloadSequence(waitingList, SequenceID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SPSequenceSystem then
    self._ManagedSequenceIDMap[SequenceID] = nil
    return
  end
  if not SPSequenceSystem:HasSPSequenceLoaded(SequenceID) and not SPSequenceSystem:IsSPSequenceLoading(SequenceID) then
    self._ManagedSequenceIDMap[SequenceID] = nil
    return
  end
  if nil ~= self._UnloadedSequenceHandleMap[SequenceID] then
    return
  end
  local UnloadedSequenceHandleID = SPSequenceSystem:RegisterSPSequenceUnloadedCallback(SequenceID, self, self.OnSPSequenceUnloaded)
  if nil == UnloadedSequenceHandleID then
    _SP.Logger.LogError("s_CSM_V_VehicleSequenceManager:_UnloadSequence failed to register unloaded callback")
    SPSequenceSystem:UnLoadSPSequence(SequenceID)
    self._ManagedSequenceIDMap[SequenceID] = nil
    return
  end
  self._UnloadedSequenceHandleMap[SequenceID] = UnloadedSequenceHandleID
  if nil ~= waitingList then
    self._UnloadWaitingHandleMap[SequenceID] = waitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. "UnloadVehicleSequence" .. tostring(SequenceID))
  end
  SPSequenceSystem:UnLoadSPSequence(SequenceID)
end

function s_CSM_V_VehicleSequenceManager:_UnloadManagedSequences(waitingList)
  local SequenceIDList = {}
  for SequenceID in pairs(self._ManagedSequenceIDMap) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:_UnloadSequence(waitingList, SequenceID)
  end
end

function s_CSM_V_VehicleSequenceManager:OnSPSequenceUnloaded(SequenceID)
  self:_FinishSequenceUnload(SequenceID)
end

function s_CSM_V_VehicleSequenceManager:_FinishSequenceUnload(SequenceID)
  local UnloadWaitingHandle = self._UnloadWaitingHandleMap[SequenceID]
  if nil ~= UnloadWaitingHandle then
    UnloadWaitingHandle:OnWaitingOver()
    self._UnloadWaitingHandleMap[SequenceID] = nil
  end
  local UnloadedSequenceHandleID = self._UnloadedSequenceHandleMap[SequenceID]
  if nil ~= UnloadedSequenceHandleID then
    local SPSequenceSystem = self:_GetSPSequenceSystem()
    if nil ~= SPSequenceSystem then
      SPSequenceSystem:UnRegisterSPSequenceUnloadedCallback(SequenceID, UnloadedSequenceHandleID)
    end
    self._UnloadedSequenceHandleMap[SequenceID] = nil
  end
  self._ManagedSequenceIDMap[SequenceID] = nil
end

function s_CSM_V_VehicleSequenceManager:_FinishAllSequenceUnloads()
  local SequenceIDList = {}
  for SequenceID in pairs(self._UnloadedSequenceHandleMap) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:_FinishSequenceUnload(SequenceID)
  end
end

function s_CSM_V_VehicleSequenceManager:_PlaySequence(SequenceID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SPSequenceSystem or not SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
    return false
  end
  if nil ~= self._CurrentPlayingSequenceID and self._CurrentPlayingSequenceID ~= SequenceID then
    SPSequenceSystem:StopSPSequence(self._CurrentPlayingSequenceID)
  end
  self._PendingPlaySequenceID = nil
  self._CurrentPlayingSequenceID = SequenceID
  SPSequenceSystem:PlaySPSequence(SequenceID)
  return true
end

function s_CSM_V_VehicleSequenceManager:_StopCurrentSequence()
  if self._CurrentPlayingSequenceID == nil then
    return
  end
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil ~= SPSequenceSystem then
    SPSequenceSystem:StopSPSequence(self._CurrentPlayingSequenceID)
  end
  self._CurrentPlayingSequenceID = nil
end

function s_CSM_V_VehicleSequenceManager:OpenVehicleSequence(SequenceID)
  SequenceID = self:_ResolveSequenceID(SequenceID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SequenceID or SequenceID <= 0 or nil == SPSequenceSystem then
    _SP.Logger.LogError("s_CSM_V_VehicleSequenceManager:OpenVehicleSequence invalid Sequence config or SPSequenceSystem")
    return false
  end
  if SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
    return self:_PlaySequence(SequenceID)
  end
  self._PendingPlaySequenceID = SequenceID
  if not self:_PreloadSequence(nil, SequenceID) then
    if self._PendingPlaySequenceID == SequenceID then
      self._PendingPlaySequenceID = nil
    end
    return false
  end
  return true
end

function s_CSM_V_VehicleSequenceManager:SwitchHorseTeamState(StateID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SPSequenceSystem then
    _SP.Logger.LogError("s_CSM_V_VehicleSequenceManager:SwitchHorseTeamState SPSequenceSystem is nil")
    return false
  end
  SPSequenceSystem:HorseTeam_ToState(StateID)
  return true
end

return s_CSM_V_VehicleSequenceManager
