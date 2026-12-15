local s_Common_FunctionalNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TaskSystemConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")

function s_Common_FunctionalNPC:OnConstruct()
  _SP.Logger.Log(string.format("s_Common_FunctionalNPC:OnConstruct"))
  self.ServerTableDataName = {
    "P_FunctionalNPC_Com",
    "P_FunctionalNPCTable_Main",
    "P_FunctionalNPCTable_QD",
    "P_FunctionalNPC_Com_QD"
  }
  self.AllMapIDs = {}
  self.WaitingNPCDataMaps = {}
  self.FunctionalNPCInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCInfo)
  self.NecessaryNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NecessaryNPC)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.InstanceStateChangeBindID = nil
  self.DynamicInstanceStateChangeBindID = nil
  self.SystemNameIndex = nil
  self.WaitingMap = {}
  self.bNetDisconnected = false
  self.InFlightMapIDs = nil
  self.NetHandler_NetDisConnected = nil
  self.NetHandler_NetEstablish = nil
  self.FunctionalNPCNotifiedList = {}
  self.GetNPCTemplateDataDelegates = {}
  self.GetNavPositionDelegate = {}
  self.ExtraFunctionalNPCList = {}
  self.ToggleExtraFunctionalNPCSet = {}
  self.PendingRemoveExtraNPCList = {}
  self.HoldOnEndDistanceNPCList = {}
  self.CachedExtraFunctionalNPCStateList = {}
  self.TaskNPCLoadingDataByID = {}
  self.bFunctionalNPCActive = false
  self.TaskLoadingDestroyInstanceIDSet = {}
  self.TaskLoadingPendingSet = {}
  self.TaskLoadingDeferredRequests = {}
  self.bTaskLoadingWindowOpening = false
  self.bTaskLoadingWindowOpen = false
  self.bTaskLoadingProcessingRequests = false
  self.FunctionalNPCStateChangeDelegateList = {}
  self.FunctionalNPCIconIDToInstance = {}
  self.FunctionalNPCInstances = {}
  self.LoadedNPCStateList = {}
  self.PendingUnloadNPCQueue = {}
  self.PendingUnloadNPCMap = {}
  self.PendingUnloadNPCQueueHead = 1
  self.PendingUnloadNPCQueueTail = 0
  self.PendingUnloadTickHandle = nil
  self.FunctionalNPCDistanceCullingEnabled = false
  self.FunctionalNPCLoadDistance = nil
  self.FunctionalNPCUnloadDistance = nil
  self.FunctionalNPCLoadDistanceSquared = nil
  self.FunctionalNPCUnloadDistanceSquared = nil
  self.OnCharacterTransformUpdateHandle = nil
  self.OnHoldOnEndCharacterTransformUpdateHandle = nil
  self.WorldState = UE.EWorldState.EWS_Normal
  self.bSpawnGatePending = true
  self.SpawnGatePosition = nil
  self.SpawnGateTimer = 0
  self.InstanceStateByID = {}
  self.InstanceIDsByState = {}
  self.DistanceLoadedInstanceIDs = {}
  self.DistanceAppliedStateByID = {}
  self.ActiveActorNPCSet = {}
  self.ActiveActorNPCCount = 0
  self.PendingActiveGateNPCSet = {}
  self.ActiveGateApprovedSet = {}
  self.PendingGateExemptCheckNPCSet = {}
  self.PendingReloadActiveGateNPCSet = {}
  self.bReevaluatingAllFunctionalNPCStates = false
  local NPCTypes = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  self.ModeNameCache = {}
  for _, v in pairs(NPCTypes) do
    self.FunctionalNPCNotifiedList[v] = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self.GetNPCTemplateDataDelegates[v] = _SP.DeclarationUtil.LuaDelegate()
    self.ModeNameCache[v] = "WorldRegionEditMode_" .. v
  end
  self.DoCullingCheckNotify = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FunctionalNPCTaskCommonKeyNotify = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FunctionalNPCSetStateNotify = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FunctionalNPCInstanceStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CullingCheckTimer = 0
  self.CullingCheckInterval = 0
  self.bSkipUnlockConditionCheck = false
  local ETaskObjectSystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  local FunctionNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  self.FunctionNPCTypeMapping = {
    [ETaskObjectSystemType.NormalConversationNPC] = FunctionNPCType.NormalConversationNPC,
    [ETaskObjectSystemType.SavePoint] = FunctionNPCType.SavePoint,
    [ETaskObjectSystemType.CaseInspectNPC] = FunctionNPCType.CaseInspectNPC,
    [ETaskObjectSystemType.BillboardNPC] = FunctionNPCType.Billboard,
    [ETaskObjectSystemType.HuntPoster] = FunctionNPCType.HuntPoster,
    [ETaskObjectSystemType.CompanionNPC] = FunctionNPCType.CompanionNPC,
    [ETaskObjectSystemType.SequencePlayerNPC] = FunctionNPCType.SequencePlayer
  }
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  self.TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= self.TaskModule then
    local TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
end

function s_Common_FunctionalNPC:OnInitializeNetworkData(WaitingList)
  self:InitRawTableData()
end

function s_Common_FunctionalNPC:OnInitialize(WaitingList)
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  self.RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetworkDisconnected)
  self.NetHandler_NetEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.GameplaySystemDispatcher = self.ParentSubModule:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameplaySystemDispatcher then
    self.TaskLoadingHandle = self.GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.FunctionalNPC)
    self.TaskLoadingHandle:RegistSystemActivePrepare(self, self.OnTaskLoadingActivePrepare)
    self.TaskLoadingHandle:RegistSystemActiveStart(self, self.OnTaskLoadingActiveStart)
    self.TaskLoadingHandle:RegistSystemDeActiveStart(self, self.OnTaskLoadingDeActiveStart)
    self.TaskLoadingHandle:RegistSystemDeActivePrepare(self, self.OnTaskLoadingDeActivePrepare)
  end
  self:InitMapData(WaitingList)
  self.ConditionSystem = self.ParentSubModule:GetSubModuleSystem("FunctionalNPCCondition")
  self.ConditionSystem:RegisterFunctionalNPCUnlock(self, self.OnFunctionalNPCUnlocked)
  self.FuncNPCInfoSystem = self:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  self.VisibilityModule = _SP.ModuleManager.CurrentModule:GetSubModule("VisibilityModule")
  local InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceConflict")
  if nil == InstanceEventSource then
    InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  end
  if nil ~= InstanceEventSource then
    self.SystemNameIndex = UE.ESPLESystemType.WorldRegionEditMode
    self.InstanceStateChangeBindID = InstanceEventSource:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
    InstanceEventSource:RegisterDynamicSystemNameIndex(self.SystemNameIndex)
    self.DynamicInstanceStateChangeBindID = InstanceEventSource:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  self.bFunctionalNPCGateEnabled = true
  self.FunctionalNPCGateConfigCache = nil
  self.ScaleLevelConfig = self.SubModuleConfig.DynamicScaleConfig[-1]
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if MapModule then
    self.BigMapPrepareDataBindID = MapModule:RegisterBigMapPrepareDataCallback(self, self.OnBigMapPrepareData)
  end
  if MapModule and self.SystemNameIndex then
    self.MapSetTagBindID = MapModule:RegisterSystemSetTagNotify(self.SystemNameIndex, self, self.OnSetMapTagNotify)
    self.MapRemoveTagBindID = MapModule:RegisterSystemRemoveTagNotify(self.SystemNameIndex, self, self.OnRemoveMapTagNotify)
  end
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    NavigationModule:RegisterSetNavPointDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC, self, self.OnSetNavPoint)
    self.bNavPositionBind = NavigationModule:RegisterNavPositionHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC, self, self.OnSetNavPosition)
    self.bNavHeadBind = NavigationModule:RegisterNavHeadHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC, self, self.OnSetNavHead)
  end
  self.InteractingObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("InteractingObjectSubModule")
  self.InteractingObjectModuleActive = true
  self.bDialogueDisableTick = false
  self:GMAddDebugPanel()
end

function s_Common_FunctionalNPC:GMAddDebugPanel()
  local LoadDistanceInput = {
    type = "input",
    hinttext = "input LoadDistance here",
    width = 1000,
    value = tostring(self.ScaleLevelConfig.LoadDistance)
  }
  local UnloadDistanceInput = {
    type = "input",
    hinttext = "input UnLoadDistance here",
    width = 1100,
    value = tostring(self.ScaleLevelConfig.UnloadDistance)
  }
  local MaxActiveActorNPCCountInput = {
    type = "input",
    hinttext = "input MaxActiveActorNPCCount here",
    width = 500,
    value = tostring(self.ScaleLevelConfig.MaxActiveActorNPCCount)
  }
end

function s_Common_FunctionalNPC:OnEnableDebugChanged(bEnable)
  self.ParentSubModule:SetEnableDebug(bEnable)
end

function s_Common_FunctionalNPC:CacheAndClearFunctionalNPCGateConfig()
  self.FunctionalNPCGateConfigCache = {
    LoadDistance = self.ScaleLevelConfig.LoadDistance,
    UnloadDistance = self.ScaleLevelConfig.UnloadDistance,
    MaxActiveActorNPCCount = self.ScaleLevelConfig.MaxActiveActorNPCCount
  }
  self.ScaleLevelConfig.LoadDistance = nil
  self.ScaleLevelConfig.UnloadDistance = nil
  self.ScaleLevelConfig.MaxActiveActorNPCCount = nil
end

function s_Common_FunctionalNPC:RestoreFunctionalNPCGateConfig()
  self.ScaleLevelConfig.LoadDistance = self.FunctionalNPCGateConfigCache.LoadDistance
  self.ScaleLevelConfig.UnloadDistance = self.FunctionalNPCGateConfigCache.UnloadDistance
  self.ScaleLevelConfig.MaxActiveActorNPCCount = self.FunctionalNPCGateConfigCache.MaxActiveActorNPCCount
  self.FunctionalNPCGateConfigCache = nil
end

function s_Common_FunctionalNPC:OnFunctionalNPCGateEnabledChanged(bEnable)
  if self.bFunctionalNPCGateEnabled == bEnable then
    return
  end
  self.bFunctionalNPCGateEnabled = bEnable
  if bEnable then
    self:RestoreFunctionalNPCGateConfig()
  else
    self:CacheAndClearFunctionalNPCGateConfig()
    self.ActiveActorNPCSet = {}
    self.ActiveActorNPCCount = 0
    self.PendingActiveGateNPCSet = {}
    self.ActiveGateApprovedSet = {}
    self.PendingGateExemptCheckNPCSet = {}
    self.PendingReloadActiveGateNPCSet = {}
  end
  self:ReevaluateAllFunctionalNPCStates()
end

function s_Common_FunctionalNPC:SetLoadDistance(Distance)
  local Value = tonumber(Distance)
  if nil == Value then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:SetLoadDistance invalid Distance=%s", tostring(Distance)))
    return
  end
  local UnloadDistance = self.ScaleLevelConfig.UnloadDistance
  if nil ~= UnloadDistance and Value >= UnloadDistance then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:SetLoadDistance invalid distance range, LoadDistance=%s, UnloadDistance=%s", tostring(Value), tostring(UnloadDistance)))
    return
  end
  self.ScaleLevelConfig.LoadDistance = Value
  self:ReevaluateAllFunctionalNPCStates()
end

function s_Common_FunctionalNPC:SetUnLoadDistance(Distance)
  local Value = tonumber(Distance)
  if nil == Value then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:SetUnLoadDistance invalid Distance=%s", tostring(Distance)))
    return
  end
  local LoadDistance = self.ScaleLevelConfig.LoadDistance
  if nil ~= LoadDistance and Value <= LoadDistance then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:SetUnLoadDistance invalid distance range, LoadDistance=%s, UnloadDistance=%s", tostring(LoadDistance), tostring(Value)))
    return
  end
  self.ScaleLevelConfig.UnloadDistance = Value
  self:ReevaluateAllFunctionalNPCStates()
end

function s_Common_FunctionalNPC:SetMaxActiveActorNPCCount(Count)
  local Value = tonumber(Count)
  if nil == Value then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:SetMaxActiveActorNPCCount invalid Count=%s", tostring(Count)))
    return
  end
  self.ScaleLevelConfig.MaxActiveActorNPCCount = Value
  self:ReevaluateAllFunctionalNPCStates()
end

function s_Common_FunctionalNPC:OnActive(WaitingList)
  self.bFunctionalNPCActive = true
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
end

function s_Common_FunctionalNPC:OnClear(WaitingList)
  self.bFunctionalNPCActive = false
  self.bTaskLoadingWindowOpen = false
  self.TaskLoadingPendingSet = {}
  self.TaskLoadingDeferredRequests = {}
  self.TaskLoadingDestroyInstanceIDSet = {}
  if self.TaskNPCLoadingDataByID ~= nil then
    for _, LoadingData in pairs(self.TaskNPCLoadingDataByID) do
      LoadingData.bCreateLoadingRequested = false
      LoadingData.bCreateLoadingReady = false
    end
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:FlushPendingUnloadNPCQueue("OnClear")
  self:UnregisterDistanceCullingTransformUpdate("OnClear")
  if nil ~= self.OnHoldOnEndCharacterTransformUpdateHandle and nil ~= self.WorldRegionModule then
    self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnHoldOnEndCharacterTransformUpdateHandle)
  end
  self.OnHoldOnEndCharacterTransformUpdateHandle = nil
  self:ClearDistanceCullingState()
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
end

function s_Common_FunctionalNPC:OnUnInitialize()
  if self.NPCDataResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NPCDataResponseHandle)
    self.NPCDataResponseHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
  self.NetHandler_NetDisConnected = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablish)
  self.NetHandler_NetEstablish = nil
  self.InFlightMapIDs = nil
  self.bNetDisconnected = false
  self:FlushPendingUnloadNPCQueue("OnUnInitialize")
  self:UnregisterDistanceCullingTransformUpdate("OnUnInitialize")
  if false == self.bFunctionalNPCGateEnabled then
    self:RestoreFunctionalNPCGateConfig()
  end
  if nil ~= self.OnHoldOnEndCharacterTransformUpdateHandle and nil ~= self.WorldRegionModule then
    self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnHoldOnEndCharacterTransformUpdateHandle)
  end
  self.OnHoldOnEndCharacterTransformUpdateHandle = nil
  self:ClearDistanceCullingState()
  self.RawFunctionalNPCTable = nil
  self.FunctionalNPCInfoTable = nil
  self.NecessaryNPCTable = nil
  self.CachedExtraFunctionalNPCStateList = nil
  self.ExtraFunctionalNPCList = nil
  self.TaskNPCLoadingDataByID = nil
  self.TaskLoadingPendingSet = nil
  self.TaskLoadingDeferredRequests = nil
  self.bFunctionalNPCActive = false
  self.bTaskLoadingWindowOpening = false
  self.bTaskLoadingWindowOpen = false
  self.bTaskLoadingProcessingRequests = false
  if self.GameplaySystemDispatcher then
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.FunctionalNPC)
  end
  self.TaskLoadingDestroyInstanceIDSet = nil
  self.TaskLoadingHandle = nil
  self.GameplaySystemDispatcher = nil
  self.ToggleExtraFunctionalNPCSet = nil
  self.PendingRemoveExtraNPCList = nil
  self.HoldOnEndDistanceNPCList = nil
  self.FuncNPCInfoSystem = nil
  if nil ~= self.DynamicScaleChangeEventID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
  end
  self.DynamicScaleChangeEventID = nil
  local InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceConflict")
  if nil == InstanceEventSource then
    InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  end
  if nil ~= InstanceEventSource then
    if nil ~= self.InstanceStateChangeBindID then
      InstanceEventSource:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
      self.InstanceStateChangeBindID = nil
    end
    InstanceEventSource:UnregisterDynamicSystemNameIndex(self.SystemNameIndex)
    if nil ~= self.DynamicInstanceStateChangeBindID then
      InstanceEventSource:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
  end
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= self.OnTaskPersistentCreateBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
      self.OnTaskPersistentCreateBindID = nil
    end
    if nil ~= self.OnTaskPersistentDestroyBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
      self.OnTaskPersistentDestroyBindID = nil
    end
  end
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if MapModule then
    if self.BigMapPrepareDataBindID then
      MapModule:UnRegisterBigMapPrepareDataCallback(self.BigMapPrepareDataBindID)
      self.BigMapPrepareDataBindID = nil
    end
    if self.MapSetTagBindID then
      MapModule:UnRegisterSystemSetTagNotify(self.SystemNameIndex, self.MapSetTagBindID)
      self.MapSetTagBindID = nil
    end
    if self.MapRemoveTagBindID then
      MapModule:UnRegisterSystemRemoveTagNotify(self.SystemNameIndex, self.MapRemoveTagBindID)
      self.MapRemoveTagBindID = nil
    end
  end
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    NavigationModule:UnRegisterSetNavPointDelegate(_SP.DataManager.DataEnumTypeConfig.NavType.NPC)
    if self.bNavPositionBind then
      NavigationModule:UnRegisterNavPositionHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavType.NPC)
      self.bNavPositionBind = nil
    end
    if self.bNavHeadBind then
      NavigationModule:UnRegisterNavHeadHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavType.NPC)
      self.bNavHeadBind = nil
    end
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
  self.SystemNameIndex = nil
  self.FunctionalNPCNotifiedList = {}
  self.FunctionalNPCStateChangeDelegateList = {}
  self.GetNPCTemplateDataDelegates = {}
  self.GetNavPositionDelegate = {}
  self.FunctionalNPCIconIDToInstance = {}
  self.FunctionalNPCInstances = {}
  self.LoadedNPCStateList = {}
  self.PendingUnloadNPCQueue = {}
  self.PendingUnloadNPCMap = {}
  self.PendingUnloadNPCQueueHead = 1
  self.PendingUnloadNPCQueueTail = 0
  self.PendingUnloadTickHandle = nil
  self.RoleManagerSubModule = nil
  self.WorldRegionModule = nil
  self.ActiveActorNPCSet = {}
  self.ActiveActorNPCCount = 0
  self.PendingActiveGateNPCSet = {}
  self.ActiveGateApprovedSet = {}
  self.PendingGateExemptCheckNPCSet = {}
  self.PendingReloadActiveGateNPCSet = {}
  self.bReevaluatingAllFunctionalNPCStates = false
  self.bFunctionalNPCGateEnabled = nil
  self.FunctionalNPCGateConfigCache = nil
end

function s_Common_FunctionalNPC:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local ScaleLevelConfig
  local PlatformConfig = self.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    ScaleLevelConfig = PlatformConfig[ScaleLevel]
    if nil ~= ScaleLevelConfig then
      if ScaleLevelConfig ~= self.ScaleLevelConfig then
        if not self.bFunctionalNPCGateEnabled then
          self:RestoreFunctionalNPCGateConfig()
        end
        self.ScaleLevelConfig = ScaleLevelConfig
        if not self.bFunctionalNPCGateEnabled then
          self:CacheAndClearFunctionalNPCGateConfig()
        end
        self:RefreshCullingParameters()
      end
    else
      _SP.Logger.LogWarn(string.format("s_Common_FunctionalNPC:OnDynamicScaleChange, ScaleLevel=%d invalid", ScaleLevel))
    end
  else
    _SP.Logger.LogWarn(string.format("s_Common_FunctionalNPC:OnDynamicScaleChange, ScalePlatform%d invalid", ScalePlatform))
  end
end

function s_Common_FunctionalNPC:SetGlobalPause(bIsPause)
  if bIsPause then
    if self.CoreTickHandle ~= nil then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
    if nil ~= self.PendingUnloadTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PendingUnloadTickHandle)
      self.PendingUnloadTickHandle = nil
    end
  else
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    end
    if nil == self.PendingUnloadTickHandle and self.PendingUnloadNPCQueueHead <= self.PendingUnloadNPCQueueTail then
      self.PendingUnloadTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPendingUnloadTick)
    end
  end
end

function s_Common_FunctionalNPC:OnCoreTick(DeltaTime)
  if next(self.WaitingMap) ~= nil then
    local MapIDs = {}
    for MapID, _ in pairs(self.WaitingMap) do
      table.insert(MapIDs, MapID)
    end
    self:RequestNPCData(MapIDs)
  end
  if self.VisibilityModule then
    self.CullingCheckTimer = self.CullingCheckTimer + DeltaTime
    if self.CullingCheckTimer > self.CullingCheckInterval then
      self.CullingCheckTimer = 0
      self.DoCullingCheckNotify:Broadcast()
    end
  end
  self:TryTickSpawnGate(DeltaTime)
  if self:GetEnableDebug() then
    if not self.DebugformatTimer then
      self.DebugformatTimer = 0
    end
    self.DebugformatTimer = self.DebugformatTimer + DeltaTime
    if self.DebugformatTimer > 1 then
      self.DebugformatTimer = 0
    else
      return
    end
    if not self.RoleManagerSubModule then
      self.RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
    end
    local ActiveActorNPCCount = 0
    local ActiveNPCCount = 0
    for _, Instance in pairs(self.FunctionalNPCInstances) do
      if Instance.Active == true then
        ActiveNPCCount = ActiveNPCCount + 1
        local LoadHandle = Instance.InteractingObjectLoadHandle
        do
          local ActorClass = LoadHandle and LoadHandle.LoadedObject_Actor or nil
          if nil ~= ActorClass and ActorClass:GetDefaultObject():IsA(UE.AInteractingPlotActor.StaticClass()) then
            ActiveActorNPCCount = ActiveActorNPCCount + 1
          end
        end
      end
    end
    if not self.ScaleLevelConfig then
      return
    end
    local DebugText = string.format([[
FunctionalNPC Scale Config
LoadDistance=%s
UnloadDistance=%s
MaxActiveActorNPCCount=%s
ActiveActorNPCCount=%s
ActiveNPCCount=%s]], tostring(self.ScaleLevelConfig.LoadDistance), tostring(self.ScaleLevelConfig.UnloadDistance), tostring(self.ScaleLevelConfig.MaxActiveActorNPCCount), tostring(ActiveActorNPCCount), tostring(ActiveNPCCount))
    self.ShowDebug = true
    local ActiveColor = _SP.BaseType.FVector4:new(1, 1, 0, 1)
    local normalConversationNPCSystem = self:GetSubModuleOtherSystem("NormalConversationNPC")
    if nil == normalConversationNPCSystem or nil == normalConversationNPCSystem.CurrentNPCs or nil == self.RoleManagerSubModule then
      return
    end
    local PlayerX, PlayerY, PlayerZ = self.RoleManagerSubModule:GetCharacterLocation()
    if nil == PlayerX or nil == PlayerY or nil == PlayerZ then
      return
    end
    local NearestNPCs = {}
    for _, functionalNPC in pairs(normalConversationNPCSystem.CurrentNPCs) do
    end
  end
end

function s_Common_FunctionalNPC:OnWorldStateChange(FromWorldState, ToWorldState)
  self.WorldState = ToWorldState.EWS
  if self.InteractingObjectModule == nil then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:OnWorldStateChange, self.InteractingObjectModule is nil, FromWorldState=%s, ToWorldState=%s", tostring(FromWorldState), tostring(ToWorldState)))
    return
  end
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    if self.InteractingObjectModuleActive == true then
      for _, ModuleName in pairs(self.ModeNameCache) do
        self.InteractingObjectModule:DeActiveModule(ModuleName)
      end
      self.InteractingObjectModuleActive = false
    end
  elseif self.InteractingObjectModuleActive == false then
    for _, ModuleName in pairs(self.ModeNameCache) do
      self.InteractingObjectModule:ActiveModule(ModuleName)
    end
    self.InteractingObjectModuleActive = true
  end
  self:HandleDialogueState(FromWorldState, ToWorldState)
end

function s_Common_FunctionalNPC:HandleDialogueState(FromWorldState, ToWorldState)
  local bHide = ToWorldState.EWS == UE.EWorldState.EWS_Dialogue
  local bShow = FromWorldState.EWS == UE.EWorldState.EWS_Dialogue
  if not bHide and not bShow then
    return
  end
  if self.InteractingObjectModule == nil then
    return
  end
  local NPCTypes = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  if true == bHide and self.bDialogueDisableTick == false then
    _SP.Logger.Log(string.format("s_Common_FunctionalNPC:HandleDialogueState SetDisablePlotActorTickByModule, FromWorldState=%s, ToWorldState=%s", tostring(FromWorldState), tostring(ToWorldState)))
    self.InteractingObjectModule:SetDisablePlotActorTickByModule(self.ModeNameCache[NPCTypes.NormalConversationNPC])
    self.bDialogueDisableTick = true
  elseif true == bShow and true == self.bDialogueDisableTick then
    _SP.Logger.Log(string.format("s_Common_FunctionalNPC:HandleDialogueState SetRevertPlotActorTickByModule, FromWorldState=%s, ToWorldState=%s", tostring(FromWorldState), tostring(ToWorldState)))
    self.InteractingObjectModule:SetRevertPlotActorTickByModule(self.ModeNameCache[NPCTypes.NormalConversationNPC])
    self.bDialogueDisableTick = false
  end
end

function s_Common_FunctionalNPC:InitRawTableData()
  local FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  self.RawFunctionalNPCTable = {}
  _SP.DeepCopyTable(FunctionalNPCTable, self.RawFunctionalNPCTable)
end

function s_Common_FunctionalNPC:InitMapData(WaitingList)
  if self.bAllNPCDataFinished == true then
    return
  end
  if not self.WorldRegionModule then
    return
  end
  self.CurrentMapID = self.WorldRegionModule:GetCurrentMapID()
  self.CurWorldID = tonumber(string.sub(tostring(self.CurrentMapID), 1, 3))
  local WorldIDList = self.WorldRegionModule:GetCurrentHostAndSewerWorldIDs()
  local WorldIDSet = {}
  for _, WorldID in ipairs(WorldIDList) do
    WorldIDSet[WorldID] = true
  end
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  if not MapDataTable then
    return
  end
  self.AllMapIDs = {}
  local WorldMapCount = 0
  for _, MapData in pairs(MapDataTable) do
    if true == WorldIDSet[MapData.WorldID] and self.AllMapIDs[MapData.ID] == nil then
      self.AllMapIDs[MapData.ID] = false
      WorldMapCount = WorldMapCount + 1
    end
  end
  self.WaitingListHandle = WaitingList:RegisterWaitingList("s_Common_FunctionalNPC:InitMapData")
  self:RequestNPCData()
end

function s_Common_FunctionalNPC:OnNetworkDisconnected()
  self.bNetDisconnected = true
  local InFlightMapIDs = self.InFlightMapIDs
  self.InFlightMapIDs = nil
  if nil ~= self.NPCDataResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NPCDataResponseHandle)
    self.NPCDataResponseHandle = nil
  end
  local RequeueCount = 0
  if nil ~= InFlightMapIDs then
    for _, MapID in ipairs(InFlightMapIDs) do
      self.WaitingMap[MapID] = true
      RequeueCount = RequeueCount + 1
    end
  end
  local WaitingCount = 0
  for _ in pairs(self.WaitingMap) do
    WaitingCount = WaitingCount + 1
  end
  _SP.Logger.Log(string.format("s_Common_FunctionalNPC:OnNetworkDisconnected, requeue_count=%d waiting_count=%d", RequeueCount, WaitingCount))
end

function s_Common_FunctionalNPC:OnEstablish()
  self.bNetDisconnected = false
  local MapIDs = {}
  for MapID, _ in pairs(self.WaitingMap) do
    MapIDs[#MapIDs + 1] = MapID
  end
  if 0 == #MapIDs then
    if self.WaitingListHandle then
      _SP.Logger.Log("s_Common_FunctionalNPC:OnEstablish, no pending map, release waiting list")
      self.WaitingListHandle:OnWaitingOver()
      self.WaitingListHandle = nil
    end
    return
  end
  self.WaitingMap = {}
  _SP.Logger.Log(string.format("s_Common_FunctionalNPC:OnEstablish, resume npc pos request, map_count=%d map_ids=[%s]", #MapIDs, table.concat(MapIDs, ",")))
  self:RequestNPCData(MapIDs)
end

function s_Common_FunctionalNPC:OnBigMapPrepareData(WaitingList)
  if self.AllMapIDs == nil or nil == next(self.AllMapIDs) then
    return
  end
  self.WaitingListHandle = WaitingList:RegisterWaitingList("s_Common_FunctionalNPC:WaitingNPCMapData")
  local MapIDs = {}
  for MapID, _ in pairs(self.AllMapIDs) do
    table.insert(MapIDs, MapID)
  end
  self:RequestNPCData(MapIDs)
end

function s_Common_FunctionalNPC:RequestNPCData(MapIDs)
  local RequestSource = "explicit"
  if nil == MapIDs then
    RequestSource = "nearby"
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if not WorldRegionSystemUE then
      return
    end
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    MapIDs = self.WorldRegionModule:GetSubRegionsByRange(SpawnTransform.Translation, self.SubModuleConfig.FindNearByRegionRange)
  end
  if nil == next(MapIDs) then
    if self.WaitingListHandle then
      self.WaitingListHandle:OnWaitingOver()
      self.WaitingListHandle = nil
    end
    return
  end
  local MapIDText = table.concat(MapIDs, ",")
  if self.NPCDataResponseHandle or self.bNetDisconnected then
    for i, v in ipairs(MapIDs) do
      self.WaitingMap[v] = true
    end
    local WaitingMapIDs = {}
    for WaitingMapID, _ in pairs(self.WaitingMap) do
      table.insert(WaitingMapIDs, WaitingMapID)
    end
    return
  end
  if _SP.NetWork:IsNetMode() then
    self.InFlightMapIDs = MapIDs
    self.NPCDataResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NPC_POS_RES.cmd, self, self.OnNPCDataResponse, MapIDs)
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NPC_POS_REQ, {map_ids = MapIDs}, false)
  elseif self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_Common_FunctionalNPC:OnNPCDataResponse(msg, MapIDs)
  local MapIDText = table.concat(MapIDs, ",")
  if self.NPCDataResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NPCDataResponseHandle)
    self.NPCDataResponseHandle = nil
  end
  self.InFlightMapIDs = nil
  if "table" ~= type(msg) or "table" ~= type(msg.npcs) then
    _SP.Logger.LogWarn(string.format("s_Common_FunctionalNPC:OnNPCDataResponse, invalid rsp, npcs missing, map_ids=[%s]", MapIDText))
    if self.WaitingListHandle then
      self.WaitingListHandle:OnWaitingOver()
      self.WaitingListHandle = nil
    end
    return
  end
  for Index, NPCInfo in ipairs(msg.npcs) do
    local NPCData = self.RawFunctionalNPCTable[NPCInfo.id]
    if NPCData then
      NPCData.Rotation = _SP.BaseType.FRotator:new(NPCInfo.rot.x / 100, NPCInfo.rot.y / 100, NPCInfo.rot.z / 100)
      NPCData.Position = _SP.BaseType.FVector:new(NPCInfo.pos.x / 100, NPCInfo.pos.y / 100, NPCInfo.pos.z / 100)
    else
    end
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  local LoadInstanceIDs = {}
  _SP.DeepCopyTable(self.WaitingNPCDataMaps[UE.ESPLEInstancesState.Load], LoadInstanceIDs)
  self.WaitingNPCDataMaps[UE.ESPLEInstancesState.Load] = nil
  self:OnInstanceStateChange(UE.ESPLEInstancesState.Load, self.SystemNameIndex, LoadInstanceIDs, true)
  local ActiveInstanceIDs = {}
  _SP.DeepCopyTable(self.WaitingNPCDataMaps[UE.ESPLEInstancesState.Active], ActiveInstanceIDs)
  self.WaitingNPCDataMaps[UE.ESPLEInstancesState.Active] = nil
  self:OnInstanceStateChange(UE.ESPLEInstancesState.Active, self.SystemNameIndex, ActiveInstanceIDs, true)
  for _, MapID in ipairs(MapIDs) do
    self.AllMapIDs[MapID] = nil
    self.WaitingMap[MapID] = nil
  end
  local RemainingMapIDs = {}
  for MapID, _ in pairs(self.AllMapIDs) do
    table.insert(RemainingMapIDs, MapID)
  end
end

function s_Common_FunctionalNPC:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs, bRequestData)
  if not InstanceIDs then
    return
  end
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  if UE.ESPLEInstancesState.Load == InstanceState or UE.ESPLEInstancesState.Active == InstanceState then
    local FullDataInstanceIDs = {}
    local WaitingMapIDs = {}
    local SeenMapIDs = {}
    for _, InstanceID in pairs(InstanceIDs) do
      local NPCData = self.RawFunctionalNPCTable[InstanceID]
      if nil == NPCData or NPCData.Position then
        table.insert(FullDataInstanceIDs, InstanceID)
      else
        if nil == self.WaitingNPCDataMaps[InstanceState] then
          self.WaitingNPCDataMaps[InstanceState] = {}
        end
        table.insert(self.WaitingNPCDataMaps[InstanceState], InstanceID)
        if not SeenMapIDs[NPCData.MapID] then
          SeenMapIDs[NPCData.MapID] = true
          table.insert(WaitingMapIDs, NPCData.MapID)
        end
      end
    end
    if #WaitingMapIDs > 0 and not bRequestData then
      self:RequestNPCData(WaitingMapIDs)
    elseif self.WaitingNPCDataMaps[InstanceState] then
      for _, InstanceID in pairs(self.WaitingNPCDataMaps[InstanceState]) do
      end
    end
    if #FullDataInstanceIDs > 0 then
      self:HandleInstanceStateChange(InstanceState, SystemNameIndex, FullDataInstanceIDs, false)
    end
    return
  end
  if UE.ESPLEInstancesState.Deactive == InstanceState or UE.ESPLEInstancesState.Unload == InstanceState then
    local RemovedInstanceIDs = {}
    for _, InstanceID in pairs(InstanceIDs) do
      RemovedInstanceIDs[InstanceID] = true
    end
    for _, WaitingState in ipairs({
      UE.ESPLEInstancesState.Load,
      UE.ESPLEInstancesState.Active
    }) do
      local WaitingInstanceIDs = self.WaitingNPCDataMaps[WaitingState]
      if WaitingInstanceIDs then
        for Index = #WaitingInstanceIDs, 1, -1 do
          if RemovedInstanceIDs[WaitingInstanceIDs[Index]] then
            table.remove(WaitingInstanceIDs, Index)
          end
        end
        if 0 == #WaitingInstanceIDs then
          self.WaitingNPCDataMaps[WaitingState] = nil
        end
      end
    end
  end
  self:HandleInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs, false)
end

function s_Common_FunctionalNPC:HandleInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs, bDistanceSimulated)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  if not bDistanceSimulated and not self.FunctionalNPCDistanceCullingEnabled then
    if InstanceState == SwitchState.Unload then
      self:LogPendingUnload("BATCH_RECEIVE frame=%s count=%s perFrame=%s simulated=%s", tostring(self:GetCurrentFrameNumber()), tostring(#InstanceIDs), tostring(self:GetFunctionalNPCUnloadPerFrame()), tostring(bDistanceSimulated))
    end
    for _, id in pairs(InstanceIDs) do
      self:UpdateInstanceStateCache(id, InstanceState)
      local NPCData = self.RawFunctionalNPCTable[id]
      if nil == NPCData then
        NPCData = self.ExtraFunctionalNPCList[id]
      end
      if nil ~= NPCData then
        self:HandleSingleInstanceStateChange(InstanceState, NPCData, false)
      else
        _SP.Logger.LogWarn(string.format("s_Common_FunctionalNPC:OnInstanceStateChange, NPCData is nil, id=%d", id))
      end
    end
    return
  end
  if InstanceState == SwitchState.Unload then
    self:LogPendingUnload("BATCH_RECEIVE frame=%s count=%s perFrame=%s simulated=%s", tostring(self:GetCurrentFrameNumber()), tostring(#InstanceIDs), tostring(self:GetFunctionalNPCUnloadPerFrame()), tostring(bDistanceSimulated))
  end
  for _, id in pairs(InstanceIDs) do
    local NPCData = self.RawFunctionalNPCTable[id]
    if nil == NPCData then
      NPCData = self.ExtraFunctionalNPCList[id]
    end
    if nil ~= NPCData then
      if not bDistanceSimulated then
        self:UpdateInstanceStateCache(id, InstanceState)
      end
      self:HandleSingleInstanceStateChange(InstanceState, NPCData, bDistanceSimulated)
    else
      _SP.Logger.LogWarn(string.format("s_Common_FunctionalNPC:OnInstanceStateChange, NPCData is nil, id=%d", id))
    end
  end
end

function s_Common_FunctionalNPC:HandleSingleInstanceStateChange(InstanceState, NPCData, bDistanceSimulated)
  local SwitchState = UE.ESPLEInstancesState
  local InstanceID = NPCData.ID
  if bDistanceSimulated or not self.FunctionalNPCDistanceCullingEnabled then
    self:ExecuteInstanceStateChange(InstanceState, NPCData)
    if self.FunctionalNPCDistanceCullingEnabled then
      if InstanceState == SwitchState.Load or InstanceState == SwitchState.Active then
        self.DistanceLoadedInstanceIDs[InstanceID] = true
      elseif InstanceState == SwitchState.Deactive or InstanceState == SwitchState.Unload then
        self.DistanceLoadedInstanceIDs[InstanceID] = nil
      end
    end
    self.DistanceAppliedStateByID[InstanceID] = InstanceState
    return
  end
  if InstanceState == SwitchState.Deactive or InstanceState == SwitchState.Unload then
    if self:CheckDistanceGateExempt(NPCData) then
      return
    end
    self.DistanceLoadedInstanceIDs[InstanceID] = nil
    self:ExecuteInstanceStateChange(InstanceState, NPCData)
    self.DistanceAppliedStateByID[InstanceID] = InstanceState
    return
  end
  if InstanceState == SwitchState.Load or InstanceState == SwitchState.Active then
    local Distance = self:GetDistanceToCurrentCharacter(NPCData)
    if nil == Distance then
      self:ExecuteInstanceStateChange(InstanceState, NPCData)
      self.DistanceAppliedStateByID[InstanceID] = InstanceState
      return
    end
    if Distance < self.FunctionalNPCLoadDistanceSquared or self:CheckDistanceGateExempt(NPCData) then
      if InstanceState == SwitchState.Active and self.DistanceLoadedInstanceIDs[InstanceID] ~= true then
        self:ExecuteInstanceStateChange(SwitchState.Load, NPCData)
        self.DistanceAppliedStateByID[InstanceID] = SwitchState.Load
      end
      self:ExecuteInstanceStateChange(InstanceState, NPCData)
      self.DistanceLoadedInstanceIDs[InstanceID] = true
      self.DistanceAppliedStateByID[InstanceID] = InstanceState
    else
      self.DistanceLoadedInstanceIDs[InstanceID] = nil
    end
    return
  end
  self:ExecuteInstanceStateChange(InstanceState, NPCData)
  self.DistanceAppliedStateByID[InstanceID] = InstanceState
end

function s_Common_FunctionalNPC:LogPendingUnload(Format, ...)
end

function s_Common_FunctionalNPC:GetFunctionalNPCUnloadPerFrame()
  local UnloadPerFrame = self.SubModuleConfig and self.SubModuleConfig.FunctionalNPCUnloadPerFrame or nil
  if type(UnloadPerFrame) ~= "number" or UnloadPerFrame < 1 then
    return 3
  end
  return UnloadPerFrame
end

function s_Common_FunctionalNPC:GetCurrentFrameNumber()
  return _SP.GEnv and _SP.GEnv.GameFrameNumber or nil
end

function s_Common_FunctionalNPC:GetDistanceToCurrentCharacter(NPCData)
  local SpawnGatePosition = self.SpawnGatePosition
  if self.bSpawnGatePending and nil ~= SpawnGatePosition and nil ~= NPCData and nil ~= NPCData.Position then
    local DeltaX = NPCData.Position.x - SpawnGatePosition.x
    local DeltaY = NPCData.Position.y - SpawnGatePosition.y
    local DeltaZ = NPCData.Position.z - SpawnGatePosition.z
    return DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
  end
  if nil == self.RoleManagerSubModule then
    return nil
  end
  if nil == NPCData or nil == NPCData.Position then
    return nil
  end
  local X, Y, Z = self.RoleManagerSubModule:GetCharacterLocation()
  local DeltaX = NPCData.Position.x - X
  local DeltaY = NPCData.Position.y - Y
  local DeltaZ = NPCData.Position.z - Z
  return DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
end

function s_Common_FunctionalNPC:GetDistanceToTransform(InTransform, NPCData)
  if nil == NPCData or nil == NPCData.Position then
    return nil
  end
  local Location
  if nil ~= InTransform then
    if nil ~= InTransform.GetLocation then
      Location = InTransform:GetLocation()
    elseif nil ~= InTransform.GetTranslation then
      Location = InTransform:GetTranslation()
    elseif nil ~= InTransform.Translation then
      Location = InTransform.Translation
    elseif nil ~= InTransform.Location then
      Location = InTransform.Location
    elseif nil ~= InTransform.x then
      Location = InTransform
    end
  end
  if nil == Location then
    return self:GetDistanceToCurrentCharacter(NPCData)
  end
  local DeltaX = NPCData.Position.x - Location.x
  local DeltaY = NPCData.Position.y - Location.y
  local DeltaZ = NPCData.Position.z - Location.z
  return DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
end

function s_Common_FunctionalNPC:TryTickSpawnGate(DeltaTime)
  if not self.bSpawnGatePending then
    return
  end
  if not self.FunctionalNPCDistanceCullingEnabled then
    return
  end
  local Interval = self.SubModuleConfig.FunctionalNPCSpawnGateCheckInterval or 0.1
  self.SpawnGateTimer = self.SpawnGateTimer + DeltaTime
  if Interval > self.SpawnGateTimer then
    return
  end
  self.SpawnGateTimer = 0
  if self.SpawnGatePosition == nil then
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if nil == WorldRegionSystemUE then
      return
    end
    local bValid, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    if not bValid or nil == SpawnTransform then
      return
    end
    local Translation = SpawnTransform.Translation
    if nil == Translation or 0 == Translation.x and 0 == Translation.y and 0 == Translation.z then
      return
    end
    self.SpawnGatePosition = {
      x = Translation.x,
      y = Translation.y,
      z = Translation.z
    }
  end
  self:OnCharacterTransformUpdate()
end

function s_Common_FunctionalNPC:OnCharacterTransformUpdate(InTransform)
  if not self.FunctionalNPCDistanceCullingEnabled then
    return
  end
  if nil ~= InTransform and self.bSpawnGatePending then
    self.bSpawnGatePending = false
    self.SpawnGatePosition = nil
    self.SpawnGateTimer = 0
  end
  self:ReevaluateAllFunctionalNPCStates(InTransform)
end

function s_Common_FunctionalNPC:ReevaluateAllFunctionalNPCStates(InTransform)
  local bWasDistanceCullingEnabled = self.FunctionalNPCDistanceCullingEnabled
  self:RefreshCullingParameters()
  if self.FunctionalNPCDistanceCullingEnabled and not bWasDistanceCullingEnabled then
    for InstanceID, _ in pairs(self.FunctionalNPCInstances) do
      self.DistanceLoadedInstanceIDs[InstanceID] = true
    end
  end
  local SwitchState = UE.ESPLEInstancesState
  self.bReevaluatingAllFunctionalNPCStates = true
  if self:GetEnableDebug() then
    local PendingActiveCount = 0
    local PendingActorTypeCount = 0
    local PendingReloadCount = 0
    for _ in pairs(self.PendingActiveGateNPCSet) do
      PendingActiveCount = PendingActiveCount + 1
    end
    for _ in pairs(self.PendingGateExemptCheckNPCSet) do
      PendingActorTypeCount = PendingActorTypeCount + 1
    end
    for _ in pairs(self.PendingReloadActiveGateNPCSet) do
      PendingReloadCount = PendingReloadCount + 1
    end
    if self.ScaleLevelConfig then
      local MaxCountForLog = self.ScaleLevelConfig.MaxActiveActorNPCCount
    end
  end
  if self.FunctionalNPCDistanceCullingEnabled then
    self:CheckDistanceCullingStateSet(SwitchState.Load, InTransform)
    self:CheckDistanceCullingStateSet(SwitchState.Active, InTransform)
  else
    local LoadInstanceSet = self.InstanceIDsByState[SwitchState.Load]
    if nil ~= LoadInstanceSet then
      for InstanceID, _ in pairs(LoadInstanceSet) do
        if nil == self:GetFunctionalNPCInstance(InstanceID) then
          local NPCData = self.RawFunctionalNPCTable[InstanceID] or self.ExtraFunctionalNPCList[InstanceID]
          self:HandleSingleInstanceStateChange(SwitchState.Load, NPCData, true)
        end
      end
    end
    local ActiveInstanceSet = self.InstanceIDsByState[SwitchState.Active]
    if nil ~= ActiveInstanceSet then
      for InstanceID, _ in pairs(ActiveInstanceSet) do
        if true ~= self.PendingReloadActiveGateNPCSet[InstanceID] then
          local NPCData = self.RawFunctionalNPCTable[InstanceID] or self.ExtraFunctionalNPCList[InstanceID]
          if NPCData then
            if nil == self:GetFunctionalNPCInstance(InstanceID) then
              self:HandleSingleInstanceStateChange(SwitchState.Load, NPCData, true)
            end
            self:HandleSingleInstanceStateChange(SwitchState.Active, NPCData, true)
          end
        end
      end
    end
    self.bReevaluatingAllFunctionalNPCStates = false
    self:PromotePendingActiveGate()
    return
  end
  
  local function GetDistance(NPCData)
    if nil ~= InTransform then
      return self:GetDistanceToTransform(InTransform, NPCData)
    end
    return self:GetDistanceToCurrentCharacter(NPCData)
  end
  
  for InstanceID, _ in pairs(self.PendingActiveGateNPCSet) do
    if self.InstanceStateByID[InstanceID] ~= SwitchState.Active then
      self.PendingActiveGateNPCSet[InstanceID] = nil
    end
  end
  for InstanceID, _ in pairs(self.PendingGateExemptCheckNPCSet) do
    if self.InstanceStateByID[InstanceID] ~= SwitchState.Active then
      self.PendingGateExemptCheckNPCSet[InstanceID] = nil
    end
  end
  for InstanceID, _ in pairs(self.PendingReloadActiveGateNPCSet) do
    if self.InstanceStateByID[InstanceID] ~= SwitchState.Active then
      self.PendingReloadActiveGateNPCSet[InstanceID] = nil
    end
  end
  local QuotaNPCToUnload = {}
  for InstanceID, _ in pairs(self.ActiveActorNPCSet) do
    if self.InstanceStateByID[InstanceID] ~= SwitchState.Active then
      QuotaNPCToUnload[InstanceID] = self.RawFunctionalNPCTable[InstanceID] or self.ExtraFunctionalNPCList[InstanceID]
    end
  end
  for InstanceID, NPCData in pairs(QuotaNPCToUnload) do
    if nil ~= NPCData then
      if self.DistanceAppliedStateByID[InstanceID] ~= SwitchState.Deactive then
        self:HandleSingleInstanceStateChange(SwitchState.Deactive, NPCData, true)
      end
      self:HandleSingleInstanceStateChange(SwitchState.Unload, NPCData, true)
    end
  end
  local CandidateByID = {}
  local ActiveStateInstanceSet = self.InstanceIDsByState[SwitchState.Active]
  
  local function AddCandidate(InstanceID, NPCData)
    if self.InstanceStateByID[InstanceID] ~= SwitchState.Active then
      self.PendingActiveGateNPCSet[InstanceID] = nil
      self.PendingGateExemptCheckNPCSet[InstanceID] = nil
      self.PendingReloadActiveGateNPCSet[InstanceID] = nil
      return
    end
    local Distance = GetDistance(NPCData) or math.huge
    local bDistanceEligible = self.DistanceLoadedInstanceIDs[InstanceID] == true or self:CheckDistanceGateExempt(NPCData) or Distance < self.FunctionalNPCLoadDistanceSquared
    if not bDistanceEligible then
      return
    end
    local bQuantityExempt = self:CheckQuantityGateExempt(NPCData)
    if nil == bQuantityExempt then
      self.PendingActiveGateNPCSet[InstanceID] = nil
      self.PendingGateExemptCheckNPCSet[InstanceID] = NPCData
      local bNeedsLoad = nil ~= self.PendingUnloadNPCMap[InstanceID] or nil == self:GetFunctionalNPCInstance(InstanceID)
      if bNeedsLoad then
        self:HandleSingleInstanceStateChange(SwitchState.Load, NPCData, true)
      end
      return
    end
    self.PendingGateExemptCheckNPCSet[InstanceID] = nil
    if bQuantityExempt then
      self.PendingActiveGateNPCSet[InstanceID] = nil
      if true ~= self.ActiveGateApprovedSet[InstanceID] then
        self:GrantActiveQuantityGate(NPCData)
        self:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData)
      end
      return
    end
    CandidateByID[InstanceID] = NPCData
  end
  
  if nil ~= ActiveStateInstanceSet then
    for InstanceID, _ in pairs(ActiveStateInstanceSet) do
      local NPCData = self.RawFunctionalNPCTable[InstanceID] or self.ExtraFunctionalNPCList[InstanceID]
      if nil ~= NPCData then
        AddCandidate(InstanceID, NPCData)
      end
    end
  end
  for InstanceID, NPCData in pairs(self.PendingActiveGateNPCSet) do
    if nil ~= ActiveStateInstanceSet and true == ActiveStateInstanceSet[InstanceID] then
      AddCandidate(InstanceID, NPCData)
    end
  end
  local Candidates = {}
  for InstanceID, NPCData in pairs(CandidateByID) do
    if nil ~= NPCData.ImportantNPC and NPCData.ImportantNPC > 0 then
      local a = 0
    end
    Candidates[#Candidates + 1] = {
      InstanceID = InstanceID,
      NPCData = NPCData,
      bIsDynamic = true == NPCData.Dynamic or nil ~= NPCData.ImportantNPC and NPCData.ImportantNPC > 0,
      Distance = GetDistance(NPCData) or math.huge
    }
  end
  table.sort(Candidates, function(Left, Right)
    if Left.bIsDynamic ~= Right.bIsDynamic then
      return Left.bIsDynamic
    end
    if Left.Distance ~= Right.Distance then
      return Left.Distance < Right.Distance
    end
    return Left.InstanceID < Right.InstanceID
  end)
  local MaxCount = self.ScaleLevelConfig.MaxActiveActorNPCCount
  local TargetActiveActorNPCSet = {}
  for Index, Candidate in ipairs(Candidates) do
    if nil == MaxCount or Index <= MaxCount then
      TargetActiveActorNPCSet[Candidate.InstanceID] = true
    end
  end
  for _, Candidate in ipairs(Candidates) do
    if true == TargetActiveActorNPCSet[Candidate.InstanceID] then
      if true ~= self.ActiveActorNPCSet[Candidate.InstanceID] then
        self.PendingActiveGateNPCSet[Candidate.InstanceID] = Candidate.NPCData
      else
        self.PendingActiveGateNPCSet[Candidate.InstanceID] = nil
      end
    else
      self.PendingActiveGateNPCSet[Candidate.InstanceID] = Candidate.NPCData
    end
  end
  local DemotedNPCByID = {}
  for InstanceID, _ in pairs(self.ActiveActorNPCSet) do
    if true ~= TargetActiveActorNPCSet[InstanceID] then
      DemotedNPCByID[InstanceID] = self.RawFunctionalNPCTable[InstanceID] or self.ExtraFunctionalNPCList[InstanceID]
    end
  end
  for InstanceID, NPCData in pairs(DemotedNPCByID) do
    if nil ~= NPCData then
      if self.DistanceAppliedStateByID[InstanceID] ~= SwitchState.Deactive then
        self:HandleSingleInstanceStateChange(SwitchState.Deactive, NPCData, true)
      end
      self:HandleSingleInstanceStateChange(SwitchState.Unload, NPCData, true)
      self.PendingActiveGateNPCSet[InstanceID] = NPCData
      self.PendingReloadActiveGateNPCSet[InstanceID] = true
    end
  end
  for _, Candidate in ipairs(Candidates) do
    if true == TargetActiveActorNPCSet[Candidate.InstanceID] then
      local bHasInstance = nil ~= self:GetFunctionalNPCInstance(Candidate.InstanceID)
      local bNeedsActive = true ~= self.ActiveActorNPCSet[Candidate.InstanceID] or self.DistanceAppliedStateByID[Candidate.InstanceID] == SwitchState.Deactive or nil ~= self.PendingUnloadNPCMap[Candidate.InstanceID] or not bHasInstance
      if bNeedsActive then
        if nil ~= self.PendingUnloadNPCMap[Candidate.InstanceID] or not bHasInstance then
          self:HandleSingleInstanceStateChange(SwitchState.Load, Candidate.NPCData, true)
        end
        self:HandleSingleInstanceStateChange(SwitchState.Active, Candidate.NPCData, true)
      end
    end
  end
  self.bReevaluatingAllFunctionalNPCStates = false
  self:PromotePendingActiveGate()
  if self:GetEnableDebug() then
    local PendingActiveCount = 0
    local PendingActorTypeCount = 0
    local PendingReloadCount = 0
    for _ in pairs(self.PendingActiveGateNPCSet) do
      PendingActiveCount = PendingActiveCount + 1
    end
    for _ in pairs(self.PendingGateExemptCheckNPCSet) do
      PendingActorTypeCount = PendingActorTypeCount + 1
    end
    for _ in pairs(self.PendingReloadActiveGateNPCSet) do
      PendingReloadCount = PendingReloadCount + 1
    end
  end
end

function s_Common_FunctionalNPC:OnHoldOnEndCharacterTransformUpdate(InTransform)
  if self.HoldOnEndDistanceNPCList == nil or nil == next(self.HoldOnEndDistanceNPCList) then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  local PendingRemoveIDs = {}
  for InstanceID, HoldOnEndData in pairs(self.HoldOnEndDistanceNPCList) do
    local NPCData = self.ExtraFunctionalNPCList[InstanceID]
    local Distance = self:GetDistanceToTransform(InTransform, NPCData)
    if nil ~= Distance and Distance > HoldOnEndData.Distance then
      PendingRemoveIDs[#PendingRemoveIDs + 1] = InstanceID
    end
  end
  for _, InstanceID in ipairs(PendingRemoveIDs) do
    local NPCData = self.ExtraFunctionalNPCList[InstanceID]
    self.HoldOnEndDistanceNPCList[InstanceID] = nil
    self.PendingRemoveExtraNPCList[InstanceID] = nil
    if nil ~= NPCData then
      self.ExtraFunctionalNPCList[InstanceID] = nil
      self.TaskNPCLoadingDataByID[InstanceID] = nil
      local InstanceConflictModule = self.ParentSubModule.MainModule:GetSubModule("InstanceConflict")
      if nil ~= InstanceConflictModule then
        InstanceConflictModule:NotifyHoldOnEndNPCRemoved(InstanceID)
      end
      self:UpdateInstanceStateCache(InstanceID, SwitchState.Deactive)
      self:ExecuteInstanceStateChange(SwitchState.Deactive, NPCData)
      self:UpdateInstanceStateCache(InstanceID, SwitchState.Unload)
      self:ExecuteInstanceStateChange(SwitchState.Unload, NPCData)
      self.LoadedNPCStateList[InstanceID] = nil
      self:ClearInstanceStateCache(InstanceID)
    end
  end
  self:RefreshHoldOnEndTransformUpdateRegister()
end

function s_Common_FunctionalNPC:CheckDistanceCullingStateSet(InstanceState, InTransform)
  local InstanceSet = self.InstanceIDsByState and self.InstanceIDsByState[InstanceState] or nil
  if nil == InstanceSet then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  local InstanceIDs = {}
  for InstanceID, _ in pairs(InstanceSet) do
    InstanceIDs[#InstanceIDs + 1] = InstanceID
  end
  for _, InstanceID in ipairs(InstanceIDs) do
    local NPCData = self.RawFunctionalNPCTable and self.RawFunctionalNPCTable[InstanceID] or nil
    if nil == NPCData then
      NPCData = self.ExtraFunctionalNPCList and self.ExtraFunctionalNPCList[InstanceID] or nil
    end
    if nil == NPCData then
    else
      local Distance = self:GetDistanceToTransform(InTransform, NPCData)
      if nil ~= Distance then
        if self.DistanceLoadedInstanceIDs[InstanceID] == true then
          if Distance > self.FunctionalNPCUnloadDistanceSquared and not self:CheckDistanceGateExempt(NPCData) then
            self.DistanceLoadedInstanceIDs[InstanceID] = nil
            if InstanceState == SwitchState.Active then
              self:HandleInstanceStateChange(SwitchState.Deactive, self.SystemNameIndex, {InstanceID}, true)
            end
            self:HandleInstanceStateChange(SwitchState.Unload, self.SystemNameIndex, {InstanceID}, true)
          end
        elseif Distance < self.FunctionalNPCLoadDistanceSquared or self:CheckDistanceGateExempt(NPCData) then
          self.DistanceLoadedInstanceIDs[InstanceID] = true
          self:HandleInstanceStateChange(SwitchState.Load, self.SystemNameIndex, {InstanceID}, true)
          if InstanceState == SwitchState.Active then
            self:HandleInstanceStateChange(SwitchState.Active, self.SystemNameIndex, {InstanceID}, true)
          end
        end
      end
    end
  end
end

function s_Common_FunctionalNPC:IsExist(NPCInstanceID)
  return self.InstanceStateByID and (1 == self.InstanceStateByID[NPCInstanceID] or 2 == self.InstanceStateByID[NPCInstanceID])
end

function s_Common_FunctionalNPC:CheckDistanceGateExempt(NPCData)
  if nil == NPCData then
    return false
  end
  if not self.bFunctionalNPCGateEnabled then
    return true
  end
  if nil ~= self.NecessaryNPCTable[NPCData.ID] then
    return true
  end
  local NPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  if NPCData.Type == NPCType.AssistantArea or NPCData.Type == NPCType.SavePoint then
    return true
  end
  if NPCData.Type == NPCType.CompanionNPC then
    return true
  end
  if NPCData.Type == NPCType.CaseInspectNPC then
    return true
  end
  if self.ToggleExtraFunctionalNPCSet[NPCData.ID] == true then
    return true
  end
  return false
end

function s_Common_FunctionalNPC:CheckQuantityGateExempt(NPCData)
  if not self.bFunctionalNPCGateEnabled then
    return true
  end
  if nil == NPCData then
    return true
  end
  if nil ~= self.NecessaryNPCTable[NPCData.ID] then
    return true
  end
  local NPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  if NPCData.Type == NPCType.CompanionNPC then
    return true
  end
  if self.ToggleExtraFunctionalNPCSet[NPCData.ID] == true then
    return true
  end
  if NPCData.Type == NPCType.CaseInspectNPC then
    return true
  end
  local Instance = self:GetFunctionalNPCInstance(NPCData.ID)
  if nil == Instance or nil == Instance.InteractingObjectLoadHandle or nil == Instance.InteractingObjectLoadHandle.LoadedObject_Actor then
    return nil
  end
  local ActorClass = Instance.InteractingObjectLoadHandle.LoadedObject_Actor
  if not ActorClass:GetDefaultObject():IsA(UE.AInteractingPlotActor.StaticClass()) then
    return true
  end
  return false
end

function s_Common_FunctionalNPC:EvaluateActiveQuantityGate(NPCData)
  local InstanceID = NPCData.ID
  if self.InstanceStateByID[InstanceID] ~= UE.ESPLEInstancesState.Active then
    self:ClearPendingActiveQuantityGate(NPCData)
    return false
  end
  local bExempt = self:CheckQuantityGateExempt(NPCData)
  if nil == bExempt then
    self.PendingActiveGateNPCSet[InstanceID] = nil
    self.PendingGateExemptCheckNPCSet[InstanceID] = NPCData
    return false
  end
  self.PendingGateExemptCheckNPCSet[InstanceID] = nil
  if bExempt or self.ActiveActorNPCSet[InstanceID] == true then
    self:GrantActiveQuantityGate(NPCData)
    return true
  end
  local MaxCount = self.ScaleLevelConfig and self.ScaleLevelConfig.MaxActiveActorNPCCount
  if nil == MaxCount or MaxCount > self.ActiveActorNPCCount then
    self.ActiveActorNPCSet[InstanceID] = true
    self.ActiveActorNPCCount = self.ActiveActorNPCCount + 1
    self:GrantActiveQuantityGate(NPCData)
    return true
  else
    self.PendingActiveGateNPCSet[InstanceID] = NPCData
    self:ReleaseCreateLoadingForQuantityDefer(InstanceID)
    return false
  end
end

function s_Common_FunctionalNPC:ReleaseCreateLoadingForQuantityDefer(InstanceID)
  local LoadingData = self.TaskNPCLoadingDataByID[InstanceID]
  if not (nil ~= LoadingData and LoadingData.bCreateLoadingReady) or LoadingData.bFirstCreated then
    return
  end
  _SP.Logger.Log(string.format("s_Common_FunctionalNPC:ReleaseCreateLoadingForQuantityDefer, Release, InstanceID=%s, Reason=QuantityGateDeferred", tostring(InstanceID)))
  self:FinishTaskLoading(InstanceID, false)
end

function s_Common_FunctionalNPC:NotifyActorTypeResolved(InstanceID)
  local NPCData = self.PendingGateExemptCheckNPCSet[InstanceID]
  if nil == NPCData then
    return
  end
  self.PendingGateExemptCheckNPCSet[InstanceID] = nil
  if self:EvaluateActiveQuantityGate(NPCData) then
    if self:CancelPendingUnloadNPC(InstanceID, true) then
      self:ExecuteInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData)
    end
    self:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData)
  end
end

function s_Common_FunctionalNPC:GrantActiveQuantityGate(NPCData)
  local InstanceID = NPCData.ID
  self.PendingActiveGateNPCSet[InstanceID] = nil
  self.PendingGateExemptCheckNPCSet[InstanceID] = nil
  self.PendingReloadActiveGateNPCSet[InstanceID] = nil
  self.ActiveGateApprovedSet[InstanceID] = true
  local Instance = self:GetFunctionalNPCInstance(InstanceID)
  if nil ~= Instance then
    Instance:NotifyQuantityGateApproved()
  end
end

function s_Common_FunctionalNPC:ClearPendingActiveQuantityGate(NPCData)
  local InstanceID = NPCData.ID
  local Instance = self:GetFunctionalNPCInstance(InstanceID)
  if nil ~= Instance then
    Instance.bCanActive = false
  end
  self.PendingActiveGateNPCSet[InstanceID] = nil
  self.PendingGateExemptCheckNPCSet[InstanceID] = nil
  self.PendingReloadActiveGateNPCSet[InstanceID] = nil
  self.ActiveGateApprovedSet[InstanceID] = nil
end

function s_Common_FunctionalNPC:ReleaseActiveQuantityGate(NPCData)
  local InstanceID = NPCData.ID
  local bWasPendingQuota = self.PendingActiveGateNPCSet[InstanceID] ~= nil
  local bWasPendingActorType = nil ~= self.PendingGateExemptCheckNPCSet[InstanceID]
  self:ClearPendingActiveQuantityGate(NPCData)
  if bWasPendingQuota or bWasPendingActorType then
  end
  if self.ActiveActorNPCSet[InstanceID] == true then
    self.ActiveActorNPCSet[InstanceID] = nil
    self.ActiveActorNPCCount = self.ActiveActorNPCCount - 1
    if not self.bReevaluatingAllFunctionalNPCStates then
      self:PromotePendingActiveGate()
    else
    end
  end
end

function s_Common_FunctionalNPC:PromotePendingActiveGate()
  local MaxCount = self.ScaleLevelConfig and self.ScaleLevelConfig.MaxActiveActorNPCCount
  while nil == MaxCount or MaxCount > self.ActiveActorNPCCount do
    local BestID, BestNPCData = self:PickNextPendingActiveGateCandidate()
    if nil == BestID then
      break
    end
    local bNeedsReload = self.PendingReloadActiveGateNPCSet[BestID] == true
    self.PendingActiveGateNPCSet[BestID] = nil
    if bNeedsReload then
      local SwitchState = UE.ESPLEInstancesState
      if nil ~= self.PendingUnloadNPCMap[BestID] or nil == self:GetFunctionalNPCInstance(BestID) then
        self:HandleSingleInstanceStateChange(SwitchState.Load, BestNPCData, true)
      end
    elseif nil == self:GetFunctionalNPCInstance(BestID) then
      self:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Load, BestNPCData, true)
    end
    self.ActiveActorNPCSet[BestID] = true
    self.ActiveActorNPCCount = self.ActiveActorNPCCount + 1
    self:GrantActiveQuantityGate(BestNPCData)
    self:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Active, BestNPCData, true)
  end
end

function s_Common_FunctionalNPC:PickNextPendingActiveGateCandidate()
  local BestID, BestNPCData, BestIsDynamic, BestDistance = nil, nil, false
  for InstanceID, NPCData in pairs(self.PendingActiveGateNPCSet) do
    if self.InstanceStateByID[InstanceID] ~= UE.ESPLEInstancesState.Active then
      self.PendingActiveGateNPCSet[InstanceID] = nil
      self.PendingGateExemptCheckNPCSet[InstanceID] = nil
      self.PendingReloadActiveGateNPCSet[InstanceID] = nil
    else
      local Distance = self:GetDistanceToCurrentCharacter(NPCData) or math.huge
      local bDistanceEligible = not self.FunctionalNPCDistanceCullingEnabled or self.DistanceLoadedInstanceIDs[InstanceID] == true or self:CheckDistanceGateExempt(NPCData) or Distance < self.FunctionalNPCLoadDistanceSquared
      if bDistanceEligible then
        local bQuantityExempt = self:CheckQuantityGateExempt(NPCData)
        if nil == bQuantityExempt then
          self.PendingActiveGateNPCSet[InstanceID] = nil
          self.PendingGateExemptCheckNPCSet[InstanceID] = NPCData
          local bNeedsLoad = nil ~= self.PendingUnloadNPCMap[InstanceID] or nil == self:GetFunctionalNPCInstance(InstanceID)
          if bNeedsLoad then
            self:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, true)
          end
        elseif false == bQuantityExempt then
          local bIsDynamic = true == NPCData.Dynamic or nil ~= NPCData.ImportantNPC and NPCData.ImportantNPC > 0
          local bBetter
          if nil == BestNPCData then
            bBetter = true
          elseif bIsDynamic ~= BestIsDynamic then
            bBetter = bIsDynamic
          elseif nil ~= BestDistance and Distance ~= BestDistance then
            bBetter = BestDistance > Distance
          elseif nil ~= BestID then
            bBetter = InstanceID < BestID
          end
          if bBetter then
            BestID, BestNPCData, BestIsDynamic, BestDistance = InstanceID, NPCData, bIsDynamic, Distance
          end
        end
      else
      end
    end
  end
  return BestID, BestNPCData
end

function s_Common_FunctionalNPC:ExecuteInstanceStateChange(InstanceState, NPCData)
  local Instance = self:GetFunctionalNPCInstance(NPCData.ID)
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Active then
    local bPendingUnload = self.PendingUnloadNPCMap[NPCData.ID] ~= nil
    local bNeedLoad = bPendingUnload or nil == Instance and self.LoadedNPCStateList[NPCData.ID] ~= true
    if bNeedLoad then
      self:ExecuteInstanceStateChange(SwitchState.Load, NPCData)
    elseif nil == Instance then
    end
  end
  self.FunctionalNPCInstanceStateChange:Broadcast(InstanceState, {
    NPCData.ID
  })
  if InstanceState == SwitchState.Active then
    if not self:EvaluateActiveQuantityGate(NPCData) then
      return
    end
  elseif InstanceState == SwitchState.Deactive then
    self:ClearPendingActiveQuantityGate(NPCData)
  elseif InstanceState == SwitchState.Unload then
    self:ReleaseActiveQuantityGate(NPCData)
  elseif InstanceState == SwitchState.Load then
    self:CancelPendingUnloadNPC(NPCData.ID, true)
    self.LoadedNPCStateList[NPCData.ID] = true
  end
  if InstanceState == UE.ESPLEInstancesState.Unload then
    if nil ~= self.HoldOnEndDistanceNPCList[NPCData.ID] then
      self.HoldOnEndDistanceNPCList[NPCData.ID] = nil
      self:RefreshHoldOnEndTransformUpdateRegister()
    end
    self:EnqueuePendingUnloadNPC(NPCData)
  else
    self:CustomInstanceStateChange(InstanceState, NPCData)
  end
end

function s_Common_FunctionalNPC:UpdateInstanceStateCache(InstanceID, InstanceState)
  if nil == InstanceID then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:UpdateInstanceStateCache, InstanceID is nil, InstanceID=%s, InstanceState=%s", tostring(InstanceID), tostring(InstanceState)))
    return
  end
  local OldState = self.InstanceStateByID[InstanceID]
  if nil ~= OldState and nil ~= self.InstanceIDsByState[OldState] then
    self.InstanceIDsByState[OldState][InstanceID] = nil
  end
  self.InstanceStateByID[InstanceID] = InstanceState
  if nil == self.InstanceIDsByState[InstanceState] then
    self.InstanceIDsByState[InstanceState] = {}
  end
  self.InstanceIDsByState[InstanceState][InstanceID] = true
end

function s_Common_FunctionalNPC:ClearInstanceStateCache(InstanceID)
  local InstanceState = self.InstanceStateByID[InstanceID]
  if nil ~= InstanceState and nil ~= self.InstanceIDsByState[InstanceState] then
    self.InstanceIDsByState[InstanceState][InstanceID] = nil
  end
  self.InstanceStateByID[InstanceID] = nil
  self.DistanceLoadedInstanceIDs[InstanceID] = nil
  self.DistanceAppliedStateByID[InstanceID] = nil
end

function s_Common_FunctionalNPC:ClearDistanceCullingState()
  self.InstanceStateByID = {}
  self.InstanceIDsByState = {}
  self.DistanceLoadedInstanceIDs = {}
  self.DistanceAppliedStateByID = {}
  self.bSpawnGatePending = true
  self.SpawnGatePosition = nil
  self.SpawnGateTimer = 0
end

function s_Common_FunctionalNPC:EnqueuePendingUnloadNPC(NPCData)
  if nil == NPCData or nil == NPCData.ID then
    _SP.Logger.LogWarn(string.format("s_Common_FunctionalNPC:EnqueuePendingUnloadNPC, NPCData == nil or NPCData.ID is nil, NPCData=%s", tostring(NPCData)))
    self:LogPendingUnload("ENQUEUE_SKIP_INVALID frame=%s", tostring(self:GetCurrentFrameNumber()))
    return
  end
  local InstanceID = NPCData.ID
  if nil ~= self.PendingUnloadNPCMap[InstanceID] then
    self:LogPendingUnload("ENQUEUE_SKIP_DUP frame=%s id=%s token=%s", tostring(self:GetCurrentFrameNumber()), tostring(InstanceID), tostring(self.PendingUnloadNPCMap[InstanceID]))
    return
  end
  self.PendingUnloadNPCQueueTail = self.PendingUnloadNPCQueueTail + 1
  local QueueIndex = self.PendingUnloadNPCQueueTail
  self.PendingUnloadNPCQueue[QueueIndex] = {
    ID = InstanceID,
    NPCData = NPCData,
    EnqueueFrame = self:GetCurrentFrameNumber()
  }
  self.PendingUnloadNPCMap[InstanceID] = QueueIndex
  self:LogPendingUnload("ENQUEUE frame=%s id=%s type=%s queueIndex=%s head=%s tail=%s", tostring(self:GetCurrentFrameNumber()), tostring(InstanceID), tostring(NPCData.Type), tostring(QueueIndex), tostring(self.PendingUnloadNPCQueueHead), tostring(self.PendingUnloadNPCQueueTail))
  if nil == self.PendingUnloadTickHandle then
    self.PendingUnloadTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPendingUnloadTick)
    self:LogPendingUnload("TICK_REGISTER frame=%s handle=%s", tostring(self:GetCurrentFrameNumber()), tostring(self.PendingUnloadTickHandle))
  end
end

function s_Common_FunctionalNPC:CancelPendingUnloadNPC(InstanceID, bRetireInstance)
  if self.PendingUnloadNPCMap == nil or nil == InstanceID then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:CancelPendingUnloadNPC, self.PendingUnloadNPCMap == nil or InstanceID is nil, InstanceID=%s", tostring(InstanceID)))
    return false
  end
  local PendingToken = self.PendingUnloadNPCMap[InstanceID]
  local PendingInfo
  if nil ~= PendingToken then
    self:LogPendingUnload("CANCEL frame=%s id=%s token=%s", tostring(self:GetCurrentFrameNumber()), tostring(InstanceID), tostring(PendingToken))
    PendingInfo = self.PendingUnloadNPCQueue[PendingToken]
  end
  self.PendingUnloadNPCMap[InstanceID] = nil
  if nil == PendingToken then
    return false
  end
  if bRetireInstance then
    local Instance = self:GetFunctionalNPCInstance(InstanceID)
    if nil ~= Instance then
      local NPCData = PendingInfo and PendingInfo.NPCData or self.RawFunctionalNPCTable[InstanceID] or self.ExtraFunctionalNPCList[InstanceID]
      self:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, NPCData)
    end
  end
  return true
end

function s_Common_FunctionalNPC:OnPendingUnloadTick(DeltaTime)
  local ProcessCount = 0
  local MaxProcessCount = self:GetFunctionalNPCUnloadPerFrame()
  local CurrentFrame = self:GetCurrentFrameNumber()
  local StartHead = self.PendingUnloadNPCQueueHead
  local StartTail = self.PendingUnloadNPCQueueTail
  self:LogPendingUnload("TICK_BEGIN frame=%s head=%s tail=%s budget=%s", tostring(CurrentFrame), tostring(StartHead), tostring(StartTail), tostring(MaxProcessCount))
  while self.PendingUnloadNPCQueueHead <= self.PendingUnloadNPCQueueTail and ProcessCount < MaxProcessCount do
    local QueueIndex = self.PendingUnloadNPCQueueHead
    local PendingInfo = self.PendingUnloadNPCQueue[QueueIndex]
    if nil ~= PendingInfo and nil ~= PendingInfo.EnqueueFrame and PendingInfo.EnqueueFrame == CurrentFrame then
      self:LogPendingUnload("TICK_HOLD_SAME_FRAME frame=%s id=%s queueIndex=%s enqueueFrame=%s", tostring(CurrentFrame), tostring(PendingInfo.ID), tostring(QueueIndex), tostring(PendingInfo.EnqueueFrame))
      break
    end
    self.PendingUnloadNPCQueue[QueueIndex] = nil
    self.PendingUnloadNPCQueueHead = self.PendingUnloadNPCQueueHead + 1
    if nil ~= PendingInfo and self.PendingUnloadNPCMap[PendingInfo.ID] == QueueIndex then
      self.PendingUnloadNPCMap[PendingInfo.ID] = nil
      self:LogPendingUnload("PROCESS frame=%s id=%s type=%s queueIndex=%s enqueueFrame=%s processed=%s/%s", tostring(CurrentFrame), tostring(PendingInfo.ID), tostring(PendingInfo.NPCData and PendingInfo.NPCData.Type or nil), tostring(QueueIndex), tostring(PendingInfo.EnqueueFrame), tostring(ProcessCount + 1), tostring(MaxProcessCount))
      self:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, PendingInfo.NPCData)
      if self.InstanceStateByID[PendingInfo.ID] == UE.ESPLEInstancesState.Unload then
        self:ClearInstanceStateCache(PendingInfo.ID)
      end
      if self.TaskLoadingDestroyInstanceIDSet[PendingInfo.ID] then
        self.TaskLoadingDestroyInstanceIDSet[PendingInfo.ID] = nil
        self:FinishTaskLoading(PendingInfo.ID, true)
      end
      ProcessCount = ProcessCount + 1
    elseif nil ~= PendingInfo then
      self:LogPendingUnload("SKIP_CANCELED frame=%s id=%s queueIndex=%s currentToken=%s", tostring(CurrentFrame), tostring(PendingInfo.ID), tostring(QueueIndex), tostring(self.PendingUnloadNPCMap[PendingInfo.ID]))
    end
  end
  self:LogPendingUnload("TICK_END frame=%s processed=%s startHead=%s endHead=%s tail=%s", tostring(CurrentFrame), tostring(ProcessCount), tostring(StartHead), tostring(self.PendingUnloadNPCQueueHead), tostring(self.PendingUnloadNPCQueueTail))
  self:TryStopPendingUnloadTick()
end

function s_Common_FunctionalNPC:TryStopPendingUnloadTick()
  while self.PendingUnloadNPCQueueHead <= self.PendingUnloadNPCQueueTail do
    local PendingInfo = self.PendingUnloadNPCQueue[self.PendingUnloadNPCQueueHead]
    if nil ~= PendingInfo and self.PendingUnloadNPCMap[PendingInfo.ID] == self.PendingUnloadNPCQueueHead then
      return
    end
    self.PendingUnloadNPCQueue[self.PendingUnloadNPCQueueHead] = nil
    self.PendingUnloadNPCQueueHead = self.PendingUnloadNPCQueueHead + 1
  end
  self.PendingUnloadNPCQueue = {}
  self.PendingUnloadNPCMap = {}
  self.PendingUnloadNPCQueueHead = 1
  self.PendingUnloadNPCQueueTail = 0
  if nil ~= self.PendingUnloadTickHandle then
    self:LogPendingUnload("TICK_STOP frame=%s handle=%s", tostring(self:GetCurrentFrameNumber()), tostring(self.PendingUnloadTickHandle))
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PendingUnloadTickHandle)
    self.PendingUnloadTickHandle = nil
  end
end

function s_Common_FunctionalNPC:FlushPendingUnloadNPCQueue(Reason)
  if self.PendingUnloadNPCQueue == nil then
    return
  end
  self:LogPendingUnload("FLUSH_BEGIN reason=%s frame=%s head=%s tail=%s", tostring(Reason), tostring(self:GetCurrentFrameNumber()), tostring(self.PendingUnloadNPCQueueHead), tostring(self.PendingUnloadNPCQueueTail))
  local FlushCount = 0
  while self.PendingUnloadNPCQueueHead <= self.PendingUnloadNPCQueueTail do
    local QueueIndex = self.PendingUnloadNPCQueueHead
    local PendingInfo = self.PendingUnloadNPCQueue[QueueIndex]
    self.PendingUnloadNPCQueue[QueueIndex] = nil
    self.PendingUnloadNPCQueueHead = self.PendingUnloadNPCQueueHead + 1
    if nil ~= PendingInfo and self.PendingUnloadNPCMap[PendingInfo.ID] == QueueIndex then
      self.PendingUnloadNPCMap[PendingInfo.ID] = nil
      FlushCount = FlushCount + 1
      self:LogPendingUnload("FLUSH_PROCESS reason=%s frame=%s id=%s type=%s queueIndex=%s enqueueFrame=%s", tostring(Reason), tostring(self:GetCurrentFrameNumber()), tostring(PendingInfo.ID), tostring(PendingInfo.NPCData and PendingInfo.NPCData.Type or nil), tostring(QueueIndex), tostring(PendingInfo.EnqueueFrame))
      self:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, PendingInfo.NPCData)
      if self.InstanceStateByID[PendingInfo.ID] == UE.ESPLEInstancesState.Unload then
        self:ClearInstanceStateCache(PendingInfo.ID)
      end
      if self.TaskLoadingDestroyInstanceIDSet[PendingInfo.ID] then
        self.TaskLoadingDestroyInstanceIDSet[PendingInfo.ID] = nil
        self:FinishTaskLoading(PendingInfo.ID, true)
      end
    elseif nil ~= PendingInfo then
      self:LogPendingUnload("FLUSH_SKIP_CANCELED reason=%s frame=%s id=%s queueIndex=%s currentToken=%s", tostring(Reason), tostring(self:GetCurrentFrameNumber()), tostring(PendingInfo.ID), tostring(QueueIndex), tostring(self.PendingUnloadNPCMap[PendingInfo.ID]))
    end
  end
  self.PendingUnloadNPCQueue = {}
  self.PendingUnloadNPCMap = {}
  self.PendingUnloadNPCQueueHead = 1
  self.PendingUnloadNPCQueueTail = 0
  if nil ~= self.PendingUnloadTickHandle then
    self:LogPendingUnload("FLUSH_UNREGISTER_TICK reason=%s frame=%s handle=%s", tostring(Reason), tostring(self:GetCurrentFrameNumber()), tostring(self.PendingUnloadTickHandle))
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PendingUnloadTickHandle)
    self.PendingUnloadTickHandle = nil
  end
  self:LogPendingUnload("FLUSH_END reason=%s frame=%s flushed=%s", tostring(Reason), tostring(self:GetCurrentFrameNumber()), tostring(FlushCount))
end

function s_Common_FunctionalNPC:CustomInstanceStateChange(InstanceState, NPCData, Callback, ExtraInfo)
  if self.FunctionalNPCNotifiedList[NPCData.Type] ~= nil then
    if InstanceState == UE.ESPLEInstancesState.Load or InstanceState == UE.ESPLEInstancesState.Active then
      self.ConditionSystem:CheckConditionSatisfy(NPCData, self.FunctionalNPCNotifiedList[NPCData.Type], InstanceState, NPCData, Callback, ExtraInfo)
    else
      self.ConditionSystem:UnloadConditionCache(NPCData)
      if InstanceState == UE.ESPLEInstancesState.Unload then
        self.LoadedNPCStateList[NPCData.ID] = nil
      end
      self.FunctionalNPCNotifiedList[NPCData.Type]:Broadcast(InstanceState, NPCData, Callback, ExtraInfo)
    end
  else
  end
end

function s_Common_FunctionalNPC:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  for _, id in pairs(InstanceIDs) do
    self.CachedExtraFunctionalNPCStateList[id] = InstanceState
    local ExtraNPCData = self.ExtraFunctionalNPCList[id]
    if nil ~= ExtraNPCData then
      self:UpdateInstanceStateCache(id, InstanceState)
      self:HandleInstanceStateChange(InstanceState, self.SystemNameIndex, {id}, false)
      if InstanceState == UE.ESPLEInstancesState.Unload and self.PendingRemoveExtraNPCList[id] == true then
        self.PendingRemoveExtraNPCList[id] = nil
        self.HoldOnEndDistanceNPCList[id] = nil
        self.ExtraFunctionalNPCList[id] = nil
        self.TaskNPCLoadingDataByID[id] = nil
        self.LoadedNPCStateList[id] = nil
        self.CachedExtraFunctionalNPCStateList[id] = nil
        self:ClearInstanceStateCache(id)
        local InstanceConflictModule = self.ParentSubModule.MainModule:GetSubModule("InstanceConflict")
        if nil ~= InstanceConflictModule then
          InstanceConflictModule:NotifyHoldOnEndNPCRemoved(id)
        end
      end
    else
      self.PendingRemoveExtraNPCList[id] = nil
      self.HoldOnEndDistanceNPCList[id] = nil
      if InstanceState == UE.ESPLEInstancesState.Unload then
        self.LoadedNPCStateList[id] = nil
        self.CachedExtraFunctionalNPCStateList[id] = nil
        self:ClearInstanceStateCache(id)
      end
    end
  end
  self:RefreshHoldOnEndTransformUpdateRegister()
end

function s_Common_FunctionalNPC:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    return
  end
  if nil ~= self.FunctionNPCTypeMapping[SystemType] then
    local NPCData = {}
    local TaskType = Data.TaskType
    local TaskID = Data.TaskID
    local Index = Data.Index
    local TemplateID = Data.TemplateID
    local Position = Data.Position
    local StartState = Data.StartState
    local Rotation = Data.Rotation
    local ObjectParam = Data.ObjectParam
    local Type = self.FunctionNPCTypeMapping[SystemType]
    if nil == TaskType or nil == TaskID or nil == Index or nil == TemplateID or nil == Position or nil == StartState or nil == Rotation then
      return
    end
    local InstanceId = self.TaskModule:MakeInstanceIDByPersistData(Data)
    local ExtraNPCData = self.ExtraFunctionalNPCList[InstanceId]
    NPCData.TemplateID = TemplateID
    NPCData.ID = InstanceId
    NPCData.StartState = StartState
    NPCData.Position = Position
    NPCData.Rotation = Rotation
    NPCData.Type = Type
    NPCData.NPCInfoID = tonumber(ObjectParam)
    NPCData.TaskID = TaskID
    NPCData.Dynamic = true
    local LoadingData = self.TaskNPCLoadingDataByID[InstanceId]
    if nil == LoadingData then
      LoadingData = {bFirstCreated = false}
      self.TaskNPCLoadingDataByID[InstanceId] = LoadingData
    end
    LoadingData.CreateLoading = tonumber(Data.CreateLoading)
    LoadingData.DestroyLoading = tonumber(Data.DestroyLoading)
    if self:GetGender() == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and nil ~= Data.ObjectParam2 and string.len(Data.ObjectParam2) > 0 then
      local SecondaryTemplateID = tonumber(Data.ObjectParam2)
      NPCData.TemplateID = SecondaryTemplateID or -1
      if nil == SecondaryTemplateID then
        _SP.Logger.LogError("s_Common_FunctionalNPC:OnTaskPersistentCreate, Invalid SecondaryTemplateID, string:%s", tostring(Data.ObjectParam2))
      end
    end
    self.ExtraFunctionalNPCList[InstanceId] = NPCData
    self.PendingRemoveExtraNPCList[InstanceId] = nil
    self.HoldOnEndDistanceNPCList[InstanceId] = nil
    self:RefreshHoldOnEndTransformUpdateRegister()
    self:RequestTaskCreateLoading(InstanceId)
    if nil == ExtraNPCData then
      local CachedState = self.CachedExtraFunctionalNPCStateList[InstanceId]
      if nil ~= CachedState then
        local SwitchState = UE.ESPLEInstancesState
        if CachedState == SwitchState.Active then
          self:UpdateInstanceStateCache(InstanceId, SwitchState.Load)
          self:HandleInstanceStateChange(SwitchState.Load, self.SystemNameIndex, {InstanceId}, false)
        end
        self:UpdateInstanceStateCache(InstanceId, CachedState)
        self:HandleInstanceStateChange(CachedState, self.SystemNameIndex, {InstanceId}, false)
      end
    else
      self:SetNPCState(InstanceId, StartState)
      self:ExecuteCommonLogicEventKey(InstanceId)
    end
  end
end

function s_Common_FunctionalNPC:OnTaskPersistentDestroy(Data, DestroyTaskReason)
  local SystemType = Data.SystemType
  if nil == SystemType then
    return
  end
  if nil ~= self.FunctionNPCTypeMapping[SystemType] then
    local InstanceId = self.TaskModule:MakeInstanceIDByPersistData(Data)
    local ExtraNPCData = self.ExtraFunctionalNPCList[InstanceId]
    local HoldOnEnd = Data.HoldOnEnd
    local bHoldOnEnd = type(HoldOnEnd) == "table" and 1 == tonumber(HoldOnEnd[1])
    local HoldOnEndDistance = bHoldOnEnd and tonumber(HoldOnEnd[2]) or nil
    if nil ~= ExtraNPCData then
      if nil ~= self.LoadedNPCStateList[InstanceId] and bHoldOnEnd and DestroyTaskReason ~= TaskSystemConfig.DestroyTaskReason.UnLoadTask then
        self.PendingRemoveExtraNPCList[InstanceId] = true
        if nil ~= HoldOnEndDistance and HoldOnEndDistance > 0 then
          self.HoldOnEndDistanceNPCList[InstanceId] = {
            Distance = HoldOnEndDistance * HoldOnEndDistance
          }
          self:RefreshHoldOnEndTransformUpdateRegister()
        end
        return
      end
      local LoadingData = self.TaskNPCLoadingDataByID[InstanceId]
      if nil ~= LoadingData and nil ~= LoadingData.DestroyLoading and LoadingData.DestroyLoading > 0 then
        local Instance = self:GetFunctionalNPCInstance(InstanceId)
        if nil ~= Instance and true == Instance.bIsCreated then
          Instance:RequestTaskLoading(true)
          return
        end
      end
      self:DestroyTaskNPC(ExtraNPCData)
    end
  end
end

function s_Common_FunctionalNPC:OnTaskLoadingActivePrepare(Params, OutParams)
  OutParams.PlayFadeIn = true
  OutParams.ExecuteAll = true
  OutParams.EnterWorldState = UE.EWorldState.EWS_UISystem
end

function s_Common_FunctionalNPC:RequestTaskCreateLoading(InstanceID)
  local LoadingData = self.TaskNPCLoadingDataByID[InstanceID]
  if nil == LoadingData or nil == LoadingData.CreateLoading or LoadingData.CreateLoading <= 0 or LoadingData.bFirstCreated or LoadingData.bCreateLoadingRequested then
    local SkipReason = nil == LoadingData and "NoData" or (nil == LoadingData.CreateLoading or LoadingData.CreateLoading <= 0) and "NoConfig" or LoadingData.bFirstCreated and "FirstCreated" or "Requested"
    return
  end
  if not self.bFunctionalNPCActive then
    return
  end
  LoadingData.bCreateLoadingRequested = true
  self.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.FunctionalNPC, {InstanceID = InstanceID, bDestroy = false}, _SP.SystemFunctionController.Config.GameplayExclusivity.Weak)
  self.GameplaySystemDispatcher:Start()
end

function s_Common_FunctionalNPC:RequestTaskDestroyLoading(Instance)
  if nil == Instance or self.TaskLoadingPendingSet[Instance.ID] then
    return
  end
  local Request = {
    InstanceID = Instance.ID,
    bDestroy = true
  }
  self.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.FunctionalNPC, Request, _SP.SystemFunctionController.Config.GameplayExclusivity.Weak)
  self.GameplaySystemDispatcher:Start()
end

function s_Common_FunctionalNPC:ApplyTaskCreateLoading(InstanceID)
  local LoadingData = self.TaskNPCLoadingDataByID[InstanceID]
  if nil == LoadingData or LoadingData.bFirstCreated then
    self:ClearTaskLoadingState(InstanceID)
    return
  end
  if self.TaskLoadingPendingSet[InstanceID] then
    return
  end
  local Instance = self:GetFunctionalNPCInstance(InstanceID)
  if nil == Instance then
    self:ClearTaskLoadingState(InstanceID)
    return
  end
  if nil ~= self.PendingActiveGateNPCSet[InstanceID] then
    self:ClearTaskLoadingState(InstanceID)
    return
  end
  self.TaskLoadingPendingSet[InstanceID] = true
  LoadingData.bCreateLoadingReady = true
  Instance:TryCreateAfterTaskLoading()
end

function s_Common_FunctionalNPC:ApplyTaskDestroyLoading(Request)
  local InstanceID = Request.InstanceID
  if nil == InstanceID or self.TaskLoadingPendingSet[InstanceID] then
    return
  end
  local Instance = self:GetFunctionalNPCInstance(InstanceID)
  if nil == Instance then
    return
  end
  self.TaskLoadingPendingSet[InstanceID] = true
  Instance:OnTaskLoadingActiveStart()
end

function s_Common_FunctionalNPC:OnTaskLoadingActiveStart(Params)
  self.bTaskLoadingWindowOpening = false
  self.bTaskLoadingWindowOpen = true
  self.bTaskLoadingProcessingRequests = true
  for i = 1, #Params do
    local Request = Params[i]
    if nil ~= Request then
      if Request.bDestroy then
        self:ApplyTaskDestroyLoading(Request)
      else
        self:ApplyTaskCreateLoading(Request.InstanceID)
      end
    end
  end
  local Deferred = self.TaskLoadingDeferredRequests
  self.TaskLoadingDeferredRequests = {}
  for i = 1, #Deferred do
    local Request = Deferred[i]
    if Request.bDestroy then
      self:ApplyTaskDestroyLoading(Request)
    else
      self:ApplyTaskCreateLoading(Request.InstanceID)
    end
  end
  self.bTaskLoadingProcessingRequests = false
  local PendingCount = self:GetTaskLoadingPendingCount()
  if 0 == PendingCount then
    self:FinishTaskLoadingWindow("EmptyWindow")
  end
end

function s_Common_FunctionalNPC:OnTaskLoadingDeActiveStart(Params)
  self.TaskLoadingHandle:OnSystemDeActiveFinished()
end

function s_Common_FunctionalNPC:OnTaskLoadingDeActivePrepare(Params, OutDeActivePrepareParams)
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
end

function s_Common_FunctionalNPC:FinishTaskLoading(InstanceID, bDestroy)
  self:ClearTaskLoadingState(InstanceID)
  self.TaskLoadingPendingSet[InstanceID] = nil
  if self.bTaskLoadingProcessingRequests then
    return
  end
  if self:GetTaskLoadingPendingCount() > 0 then
    return
  end
  self:FinishTaskLoadingWindow(bDestroy and "DestroyDone" or "CreateDone")
end

function s_Common_FunctionalNPC:ClearTaskLoadingState(InstanceID)
  local LoadingData = self.TaskNPCLoadingDataByID[InstanceID]
  if nil ~= LoadingData then
    LoadingData.bCreateLoadingRequested = false
    LoadingData.bCreateLoadingReady = false
  end
end

function s_Common_FunctionalNPC:GetTaskLoadingPendingCount()
  local Count = 0
  for _ in pairs(self.TaskLoadingPendingSet) do
    Count = Count + 1
  end
  return Count
end

function s_Common_FunctionalNPC:FinishTaskLoadingWindow(Reason)
  if not self.bTaskLoadingWindowOpen then
    return
  end
  self.bTaskLoadingWindowOpen = false
  self.TaskLoadingPendingSet = {}
  self.TaskLoadingDeferredRequests = {}
  self.TaskLoadingDestroyInstanceIDSet = {}
  self.TaskLoadingHandle:OnSystemActiveFinished()
  self.TaskLoadingHandle:TryExit()
end

function s_Common_FunctionalNPC:DestroyTaskNPC(NPCData)
  local InstanceId = NPCData.ID
  self.HoldOnEndDistanceNPCList[InstanceId] = nil
  self:RefreshHoldOnEndTransformUpdateRegister()
  local SwitchState = UE.ESPLEInstancesState
  self:UpdateInstanceStateCache(InstanceId, SwitchState.Deactive)
  self:ExecuteInstanceStateChange(SwitchState.Deactive, NPCData)
  self:UpdateInstanceStateCache(InstanceId, SwitchState.Unload)
  self:ExecuteInstanceStateChange(SwitchState.Unload, NPCData)
  self.ExtraFunctionalNPCList[InstanceId] = nil
  self.TaskNPCLoadingDataByID[InstanceId] = nil
  self.LoadedNPCStateList[InstanceId] = nil
  self:ClearInstanceStateCache(InstanceId)
end

function s_Common_FunctionalNPC:OnFunctionalNPCUnlocked(NewInstanceIdSet)
  self.bSkipUnlockConditionCheck = true
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  MapModule:CallSetTagDelegate(self.SystemNameIndex, NewInstanceIdSet)
  self.bSkipUnlockConditionCheck = false
  self:PromotePendingActiveGate()
end

function s_Common_FunctionalNPC:OnRemoveMapTagNotify(InstanceIds)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule.SubSystems.Map
  for _, InstanceId in ipairs(InstanceIds) do
    local NPCData = self.RawFunctionalNPCTable[InstanceId]
    local NPCInfo = self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(InstanceId)
    if NPCData and NPCInfo and nil ~= NPCInfo and nil ~= NPCInfo.TagType then
      local WorldID = self.WorldRegionModule:GetWorldID(NPCData.MapID)
      MapSystem:RemoveTagData(WorldID, NPCInfo.TagType, NPCData.ID)
    end
  end
end

function s_Common_FunctionalNPC:RemoveNPCMapTag(ID, NPCInfo)
  if not NPCInfo or not NPCInfo.TagType then
    return
  end
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if not MapModule or not self.WorldRegionModule then
    return
  end
  local MapSystem = MapModule.SubSystems.Map
  local WorldID = self.WorldRegionModule:GetCurrentWorldID()
  MapSystem:RemoveTagData(WorldID, NPCInfo.TagType, ID)
end

function s_Common_FunctionalNPC:OnSetMapTagNotify(bSetAll, InstanceIds)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule.SubSystems.Map
  if not bSetAll then
    for _, InstanceId in ipairs(InstanceIds) do
      local NPCData = self.RawFunctionalNPCTable[InstanceId]
      if NPCData and NPCData.Position and self:IsConditionSatisfy(NPCData) then
        local NPCInfo = self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(InstanceId)
        if NPCInfo then
          local WorldID = self.WorldRegionModule:GetWorldID(NPCData.MapID)
          self:RegisterNPCInfoToMap(MapSystem, NPCData, WorldID, NPCInfo)
        end
      end
    end
    return
  end
  for InstanceID, NPCData in pairs(self.RawFunctionalNPCTable) do
    if NPCData.Position then
      local NPCInfo = self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(InstanceID)
      if nil ~= NPCInfo and self:IsConditionSatisfy(NPCData) then
        local WorldID = self.WorldRegionModule:GetWorldID(NPCData.MapID)
        self:RegisterNPCInfoToMap(MapSystem, NPCData, WorldID, NPCInfo)
      end
    else
    end
  end
end

function s_Common_FunctionalNPC:RegisterNewNPCInfoToMap(InstanceID)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if not MapModule then
    return
  end
  local MapSystem = MapModule.SubSystems.Map
  if not self.RawFunctionalNPCTable[InstanceID] then
    return
  end
  if self:IsConditionSatisfy(self.RawFunctionalNPCTable[InstanceID]) then
    local NPCInfo = self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(InstanceID)
    local NPCData = self.RawFunctionalNPCTable[InstanceID]
    if nil ~= NPCInfo and nil ~= NPCData then
      local WorldID = self.WorldRegionModule:GetWorldID(NPCData.MapID)
      self:RegisterNPCInfoToMap(MapSystem, self.RawFunctionalNPCTable[InstanceID], WorldID, NPCInfo)
    end
  end
end

function s_Common_FunctionalNPC:IsConditionSatisfy(NPCInstanceData)
  if self.bSkipUnlockConditionCheck then
    return true
  end
  if not NPCInstanceData then
    return false
  end
  if self.FunctionalNPCInstances[NPCInstanceData.ID] ~= nil and self.FunctionalNPCInstances[NPCInstanceData.ID]:GetShouldSetMapTag() == false then
    return false
  end
  return self.ConditionSystem:IsConditionSatisfy(NPCInstanceData.TemplateID, NPCInstanceData.Type)
end

function s_Common_FunctionalNPC:GetGender()
  local Gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if nil ~= PlayerInfo then
    Gender = PlayerInfo.gender
  end
  return Gender
end

function s_Common_FunctionalNPC:RegisterNPCInfoToMap(MapSystem, NPCData, WorldID, NPCInfo)
  MapSystem:SetTagDataByNPCInfo(WorldID, self.SystemNameIndex, NPCData.ID, NPCData.Position, NPCInfo, NPCData.MapID)
end

function s_Common_FunctionalNPC:ToggleExtraFunctionalNPC(NPCData, bAddOrRemove)
  local SwitchState = UE.ESPLEInstancesState
  local InstanceID = NPCData.ID
  if bAddOrRemove then
    self.ExtraFunctionalNPCList[InstanceID] = NPCData
    self.ToggleExtraFunctionalNPCSet[InstanceID] = true
    if self:GetFunctionalNPCInstance(InstanceID) == nil then
      self:UpdateInstanceStateCache(InstanceID, SwitchState.Load)
      self:ExecuteInstanceStateChange(SwitchState.Load, NPCData)
      self:UpdateInstanceStateCache(InstanceID, SwitchState.Active)
      self:ExecuteInstanceStateChange(SwitchState.Active, NPCData)
      self.LoadedNPCStateList[InstanceID] = true
    end
  else
    self.ToggleExtraFunctionalNPCSet[InstanceID] = nil
    self.ExtraFunctionalNPCList[InstanceID] = nil
    self:UpdateInstanceStateCache(InstanceID, SwitchState.Deactive)
    self:ExecuteInstanceStateChange(SwitchState.Deactive, NPCData)
    self:UpdateInstanceStateCache(InstanceID, SwitchState.Unload)
    self:ExecuteInstanceStateChange(SwitchState.Unload, NPCData)
    self.LoadedNPCStateList[InstanceID] = nil
    self.CachedExtraFunctionalNPCStateList[InstanceID] = nil
    self:ClearInstanceStateCache(InstanceID)
  end
end

function s_Common_FunctionalNPC:RegisterNavPositionDelegate(NPCType, luaObject, callback, ...)
  local Delegate = self.GetNavPositionDelegate[NPCType]
  if not Delegate then
    Delegate = _SP.DeclarationUtil.LuaDelegate()
    self.GetNavPositionDelegate[NPCType] = Delegate
  end
  Delegate:Bind(luaObject, callback, ...)
end

function s_Common_FunctionalNPC:UnregisterNavPositionDelegate(NPCType)
  local Delegate = self.GetNavPositionDelegate[NPCType]
  if Delegate then
    Delegate:UnBind()
  end
end

function s_Common_FunctionalNPC:RegisterFunctionalNPCStateChange(InstanceID, luaobject, callback, ...)
  if self.FunctionalNPCStateChangeDelegateList[InstanceID] == nil then
    self.FunctionalNPCStateChangeDelegateList[InstanceID] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.FunctionalNPCStateChangeDelegateList[InstanceID]:Register(luaobject, callback, ...)
end

function s_Common_FunctionalNPC:UnregisterFunctionalNPCStateChange(InstanceID, bindID)
  if self.FunctionalNPCStateChangeDelegateList[InstanceID] ~= nil then
    self.FunctionalNPCStateChangeDelegateList[InstanceID]:UnRegister(bindID)
  end
end

function s_Common_FunctionalNPC:AddOverrideFunctionalNPCIcon(InstanceID, IconType, bHide)
  if self.FuncNPCInfoSystem then
    self.FuncNPCInfoSystem:SetNPCIconOverride(InstanceID, IconType, bHide)
  end
end

function s_Common_FunctionalNPC:AddToInstanceBySceneWidgetCompID(InSceneWidgetCompID, FunctionalNPCInstance)
  self.FunctionalNPCIconIDToInstance[InSceneWidgetCompID] = FunctionalNPCInstance
end

function s_Common_FunctionalNPC:RemoveInstanceBySceneWidgetCompID(InSceneWidgetCompID)
  self.FunctionalNPCIconIDToInstance[InSceneWidgetCompID] = nil
end

function s_Common_FunctionalNPC:AddFunctionalNPCInstance(InstanceID, FunctionalNPCInstance)
  if self.FunctionalNPCInstances[InstanceID] ~= nil then
    _SP.Logger.LogWarn(string.format("s_Common_FunctionalNPC:AddFunctionalNPCInstance, duplicate npc instance, id=%d", InstanceID))
    return
  end
  self.FunctionalNPCInstances[InstanceID] = FunctionalNPCInstance
end

function s_Common_FunctionalNPC:RemoveFunctionalNPCInstance(InstanceID)
  self.FunctionalNPCInstances[InstanceID] = nil
end

function s_Common_FunctionalNPC:GetFunctionalNPCInstance(InstanceID)
  return self.FunctionalNPCInstances[InstanceID]
end

function s_Common_FunctionalNPC:GetFunctionalNpcInstanceByWidgetCompID(InWidgetID)
  return self.FunctionalNPCIconIDToInstance[InWidgetID]
end

function s_Common_FunctionalNPC:GetFunctionalNpcTemplateDataByWidgetCompID(InWidgetID)
  if self.FunctionalNPCIconIDToInstance[InWidgetID] ~= nil then
    return self.FunctionalNPCIconIDToInstance[InWidgetID].TemplateData
  else
    return nil
  end
end

function s_Common_FunctionalNPC:RemoveOverrideFunctionalNPCIcon(InstanceID)
  self.FuncNPCInfoSystem:RemoveNPCIconOverride(InstanceID)
end

function s_Common_FunctionalNPC:GetFunctionalNPCIconWorldLocation(InstanceID, OutVector)
  local NPCData = self.RawFunctionalNPCTable[InstanceID]
  NPCData = NPCData or self.ExtraFunctionalNPCList[InstanceID]
  local NPCInfoData = self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(InstanceID)
  if nil ~= NPCData then
    if nil ~= NPCInfoData and nil ~= NPCInfoData.IconOffset then
      OutVector.x = NPCData.Position.x + NPCInfoData.IconOffset.x
      OutVector.y = NPCData.Position.y + NPCInfoData.IconOffset.y
      OutVector.z = NPCData.Position.z + NPCInfoData.IconOffset.z
    else
      OutVector.x = NPCData.Position.x
      OutVector.y = NPCData.Position.y
      OutVector.z = NPCData.Position.z
    end
  else
    OutVector.x, OutVector.y, OutVector.z = 0, 0, 0
  end
end

function s_Common_FunctionalNPC:GetFunctionalNPCNavIconWorldLocation(InstanceID, OutVector)
  local NPCData = self.RawFunctionalNPCTable[InstanceID]
  NPCData = NPCData or self.ExtraFunctionalNPCList[InstanceID]
  if not NPCData then
    _SP.Logger.LogWarn("s_Common_FunctionalNPC:GetFunctionalNPCNavIconWorldLocation, NPCData is nil, InstanceID: %q", InstanceID)
    return
  end
  local Delegate = self.GetNavPositionDelegate[NPCData.Type]
  if Delegate then
    Delegate:Execute(InstanceID, NPCData, OutVector)
  else
    OutVector.x = NPCData.Position.x
    OutVector.y = NPCData.Position.y
    OutVector.z = NPCData.Position.z
  end
  local NPCInfoData = self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(InstanceID)
  if not NPCInfoData then
    return
  end
  if NPCInfoData.NavOffset then
    OutVector.x = OutVector.x + NPCInfoData.NavOffset.x
    OutVector.y = OutVector.y + NPCInfoData.NavOffset.y
    OutVector.z = OutVector.z + NPCInfoData.NavOffset.z
  end
end

function s_Common_FunctionalNPC:GetFunctionalNPCIconInfoByComponentID(SceneWidgetCompID)
  local Instance = self.FunctionalNPCIconIDToInstance[SceneWidgetCompID]
  if nil ~= Instance then
    return self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(Instance.InstanceData.ID)
  end
  return nil
end

function s_Common_FunctionalNPC:GetFunctionalNPCIconInfo(InstanceID)
  local NPCData = self.RawFunctionalNPCTable[InstanceID]
  NPCData = NPCData or self.ExtraFunctionalNPCList[InstanceID]
  local NPCInfoID = NPCData and NPCData.NPCInfoID or 0
  if 0 == NPCInfoID and NPCData then
    local TemplateID = NPCData.TemplateID or 0
    local GetNPCTemplateDataDelegate = self.GetNPCTemplateDataDelegates[NPCData.Type]
    if GetNPCTemplateDataDelegate then
      local OutTemplateData = {}
      GetNPCTemplateDataDelegate:ExecuteIfBind(InstanceID, TemplateID, OutTemplateData)
      if OutTemplateData.NPCInfoID then
        NPCInfoID = OutTemplateData.NPCInfoID
      end
    end
  end
  local NPCIconInfoData = NPCData and self.FunctionalNPCInfoTable[NPCInfoID]
  return NPCIconInfoData
end

function s_Common_FunctionalNPC:GetFunctionalNPCIconType(InstanceID)
  local OverrideData = self.FuncNPCInfoSystem:GetNPCIconOverride(InstanceID)
  if nil ~= OverrideData then
    return OverrideData.IconType
  end
  local NPCIconInfo = self.FuncNPCInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(InstanceID)
  if nil ~= NPCIconInfo then
    return NPCIconInfo.IconType
  end
  local ExtraNPCData = self.ExtraFunctionalNPCList[InstanceID]
  if nil ~= ExtraNPCData then
    return ExtraNPCData.IconType
  end
  return nil
end

function s_Common_FunctionalNPC:GetFunctionalNPCIconTypeByComponentID(IconComponentID)
  local Instance = self.FunctionalNPCIconIDToInstance[IconComponentID]
  if nil ~= Instance then
    return self:GetFunctionalNPCIconType(Instance.InstanceData.ID)
  end
  return nil
end

function s_Common_FunctionalNPC:RegisterFunctionalNPCIconChange(IconComponentID, luaobject, callback, ...)
  local Instance = self.FunctionalNPCIconIDToInstance[IconComponentID]
  if nil == Instance then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:RegisterFunctionalNPCIconChange, Instance is nil, IconComponentID=%s", tostring(IconComponentID)))
    return false
  end
  Instance.OnIconChange:Bind(luaobject, callback, ...)
  return true
end

function s_Common_FunctionalNPC:UnregisterFunctionalNPCIconChange(IconComponentID)
  local Instance = self.FunctionalNPCIconIDToInstance[IconComponentID]
  if nil == Instance then
    _SP.Logger.LogError(string.format("s_Common_FunctionalNPC:UnregisterFunctionalNPCIconChange, Instance is nil, IconComponentID=%s", tostring(IconComponentID)))
    return false
  end
  Instance.OnIconChange:UnBind()
  return true
end

function s_Common_FunctionalNPC:RegisterOnGetTemplateData(NPCType, luaobject, callback, ...)
  self.GetNPCTemplateDataDelegates[NPCType]:Bind(luaobject, callback, ...)
end

function s_Common_FunctionalNPC:UnregisterOnGetTemplateData(NPCType)
  self.GetNPCTemplateDataDelegates[NPCType]:UnBind()
end

function s_Common_FunctionalNPC:ExecuteCommonLogicEventKey(InstanceID)
  self.FunctionalNPCTaskCommonKeyNotify:Broadcast(InstanceID)
end

function s_Common_FunctionalNPC:SetNPCState(NPCInstanceID, TargetState)
  self.FunctionalNPCSetStateNotify:Broadcast(NPCInstanceID, TargetState)
end

function s_Common_FunctionalNPC:OnSetNavPoint(NavObjectType, PointID)
  self.ParentSubModule:SetNPCNavigation(PointID)
end

function s_Common_FunctionalNPC:OnSetNavPosition(InstanceID, NavPosition)
  self:GetFunctionalNPCNavIconWorldLocation(InstanceID, NavPosition)
end

function s_Common_FunctionalNPC:OnSetNavHead(InstanceID, bHide)
  if bHide then
    self.FuncNPCInfoSystem:SetNPCIconOverride(InstanceID, nil, true)
  else
    self.FuncNPCInfoSystem:RemoveNPCIconOverride(InstanceID)
  end
end

function s_Common_FunctionalNPC:RefreshCullingParameters()
  self.MaxVisibleDistanceIn = self.ScaleLevelConfig.MaxDistance
  self.MaxVisibleDistanceOut = self.ScaleLevelConfig.MaxDistance * self.ScaleLevelConfig.MaxDistanceHysteresisOut
  self.CullingCheckInterval = self.ScaleLevelConfig.CullingCheckInterval
  local LoadDistance = self.ScaleLevelConfig.LoadDistance
  local UnloadDistance = self.ScaleLevelConfig.UnloadDistance
  self.FunctionalNPCDistanceCullingEnabled = false
  self.FunctionalNPCLoadDistance = nil
  self.FunctionalNPCUnloadDistance = nil
  self.FunctionalNPCLoadDistanceSquared = nil
  self.FunctionalNPCUnloadDistanceSquared = nil
  if not self.bFunctionalNPCGateEnabled then
    self:RefreshDistanceCullingRegister()
    return
  end
  if nil == LoadDistance or nil == UnloadDistance then
    self:RefreshDistanceCullingRegister()
    return
  elseif type(LoadDistance) ~= "number" or type(UnloadDistance) ~= "number" or LoadDistance >= UnloadDistance then
  else
    self.FunctionalNPCDistanceCullingEnabled = true
    self.FunctionalNPCLoadDistance = LoadDistance
    self.FunctionalNPCUnloadDistance = UnloadDistance
    self.FunctionalNPCLoadDistanceSquared = LoadDistance * LoadDistance
    self.FunctionalNPCUnloadDistanceSquared = UnloadDistance * UnloadDistance
  end
  self:RefreshDistanceCullingRegister()
end

function s_Common_FunctionalNPC:RefreshDistanceCullingRegister()
  if self.FunctionalNPCDistanceCullingEnabled then
    if self.OnCharacterTransformUpdateHandle == nil and nil ~= self.WorldRegionModule then
      self.OnCharacterTransformUpdateHandle = self.WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
    else
    end
  elseif self.OnCharacterTransformUpdateHandle ~= nil then
    self:UnregisterDistanceCullingTransformUpdate("ConfigDisabled")
  end
end

function s_Common_FunctionalNPC:UnregisterDistanceCullingTransformUpdate(Reason)
  if self.OnCharacterTransformUpdateHandle ~= nil and nil ~= self.WorldRegionModule then
    self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
  end
  self.OnCharacterTransformUpdateHandle = nil
end

function s_Common_FunctionalNPC:RefreshHoldOnEndTransformUpdateRegister()
  local bHasHoldOnEndDistanceNPC = self.HoldOnEndDistanceNPCList ~= nil and nil ~= next(self.HoldOnEndDistanceNPCList)
  if bHasHoldOnEndDistanceNPC then
    if nil == self.OnHoldOnEndCharacterTransformUpdateHandle and nil ~= self.WorldRegionModule then
      self.OnHoldOnEndCharacterTransformUpdateHandle = self.WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnHoldOnEndCharacterTransformUpdate)
    else
    end
  elseif nil ~= self.OnHoldOnEndCharacterTransformUpdateHandle then
    if nil ~= self.WorldRegionModule then
      self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnHoldOnEndCharacterTransformUpdateHandle)
    end
    self.OnHoldOnEndCharacterTransformUpdateHandle = nil
  end
end

function s_Common_FunctionalNPC:IsIDValid(FunctionNPCID)
  local Result = false
  if self.RawFunctionalNPCTable and self.RawFunctionalNPCTable[FunctionNPCID] ~= nil then
    Result = true
  end
  return Result
end

function s_Common_FunctionalNPC:GetNPCRowConfigByID(NPCID)
  return self.RawFunctionalNPCTable and self.RawFunctionalNPCTable[NPCID] or nil
end

function s_Common_FunctionalNPC:GetNPCWorldID(NPCID)
  local NPCConfig = self:GetNPCRowConfigByID(NPCID)
  if not NPCConfig then
    return nil
  end
  return self.WorldRegionModule:GetWorldID(NPCConfig.MapID)
end

function s_Common_FunctionalNPC:GetFunctionNPCType(FunctionNPCID)
  local Result
  if self.RawFunctionalNPCTable and self.RawFunctionalNPCTable[FunctionNPCID] ~= nil then
    Result = self.RawFunctionalNPCTable[FunctionNPCID].Type
  end
  return Result
end

function s_Common_FunctionalNPC:GetInteractObjectInstanceIDByNPCInstanceID(NPCInstanceID)
  local Instance = self:GetFunctionalNPCInstance(NPCInstanceID)
  if nil ~= Instance and Instance.InteractingObjectHandle then
    return Instance.InteractingObjectHandle.InteractingObjectInstanceID
  end
  return nil
end

function s_Common_FunctionalNPC:GetPlotInteractingEntityIDByTemplateID(templateID)
  if nil == templateID then
    return nil
  end
  local normalConversationNPCSystem = self:GetSubModuleOtherSystem("NormalConversationNPC")
  local templateData = normalConversationNPCSystem:GetNPCTemplateDataByID(templateID)
  if templateData then
    return templateData.InteractingEntityID
  end
  return nil
end

function s_Common_FunctionalNPC:GetPlotInteractingEntityIDByInstanceID(instanceID)
  local npcData = self.RawFunctionalNPCTable and self.RawFunctionalNPCTable[instanceID]
  if nil == npcData then
    npcData = self.ExtraFunctionalNPCList and self.ExtraFunctionalNPCList[instanceID]
  end
  if nil == npcData then
    return nil, nil
  end
  local FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  if npcData.Type == FunctionalNPCType.NormalConversationNPC then
    local normalConversationNPCSystem = self:GetSubModuleOtherSystem("NormalConversationNPC")
    local templateData = normalConversationNPCSystem:GetNPCTemplateDataByID(npcData.TemplateID)
    if templateData then
      return templateData.InteractingEntityID, npcData.Type
    end
  elseif npcData.Type == FunctionalNPCType.CompanionNPC then
    local CompanionNPCSystem = self:GetSubModuleOtherSystem("CompanionNPCSystem")
    local templateData = CompanionNPCSystem:GetNPCTemplateDataByID(npcData.TemplateID)
    if templateData then
      return templateData.InteractingEntityID, npcData.Type
    end
  elseif npcData.Type == FunctionalNPCType.AssistantArea then
    return nil, npcData.Type
  end
  return nil, nil
end

return s_Common_FunctionalNPC
