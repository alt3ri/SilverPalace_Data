local s_CSM_WR_LevelStreamingManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LAZY_LOG_TAG = "[SP_LI_LAZY] s_CSM_WR_LevelStreamingManager"
local EXTERNAL_LI_LOG_TAG = "[SP_LI_EXTERNAL] s_CSM_WR_LevelStreamingManager"
local TaskSystemConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")

function s_CSM_WR_LevelStreamingManager:OnConstruct()
  self.OnLevelLoadedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  self.LoadInstances = {}
  self.PendingSubLevelLoadHandleQueue = {}
  self.bHasActivated = false
  self.bGameplaySystemControlDuration = false
  self.bGameplaySystemActiveStart = false
  self.bActiveSystemController = false
  self.bInTransmit = false
  self.TransmitPosition = nil
  self.FullClosedSubLevel = {}
  self.bPlayerInClosedLI = false
  self.bInRequestStreamingSource = false
  self.PendingSubLevelHandlesForTaskPersistent = {}
  self.CoreTickHandle = nil
  self.bUseLoadLevelTiming = false
  self.OnSubLevelLoadedHandle = nil
  self.WorldLoadedHandleMapping = {}
  self.SubLevelDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldRegionSubLevels)
  self.DeferredSubLevels = {}
  self.StreamingSourceLazyLIWaitingHandles = {}
  self.ExternalLoadingSubLevelIDs = {}
  self.ExternalLoadedSubLevelIDs = {}
  self.ExternalSubLevelIDByLevelPath = {}
  self.ExternalLILoadCompletedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlayerClosedLITransmitFinishHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTransmitFinish, self, self.RefreshPlayerClosedLIState)
  self.PlayerClosedLICharacterChangedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterChanged, self, self.RefreshPlayerClosedLIState)
  local TaskModule = self.ParentSubModule:GetOtherSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
end

function s_CSM_WR_LevelStreamingManager:OnInitializeNetworkData(WaitingList)
  local MapData = self.ParentSubModule:GetCurrentMapData()
  local SubLevelIDs = MapData and MapData.SubLevelIDs
  if nil ~= SubLevelIDs then
    for _, SubLevelID in ipairs(SubLevelIDs) do
      self:RegisterClosedLIScope(SubLevelID)
      local LoadHandle, bIsLoaded = self:LoadSubLevelDynamicByID(SubLevelID)
      if LoadHandle then
        self.WorldLoadedHandleMapping[LoadHandle] = true == bIsLoaded
      end
    end
    if nil ~= next(self.WorldLoadedHandleMapping) then
      self.InitializeWaitingListHandle = WaitingList:RegisterWaitingList("WaitForLevelStreamingManager")
      self.OnSubLevelLoadedHandle = self:RegisterSubLevelLoadedDelegate(self, self.OnWorldSubLevelLoaded)
      self:TrySettleInitializeWaiting()
    end
  end
end

function s_CSM_WR_LevelStreamingManager:OnInitialize(WaitingList)
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if not GameplaySystemDispatcher then
    return
  end
  self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.SubLevelsStreaming)
  self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
  self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
  self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
  self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if TransmitModule then
    self.OnTransmitStateChangeHandle = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitStateChanged)
  end
  if next(self.PendingSubLevelHandlesForTaskPersistent) ~= nil then
    self.WaitingListHandleWithActive = WaitingList:RegisterWaitingList("WaitForLevelStreamingManager_TaskPersistent")
  end
end

function s_CSM_WR_LevelStreamingManager:OnUnInitialize()
  self.bPlayerInClosedLI = false
  if self.PlayerClosedLITransmitFinishHandle ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PlayerClosedLITransmitFinishHandle)
    self.PlayerClosedLITransmitFinishHandle = nil
  end
  if nil ~= self.PlayerClosedLICharacterChangedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PlayerClosedLICharacterChangedHandle)
    self.PlayerClosedLICharacterChangedHandle = nil
  end
  self:ClearExternalLIStateForUnInitialize()
  if nil ~= self.OnSubLevelLoadedHandle then
    self:UnregisterSubLevelLoadedDelegate(self.OnSubLevelLoadedHandle)
    self.OnSubLevelLoadedHandle = nil
  end
  self.WorldLoadedHandleMapping = nil
  self.WorldRegionSystemUE:ClearAllSubLevelData()
  self.LoadInstances = nil
  if self.FullClosedSubLevel then
    for SubLevelID, _ in pairs(self.FullClosedSubLevel) do
      self.WorldRegionSystemUE:UnregisterClosedLIScope(SubLevelID)
    end
    self.FullClosedSubLevel = nil
  end
  self.WorldRegionSystemUE:ClearInsideLIInfo()
  if self.OnTransmitStateChangeHandle then
    local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
    if TransmitModule then
      TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.OnTransmitStateChangeHandle)
    end
    self.OnTransmitStateChangeHandle = nil
  end
  self.bWaitingDeferredLILoad = false
  self.DeferredLILoadSubLevelID = nil
  self.DeferredLILoadWaitingList = nil
  self.DeferredLILoadDelegateHandle = nil
  self.StreamingSourceLazyLIWaitingHandles = nil
  self.bInTransmit = false
  self.TransmitPosition = nil
  self.bInRequestStreamingSource = false
  self.bGameplaySystemActiveStart = false
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  local TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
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
  if self.WaitingListHandleWithActive then
    self.WaitingListHandleWithActive:OnWaitingOver()
    self.WaitingListHandleWithActive = nil
  end
end

function s_CSM_WR_LevelStreamingManager:OnActive(WaitingList)
  self.bHasActivated = true
  self:RefreshPlayerClosedLIState()
end

function s_CSM_WR_LevelStreamingManager:OnClear(WaitingList)
  self.bPlayerInClosedLI = false
end

function s_CSM_WR_LevelStreamingManager:RefreshPlayerClosedLIState()
  if not self.ParentSubModule.bIsActive or not self.WorldRegionSystemUE then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return
  end
  local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
  if not bSuccess then
    return
  end
  local bInside = self.WorldRegionSystemUE:IsPositionInsideClosedLIScope(Transform.Translation)
  self.bPlayerInClosedLI = true == bInside
end

function s_CSM_WR_LevelStreamingManager:OnCoreTick(DeltaTime)
  if next(self.LoadInstances) ~= nil then
    local NewLoadedHandles = {}
    for _, LoadInstance in pairs(self.LoadInstances) do
      if not LoadInstance.bIsLoaded then
        local LoadHandle = LoadInstance.LoadHandle
        if self.WorldRegionSystemUE:HasLoadedSubLevel(LoadHandle) then
          LoadInstance.bIsLoaded = true
          table.insert(NewLoadedHandles, LoadHandle)
          _SP.Logger.LogWithGFrameNumber("s_CSM_WR_LevelStreamingManager:OnCoreTick, HasLoadedSubLevel Finished %s", _)
          if not self:HasActiveFinished() then
            _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:OnCoreTick, Level has load, SubLevelID: %d", self.PendingSubLevelHandlesForTaskPersistent[LoadHandle] or -1)
            self.PendingSubLevelHandlesForTaskPersistent[LoadHandle] = nil
          end
        end
      end
    end
    if next(NewLoadedHandles) ~= nil then
      self.OnLevelLoadedDelegate:Broadcast(NewLoadedHandles)
      self:NotifyCompletedStreamingSourceLazyLIWaiters()
      self:NotifyCompletedExternalLILoads(NewLoadedHandles)
    end
  end
  if self.bWaitingDeferredLILoad then
    local DeferredLoadInstance = self:GetLoadInstanceByID(self.DeferredLILoadSubLevelID)
    if nil == DeferredLoadInstance or DeferredLoadInstance.bIsLoaded then
      _SP.Logger.LogWithGFrameNumber("%s OnCoreTick - \229\187\182\232\191\159LI\231\173\137\229\190\133\229\133\156\229\186\149\230\148\190\232\161\140, SubLevelID:%d", LAZY_LOG_TAG, self.DeferredLILoadSubLevelID or 0)
      self:ReleaseDeferredLILoadWaiting()
      if true == self.bInTransmit and nil ~= self.TransmitPosition then
        self:TryBeginPlayerLITransition()
      end
    end
  end
  if self.WaitingListHandleWithActive and nil == next(self.PendingSubLevelHandlesForTaskPersistent) then
    self.WaitingListHandleWithActive:OnWaitingOver()
    self.WaitingListHandleWithActive = nil
    _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:OnCoreTick, WaitingListHandleWithActive Finished")
  end
  if not self:HasLoadingSubLevel(false) and nil == next(self.PendingSubLevelLoadHandleQueue) and not self:HasExternalLoadingLI() then
    self:UpdateStreamingType(false)
  end
end

function s_CSM_WR_LevelStreamingManager:RegisterSubLevelLoadedDelegate(luaObject, callback)
  return self.OnLevelLoadedDelegate:Register(luaObject, callback)
end

function s_CSM_WR_LevelStreamingManager:UnregisterSubLevelLoadedDelegate(BindID)
  self.OnLevelLoadedDelegate:UnRegister(BindID)
end

function s_CSM_WR_LevelStreamingManager:LoadSubLevelDynamicByID(SubLevelID, bSilentLoad)
  local SubLevelData = self.SubLevelDataTable[SubLevelID]
  if SubLevelData then
    local LoadHandle, bIsLoaded = self:LoadSubLevelDynamic(SubLevelData.LevelPath, SubLevelData.RelativeLoc, SubLevelData.RelativeRot, bSilentLoad)
    if nil == LoadHandle then
      _SP.Logger.LogError("s_CSM_WR_LevelStreamingManager:LoadSubLevelDynamicByID, load sublevel failed, sublevel id: %d", SubLevelID)
    end
    return LoadHandle, bIsLoaded
  else
    _SP.Logger.LogError("s_CSM_WR_LevelStreamingManager:LoadSubLevelDynamicByID, empty sub level data, sublevel id: %d", SubLevelID)
  end
  return nil, false
end

function s_CSM_WR_LevelStreamingManager:LoadSubLevelDynamic(InLevelPath, InLevelRelativeLoc, InLevelRelativeRot, bSilentLoad)
  local LoadInstance = self.LoadInstances[InLevelPath]
  if LoadInstance then
    if self.ExternalSubLevelIDByLevelPath[InLevelPath] ~= nil then
      _SP.Logger.LogWarn("%s LoadSubLevelDynamic - internal load overlaps with external LI, LevelPath:%s, SubLevelID:%d", EXTERNAL_LI_LOG_TAG, tostring(InLevelPath), self.ExternalSubLevelIDByLevelPath[InLevelPath])
    end
    return LoadInstance.LoadHandle, LoadInstance.bIsLoaded
  end
  local RelativeLocUE = _SP.TypeConversion.toUEVector(InLevelRelativeLoc)
  local RelativeRot = _SP.TypeConversion.toUERotator(InLevelRelativeRot)
  local bSuccess, SubLevelLoadHandle = self.WorldRegionSystemUE:CreateSubLevelLoadHandle(InLevelPath, RelativeLocUE, RelativeRot)
  if not bSuccess then
    _SP.Logger.LogError("s_CSM_WR_LevelStreamingManager:LoadLevelDynamic, load level failed, level path: %s", InLevelPath)
    return nil, false
  end
  if bSilentLoad then
    if not self.WorldRegionSystemUE:RequestLoadLevelImmediately(SubLevelLoadHandle) then
      _SP.Logger.LogError("s_CSM_WR_LevelStreamingManager:LoadLevelDynamic, silent load failed, level path: %s", InLevelPath)
      self.WorldRegionSystemUE:UnloadSubLevelDynamic(SubLevelLoadHandle)
      return nil, false
    end
    self:RemovePendingLevelItem(InLevelPath)
    self:EnsureCoreTick()
  else
    self:PushLevelItemToQueue(InLevelPath, SubLevelLoadHandle, true)
  end
  LoadInstance = {}
  LoadInstance.LoadHandle = SubLevelLoadHandle
  LoadInstance.bIsLoaded = false
  LoadInstance.bSilentLoad = true == bSilentLoad
  self.LoadInstances[InLevelPath] = LoadInstance
  _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:LoadLevelDynamic, level path: %s, silent: %s", InLevelPath, tostring(LoadInstance.bSilentLoad))
  return SubLevelLoadHandle, false
end

function s_CSM_WR_LevelStreamingManager:UnloadSubLevelDynamic(InLoadHandle)
  for key, LoadInstance in pairs(self.LoadInstances) do
    if LoadInstance.LoadHandle == InLoadHandle then
      if self.ExternalSubLevelIDByLevelPath[key] ~= nil then
        _SP.Logger.LogWarn("%s UnloadSubLevelDynamic - internal unload overlaps with external LI, LevelPath:%s, SubLevelID:%d", EXTERNAL_LI_LOG_TAG, tostring(key), self.ExternalSubLevelIDByLevelPath[key])
      end
      self:PushLevelItemToQueue(key, LoadInstance.LoadHandle, false)
      self.LoadInstances[key] = nil
      self.WorldLoadedHandleMapping[LoadInstance.LoadHandle] = nil
      self:TrySettleInitializeWaiting()
      _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:UnloadSubLevelDynamic, enqueue unload, level path: %s", key)
      break
    end
  end
end

function s_CSM_WR_LevelStreamingManager:UnloadSubLevelDynamicByLevelPath(InLevelPath, bSilentUnload)
  local LoadInstance = self.LoadInstances[InLevelPath]
  if LoadInstance then
    if self.ExternalSubLevelIDByLevelPath[InLevelPath] ~= nil then
      _SP.Logger.LogWarn("%s UnloadSubLevelDynamicByLevelPath - internal unload overlaps with external LI, LevelPath:%s, SubLevelID:%d", EXTERNAL_LI_LOG_TAG, tostring(InLevelPath), self.ExternalSubLevelIDByLevelPath[InLevelPath])
    end
    if bSilentUnload then
      self:RemovePendingLevelItem(InLevelPath)
    else
      self:PushLevelItemToQueue(InLevelPath, LoadInstance.LoadHandle, false)
    end
    self.LoadInstances[InLevelPath] = nil
    self.WorldLoadedHandleMapping[LoadInstance.LoadHandle] = nil
    self:TrySettleInitializeWaiting()
    if bSilentUnload then
      self.WorldRegionSystemUE:UnloadSubLevelDynamic(LoadInstance.LoadHandle)
    end
    _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:UnloadSubLevelDynamicByLevelPath, request unload, level path: %s, silent: %s", InLevelPath, tostring(true == bSilentUnload))
  end
end

function s_CSM_WR_LevelStreamingManager:UnloadSubLevelDynamicByID(SubLevelID, bSilentUnload)
  self:ClearStreamingSourceLazyLIWaitersBySubLevelID(SubLevelID)
  local SubLevelData = self.SubLevelDataTable[SubLevelID]
  if SubLevelData then
    self:UnloadSubLevelDynamicByLevelPath(SubLevelData.LevelPath, bSilentUnload)
  else
    _SP.Logger.LogError("s_CSM_WR_LevelStreamingManager:UnloadSubLevelDynamicByID, empty sub level data, sublevel id: %d", SubLevelID)
  end
end

function s_CSM_WR_LevelStreamingManager:EnsureCoreTickForExternalLI()
  self:EnsureCoreTick()
  self:UpdateStreamingLoadTiming(true)
end

function s_CSM_WR_LevelStreamingManager:HasExternalLoadingLI()
  return self.ExternalLoadingSubLevelIDs ~= nil and nil ~= next(self.ExternalLoadingSubLevelIDs)
end

function s_CSM_WR_LevelStreamingManager:LoadSubLevelDynamicImmediatelyByID(SubLevelID)
  local SubLevelData = self.SubLevelDataTable[SubLevelID]
  if nil == SubLevelData then
    _SP.Logger.LogError("%s LoadSubLevelDynamicImmediatelyByID - empty sub level data, SubLevelID:%d", EXTERNAL_LI_LOG_TAG, SubLevelID or 0)
    return nil
  end
  local RelativeLocUE = _SP.TypeConversion.toUEVector(SubLevelData.RelativeLoc)
  local RelativeRot = _SP.TypeConversion.toUERotator(SubLevelData.RelativeRot)
  local bSuccess, SubLevelLoadHandle = self.WorldRegionSystemUE:CreateSubLevelLoadHandle(SubLevelData.LevelPath, RelativeLocUE, RelativeRot)
  if not bSuccess then
    _SP.Logger.LogError("%s LoadImmediate - CreateSubLevelLoadHandle failed, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
    return nil
  end
  local bRequestLoadSuccess = self.WorldRegionSystemUE:RequestLoadLevelImmediately(SubLevelLoadHandle)
  if not bRequestLoadSuccess then
    _SP.Logger.LogError("%s LoadImmediate - RequestLoadLevelImmediately failed, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
    self.WorldRegionSystemUE:UnloadSubLevelDynamic(SubLevelLoadHandle)
    return nil
  end
  local LoadInstance = {}
  LoadInstance.LoadHandle = SubLevelLoadHandle
  LoadInstance.bIsLoaded = false
  self.LoadInstances[SubLevelData.LevelPath] = LoadInstance
  self:EnsureCoreTickForExternalLI()
  _SP.Logger.LogWithGFrameNumber("%s LoadImmediate - new handle requested, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, SubLevelData.LevelPath)
  return SubLevelLoadHandle
end

function s_CSM_WR_LevelStreamingManager:RequestExternalLILoad(SubLevelID)
  SubLevelID = math.floor(tonumber(SubLevelID) or 0)
  local SubLevelData = self.SubLevelDataTable[SubLevelID]
  if nil == SubLevelData then
    _SP.Logger.LogError("%s RequestExternalLILoad - invalid SubLevelID:%d", EXTERNAL_LI_LOG_TAG, SubLevelID)
    return false
  end
  if self.ExternalLoadingSubLevelIDs[SubLevelID] == true then
    _SP.Logger.LogWithGFrameNumber("%s RequestExternalLILoad - already loading, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
    return true
  end
  if true == self.ExternalLoadedSubLevelIDs[SubLevelID] then
    _SP.Logger.LogWithGFrameNumber("%s RequestExternalLILoad - already loaded, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
    return true
  end
  if nil ~= self.LoadInstances[SubLevelData.LevelPath] then
    _SP.Logger.LogWarn("%s RequestExternalLILoad - SubLevelID overlaps with internal LI, reject external load, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
    return false
  end
  local LoadHandle = self:LoadSubLevelDynamicImmediatelyByID(SubLevelID)
  if nil == LoadHandle then
    _SP.Logger.LogError("%s RequestExternalLILoad - load failed, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
    return false
  end
  self.ExternalLoadingSubLevelIDs[SubLevelID] = true
  self.ExternalSubLevelIDByLevelPath[SubLevelData.LevelPath] = SubLevelID
  _SP.Logger.LogWithGFrameNumber("%s RequestExternalLILoad - request load, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, SubLevelData.LevelPath)
  return true
end

function s_CSM_WR_LevelStreamingManager:RequestExternalLIUnload(SubLevelID)
  SubLevelID = math.floor(tonumber(SubLevelID) or 0)
  local SubLevelData = self.SubLevelDataTable[SubLevelID]
  if nil == SubLevelData then
    _SP.Logger.LogError("%s RequestExternalLIUnload - invalid SubLevelID:%d", EXTERNAL_LI_LOG_TAG, SubLevelID)
    return false
  end
  if self.ExternalLoadingSubLevelIDs[SubLevelID] ~= true and true ~= self.ExternalLoadedSubLevelIDs[SubLevelID] then
    _SP.Logger.LogWarn("%s RequestExternalLIUnload - SubLevelID is not external loaded, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
    return false
  end
  local LoadInstance = self.LoadInstances[SubLevelData.LevelPath]
  if nil == LoadInstance then
    _SP.Logger.LogWarn("%s RequestExternalLIUnload - LoadInstance missing, clear external state only, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, tostring(SubLevelData.LevelPath))
  else
    self.WorldRegionSystemUE:UnloadSubLevelDynamic(LoadInstance.LoadHandle)
    self.LoadInstances[SubLevelData.LevelPath] = nil
    self.WorldLoadedHandleMapping[LoadInstance.LoadHandle] = nil
    self:TrySettleInitializeWaiting()
    _SP.Logger.LogWithGFrameNumber("%s RequestExternalLIUnload - immediate unload, SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, SubLevelData.LevelPath)
  end
  self.ExternalLoadingSubLevelIDs[SubLevelID] = nil
  self.ExternalLoadedSubLevelIDs[SubLevelID] = nil
  self.ExternalSubLevelIDByLevelPath[SubLevelData.LevelPath] = nil
  return true
end

function s_CSM_WR_LevelStreamingManager:RegisterExternalLILoadCompleted(CallbackObject, CallbackFunc)
  if nil == CallbackObject or nil == CallbackFunc then
    _SP.Logger.LogWarn("%s RegisterExternalLILoadCompleted - invalid callback", EXTERNAL_LI_LOG_TAG)
    return nil
  end
  local BindID = self.ExternalLILoadCompletedDelegate:Register(CallbackObject, CallbackFunc)
  _SP.Logger.LogWithGFrameNumber("%s RegisterExternalLILoadCompleted - BindID:%s", EXTERNAL_LI_LOG_TAG, tostring(BindID))
  return BindID
end

function s_CSM_WR_LevelStreamingManager:UnregisterExternalLILoadCompleted(BindID)
  if nil ~= BindID then
    self.ExternalLILoadCompletedDelegate:UnRegister(BindID)
    _SP.Logger.LogWithGFrameNumber("%s UnregisterExternalLILoadCompleted - BindID:%s", EXTERNAL_LI_LOG_TAG, tostring(BindID))
  end
end

function s_CSM_WR_LevelStreamingManager:NotifyCompletedExternalLILoads(LoadedHandles)
  if self.ExternalLoadingSubLevelIDs == nil or nil == next(self.ExternalLoadingSubLevelIDs) then
    return
  end
  local CompletedSubLevelIDs = {}
  for _, LoadedHandle in ipairs(LoadedHandles) do
    for LevelPath, LoadInstance in pairs(self.LoadInstances) do
      local SubLevelID = self.ExternalSubLevelIDByLevelPath[LevelPath]
      if nil ~= SubLevelID and LoadInstance.LoadHandle == LoadedHandle then
        self.ExternalLoadingSubLevelIDs[SubLevelID] = nil
        self.ExternalLoadedSubLevelIDs[SubLevelID] = true
        _SP.Logger.LogWithGFrameNumber("%s NotifyLoaded - SubLevelID:%d, LevelPath:%s", EXTERNAL_LI_LOG_TAG, SubLevelID, LevelPath)
        table.insert(CompletedSubLevelIDs, SubLevelID)
      end
    end
  end
  for _, SubLevelID in ipairs(CompletedSubLevelIDs) do
    self.ExternalLILoadCompletedDelegate:Broadcast(SubLevelID)
  end
end

function s_CSM_WR_LevelStreamingManager:ClearExternalLIStateForUnInitialize()
  self.ExternalLoadingSubLevelIDs = nil
  self.ExternalLoadedSubLevelIDs = nil
  self.ExternalSubLevelIDByLevelPath = nil
  self.ExternalLILoadCompletedDelegate = nil
  _SP.Logger.LogWithGFrameNumber("%s ClearExternalLIStateForUnInitialize", EXTERNAL_LI_LOG_TAG)
end

function s_CSM_WR_LevelStreamingManager:OnWorldSubLevelLoaded(LoadedHandles)
  for _, LoadedHandle in ipairs(LoadedHandles) do
    if self.WorldLoadedHandleMapping[LoadedHandle] ~= nil then
      self.WorldLoadedHandleMapping[LoadedHandle] = true
    end
  end
  self:TrySettleInitializeWaiting()
end

function s_CSM_WR_LevelStreamingManager:TrySettleInitializeWaiting()
  if self.InitializeWaitingListHandle == nil or nil == self.WorldLoadedHandleMapping then
    return
  end
  for _, IsLoaded in pairs(self.WorldLoadedHandleMapping) do
    if not IsLoaded then
      return
    end
  end
  if nil ~= self.OnSubLevelLoadedHandle then
    self:UnregisterSubLevelLoadedDelegate(self.OnSubLevelLoadedHandle)
    self.OnSubLevelLoadedHandle = nil
  end
  _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:TrySettleInitializeWaiting, InitialLIWaiting settle")
  self.InitializeWaitingListHandle:OnWaitingOver()
  self.InitializeWaitingListHandle = nil
end

function s_CSM_WR_LevelStreamingManager:EnsureCoreTick()
  if self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_CSM_WR_LevelStreamingManager:HasLoadingSubLevel(bIncludeSilentLoad)
  for _, LoadInstance in pairs(self.LoadInstances) do
    if not LoadInstance.bIsLoaded and (bIncludeSilentLoad or not LoadInstance.bSilentLoad) then
      return true
    end
  end
  return false
end

function s_CSM_WR_LevelStreamingManager:UpdateStreamingLoadTiming(bUseLoadLevelTiming)
  if self.bUseLoadLevelTiming ~= bUseLoadLevelTiming then
    self.bUseLoadLevelTiming = bUseLoadLevelTiming
    local TimingType = _SP.LoadManager.DataManagerConfig.TimingType
    _SP.LoadManager:SetAsyncLoadType(bUseLoadLevelTiming and TimingType.LoadLevel or TimingType.Normal)
  end
end

function s_CSM_WR_LevelStreamingManager:UpdateStreamingType(bStartStreaming)
  if bStartStreaming then
    self:EnsureCoreTick()
    self:UpdateStreamingLoadTiming(true)
  elseif not self:HasExternalLoadingLI() then
    if not self:HasLoadingSubLevel(false) then
      self:UpdateStreamingLoadTiming(false)
    end
    if not self:HasLoadingSubLevel(true) and next(self.PendingSubLevelLoadHandleQueue) == nil and nil ~= self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
  end
  if self.bInTransmit == true or true == self.bInRequestStreamingSource then
    return
  end
  if bStartStreaming ~= self.bActiveSystemController and self:HasActiveFinished() then
    if not bStartStreaming and not self.bGameplaySystemActiveStart then
      return
    end
    self.bActiveSystemController = bStartStreaming
    if self.bActiveSystemController then
      local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
      if GameplaySystemDispatcher then
        GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.SubLevelsStreaming, {}, _SP.SystemFunctionController.Config.GameplayExclusivity.None)
        _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:UpdateStreamingType, PushRequest")
      end
    elseif self.bGameplaySystemActiveStart then
      _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:UpdateStreamingType, GameplaySystemHandle Try Exist")
      self.GameplaySystemHandle:OnSystemActiveFinished()
      self.GameplaySystemHandle:TryExit()
      self.bGameplaySystemActiveStart = false
    end
  end
end

function s_CSM_WR_LevelStreamingManager:RemovePendingLevelItem(LevelPath)
  for i = #self.PendingSubLevelLoadHandleQueue, 1, -1 do
    if self.PendingSubLevelLoadHandleQueue[i].LevelPath == LevelPath then
      _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:RemovePendingLevelItem, remove stale item, level path:%s", LevelPath)
      table.remove(self.PendingSubLevelLoadHandleQueue, i)
    end
  end
end

function s_CSM_WR_LevelStreamingManager:PushLevelItemToQueue(LevelPath, PendingLoadLevelHandle, bInLoadOrUnload)
  self:RemovePendingLevelItem(LevelPath)
  self.PendingSubLevelLoadHandleQueue[#self.PendingSubLevelLoadHandleQueue + 1] = {
    LevelPath = LevelPath,
    LoadHandle = PendingLoadLevelHandle,
    bIsLoad = bInLoadOrUnload
  }
  _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:PushLevelItemToQueue, enqueue %s, level path:%s", bInLoadOrUnload and "load" or "unload", LevelPath)
  self:UpdateStreamingType(true)
  if not self:HasActiveFinished() or self.bGameplaySystemControlDuration or self.bInTransmit or self.bInRequestStreamingSource then
    self:UpdateSteamingLevelHandles()
  end
end

function s_CSM_WR_LevelStreamingManager:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:OnGameSystemActivePrepare")
  OutActivePrepareParams.PlayFadeIn = true
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_CSM_WR_LevelStreamingManager:OnGameSystemActiveStart(Params)
  _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:OnGameSystemActiveStart")
  self.bGameplaySystemControlDuration = true
  self.bGameplaySystemActiveStart = true
  if next(self.PendingSubLevelLoadHandleQueue) == nil then
    _SP.Logger.LogWarn("s_CSM_WR_LevelStreamingManager:OnGameSystemActiveStart, PendingSubLevelLoadHandleQueue is nil , Exit GameplaySystem")
    self:UpdateStreamingType(false)
  else
    self:UpdateSteamingLevelHandles()
  end
end

function s_CSM_WR_LevelStreamingManager:UpdateSteamingLevelHandles()
  if next(self.PendingSubLevelLoadHandleQueue) ~= nil then
    local bHasLoadRequest = false
    for _, PendingSubLevelLoadHandleQueueItem in ipairs(self.PendingSubLevelLoadHandleQueue) do
      if PendingSubLevelLoadHandleQueueItem.bIsLoad then
        bHasLoadRequest = true
        _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:UpdateSteamingLevelHandles, request load, level path:%s", PendingSubLevelLoadHandleQueueItem.LevelPath)
        self.WorldRegionSystemUE:RequestLoadLevel(PendingSubLevelLoadHandleQueueItem.LoadHandle)
      else
        _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:UpdateSteamingLevelHandles, request unload, level path:%s", PendingSubLevelLoadHandleQueueItem.LevelPath)
        self.WorldRegionSystemUE:UnloadSubLevelDynamic(PendingSubLevelLoadHandleQueueItem.LoadHandle)
      end
    end
    self.PendingSubLevelLoadHandleQueue = {}
    if not bHasLoadRequest then
      _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:UpdateSteamingLevelHandles, unload queue finished")
      self:UpdateStreamingType(false)
    end
  end
end

function s_CSM_WR_LevelStreamingManager:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:OnGameSystemDeActivePrepare")
  OutDeActivePrepareParams.PlayFadeIn = true
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  self.bGameplaySystemControlDuration = false
end

function s_CSM_WR_LevelStreamingManager:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log("s_CSM_WR_LevelStreamingManager:OnGameSystemDeActiveStart")
  self.GameplaySystemHandle:OnSystemDeActiveFinished()
end

function s_CSM_WR_LevelStreamingManager:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.SubLevelControl then
    return
  end
  local bLoadLevel = 1 == Data.StartState
  local SubLevelID = math.floor(tonumber(Data.ObjectParam))
  if bLoadLevel then
    local SubLevelData = self.SubLevelDataTable[SubLevelID]
    self:RegisterClosedLIScope(SubLevelID)
    if SubLevelData and SubLevelData.IsLazyLoad then
      self:DeferClosedSubLevel(SubLevelID, SubLevelData)
    else
      local LoadHandle = self:LoadSubLevelDynamicByID(SubLevelID, 1 == tonumber(Data.ObjectParam2))
      self:TryAddHandleForTaskPersistent(LoadHandle, SubLevelID)
    end
  else
    self:UnloadOrRemoveDeferredSubLevel(SubLevelID, 1 == tonumber(Data.ObjectParam2))
    self:UnregisterClosedLIScope(SubLevelID)
    self:TryRemoveHandleForTaskPersistent(SubLevelID)
  end
end

function s_CSM_WR_LevelStreamingManager:OnTaskPersistentDestroy(Data, DestroyReason)
  local SystemType = Data.SystemType
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.SubLevelControl or DestroyReason == TaskSystemConfig.DestroyTaskReason.DestroyAll then
    return
  end
  local bUnloadLevel = 1 == Data.StartState
  local SubLevelID = math.floor(tonumber(Data.ObjectParam))
  if bUnloadLevel then
    self:UnloadOrRemoveDeferredSubLevel(SubLevelID, 1 == tonumber(Data.ObjectParam2))
    self:UnregisterClosedLIScope(SubLevelID)
    self:TryRemoveHandleForTaskPersistent(SubLevelID)
  else
    local SubLevelData = self.SubLevelDataTable[SubLevelID]
    self:RegisterClosedLIScope(SubLevelID)
    if SubLevelData and SubLevelData.IsLazyLoad then
      self:DeferClosedSubLevel(SubLevelID, SubLevelData)
    else
      local LoadHandle = self:LoadSubLevelDynamicByID(SubLevelID, 1 == tonumber(Data.ObjectParam2))
      self:TryAddHandleForTaskPersistent(LoadHandle, SubLevelID)
    end
  end
end

function s_CSM_WR_LevelStreamingManager:TryAddHandleForTaskPersistent(LoadHandle, SubLevelID)
  if not self:HasActiveFinished() and LoadHandle then
    local LoadInstance = self:GetLoadInstanceByID(SubLevelID)
    if LoadInstance and not LoadInstance.bIsLoaded then
      self.PendingSubLevelHandlesForTaskPersistent[LoadHandle] = SubLevelID
      _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:TryAddHandleForTaskPersistent, SubLevelID: %d", SubLevelID)
    end
  end
end

function s_CSM_WR_LevelStreamingManager:TryRemoveHandleForTaskPersistent(InSubLevelID)
  if not self:HasActiveFinished() then
    for LoadHandle, SubLevelID in pairs(self.PendingSubLevelHandlesForTaskPersistent) do
      if SubLevelID == InSubLevelID then
        _SP.Logger.LogFormat("s_CSM_WR_LevelStreamingManager:TryRemoveHandleForTaskPersistent, SubLevelID: %d ", InSubLevelID)
        self.PendingSubLevelHandlesForTaskPersistent[LoadHandle] = nil
      end
    end
  end
end

function s_CSM_WR_LevelStreamingManager:HasActiveFinished()
  return self.bHasActivated and self.WaitingListHandleWithActive == nil
end

function s_CSM_WR_LevelStreamingManager:GetLoadInstanceByID(SubLevelID)
  local SubLevelData = self.SubLevelDataTable[SubLevelID]
  if nil == SubLevelData or nil == SubLevelData.LevelPath then
    return nil
  end
  local LoadInstance = self.LoadInstances[SubLevelData.LevelPath]
  return LoadInstance
end

function s_CSM_WR_LevelStreamingManager:RegisterClosedLIScope(SubLevelID)
  local SubLevelData = self.SubLevelDataTable[SubLevelID]
  if nil == SubLevelData then
    return
  end
  if SubLevelData.IsFullyClosed == true then
    local ScopeMinUE = _SP.TypeConversion.toUEVector(SubLevelData.ScopeMin)
    local ScopeMaxUE = _SP.TypeConversion.toUEVector(SubLevelData.ScopeMax)
    self.WorldRegionSystemUE:RegisterClosedLIScope(SubLevelID, ScopeMinUE, ScopeMaxUE)
    self.WorldRegionSystemUE:RegisterClosedLILazyState(SubLevelID, SubLevelData.IsLazyLoad)
    self.FullClosedSubLevel[SubLevelID] = true
    self:RefreshPlayerClosedLIState()
  end
end

function s_CSM_WR_LevelStreamingManager:UnregisterClosedLIScope(SubLevelID)
  if self.FullClosedSubLevel[SubLevelID] == true then
    self.WorldRegionSystemUE:UnregisterClosedLIScope(SubLevelID)
    self.FullClosedSubLevel[SubLevelID] = nil
    self:RefreshPlayerClosedLIState()
  end
end

function s_CSM_WR_LevelStreamingManager:DeferClosedSubLevel(SubLevelID, SubLevelData)
  local DeferredInfo = {
    SubLevelID = SubLevelID,
    LevelPath = SubLevelData.LevelPath,
    RelativeLoc = SubLevelData.RelativeLoc,
    RelativeRot = SubLevelData.RelativeRot,
    ScopeMin = SubLevelData.ScopeMin,
    ScopeMax = SubLevelData.ScopeMax
  }
  self.DeferredSubLevels[SubLevelID] = DeferredInfo
  _SP.Logger.LogWithGFrameNumber("%s DeferClosedSubLevel - SubLevelID:%d, LevelPath:%s", LAZY_LOG_TAG, SubLevelID, SubLevelData.LevelPath)
end

function s_CSM_WR_LevelStreamingManager:UnloadOrRemoveDeferredSubLevel(SubLevelID, bSilentUnload)
  self:ClearStreamingSourceLazyLIWaitersBySubLevelID(SubLevelID)
  local DeferredInfo = self.DeferredSubLevels[SubLevelID]
  if DeferredInfo then
    self.DeferredSubLevels[SubLevelID] = nil
    _SP.Logger.LogWithGFrameNumber("%s UnloadOrRemoveDeferredSubLevel - remove deferred LI only, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID)
  else
    _SP.Logger.LogWithGFrameNumber("%s UnloadOrRemoveDeferredSubLevel - request loaded LI unload, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID)
    self:UnloadSubLevelDynamicByID(SubLevelID, bSilentUnload)
  end
end

function s_CSM_WR_LevelStreamingManager:TryLoadDeferredSubLevel(SubLevelID)
  local DeferredInfo = self.DeferredSubLevels[SubLevelID]
  if not DeferredInfo then
    return nil, false
  end
  self.DeferredSubLevels[SubLevelID] = nil
  local LoadHandle = self:LoadSubLevelDynamicByID(SubLevelID)
  if not LoadHandle then
    _SP.Logger.LogWithGFrameNumber("%s TryLoadDeferredSubLevel - \229\138\160\232\189\189\229\164\177\232\180\165, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID)
    return nil, false
  end
  if self:IsDeferredSubLevelLoaded(SubLevelID) then
    _SP.Logger.LogWithGFrameNumber("%s TryLoadDeferredSubLevel - LI\229\183\178\229\138\160\232\189\189\229\174\140\230\136\144, \230\151\160\233\156\128\231\173\137\229\190\133, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID)
    return LoadHandle, true
  end
  _SP.Logger.LogWithGFrameNumber("%s TryLoadDeferredSubLevel - \232\167\166\229\143\145\229\138\160\232\189\189, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID)
  return LoadHandle, false
end

function s_CSM_WR_LevelStreamingManager:IsDeferredSubLevelLoaded(SubLevelID)
  if nil == SubLevelID then
    return false
  end
  local LoadInstance = self:GetLoadInstanceByID(SubLevelID)
  return nil ~= LoadInstance and LoadInstance.bIsLoaded == true
end

function s_CSM_WR_LevelStreamingManager:LoadDeferredSubLevelForPosition(Position)
  local bInside, SubLevelID = self.WorldRegionSystemUE:IsPositionInsideClosedLIScope(Position)
  if not bInside then
    return nil, nil
  end
  if not self.DeferredSubLevels[SubLevelID] then
    return nil, nil
  end
  _SP.Logger.LogWithGFrameNumber("%s LoadDeferredSubLevelForPosition - \229\145\189\228\184\173\229\176\129\233\151\173\229\188\143LI, SubLevelID:%d, Position:%s", LAZY_LOG_TAG, SubLevelID, tostring(Position))
  local LoadHandle, bAlreadyLoaded = self:TryLoadDeferredSubLevel(SubLevelID)
  return LoadHandle, SubLevelID, bAlreadyLoaded
end

function s_CSM_WR_LevelStreamingManager:OnTransmitStateChanged(ArriveState, WaitingList)
  local SwitchState = UE.ESPTransmitState
  if ArriveState == SwitchState.OnFadeIn then
    self:OnTransmitFadeIn(WaitingList)
  elseif ArriveState == SwitchState.BeforeFadeOut then
    self:OnTransmitBeforeFadeOut()
  elseif ArriveState == SwitchState.BreakOut then
    self:OnTransmitBreakOut()
  end
end

function s_CSM_WR_LevelStreamingManager:OnTransmitFadeIn(WaitingList)
  _SP.Logger.LogWithGFrameNumber("%s OnTransmitFadeIn", LAZY_LOG_TAG)
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil == TransmitModule then
    return
  end
  local TargetSpawnTransfrom = TransmitModule:GetTargetSpawnTransfrom()
  if nil == TargetSpawnTransfrom then
    _SP.Logger.LogWarn("%s OnTransmitFadeIn GetTargetSpawnTransfrom is nil", LAZY_LOG_TAG)
    return
  end
  self.TransmitPosition = TargetSpawnTransfrom.Translation
  self.bInTransmit = true
  local LoadHandle, SubLevelID, bAlreadyLoaded = self:LoadDeferredSubLevelForPosition(self.TransmitPosition)
  if not LoadHandle or bAlreadyLoaded then
    self:TryBeginPlayerLITransition()
    return
  end
  if self.bWaitingDeferredLILoad then
    self:ReleaseDeferredLILoadWaiting()
  end
  WaitingList:RegisterWaitingList("DeferredLILoad")
  self.bWaitingDeferredLILoad = true
  self.DeferredLILoadSubLevelID = SubLevelID
  self.DeferredLILoadWaitingList = WaitingList
  _SP.Logger.LogWithGFrameNumber("%s OnTransmitStateChanged - OnFadeIn\230\151\182\229\188\128\229\167\139\231\173\137\229\190\133LI\229\138\160\232\189\189, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID)
  if not self.DeferredLILoadDelegateHandle then
    self.DeferredLILoadDelegateHandle = self:RegisterSubLevelLoadedDelegate(self, self.OnDeferredLILoaded)
  end
end

function s_CSM_WR_LevelStreamingManager:OnTransmitBeforeFadeOut()
  _SP.Logger.LogWithGFrameNumber("%s OnTransmitBeforeFadeOut", LAZY_LOG_TAG)
  self:CommitPlayerLITransition()
  self:OnTransmitFinish()
end

function s_CSM_WR_LevelStreamingManager:OnTransmitBreakOut()
  _SP.Logger.LogWithGFrameNumber("%s OnTransmitBreakOut", LAZY_LOG_TAG)
  self:CancelPlayerLITransition()
  self:OnTransmitFinish()
  if self.bWaitingDeferredLILoad then
    _SP.Logger.LogWithGFrameNumber("%s OnTransmitStateChanged - BreakOut\230\151\182\233\135\138\230\148\190LI\229\138\160\232\189\189\231\173\137\229\190\133", LAZY_LOG_TAG)
    self:ReleaseDeferredLILoadWaiting()
  end
end

function s_CSM_WR_LevelStreamingManager:TryBeginPlayerLITransition()
  if self.WorldRegionSystemUE and self.TransmitPosition ~= nil then
    _SP.Logger.LogWithGFrameNumber("%s TryBeginPlayerLITransition", LAZY_LOG_TAG)
    self.bGIRequestPending = self.WorldRegionSystemUE:TryBeginPlayerLITransition(self.TransmitPosition)
  end
end

function s_CSM_WR_LevelStreamingManager:CommitPlayerLITransition()
  if self.WorldRegionSystemUE and self.TransmitPosition ~= nil and self.bGIRequestPending == true then
    _SP.Logger.LogWithGFrameNumber("%s CommitPlayerLITransition", LAZY_LOG_TAG)
    self.WorldRegionSystemUE:CommitPlayerLITransition(self.TransmitPosition)
    self.bGIRequestPending = false
  end
end

function s_CSM_WR_LevelStreamingManager:CancelPlayerLITransition()
  if self.WorldRegionSystemUE and self.TransmitPosition ~= nil and self.bGIRequestPending == true then
    _SP.Logger.LogWithGFrameNumber("%s CancelPlayerLITransition", LAZY_LOG_TAG)
    self.WorldRegionSystemUE:CancelPlayerLITransition()
    self.bGIRequestPending = false
  end
end

function s_CSM_WR_LevelStreamingManager:OnTransmitFinish()
  self.bInTransmit = false
  self.TransmitPosition = nil
  self.bGIRequestPending = false
end

function s_CSM_WR_LevelStreamingManager:OnDeferredLILoaded(LoadedHandles)
  if not self.bWaitingDeferredLILoad then
    return
  end
  local LoadInstance = self:GetLoadInstanceByID(self.DeferredLILoadSubLevelID)
  if nil == LoadInstance then
    _SP.Logger.LogWithGFrameNumber("%s OnDeferredLILoaded - LI\229\183\178\232\162\171\231\167\187\233\153\164, \233\135\138\230\148\190\231\173\137\229\190\133, SubLevelID:%d", LAZY_LOG_TAG, self.DeferredLILoadSubLevelID or 0)
    self:ReleaseDeferredLILoadWaiting()
    return
  end
  if LoadInstance.bIsLoaded then
    _SP.Logger.LogWithGFrameNumber("%s OnDeferredLILoaded - LI\229\138\160\232\189\189\229\174\140\230\136\144, SubLevelID:%d", LAZY_LOG_TAG, self.DeferredLILoadSubLevelID)
    self:ReleaseDeferredLILoadWaiting()
    if self.bInTransmit == true and nil ~= self.TransmitPosition then
      self:TryBeginPlayerLITransition()
    end
  end
end

function s_CSM_WR_LevelStreamingManager:ReleaseDeferredLILoadWaiting()
  if not self.bWaitingDeferredLILoad then
    return
  end
  self.bWaitingDeferredLILoad = false
  local SubLevelID = self.DeferredLILoadSubLevelID
  self.DeferredLILoadSubLevelID = nil
  if self.DeferredLILoadWaitingList then
    self.DeferredLILoadWaitingList:OnWaitingCountDown("DeferredLILoad")
    self.DeferredLILoadWaitingList = nil
  end
  if self.DeferredLILoadDelegateHandle then
    self:UnregisterSubLevelLoadedDelegate(self.DeferredLILoadDelegateHandle)
    self.DeferredLILoadDelegateHandle = nil
  end
  _SP.Logger.LogWithGFrameNumber("%s ReleaseDeferredLILoadWaiting - \233\135\138\230\148\190LI\229\138\160\232\189\189\231\173\137\229\190\133, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID or 0)
end

function s_CSM_WR_LevelStreamingManager:RequestStreamingSourceLazyLILoad(HandleID, SubLevelID)
  if nil == HandleID or nil == SubLevelID or SubLevelID <= 0 then
    _SP.Logger.LogWarn("%s Request invalid params, HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID or 0, SubLevelID or 0)
    return
  end
  local StreamingSourceManager = self:GetStreamingSourceManager()
  if nil == StreamingSourceManager then
    _SP.Logger.LogError("%s Request failed, SPStreamingSourceManager is nil, HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
    return
  end
  local LoadInstance = self:GetLoadInstanceByID(SubLevelID)
  if LoadInstance then
    if LoadInstance.bIsLoaded then
      _SP.Logger.LogWithGFrameNumber("%s AlreadyLoaded - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
      StreamingSourceManager:NotifyStreamingSourceLazyLICompleted(HandleID, SubLevelID)
    else
      self:AddStreamingSourceLazyLIWaitingHandle(SubLevelID, HandleID)
      _SP.Logger.LogWithGFrameNumber("%s WaitExistingLoad - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
    end
    return
  end
  if nil == self.DeferredSubLevels[SubLevelID] then
    _SP.Logger.LogWarn("%s NotRequired - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
    StreamingSourceManager:NotifyStreamingSourceLazyLINotRequired(HandleID, SubLevelID)
    return
  end
  self.bInRequestStreamingSource = true
  local LoadHandle, bAlreadyLoaded = self:TryLoadDeferredSubLevel(SubLevelID)
  if not LoadHandle then
    _SP.Logger.LogError("%s LoadFailed - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
    StreamingSourceManager:NotifyStreamingSourceLazyLIFailed(HandleID, SubLevelID)
    self:ClearStreamingSourceLazyLIWaitersBySubLevelID(SubLevelID)
    return
  end
  if bAlreadyLoaded then
    _SP.Logger.LogWithGFrameNumber("%s AlreadyLoaded - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
    StreamingSourceManager:NotifyStreamingSourceLazyLICompleted(HandleID, SubLevelID)
    self:RefreshStreamingSourceLazyLIRequestingState()
    return
  end
  self:AddStreamingSourceLazyLIWaitingHandle(SubLevelID, HandleID)
  _SP.Logger.LogWithGFrameNumber("%s WaitBegin - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
end

function s_CSM_WR_LevelStreamingManager:GetStreamingSourceManager()
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStreamingSourceManager.StaticClass())
end

function s_CSM_WR_LevelStreamingManager:RefreshStreamingSourceLazyLIRequestingState()
  self.bInRequestStreamingSource = self.StreamingSourceLazyLIWaitingHandles ~= nil and nil ~= next(self.StreamingSourceLazyLIWaitingHandles)
end

function s_CSM_WR_LevelStreamingManager:AddStreamingSourceLazyLIWaitingHandle(SubLevelID, HandleID)
  local WaitingHandles = self.StreamingSourceLazyLIWaitingHandles[SubLevelID]
  if nil == WaitingHandles then
    WaitingHandles = {}
    self.StreamingSourceLazyLIWaitingHandles[SubLevelID] = WaitingHandles
  end
  WaitingHandles[HandleID] = true
  self:RefreshStreamingSourceLazyLIRequestingState()
end

function s_CSM_WR_LevelStreamingManager:RemoveStreamingSourceLazyLIWaitingHandle(HandleID)
  if self.StreamingSourceLazyLIWaitingHandles == nil then
    return
  end
  for SubLevelID, WaitingHandles in pairs(self.StreamingSourceLazyLIWaitingHandles) do
    if WaitingHandles[HandleID] then
      WaitingHandles[HandleID] = nil
      _SP.Logger.LogWithGFrameNumber("%s RemoveWaiter - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
    end
    if nil == next(WaitingHandles) then
      self.StreamingSourceLazyLIWaitingHandles[SubLevelID] = nil
    end
  end
  self:RefreshStreamingSourceLazyLIRequestingState()
end

function s_CSM_WR_LevelStreamingManager:ClearStreamingSourceLazyLIWaitersBySubLevelID(SubLevelID)
  if self.StreamingSourceLazyLIWaitingHandles == nil then
    self:RefreshStreamingSourceLazyLIRequestingState()
    return
  end
  local WaitingHandles = self.StreamingSourceLazyLIWaitingHandles[SubLevelID]
  if nil == WaitingHandles then
    self:RefreshStreamingSourceLazyLIRequestingState()
    return
  end
  local StreamingSourceManager = self:GetStreamingSourceManager()
  if nil == StreamingSourceManager then
    _SP.Logger.LogError("%s ClearWaiters failed, SPStreamingSourceManager is nil, SubLevelID:%d", LAZY_LOG_TAG, SubLevelID)
  else
    for HandleID, _ in pairs(WaitingHandles) do
      _SP.Logger.LogWithGFrameNumber("%s WaitFailed - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
      StreamingSourceManager:NotifyStreamingSourceLazyLIFailed(HandleID, SubLevelID)
    end
  end
  self.StreamingSourceLazyLIWaitingHandles[SubLevelID] = nil
  self:RefreshStreamingSourceLazyLIRequestingState()
end

function s_CSM_WR_LevelStreamingManager:NotifyCompletedStreamingSourceLazyLIWaiters()
  if self.StreamingSourceLazyLIWaitingHandles == nil or nil == next(self.StreamingSourceLazyLIWaitingHandles) then
    self:RefreshStreamingSourceLazyLIRequestingState()
    return
  end
  local StreamingSourceManager = self:GetStreamingSourceManager()
  if nil == StreamingSourceManager then
    _SP.Logger.LogError("%s NotifyCompleted failed, SPStreamingSourceManager is nil", LAZY_LOG_TAG)
    return
  end
  for SubLevelID, WaitingHandles in pairs(self.StreamingSourceLazyLIWaitingHandles) do
    local LoadInstance = self:GetLoadInstanceByID(SubLevelID)
    if LoadInstance and LoadInstance.bIsLoaded then
      for HandleID, _ in pairs(WaitingHandles) do
        _SP.Logger.LogWithGFrameNumber("%s WaitComplete - HandleID:%d, SubLevelID:%d", LAZY_LOG_TAG, HandleID, SubLevelID)
        StreamingSourceManager:NotifyStreamingSourceLazyLICompleted(HandleID, SubLevelID)
      end
      self.StreamingSourceLazyLIWaitingHandles[SubLevelID] = nil
    end
  end
  self:RefreshStreamingSourceLazyLIRequestingState()
end

return s_CSM_WR_LevelStreamingManager
