local s_CSM_FNPC_FunctionalNPCCondition = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_FunctionalNPCCondition:OnConstruct()
  local RawConditionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCConditionTable)
  self.ConditionSetWithNPCType = {}
  for _, RawConditionData in pairs(RawConditionTable) do
    local NPCType = RawConditionData.Type
    local ConditionSet = self.ConditionSetWithNPCType[NPCType]
    if not ConditionSet then
      ConditionSet = {}
      self.ConditionSetWithNPCType[NPCType] = ConditionSet
    end
    if ConditionSet[RawConditionData.TemplateID] ~= nil then
      _SP.Logger.LogError("s_CSM_FNPC_FunctionalNPCCondition:Construct config error, type:%d, template id:%d already exist", NPCType, RawConditionData.TemplateID)
    end
    local ConditionData = {}
    ConditionData.UnlockConditionID = RawConditionData.UnlockConditionID
    ConditionSet[RawConditionData.TemplateID] = ConditionData
  end
  self.ConditionSatisfyDelegates = {}
  local NPCTypes = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  for _, v in pairs(NPCTypes) do
    self.ConditionSatisfyDelegates[v] = _SP.DeclarationUtil.LuaDelegate()
  end
  self.FunctionalNPCUnlockDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ConditionCacheMapping = {}
  self.PendingUnlockConditionIDSet = {}
  self._reusableIdSet = {}
end

function s_CSM_FNPC_FunctionalNPCCondition:OnInitialize()
  self.ConditionSystem = _SP.ModuleManager:GetSubModule("GlobalEvent")
  if self.ConditionSystem then
    self.OnConditionChangeHandle = self.ConditionSystem:RegisterUnlockConditionChange(self, self.OnUnlockConditionChange)
  else
    _SP.Logger.LogWarn("s_CSM_FNPC_FunctionalNPCCondition:OnInitialize, can not find GlobalEvent sub module")
  end
end

function s_CSM_FNPC_FunctionalNPCCondition:OnUnInitialize()
  self.ConditionCacheMapping = {}
  if self.OnConditionChangeHandle ~= nil then
    self.ConditionSystem:UnregisterUnlockConditionChange(self.OnConditionChangeHandle)
    self.OnConditionChangeHandle = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_FNPC_FunctionalNPCCondition:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_FNPC_FunctionalNPCCondition:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  local idSet = self._reusableIdSet
  for _, PendingUnlockConditionID in ipairs(self.PendingUnlockConditionIDSet) do
    local FunctionalNPCMapping = self.ConditionCacheMapping[PendingUnlockConditionID]
    if FunctionalNPCMapping then
      for _, CacheData in pairs(FunctionalNPCMapping) do
        idSet[CacheData.InstanceID] = true
        for _, SpawnDelegateData in ipairs(CacheData.SpawnDelegates) do
          SpawnDelegateData.Delegate:Broadcast(SpawnDelegateData[1], SpawnDelegateData[2], SpawnDelegateData[3], SpawnDelegateData[4])
        end
      end
      self.ConditionCacheMapping[PendingUnlockConditionID] = nil
    end
  end
  for i = #self.PendingUnlockConditionIDSet, 1, -1 do
    self.PendingUnlockConditionIDSet[i] = nil
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  local NewSpawnInstanceIdSet
  for id in pairs(idSet) do
    NewSpawnInstanceIdSet = NewSpawnInstanceIdSet or {}
    NewSpawnInstanceIdSet[#NewSpawnInstanceIdSet + 1] = id
    idSet[id] = nil
  end
  if NewSpawnInstanceIdSet then
    self.FunctionalNPCUnlockDelegate:Broadcast(NewSpawnInstanceIdSet)
  end
end

function s_CSM_FNPC_FunctionalNPCCondition:RegisterConditionSatisfy(NPCType, luaobject, callback, ...)
  self.ConditionSatisfyDelegates[NPCType]:Bind(luaobject, callback, ...)
end

function s_CSM_FNPC_FunctionalNPCCondition:RegisterFunctionalNPCUnlock(luaObject, callback)
  return self.FunctionalNPCUnlockDelegate:Register(luaObject, callback)
end

function s_CSM_FNPC_FunctionalNPCCondition:UnregisterFunctionalNPCUnlock(BindID)
  self.FunctionalNPCUnlockDelegate:UnRegister(BindID)
end

function s_CSM_FNPC_FunctionalNPCCondition:CheckConditionSatisfy(NPCInstanceData, Delegate, ...)
  local bConditionSatisfy = self:IsConditionSatisfy(NPCInstanceData.TemplateID, NPCInstanceData.Type)
  if bConditionSatisfy then
    Delegate:Broadcast(...)
  else
    local ConditionData = self.ConditionSetWithNPCType[NPCInstanceData.Type][NPCInstanceData.TemplateID]
    local UnlockConditionID = ConditionData.UnlockConditionID
    local FunctionalNPCMapping = self.ConditionCacheMapping[UnlockConditionID]
    if not FunctionalNPCMapping then
      FunctionalNPCMapping = {}
      self.ConditionCacheMapping[UnlockConditionID] = FunctionalNPCMapping
    end
    local Data = FunctionalNPCMapping[NPCInstanceData.ID]
    if not Data then
      Data = {}
      Data.InstanceID = NPCInstanceData.ID
      Data.SpawnDelegates = {}
      FunctionalNPCMapping[Data.InstanceID] = Data
    end
    local entry = {Delegate = Delegate}
    entry[1], entry[2], entry[3], entry[4] = ...
    Data.SpawnDelegates[#Data.SpawnDelegates + 1] = entry
  end
end

function s_CSM_FNPC_FunctionalNPCCondition:IsConditionSatisfy(TemplateID, NPCType)
  local ConditionDataSet = self.ConditionSetWithNPCType[NPCType]
  if not ConditionDataSet then
    return true
  end
  local ConditionData = ConditionDataSet[TemplateID]
  if not ConditionData then
    return true
  end
  if not self.ConditionSystem then
    return true
  end
  return self.ConditionSystem:IsUnlockConditionReached(ConditionData.UnlockConditionID)
end

function s_CSM_FNPC_FunctionalNPCCondition:OnUnlockConditionChange(UnlockConditionID, bConditionSatisfy)
  if not bConditionSatisfy then
    return
  end
  self.PendingUnlockConditionIDSet[#self.PendingUnlockConditionIDSet + 1] = UnlockConditionID
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_CSM_FNPC_FunctionalNPCCondition:UnloadConditionCache(NPCInstanceData)
  local ConditionID = NPCInstanceData.TemplateID
  local FunctionalNPCMapping = self.ConditionCacheMapping[ConditionID]
  if FunctionalNPCMapping then
    local InstanceID = NPCInstanceData.ID
    FunctionalNPCMapping[InstanceID] = nil
  end
end

return s_CSM_FNPC_FunctionalNPCCondition
