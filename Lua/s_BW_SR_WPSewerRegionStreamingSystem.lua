local s_BW_SR_WPSewerRegionStreamingSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LOG_TAG = "[WP_SEWER] s_BW_SR_WPSewerRegionStreamingSystem"
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_SewerRegion/SMC_BW_SewerRegion")

function s_BW_SR_WPSewerRegionStreamingSystem:GetGameSystem(SystemClass)
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(SystemClass.StaticClass())
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnConstruct(waitingList)
  self.Manager = self:GetGameSystem(UE.USPWPSewerRegionStreamingManager)
  self.LastGIDataLayerIndex = nil
  self.bGridApplied = false
  self.bWorldIDApplied = false
  self.SessionID = 1
  self.IsMapSupport = false
  self.PendingSewerWorldIDMap = {}
  self.LastValidSewerWorldID = nil
  self.LastZoneState = nil
  self.bHasEnteredSewer = false
  self.RegisterHandle_SewerLIInitFinished = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSewerLIInitFinished, self, self.OnSewerLIInitFinished)
  self:SetGroundRuntimeDataLayer(true)
  _SP.Logger.LogWithGFrameNumber("%s OnConstruct", LOG_TAG)
  self:InitSystem(waitingList)
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnInitialize(waitingList)
  _SP.Logger.LogWithGFrameNumber("%s OnInitialize", LOG_TAG)
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if TransmitModule then
    self.Handle_OnTransmitStateChangeDelegate = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitStateChanged)
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnInitializeNetworkData(waitingList)
  self:ClearInitialSpawnLIWaiting()
  if self.IsMapSupport ~= true or self.Manager == nil then
    return
  end
  if self.Manager:GetConfigurationState() ~= UE.ESPWPSewerConfigurationState.Ready then
    _SP.Logger.LogWarn("%s InitialSpawn skip, configuration not ready state:%s", LOG_TAG, tostring(self.Manager:GetConfigurationState()))
    return
  end
  if nil == waitingList then
    _SP.Logger.LogWarn("%s InitialSpawn skip, NetworkData WaitingList nil", LOG_TAG)
    return
  end
  self.InitialSpawnLIWaitingHandle = waitingList:RegisterWaitingList("Sewer_InitialSpawnLI")
  self.bInitialSpawnBegun = false
  self.InitialSpawnResolveElapsed = 0
  self.InitialSpawnLIElapsed = 0
  self.InitialSpawnTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnInitialSpawnTick)
  _SP.Logger.LogWithGFrameNumber("%s InitialSpawn NetworkData gate registered, wait for final spawn transform", LOG_TAG)
end

function s_BW_SR_WPSewerRegionStreamingSystem:TryGetFinalSpawnTransform()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule and nil ~= WorldRegionModule.IsInitialSpawnResolved then
    if not WorldRegionModule:IsInitialSpawnResolved() then
      return false, nil
    end
    local SpawnTransform = WorldRegionModule:GetInitialSpawnTransform()
    if nil ~= SpawnTransform then
      return true, SpawnTransform
    end
  end
  local WorldRegionSystemUE = self:GetGameSystem(UE.USPWorldRegionSystem)
  if nil ~= WorldRegionSystemUE and WorldRegionSystemUE:IsSpawnInfoValid() then
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    return true, SpawnTransform
  end
  return true, nil
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnInitialSpawnTick(DeltaTime)
  if self.Manager == nil or nil == self.InitialSpawnLIWaitingHandle then
    self:ClearInitialSpawnLIWaiting()
    return
  end
  if not self.bInitialSpawnBegun then
    local bResolved, SpawnTransform = self:TryGetFinalSpawnTransform()
    if not bResolved then
      self.InitialSpawnResolveElapsed = self.InitialSpawnResolveElapsed + (DeltaTime or 0)
      local ResolveTimeout = SubModuleConfig.InitialSpawnResolveTimeout or 15
      if ResolveTimeout <= self.InitialSpawnResolveElapsed then
        _SP.Logger.LogError("%s InitialSpawn wait final spawn timeout %.2fs, release NetworkData gate", LOG_TAG, self.InitialSpawnResolveElapsed)
        self:ClearInitialSpawnLIWaiting()
      end
      return
    end
    self.bInitialSpawnBegun = true
    if nil == SpawnTransform then
      _SP.Logger.LogWithGFrameNumber("%s InitialSpawn no valid spawn transform, treat as not in sewer", LOG_TAG)
      self:ClearInitialSpawnLIWaiting()
      return
    end
    _SP.Logger.LogWithGFrameNumber("%s InitialSpawn final spawn resolved after %.2fs location:%s", LOG_TAG, self.InitialSpawnResolveElapsed, tostring(SpawnTransform.Translation))
    if not self.Manager:BeginInitialSpawn(SpawnTransform) then
      _SP.Logger.LogWithGFrameNumber("%s InitialSpawn not in sewer, release NetworkData gate", LOG_TAG)
      self:ClearInitialSpawnLIWaiting()
      return
    end
    _SP.Logger.LogWithGFrameNumber("%s InitialSpawn begin in sewer, wait LI. %s", LOG_TAG, self:GetTransmitDebugSummary())
    self:ExecuteAction_Init_GI(true)
    return
  end
  self.InitialSpawnLIElapsed = self.InitialSpawnLIElapsed + (DeltaTime or 0)
  if self.Manager:IsInitialSpawnLIReady() then
    _SP.Logger.LogWithGFrameNumber("%s InitialSpawn LI ready after %.2fs, release NetworkData gate", LOG_TAG, self.InitialSpawnLIElapsed)
    self:ClearInitialSpawnLIWaiting()
    return
  end
  local LITimeout = SubModuleConfig.InitialSpawnLITimeout or 45
  if LITimeout <= self.InitialSpawnLIElapsed then
    _SP.Logger.LogError("%s InitialSpawn LI wait timeout %.2fs >= %.2fs, force release NetworkData gate. %s", LOG_TAG, self.InitialSpawnLIElapsed, LITimeout, self:GetTransmitDebugSummary())
    self:ClearInitialSpawnLIWaiting()
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:ClearInitialSpawnLIWaiting()
  if self.InitialSpawnTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.InitialSpawnTickHandle)
    self.InitialSpawnTickHandle = nil
  end
  if nil ~= self.InitialSpawnLIWaitingHandle then
    self.InitialSpawnLIWaitingHandle:OnWaitingOver()
    self.InitialSpawnLIWaitingHandle = nil
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:ClearInitialSpawnEnvWaiting()
  self.bWaitInitialSpawnEnv = false
  self.InitialSpawnEnvElapsed = 0
  if self.InitialSpawnEnvWaitingHandle ~= nil then
    self.InitialSpawnEnvWaitingHandle:OnWaitingOver()
    self.InitialSpawnEnvWaitingHandle = nil
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:FinishInitialSpawnEnv(Reason)
  _SP.Logger.LogWithGFrameNumber("%s InitialSpawn finish(%s) env elapsed:%.2f", LOG_TAG, tostring(Reason), self.InitialSpawnEnvElapsed or 0)
  if self.Manager ~= nil then
    self.Manager:FinishInitialSpawn()
  end
  self:ClearInitialSpawnEnvWaiting()
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnActive(waitingList)
  if self.IsMapSupport ~= true then
    return
  end
  _SP.Logger.LogWithGFrameNumber("%s OnActive", LOG_TAG)
  if self.CoreTickHandle ~= nil then
    return
  end
  if nil == self.Manager or nil == self.HostWorldID or self.Manager:GetConfigurationState() ~= UE.ESPWPSewerConfigurationState.Ready then
    _SP.Logger.LogWarn("%s skipped activation host:%s configState:%s", LOG_TAG, tostring(self.HostWorldID), tostring(self.Manager and self.Manager:GetConfigurationState()))
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local bInitialSpawn = self.Manager:IsInitialSpawnActive()
  if bInitialSpawn then
    _SP.Logger.LogWithGFrameNumber("%s OnActive system already enabled early by initial spawn", LOG_TAG)
  end
  self.Manager:EnableSystem()
  _SP.Logger.LogWithGFrameNumber("%s active session:%d", LOG_TAG, self.SessionID)
  if bInitialSpawn and nil ~= waitingList then
    self.InitialSpawnEnvWaitingHandle = waitingList:RegisterWaitingList("Sewer_InitialSpawnEnv")
    self.bWaitInitialSpawnEnv = true
    self.InitialSpawnEnvElapsed = 0
    _SP.Logger.LogWithGFrameNumber("%s InitialSpawn OnActive gate registered, wait environment. %s", LOG_TAG, self:GetTransmitDebugSummary())
  elseif bInitialSpawn then
    _SP.Logger.LogWarn("%s InitialSpawn OnActive WaitingList nil, finish without waiting", LOG_TAG)
    self:FinishInitialSpawnEnv("no-waitinglist")
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:GetWorldIDByMapID(MapID)
  return math.floor(MapID / 1.0E9)
end

function s_BW_SR_WPSewerRegionStreamingSystem:GetPendingWorldID()
  if self.Manager == nil or self.IsMapSupport ~= true then
    return nil
  end
  local CurrentState = self.Manager:GetCurrentZoneState()
  local Result
  if CurrentState == UE.ESPWPSewerZoneState.Surface then
    Result = self.HostWorldID
  else
    Result = self:GetTargetSewerWorldID()
  end
  return Result
end

function s_BW_SR_WPSewerRegionStreamingSystem:GetTargetSewerWorldID()
  if self.PendingSewerWorldIDMap == nil then
    return self.LastValidSewerWorldID
  end
  local NetworkID = self.Manager:GetCurrentSewerNetworkID()
  local SewerWorldID = self.PendingSewerWorldIDMap[NetworkID]
  if nil ~= SewerWorldID then
    self.LastValidSewerWorldID = SewerWorldID
    return SewerWorldID
  end
  local Fallback
  for _, ID in pairs(self.PendingSewerWorldIDMap) do
    if nil ~= Fallback and Fallback ~= ID then
      return self.LastValidSewerWorldID
    end
    Fallback = ID
  end
  if nil ~= Fallback then
    self.LastValidSewerWorldID = Fallback
    return Fallback
  end
  return self.LastValidSewerWorldID
end

function s_BW_SR_WPSewerRegionStreamingSystem:InitSystem(WaitingList)
  self.IsMapSupport = false
  self.PendingSewerWorldIDMap = {}
  self.LastValidSewerWorldID = nil
  if nil == self.Manager then
    _SP.Logger.LogError("%s missing USPWPSewerRegionStreamingManager", LOG_TAG)
    return
  end
  if not self:ReleaseSession() then
    _SP.Logger.LogError("%s configuration blocked by retained cleanup holdings", LOG_TAG)
    return
  end
  local TableType = _SP.DataManager.DBConfig.TableType
  local NetworkType = TableType.C_WPSewerNetwork
  if nil == NetworkType then
    _SP.Logger.LogError("%s C_WPSewerNetwork table type is missing", LOG_TAG)
    return
  end
  local HostMapID = 0
  if _SP.NetWork:IsNetMode() and nil ~= _SP.NetWork.TargetMapID then
    HostMapID = _SP.NetWork.TargetMapID
  else
    _SP.Logger.LogFormat("%s invalid physical host MapID:%s", LOG_TAG, tostring(HostMapID))
    self.HostWorldID = 0
    return
  end
  self.HostWorldID = self:GetWorldIDByMapID(HostMapID)
  local Networks = _SP.DataManager:GetTable(NetworkType) or {}
  for _, Network in pairs(Networks) do
    if Network.HostWorldID == self.HostWorldID or Network.SewerWorldID == self.HostWorldID then
      self.IsMapSupport = true
      break
    end
  end
  if self.IsMapSupport ~= true then
    _SP.Logger.LogWithGFrameNumber("%s OnInitializeNetworkData IsMapSupport false, Disable System, WorldID : %s, MapID : %s", LOG_TAG, tostring(self.HostWorldID), tostring(HostMapID))
    return
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  local bIsValidSpawnInfo = WorldRegionSystemUE:IsSpawnInfoValid()
  if true == bIsValidSpawnInfo then
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    if nil ~= SpawnTransform then
      _SP.Logger.LogWithGFrameNumber("%s InitSystem early spawn location (log only): %s", LOG_TAG, tostring(SpawnTransform.Translation))
    end
  end
  _SP.Logger.LogWithGFrameNumber("%s OnInitializeNetworkData IsMapSupport true, Enable System, WorldID : %s, MapID : %s", LOG_TAG, tostring(self.HostWorldID), tostring(HostMapID))
  self.Manager:SetHost(self.HostWorldID)
  local Tuning = SubModuleConfig.WPSewerStreamingTuning
  self.Manager:SetTuning(Tuning.ExitExpandDistance, Tuning.LIUnloadDelay, Tuning.GIReleaseDelay, Tuning.TransitionSampleInterval, Tuning.TransitionCommitDelay, Tuning.TransitionReverseCooldown, Tuning.MaxNewLoadRequestsPerUpdate)
  local NetworkCount = 0
  local AllLevelInstanceIDs = {}
  local GridArray = UE.TArray(UE.FName)
  for _, GridName in ipairs(Tuning.WPGridArray or {}) do
    GridArray:Add(GridName)
  end
  for _, Network in pairs(Networks) do
    if Network.HostWorldID == self.HostWorldID or Network.SewerWorldID == self.HostWorldID then
      self.Manager:AddNetwork(Network.ID, Network.SewerWorldID, Tuning.GIDataLayerIndex, GridArray)
      self.PendingSewerWorldIDMap[Network.ID] = Network.SewerWorldID
      NetworkCount = NetworkCount + 1
      for _, SewerLevelInstanceID in ipairs(Network.SewerLevelInstanceIDs or {}) do
        AllLevelInstanceIDs[SewerLevelInstanceID] = true
      end
    end
  end
  for SewerLevelInstanceID, Value in pairs(AllLevelInstanceIDs) do
    local SubLevelData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldRegionSubLevels, SewerLevelInstanceID)
    if nil ~= SubLevelData and nil ~= SubLevelData.LevelPath then
      local RelativeLocUE = _SP.TypeConversion.toUEVector(SubLevelData.RelativeLoc)
      local RelativeRot = _SP.TypeConversion.toUERotator(SubLevelData.RelativeRot)
      self.Manager:RegisterAvailableLI(tonumber(SewerLevelInstanceID) or SubLevelData.ID, SubLevelData.LevelPath, RelativeLocUE, RelativeRot)
    end
  end
  self.Manager:StartConfigurationLoad()
  if self.Manager:GetConfigurationState() == UE.ESPWPSewerConfigurationState.Loading then
    self.ConfigurationWaitingHandle = WaitingList:RegisterWaitingList("WPSewerRegionConfiguration")
    self.ConfigurationTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnConfigurationTick)
  else
    self:LogConfigurationResult()
  end
  _SP.Logger.LogWithGFrameNumber("%s configuration started HostWorldID:%s networks:%d", LOG_TAG, tostring(self.HostWorldID), NetworkCount)
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnConfigurationTick()
  if self.Manager == nil or self.Manager:GetConfigurationState() == UE.ESPWPSewerConfigurationState.Loading then
    return
  end
  if nil ~= self.ConfigurationTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ConfigurationTickHandle)
    self.ConfigurationTickHandle = nil
  end
  self:LogConfigurationResult()
  if nil ~= self.ConfigurationWaitingHandle then
    self.ConfigurationWaitingHandle:OnWaitingOver()
    self.ConfigurationWaitingHandle = nil
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnClear(waitingList)
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnUnInitialize()
  if self.Handle_OnTransmitStateChangeDelegate then
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if TransmitModule then
      TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.Handle_OnTransmitStateChangeDelegate)
      self.Handle_OnTransmitStateChangeDelegate = nil
    end
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_SewerLIInitFinished)
  self.LastZoneState = nil
  self.bHasEnteredSewer = false
  self:ReleaseSession()
  self.Manager = nil
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnCoreTick(DeltaTime)
  if self.IsMapSupport ~= true then
    return
  end
  if self.Manager == nil then
    return
  end
  self:UpdateSewerZoneState()
  if true == self.bWaitTransmit then
    self.WaitTransmitFramNum = self.WaitTransmitFramNum + 1
    if self.WaitTransmitFramNum >= SubModuleConfig.TransmitWaitFrame then
      self:OnTransmitLoadSewerFinish()
    end
  end
  if nil ~= self.TransmitWaitingHandle then
    self.TransmitElapsed = (self.TransmitElapsed or 0) + (DeltaTime or 0)
    local Timeout = SubModuleConfig.TransmitTimeout or 10
    if Timeout <= self.TransmitElapsed then
      _SP.Logger.LogError("%s transmit wait timeout %.2fs >= %.2fs, force release WaitingList. %s", LOG_TAG, self.TransmitElapsed, Timeout, self:GetTransmitDebugSummary())
      self:OnTransmitLoadSewerFinish()
    end
  end
  if true == self.bWaitInitialSpawnEnv then
    self.InitialSpawnEnvElapsed = (self.InitialSpawnEnvElapsed or 0) + (DeltaTime or 0)
    if self.Manager:IsTransmitReady() then
      self:FinishInitialSpawnEnv("ready")
    elseif not self.Manager:IsInitialSpawnActive() then
      self:FinishInitialSpawnEnv("inactive")
    else
      local EnvTimeout = SubModuleConfig.InitialSpawnEnvTimeout or 10
      if EnvTimeout <= self.InitialSpawnEnvElapsed then
        _SP.Logger.LogError("%s InitialSpawn environment wait timeout %.2fs >= %.2fs, force finish. %s", LOG_TAG, self.InitialSpawnEnvElapsed, EnvTimeout, self:GetTransmitDebugSummary())
        self:FinishInitialSpawnEnv("timeout")
      end
    end
  end
  local bHasAction, Action = self.Manager:GetNextAction()
  if not bHasAction then
    return
  end
  local bSuccess, ErrorMessage = self:ExecuteAction(Action)
  self.Manager:ReportActionResult(Action.ActionID, bSuccess, ErrorMessage or "")
  if not bSuccess then
    _SP.Logger.LogError("%s action failed id:%d type:%s LI:%d error:%s", LOG_TAG, Action.ActionID, tostring(Action.ActionType), Action.SubLevelID, tostring(ErrorMessage))
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:UpdateSewerZoneState()
  local CurrentState = self.Manager:GetCurrentZoneState()
  if CurrentState == self.LastZoneState then
    return
  end
  local LastState = self.LastZoneState
  self.LastZoneState = CurrentState
  local EventType = SubModuleConfig.SewerZoneEventType
  if CurrentState ~= UE.ESPWPSewerZoneState.Surface then
    self.bHasEnteredSewer = true
    if nil == LastState or LastState == UE.ESPWPSewerZoneState.Surface then
      self:DispatchSewerZoneChanged(EventType.EnterSewer, CurrentState)
    end
    return
  end
  if self.bHasEnteredSewer == true then
    self.bHasEnteredSewer = false
    self:DispatchSewerZoneChanged(EventType.ReturnSurface, CurrentState)
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:DispatchSewerZoneChanged(EventType, ZoneState)
  local PendingWorldID = self:GetPendingWorldID()
  local SewerRegionModule = self.ParentSubModule
  if nil == SewerRegionModule or nil == SewerRegionModule.Delegate_SewerZoneChanged then
    _SP.Logger.LogWarn("%s DispatchSewerZoneChanged delegate missing event:%s", LOG_TAG, tostring(EventType))
    return
  end
  _SP.Logger.LogWithGFrameNumber("%s SewerZoneChanged event:%s world:%s state:%s", LOG_TAG, tostring(EventType), tostring(PendingWorldID), tostring(ZoneState))
  SewerRegionModule.Delegate_SewerZoneChanged:Broadcast(EventType, PendingWorldID, ZoneState)
end

function s_BW_SR_WPSewerRegionStreamingSystem:ExecuteAction(Action)
  local ActionType = UE.ESPWPSewerStreamingActionType
  if Action.ActionType == ActionType.ActivateGI or Action.ActionType == ActionType.DeactivateGI then
    return self:ExecuteAction_GI(Action)
  elseif Action.ActionType == ActionType.SetTargetGrid or Action.ActionType == ActionType.ResetTargetGrid then
    return self:ExecuteAction_TargetGrid(Action)
  elseif Action.ActionType == ActionType.SetWorldID or Action.ActionType == ActionType.ResetWorldID then
    return self:ExecuteAction_WorldID(Action)
  end
  return true
end

function s_BW_SR_WPSewerRegionStreamingSystem:ExecuteAction_GI(Action)
  local TODSystem = self:GetGameSystem(UE.USPTODSystem)
  if nil == TODSystem then
    return false, "USPTODSystem missing"
  end
  local ActionType = UE.ESPWPSewerStreamingActionType
  local bActivate = Action.ActionType == ActionType.ActivateGI
  TODSystem:SetProbeGIAdditionalDataLayerState(Action.GIDataLayerIndex, bActivate)
  self.LastGIDataLayerIndex = bActivate and Action.GIDataLayerIndex or nil
  _SP.Logger.LogWithGFrameNumber("%s ExecuteAction GI index:%d active:%s", LOG_TAG, Action.GIDataLayerIndex, tostring(bActivate))
  self:SetGroundRuntimeDataLayer(not bActivate)
  return true
end

function s_BW_SR_WPSewerRegionStreamingSystem:ExecuteAction_Init_GI(bActivate)
  local TODSystem = self:GetGameSystem(UE.USPTODSystem)
  if nil == TODSystem then
    return false, "USPTODSystem missing"
  end
  local GIDataLayerIndex = SubModuleConfig.WPSewerStreamingTuning.GIDataLayerIndex
  TODSystem:SetProbeGIAdditionalDataLayerState(GIDataLayerIndex, bActivate)
  self.LastGIDataLayerIndex = bActivate and GIDataLayerIndex or nil
  _SP.Logger.LogWithGFrameNumber("%s ExecuteAction Init GI index:%d active:%s", LOG_TAG, GIDataLayerIndex, tostring(bActivate))
  self:SetGroundRuntimeDataLayer(not bActivate)
  return true
end

function s_BW_SR_WPSewerRegionStreamingSystem:ExecuteAction_TargetGrid(Action)
  local ActionType = UE.ESPWPSewerStreamingActionType
  local StreamingSourceManager = self:GetGameSystem(UE.USPStreamingSourceManager)
  if nil == StreamingSourceManager then
    return false, "USPStreamingSourceManager missing"
  end
  if Action.ActionType == ActionType.SetTargetGrid then
    self:OverrideMainGridLoadingRange()
    self.bGridApplied = true
  else
    self:RestOverrideMainGridLoadingRange()
    self.bGridApplied = false
  end
  return true
end

function s_BW_SR_WPSewerRegionStreamingSystem:OverrideMainGridLoadingRange()
  _SP.Logger.LogWithGFrameNumber("%s ExecuteAction OverrideMainGridLoadingRange", LOG_TAG)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=0 -range=1000")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=1 -range=500")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=2 -range=500")
end

function s_BW_SR_WPSewerRegionStreamingSystem:RestOverrideMainGridLoadingRange()
  _SP.Logger.LogWithGFrameNumber("%s ExecuteAction RestOverrideMainGridLoadingRange", LOG_TAG)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=0 -range=-1")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=1 -range=-1")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=2 -range=-1")
end

function s_BW_SR_WPSewerRegionStreamingSystem:SetGroundRuntimeDataLayer(isGround)
  if true == isGround then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.SetDataLayerRuntimeState Activated Runtime_Ground")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.SetDataLayerRuntimeState Unloaded Runtime_Underground")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "r.SDOC.PVS 1")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.SetDataLayerRuntimeState Activated Runtime_Underground")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.SetDataLayerRuntimeState Unloaded Runtime_Ground")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "r.SDOC.PVS 0")
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:ExecuteAction_WorldID(Action)
  local ActionType = UE.ESPWPSewerStreamingActionType
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    return false, "WorldRegionModule missing"
  end
  local InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
  if nil == InstanceSystemModule then
    return false, "InstanceSystemModule missing"
  end
  local SewerMapID = Action.WorldID * 1000000000 + 1001001
  local KeepSystemIndices = UE.TArray(0)
  KeepSystemIndices:Add(UE.ESPLESystemType.SpecialMoveEditMode)
  KeepSystemIndices:Add(UE.ESPLESystemType.SystemFunctionControllerEditMode)
  KeepSystemIndices:Add(UE.ESPLESystemType.PuzzleInstanceEditMode)
  KeepSystemIndices:Add(UE.ESPLESystemType.SPLEAudioEditMode)
  if Action.ActionType == ActionType.SetWorldID then
    _SP.Logger.LogWithGFrameNumber(string.format("%s ExecuteAction EnterSewer SewerWorldID : %s , SewerMapID : %s", LOG_TAG, tostring(Action.WorldID), tostring(SewerMapID)))
    if not WorldRegionModule:EnterSewer(Action.WorldID, SewerMapID) then
      return false, string.format("Sewer MapData missing for MapID:%s", tostring(SewerMapID))
    end
    _SP.Logger.LogWithGFrameNumber(string.format("%s ExecuteAction UpdatePOI to WorldID : %s", LOG_TAG, tostring(Action.WorldID)))
    InstanceSystemModule:UpdateMapID(SewerMapID)
    InstanceSystemModule:LoadWorldStreamingData(Action.WorldID, KeepSystemIndices)
    self:TrackSewerEnterOrLeave(true, Action.WorldID)
    self.bWorldIDApplied = true
  elseif Action.ActionType == ActionType.ResetWorldID then
    local OldWorldID = WorldRegionModule:GetCurrentWorldID()
    local bAreaDrivenBGM = self.Manager:GetCurrentZoneState() == UE.ESPWPSewerZoneState.ExitPreparing
    _SP.Logger.LogWithGFrameNumber(string.format("%s ExecuteAction ExitSewer AreaDrivenBGM : %s", LOG_TAG, tostring(bAreaDrivenBGM)))
    WorldRegionModule:ExitSewer(bAreaDrivenBGM)
    _SP.Logger.LogWithGFrameNumber(string.format("%s ExecuteAction UpdatePOI to WorldID : %s", LOG_TAG, tostring(Action.WorldID)))
    InstanceSystemModule:UpdateMapID(SewerMapID)
    InstanceSystemModule:LoadWorldStreamingData(Action.WorldID, KeepSystemIndices)
    self:TrackSewerEnterOrLeave(false, OldWorldID)
    self.bWorldIDApplied = false
  end
  return true
end

function s_BW_SR_WPSewerRegionStreamingSystem:ReleaseSession()
  self.IsMapSupport = false
  local ReleasedSessionID = self.SessionID
  self.SessionID = self.SessionID + 1
  if self.Manager ~= nil then
    self.Manager:DisableSystem()
    self.Manager:ResetConfiguration()
  end
  if nil ~= self.ConfigurationTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ConfigurationTickHandle)
    self.ConfigurationTickHandle = nil
  end
  if nil ~= self.ConfigurationWaitingHandle then
    self.ConfigurationWaitingHandle:OnWaitingOver()
    self.ConfigurationWaitingHandle = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.TransmitWaitingHandle then
    _SP.Logger.LogWarn("%s ReleaseSession release TransmitWaitingHandle", LOG_TAG)
    self.TransmitWaitingHandle:OnWaitingOver()
    self.TransmitWaitingHandle = nil
  end
  self.InTransmit = false
  self.bWaitTransmit = false
  self.WaitTransmitFramNum = 0
  self.TransmitElapsed = 0
  if nil ~= self.InitialSpawnLIWaitingHandle or nil ~= self.InitialSpawnEnvWaitingHandle then
    _SP.Logger.LogWarn("%s ReleaseSession release InitialSpawn WaitingLists LI:%s Env:%s", LOG_TAG, tostring(nil ~= self.InitialSpawnLIWaitingHandle), tostring(nil ~= self.InitialSpawnEnvWaitingHandle))
  end
  self:ClearInitialSpawnLIWaiting()
  self:ClearInitialSpawnEnvWaiting()
  self.bInitialSpawnBegun = false
  if self.bWorldIDApplied then
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule then
      WorldRegionModule:ExitSewer()
      self.bWorldIDApplied = false
    end
  end
  if not self.bWorldIDApplied and self.bGridApplied then
    local StreamingSourceManager = self:GetGameSystem(UE.USPStreamingSourceManager)
    if nil ~= StreamingSourceManager then
      self:RestOverrideMainGridLoadingRange()
      self.bGridApplied = false
    else
      _SP.Logger.LogError("%s session cleanup Grid restore missing manager", LOG_TAG)
    end
  end
  if not self.bWorldIDApplied and not self.bGridApplied and nil ~= self.LastGIDataLayerIndex then
    local TODSystem = self:GetGameSystem(UE.USPTODSystem)
    if nil ~= TODSystem then
      TODSystem:SetProbeGIAdditionalDataLayerState(self.LastGIDataLayerIndex, false)
      self.LastGIDataLayerIndex = nil
    else
      _SP.Logger.LogError("%s session cleanup GI restore missing system index:%d", LOG_TAG, self.LastGIDataLayerIndex)
    end
  end
  local bCleanupComplete = not self.bWorldIDApplied and not self.bGridApplied and nil == self.LastGIDataLayerIndex
  _SP.Logger.LogWithGFrameNumber("%s release session:%d next:%d host:%s complete:%s", LOG_TAG, ReleasedSessionID, self.SessionID, tostring(self.HostWorldID), tostring(bCleanupComplete))
  if bCleanupComplete then
    self.HostWorldID = nil
  end
  return bCleanupComplete
end

function s_BW_SR_WPSewerRegionStreamingSystem:LogConfigurationResult()
  local State = self.Manager:GetConfigurationState()
  if State == UE.ESPWPSewerConfigurationState.Failed then
    _SP.Logger.LogError("%s configuration failed host:%s error:%s", LOG_TAG, tostring(self.HostWorldID), self.Manager:GetConfigurationError())
  else
    _SP.Logger.LogWithGFrameNumber("%s configuration complete host:%s state:%s", LOG_TAG, tostring(self.HostWorldID), tostring(State))
    local WarningSummary = self.Manager:GetConfigurationWarningSummary()
    if nil ~= WarningSummary and "" ~= WarningSummary then
      _SP.Logger.LogWarn("%s configuration published with warnings host:%s details:%s", LOG_TAG, tostring(self.HostWorldID), tostring(WarningSummary))
    end
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:CheckTransformReady(TargetTransform)
  if self.Manager == nil then
    return true
  end
  return self.Manager:CheckTransformReady(TargetTransform)
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnTransmitStateChanged(TransmitState, WaitingList)
  if TransmitState ~= UE.ESPTransmitState.OnFadeIn and TransmitState ~= UE.ESPTransmitState.BeforeTransmitEnd and TransmitState ~= UE.ESPTransmitState.BreakOut then
    return
  end
  _SP.Logger.LogWithGFrameNumber("%s OnTransmitStateChanged TransmitState:%s IsMapSupport: %s InTransmit: %s", LOG_TAG, tostring(TransmitState), tostring(self.IsMapSupport), tostring(self.InTransmit))
  if TransmitState == UE.ESPTransmitState.BreakOut then
    self:CancelTransmit()
    return
  end
  if self.IsMapSupport ~= true then
    return
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil == TransmitModule then
    return
  end
  if TransmitState == UE.ESPTransmitState.OnFadeIn then
    local TargetSpawnTransfrom = TransmitModule:GetTargetSpawnTransfrom()
    if nil ~= self.Manager and self.Manager:CheckTransformReady(TargetSpawnTransfrom) == false then
      self:TransmitToTransform(TargetSpawnTransfrom, WaitingList)
    else
      _SP.Logger.LogWithGFrameNumber("%s OnFadeIn target ready, no sewer transmit transition", LOG_TAG)
    end
  elseif TransmitState == UE.ESPTransmitState.BeforeTransmitEnd then
    self:TransmitFinish()
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:TransmitToTransform(Transfrom, WaitingList)
  if self.TransmitWaitingHandle ~= nil then
    _SP.Logger.LogWarn("%s TransmitToTransform release previous TransmitWaitingHandle (consecutive transmit)", LOG_TAG)
    self.TransmitWaitingHandle:OnWaitingOver()
    self.TransmitWaitingHandle = nil
  end
  self.InTransmit = true
  self.bWaitTransmit = false
  self.WaitTransmitFramNum = 0
  self.TransmitElapsed = 0
  if nil == self.Manager then
    _SP.Logger.LogWarn("%s TransmitToTransform Manager nil, skip", LOG_TAG)
    return
  end
  if not self.Manager:TransmitToTransform(Transfrom) then
    _SP.Logger.LogWarn("%s TransmitToTransform rejected by C++ (system inactive), skip waiting", LOG_TAG)
    return
  end
  if nil ~= WaitingList then
    self.TransmitWaitingHandle = WaitingList:RegisterWaitingList("Sewer_LoadTransmitMap")
  end
  _SP.Logger.LogWithGFrameNumber("%s TransmitToTransform begin wait. %s", LOG_TAG, self:GetTransmitDebugSummary())
end

function s_BW_SR_WPSewerRegionStreamingSystem:TransmitFinish()
  if self.TransmitWaitingHandle ~= nil then
    _SP.Logger.LogWarn("%s TransmitFinish with TransmitWaitingHandle still held, release it", LOG_TAG)
    self:OnTransmitLoadSewerFinish()
  end
  if self.InTransmit then
    _SP.Logger.LogWithGFrameNumber("%s TransmitFinish elapsed:%.2f", LOG_TAG, self.TransmitElapsed or 0)
  end
  self.InTransmit = false
  self.TransmitElapsed = 0
  if nil ~= self.Manager then
    self.Manager:TransmitFinish()
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:CancelTransmit()
  local bHeld = self.TransmitWaitingHandle ~= nil
  _SP.Logger.LogWithGFrameNumber("%s CancelTransmit InTransmit:%s WaitingHeld:%s elapsed:%.2f", LOG_TAG, tostring(self.InTransmit), tostring(bHeld), self.TransmitElapsed or 0)
  if bHeld then
    self.TransmitWaitingHandle:OnWaitingOver()
    self.TransmitWaitingHandle = nil
  end
  self.bWaitTransmit = false
  self.WaitTransmitFramNum = 0
  self.TransmitElapsed = 0
  self.InTransmit = false
  if nil ~= self.Manager then
    self.Manager:CancelTransmit()
  end
end

function s_BW_SR_WPSewerRegionStreamingSystem:GetTransmitDebugSummary()
  if self.Manager == nil then
    return "Manager nil"
  end
  return tostring(self.Manager:GetTransmitDebugSummary())
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnTransmitLoadSewerFinish()
  _SP.Logger.LogWithGFrameNumber("%s OnTransmitLoadSewerFinish elapsed:%.2f", LOG_TAG, self.TransmitElapsed or 0)
  if self.TransmitWaitingHandle ~= nil then
    self.TransmitWaitingHandle:OnWaitingOver()
    self.TransmitWaitingHandle = nil
  end
  self.bWaitTransmit = false
  self.WaitTransmitFramNum = 0
end

function s_BW_SR_WPSewerRegionStreamingSystem:OnSewerLIInitFinished()
  _SP.Logger.LogWithGFrameNumber("%s OnSewerLIInitFinished (LI + environment ready) elapsed:%.2f. %s", LOG_TAG, self.TransmitElapsed or 0, self:GetTransmitDebugSummary())
  if self.TransmitWaitingHandle == nil then
    return
  end
  self.bWaitTransmit = true
  self.WaitTransmitFramNum = 0
end

function s_BW_SR_WPSewerRegionStreamingSystem:TrackSewerEnterOrLeave(bEnter, SewerWorldID)
  local ReportStr = "Sewer_EnterAndLeave"
  local config = _SP.TrackSystem.Config
  local ActionID = bEnter and _SP.TrackSystem:UpdateActionID(ReportStr) or _SP.TrackSystem:GetActionID(ReportStr)
  local SubCategory = bEnter and config.SubCategoryType.Sewer_Enter or config.SubCategoryType.Sewer_Leave
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.item_id = SewerWorldID
  event_data.action_id = ActionID
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Subregion_Move, SubCategory, event_data)
end

function s_BW_SR_WPSewerRegionStreamingSystem:GetAllSewerWorldIDByHostWorldID(InHostWorldID)
  local SewerWorldIDList = {}
  if nil == InHostWorldID then
    return SewerWorldIDList
  end
  local TableType = _SP.DataManager.DBConfig.TableType
  local NetworkType = TableType and TableType.C_WPSewerNetwork
  if nil == NetworkType then
    return SewerWorldIDList
  end
  local Networks = _SP.DataManager:GetTable(NetworkType)
  if nil == Networks then
    return SewerWorldIDList
  end
  for _, Network in pairs(Networks) do
    if Network.HostWorldID == InHostWorldID and nil ~= Network.SewerWorldID then
      SewerWorldIDList[#SewerWorldIDList + 1] = Network.SewerWorldID
    end
  end
  return SewerWorldIDList
end

return s_BW_SR_WPSewerRegionStreamingSystem
