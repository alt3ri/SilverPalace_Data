local PuzzleInstanceTemplate = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_Common_Puzzle_Instance")
local InteractingObjectResetReason = UE.EInteractingObjectResetReason
local PuzzleConfig = require("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle")
local TaskSystemConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")
local s_Common_PuzzleManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_Common_PuzzleManager.EPuzzlePersistState = {None = 0, Finish = 1}

function s_Common_PuzzleManager:OnConstruct()
  _SP.Logger.Log(string.format("[Puzzle] s_Common_PuzzleManager:OnConstruct, construct manager"))
  self.ObjectPool = {}
  self.InteractingSystem = nil
  self.PlayingTickHandle = nil
  self.PauseSyncQueue = {}
  self.PauseSyncTickHandle = nil
  self.OnCharacterTransformUpdateHandle = nil
  self.ActivePuzzles = {}
  self.CachedDynamicInstanceStateList = {}
  self.TaskPuzzleStateList = {}
  self.DynamicInstanceID2PuzzleID = {}
  self.DynamicPuzzleID2InstanceUID = {}
  self.CurrentPuzzleExternalStateList = {}
  self.DynamicPuzzleHoldOnEndList = {}
  self.OnInteractStateUpdateBindID = nil
  self.PendingFinishPuzzleIDByInstanceUID = {}
  self.CurrentPuzzleInstanceList = {}
  self.ChildPuzzleInstancesByInstanceUID = {}
  self.WidgetCompId2PuzzleObjectInfo = {}
  self.OnPuzzleStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPuzzleTriggerCustomEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPuzzlePauseEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPuzzleCustomReportDataEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPuzzleObjectStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HeadIconInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCInfo)
  self.bClearing = false
  self.bVisibilityConfigDirty = false
  self.bVisibilityPassPending = false
  self.GlobalDisableFlag = 0
  self.LoadPuzzleDataWaitingHandle = nil
  self.LoadingStateChangeEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPuzzleDataLoadingStateChange, self, self.OnLoadingStateChange)
  self.ConfigData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PuzzleSystemConfig)
  self.RuleConditionCountLimit = 100
  self.PuzzleSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPuzzleSystem.StaticClass())
  self.VisibilityTimer = nil
  self.CurrentScaleConfig = nil
  self.DynamicScaleEventHandle = nil
  self.VisibilityModule = nil
  self.VisibilityCoreTickHandle = nil
  self.PlayerLocationCache = UE.FVector()
end

function s_Common_PuzzleManager:GetInteractStateDataSystem()
  local MapExplorationManger = _SP.ModuleManager:GetSubModule("MapExplorationManger")
  if nil == MapExplorationManger then
    return nil
  end
  return MapExplorationManger:GetSubModuleSystem("InteractStateDataSystem")
end

function s_Common_PuzzleManager:OnInitialize(WaitingList)
  self:CreateObjectPool()
  local InteractStateDataSystem = self:GetInteractStateDataSystem()
  if nil ~= InteractStateDataSystem then
    self.OnInteractStateUpdateBindID = InteractStateDataSystem:RegisterOnInteractStateUpdate(self, self.OnInteractStateUpdate)
  else
    _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:OnInitialize, InteractStateDataSystem is nil")
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.PuzzleInstanceEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
    self.DynamicSystemNameIndex = UE.ESPLESystemType.PuzzleEditMode
    InstanceSystem:RegisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    self.DynamicInstanceStateChangeBindID = InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  if nil == self.OnWorldStateChangeHandle then
    self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  end
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    self.TransmitStartHandle = TransmitModule:RegisterOnTransmitStart(self, self.OnTransmitStart)
    self.TransmitFinishHandle = TransmitModule:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinish)
  end
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
  local NavigationModule = self:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    self.bNavPositionBind = NavigationModule:RegisterNavPositionHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.Puzzle, self, self.OnSetNavPosition)
    self.bNavHeadHideBind = NavigationModule:RegisterNavHeadHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.Puzzle, self, self.OnSetNavHeadHide)
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.PuzzleEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Puzzle, self, self.OnPuzzleEnableChanged)
  end
  local PuzzleSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPuzzleSystem.StaticClass())
  if PuzzleSystem then
    PuzzleSystem:LoadPuzzleSystemData(self.ParentSubModule.SubModuleConfig.PuzzleSystemConfigPath)
    self.LoadPuzzleDataWaitingHandle = WaitingList:RegisterWaitingList("s_Common_PuzzleManager:LoadPuzzleDataWaiting")
  end
  self.PuzzleFinishingTasksCompletedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPuzzleFinishingTasksCompleted, self, self.OnPuzzleFinishingTasksCompleted)
  self.PuzzlePhysicsSleepDataChangedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPuzzlePhysicsSleepDataChanged, self, self.OnPuzzlePhysicsSleepDataChanged)
  self.LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if not self.LocationPointModule then
    _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:OnInitialize, invalid LocationPointModule")
  end
  self.VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  self.VisibilityTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.VisibilityTimer:Bind(self, self.OnVisibilityCheckElapsed)
  self.VisibilityCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnVisibilityCoreTick)
  self.DynamicScaleEventHandle = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
end

function s_Common_PuzzleManager:OnClear()
  self.bClearing = true
  self.PauseSyncQueue = {}
  self:StopPauseSyncTick()
end

function s_Common_PuzzleManager:OnActive()
  self.bClearing = false
end

function s_Common_PuzzleManager:OnUnInitialize()
  _SP.Logger.Log(string.format("[Puzzle] s_Common_PuzzleManager:OnUnInitialize, uninitialize manager"))
  local InteractStateDataSystem = self:GetInteractStateDataSystem()
  if self.OnInteractStateUpdateBindID ~= nil and nil ~= InteractStateDataSystem then
    InteractStateDataSystem:UnRegisterOnInteractStateUpdate(self.OnInteractStateUpdateBindID)
  end
  self.OnInteractStateUpdateBindID = nil
  self.PendingFinishPuzzleIDByInstanceUID = {}
  if nil ~= self.DynamicScaleEventHandle then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleEventHandle)
    self.DynamicScaleEventHandle = nil
  end
  if nil ~= self.VisibilityCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.VisibilityCoreTickHandle)
    self.VisibilityCoreTickHandle = nil
  end
  if nil ~= self.VisibilityTimer then
    self.VisibilityTimer:UnBind()
    self.VisibilityTimer:Reset()
    self.VisibilityTimer = nil
  end
  self.CurrentScaleConfig = nil
  self.VisibilityModule = nil
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    if nil ~= self.InstanceStateChangeBindID then
      InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
      self.InstanceStateChangeBindID = nil
    end
    InstanceSystem:UnregisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    if nil ~= self.DynamicInstanceStateChangeBindID then
      InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
    end
    self.DynamicInstanceStateChangeBindID = nil
  end
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= self.OnTaskPersistentCreateBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
    end
    self.OnTaskPersistentCreateBindID = nil
    if nil ~= self.OnTaskPersistentDestroyBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
    end
    self.OnTaskPersistentDestroyBindID = nil
  end
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    if self.bNavPositionBind then
      NavigationModule:UnRegisterNavPositionHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.Puzzle)
      self.bNavPositionBind = nil
    end
    if self.bNavHeadHideBind then
      NavigationModule:UnRegisterNavHeadHandleDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.Puzzle)
      self.bNavHeadHideBind = nil
    end
  end
  if nil ~= self.PuzzleEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.PuzzleEnableHandle)
    self.PuzzleEnableHandle = nil
  end
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    if self.TransmitFinishHandle then
      TransmitModule:UnRegisterOnTransmitFinishWithData(self.TransmitFinishHandle)
      self.TransmitFinishHandle = nil
    end
    if self.TransmitStartHandle then
      TransmitModule:UnRegisterOnTransmitStart(self.TransmitStartHandle)
      self.TransmitStartHandle = nil
    end
  end
  self:DestroyAllPuzzleInstancesInternal()
  self.ActivePuzzles = nil
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
  self.InteractingSystem = nil
  self.LocationPointModule = nil
  self.CurrentPuzzleInstanceList = {}
  self.ChildPuzzleInstancesByInstanceUID = {}
  self.OnPuzzleStateChange = nil
  self.OnPuzzleTriggerCustomEvent = nil
  self.OnPuzzleObjectStateChange = nil
  self.CachedDynamicInstanceStateList = {}
  self.TaskPuzzleStateList = {}
  self.DynamicInstanceID2PuzzleID = {}
  self.DynamicPuzzleID2InstanceUID = {}
  self.CurrentPuzzleExternalStateList = {}
  self.DynamicPuzzleHoldOnEndList = {}
  self.OnPuzzleCustomReportDataEvent = nil
  if nil ~= self.PuzzleFinishingTasksCompletedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PuzzleFinishingTasksCompletedEventID)
    self.PuzzleFinishingTasksCompletedEventID = nil
  end
  if nil ~= self.PuzzlePhysicsSleepDataChangedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PuzzlePhysicsSleepDataChangedEventID)
    self.PuzzlePhysicsSleepDataChangedEventID = nil
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.LoadingStateChangeEventID)
  self.LoadingStateChangeEventID = nil
  if self.LoadPuzzleDataWaitingHandle then
    self.LoadPuzzleDataWaitingHandle:OnWaitingOver()
    self.LoadPuzzleDataWaitingHandle = nil
  end
  if nil ~= self.PlayingTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PlayingTickHandle)
    self.PlayingTickHandle = nil
  end
  self.PauseSyncQueue = {}
  self:StopPauseSyncTick()
  if nil ~= self.OnCharacterTransformUpdateHandle then
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule then
      WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
    end
    self.OnCharacterTransformUpdateHandle = nil
  end
end

function s_Common_PuzzleManager:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ObjectPoolSize do
    local Object = _SP.LuaClass(PuzzleInstanceTemplate).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_Common_PuzzleManager:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.LuaClass(PuzzleInstanceTemplate).New()
  end
end

function s_Common_PuzzleManager:ReturnLuaObjectToPool(Object)
  table.insert(self.ObjectPool, 1, Object)
end

function s_Common_PuzzleManager:OnLoadingStateChange()
  if self.LoadPuzzleDataWaitingHandle then
    self.LoadPuzzleDataWaitingHandle:OnWaitingOver()
    self.LoadPuzzleDataWaitingHandle = nil
  end
end

function s_Common_PuzzleManager:StartPuzzle(PuzzleID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil == PuzzleInstance then
    return false
  end
  local Result = PuzzleInstance:PrepareActive()
  if Result == self.ParentSubModule.SubModuleConfig.ActivationResult.Failed then
    PuzzleInstance:DeActive()
    return false
  end
  if not self.PlayingTickHandle then
    self.PlayingTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPlayingTick)
  end
  if Result == self.ParentSubModule.SubModuleConfig.ActivationResult.Ready then
    return self:StartPuzzleInternal(PuzzleID)
  end
  return true
end

function s_Common_PuzzleManager:ResetPuzzle(PuzzleID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil ~= PuzzleInstance then
    return PuzzleInstance:ResetPuzzleInstance(true, InteractingObjectResetReason.Manual)
  end
  return false
end

function s_Common_PuzzleManager:ResetCurrentPuzzle()
  local bAllReset = true
  for _, PuzzleInst in pairs(self.ActivePuzzles) do
    local bReset = PuzzleInst:ResetPuzzleInstance(true, InteractingObjectResetReason.Manual)
    bAllReset = bReset and bAllReset
  end
  return bAllReset
end

function s_Common_PuzzleManager:StartPuzzleInternal(PuzzleID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil == PuzzleInstance then
    return false
  end
  if PuzzleInstance:IsActive() then
    return true
  end
  local RuleConditionCount = 0
  for _, RulePuzzle in pairs(self.ParentSubModule.SubSystems.PuzzleRuleProcessor.RulePuzzles) do
    RuleConditionCount = RuleConditionCount + RulePuzzle:GetRuleConditionCount()
  end
  if RuleConditionCount > self.RuleConditionCountLimit then
    PuzzleInstance:DeActive()
    _SP.Logger.LogError("[Puzzle] activation condition limit exceeded, PuzzleID=%s", tostring(PuzzleID))
    return false
  end
  if not PuzzleInstance:Active() then
    PuzzleInstance:DeActive()
    return false
  end
  self.ActivePuzzles[PuzzleID] = PuzzleInstance
  if not self.OnCharacterTransformUpdateHandle then
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if nil ~= WorldRegionModule then
      self.OnCharacterTransformUpdateHandle = WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
    end
  end
  self:SetPuzzleExternalState(PuzzleID, self.ParentSubModule.SubModuleConfig.PuzzleState.Activate)
  return true
end

function s_Common_PuzzleManager:OnPlayingTick(DeltaTime)
  for PuzzleID, PuzzleInst in pairs(self.CurrentPuzzleInstanceList) do
    if PuzzleInst.bRequestedToActivate then
      local Result = PuzzleInst:PrepareActive()
      if Result == self.ParentSubModule.SubModuleConfig.ActivationResult.Ready then
        self:StartPuzzleInternal(PuzzleID)
      elseif Result == self.ParentSubModule.SubModuleConfig.ActivationResult.Failed then
        PuzzleInst:DeActive()
        _SP.Logger.LogError("[Puzzle] subtree activation failed, PuzzleID=%s", tostring(PuzzleID))
      end
    end
    if self.CurrentPuzzleInstanceList[PuzzleID] == PuzzleInst and PuzzleInst:HasRuntimeWork() then
      PuzzleInst:OnRuntimeTick(DeltaTime)
    end
  end
  self:StopPlayingMonitoringIfIdle()
end

function s_Common_PuzzleManager:OnCharacterTransformUpdate(InTransform)
  if not self.ActivePuzzles or next(self.ActivePuzzles) == nil then
    return
  end
  local OutOfBoundIds
  local PlayerLoc = InTransform.location
  self.PlayerLocationCache.X = PlayerLoc.x
  self.PlayerLocationCache.Y = PlayerLoc.y
  self.PlayerLocationCache.Z = PlayerLoc.z
  for PuzzleID, PuzzleInst in pairs(self.ActivePuzzles) do
    if PuzzleInst:IsActive() and not self:BoundaryCheck(PuzzleInst, self.PlayerLocationCache) then
      if nil == OutOfBoundIds then
        OutOfBoundIds = {}
      end
      table.insert(OutOfBoundIds, PuzzleID)
      _SP.Logger.LogFormat("[Puzzle] s_Common_PuzzleManager:OnCharacterTransformUpdate, out of bound: puzzle id:%d", PuzzleID)
    end
  end
  if OutOfBoundIds then
    for _, OutOfBoundPuzzleID in ipairs(OutOfBoundIds) do
      self:FinishPuzzle(OutOfBoundPuzzleID, false)
    end
  end
end

function s_Common_PuzzleManager:StopPuzzleRuntime(PuzzleInstance)
  if nil == PuzzleInstance then
    return
  end
  local PuzzleDataSystem = self.ParentSubModule.SubSystems.PuzzleDataSystem
  if PuzzleDataSystem then
    PuzzleDataSystem:StopPuzzle(PuzzleInstance.InstanceUID)
  end
  local PuzzlePostProcessSystem = self.ParentSubModule.SubSystems.PuzzlePostProcess
  if PuzzlePostProcessSystem then
    PuzzlePostProcessSystem:StopPostProcess(PuzzleInstance.InstanceUID)
  end
  local PuzzleRuleProcessor = self.ParentSubModule.SubSystems.PuzzleRuleProcessor
  if PuzzleRuleProcessor then
    PuzzleRuleProcessor:RemovePuzzle(PuzzleInstance)
    PuzzleRuleProcessor:ClearPuzzleRuntimeData(PuzzleInstance)
  end
  local PuzzleCommonFunc = self.ParentSubModule.SubSystems.PuzzleCommonFunc
  if PuzzleCommonFunc then
    PuzzleCommonFunc:End(PuzzleInstance)
  end
  PuzzleInstance:ResetCountDownTimer()
end

function s_Common_PuzzleManager:StartPuzzleRuntime(PuzzleInstance)
  local PuzzleRuleProcessor = self.ParentSubModule.SubSystems.PuzzleRuleProcessor
  PuzzleRuleProcessor:AddPuzzle(PuzzleInstance)
  self.ParentSubModule.SubSystems.PuzzleCommonFunc:Start(PuzzleInstance)
  self.PuzzleSystem:ResetPuzzleInstanceReportData(PuzzleInstance.PuzzleHandle)
  if self.bGlobalPaused == true then
    PuzzleInstance:PausePuzzle(PuzzleConfig.PauseReason.GlobalPause)
  end
end

function s_Common_PuzzleManager:IsPuzzleFinishing(InstanceUID, ExpectedPuzzle)
  local CurrentPuzzle = self:GetPuzzleInstanceInternal(InstanceUID)
  return nil ~= CurrentPuzzle and CurrentPuzzle == ExpectedPuzzle and not CurrentPuzzle.bRealDestroy and CurrentPuzzle.PuzzleState == self.ParentSubModule.SubModuleConfig.PuzzleStateType.Finishing
end

function s_Common_PuzzleManager:OnInteractStateUpdate(InteractiveData)
  local PuzzleInteractiveType = _SP.DataManager.DataEnumTypeConfig.InteractiveType.Puzzle
  if InteractiveData.type ~= PuzzleInteractiveType or InteractiveData.state ~= self.EPuzzlePersistState.Finish then
    return
  end
  local InstanceUID = self:BuildRootInstanceUIDInternal(InteractiveData.inst_id)
  local PuzzleID = self.PendingFinishPuzzleIDByInstanceUID[InstanceUID]
  local PuzzleInstance = self:GetPuzzleInstanceInternal(InstanceUID)
  if nil == PuzzleID or nil == PuzzleInstance or not self:IsPuzzleFinishing(InstanceUID, PuzzleInstance) then
    return
  end
  if PuzzleInstance.FinishContext.PersistRequested then
    self.PendingFinishPuzzleIDByInstanceUID[InstanceUID] = nil
    _SP.Logger.LogFormat("[Puzzle] persist confirmed, PuzzleID=%s, InstanceUID=%s", tostring(PuzzleID), tostring(InstanceUID))
  end
end

function s_Common_PuzzleManager:CompletePuzzleFinishing(CurrentPuzzle)
  local InstanceUID = CurrentPuzzle.InstanceUID
  if not self:IsPuzzleFinishing(InstanceUID, CurrentPuzzle) then
    return false
  end
  local Context = CurrentPuzzle.FinishContext
  if nil == Context or 0 ~= Context.Pending or CurrentPuzzle.bFinishingTasksCompleted ~= true then
    return false
  end
  local bResult = CurrentPuzzle.bPuzzleObjectsFinished
  local PuzzleID = CurrentPuzzle.PuzzleID
  if bResult and CurrentPuzzle:IsRootInstance() and CurrentPuzzle.SpawnType == PuzzleConfig.ESpawnType.Static then
    if not Context.PersistRequested then
      Context.PersistRequested = true
      self.PendingFinishPuzzleIDByInstanceUID[InstanceUID] = PuzzleID
      local bSent = self:SetPuzzlePersistState(InstanceUID, self.EPuzzlePersistState.Finish)
      if not self:IsPuzzleFinishing(InstanceUID, CurrentPuzzle) or CurrentPuzzle.FinishContext ~= Context then
        return false
      end
      if not bSent then
        Context.PersistFailed = true
        self.PendingFinishPuzzleIDByInstanceUID[InstanceUID] = nil
      end
    end
    if nil ~= self.PendingFinishPuzzleIDByInstanceUID[InstanceUID] then
      return false
    end
    bResult = not Context.PersistFailed
  end
  if not CurrentPuzzle:Finish(bResult) then
    return false
  end
  if CurrentPuzzle:IsRootInstance() and self:GetPuzzleInstanceInternal(InstanceUID) == CurrentPuzzle then
    self.ActivePuzzles[PuzzleID] = nil
    local ExternalState = self.ParentSubModule.SubModuleConfig.PuzzleState
    self:SetPuzzleExternalState(PuzzleID, bResult and ExternalState.FinishSuccess or ExternalState.FinishFailure)
  end
  return true
end

function s_Common_PuzzleManager:OnPuzzleFinishingTasksCompleted(InstanceUID)
  local CurrentPuzzle = self:GetPuzzleInstanceInternal(InstanceUID)
  if nil ~= CurrentPuzzle and self:IsPuzzleFinishing(InstanceUID, CurrentPuzzle) then
    CurrentPuzzle.bFinishingTasksCompleted = true
  end
end

function s_Common_PuzzleManager:OnPuzzlePhysicsSleepDataChanged(Handle)
  local bValid, Data = self.PuzzleSystem:ConsumePhysicsSleepData(Handle)
  if not bValid then
    return
  end
  local PuzzleInstance = self:GetPuzzleInstanceInternal(Data.PuzzleInstanceUID)
  local PuzzleObject = nil ~= PuzzleInstance and PuzzleInstance:FindPuzzleObjectByInteractingObjectInstanceID(Data.InteractingObjectUID) or nil
  local ObjectHandle = nil ~= PuzzleObject and PuzzleObject:GetHandle() or nil
  if nil == ObjectHandle then
    _SP.Logger.LogWarn("[Puzzle] OnPuzzlePhysicsSleepDataChanged target missing, Handle=%s, InstanceUID=%s, InteractingObjectUID=%s", tostring(Handle), tostring(Data.PuzzleInstanceUID), tostring(Data.InteractingObjectUID))
    return
  end
  ObjectHandle:SetDisablePhysicsSleep(Data.bDisablePhysicsSleep)
end

function s_Common_PuzzleManager:FinishPuzzle(PuzzleID, bResult)
  local CurrentPuzzle = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil == CurrentPuzzle or not CurrentPuzzle:IsActive() then
    return false
  end
  CurrentPuzzle:FinishDeferred(bResult)
  return true
end

function s_Common_PuzzleManager:FinishPuzzleInstance(CurrentPuzzle, bResult)
  local InstanceUID = CurrentPuzzle.InstanceUID
  if self:GetPuzzleInstanceInternal(InstanceUID) ~= CurrentPuzzle or not CurrentPuzzle:IsActive() then
    return false
  end
  if bResult then
    if not CurrentPuzzle:BeginFinishing() then
      return false
    end
    if CurrentPuzzle:IsRootInstance() then
      self:SetPuzzleExternalState(CurrentPuzzle.PuzzleID, self.ParentSubModule.SubModuleConfig.PuzzleState.Finishing)
    end
    return true
  end
  local PuzzleID = CurrentPuzzle.PuzzleID
  if not CurrentPuzzle:Finish(false) then
    return false
  end
  if CurrentPuzzle:IsRootInstance() and self:GetPuzzleInstanceInternal(InstanceUID) == CurrentPuzzle then
    self.ActivePuzzles[PuzzleID] = nil
    self:SetPuzzleExternalState(PuzzleID, self.ParentSubModule.SubModuleConfig.PuzzleState.FinishFailure)
  end
  return true
end

function s_Common_PuzzleManager:BeginNativeFinishing(PuzzleInstance)
  return self.PuzzleSystem:TryBeginPuzzleFinishing(PuzzleInstance.InstanceUID)
end

function s_Common_PuzzleManager:DestroyNativePuzzleInstance(PuzzleInstance)
  if PuzzleInstance.PuzzleHandle == nil then
    return
  end
  self.PuzzleSystem:DestroyPuzzleInstance(PuzzleInstance.PuzzleHandle)
end

function s_Common_PuzzleManager:CheckPuzzleObjectBoundaries(PuzzleInstance)
  local TopParentPuzzle = PuzzleInstance:GetParentPuzzle(true)
  for ObjectID, PuzzleObject in pairs(PuzzleInstance:GetPuzzleObjects()) do
    local Transform = PuzzleObject:GetTransform()
    if nil ~= Transform and not self:BoundaryCheck(TopParentPuzzle or PuzzleInstance, Transform.Translation) then
      PuzzleInstance:PuzzleObjectOutOfBoundary(ObjectID)
    end
  end
end

function s_Common_PuzzleManager:SetPuzzleInstanceTransform(PuzzleInstance, Transform)
  if PuzzleInstance.PuzzleHandle ~= nil and not self.PuzzleSystem:SetPuzzleInstanceTransform(PuzzleInstance.PuzzleHandle, Transform) then
    return false
  end
  PuzzleInstance:SetInstanceTransform(Transform.Translation, Transform.Rotation:ToRotator())
  return true
end

function s_Common_PuzzleManager:StopPlayingMonitoringIfIdle()
  for _, PuzzleInstance in pairs(self.CurrentPuzzleInstanceList) do
    if PuzzleInstance:HasRuntimeWork() then
      return
    end
  end
  if self.PlayingTickHandle ~= nil then
    _SP.Logger.LogFormat("[Puzzle] s_Common_PuzzleManager:StopPlayingMonitoringIfIdle, UnRegisterPlayingTick, CoreTickHandle=%d", self.PlayingTickHandle)
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PlayingTickHandle)
    self.PlayingTickHandle = nil
  end
  if nil ~= self.OnCharacterTransformUpdateHandle then
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule then
      WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
    end
    self.OnCharacterTransformUpdateHandle = nil
  end
end

function s_Common_PuzzleManager:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  local SwitchState = UE.ESPLEInstancesState
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  for _, id in pairs(InstanceIDs) do
    if InstanceState == SwitchState.Load then
      local InstanceUID = self:BuildRootInstanceUIDInternal(id)
      if nil ~= InstanceUID then
        local bIsFinish = self:GetPuzzlePersistState(InstanceUID) == s_Common_PuzzleManager.EPuzzlePersistState.Finish
        local InitializeState = bIsFinish and self.ParentSubModule.SubModuleConfig.PuzzleInitStateType.Finish or self.ParentSubModule.SubModuleConfig.PuzzleInitStateType.Initialize
        self:CreatePuzzleInstance(id, InitializeState, PuzzleConfig.ESpawnType.Static, InstanceUID)
      end
    elseif InstanceState == SwitchState.Active then
    elseif InstanceState == SwitchState.Deactive then
    elseif InstanceState == SwitchState.Unload then
      self:DestroyPuzzle(id)
    end
  end
end

function s_Common_PuzzleManager:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.DynamicSystemNameIndex then
    return
  end
  for _, InstanceID in pairs(InstanceIDs) do
    local PuzzleID = self.DynamicInstanceID2PuzzleID[InstanceID]
    self.CachedDynamicInstanceStateList[InstanceID] = InstanceState
    if nil ~= PuzzleID and nil ~= self.TaskPuzzleStateList[PuzzleID] then
      self:RefreshPuzzleInstanceDynamic(PuzzleID, InstanceID)
    end
  end
end

function s_Common_PuzzleManager:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  local PuzzleID = Data.TemplateID
  if nil == SystemType then
    return
  end
  if nil == Data.TaskID or nil == Data.TaskType or nil == Data.Index then
    _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:OnTaskPersistentCreate, invalid data, task id:%d, task type:%d, task index:%d", Data.TaskID or -1, Data.TaskType or -1, Data.Index or -1)
    return
  end
  local InstanceUID = self:BuildTaskInstanceUIDInternal(Data.TaskID, Data.TaskType, Data.Index)
  if nil == InstanceUID then
    return
  end
  local InstanceID = InstanceUID // 100
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.Puzzle and nil ~= PuzzleID then
    local ExistingInstanceUID = self.DynamicPuzzleID2InstanceUID[PuzzleID]
    if nil ~= ExistingInstanceUID and ExistingInstanceUID ~= InstanceUID then
      _SP.Logger.LogError("[Puzzle] OnTaskPersistentCreate, puzzle template already belongs to another task, PuzzleID=%s, ExistingInstanceUID=%s, InstanceUID=%s", tostring(PuzzleID), tostring(ExistingInstanceUID), tostring(InstanceUID))
      return
    end
    self.TaskPuzzleStateList[PuzzleID] = Data.StartState
    self.DynamicInstanceID2PuzzleID[InstanceID] = PuzzleID
    self.DynamicPuzzleID2InstanceUID[PuzzleID] = InstanceUID
    local HoldOnEnd = Data.HoldOnEnd and Data.HoldOnEnd[1] or 0
    self.DynamicPuzzleHoldOnEndList[PuzzleID] = 0 ~= HoldOnEnd
    self:RefreshPuzzleInstanceDynamic(PuzzleID, InstanceID)
  end
end

function s_Common_PuzzleManager:OnTaskPersistentDestroy(Data, DestroyReason)
  local SystemType = Data.SystemType
  local PuzzleID = Data.TemplateID
  if nil == SystemType then
    return
  end
  local InstanceUID = self:BuildTaskInstanceUIDInternal(Data.TaskID, Data.TaskType, Data.Index)
  if nil == InstanceUID then
    return
  end
  local InstanceID = InstanceUID // 100
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.Puzzle and nil ~= PuzzleID then
    if self.DynamicPuzzleID2InstanceUID[PuzzleID] ~= InstanceUID then
      return
    end
    if DestroyReason ~= TaskSystemConfig.DestroyTaskReason.DestroyAll then
      self:ClearPuzzlePersistState(InstanceUID)
    end
    self.TaskPuzzleStateList[PuzzleID] = nil
    if self.DynamicPuzzleHoldOnEndList[PuzzleID] == true then
    else
      self:RefreshPuzzleInstanceDynamic(PuzzleID, InstanceID)
    end
    self.DynamicInstanceID2PuzzleID[InstanceID] = nil
    if self.DynamicPuzzleID2InstanceUID[PuzzleID] == InstanceUID then
      self.DynamicPuzzleID2InstanceUID[PuzzleID] = nil
    end
    self.DynamicPuzzleHoldOnEndList[PuzzleID] = nil
  end
end

function s_Common_PuzzleManager:RefreshPuzzleInstanceDynamic(PuzzleID, InstanceID)
  local SwitchState = UE.ESPLEInstancesState
  local InstanceUID = self.DynamicPuzzleID2InstanceUID[PuzzleID]
  if nil == InstanceUID or InstanceUID // 100 ~= InstanceID then
    return
  end
  local StreamingState = self.CachedDynamicInstanceStateList[InstanceID]
  local TaskPuzzleState = self.TaskPuzzleStateList[PuzzleID]
  local bPersistedFinish = self:GetPuzzlePersistState(InstanceUID) == s_Common_PuzzleManager.EPuzzlePersistState.Finish
  local bShouldExist = nil ~= TaskPuzzleState and nil ~= StreamingState and StreamingState == SwitchState.Active
  local CurrentPuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil ~= CurrentPuzzleInstance and CurrentPuzzleInstance.InstanceUID ~= InstanceUID then
    self:DestroyPuzzle(PuzzleID)
    CurrentPuzzleInstance = nil
  end
  if nil ~= CurrentPuzzleInstance then
    if false == bShouldExist then
      self:DestroyPuzzle(PuzzleID)
    end
  elseif true == bShouldExist then
    local SpawnType = PuzzleConfig.ESpawnType.Dynamic
    if TaskPuzzleState == UE.ESPTaskPuzzleState.Completed or bPersistedFinish then
      self:CreatePuzzleInstance(PuzzleID, self.ParentSubModule.SubModuleConfig.PuzzleInitStateType.Finish, SpawnType, InstanceUID)
    else
      self:CreatePuzzleInstance(PuzzleID, self.ParentSubModule.SubModuleConfig.PuzzleInitStateType.Activate, SpawnType, InstanceUID)
    end
  end
  if bPersistedFinish then
    return
  end
  if nil ~= self.CurrentPuzzleInstanceList[PuzzleID] then
    if TaskPuzzleState == UE.ESPTaskPuzzleState.Idle then
      if nil ~= CurrentPuzzleInstance and CurrentPuzzleInstance.PuzzleState == self.ParentSubModule.SubModuleConfig.PuzzleStateType.Finish and not CurrentPuzzleInstance:Restart() then
        _SP.Logger.LogWarn("[Puzzle] dynamic restart rejected, InstanceUID=%s", tostring(CurrentPuzzleInstance.InstanceUID))
      end
    elseif TaskPuzzleState == UE.ESPTaskPuzzleState.Active then
      self:StartPuzzle(PuzzleID)
    elseif TaskPuzzleState == UE.ESPTaskPuzzleState.Completed then
      CurrentPuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
      if CurrentPuzzleInstance:IsActive() then
        self:FinishPuzzle(PuzzleID, true)
      end
    end
  end
end

function s_Common_PuzzleManager:BuildRootInstanceUIDInternal(InstanceID)
  if InstanceID <= 0 or InstanceID > math.maxinteger // 100 then
    _SP.Logger.LogError("[Puzzle] BuildRootInstanceUIDInternal, invalid or overflowing InstanceID=%s", tostring(InstanceID))
    return nil
  end
  return InstanceID * 100
end

function s_Common_PuzzleManager:BuildTaskInstanceUIDInternal(TaskID, TaskType, Index)
  TaskID = math.floor(tonumber(TaskID))
  TaskType = math.floor(tonumber(TaskType))
  Index = math.floor(tonumber(Index))
  if TaskID <= 0 or TaskType < 0 or TaskType > 99 or Index < 0 or Index > 99 then
    _SP.Logger.LogError("[Puzzle] BuildTaskInstanceUIDInternal, invalid task identity, TaskID=%s, TaskType=%s, Index=%s", tostring(TaskID), tostring(TaskType), tostring(Index))
    return nil
  end
  local TaskSuffix = TaskType * 100 + Index
  if TaskID > (math.maxinteger // 100 - TaskSuffix) // 10000 then
    _SP.Logger.LogError("[Puzzle] BuildTaskInstanceUIDInternal, UID overflow, TaskID=%s, TaskType=%s, Index=%s", tostring(TaskID), tostring(TaskType), tostring(Index))
    return nil
  end
  return self:BuildRootInstanceUIDInternal(TaskID * 10000 + TaskSuffix)
end

function s_Common_PuzzleManager:BuildChildInstanceUIDInternal(ParentInstanceUID, PuzzleObjectID)
  if PuzzleObjectID < 1 or PuzzleObjectID > 99 then
    _SP.Logger.LogError("[Puzzle] BuildChildInstanceUIDInternal, invalid PuzzleObjectID=%s", tostring(PuzzleObjectID))
    return nil
  end
  if ParentInstanceUID > (math.maxinteger - PuzzleObjectID) // 100 then
    _SP.Logger.LogError("[Puzzle] BuildChildInstanceUIDInternal, UID overflow, ParentUID=%s, PuzzleObjectID=%s", tostring(ParentInstanceUID), tostring(PuzzleObjectID))
    return nil
  end
  return ParentInstanceUID * 100 + PuzzleObjectID
end

function s_Common_PuzzleManager:GetPuzzleInstanceInternal(InstanceUID)
  return self.ChildPuzzleInstancesByInstanceUID[InstanceUID]
end

function s_Common_PuzzleManager:HasAncestorPuzzleIDInternal(ParentInstanceUID, PuzzleID)
  local Current = self:GetPuzzleInstanceInternal(ParentInstanceUID)
  local Visited = {}
  local MaxDepth = self.ParentSubModule.SubModuleConfig.MaxNestedPuzzleDepth
  for _ = 1, MaxDepth + 1 do
    if nil == Current or Visited[Current] then
      return false, false
    end
    Visited[Current] = true
    if Current.PuzzleID == PuzzleID then
      return true, true
    end
    local ChildObject = Current.ChildObject
    if nil == ChildObject then
      return false, true
    end
    Current = ChildObject.Owner
  end
  return false, false
end

function s_Common_PuzzleManager:DestroyPuzzleInstanceInternal(InstanceUID, ExpectedSerialNumber)
  local PuzzleInstance = self.ChildPuzzleInstancesByInstanceUID[InstanceUID]
  if nil == PuzzleInstance then
    return false
  end
  if nil ~= ExpectedSerialNumber and PuzzleInstance.SerialNumber ~= ExpectedSerialNumber then
    return false
  end
  self:FinishPuzzleInstance(PuzzleInstance, false)
  if self:IsDetachedDestroyEnabled() == false then
    self:DetachPuzzleInstanceRegistrations(PuzzleInstance)
    PuzzleInstance:Uninitialize()
    self:ReturnLuaObjectToPool(PuzzleInstance)
    self:StopPlayingMonitoringIfIdle()
    return true
  end
  self:DetachPuzzleInstanceRegistrations(PuzzleInstance)
  PuzzleInstance:UninitializeDetached()
  self:DestroyNativePuzzleInstance(PuzzleInstance)
  self:EnqueueDyingInstance(PuzzleInstance)
  return true
end

function s_Common_PuzzleManager:DetachPuzzleInstanceRegistrations(PuzzleInstance)
  local InstanceUID = PuzzleInstance.InstanceUID
  if nil ~= InstanceUID then
    if self.ChildPuzzleInstancesByInstanceUID[InstanceUID] == PuzzleInstance then
      self.ChildPuzzleInstancesByInstanceUID[InstanceUID] = nil
    end
    self.PendingFinishPuzzleIDByInstanceUID[InstanceUID] = nil
  end
  if not PuzzleInstance:IsRootInstance() then
    return
  end
  local PuzzleID = PuzzleInstance.PuzzleID
  if nil == PuzzleID then
    return
  end
  local bWasCurrent = self.CurrentPuzzleInstanceList[PuzzleID] == PuzzleInstance
  if self.ActivePuzzles[PuzzleID] == PuzzleInstance then
    self.ActivePuzzles[PuzzleID] = nil
  end
  if bWasCurrent then
    self.CurrentPuzzleInstanceList[PuzzleID] = nil
    self.CurrentPuzzleExternalStateList[PuzzleID] = nil
  end
end

function s_Common_PuzzleManager:IsDetachedDestroyEnabled()
  if self.bDetachedDestroyEnabled == nil then
    self.bDetachedDestroyEnabled = self.ParentSubModule.SubModuleConfig.EnableDetachedDestroy ~= false
  end
  return self.bDetachedDestroyEnabled
end

function s_Common_PuzzleManager:GetMaxDestroyInteractingObjectPerFrame()
  local RawValue = self.ParentSubModule.SubModuleConfig.MaxDestroyInteractingObjectPerFrame
  if type(RawValue) ~= "number" or RawValue <= 0 then
    if self.bDestroyBudgetWarned ~= true then
      self.bDestroyBudgetWarned = true
      _SP.Logger.LogWarn(string.format("[PuzzleDestroy] CONFIG_INVALID MaxDestroyInteractingObjectPerFrame=%s, fallback to one-shot destroy", tostring(RawValue)))
    end
    return 0
  end
  return math.floor(RawValue)
end

function s_Common_PuzzleManager:EnqueueDyingInstance(PuzzleInstance)
  local LoadingSystem = self.ParentSubModule.SubSystems.PuzzleLoadingSystem
  if nil ~= LoadingSystem and nil ~= LoadingSystem.EnqueueDyingInstance then
    LoadingSystem:EnqueueDyingInstance(PuzzleInstance)
    return
  end
  _SP.Logger.LogWarn("[PuzzleDestroy] NO_CARRIER, fallback to one-shot destroy")
  while PuzzleInstance:UninitializeNextObject() do
  end
  self:FinishDyingInstance(PuzzleInstance)
end

function s_Common_PuzzleManager:FinishDyingInstance(PuzzleInstance)
  PuzzleInstance:UninitializeTail()
  self:ReturnLuaObjectToPool(PuzzleInstance)
  self:StopPlayingMonitoringIfIdle()
end

function s_Common_PuzzleManager:CreateChildPuzzleInternal(ParentInstance, ChildObject)
  local ParentUID = ParentInstance.InstanceUID
  local ParentDepth = ParentInstance.NestedDepth or 0
  local MaxDepth = self.ParentSubModule.SubModuleConfig.MaxNestedPuzzleDepth or 3
  local ChildPuzzleID = ChildObject.ChildPuzzleID
  if MaxDepth < ParentDepth + 1 then
    _SP.Logger.LogError("[Puzzle] CreateChildPuzzleInternal depth exceeded, ParentUID=%s, ChildPuzzleID=%s, Depth=%s", tostring(ParentUID), tostring(ChildPuzzleID), tostring(ParentDepth + 1))
    return nil
  end
  local bHasAncestor, bValidParentChain = self:HasAncestorPuzzleIDInternal(ParentUID, ChildPuzzleID)
  if not bValidParentChain then
    _SP.Logger.LogError("[Puzzle] CreateChildPuzzleInternal invalid parent chain, ParentUID=%s, ChildPuzzleID=%s", tostring(ParentUID), tostring(ChildPuzzleID))
    return nil
  end
  if bHasAncestor then
    _SP.Logger.LogError("[Puzzle] CreateChildPuzzleInternal ancestor cycle, ParentUID=%s, ChildPuzzleID=%s", tostring(ParentUID), tostring(ChildPuzzleID))
    return nil
  end
  local ChildUID = self:BuildChildInstanceUIDInternal(ParentUID, ChildObject:GetObjectID())
  if nil == ChildUID then
    return nil
  end
  if nil ~= self.ChildPuzzleInstancesByInstanceUID[ChildUID] then
    _SP.Logger.LogError("[Puzzle] CreateChildPuzzleInternal, duplicate InstanceUID=%s", tostring(ChildUID))
    return nil
  end
  local ChildInstance = self:GetLuaObjectFromPool()
  self.ChildPuzzleInstancesByInstanceUID[ChildUID] = ChildInstance
  ChildObject.ChildInstance = ChildInstance
  local LocationUE = ChildObject:GetChildInstanceLocationUE()
  local RotationUE = ChildObject:GetChildInstanceRotationUE()
  local DataReadyDelegate = _SP.DeclarationUtil.LuaDelegate()
  DataReadyDelegate:Bind(ChildObject, ChildObject.OnChildDataReady, ChildObject.LoadCompletion)
  local FinishDelegate = _SP.DeclarationUtil.LuaDelegate()
  FinishDelegate:Bind(ChildObject, ChildObject.OnChildFinished)
  local InitOptions = {
    InstanceUID = ChildUID,
    ChildObject = ChildObject,
    NestedDepth = ParentDepth + 1,
    LocationUE = LocationUE,
    RotationUE = RotationUE,
    InvRotationUE = RotationUE * -1,
    bRequestedToActivate = ParentInstance.bRequestedToActivate == true,
    DataReadyDelegate = DataReadyDelegate,
    FinishDelegate = FinishDelegate
  }
  local bInitialized = ChildInstance:Initialize(ChildPuzzleID, ParentInstance.PuzzleInitState, ParentInstance.SpawnType, InitOptions)
  if true ~= bInitialized then
    DataReadyDelegate:UnBind()
    self.ChildPuzzleInstancesByInstanceUID[ChildUID] = nil
    ChildObject.ChildInstance = nil
    ChildInstance:Uninitialize(true)
    self:ReturnLuaObjectToPool(ChildInstance)
    return nil
  end
  self.ParentSubModule.SubSystems.PuzzleLoadingSystem:LoadPuzzle(ChildInstance)
  return ChildInstance
end

function s_Common_PuzzleManager:CreatePuzzleInstance(PuzzleID, InPuzzleInitState, InSpawnType, InInstanceUID)
  if self.bClearing then
    _SP.Logger.LogError("[PuzzleLoading] create rejected during clear, PuzzleID=%s", tostring(PuzzleID))
    return false
  end
  if nil == InPuzzleInitState then
    InPuzzleInitState = self.ParentSubModule.SubModuleConfig.PuzzleInitStateType.Initialize
  end
  if nil == InSpawnType then
    InSpawnType = PuzzleConfig.ESpawnType.Always
  end
  local RootUID = InInstanceUID or self:BuildRootInstanceUIDInternal(PuzzleID)
  if nil == RootUID then
    return false
  end
  if nil ~= self.CurrentPuzzleInstanceList[PuzzleID] then
    if self.CurrentPuzzleInstanceList[PuzzleID].SpawnType ~= InSpawnType then
      _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:CreatePuzzleInstance, different spawn type, now:%s", tostring(InSpawnType))
    end
    return
  end
  if nil ~= self.ChildPuzzleInstancesByInstanceUID[RootUID] then
    _SP.Logger.LogError("[Puzzle] CreatePuzzleInstance, duplicate root InstanceUID=%s, PuzzleID=%s", tostring(RootUID), tostring(PuzzleID))
    return false
  end
  local PuzzleInstance = self:GetLuaObjectFromPool()
  self.CurrentPuzzleInstanceList[PuzzleID] = PuzzleInstance
  self.ChildPuzzleInstancesByInstanceUID[RootUID] = PuzzleInstance
  local bInitialized = PuzzleInstance:Initialize(PuzzleID, InPuzzleInitState, InSpawnType, {InstanceUID = RootUID})
  if true ~= bInitialized then
    self.CurrentPuzzleInstanceList[PuzzleID] = nil
    self.ChildPuzzleInstancesByInstanceUID[RootUID] = nil
    PuzzleInstance:Uninitialize(true)
    self:ReturnLuaObjectToPool(PuzzleInstance)
    return false
  end
  self.ParentSubModule.SubSystems.PuzzleLoadingSystem:LoadPuzzle(PuzzleInstance)
  if InPuzzleInitState == self.ParentSubModule.SubModuleConfig.PuzzleInitStateType.Finish and self.CurrentPuzzleInstanceList[PuzzleID] == PuzzleInstance then
    self:SetPuzzleExternalState(PuzzleID, self.ParentSubModule.SubModuleConfig.PuzzleState.FinishSuccess)
  end
  self:LogDetachedDestroyOverlap(PuzzleID, PuzzleInstance)
  return true
end

function s_Common_PuzzleManager:LogDetachedDestroyOverlap(PuzzleID, PuzzleInstance)
  local LoadingSystem = self.ParentSubModule.SubSystems.PuzzleLoadingSystem
  if nil == LoadingSystem or nil == LoadingSystem.FindDyingEntryByInstanceUID then
    return
  end
  local OldEntry = LoadingSystem:FindDyingEntryByInstanceUID(PuzzleInstance.InstanceUID)
  if nil == OldEntry then
    return
  end
  local CurrentFrame = 0
  if nil ~= _SP.GEnv and nil ~= _SP.GEnv.GameFrameNumber then
    CurrentFrame = _SP.GEnv.GameFrameNumber
  end
  _SP.Logger.LogWarn(string.format("[PuzzleDestroy] OVERLAP PuzzleID=%s InstanceUID=%s oldSerial=%s oldQueuedFrame=%s oldAliveFrames=%s newSerial=%s newFrame=%s dyingDepth=%s", tostring(PuzzleID), tostring(PuzzleInstance.InstanceUID), tostring(OldEntry.SerialNumber), tostring(OldEntry.QueuedFrame), tostring(CurrentFrame - (OldEntry.QueuedFrame or CurrentFrame)), tostring(PuzzleInstance.SerialNumber), tostring(CurrentFrame), tostring(#LoadingSystem.DyingQueue)))
end

function s_Common_PuzzleManager:GetPuzzleInstance(PuzzleID)
  return self.CurrentPuzzleInstanceList[PuzzleID]
end

function s_Common_PuzzleManager:GetPuzzleObjectCurrentState(PuzzleID, PuzzleObjectID)
  local PuzzleInstance = self:GetPuzzleInstance(PuzzleID)
  if nil == PuzzleInstance or nil == PuzzleInstance.PuzzleObjects then
    return nil
  end
  local PuzzleObject = PuzzleInstance.PuzzleObjects[PuzzleObjectID]
  if nil == PuzzleObject then
    return nil
  end
  return PuzzleObject:GetState()
end

function s_Common_PuzzleManager:GetPuzzleInstanceContainer(PuzzleInstance)
  if PuzzleInstance.PuzzleHandle ~= nil then
    if nil == self.PuzzleSystem then
      _SP.Logger.LogError("[Puzzle] missing native PuzzleSystem, InstanceUID=%s", tostring(PuzzleInstance.InstanceUID))
      return nil
    end
    return self.PuzzleSystem:GetPuzzleContainer(PuzzleInstance.PuzzleHandle)
  end
  return nil
end

function s_Common_PuzzleManager:RegisterNativePuzzleObject(PuzzleInstance, InteractingObjectInstanceID, ObjectID)
  if self.PuzzleSystem == nil or nil == PuzzleInstance.PuzzleHandle then
    _SP.Logger.LogError("[PuzzleLoading] invalid native registration, InstanceUID=%s, ObjectID=%s", tostring(PuzzleInstance.InstanceUID), tostring(ObjectID))
    return false
  end
  self.PuzzleSystem:AddPuzzleObject(PuzzleInstance.PuzzleHandle, InteractingObjectInstanceID, ObjectID)
  return true
end

function s_Common_PuzzleManager:RealCreatePuzzleInstanceInternal(InstanceUID, PuzzleAsset)
  local PuzzleInst = self:GetPuzzleInstanceInternal(InstanceUID)
  PuzzleAsset = PuzzleAsset or PuzzleInst:GetPuzzleContainer()
  if nil == PuzzleAsset or nil == self.PuzzleSystem then
    _SP.Logger.LogError("[PuzzleLoading] invalid native instance creation, InstanceUID=%s", tostring(InstanceUID))
    return false
  end
  local InstanceTransform = PuzzleInst:GetInstanceTransform()
  local BlackboardOverride
  local ChildObject = PuzzleInst.ChildObject
  if nil ~= ChildObject then
    BlackboardOverride = ChildObject:GetBlackboardOverride()
  end
  local bSuccess, PuzzleHandle = self.PuzzleSystem:CreatePuzzleInstance(PuzzleAsset, InstanceUID, InstanceTransform, BlackboardOverride)
  if not bSuccess or nil == PuzzleHandle then
    _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:RealCreatePuzzleInstanceInternal, create failed, InstanceUID=%s", tostring(InstanceUID))
    return false
  end
  PuzzleInst.PuzzleHandle = PuzzleHandle
  if PuzzleInst.PuzzleInitState ~= self.ParentSubModule.SubModuleConfig.PuzzleInitStateType.Finish and PuzzleInst:IsRootInstance() then
    self:SetPuzzleExternalState(PuzzleInst.PuzzleID, self.ParentSubModule.SubModuleConfig.PuzzleState.Create)
  else
  end
  return true
end

function s_Common_PuzzleManager:GetPuzzleObjectByInteractingObjectInstanceID(InteractingObjectInstanceID)
  for _, PuzzleInstance in pairs(self.ChildPuzzleInstancesByInstanceUID) do
    local PuzzleObject = PuzzleInstance:FindPuzzleObjectByInteractingObjectInstanceID(InteractingObjectInstanceID)
    if nil ~= PuzzleObject then
      return PuzzleObject
    end
  end
  return nil
end

function s_Common_PuzzleManager:DestroyPuzzle(PuzzleID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil ~= PuzzleInstance then
    self.ParentSubModule.SubSystems.PuzzleLoadingSystem:RequestDestroy(PuzzleInstance.InstanceUID)
  end
  self:StopPlayingMonitoringIfIdle()
end

function s_Common_PuzzleManager:DestroyAllPuzzleInstancesInternal()
  local InstanceUIDs = {}
  for InstanceUID in pairs(self.ChildPuzzleInstancesByInstanceUID) do
    InstanceUIDs[#InstanceUIDs + 1] = InstanceUID
  end
  for _, InstanceUID in ipairs(InstanceUIDs) do
    self:DestroyPuzzleInstanceInternal(InstanceUID)
  end
  local LoadingSystem = self.ParentSubModule.SubSystems.PuzzleLoadingSystem
  if nil ~= LoadingSystem and nil ~= LoadingSystem.ForceFlushDyingQueue then
    LoadingSystem:ForceFlushDyingQueue()
  end
  self:StopPlayingMonitoringIfIdle()
end

function s_Common_PuzzleManager:OnWorldStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Normal then
    self:RemovePuzzleDisableFlag(UE.ESPPuzzleDisableReason.Fighting)
  elseif ToWorldState.EWS == UE.EWorldState.EWS_PreFight then
    self:AddPuzzleDisableFlag(UE.ESPPuzzleDisableReason.Fighting)
    for PuzzleID, PuzzleInst in pairs(self.ActivePuzzles) do
      local bReset = PuzzleInst:ResetPuzzleInstance(true, InteractingObjectResetReason.ObjectOutOfBoundary)
    end
  elseif ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self:PauseAllPuzzle(PuzzleConfig.PauseReason.Dialogue)
  end
  if FromWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self:ResumeAllPuzzle(PuzzleConfig.PauseReason.Dialogue)
  end
end

function s_Common_PuzzleManager:AddPuzzleDisableFlag(InFlag)
  if nil == InFlag or 0 == InFlag then
    return
  end
  local OldFlag = self.GlobalDisableFlag
  self.GlobalDisableFlag = self.GlobalDisableFlag | InFlag
  if 0 == OldFlag and 0 ~= self.GlobalDisableFlag then
    self:UpdatePuzzleDisable(self.GlobalDisableFlag)
  end
end

function s_Common_PuzzleManager:RemovePuzzleDisableFlag(InFlag)
  if nil == InFlag or 0 == InFlag then
    return
  end
  local OldFlag = self.GlobalDisableFlag
  self.GlobalDisableFlag = self.GlobalDisableFlag & ~InFlag
  _SP.Logger.Log(string.format("[Puzzle] s_Common_PuzzleManager:RemovePuzzleDisableFlag, Flag=%d, OldFlag=%d, NewFlag=%d", InFlag, OldFlag, self.GlobalDisableFlag))
  if 0 ~= OldFlag and 0 == self.GlobalDisableFlag then
    self:UpdatePuzzleDisable(self.GlobalDisableFlag)
  end
end

function s_Common_PuzzleManager:HasPuzzleDisableFlag(InFlag)
  if nil == InFlag or 0 == InFlag then
    return false
  end
  return 0 ~= self.GlobalDisableFlag & InFlag
end

function s_Common_PuzzleManager:IsPuzzleDisabled()
  return 0 ~= self.GlobalDisableFlag
end

function s_Common_PuzzleManager:UpdatePuzzleDisable()
  for _, PuzzleInstance in pairs(self.ChildPuzzleInstancesByInstanceUID) do
    PuzzleInstance:UpdatePuzzleDisable(self.GlobalDisableFlag)
  end
end

function s_Common_PuzzleManager:OnDynamicScaleChange()
  self.bVisibilityConfigDirty = true
end

function s_Common_PuzzleManager:OnVisibilityCheckElapsed()
  self.bVisibilityPassPending = true
end

function s_Common_PuzzleManager:RefreshVisibilityConfig()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local Config = self.ParentSubModule.SubModuleConfig.PuzzleVisibilityConfig
  local LevelConfig
  local PlatformConfig = Config[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
  end
  if nil == LevelConfig then
    LevelConfig = Config[-1]
  end
  self.CurrentScaleConfig = LevelConfig
  if nil ~= self.VisibilityTimer then
    self.VisibilityTimer:Start(true, LevelConfig.CheckInterval)
  end
  self.bVisibilityPassPending = true
end

function s_Common_PuzzleManager:OnVisibilityCoreTick(DeltaTime)
  if self.bClearing then
    return
  end
  if self.bVisibilityConfigDirty then
    self.bVisibilityConfigDirty = false
    self:RefreshVisibilityConfig()
  end
  if self.VisibilityTimer ~= nil then
    self.VisibilityTimer:TickEvent(DeltaTime)
  end
  if self.bVisibilityPassPending then
    self.bVisibilityPassPending = false
    self:RunVisibilityPass()
  end
end

function s_Common_PuzzleManager:IsPuzzleLocationVisible(PuzzleInstance)
  if self.VisibilityModule == nil or nil == self.CurrentScaleConfig then
    if self.VisibilityModule == nil then
      _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:IsPuzzleLocationVisible, invalid VisibilityModule")
    end
    return true
  end
  local PuzzleID = PuzzleInstance:IsRootInstance() and PuzzleInstance.PuzzleID or PuzzleInstance.InstanceUID
  local PuzzleObjectLocation = PuzzleInstance:GetFirstPuzzleObjectLocation()
  if nil == PuzzleObjectLocation then
    return true
  end
  local IsVisibility = self.VisibilityModule:CheckStaticObjectVisibility(PuzzleID, self.SystemNameIndex, PuzzleObjectLocation.x, PuzzleObjectLocation.y, PuzzleObjectLocation.z, self.CurrentScaleConfig.VisibleDistance)
  return IsVisibility
end

function s_Common_PuzzleManager:RunVisibilityPass()
  if self.VisibilityModule == nil or nil == self.CurrentScaleConfig then
    return
  end
  for _, PuzzleInstance in pairs(self.ChildPuzzleInstancesByInstanceUID) do
    if PuzzleInstance.PuzzleInstanceLocationUE and PuzzleInstance.PuzzleState ~= PuzzleConfig.PuzzleStateType.Playing and PuzzleInstance.SpawnType ~= PuzzleConfig.ESpawnType.Always and (PuzzleInstance.PuzzleState ~= PuzzleConfig.PuzzleStateType.DataReady or PuzzleInstance:IsRootInstance()) then
      local IsVisible = self:IsPuzzleLocationVisible(PuzzleInstance)
      if PuzzleInstance.PuzzleState == PuzzleConfig.PuzzleStateType.DataReady then
        if IsVisible then
          self.ParentSubModule.SubSystems.PuzzleLoadingSystem:RequestVisibilityWake(PuzzleInstance)
        end
      elseif PuzzleInstance:IsPuzzleObjectsReady() then
        PuzzleInstance:SetHideByVisibility(not IsVisible)
      end
    end
  end
end

function s_Common_PuzzleManager:GetMaxPauseSyncPuzzlePerFrame()
  local MaxCount = self.ParentSubModule.SubModuleConfig.MaxPauseSyncPuzzlePerFrame
  if nil == MaxCount or MaxCount <= 0 then
    return 0
  end
  return math.floor(MaxCount)
end

function s_Common_PuzzleManager:CalcPauseSyncDistSq(PuzzleInstance)
  local ObjectLocation = PuzzleInstance:GetFirstPuzzleObjectLocation()
  if nil == ObjectLocation then
    return math.huge
  end
  local PlayerLocation = self.PlayerLocationCache
  local DeltaX = ObjectLocation.x - PlayerLocation.X
  local DeltaY = ObjectLocation.y - PlayerLocation.Y
  local DeltaZ = ObjectLocation.z - PlayerLocation.Z
  return DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
end

function s_Common_PuzzleManager:EnqueuePauseSync(PuzzleInstance)
  self.PauseSyncQueue[#self.PauseSyncQueue + 1] = {
    Instance = PuzzleInstance,
    InstanceUID = PuzzleInstance.InstanceUID,
    SerialNumber = PuzzleInstance.SerialNumber,
    DistSq = self:CalcPauseSyncDistSq(PuzzleInstance)
  }
  self:EnsurePauseSyncTick()
end

function s_Common_PuzzleManager:EnsurePauseSyncTick()
  if self.PauseSyncTickHandle ~= nil then
    return
  end
  self.PauseSyncTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPauseSyncTick)
end

function s_Common_PuzzleManager:StopPauseSyncTick()
  if self.PauseSyncTickHandle == nil then
    return
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PauseSyncTickHandle)
  self.PauseSyncTickHandle = nil
end

local function ComparePauseSyncEntryDist(EntryA, EntryB)
  return EntryA.DistSq < EntryB.DistSq
end

function s_Common_PuzzleManager:RebuildPauseSyncQueue()
  local Entries = {}
  for _, PuzzleInstance in pairs(self.ChildPuzzleInstancesByInstanceUID) do
    if PuzzleInstance.PauseReasons ~= PuzzleInstance.ObjectsPauseReason then
      local PuzzleObjects = PuzzleInstance.PuzzleObjects
      if nil ~= PuzzleObjects then
        if nil == next(PuzzleObjects) then
          PuzzleInstance:SyncPauseToObjects()
        else
          Entries[#Entries + 1] = {
            Instance = PuzzleInstance,
            InstanceUID = PuzzleInstance.InstanceUID,
            SerialNumber = PuzzleInstance.SerialNumber,
            DistSq = self:CalcPauseSyncDistSq(PuzzleInstance)
          }
        end
      end
    end
  end
  table.sort(Entries, ComparePauseSyncEntryDist)
  self.PauseSyncQueue = Entries
  if #Entries > 0 then
    self:EnsurePauseSyncTick()
  else
    self:StopPauseSyncTick()
  end
end

function s_Common_PuzzleManager:OnPauseSyncTick()
  local Queue = self.PauseSyncQueue
  local Budget = self:GetMaxPauseSyncPuzzlePerFrame()
  local ProcessedCount = 0
  if Budget <= 0 then
    while #Queue > 0 do
      self:DrainPauseSyncEntry(table.remove(Queue, 1))
    end
    self:StopPauseSyncTick()
    return
  end
  while Budget > ProcessedCount and #Queue > 0 do
    self:DrainPauseSyncEntry(table.remove(Queue, 1))
    ProcessedCount = ProcessedCount + 1
  end
  if 0 == #Queue then
    self:StopPauseSyncTick()
  end
end

function s_Common_PuzzleManager:DrainPauseSyncEntry(Entry)
  local PuzzleInstance = Entry.Instance
  Entry.Instance = nil
  if nil ~= PuzzleInstance and PuzzleInstance.SerialNumber == Entry.SerialNumber then
    PuzzleInstance:SyncPauseToObjects()
  end
end

function s_Common_PuzzleManager:PauseAllPuzzle(PauseReason)
  PauseReason = PauseReason or PuzzleConfig.PauseReason.Gameplay
  for _, PuzzleInstance in pairs(self.CurrentPuzzleInstanceList) do
    PuzzleInstance:MarkPauseBits(PauseReason)
  end
  self:RebuildPauseSyncQueue()
end

function s_Common_PuzzleManager:ResumeAllPuzzle(PauseReason)
  PauseReason = PauseReason or PuzzleConfig.PauseReason.Gameplay
  for _, PuzzleInstance in pairs(self.CurrentPuzzleInstanceList) do
    PuzzleInstance:MarkResumeBits(PauseReason)
  end
  self:RebuildPauseSyncQueue()
end

function s_Common_PuzzleManager:PausePuzzle(InPuzzleInstance, PauseReason)
  PauseReason = PauseReason or PuzzleConfig.PauseReason.Gameplay
  return InPuzzleInstance:PausePuzzle(PauseReason)
end

function s_Common_PuzzleManager:ResumePuzzle(InPuzzleInstance, PauseReason)
  PauseReason = PauseReason or PuzzleConfig.PauseReason.Gameplay
  return InPuzzleInstance:ResumePuzzle(PauseReason)
end

function s_Common_PuzzleManager:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
  if bIsPause then
    self:PauseAllPuzzle(PuzzleConfig.PauseReason.GlobalPause)
    if self.PlayingTickHandle ~= nil then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PlayingTickHandle)
      self.PlayingTickHandle = nil
    end
    if nil ~= self.VisibilityCoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.VisibilityCoreTickHandle)
      self.VisibilityCoreTickHandle = nil
    end
  else
    self:ResumeAllPuzzle(PuzzleConfig.PauseReason.GlobalPause)
    if self.PlayingTickHandle == nil then
      self.PlayingTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPlayingTick)
    end
    if nil == self.VisibilityCoreTickHandle then
      self.VisibilityCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnVisibilityCoreTick)
    end
  end
  if nil ~= self.PuzzleSystem then
    self.PuzzleSystem:SetTickEnabled(not bIsPause)
  end
end

function s_Common_PuzzleManager:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_Common_PuzzleManager:BroadcastCustomEvent(EventName, EventParam, PuzzleInstance, InteractingObject)
  local Handle = InteractingObject:GetHandle()
  if nil ~= Handle then
    self.OnPuzzleTriggerCustomEvent:Broadcast(EventName, EventParam, PuzzleInstance, Handle)
  end
end

function s_Common_PuzzleManager:AddInstanceObjectByWidgetCompID(InWidgetCompID, PuzzleObject)
  self.WidgetCompId2PuzzleObjectInfo[InWidgetCompID] = PuzzleObject
  return true
end

function s_Common_PuzzleManager:RemoveInstanceBySceneWidgetCompID(InSceneWidgetCompID)
  self.WidgetCompId2PuzzleObjectInfo[InSceneWidgetCompID] = nil
end

function s_Common_PuzzleManager:GetPuzzleObjectByWidgetCompID(InSceneWidgetCompID)
  return self.WidgetCompId2PuzzleObjectInfo[InSceneWidgetCompID]
end

function s_Common_PuzzleManager:GetHeadIconWorldLocation(InstanceID)
  local PuzzleID, PuzzleObjectId = self:ConvertPuzzleObject(InstanceID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if PuzzleInstance then
    return PuzzleInstance:GetHeadIconWorldLocation(PuzzleObjectId)
  end
  return nil
end

function s_Common_PuzzleManager:GetPuzzleProgressByInstanceID(InstanceID)
  local PuzzleID = math.floor(InstanceID / 10000)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil == PuzzleInstance or nil == PuzzleInstance.PuzzleHandle then
    return ""
  end
  return self.PuzzleSystem:GetPuzzleProgress(PuzzleInstance.PuzzleHandle)
end

function s_Common_PuzzleManager:GetPuzzleFailReasonByInstanceID(InstanceID)
  local PuzzleID = math.floor(InstanceID / 10000)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if nil == PuzzleInstance or nil == PuzzleInstance.PuzzleHandle then
    return ""
  end
  return self.PuzzleSystem:GetPuzzleFailReason(PuzzleInstance.PuzzleHandle)
end

function s_Common_PuzzleManager:OnSetNavPosition(InstanceID, OutNavPosition, OutStateParams)
  local NavPosition = self:GetHeadIconWorldLocation(InstanceID)
  if NavPosition then
    OutNavPosition.x = NavPosition.x
    OutNavPosition.y = NavPosition.y
    OutNavPosition.z = NavPosition.z
  else
    OutStateParams.NoCreated = true
  end
end

function s_Common_PuzzleManager:OnSetNavHeadHide(InstanceID, bHide)
  local PuzzleID, PuzzleObjectId = self:ConvertPuzzleObject(InstanceID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  if PuzzleInstance then
    PuzzleInstance:SetHeadIconHide(PuzzleObjectId, bHide)
  end
end

function s_Common_PuzzleManager:ConvertPuzzleObject(PuzzleObjectInstanceID)
  local PuzzleID = math.floor(PuzzleObjectInstanceID / 100)
  local PuzzleObjectId = PuzzleObjectInstanceID % 100
  return PuzzleID, PuzzleObjectId
end

function s_Common_PuzzleManager:GetHeadIconInfo(InHeadIconId)
  if self.HeadIconInfoTable == nil or nil == InHeadIconId then
    return nil
  end
  return self.HeadIconInfoTable[InHeadIconId]
end

function s_Common_PuzzleManager:GetIconInfoByComponentID(InCompID)
  local PuzzleObject = self.WidgetCompId2PuzzleObjectInfo[InCompID]
  if PuzzleObject then
    local IconInfoID = PuzzleObject:GetHeadIconInfoID()
    return self:GetHeadIconInfo(IconInfoID)
  end
  return nil
end

function s_Common_PuzzleManager:OnPuzzleEnableChanged(bDisable)
  if bDisable then
    self:AddPuzzleDisableFlag(UE.ESPPuzzleDisableReason.Dialogue)
  else
    self:RemovePuzzleDisableFlag(UE.ESPPuzzleDisableReason.Dialogue)
  end
end

function s_Common_PuzzleManager:SetPuzzleExternalState(PuzzleID, StateID)
  if nil == PuzzleID or nil == StateID then
    _SP.Logger.LogWarn("[Puzzle] s_Common_PuzzleManager:SetPuzzleExternalState, invalid state change, PuzzleID=%s, NewState=%s", tostring(PuzzleID), tostring(StateID))
    return false
  end
  local OldStateID = self.CurrentPuzzleExternalStateList[PuzzleID]
  if OldStateID == StateID then
    return false
  end
  self.CurrentPuzzleExternalStateList[PuzzleID] = StateID
  _SP.Logger.LogFormat("[Puzzle] s_Common_PuzzleManager:SetPuzzleExternalState, state changed, PuzzleID=%s, OldState=%s, NewState=%s", tostring(PuzzleID), tostring(OldStateID), tostring(StateID))
  if nil ~= self.OnPuzzleStateChange then
    self.OnPuzzleStateChange:Broadcast(PuzzleID, StateID)
  end
  return true
end

function s_Common_PuzzleManager:GetStaticPuzzleCompletion(PuzzleID)
  if not (not self.bClearing and PuzzleID) or PuzzleID <= 0 or self.DynamicPuzzleID2InstanceUID[PuzzleID] then
    return false
  end
  local InstanceUID = self:BuildRootInstanceUIDInternal(PuzzleID)
  if not InstanceUID then
    return false
  end
  local Instance = self.CurrentPuzzleInstanceList[PuzzleID]
  if Instance and (not (Instance.SpawnType == PuzzleConfig.ESpawnType.Static and Instance:IsRootInstance()) or Instance.InstanceUID ~= InstanceUID) then
    return false
  end
  return self:GetPuzzlePersistState(InstanceUID) == self.EPuzzlePersistState.Finish
end

function s_Common_PuzzleManager:GetPuzzleExternalState(PuzzleID)
  if nil == PuzzleID then
    return nil
  end
  local StateID = self.CurrentPuzzleExternalStateList[PuzzleID]
  if nil ~= StateID then
    return StateID
  end
  local InstanceUID = self.DynamicPuzzleID2InstanceUID[PuzzleID] or self:BuildRootInstanceUIDInternal(PuzzleID)
  if nil ~= InstanceUID and self:GetPuzzlePersistState(InstanceUID) == s_Common_PuzzleManager.EPuzzlePersistState.Finish then
    return self.ParentSubModule.SubModuleConfig.PuzzleState.FinishSuccess
  end
  if self.TaskPuzzleStateList[PuzzleID] == UE.ESPTaskPuzzleState.Completed then
    return self.ParentSubModule.SubModuleConfig.PuzzleState.FinishSuccess
  end
  return nil
end

function s_Common_PuzzleManager:GetPuzzlePersistState(InstanceUID)
  local MapExplorationManger = _SP.ModuleManager:GetSubModule("MapExplorationManger")
  if nil == MapExplorationManger then
    return s_Common_PuzzleManager.EPuzzlePersistState.None
  end
  local State = MapExplorationManger:GetInteractStateDataByID(_SP.DataManager.DataEnumTypeConfig.InteractiveType.Puzzle, InstanceUID // 100)
  return State or s_Common_PuzzleManager.EPuzzlePersistState.None
end

function s_Common_PuzzleManager:SetPuzzlePersistState(InstanceUID, NewState)
  local MapExplorationManger = _SP.ModuleManager:GetSubModule("MapExplorationManger")
  if nil == MapExplorationManger then
    _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:SetPuzzlePersistState, MapExplorationManger is nil, InstanceUID=%s, NewState=%s", tostring(InstanceUID), tostring(NewState))
    return false
  end
  _SP.Logger.LogFormat("[Puzzle] s_Common_PuzzleManager:SetPuzzlePersistState, request state change, InstanceUID=%s, NewState=%s", tostring(InstanceUID), tostring(NewState))
  MapExplorationManger:SetInteractStateData(_SP.DataManager.DataEnumTypeConfig.InteractiveType.Puzzle, InstanceUID // 100, NewState)
  return true
end

function s_Common_PuzzleManager:ClearPuzzlePersistState(InstanceUID)
  local MapExplorationManger = _SP.ModuleManager:GetSubModule("MapExplorationManger")
  if nil == MapExplorationManger then
    _SP.Logger.LogError("[Puzzle] s_Common_PuzzleManager:ClearPuzzlePersistState, MapExplorationManger is nil, InstanceUID=%s", tostring(InstanceUID))
    return
  end
  _SP.Logger.LogFormat("[Puzzle] s_Common_PuzzleManager:ClearPuzzlePersistState, request clear state, InstanceUID=%s", tostring(InstanceUID))
  MapExplorationManger:ClearInteractStateDataByID(_SP.DataManager.DataEnumTypeConfig.InteractiveType.Puzzle, InstanceUID // 100)
end

function s_Common_PuzzleManager:BoundaryCheck(PuzzleInstance, InLocation)
  if PuzzleInstance.bBoundWithPOIBox then
    if self.LocationPointModule ~= nil and _SP.NetWork:IsNetMode() then
      return self.LocationPointModule:IsInPOIRange(InLocation, -1)
    end
    return true
  end
  local relativeLoc = InLocation - PuzzleInstance.PuzzleInstanceLocationUE
  local LocalPoint = PuzzleInstance.PuzzleInstanceInvRotationUE:RotateVector(relativeLoc)
  local LocalPointVector = _SP.TypeConversion.toLuaVector(LocalPoint)
  local BoundBox = _SP.BaseType.AABB3D:new(PuzzleInstance.ValidRange.min, PuzzleInstance.ValidRange.max)
  return BoundBox:Contains(LocalPointVector)
end

function s_Common_PuzzleManager:CheckHasPlayed(PuzzleID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  local bHasPlayed = false
  if PuzzleInstance then
    bHasPlayed = PuzzleInstance:CheckHasPlayed()
  end
  return bHasPlayed
end

function s_Common_PuzzleManager:PuzzlePlayDuration(PuzzleID)
  local PuzzleInstance = self.CurrentPuzzleInstanceList[PuzzleID]
  return PuzzleInstance and PuzzleInstance:GetPlayDuration() or -1
end

function s_Common_PuzzleManager:SetDebugForceSpawn(bNewSet)
end

function s_Common_PuzzleManager:BroadcastPuzzleObjectStateChange(PuzzleID, PuzzleObjectID, InteractingObjectInstanceID, LastState, CurrentState)
  if self.OnPuzzleObjectStateChange ~= nil then
    self.OnPuzzleObjectStateChange:Broadcast(PuzzleID, PuzzleObjectID, InteractingObjectInstanceID, LastState, CurrentState)
  end
end

function s_Common_PuzzleManager:OnTransmitStart()
  self:PauseAllPuzzle(PuzzleConfig.PauseReason.Transmit)
end

function s_Common_PuzzleManager:OnTransmitFinish()
  self:ResumeAllPuzzle(PuzzleConfig.PauseReason.Transmit)
end

return s_Common_PuzzleManager
