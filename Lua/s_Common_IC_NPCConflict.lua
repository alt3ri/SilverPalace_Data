local TaskConflictSource = require("Module/CommonSubModule/SubModule_InstanceConflict/ConflictSources/s_Common_IC_TaskConflictSource")
local AffinityConflictSource = require("Module/CommonSubModule/SubModule_InstanceConflict/ConflictSources/s_Common_IC_AffinityConflictSource")
local LogPrefixStr = "[s_Common_IC_NPCConflict]"
local s_Common_IC_NPCConflict = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_IC_NPCConflict:OnConstruct()
  self.PlotActorCategoryMap = {}
  self.InteractingActorPlotActorMap = {}
  self.InstanceCategoryCache = {}
  self.InstanceInfoCache = {}
  self.InstanceTaskInfoCache = {}
  self.InstanceUpstreamStateMap = {}
  self.CategoryOccupancyMap = {}
  self.SourceRegistry = {}
  self.SourcePriorityBindIDs = {}
  self.FunctionNPCTypeMapping = {}
  self.FunctionNPCTypeMapping[_SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.CompanionNPC] = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC
  self.OnOccupancyChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._CachedFunctionalNPCModule = nil
  self._CachedInteractingObjectModule = nil
  self.ExternalOccupancyMap = {}
  self.ExternalCategoryIndex = {}
  self.DynamicInstanceSet = {}
  self.DynamicTaskSet = {}
  self.HoldOnEndInstanceMap = {}
  self.DynamicPendingQueue = {}
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= TaskInfoSystem then
      self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self._OnTaskPersistentCreate)
      self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self._OnTaskPersistentDestroy)
    else
      _SP.Logger.LogWarn("s_Common_IC_NPCConflict:OnInitialize, TaskInfoSystem not found")
    end
  else
    _SP.Logger.LogWarn("s_Common_IC_NPCConflict:OnInitialize, GameTaskSystem not found")
  end
end

function s_Common_IC_NPCConflict:OnInitialize()
  local manager = self:GetInstanceConflictManager()
  if nil == manager then
    _SP.Logger.LogWarn("s_Common_IC_NPCConflict:OnInitialize, USPInstanceConflictManager not found, NPC conflict detection disabled")
  else
    local cfg = self.ParentSubModule.SubModuleConfig
    local categoryMap = manager:GetPlotActorCategoryMap()
    if nil ~= categoryMap then
      self.PlotActorCategoryMap = categoryMap:ToTable()
      _SP.Logger.Log("s_Common_IC_NPCConflict:OnInitialize, loaded PlotActor->Category entries")
    else
      _SP.Logger.LogWarn("s_Common_IC_NPCConflict:OnInitialize, GetPlotActorCategoryMap returned nil")
    end
    manager:InitInteractingPlotActorDTPath(cfg.InteractingPlotActorDTPath)
    local actorPlotMap = manager:GetInteractingActorPlotActorMap()
    if nil ~= actorPlotMap then
      self.InteractingActorPlotActorMap = actorPlotMap:ToTable()
      _SP.Logger.Log("s_Common_IC_NPCConflict:OnInitialize, loaded ActorType->PlotActor entries")
    else
      _SP.Logger.LogWarn("s_Common_IC_NPCConflict:OnInitialize, GetInteractingActorPlotActorMap returned nil")
    end
  end
  local ConflictBroker = self:_GetConflictBroker()
  if nil ~= ConflictBroker then
    ConflictBroker:RegisterSystemNameIndexHandler(UE.ESPLESystemType.WorldRegionEditMode, self)
  else
    _SP.Logger.LogError("s_Common_IC_NPCConflict:OnInitialize, ConflictBroker is nil")
  end
  self:_RegisterSource(TaskConflictSource:New())
end

function s_Common_IC_NPCConflict:OnUnInitialize()
  for _, source in pairs(self.SourceRegistry) do
    local bindID = self.SourcePriorityBindIDs[source]
    if nil ~= bindID then
      source:UnregisterOnPriorityChanged(bindID)
    end
    source:OnUnInitialize()
  end
  self.SourceRegistry = {}
  self.SourcePriorityBindIDs = {}
  local ConflictBroker = self:_GetConflictBroker()
  if nil ~= ConflictBroker then
    ConflictBroker:UnregisterSystemNameIndexHandler(UE.ESPLESystemType.WorldRegionEditMode)
  end
  self.PlotActorCategoryMap = {}
  self.InteractingActorPlotActorMap = {}
  self.InstanceCategoryCache = {}
  self.InstanceInfoCache = {}
  self.InstanceUpstreamStateMap = {}
  self.CategoryOccupancyMap = {}
  self.InstanceTaskInfoCache = {}
  self.ExternalOccupancyMap = {}
  self.ExternalCategoryIndex = {}
  self._CachedFunctionalNPCModule = nil
  self._CachedInteractingObjectModule = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= TaskInfoSystem then
      if nil ~= self.OnTaskPersistentCreateBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
        self.OnTaskPersistentCreateBindID = nil
      end
      if nil ~= self.OnTaskPersistentDestroyBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
        self.OnTaskPersistentDestroyBindID = nil
      end
    end
  end
  self.DynamicInstanceSet = {}
  self.DynamicTaskSet = {}
  self.HoldOnEndInstanceMap = {}
  self.DynamicPendingQueue = {}
end

function s_Common_IC_NPCConflict:_RegisterSource(source)
  local npcType = source:GetNPCType()
  self.SourceRegistry[npcType] = source
  local bindID = source:RegisterOnPriorityChanged(function()
    local brokerRef = self:_GetConflictBroker()
    if nil ~= brokerRef then
      self:_ReArbitrateAll(brokerRef)
    end
  end)
  self.SourcePriorityBindIDs[source] = bindID
  source:OnInitialize(self)
end

function s_Common_IC_NPCConflict:_GetConflictBroker()
  return self.ParentSubModule:GetSubModuleSystem("ConflictBroker")
end

function s_Common_IC_NPCConflict:_GetFunctionalNPCModule()
  if self._CachedFunctionalNPCModule == nil then
    self._CachedFunctionalNPCModule = self.ParentSubModule.MainModule:GetSubModule("FunctionalNPCModule")
  end
  return self._CachedFunctionalNPCModule
end

function s_Common_IC_NPCConflict:_GetInteractingObjectModule()
  if self._CachedInteractingObjectModule == nil then
    self._CachedInteractingObjectModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  end
  return self._CachedInteractingObjectModule
end

function s_Common_IC_NPCConflict:_OnTaskPersistentCreate(Data)
  local TaskType = Data.TaskType
  local TaskID = Data.TaskID
  local Index = Data.Index
  local TemplateID = Data.TemplateID
  local SystemType = Data.SystemType
  if nil == TaskType or nil == TaskID or nil == Index or nil == TemplateID then
    return
  end
  local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(TaskID)), math.floor(tonumber(TaskType)), math.floor(tonumber(Index)))
  local InstanceID = math.floor(tonumber(InstanceIDStr))
  local FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  local ETaskObjectSystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  local npcType = FunctionalNPCType.NormalConversationNPC
  if SystemType == ETaskObjectSystemType.SavePoint then
    npcType = FunctionalNPCType.SavePoint
  elseif SystemType == ETaskObjectSystemType.CaseInspectNPC then
    npcType = FunctionalNPCType.CaseInspectNPC
  elseif SystemType == ETaskObjectSystemType.BillboardNPC then
    npcType = FunctionalNPCType.Billboard
  end
  self.DynamicInstanceSet[InstanceID] = {templateID = TemplateID, npcType = npcType}
  self.InstanceTaskInfoCache[InstanceID] = {
    taskID = TaskID,
    taskType = TaskType,
    index = Index,
    templateID = TemplateID,
    systemType = SystemType
  }
  self:AddDynamicTaskSet(TaskID, InstanceID)
end

function s_Common_IC_NPCConflict:AddDynamicTaskSet(taskID, instanceID)
  if self.DynamicTaskSet[taskID] == nil then
    self.DynamicTaskSet[taskID] = {}
  end
  self.DynamicTaskSet[taskID][instanceID] = true
end

function s_Common_IC_NPCConflict:RemoveDynamicTaskSet(taskID, instanceID)
  local taskSet = self.DynamicTaskSet[taskID]
  if nil == taskSet then
    return
  end
  taskSet[instanceID] = nil
  if nil == next(taskSet) then
    self.DynamicTaskSet[taskID] = nil
  end
end

function s_Common_IC_NPCConflict:_OnTaskPersistentDestroy(Data)
  local TaskType = Data.TaskType
  local TaskID = Data.TaskID
  local Index = Data.Index
  if nil == TaskType or nil == TaskID or nil == Index then
    return
  end
  local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(TaskID)), math.floor(tonumber(TaskType)), math.floor(tonumber(Index)))
  local InstanceID = math.floor(tonumber(InstanceIDStr))
  local HoldOnEnd = Data.HoldOnEnd
  local bHoldOnEnd = type(HoldOnEnd) == "table" and 1 == tonumber(HoldOnEnd[1])
  if bHoldOnEnd and nil ~= self.DynamicInstanceSet[InstanceID] then
    self.HoldOnEndInstanceMap[InstanceID] = {
      taskID = TaskID,
      taskType = TaskType,
      index = Index,
      templateID = self.InstanceTaskInfoCache[InstanceID] and self.InstanceTaskInfoCache[InstanceID].templateID or nil,
      systemType = self.InstanceTaskInfoCache[InstanceID] and self.InstanceTaskInfoCache[InstanceID].systemType or nil,
      markedTime = os.time()
    }
    _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:_OnTaskPersistentDestroy, HoldOnEnd, skip cleanup, instanceID=%d, taskID=%s, marked retained", InstanceID, tostring(TaskID)))
    return
  end
  if nil == self.DynamicInstanceSet[InstanceID] then
    self:RemoveDynamicTaskSet(TaskID, InstanceID)
    return
  end
  local categoryID = self:_ResolveCategoryID(InstanceID)
  local record = 0 ~= categoryID and self.CategoryOccupancyMap[categoryID] or nil
  if nil ~= record then
    local savedSystemNameIndex = record.systemNameIndex
    local brokerRef = self:_GetConflictBroker()
    if nil ~= brokerRef then
      if record.activeInstanceID == InstanceID then
        record.activeInstanceID = nil
        self:_TryPromoteCandidate(brokerRef, categoryID, record.bDynamic)
      else
        record.candidates[InstanceID] = nil
        if nil == record.activeInstanceID and nil == next(record.candidates) then
          self.CategoryOccupancyMap[categoryID] = nil
        end
      end
      self.OnOccupancyChanged:Broadcast()
    end
    local upstreamState = self.InstanceUpstreamStateMap[InstanceID]
    local SwitchState = UE.ESPLEInstancesState
    if upstreamState == SwitchState.Active then
      self.DynamicPendingQueue[InstanceID] = {
        {
          state = SwitchState.Load,
          systemNameIndex = savedSystemNameIndex,
          bDynamic = true
        },
        {
          state = SwitchState.Active,
          systemNameIndex = savedSystemNameIndex,
          bDynamic = true
        }
      }
    elseif upstreamState == SwitchState.Load then
      self.DynamicPendingQueue[InstanceID] = {
        {
          state = SwitchState.Load,
          systemNameIndex = savedSystemNameIndex,
          bDynamic = true
        }
      }
    end
  end
  self.DynamicInstanceSet[InstanceID] = nil
  self.InstanceCategoryCache[InstanceID] = nil
  self.InstanceInfoCache[InstanceID] = nil
  self.InstanceTaskInfoCache[InstanceID] = nil
  self:RemoveDynamicTaskSet(TaskID, InstanceID)
  if nil ~= self.ExternalCategoryIndex[categoryID] then
    self.OnOccupancyChanged:Broadcast()
  end
end

function s_Common_IC_NPCConflict:OnCoreTick(DeltaTime)
  if next(self.DynamicPendingQueue) == nil then
    return
  end
  local brokerRef = self:_GetConflictBroker()
  if nil == brokerRef then
    return
  end
  for instanceID, events in pairs(self.DynamicPendingQueue) do
    if nil ~= self.DynamicInstanceSet[instanceID] then
      self.DynamicPendingQueue[instanceID] = nil
      for _, evt in ipairs(events) do
        self:ProcessConflict(evt.state, evt.systemNameIndex, {instanceID}, evt.bDynamic, brokerRef)
      end
    end
  end
end

function s_Common_IC_NPCConflict:GetInstanceConflictManager()
  local mgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInstanceConflictManager.StaticClass())
  if nil == mgr then
    _SP.Logger.LogWarn("s_Common_IC_NPCConflict:OnInitialize, USPInstanceConflictManager not found")
  end
  return mgr
end

function s_Common_IC_NPCConflict:GetInstanceIDsByTaskID(taskID)
  return self.DynamicTaskSet[taskID]
end

function s_Common_IC_NPCConflict:GetOccupiedInstanceInfoList()
  local result = {}
  for categoryID, record in pairs(self.CategoryOccupancyMap) do
    for instanceID, _ in pairs(record.candidates) do
      result[instanceID] = {
        categoryID = categoryID,
        activeInstanceID = record.activeInstanceID
      }
    end
  end
  return result
end

function s_Common_IC_NPCConflict:CheckOccupiedByInstanceID(inInstanceID)
  for categoryID, record in pairs(self.CategoryOccupancyMap) do
    for instanceID, _ in pairs(record.candidates) do
      if record.candidates[inInstanceID] == true then
        return true
      end
    end
  end
  return false
end

function s_Common_IC_NPCConflict:CheckOccupiedByInteractingID(interactingID)
  local categoryID = self:_ResolveCategoryIDBySystem(interactingID)
  if nil == categoryID or 0 == categoryID then
    return false
  end
  local record = self.CategoryOccupancyMap[categoryID]
  if nil ~= record then
    return true
  end
  local extRecord = self.ExternalCategoryIndex[categoryID]
  if nil ~= extRecord then
    return true
  end
  return false
end

function s_Common_IC_NPCConflict:CheckOccupiedByOther(interactingID, excludeSystemName)
  local categoryID = self:_ResolveCategoryIDBySystem(interactingID)
  if nil == categoryID or 0 == categoryID then
    return false
  end
  local excludeSet = {}
  if type(excludeSystemName) == "string" then
    excludeSet[excludeSystemName] = true
  elseif type(excludeSystemName) == "table" then
    for _, name in ipairs(excludeSystemName) do
      excludeSet[name] = true
    end
  end
  local record = self.CategoryOccupancyMap[categoryID]
  if nil ~= record then
    return true
  end
  local extRecord = self.ExternalCategoryIndex[categoryID]
  if nil ~= extRecord then
    for _, entry in pairs(extRecord) do
      if not excludeSet[entry.systemName] then
        return true
      end
    end
  end
  return false
end

function s_Common_IC_NPCConflict:RegisterActorTypePlotActorMapping(actorTypeID, plotActorID)
  if actorTypeID and plotActorID then
    self.InteractingActorPlotActorMap[actorTypeID] = plotActorID
  end
end

function s_Common_IC_NPCConflict:SetOccupiedInfoByInteractingID(systemName, interactingID)
  local categoryID = self:_ResolveCategoryIDBySystem(interactingID)
  if nil == categoryID or 0 == categoryID then
    _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:SetOccupiedInfoByInteractingID, resolve failed for interactingID=%s, systemName=%s", tostring(interactingID), tostring(systemName)))
    return
  end
  local priority = self:_GetSystemPriority(systemName)
  local existing = self.ExternalOccupancyMap[interactingID]
  if nil ~= existing then
    if existing.categoryID == categoryID then
      existing.systemName = systemName
      existing.priority = priority
      local catIndex = self.ExternalCategoryIndex[categoryID]
      if nil == catIndex then
        catIndex = {}
        self.ExternalCategoryIndex[categoryID] = catIndex
      end
      catIndex[interactingID] = {systemName = systemName, priority = priority}
      return
    end
    self:_RemoveExternalEntry(interactingID, existing.categoryID)
  end
  self.ExternalOccupancyMap[interactingID] = {
    categoryID = categoryID,
    systemName = systemName,
    priority = priority
  }
  local catIndex = self.ExternalCategoryIndex[categoryID]
  if nil == catIndex then
    catIndex = {}
    self.ExternalCategoryIndex[categoryID] = catIndex
  end
  catIndex[interactingID] = {systemName = systemName, priority = priority}
  local record = self.CategoryOccupancyMap[categoryID]
  if nil ~= record and nil ~= record.activeInstanceID then
    local activePriority = self:_GetEffectivePriority(record.activeInstanceID)
    if priority > activePriority then
      local brokerRef = self:_GetConflictBroker()
      if nil ~= brokerRef then
        local oldID = record.activeInstanceID
        _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:SetOccupied, external [%s](p=%d) evicts internal active=%d(p=%d), category=%d", tostring(systemName), priority, oldID, activePriority, categoryID))
        self:_BroadcastSuppressUnload(brokerRef, record, oldID)
        record.candidates[oldID] = true
        record.activeInstanceID = nil
      end
    else
      _SP.Logger.LogWarn(string.format("s_Common_IC_NPCConflict:SetOccupied, external [%s](p=%d) registered but cannot evict internal active=%d(p=%d), category=%d. Caller should query before registering.", tostring(systemName), priority, record.activeInstanceID, activePriority, categoryID))
    end
  end
  self.OnOccupancyChanged:Broadcast()
end

function s_Common_IC_NPCConflict:ClearOccupiedInfoByInteractingID(interactingID)
  local existing = self.ExternalOccupancyMap[interactingID]
  if nil == existing then
    return
  end
  local categoryID = existing.categoryID
  self:_RemoveExternalEntry(interactingID, categoryID)
  self.ExternalOccupancyMap[interactingID] = nil
  local record = self.CategoryOccupancyMap[categoryID]
  if nil ~= record and nil == record.activeInstanceID and nil ~= next(record.candidates) then
    local extMaxPriority = self:_GetExternalMaxPriority(categoryID)
    local brokerRef = self:_GetConflictBroker()
    if nil ~= brokerRef then
      local bestID, bestPriority = nil, -1
      for candidateID, _ in pairs(record.candidates) do
        local p = self:_GetEffectivePriority(candidateID)
        if bestPriority < p then
          bestPriority = p
          bestID = candidateID
        end
      end
      if nil ~= bestID and extMaxPriority < bestPriority then
        _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:ClearOccupied, external released, promote candidate=%d(p=%d), category=%d", bestID, bestPriority, categoryID))
        record.candidates[bestID] = nil
        record.activeInstanceID = bestID
        self:_BroadcastPromoteLoad(brokerRef, record, bestID)
      end
    end
  end
  self.OnOccupancyChanged:Broadcast()
end

function s_Common_IC_NPCConflict:_RemoveExternalEntry(interactingID, categoryID)
  self.ExternalOccupancyMap[interactingID] = nil
  local catIndex = self.ExternalCategoryIndex[categoryID]
  if nil ~= catIndex then
    catIndex[interactingID] = nil
    if nil == next(catIndex) then
      self.ExternalCategoryIndex[categoryID] = nil
    end
  end
end

function s_Common_IC_NPCConflict:RegisterOnOccupancyChanged(luaObject, callback, ...)
  return self.OnOccupancyChanged:Register(luaObject, callback, ...)
end

function s_Common_IC_NPCConflict:UnregisterOnOccupancyChanged(bindID)
  self.OnOccupancyChanged:UnRegister(bindID)
end

function s_Common_IC_NPCConflict:NotifyHoldOnEndNPCRemoved(instanceID)
  local holdInfo = self.HoldOnEndInstanceMap[instanceID]
  if nil == holdInfo then
    _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:NotifyHoldOnEndNPCRemoved, instanceID=%s not marked HoldOnEnd", tostring(instanceID)))
    return false
  end
  local categoryID = self:_ResolveCategoryID(instanceID)
  local record = 0 ~= categoryID and self.CategoryOccupancyMap[categoryID] or nil
  local taskInfo = self:_GetOrCacheTaskInfo(instanceID) or holdInfo
  local taskID = taskInfo and taskInfo.taskID or nil
  _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:NotifyHoldOnEndNPCRemoved, releasing instanceID=%s categoryID=%s taskID=%s", tostring(instanceID), tostring(categoryID), tostring(taskID)))
  self.HoldOnEndInstanceMap[instanceID] = nil
  self.DynamicInstanceSet[instanceID] = nil
  self.InstanceTaskInfoCache[instanceID] = nil
  if nil ~= taskID then
    self:RemoveDynamicTaskSet(taskID, instanceID)
  end
  if record then
    local upstreamState = self.InstanceUpstreamStateMap[instanceID]
    local SwitchState = UE.ESPLEInstancesState
    if upstreamState == SwitchState.Active then
      self.DynamicPendingQueue[instanceID] = {
        {
          state = SwitchState.Load,
          systemNameIndex = record.systemNameIndex,
          bDynamic = true
        },
        {
          state = SwitchState.Active,
          systemNameIndex = record.systemNameIndex,
          bDynamic = true
        }
      }
    elseif upstreamState == SwitchState.Load then
      self.DynamicPendingQueue[instanceID] = {
        {
          state = SwitchState.Load,
          systemNameIndex = record.systemNameIndex,
          bDynamic = true
        }
      }
    end
  end
  local brokerRef = self:_GetConflictBroker()
  if nil ~= record and nil ~= brokerRef then
    if record.activeInstanceID == instanceID then
      record.activeInstanceID = nil
      self:_TryPromoteCandidate(brokerRef, categoryID, record.bDynamic)
    else
      record.candidates[instanceID] = nil
      if nil == record.activeInstanceID and nil == next(record.candidates) then
        self.CategoryOccupancyMap[categoryID] = nil
      end
    end
    self.OnOccupancyChanged:Broadcast()
  end
  return true
end

function s_Common_IC_NPCConflict:_GetSystemPriority(systemName)
  local cfg = self.ParentSubModule.SubModuleConfig
  local map = cfg.SystemPriorityMap
  if nil ~= map and nil ~= map[systemName] then
    return map[systemName]
  end
  return 0
end

function s_Common_IC_NPCConflict:_GetExternalMaxPriority(categoryID)
  local catIndex = self.ExternalCategoryIndex[categoryID]
  if nil == catIndex then
    return 0, nil
  end
  local maxP, bestSys = 0
  for _, entry in pairs(catIndex) do
    if maxP < entry.priority then
      maxP = entry.priority
      bestSys = entry.systemName
    end
  end
  return maxP, bestSys
end

function s_Common_IC_NPCConflict:QueryOccupancyWithPriority(interactingID, querySystemName)
  local result = {
    occupied = false,
    canPreempt = true,
    selfOccupied = false,
    occupierSystemName = nil,
    occupierPriority = -1
  }
  local categoryID = self:_ResolveCategoryIDBySystem(interactingID)
  if nil == categoryID or 0 == categoryID then
    return result
  end
  local queryPriority = self:_GetSystemPriority(querySystemName)
  local highestPriority = -1
  local highestSystemName
  local record = self.CategoryOccupancyMap[categoryID]
  if nil ~= record and nil ~= record.activeInstanceID then
    local internalP = self:_GetEffectivePriority(record.activeInstanceID)
    if highestPriority < internalP then
      highestPriority = internalP
      highestSystemName = self.ParentSubModule.SubModuleConfig.InternalOccupancyName
    end
  end
  local catIndex = self.ExternalCategoryIndex[categoryID]
  if nil ~= catIndex then
    for _, entry in pairs(catIndex) do
      if highestPriority < entry.priority then
        highestPriority = entry.priority
        highestSystemName = entry.systemName
      end
    end
  end
  local TaskNavModule = self.ParentSubModule.MainModule:GetSubModule("TaskNavModule")
  local curTrackTaskID = TaskNavModule and TaskNavModule:GetCurTrackTaskID() or nil
  local taskInstanceIDs = nil ~= curTrackTaskID and curTrackTaskID > 0 and self.DynamicTaskSet[curTrackTaskID] or nil
  if nil ~= taskInstanceIDs then
    local internalName = self.ParentSubModule.SubModuleConfig.InternalOccupancyName
    for instanceID, _ in pairs(taskInstanceIDs) do
      if self:_ResolveCategoryID(instanceID) == categoryID then
        local internalP = self:_GetEffectivePriority(instanceID)
        if highestPriority < internalP then
          highestPriority = internalP
          highestSystemName = internalName
        end
      end
    end
  end
  if highestPriority > -1 then
    result.occupied = true
    result.occupierPriority = highestPriority
    result.occupierSystemName = highestSystemName
    result.canPreempt = queryPriority > highestPriority
    if highestSystemName == querySystemName then
      result.selfOccupied = true
    else
      result.selfOccupied = false
    end
  end
  return result
end

function s_Common_IC_NPCConflict:ProcessConflict(state, systemNameIndex, instanceIDs, bDynamic, brokerRef)
  local passThrough = self:_ProcessConflictPassThrough(state, systemNameIndex, instanceIDs, bDynamic, brokerRef)
  if #passThrough > 0 then
    brokerRef:BroadcastInstanceEvent(state, systemNameIndex, passThrough, bDynamic)
  end
end

function s_Common_IC_NPCConflict:_ProcessConflictPassThrough(state, systemNameIndex, instanceIDs, bDynamic, brokerRef)
  local SwitchState = UE.ESPLEInstancesState
  local passThrough = {}
  for _, instanceID in ipairs(instanceIDs) do
    if bDynamic and self.DynamicInstanceSet[instanceID] == nil then
      if state == SwitchState.Unload then
        self.DynamicPendingQueue[instanceID] = nil
        self.InstanceUpstreamStateMap[instanceID] = nil
      elseif state == SwitchState.Active then
        self.DynamicPendingQueue[instanceID] = {
          {
            state = SwitchState.Load,
            systemNameIndex = systemNameIndex,
            bDynamic = bDynamic
          },
          {
            state = SwitchState.Active,
            systemNameIndex = systemNameIndex,
            bDynamic = bDynamic
          }
        }
      else
        self.DynamicPendingQueue[instanceID] = {
          {
            state = SwitchState.Load,
            systemNameIndex = systemNameIndex,
            bDynamic = bDynamic
          }
        }
      end
    else
      if bDynamic and nil ~= self.DynamicPendingQueue[instanceID] then
        local pending = self.DynamicPendingQueue[instanceID]
        self.DynamicPendingQueue[instanceID] = nil
        for _, evt in ipairs(pending) do
          self:ProcessConflict(evt.state, evt.systemNameIndex, {instanceID}, evt.bDynamic, brokerRef)
        end
      end
      if state == SwitchState.Unload then
        self.InstanceUpstreamStateMap[instanceID] = nil
      else
        self.InstanceUpstreamStateMap[instanceID] = state
      end
      local categoryID = self:_ResolveCategoryID(instanceID)
      if 0 == categoryID then
        table.insert(passThrough, instanceID)
      else
        local record = self.CategoryOccupancyMap[categoryID]
        if state == SwitchState.Load or state == SwitchState.Active then
          if nil == record then
            local extMaxP = self:_GetExternalMaxPriority(categoryID)
            local instanceP = self:_GetEffectivePriority(instanceID)
            if extMaxP > 0 and extMaxP >= instanceP then
              self.CategoryOccupancyMap[categoryID] = {
                activeInstanceID = nil,
                bDynamic = bDynamic,
                systemNameIndex = systemNameIndex,
                candidates = {
                  [instanceID] = true
                }
              }
              _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:ProcessConflict, instance=%d(p=%d) blocked by external(p=%d), category=%d", instanceID, instanceP, extMaxP, categoryID))
              self.OnOccupancyChanged:Broadcast()
            else
              self.CategoryOccupancyMap[categoryID] = {
                activeInstanceID = instanceID,
                bDynamic = bDynamic,
                systemNameIndex = systemNameIndex,
                candidates = {}
              }
              table.insert(passThrough, instanceID)
              if extMaxP > 0 then
                _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:ProcessConflict, instance=%d(p=%d) overrides external(p=%d), category=%d", instanceID, instanceP, extMaxP, categoryID))
                self.OnOccupancyChanged:Broadcast()
              end
            end
          elseif record.activeInstanceID == instanceID then
            record.bDynamic = bDynamic
            record.systemNameIndex = systemNameIndex
            table.insert(passThrough, instanceID)
          elseif nil == record.activeInstanceID then
            local extMaxP = self:_GetExternalMaxPriority(categoryID)
            local instanceP = self:_GetEffectivePriority(instanceID)
            if extMaxP < instanceP then
              record.activeInstanceID = instanceID
              record.bDynamic = bDynamic
              record.systemNameIndex = systemNameIndex
              table.insert(passThrough, instanceID)
              _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:ProcessConflict, instance=%d(p=%d) overrides external(p=%d) from suppressed, category=%d", instanceID, instanceP, extMaxP, categoryID))
              self.OnOccupancyChanged:Broadcast()
            else
              record.candidates[instanceID] = true
              self.OnOccupancyChanged:Broadcast()
            end
          elseif self:_ShouldPreempt(instanceID, record.activeInstanceID) then
            local oldID = record.activeInstanceID
            self:_BroadcastSuppressUnload(brokerRef, record, oldID)
            record.candidates[oldID] = true
            record.activeInstanceID = instanceID
            record.bDynamic = bDynamic
            record.systemNameIndex = systemNameIndex
            table.insert(passThrough, instanceID)
            self.OnOccupancyChanged:Broadcast()
          else
            record.candidates[instanceID] = true
            self.OnOccupancyChanged:Broadcast()
          end
        elseif state == SwitchState.Deactive or state == SwitchState.Unload then
          if nil ~= record then
            if record.activeInstanceID == instanceID then
              record.activeInstanceID = nil
              table.insert(passThrough, instanceID)
              self:_TryPromoteCandidate(brokerRef, categoryID, bDynamic)
            else
              record.candidates[instanceID] = nil
              if nil == record.activeInstanceID and nil == next(record.candidates) then
                self.CategoryOccupancyMap[categoryID] = nil
              end
            end
          else
            table.insert(passThrough, instanceID)
          end
        end
      end
    end
  end
  return passThrough
end

function s_Common_IC_NPCConflict:_ReArbitrateAll(brokerRef)
  _SP.Logger.Log("s_Common_IC_NPCConflict:_ReArbitrateAll")
  local needNotify = false
  for categoryID, record in pairs(self.CategoryOccupancyMap) do
    if next(record.candidates) ~= nil or nil ~= record.activeInstanceID then
      local bestID = record.activeInstanceID
      local bestPriority = nil ~= bestID and self:_GetEffectivePriority(bestID) or -1
      for candidateID, _ in pairs(record.candidates) do
        local p = self:_GetEffectivePriority(candidateID)
        if bestPriority < p then
          bestPriority = p
          bestID = candidateID
        end
      end
      local extMaxP = self:_GetExternalMaxPriority(categoryID)
      if extMaxP > 0 and bestPriority <= extMaxP then
        if nil ~= record.activeInstanceID then
          local oldActive = record.activeInstanceID
          _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:_ReArbitrateAll, suppress active=%d(p=%d) by external(p=%d), category=%d", oldActive, self:_GetEffectivePriority(oldActive), extMaxP, categoryID))
          self:_BroadcastSuppressUnload(brokerRef, record, oldActive)
          record.candidates[oldActive] = true
          record.activeInstanceID = nil
          needNotify = true
        end
      elseif nil ~= bestID and bestID ~= record.activeInstanceID then
        local oldActive = record.activeInstanceID
        if nil ~= oldActive then
          self:_BroadcastSuppressUnload(brokerRef, record, oldActive)
          record.candidates[oldActive] = true
        end
        _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:_ReArbitrateAll, active=%s deactive=%s, category=%d", tostring(bestID), tostring(oldActive), categoryID))
        record.candidates[bestID] = nil
        record.activeInstanceID = bestID
        self:_BroadcastPromoteLoad(brokerRef, record, bestID)
        needNotify = true
      end
    end
  end
  if true == needNotify or nil ~= next(self.ExternalCategoryIndex) then
    self.OnOccupancyChanged:Broadcast()
  end
end

function s_Common_IC_NPCConflict:_OnInstanceCategoryChanged(instanceID, oldCategoryID, newCategoryID)
  local brokerRef = self:_GetConflictBroker()
  if nil == brokerRef then
    return
  end
  self.InstanceCategoryCache[instanceID] = nil
  local savedBDynamic = false
  local savedSystemNameIndex = UE.ESPLESystemType.WorldRegionEditMode
  if 0 ~= oldCategoryID then
    local oldRecord = self.CategoryOccupancyMap[oldCategoryID]
    if nil ~= oldRecord then
      savedBDynamic = oldRecord.bDynamic
      savedSystemNameIndex = oldRecord.systemNameIndex
      if oldRecord.activeInstanceID == instanceID then
        oldRecord.activeInstanceID = nil
        self:_BroadcastSuppressUnload(brokerRef, oldRecord, instanceID)
        self:_TryPromoteCandidate(brokerRef, oldCategoryID, oldRecord.bDynamic)
      else
        oldRecord.candidates[instanceID] = nil
        if nil == oldRecord.activeInstanceID and nil == next(oldRecord.candidates) then
          self.CategoryOccupancyMap[oldCategoryID] = nil
        end
      end
    end
  end
  if 0 ~= newCategoryID then
    local newRecord = self.CategoryOccupancyMap[newCategoryID]
    if nil == newRecord then
      self.CategoryOccupancyMap[newCategoryID] = {
        activeInstanceID = instanceID,
        bDynamic = savedBDynamic,
        systemNameIndex = savedSystemNameIndex,
        candidates = {}
      }
      self:_BroadcastPromoteLoad(brokerRef, self.CategoryOccupancyMap[newCategoryID], instanceID)
    elseif self:_ShouldPreempt(instanceID, newRecord.activeInstanceID) then
      local oldActive = newRecord.activeInstanceID
      self:_BroadcastSuppressUnload(brokerRef, newRecord, oldActive)
      newRecord.candidates[oldActive] = true
      newRecord.activeInstanceID = instanceID
      self:_BroadcastPromoteLoad(brokerRef, newRecord, instanceID)
    else
      newRecord.candidates[instanceID] = true
    end
    self.OnOccupancyChanged:Broadcast()
  end
end

function s_Common_IC_NPCConflict:_GetEffectivePriority(instanceID)
  local info = self:_GetOrCacheInstanceInfo(instanceID)
  if nil == info or nil == info.npcType then
    return 0
  end
  local source = self.SourceRegistry[info.npcType]
  return source and source:GetInstancePriority(instanceID) or 0
end

function s_Common_IC_NPCConflict:_ShouldPreempt(newInstanceID, activeInstanceID)
  return self:_GetEffectivePriority(newInstanceID) > self:_GetEffectivePriority(activeInstanceID)
end

function s_Common_IC_NPCConflict:_TryPromoteCandidate(brokerRef, categoryID, bDynamic)
  local record = self.CategoryOccupancyMap[categoryID]
  if nil == record or nil == next(record.candidates) then
    self.CategoryOccupancyMap[categoryID] = nil
    return
  end
  local bestID, bestPriority = nil, -1
  for candidateID, _ in pairs(record.candidates) do
    local p = self:_GetEffectivePriority(candidateID)
    if bestPriority < p then
      bestPriority = p
      bestID = candidateID
    end
  end
  if nil ~= bestID then
    local extMaxP = self:_GetExternalMaxPriority(categoryID)
    if extMaxP > 0 and bestPriority <= extMaxP then
      _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:_TryPromoteCandidate, candidate=%d(p=%d) blocked by external(p=%d), category=%d", bestID, bestPriority, extMaxP, categoryID))
      return
    end
    record.candidates[bestID] = nil
    record.activeInstanceID = bestID
    if nil ~= bDynamic then
      record.bDynamic = bDynamic
    end
    _SP.Logger.Log(string.format("s_Common_IC_NPCConflict:_TryPromoteCandidate, promoted candidate=%d(p=%d), category=%d", bestID, bestPriority, categoryID))
    self:_BroadcastPromoteLoad(brokerRef, record, bestID)
    self.OnOccupancyChanged:Broadcast()
  else
    self.CategoryOccupancyMap[categoryID] = nil
  end
end

function s_Common_IC_NPCConflict:_BroadcastSuppressUnload(brokerRef, record, instanceID)
  local SwitchState = UE.ESPLEInstancesState
  if self.InstanceUpstreamStateMap[instanceID] == SwitchState.Active then
    brokerRef:BroadcastInstanceEvent(SwitchState.Deactive, record.systemNameIndex, {instanceID}, record.bDynamic)
  end
  brokerRef:BroadcastInstanceEvent(SwitchState.Unload, record.systemNameIndex, {instanceID}, record.bDynamic)
end

function s_Common_IC_NPCConflict:_BroadcastPromoteLoad(brokerRef, record, instanceID)
  local SwitchState = UE.ESPLEInstancesState
  brokerRef:BroadcastInstanceEvent(SwitchState.Load, record.systemNameIndex, {instanceID}, record.bDynamic)
  if self.InstanceUpstreamStateMap[instanceID] == SwitchState.Active then
    brokerRef:BroadcastInstanceEvent(SwitchState.Active, record.systemNameIndex, {instanceID}, record.bDynamic)
  end
end

function s_Common_IC_NPCConflict:_ResolveCategoryID(instanceID)
  local info = self:_GetOrCacheInstanceInfo(instanceID)
  local source = info and info.npcType and self.SourceRegistry[info.npcType] or nil
  if not source or not source.DisableCache then
    local cached = self.InstanceCategoryCache[instanceID]
    if nil ~= cached then
      return cached
    end
  end
  local categoryID
  if source and source.ResolveCategoryID then
    categoryID = source:ResolveCategoryID(instanceID) or 0
  else
    categoryID = self:_ResolveCategoryIDBySystem(info and info.entityID)
  end
  if not source or not source.DisableCache then
    self.InstanceCategoryCache[instanceID] = categoryID
  end
  return categoryID
end

function s_Common_IC_NPCConflict:_ResolveCategoryIDBySystem(entityID)
  if nil == entityID or 0 == entityID then
    return 0
  end
  local InteractingObjectModule = self:_GetInteractingObjectModule()
  if nil == InteractingObjectModule then
    return 0
  end
  local actorTypeID = InteractingObjectModule:GetInteractingActorTypeIDByEntityID(entityID)
  if nil == actorTypeID or 0 == actorTypeID then
    return 0
  end
  local plotActorID = self.InteractingActorPlotActorMap[actorTypeID]
  if nil == plotActorID or 0 == plotActorID then
    return 0
  end
  local result = self.PlotActorCategoryMap[plotActorID] or 0
  return result
end

function s_Common_IC_NPCConflict:_GetOrCacheInstanceInfo(instanceID)
  local info = self.InstanceInfoCache[instanceID]
  if nil == info or nil == info.entityID then
    local FunctionalNPCModule = self:_GetFunctionalNPCModule()
    if nil == FunctionalNPCModule then
      return nil
    end
    local entityID, npcType
    entityID, npcType = FunctionalNPCModule:GetPlotInteractingEntityIDByInstanceID(instanceID)
    local npcTypeMapping = self.FunctionNPCTypeMapping[npcType]
    if nil == npcTypeMapping then
      npcTypeMapping = npcType
    end
    info = {entityID = entityID, npcType = npcTypeMapping}
    self.InstanceInfoCache[instanceID] = info
  end
  return info
end

function s_Common_IC_NPCConflict:_GetOrCacheTaskInfo(instanceID)
  return self.InstanceTaskInfoCache[instanceID]
end

function s_Common_IC_NPCConflict:DebugResolveCategory(queryType, queryID)
  local result = {
    ok = false,
    reason = "invalid query",
    queryType = queryType,
    queryID = queryID,
    instanceID = nil,
    interactingEntityID = nil,
    interactingActorTypeID = nil,
    plotActorID = nil,
    categoryID = 0,
    taskInfo = nil,
    npcType = nil,
    upstreamState = nil,
    effectivePriority = nil,
    holdOnEnd = false
  }
  local instanceID, entityID, actorTypeID, plotActorID
  local categoryID = 0
  if "InstanceID" == queryType then
    instanceID = queryID
    local info = self:_GetOrCacheInstanceInfo(instanceID)
    if nil == info then
      result.reason = "instance info missing"
      return result
    end
    entityID = info.entityID
    result.npcType = info.npcType
    result.taskInfo = self:_GetOrCacheTaskInfo(instanceID)
    local chainCategoryID = self:_ResolveCategoryID(instanceID)
    categoryID = chainCategoryID or 0
  elseif "InteractingEntityID" == queryType then
    entityID = queryID
    categoryID = self:_ResolveCategoryIDBySystem(entityID)
  elseif "InteractingActorTypeID" == queryType then
    actorTypeID = queryID
    plotActorID = self.InteractingActorPlotActorMap[actorTypeID]
    if nil == plotActorID or 0 == plotActorID then
      result.reason = "plot actor mapping missing"
      result.interactingActorTypeID = actorTypeID
      return result
    end
    categoryID = self.PlotActorCategoryMap[plotActorID] or 0
  elseif "PlotActorID" == queryType then
    plotActorID = queryID
    categoryID = self.PlotActorCategoryMap[plotActorID] or 0
  else
    result.reason = "unsupported query type"
    return result
  end
  if nil ~= entityID and (nil == actorTypeID or 0 == actorTypeID) then
    local InteractingObjectModule = self:_GetInteractingObjectModule()
    if nil ~= InteractingObjectModule then
      actorTypeID = InteractingObjectModule:GetInteractingActorTypeIDByEntityID(entityID)
    end
  end
  if nil ~= actorTypeID and (nil == plotActorID or 0 == plotActorID) then
    plotActorID = self.InteractingActorPlotActorMap[actorTypeID]
  end
  if nil ~= plotActorID and (nil == categoryID or 0 == categoryID) then
    categoryID = self.PlotActorCategoryMap[plotActorID] or 0
  end
  result.instanceID = instanceID
  result.interactingEntityID = entityID
  result.interactingActorTypeID = actorTypeID
  result.plotActorID = plotActorID
  result.categoryID = categoryID or 0
  if "InstanceID" == queryType then
    local taskInfo = self:_GetOrCacheTaskInfo(instanceID)
    result.taskInfo = taskInfo
    result.holdOnEnd = nil ~= self.HoldOnEndInstanceMap[instanceID]
    result.upstreamState = self.InstanceUpstreamStateMap[instanceID]
    result.effectivePriority = self:_GetEffectivePriority(instanceID)
  end
  if nil ~= categoryID and 0 ~= categoryID then
    result.ok = true
    result.reason = "ok"
  else
    result.reason = "category missing"
  end
  return result
end

function s_Common_IC_NPCConflict:DebugResolveCategoryByInstanceID(instanceID)
  return self:DebugResolveCategory("InstanceID", instanceID)
end

function s_Common_IC_NPCConflict:DebugResolveCategoryByInteractingEntityID(entityID)
  return self:DebugResolveCategory("InteractingEntityID", entityID)
end

function s_Common_IC_NPCConflict:DebugResolveCategoryByInteractingActorTypeID(actorTypeID)
  return self:DebugResolveCategory("InteractingActorTypeID", actorTypeID)
end

function s_Common_IC_NPCConflict:DebugResolveCategoryByPlotActorID(plotActorID)
  return self:DebugResolveCategory("PlotActorID", plotActorID)
end

function s_Common_IC_NPCConflict:GetOccupancyDebugInfo()
  local data = {
    categories = {},
    external = {},
    trackedTaskVirtualOccupancy = {},
    holdOnEnd = {},
    warnings = {}
  }
  
  local function appendWarning(msg)
    data.warnings[#data.warnings + 1] = msg
  end
  
  local function buildInstanceSnapshot(instanceID, categoryID, record, role)
    local info = self.InstanceInfoCache[instanceID]
    if nil == info then
      info = self:_GetOrCacheInstanceInfo(instanceID)
    end
    local taskInfo = self:_GetOrCacheTaskInfo(instanceID)
    local InteractingObjectModule = self:_GetInteractingObjectModule()
    local actorTypeID = info and nil ~= info.entityID and nil ~= InteractingObjectModule and InteractingObjectModule:GetInteractingActorTypeIDByEntityID(info.entityID) or nil
    local plotActorID = nil ~= actorTypeID and self.InteractingActorPlotActorMap[actorTypeID] or nil
    return {
      instanceID = instanceID,
      categoryID = categoryID,
      role = role,
      taskInfo = taskInfo,
      npcType = info and info.npcType or nil,
      interactingEntityID = info and info.entityID or nil,
      interactingActorTypeID = actorTypeID,
      plotActorID = plotActorID,
      effectivePriority = self:_GetEffectivePriority(instanceID),
      upstreamState = self.InstanceUpstreamStateMap[instanceID],
      bDynamic = record and record.bDynamic or false,
      systemNameIndex = record and record.systemNameIndex or nil,
      holdOnEnd = nil ~= self.HoldOnEndInstanceMap[instanceID]
    }
  end
  
  local function buildExternalSnapshot(interactingID, entry)
    local actorTypeID, plotActorID
    local InteractingObjectModule = self:_GetInteractingObjectModule()
    if nil ~= InteractingObjectModule then
      actorTypeID = InteractingObjectModule:GetInteractingActorTypeIDByEntityID(interactingID)
      if nil ~= actorTypeID then
        plotActorID = self.InteractingActorPlotActorMap[actorTypeID]
      end
    end
    return {
      interactingID = interactingID,
      categoryID = entry.categoryID,
      systemName = entry.systemName,
      priority = entry.priority,
      interactingActorTypeID = actorTypeID,
      plotActorID = plotActorID
    }
  end
  
  local curTrackTaskID
  local TaskNavModule = self.ParentSubModule.MainModule:GetSubModule("TaskNavModule")
  if nil ~= TaskNavModule then
    curTrackTaskID = TaskNavModule:GetCurTrackTaskID()
  end
  for categoryID, record in pairs(self.CategoryOccupancyMap) do
    local catEntry = {
      categoryID = categoryID,
      active = nil,
      suppressed = {}
    }
    if nil ~= record.activeInstanceID then
      catEntry.active = buildInstanceSnapshot(record.activeInstanceID, categoryID, record, "active")
    end
    for candidateID, _ in pairs(record.candidates) do
      catEntry.suppressed[#catEntry.suppressed + 1] = buildInstanceSnapshot(candidateID, categoryID, record, "suppressed")
    end
    data.categories[#data.categories + 1] = catEntry
  end
  for interactingID, entry in pairs(self.ExternalOccupancyMap) do
    data.external[#data.external + 1] = buildExternalSnapshot(interactingID, entry)
  end
  if nil ~= curTrackTaskID and curTrackTaskID > 0 then
    local taskInstanceIDs = self.DynamicTaskSet[curTrackTaskID]
    if nil ~= taskInstanceIDs then
      for instanceID, _ in pairs(taskInstanceIDs) do
        local categoryID = self:_ResolveCategoryID(instanceID)
        if nil ~= categoryID and 0 ~= categoryID then
          local taskInfo = self:_GetOrCacheTaskInfo(instanceID)
          local instanceSnapshot = buildInstanceSnapshot(instanceID, categoryID, nil, "trackedTaskVirtual")
          data.trackedTaskVirtualOccupancy[#data.trackedTaskVirtualOccupancy + 1] = {
            instanceID = instanceID,
            taskID = curTrackTaskID,
            taskInfo = taskInfo,
            categoryID = categoryID,
            npcType = instanceSnapshot.npcType,
            interactingEntityID = instanceSnapshot.interactingEntityID,
            interactingActorTypeID = instanceSnapshot.interactingActorTypeID,
            plotActorID = instanceSnapshot.plotActorID,
            effectivePriority = instanceSnapshot.effectivePriority,
            upstreamState = instanceSnapshot.upstreamState,
            holdOnEnd = instanceSnapshot.holdOnEnd
          }
        end
      end
    end
  end
  for instanceID, holdInfo in pairs(self.HoldOnEndInstanceMap) do
    local categoryID = self:_ResolveCategoryID(instanceID)
    local taskInfo = self:_GetOrCacheTaskInfo(instanceID) or holdInfo
    local instanceSnapshot = buildInstanceSnapshot(instanceID, categoryID, nil, "holdOnEnd")
    data.holdOnEnd[#data.holdOnEnd + 1] = {
      instanceID = instanceID,
      categoryID = categoryID,
      taskInfo = taskInfo,
      npcType = instanceSnapshot.npcType,
      interactingEntityID = instanceSnapshot.interactingEntityID,
      interactingActorTypeID = instanceSnapshot.interactingActorTypeID,
      plotActorID = instanceSnapshot.plotActorID,
      effectivePriority = instanceSnapshot.effectivePriority,
      upstreamState = instanceSnapshot.upstreamState,
      markedTime = holdInfo.markedTime
    }
  end
  if nil == next(self.CategoryOccupancyMap) then
    appendWarning("CategoryOccupancyMap empty")
  end
  if nil == next(self.ExternalCategoryIndex) then
    appendWarning("ExternalCategoryIndex empty")
  end
  return data
end

function s_Common_IC_NPCConflict:DebugPrintOccupancy()
  local SwitchState = UE.ESPLEInstancesState
  local stateNames = {
    [SwitchState.Load] = "Load",
    [SwitchState.Active] = "Active",
    [SwitchState.Deactive] = "Deactive"
  }
  
  local function stateName(s)
    return stateNames[s] or nil ~= s and tostring(s) or "nil"
  end
  
  _SP.Logger.Log("=== NPCConflict OccupancyMap ===")
  if next(self.CategoryOccupancyMap) == nil then
    _SP.Logger.Log("  (empty)")
  else
    for categoryID, record in pairs(self.CategoryOccupancyMap) do
      local activeID = record.activeInstanceID
      local activeState = stateName(self.InstanceUpstreamStateMap[activeID])
      _SP.Logger.Log(string.format("  [Category %d]  active=%s  upstream=%s  bDynamic=%s", categoryID, nil ~= activeID and tostring(activeID) or "nil", nil ~= activeID and activeState or "-", tostring(record.bDynamic)))
      local candidateCount = 0
      for candidateID, _ in pairs(record.candidates) do
        candidateCount = candidateCount + 1
        local candidateState = stateName(self.InstanceUpstreamStateMap[candidateID])
        _SP.Logger.Log(string.format("    [suppressed] instanceID=%d  upstream=%s", candidateID, candidateState))
      end
      if 0 == candidateCount then
        _SP.Logger.Log("    (no suppressed candidates)")
      end
    end
  end
  _SP.Logger.Log("=== NPCConflict ExternalOccupancy ===")
  if nil == next(self.ExternalCategoryIndex) then
    _SP.Logger.Log("  (empty)")
  else
    for categoryID, entries in pairs(self.ExternalCategoryIndex) do
      for interactingID, entry in pairs(entries) do
        _SP.Logger.Log(string.format("  [Category %d]  interactingID=%s  systemName=%s  priority=%d", categoryID, tostring(interactingID), tostring(entry.systemName), entry.priority or 0))
      end
    end
  end
end

function s_Common_IC_NPCConflict:DebugImprovePriority(InstanceID)
  self.DebugImprovePriorityID = InstanceID
  local brokerRef = self:_GetConflictBroker()
  if nil ~= brokerRef then
    self:_ReArbitrateAll(brokerRef)
  end
end

return s_Common_IC_NPCConflict
