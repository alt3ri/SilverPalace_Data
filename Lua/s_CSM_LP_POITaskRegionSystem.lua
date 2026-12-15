local s_CSM_LP_POITaskRegionSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_LP_POITaskRegionSystem:OnConstruct()
  self.DynamicInstanceStateChangeBindID = nil
  self.WorldRegionModule = nil
  self.CharacterChangePOITaskRegionState = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterChangePOITaskRegionState, self, self.OnCharacterChangePOITaskRegionState)
  self.CharacterChangePOITaskInsideRegionState = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterChangePOITaskInsideRegionState, self, self.OnCharacterChangePOITaskInsideRegionState)
  self.POITaskRegionDeactived = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPOITaskRegionDeatived, self, self.OnPOITaskRegionDeatived)
  self.OnLoadFinishEventHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPOITaskRegionSystemLoadFinish, self, self.OnLoadFinish)
  self.CharacterPOITaskRegionStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CharacterPOITaskInsideRegionStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if TaskInfoSystem then
      self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
      self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
    end
  end
  self.TaskActivedInstanceID = {}
  self.POITaskRegionEventSuppressionSources = {}
  self.DynamicActivedInstanceID = {}
  self.TaskIDToInstanceID = {}
  self.ObservedPOITaskRegionStates = {}
  self.NotifiedPOITaskRegionStates = {}
  self.DebugDisablePOTTaskRegion = nil
end

function s_CSM_LP_POITaskRegionSystem:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnTaskPersistentCreate, Type:%s, ID%s, SystemType is nil", tostring(Data.TaskType), tostring(Data.TaskID)))
    return
  end
  local ETaskObjectSystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  if SystemType == ETaskObjectSystemType.POITaskRegion or SystemType == ETaskObjectSystemType.POITaskRegionEventSuppress then
    local TaskType = Data.TaskType
    local TaskID = Data.TaskID
    local Index = Data.Index
    if nil == TaskType or nil == TaskID or nil == Index then
      _SP.Logger.Log("s_CSM_LP_POITaskRegionSystem:OnTaskPersistentCreate, Empty Data")
      return
    end
    local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(TaskID)), math.floor(tonumber(TaskType)), math.floor(tonumber(Index)))
    local InstanceId = math.floor(tonumber(InstanceIDStr))
    _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnTaskPersistentCreate, InstanceID=%d", InstanceId))
    if SystemType == ETaskObjectSystemType.POITaskRegionEventSuppress then
      self:AcquirePOITaskRegionEventSuppression(InstanceId)
    else
      self.TaskActivedInstanceID[InstanceId] = true
      self.TaskIDToInstanceID[TaskID] = InstanceId
      self:CheckActiveRegion(InstanceId)
    end
  end
end

function s_CSM_LP_POITaskRegionSystem:CheckActiveRegion(InstanceID)
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil == POITaskRegionSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_POITaskRegionSystem:OnDynamicInstanceStateChange not found"))
    return
  end
  if self.TaskActivedInstanceID[InstanceID] == true and true == self.DynamicActivedInstanceID[InstanceID] and true ~= self.DebugDisablePOTTaskRegion then
    POITaskRegionSystem:ActiveRegion(InstanceID)
  end
end

function s_CSM_LP_POITaskRegionSystem:OnTaskPersistentDestroy(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnTaskPersistentDestroy, Type:%s, ID%s, SystemType is nil", tostring(Data.TaskType), tostring(Data.TaskID)))
    return
  end
  local ETaskObjectSystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  if SystemType == ETaskObjectSystemType.POITaskRegion or SystemType == ETaskObjectSystemType.POITaskRegionEventSuppress then
    local TaskType = Data.TaskType
    local TaskID = Data.TaskID
    local Index = Data.Index
    if nil == TaskType or nil == TaskID or nil == Index then
      _SP.Logger.Log("s_CSM_LP_POITaskRegionSystem:OnTaskPersistentDestroy, Empty Data")
      return
    end
    local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(TaskID)), math.floor(tonumber(TaskType)), math.floor(tonumber(Index)))
    local InstanceId = math.floor(tonumber(InstanceIDStr))
    _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnTaskPersistentDestroy, InstanceID=%d", InstanceId))
    if SystemType == ETaskObjectSystemType.POITaskRegionEventSuppress then
      self:ReleasePOITaskRegionEventSuppression(InstanceId)
    else
      self.TaskActivedInstanceID[InstanceId] = nil
      local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
      if nil == POITaskRegionSystem then
        _SP.Logger.LogWarn(string.format("s_CSM_LP_POITaskRegionSystem:OnTaskPersistentDestroy not found"))
      else
        POITaskRegionSystem:DeactiveRegion(InstanceId)
      end
    end
  end
end

function s_CSM_LP_POITaskRegionSystem:OnInitialize(WaitingList)
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.POITaskRegion
    InstanceSystem:RegisterDynamicSystemNameIndex(self.SystemNameIndex)
    self.DynamicInstanceStateChangeBindID = InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= self.WorldRegionModule then
    self.OnCharacterTransformUpdateHandle = self.WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
  end
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil == POITaskRegionSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_POITaskRegionSystem:OnInitialize not found"))
    return
  end
  local MapIDs = {}
  if nil ~= self.WorldRegionModule then
    MapIDs = self.WorldRegionModule:GetCurrentHostAndSewerWorldIDs()
  end
  POITaskRegionSystem:InitConfig(self.ParentSubModule.SubModuleConfig.POITaskRegionDataTablePath, MapIDs)
  self.InitWaitingConfigHandle = WaitingList:RegisterWaitingList("POITaskRegion")
end

function s_CSM_LP_POITaskRegionSystem:OnLoadFinish()
  if self.InitWaitingConfigHandle then
    self.InitWaitingConfigHandle:OnWaitingOver()
    self.InitWaitingConfigHandle = nil
  end
end

function s_CSM_LP_POITaskRegionSystem:OnUnInitialize()
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.DynamicInstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
    self.DynamicInstanceStateChangeBindID = nil
  end
  if nil ~= self.OnCharacterTransformUpdateHandle and nil ~= self.WorldRegionModule then
    self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
  end
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if TaskInfoSystem then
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
  self.OnCharacterTransformUpdateHandle = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterChangePOITaskRegionState)
  _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterChangePOITaskInsideRegionState)
  if self.POITaskRegionDeactived then
    _SP.CppEventCenter:UnRegisterCppEvent(self.POITaskRegionDeactived)
    self.POITaskRegionDeactived = nil
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.OnLoadFinishEventHandle)
  self.CharacterChangePOITaskRegionState = nil
  self.CharacterChangePOITaskInsideRegionState = nil
  self.OnLoadFinishEventHandle = nil
end

function s_CSM_LP_POITaskRegionSystem:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if self.SystemNameIndex ~= SystemNameIndex then
    return
  end
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil == POITaskRegionSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_POITaskRegionSystem:OnDynamicInstanceStateChange not found"))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_LP_POITaskRegionSystem:OnDynamicInstanceStateChange State=%d    %s", InstanceState, table.concat(InstanceIDs, ", "))
  for _, id in pairs(InstanceIDs) do
    if 2 == InstanceState then
      self.DynamicActivedInstanceID[id] = true
      self:CheckActiveRegion(id)
    elseif InstanceState >= 3 then
      self.DynamicActivedInstanceID[id] = nil
      POITaskRegionSystem:DeactiveRegion(id)
    end
  end
end

function s_CSM_LP_POITaskRegionSystem:OnCharacterTransformUpdate(InTransform)
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil ~= POITaskRegionSystem then
    POITaskRegionSystem:CheckCharacterState(UE.FVector(InTransform.location.x, InTransform.location.y, InTransform.location.z))
  else
    _SP.Logger.LogWarn(string.format("s_CSM_LP_POITaskRegionSystem:OnCharacterTransformUpdate not found"))
  end
end

function s_CSM_LP_POITaskRegionSystem:UpdatePOITaskRegionState(POITaskRegionStates, bEnterRegion, TaskID, bDeactivated)
  local POITaskRegionState = self.SubModuleConfig.POITaskRegionState
  if bEnterRegion then
    POITaskRegionStates[TaskID] = POITaskRegionState.Inside
  elseif bDeactivated then
    POITaskRegionStates[TaskID] = POITaskRegionState.Deactivated
  elseif POITaskRegionStates[TaskID] ~= POITaskRegionState.Deactivated then
    POITaskRegionStates[TaskID] = POITaskRegionState.Outside
  end
end

function s_CSM_LP_POITaskRegionSystem:BroadcastPOITaskRegionStateChange(bEnterRegion, TaskID, bDeactivated)
  self:UpdatePOITaskRegionState(self.NotifiedPOITaskRegionStates, bEnterRegion, TaskID, bDeactivated)
  self.CharacterPOITaskRegionStateChange:Broadcast(bEnterRegion, TaskID, bDeactivated)
end

function s_CSM_LP_POITaskRegionSystem:OnCharacterChangePOITaskRegionState(EventType)
  local bEnterRegion = EventType > 0 and true or false
  local TaskID = math.abs(EventType)
  _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnCharacterChangePOITaskRegionState TaskID=%d", EventType))
  self:UpdatePOITaskRegionState(self.ObservedPOITaskRegionStates, bEnterRegion, TaskID, false)
  if self:IsPOITaskRegionEventSuppressed() then
    return
  end
  self:BroadcastPOITaskRegionStateChange(bEnterRegion, TaskID, false)
end

function s_CSM_LP_POITaskRegionSystem:OnCharacterChangePOITaskInsideRegionState(EventType)
  local bEnterInsideRegion = EventType > 0
  local TaskID = math.abs(EventType)
  _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnCharacterChangePOITaskInsideRegionState EventType=%d TaskID=%d bEnterInsideRegion=%s", EventType, TaskID, tostring(bEnterInsideRegion)))
  self:BroadcastPOITaskInsideRegionStateChange(bEnterInsideRegion, TaskID)
  if EventType < 0 then
    local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
    if BottomPopupModule then
      local Info = {
        TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.POIExit,
        Data = {TextID = 1820100016}
      }
      BottomPopupModule:PushNewTip(Info)
      _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnCharacterChangePOITaskInsideRegionState push POIExit tip TaskID=%d", TaskID))
    end
  end
end

function s_CSM_LP_POITaskRegionSystem:BroadcastPOITaskInsideRegionStateChange(bEnterInsideRegion, TaskID)
  self.CharacterPOITaskInsideRegionStateChange:Broadcast(bEnterInsideRegion, TaskID)
end

function s_CSM_LP_POITaskRegionSystem:OnPOITaskRegionDeatived(EventType)
  local bEnterRegion = EventType > 0 and true or false
  local TaskID = math.abs(EventType)
  _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:OnPOITaskRegionDeatived TaskID=%d", EventType))
  self:UpdatePOITaskRegionState(self.ObservedPOITaskRegionStates, bEnterRegion, TaskID, true)
  if self:IsPOITaskRegionEventSuppressed() then
    return
  end
  self:BroadcastPOITaskRegionStateChange(bEnterRegion, TaskID, true)
end

function s_CSM_LP_POITaskRegionSystem:AcquirePOITaskRegionEventSuppression(SourceID)
  if nil == SourceID then
    _SP.Logger.LogWarn("s_CSM_LP_POITaskRegionSystem:AcquirePOITaskRegionEventSuppression SourceID is nil")
    return
  end
  self.POITaskRegionEventSuppressionSources[SourceID] = true
  _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:AcquirePOITaskRegionEventSuppression SourceID=%s", SourceID))
end

function s_CSM_LP_POITaskRegionSystem:ReleasePOITaskRegionEventSuppression(SourceID)
  if nil == SourceID then
    _SP.Logger.LogWarn("s_CSM_LP_POITaskRegionSystem:ReleasePOITaskRegionEventSuppression SourceID is nil")
    return
  end
  if not self.POITaskRegionEventSuppressionSources[SourceID] then
    _SP.Logger.LogWarn(string.format("s_CSM_LP_POITaskRegionSystem:ReleasePOITaskRegionEventSuppression SourceID=%s was not acquired", tostring(SourceID)))
    return
  end
  self.POITaskRegionEventSuppressionSources[SourceID] = nil
  _SP.Logger.Log(string.format("s_CSM_LP_POITaskRegionSystem:ReleasePOITaskRegionEventSuppression SourceID=%s", SourceID))
  if self:IsPOITaskRegionEventSuppressed() then
    return
  end
  self:ReconcilePOITaskRegionStates()
end

function s_CSM_LP_POITaskRegionSystem:ReconcilePOITaskRegionStates()
  local POITaskRegionState = self.SubModuleConfig.POITaskRegionState
  local ExitTaskIDs = {}
  for TaskID, NotifiedState in pairs(self.NotifiedPOITaskRegionStates) do
    if NotifiedState == POITaskRegionState.Inside and self.ObservedPOITaskRegionStates[TaskID] ~= POITaskRegionState.Inside then
      table.insert(ExitTaskIDs, TaskID)
    end
  end
  local EnterTaskIDs = {}
  for TaskID, ObservedState in pairs(self.ObservedPOITaskRegionStates) do
    if ObservedState == POITaskRegionState.Inside and self.NotifiedPOITaskRegionStates[TaskID] ~= POITaskRegionState.Inside then
      table.insert(EnterTaskIDs, TaskID)
    end
  end
  table.sort(ExitTaskIDs)
  table.sort(EnterTaskIDs)
  for _, TaskID in ipairs(ExitTaskIDs) do
    local bDeactivated = self.ObservedPOITaskRegionStates[TaskID] == POITaskRegionState.Deactivated
    self:BroadcastPOITaskRegionStateChange(false, TaskID, bDeactivated)
  end
  for _, TaskID in ipairs(EnterTaskIDs) do
    self:BroadcastPOITaskRegionStateChange(true, TaskID, false)
  end
end

function s_CSM_LP_POITaskRegionSystem:IsPOITaskRegionEventSuppressed()
  return next(self.POITaskRegionEventSuppressionSources) ~= nil
end

function s_CSM_LP_POITaskRegionSystem:CheckPlayerInRegion(InstanceID)
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil ~= POITaskRegionSystem then
    local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if nil ~= CharacterInfo then
      local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
      if bSuccess then
        local location = UE.FVector(Transform.Translation.X, Transform.Translation.Y, Transform.Translation.Z)
        POITaskRegionSystem:CheckPlayerInRegion(InstanceID, location)
      end
    end
  end
end

function s_CSM_LP_POITaskRegionSystem:BindCharacterPOITaskRegionStateChangeDelegate(luaobject, callback, ...)
  if self.CharacterPOITaskRegionStateChange then
    return self.CharacterPOITaskRegionStateChange:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_LP_POITaskRegionSystem:UnBindCharacterPOITaskRegionStateChangeDelegate(bind_id)
  if self.CharacterPOITaskRegionStateChange then
    self.CharacterPOITaskRegionStateChange:UnRegister(bind_id)
  end
end

function s_CSM_LP_POITaskRegionSystem:BindCharacterPOITaskInsideRegionStateChangeDelegate(luaobject, callback, ...)
  if self.CharacterPOITaskInsideRegionStateChange then
    return self.CharacterPOITaskInsideRegionStateChange:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_LP_POITaskRegionSystem:UnBindCharacterPOITaskInsideRegionStateChangeDelegate(bind_id)
  if self.CharacterPOITaskInsideRegionStateChange then
    self.CharacterPOITaskInsideRegionStateChange:UnRegister(bind_id)
  end
end

function s_CSM_LP_POITaskRegionSystem:IsInPOIRange(InLocation, POIInstanceID)
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil ~= POITaskRegionSystem then
    return POITaskRegionSystem:IsInPOIRange(InLocation, POIInstanceID)
  end
  return false
end

function s_CSM_LP_POITaskRegionSystem:IsInPOITaskRegion(TaskID)
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil ~= POITaskRegionSystem then
    return POITaskRegionSystem:IsInPOITaskRegion(TaskID)
  end
  return false
end

function s_CSM_LP_POITaskRegionSystem:CheckPlayerInRegionByTaskID(TaskID)
  local POITaskRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGamePOITaskRegionSystem.StaticClass())
  if nil ~= POITaskRegionSystem then
    local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if nil ~= CharacterInfo then
      local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
      if bSuccess then
        local location = UE.FVector(Transform.Translation.X, Transform.Translation.Y, Transform.Translation.Z)
        local res = POITaskRegionSystem:CheckPlayerInRegionByTaskID(TaskID, location)
        return res
      end
    end
  end
  return false
end

return s_CSM_LP_POITaskRegionSystem
