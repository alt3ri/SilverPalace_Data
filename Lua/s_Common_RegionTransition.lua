local s_Common_RegionTransition = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WorldMoveUtil = require("Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/WorldMoveUtil")
local FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType

function s_Common_RegionTransition:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_Common_RegionTransition:OnConstruct"))
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self.OnCharacterTransformUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMapIDChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldIDChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTryTravelToMap = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTravelToMapConfirm = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecEnterMapMsgDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.IsValidMap = false
  self.CurrentMapID = nil
  self.CurrentMapData = nil
  self.bSkipLoadBigworld = false
  self:InitSkipLoadBigworld()
  self.bCharacterTransformValid = false
  self:Construct_SyncPos()
  self.ServerMapReadyNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAP_READY_NTF.cmd, self, self.OnServerMapReadyNtf)
  self.bNeedHold = false
  self.CacheSwitchLevelData = nil
  self.SpawnTransformByLastPosition = nil
  self.SpawnTransformByDefaultMap = nil
  self.GameTimeID = 0
  self.GameWeatherID = 0
  self.EnvironmentChanged = false
  self.CharacterTransform = {
    location = _SP.BaseType.FVector:new(0, 0, 0),
    rotator = _SP.BaseType.FQuat:new(0, 0, 0, 1),
    scale = _SP.BaseType.FVector:new(1, 1, 1)
  }
  self.VehicleSpeed = _SP.BaseType.FVector:new(0, 0, 0)
  self.bInFight = false
  self.RegionBGMTb = nil
  self.OnWorldStateChangeHandle = nil
  self:InitDataTable()
  self.EnterMapCore = self.ParentSubModule:GetSubModuleSystem("EnterMapCore")
  self.SameLevelSwitchStreamingSourceLoadModule = nil
  self.SameLevelSwitchStreamingSourceHandle = nil
  self.SameLevelSwitchStreamingLoadBindID = nil
  self.SameLevelSwitchStreamingWaitingHandle = nil
  local bMarkAsBreakOut = false
  if nil ~= _SP.SceneManager.CurrentSwitcher then
    bMarkAsBreakOut = _SP.SceneManager.CurrentSwitcher.bMarkAsBreakOut
  end
  if _SP.NetWork:IsNetMode() and nil ~= _SP.NetWork.TargetMapID and true ~= bMarkAsBreakOut then
    self.IsValidMap = self.EnterMapCore:RequestFinishEnterMap(_SP.NetWork.TargetMapID)
    if self.IsValidMap then
      local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
      self.netBreakOutHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetBreakOut)
      self.WaitFinishEnterMapMsgHandle = WaitingList:RegisterWaitingList("RegionTransition")
      self.EnterMapCore:RegisterFinishEnterMapMsgCallback(self, self.ReceiveFinishEnterMapMsg)
    end
  else
    self.IsValidMap = false
  end
  self.WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  self:Construct_Track()
  self.AudioIdTab = {}
  local CurrentModuleType = _SP.SceneManager:GetCurrentModuleType()
  if CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1 or CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:OnConstruct, LoginV1 or VersionUpdate, skip load audio"))
  else
    local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
    for _, curMapData in pairs(MapDataTable) do
      if nil ~= curMapData.BackgroundMusicIDs then
        for _, Id in pairs(curMapData.BackgroundMusicIDs) do
          self.AudioIdTab[Id] = Id
          _SP.AudioUtil.LoadAudioEventAssetAsync(Id)
        end
      end
    end
    _SP.Logger.Log(string.format("s_Common_RegionTransition:OnConstruct, load audio"))
  end
end

function s_Common_RegionTransition:InitSkipLoadBigworld()
end

function s_Common_RegionTransition:ConstructSameLevelSwitchStreamingSourceWaiting(WaitingList)
  if not self.WorldRegionSystemUE then
    _SP.Logger.LogWarn("s_Common_RegionTransition:StreamingSource OnInitializeNetworkData, WorldRegionSystemUE is nil")
    return
  end
  local bHasStreamingSourceHandle, StreamingSourceHandle = self.WorldRegionSystemUE:GetSameLevelSwitchStreamingSourceHandle()
  if not bHasStreamingSourceHandle or not StreamingSourceHandle then
    return
  end
  self.SameLevelSwitchStreamingSourceHandle = StreamingSourceHandle
  self.SameLevelSwitchStreamingSourceLoadModule = self:GetOtherSubModule("StreamingSourceLoad")
  if not self.SameLevelSwitchStreamingSourceLoadModule then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:StreamingSource OnInitializeNetworkData, StreamingSourceLoad is nil, HandleID=%s", tostring(StreamingSourceHandle.HandleID)))
    self:ClearSameLevelSwitchStreamingSourceWaiting()
    return
  end
  local State = self.SameLevelSwitchStreamingSourceLoadModule:GetLoadingState(StreamingSourceHandle)
  if State == UE.ESPStreamingSourceState.Finish then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:StreamingSource OnInitializeNetworkData, already Finish, HandleID=%s", tostring(StreamingSourceHandle.HandleID)))
    self:ClearSameLevelSwitchStreamingSourceWaiting()
    return
  end
  if State == UE.ESPStreamingSourceState.TimeOut then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:StreamingSource OnInitializeNetworkData, already TimeOut, skip waiting, HandleID=%s", tostring(StreamingSourceHandle.HandleID)))
    self:ClearSameLevelSwitchStreamingSourceWaiting()
    return
  end
  if State == UE.ESPStreamingSourceState.None then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:StreamingSource OnInitializeNetworkData, State is None, skip waiting, HandleID=%s", tostring(StreamingSourceHandle.HandleID)))
    self:ClearSameLevelSwitchStreamingSourceWaiting()
    return
  end
  if not WaitingList then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:StreamingSource OnInitializeNetworkData, WaitingList is nil, HandleID=%s", tostring(StreamingSourceHandle.HandleID)))
    self:ClearSameLevelSwitchStreamingSourceWaiting()
    return
  end
  self.SameLevelSwitchStreamingWaitingHandle = WaitingList:RegisterWaitingList("WaitForSameLevelSwitchStreamingSource")
  self.SameLevelSwitchStreamingLoadBindID = self.SameLevelSwitchStreamingSourceLoadModule:Register_Delegate_StreamingLoad_StateChange(self, self.OnSameLevelSwitchStreamingSourceStateChange)
  _SP.Logger.Log(string.format("s_Common_RegionTransition:StreamingSource OnInitializeNetworkData, wait Finish, State=%s, HandleID=%s", tostring(State), tostring(StreamingSourceHandle.HandleID)))
end

function s_Common_RegionTransition:CorrectMapID(WaitingList)
  local ResetPointModule = self:GetOtherSubModule("ResetPoint")
  if nil == ResetPointModule then
    _SP.Logger.Log("s_Common_RegionTransition:CorrectMapID, ResetPointModule is nil")
    return
  end
  local PointData = ResetPointModule:GetLastPersistentResetPointData()
  if PointData then
    local bHasQuery, MapID = ResetPointModule:QueryResetPointMapID(PointData.ResetPointID)
    local CurrentMapID = self:GetCurrentMapID()
    if bHasQuery and MapID ~= CurrentMapID then
      _SP.Logger.LogFormat("s_Common_RegionTransition:CorrectMapID, RequestUpdateMapSubLevelByID, Current MapID:%d, NewMapID:%d", CurrentMapID, MapID)
      local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
      if SubLevelStreamingModule then
        self.EnterMapCore:SetCurrentMapID(MapID)
        self:UpdateMapIDByTransmitFinish(MapID)
      else
        _SP.Logger.LogError("s_Common_RegionTransition:CorrectMapID, Invalid SubLevelStreamingModule")
      end
    end
  end
end

function s_Common_RegionTransition:OnNetBreakOut()
  if self.WaitFinishEnterMapMsgHandle ~= nil then
    self.WaitFinishEnterMapMsgHandle:OnWaitingOver()
    self.WaitFinishEnterMapMsgHandle = nil
  end
  if nil ~= self.netBreakOutHandle then
    _SP.NetWork:UnRegisterNetHandler(self.netBreakOutHandle)
    self.netBreakOutHandle = nil
  end
end

function s_Common_RegionTransition:OnInitializeNetworkData(WaitingList)
  self:ConstructSameLevelSwitchStreamingSourceWaiting(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:OnInitializeNetworkData, Not NetMode, Skip"))
    return
  end
  if self.CurrentMapData ~= nil then
    if 0 == self.CurrentMapData.bClientOnly then
      local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
      if nil ~= InstanceSystem then
        InstanceSystem:UpdateMapID(self.CurrentMapID)
        _SP.Logger.Log(string.format("s_Common_RegionTransition:OnInitializeNetworkData, Update MapID to InstanceSystem, MapID = %s", tostring(self.CurrentMapID)))
      end
    end
  else
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:OnInitializeNetworkData, CurrentMapData is nil, MapID = %s", tostring(self.CurrentMapID)))
    return
  end
end

function s_Common_RegionTransition:OnInitialize(WaitingList)
  self:Initialize_Track()
end

function s_Common_RegionTransition:OnActive(WaitingList)
  self:PlayCurrentRegionBGM()
  if self.WorldRegionSystemUE then
    local StreamingSourceLoadModule = self:GetOtherSubModule("StreamingSourceLoad")
    if StreamingSourceLoadModule then
      local bHasStreamingSourceHandle, StreamingSourceHandle = self.WorldRegionSystemUE:TakeSameLevelSwitchStreamingSourceHandle()
      if bHasStreamingSourceHandle and StreamingSourceHandle then
        _SP.Logger.Log(string.format("s_Common_RegionTransition:StreamingSource OnActive, QuitSameLevelSwitchStreamingSource, HandleID=%s", tostring(StreamingSourceHandle.HandleID)))
        StreamingSourceLoadModule:QuitStreamingSource(StreamingSourceHandle)
      elseif bHasStreamingSourceHandle then
        _SP.Logger.LogWarn("s_Common_RegionTransition:StreamingSource OnActive, SameLevelSwitch StreamingSourceHandle is invalid")
      end
    else
      _SP.Logger.LogWarn("s_Common_RegionTransition:StreamingSource OnActive, StreamingSourceLoad is nil")
    end
    local LoadingTransitionID = self.WorldRegionSystemUE:TakeLoadingTransitionID()
    if LoadingTransitionID > 0 then
      _SP.UIManager:EndTransition(LoadingTransitionID, nil, "RegionTransition:OnActive")
    end
  end
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self:Active_SyncPos()
  self.bChangeMap = true
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.BigWorld then
    local WorldSubRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldSubRegionSystem.StaticClass())
    if nil ~= WorldSubRegionSystemUE and self.IsValidMap then
      WorldSubRegionSystemUE:TryUpdateCurrentSubRegion()
      self:UpdateCurrentMapData(WorldSubRegionSystemUE.CurrentOccupiedSubRegionID)
    end
  end
  self.bChangeMap = nil
  if self.IsValidMap then
    self:NotifyMapIDChange(self.CurrentMapID, 0)
  end
  local GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if GameBigWorldTimeModule then
    self.TimePeriodChangeListener = GameBigWorldTimeModule:RegisterGameTimePeriodChange(self, self.OnGameTimePeriodChange)
    self.WeatherChangeListener = GameBigWorldTimeModule:RegisterGameWeatherChange(self, self.OnGameWeatherChange)
  end
  self:Active_Track()
end

function s_Common_RegionTransition:OnUnInitialize()
  self:ClearSameLevelSwitchStreamingSourceWaiting()
  if 0 ~= self.CurrentMapID and self.CurrentMapID ~= nil then
    self:TrackDataReport_Subregion(false)
    self:TrackMove_ModeSwitch_TravelMap()
  end
  self:UnInitialize_Track()
  _SP.Logger.Log(string.format("s_Common_RegionTransition:OnUnInitialize"))
  self:ClearGameplayTravelState()
  self.CurrentMapID = nil
  self.CurrentMapData = nil
  self.bCharacterTransformValid = false
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
  self.FastCoreTickHandle = nil
  if nil ~= self.WaitFinishEnterMapMsgHandle then
    self.WaitFinishEnterMapMsgHandle:OnWaitingOver()
    self.WaitFinishEnterMapMsgHandle = nil
  end
  if nil ~= self.netBreakOutHandle then
    _SP.NetWork:UnRegisterNetHandler(self.netBreakOutHandle)
    self.netBreakOutHandle = nil
  end
  local GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if GameBigWorldTimeModule then
    if self.TimePeriodChangeListener then
      GameBigWorldTimeModule:UnregisterGameTimePeriodChange(self.TimePeriodChangeListener)
      self.TimePeriodChangeListener = nil
    end
    if self.WeatherChangeListener then
      GameBigWorldTimeModule:UnregisterGameWeatherChange(self.WeatherChangeListener)
      self.WeatherChangeListener = nil
    end
  end
  self:UnInitialize_SyncPos()
  self.OnCharacterTransformUpdate = nil
  self.OnMapIDChange = nil
  self.OnTryTravelToMap = nil
  self.OnTravelToMapConfirm = nil
  self.OnRecEnterMapMsgDelegate:UnBind()
  self.OnRecEnterMapMsgDelegate = nil
  self.CacheSwitchLevelData = nil
  self.SpawnTransformByLastPosition = nil
  self.SpawnTransformByDefaultMap = nil
  self.GameTimeID = 0
  self.GameWeatherID = 0
  self.EnvironmentChanged = false
  self.RegionBGMTb = nil
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
  if nil ~= self.ServerMapReadyNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ServerMapReadyNtfHandle)
  end
  self.ServerMapReadyNtfHandle = nil
  self.AsyncTraceConfigTable = nil
  self.WorldRegionSystemUE = nil
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_Common_RegionTransition:InitDataTable()
  self.AsyncTraceConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AsyncTraceConfigSheet)
  self.CharacterMovementTraceConfig = self.AsyncTraceConfigTable[self.ParentSubModule.SubModuleConfig.CharacterMovementTraceConfigID]
  self:InitWorldIDMapping()
end

function s_Common_RegionTransition:OnFastCoreTick(DeltaTime)
  if self.AsyncTraceConfigTable == nil then
    _SP.Logger.LogWarn("s_Common_RegionTransition:OnFastCoreTick, AsyncTraceConfigTable is nil")
    return
  end
  local TraceConfig = self.AsyncTraceConfigTable[self.ParentSubModule.SubModuleConfig.VehicleMovementTraceConfigID]
  if nil == TraceConfig then
    return
  end
  local ATSystem = self.ParentSubModule.MainModule.SubModules.AsyncTraceModule
  if not self.bIsInRiding and self.bVechileVisible and nil ~= ATSystem and self.bCharacterTransformValid then
    local HitType = UE.ESPHitType.SPAT_Vehicle
    local TargetTransformUE = self.CharacterTransformUE
    local TargetSpeed = self.CharacterSpeed
    if not self.bIsInRiding then
      TargetTransformUE = self.VehicleTransformUE
      TargetSpeed = self.VehicleSpeed
    end
    local ForwardVector = self.CharacterTransformUE.Rotation:RotateVector(UE.FVector(300, 0, 0))
    local Extent = _SP.BaseType.FVector:new(TraceConfig.Radius, TraceConfig.Radius, TraceConfig.HalfHeight)
    local ExtentUE = _SP.TypeConversion.toUEVector(Extent)
    local SpeedLength = TargetSpeed:length()
    local bCharacterIsIdle = SpeedLength < 0.1
    if bCharacterIsIdle then
      HitType = UE.ESPHitType.SPAT_Idle
      ForwardVector = UE.FVector(1, 0, 0)
    end
    local VelocityUE = _SP.TypeConversion.toUEVector(TargetSpeed)
    if nil ~= ATSystem and self.bCharacterTransformValid then
      ATSystem:AsyncSweepByChannel(HitType, UE.ESPAsyncTraceType.Multi, TargetTransformUE.Translation, TargetTransformUE.Translation + ForwardVector, VelocityUE, self.CharacterTransformUE.Rotation:ToRotator(), UE.ESPSweepShape.Capsule, ExtentUE)
    end
  end
end

function s_Common_RegionTransition:OnCoreTick(DeltaTime)
  if self.TravelConditionWaitingList ~= nil and self.TravelConditionWaitingList.bToCheckCountDown then
    self.TravelConditionWaitingList:CheckAndExecuteWaitingList()
  end
  if self.bInFight == true then
    local InstanceSystem = self.ParentSubModule.MainModule.SubModules.InstanceSystemModule
    if nil ~= InstanceSystem then
      InstanceSystem:UpdateCharacterInfo(self.CharacterSpeed, self.bIsInRiding, self.bInFight, self.MoveState or 0, self.MoveVehicleType or 1)
      if true == self.EnvironmentChanged then
        InstanceSystem:UpdateEnvironmentInfo(self.GameTimeID, self.GameWeatherID)
        self.EnvironmentChanged = false
      end
    end
    return
  end
  if true == self.bNeedSyncPosition then
    self:OnSyncPosition()
    self.bNeedSyncPosition = false
    return
  end
  self:UpdateCharacterPosition()
  local InstanceSystem = self.ParentSubModule.MainModule.SubModules.InstanceSystemModule
  if nil ~= InstanceSystem and self.bCharacterTransformValid then
    InstanceSystem:UpdateSourcePosition(self.CharacterTransformUE.Translation)
    InstanceSystem:UpdateSourceRotator(self.CharacterTransformUE.Rotation:ToRotator())
    InstanceSystem:UpdateCharacterInfo(self.CharacterSpeed, self.bIsInRiding, self.bInFight, self.MoveState or 0, self.MoveVehicleType or 1)
    if true == self.EnvironmentChanged then
      InstanceSystem:UpdateEnvironmentInfo(self.GameTimeID, self.GameWeatherID)
      self.EnvironmentChanged = false
    end
  end
  self:Tick_SyncPos(DeltaTime)
end

function s_Common_RegionTransition:ReceiveFinishEnterMapMsg(MsgInfo)
  if self.WaitFinishEnterMapMsgHandle ~= nil then
    self.WaitFinishEnterMapMsgHandle:OnWaitingOver()
    self.WaitFinishEnterMapMsgHandle = nil
  end
  self.CurrentMapID = self.EnterMapCore:GetCurrentMapID()
  self.CurrentMapData = self.EnterMapCore:GetCurrentMapData()
end

function s_Common_RegionTransition:OnWorldStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self.bInFight = true
  else
    self.bInFight = false
  end
  if ToWorldState.EWS == UE.EWorldState.EWS_Normal then
    if _SP.SceneManager:IsLoading() then
      return
    end
    self:PlayCurrentRegionBGM()
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:OnWorldStateChange, WorldState=%s, bInFight=%s", tostring(ToWorldState.EWS), tostring(self.bInFight)))
end

function s_Common_RegionTransition:GetCurrentMapID()
  return self.CurrentMapID
end

function s_Common_RegionTransition:ResolveLoadingMapID(MapID)
  if self.WorldRegionSystemUE == nil then
    return MapID
  end
  local _, BornType = self.WorldRegionSystemUE:GetBornType()
  local BornPointID, NPCType
  if BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_SAVE_POINT then
    _, BornPointID = self.WorldRegionSystemUE:GetSpawnSavePoint()
    NPCType = FunctionalNPCType.SavePoint
  elseif BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_TELEPORT then
    _, BornPointID = self.WorldRegionSystemUE:GetSpawnTeleportPoint()
    NPCType = FunctionalNPCType.TeleportPoint
  end
  if nil == BornPointID or BornPointID <= 0 or nil == NPCType then
    return MapID
  end
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if nil == LocationPointModule then
    _SP.Logger.LogError("s_Common_RegionTransition:ResolveLoadingMapID failed, LocationPointModule is nil.")
    return MapID
  end
  local LoadingMapID = LocationPointModule:GetMapIDFromTransmitPoint(BornPointID, NPCType)
  if nil == LoadingMapID or LoadingMapID <= 0 then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:ResolveLoadingMapID failed, OriginMapID=%s, BornType=%s, BornPointID=%s, NPCType=%s", tostring(MapID), tostring(BornType), tostring(BornPointID), tostring(NPCType)))
    return MapID
  end
  if LoadingMapID ~= MapID then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:ResolveLoadingMapID, OriginMapID=%s, LoadingMapID=%s, BornType=%s, BornPointID=%s", tostring(MapID), tostring(LoadingMapID), tostring(BornType), tostring(BornPointID)))
  end
  return LoadingMapID
end

function s_Common_RegionTransition:TravelToTeleportPoint(TeleportPointID)
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  local TeleportPointSystem = LocationPointModule:GetSubModuleSystem("TeleportPoint")
  if LocationPointModule:GetTeleportPointState(TeleportPointID) ~= _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:TravelToTeleportPoint, TeleportPoint ID %d is not unlocked", TeleportPointID))
    return false
  end
  local TargetMapID = TeleportPointSystem:GetMapIDFromTeleportPoint(TeleportPointID)
  if not TargetMapID then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:TravelToTeleportPoint, TeleportPoint ID %d has no valid map ID", TeleportPointID))
    return false
  end
  TargetMapID = self:CorrectionMapID(TargetMapID)
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  local TargetMapData, CurrentMapData
  if nil ~= MapDataTable then
    TargetMapData = MapDataTable[TargetMapID]
    CurrentMapData = MapDataTable[self.CurrentMapID]
  end
  if nil == TargetMapData then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:TravelToTeleportPoint, TargetMapData is nil, TargetMapID = %s", tostring(TargetMapID)))
    return false
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelToTeleportPoint, Request, %s -> %s", tostring(self.CurrentMapID), tostring(TargetMapID)))
  local TargetModuleType
  local bClientOnly = TargetMapData.bClientOnly
  if nil == TargetModuleType then
    TargetModuleType = TargetMapData.ModuleType
  else
    bClientOnly = 1
  end
  self:PrepareBeforeTravelMap(TargetMapID)
  if 0 == bClientOnly then
    self:RequestSwitchLevel(TargetMapID, TeleportPointID)
  else
    self:ClientSwitchLevel(TargetMapID, CurrentMapData, TargetMapData, TargetModuleType, "TravelToTeleportPoint")
  end
  return true
end

function s_Common_RegionTransition:TravelToTransmitID(TransmitID)
  local FunctionNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionNPCModule:IsIDValid(TransmitID) then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d is not invalid", TransmitID))
    return false
  end
  local NPCType = FunctionNPCModule:GetFunctionNPCType(TransmitID)
  if NPCType ~= FunctionalNPCType.SavePoint and NPCType ~= FunctionalNPCType.TeleportPoint then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d is not valid type: %d", TransmitID, NPCType))
    return false
  end
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if not LocationPointModule:CheckTransmitPointUnLockState(TransmitID, NPCType) then
    _SP.Logger.Log(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d is locked", TransmitID))
    return false
  end
  local TargetMapID = LocationPointModule:GetMapIDFromTransmitPoint(TransmitID, NPCType)
  if not TargetMapID then
    _SP.Logger.LogWarn(string.format("s_CSM_TS_TransmitSystem:TransmitByID, TransmitID %d has no valid map ID", TransmitID))
    return false
  end
  TargetMapID = self:CorrectionMapID(TargetMapID)
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  local TargetMapData, CurrentMapData
  if nil ~= MapDataTable then
    TargetMapData = MapDataTable[TargetMapID]
    CurrentMapData = MapDataTable[self.CurrentMapID]
  end
  if nil == TargetMapData then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:TravelToTeleportPoint, TargetMapData is nil, TargetMapID = %s", tostring(TargetMapID)))
    return false
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelToTeleportPoint, Request, %s -> %s", tostring(self.CurrentMapID), tostring(TargetMapID)))
  local TargetModuleType
  local bClientOnly = TargetMapData.bClientOnly
  if nil == TargetModuleType then
    TargetModuleType = TargetMapData.ModuleType
  else
    bClientOnly = 1
  end
  self:PrepareBeforeTravelMap(TargetMapID)
  if 0 == bClientOnly then
    local savePointID, teleportID
    if NPCType == FunctionalNPCType.SavePoint then
      savePointID = TransmitID
    elseif NPCType == FunctionalNPCType.TeleportPoint then
      teleportID = TransmitID
    end
    self:RequestSwitchLevel(TargetMapID, teleportID, savePointID)
  else
    self:ClientSwitchLevel(TargetMapID, CurrentMapData, TargetMapData, TargetModuleType, "TravelToTransmitID")
  end
  return true
end

function s_Common_RegionTransition:UpdateMapIDByTransmitFinish(NewMapID)
  self.CurrentMapID = self.EnterMapCore:GetCurrentMapID()
  self.CurrentMapData = self.EnterMapCore:GetCurrentMapData()
  self:PlayCurrentRegionBGM()
end

function s_Common_RegionTransition:TravelToMapAndHold(TargetMapID)
  self:TravelToMap(TargetMapID, true)
end

function s_Common_RegionTransition:TravelToMap(TargetMapID, needHold, DesignateModuleType)
  self.bNeedHold = needHold
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  local TargetMapData, CurrentMapData
  if nil ~= MapDataTable then
    TargetMapData = MapDataTable[TargetMapID]
    CurrentMapData = MapDataTable[self.CurrentMapID]
  end
  if nil == TargetMapData then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:TravelToMap, TargetMapData is nil, TargetMapID = %s", tostring(TargetMapID)))
    return false
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelToMap, Request, %s -> %s", tostring(self.CurrentMapID), tostring(TargetMapID)))
  local TargetModuleType = DesignateModuleType
  local bClientOnly = TargetMapData.bClientOnly
  if nil == TargetModuleType then
    TargetModuleType = TargetMapData.ModuleType
  else
    bClientOnly = 1
  end
  self:PrepareBeforeTravelMap(TargetMapID)
  if 0 == bClientOnly then
    self:RequestSwitchLevel(TargetMapID)
  else
    self:ClientSwitchLevel(TargetMapID, CurrentMapData, TargetMapData, TargetModuleType, "TravelToMap")
  end
  return true
end

function s_Common_RegionTransition:ReleaseHoldForTravelToMap(TargetMapID)
  _SP.Logger.Log(string.format("s_Common_RegionTransition:ReleaseHoldForTravelToMap, TargetMapID = %s", tostring(TargetMapID)))
  self.bNeedHold = false
  self:TryRealSwitchLevel(TargetMapID)
end

function s_Common_RegionTransition:TryRealSwitchLevel(TargetMapID)
  _SP.Logger.Log(string.format("s_Common_RegionTransition:TryRealSwitchLevel, HoldOver=%s, EnterMapMsgResult=%s, ServerReadyNtf=%s", tostring(not self.bNeedHold), tostring(self.ReceiveEnterMapMsgResult), tostring(self.ServerReadyMapID ~= nil)))
  if self.bNeedHold then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:TryRealSwitchLevel, Block by bNeedHold, TargetMapID = %s", tostring(TargetMapID)))
    return
  end
  if self.ReceiveEnterMapMsgResult ~= true then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:TryRealSwitchLevel, Block by ReceiveEnterMapMsgResult, TargetMapID = %s", tostring(TargetMapID)))
    return
  end
  if self.ServerReadyMapID ~= TargetMapID then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:TryRealSwitchLevel, Block by ServerReadyMapID, TargetMapID = %s, NtfMapID=%s", tostring(TargetMapID), tostring(self.ServerReadyMapID)))
    return
  end
  _SP.NetWork:SetTargetMapID(TargetMapID)
  self.OnTravelToMapConfirm:Broadcast(TargetMapID)
  self:RealSwitchLevel(TargetMapID)
end

function s_Common_RegionTransition:RealSwitchLevel(TargetMapID)
  _SP.Logger.LogWithGFrameNumber("s_Common_RegionTransition:RealSwitchLevel bNeedHold : %s", tostring(self.bNeedHold))
  _SP.Logger.Log(string.format("s_Common_RegionTransition:RealSwitchLevel, TargetMapID = %s", tostring(TargetMapID)))
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  local TargetMapData, CurrentMapData
  if nil ~= MapDataTable then
    TargetMapData = MapDataTable[TargetMapID]
    CurrentMapData = MapDataTable[self.CurrentMapID]
  end
  local track_event = {}
  track_event.scene_switch_id = _SP.TrackSystem:UpdateActionID("SceneSwitch")
  track_event.transition_type = 2
  local config = _SP.TrackSystem.Config
  if nil == TargetMapData then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:RealSwitchLevel, TargetMapData is nil, TargetMapID = %s", tostring(TargetMapID)))
    track_event.result = 1
    track_event.message = "Target map data is null"
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Scene_Switch, config.SubCategoryType.Map_Transition_Start, track_event)
    return false
  end
  if 0 == TargetMapData.bClientOnly then
    track_event.result = 0
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Scene_Switch, config.SubCategoryType.Map_Transition_Start, track_event)
    local bSwitchSameLevel = nil ~= CurrentMapData and TargetMapData.LevelPath == CurrentMapData.LevelPath and self.ParentSubModule.bCloseSeamlessTravel ~= true
    if bSwitchSameLevel then
      _SP.Logger.Log(string.format("s_Common_RegionTransition:StreamingSource RealSwitchLevel, Request SwitchSameLevel StreamingSource, TargetMapID = %s, CurrentMapID = %s", tostring(TargetMapID), tostring(self.CurrentMapID)))
      if self.WorldRegionSystemUE then
        local LoadingTransitionID = _SP.UIManager:StartTransition(1, 0, "RegionTransition:SwitchSameLevel")
        if LoadingTransitionID then
          self.WorldRegionSystemUE:SetLoadingTransitionID(LoadingTransitionID)
        end
      end
      return self:RequestSameLevelSwitchStreamingSource(TargetMapData.LevelPath, TargetMapData.ModuleType, TargetMapID, track_event.scene_switch_id)
    else
      _SP.Logger.Log(string.format("s_Common_RegionTransition:RealSwitchLevel, SwitchMainLevel, TargetMapID = %s, CurrentMapID = %s", tostring(TargetMapID), tostring(self.CurrentMapID)))
      _SP.SceneManager:SwitchMainLevel(TargetMapData.LevelPath, TargetMapData.ModuleType, false, TargetMapID, track_event.scene_switch_id)
    end
  end
  return true
end

function s_Common_RegionTransition:RequestSameLevelSwitchStreamingSource(LevelPath, ModuleType, TargetMapID, SceneSwitchID)
  if not self.WorldRegionSystemUE then
    _SP.Logger.LogError("s_Common_RegionTransition:StreamingSource RequestSameLevelSwitchStreamingSource, WorldRegionSystemUE is nil")
  else
    local bValidSpawnTransform, SpawnTransform = self.WorldRegionSystemUE:GetSpawnTransform()
    if not bValidSpawnTransform or not SpawnTransform then
      _SP.Logger.LogError("s_Common_RegionTransition:StreamingSource RequestSameLevelSwitchStreamingSource, SpawnTransform is invalid")
    else
      local StreamingSourceLoadModule = self:GetOtherSubModule("StreamingSourceLoad")
      if not StreamingSourceLoadModule then
        _SP.Logger.LogError("s_Common_RegionTransition:StreamingSource RequestSameLevelSwitchStreamingSource, StreamingSourceLoad is nil")
      else
        local SubModuleConfig = self.SubModuleConfig
        local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
        local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
        local PlatformConfig = SubModuleConfig.DynamicScaleConfig[ScalePlatform]
        local LevelConfig = PlatformConfig and PlatformConfig[ScaleLevel]
        local RadiusFactor = LevelConfig and LevelConfig.SameLevelSwitchStreamingSourceRadiusFactor or 1
        local Radius = SubModuleConfig.SameLevelSwitchStreamingSourceBaseRadius * RadiusFactor
        self.SameLevelSwitchStreamingSourceLoadModule = StreamingSourceLoadModule
        self.SameLevelSwitchStreamingLoadBindID = StreamingSourceLoadModule:Register_Delegate_StreamingLoad_StateChange(self, self.OnSameLevelSwitchStreamingSourceStateChange)
        local bSuccess, Handle = StreamingSourceLoadModule:RequestGlobalStreamingSource("SameLevelSwitch", SpawnTransform.Translation, Radius, false, 300)
        if bSuccess and Handle then
          self.SameLevelSwitchStreamingSourceHandle = Handle
          self.WorldRegionSystemUE:SetSameLevelSwitchStreamingSourceHandle(Handle)
          _SP.Logger.Log(string.format("s_Common_RegionTransition:StreamingSource RequestSameLevelSwitchStreamingSource, HandleID=%s, Location=%s, Radius=%s, Platform=%s, ScaleLevel=%s", tostring(Handle.HandleID), tostring(SpawnTransform.Translation), tostring(Radius), tostring(ScalePlatform), tostring(ScaleLevel)))
        else
          _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:StreamingSource RequestSameLevelSwitchStreamingSource, request failed, Radius=%s, Platform=%s, ScaleLevel=%s", tostring(Radius), tostring(ScalePlatform), tostring(ScaleLevel)))
          self:ClearSameLevelSwitchStreamingSourceWaiting()
        end
      end
    end
  end
  _SP.SceneManager:SwitchSameLevel(LevelPath, ModuleType, false, TargetMapID, SceneSwitchID)
  return true
end

function s_Common_RegionTransition:OnSameLevelSwitchStreamingSourceStateChange(State, Handle)
  if not (self.SameLevelSwitchStreamingSourceHandle and Handle) or Handle.HandleID ~= self.SameLevelSwitchStreamingSourceHandle.HandleID then
    return
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:StreamingSource StateChange, %s", tostring(State)))
  if State == UE.ESPStreamingSourceState.Finish then
    self:FinishSameLevelSwitchStreamingSourceWaiting()
  elseif State == UE.ESPStreamingSourceState.TimeOut then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:StreamingSource StateChange TimeOut, finish waiting, HandleID=%s", tostring(Handle.HandleID)))
    self:FinishSameLevelSwitchStreamingSourceWaiting()
  end
end

function s_Common_RegionTransition:FinishSameLevelSwitchStreamingSourceWaiting()
  local WaitingHandle = self.SameLevelSwitchStreamingWaitingHandle
  self:ClearSameLevelSwitchStreamingSourceWaiting()
  if WaitingHandle then
    WaitingHandle:OnWaitingOver()
  end
end

function s_Common_RegionTransition:ClearSameLevelSwitchStreamingSourceWaiting()
  if self.SameLevelSwitchStreamingSourceLoadModule and self.SameLevelSwitchStreamingLoadBindID then
    self.SameLevelSwitchStreamingSourceLoadModule:Unregister_Delegate_StreamingLoad_StateChange(self.SameLevelSwitchStreamingLoadBindID)
  end
  self.SameLevelSwitchStreamingLoadBindID = nil
  self.SameLevelSwitchStreamingSourceHandle = nil
  self.SameLevelSwitchStreamingSourceLoadModule = nil
  self.SameLevelSwitchStreamingWaitingHandle = nil
end

function s_Common_RegionTransition:BackToServerMap()
  _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:BackToServerMap deprecated!"))
end

function s_Common_RegionTransition:Construct_SyncPos()
  self.SyncPositionTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.SyncPositionTimer:Bind(self, self.OnSyncPositionTimer)
  self.CachedSyncLocBody = {
    location = {
      x = 0,
      y = 0,
      z = 0
    },
    map_id = 0,
    using_member_slot = 0,
    move_type = 0,
    move_vehicle_type = 1
  }
end

function s_Common_RegionTransition:UnInitialize_SyncPos()
  self.SyncPositionTimer:Reset()
  self.SyncPositionTimer:UnBind()
  self.SyncPositionTimer = nil
end

function s_Common_RegionTransition:Active_SyncPos()
  if self.CurrentMapData ~= nil and 0 == self.CurrentMapData.bClientOnly then
    self.SyncPositionTimer:Start(true, 0.5)
    _SP.Logger.Log(string.format("s_Common_RegionTransition:OnActive, Start Sync Position"))
  end
end

function s_Common_RegionTransition:Tick_SyncPos(DeltaTime)
  if self.SyncPositionTimer ~= nil then
    self.SyncPositionTimer:TickEvent(DeltaTime)
  end
end

function s_Common_RegionTransition:OnSyncPositionTimer()
  self.bNeedSyncPosition = true
end

function s_Common_RegionTransition:OnSyncPosition()
  if self.bNeedHold then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("s_Common_RegionTransition:OnSyncPosition, CharacterInfo is nil"))
    return
  end
  local UsingMemberSlot = 0
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    if PlayerDetailDataModule:IsClientCharacterTeam() == false then
      local RoleManager = self:GetOtherSubModule("RoleManager")
      if nil ~= RoleManager then
        UsingMemberSlot = RoleManager:GetCurrentCharacterSlot()
      end
    else
      UsingMemberSlot = PlayerDetailDataModule:GetLastCharacterSlot()
    end
  end
  local IsNetMode = _SP.NetWork:IsNetMode()
  if self.bCharacterTransformValid and IsNetMode then
    local Location = self.CharacterTransform.location
    self.CachedSyncLocBody.location.x = math.floor(Location.x)
    self.CachedSyncLocBody.location.y = math.floor(Location.y)
    self.CachedSyncLocBody.location.z = math.floor(Location.z)
    self.CachedSyncLocBody.map_id = self.CurrentMapID
    self.CachedSyncLocBody.using_member_slot = UsingMemberSlot
    self.CachedSyncLocBody.move_type = self.MoveState or 0
    self.CachedSyncLocBody.move_vehicle_type = self.MoveVehicleType
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LOCATION_SYNC, self.CachedSyncLocBody, false)
    local PointRangeEventSystem = self.ParentSubModule:GetSubModuleSystem("PointRangeEvent")
    if PointRangeEventSystem then
      PointRangeEventSystem:UpdatePositionSnapshot(self.CachedSyncLocBody)
    end
    self.OnCharacterTransformUpdate:Broadcast(self.CharacterTransform)
  end
end

function s_Common_RegionTransition:UpdateCharacterPosition()
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil ~= CharacterInfo then
    self.bCacheGetTransformSuccess, self.CacheCharacterTransform = CharacterInfo:GetCurrentCharacterTransform()
    if self.bCacheGetTransformSuccess then
      self.bCharacterTransformValid = true
      self.CharacterTransformUE = self.CacheCharacterTransform
      self:UpdateCharacterTransform(self.CacheCharacterTransform)
      self.bHasRiding, self.bIsInRiding = CharacterInfo:GetRidingMode()
      self.CharacterSpeed = CharacterInfo:GetCharacterSpeed_CPP()
      self.bVechileVisible, self.VehicleTransformUE = CharacterInfo:GetVehicleTransform()
      if self.bVechileVisible and not self.bIsInRiding then
        self.bCacheGetVehicleVelocity, self.CacheVehicleSpeedUE = CharacterInfo:GetVehicleVelocity()
        self:UpdateVehicleSpeed(self.CacheVehicleSpeedUE)
      end
    end
  end
end

function s_Common_RegionTransition:UpdateVehicleSpeed(VehicleSpeedUE)
  self.VehicleSpeed.x = VehicleSpeedUE.X
  self.VehicleSpeed.y = VehicleSpeedUE.Y
  self.VehicleSpeed.z = VehicleSpeedUE.Z
end

function s_Common_RegionTransition:UpdateCharacterTransform(UETransform)
  self.CharacterTransform.location.x = UETransform.Translation.X
  self.CharacterTransform.location.y = UETransform.Translation.Y
  self.CharacterTransform.location.z = UETransform.Translation.Z
  self.CharacterTransform.rotator.x = UETransform.Rotation.X
  self.CharacterTransform.rotator.y = UETransform.Rotation.Y
  self.CharacterTransform.rotator.z = UETransform.Rotation.Z
  self.CharacterTransform.rotator.w = UETransform.Rotation.W
end

function s_Common_RegionTransition:GetCurrentMapData()
  return self.CurrentMapData
end

function s_Common_RegionTransition:IsInBigWorld()
  return self.CurrentMapData ~= nil and self.CurrentMapData.ModuleType == _SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.BigWorld
end

function s_Common_RegionTransition:PlayCurrentRegionBGM(bAreaDriven)
  if self.CurrentMapData ~= nil and nil ~= self.CurrentMapData.BackgroundMusicIDs then
    _SP.MusicManager:SetMap(self.CurrentMapID, self.CurrentMapData.BackgroundMusicIDs, nil, bAreaDriven)
  end
end

function s_Common_RegionTransition:UpdateCurrentMapData(MapID)
  if self.bChangeMap == true then
    _SP.TrackSystem:SyncCommonInfoToCpp(self.CurrentMapID)
    self:TrackDataReport_Subregion(true)
  end
  if 0 == MapID then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:UpdateCurrentMapData, Not big world, currentMapID=%s", tostring(self.CurrentMapID or 0)))
    return
  end
  if self.CurrentMapID == MapID then
    return
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:UpdateCurrentMapData, CurrentMapID = %s, NewMapID = %s", tostring(self.CurrentMapID), tostring(MapID)))
  if self.bChangeMap == nil then
    self:TrackDataReport_Subregion(false)
  end
  local PreviousMapID = self.CurrentMapID
  self.EnterMapCore.LogicMapID = MapID
  self.CurrentMapID = self.EnterMapCore:GetCurrentMapID()
  self.CurrentMapData = self.EnterMapCore:GetCurrentMapData()
  self:PlayCurrentRegionBGM()
  self:NotifyMapIDChange(self.CurrentMapID, PreviousMapID)
  if self.bChangeMap == nil then
    self:TrackDataReport_Subregion(true)
  end
end

function s_Common_RegionTransition:EnterSewer()
  local NewMapID = self.EnterMapCore:GetCurrentMapID()
  if self.CurrentMapID == NewMapID then
    return
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:EnterSewer, CurrentMapID = %s, NewMapID = %s", tostring(self.CurrentMapID), tostring(NewMapID)))
  local PreviousMapID = self.CurrentMapID
  self.CurrentMapID = NewMapID
  self.CurrentMapData = self.EnterMapCore:GetCurrentMapData()
  _SP.MusicManager:ReleaseOnWorldChange("RegionTransition:EnterSewer", "EnterSewer")
  self:PlayCurrentRegionBGM()
  self:NotifyMapIDChange(self.CurrentMapID, PreviousMapID)
end

function s_Common_RegionTransition:ExitSewer(bAreaDrivenBGM)
  local NewMapID = self.EnterMapCore:GetCurrentMapID()
  if self.CurrentMapID == NewMapID then
    return
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:ExitSewer, CurrentMapID = %s, NewMapID = %s", tostring(self.CurrentMapID), tostring(NewMapID)))
  local PreviousMapID = self.CurrentMapID
  self.CurrentMapID = NewMapID
  self.CurrentMapData = self.EnterMapCore:GetCurrentMapData()
  _SP.MusicManager:ReleaseOnWorldChange("RegionTransition:ExitSewer", "ExitSewer")
  self:PlayCurrentRegionBGM(bAreaDrivenBGM)
  self:NotifyMapIDChange(self.CurrentMapID, PreviousMapID)
end

function s_Common_RegionTransition:InitWorldIDMapping()
  self.WorldIDMapping = {}
  local WPSewerNetworkTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPSewerNetwork)
  if nil == WPSewerNetworkTable then
    return
  end
  for _, SewerMapData in pairs(WPSewerNetworkTable) do
    self.WorldIDMapping[SewerMapData.SewerWorldID] = SewerMapData.HostWorldID
  end
end

function s_Common_RegionTransition:CorrectionMapID(InMapID)
  local WorldID = self:GetWorldIDByMapID(InMapID)
  if self.WorldIDMapping[WorldID] == nil then
    return InMapID
  end
  local CorrectionWorldID = self.WorldIDMapping[WorldID]
  local CorrectionMapID = CorrectionWorldID * 1000000000 + 1001001
  return CorrectionMapID
end

function s_Common_RegionTransition:CorrectionWorldID(InWorldID)
  if self.WorldIDMapping[InWorldID] == nil then
    return InWorldID
  end
  return self.WorldIDMapping[InWorldID]
end

function s_Common_RegionTransition:TravelForStuckEscape(TargetMapID)
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  local TeleportPointSystem = LocationPointModule:GetSubModuleSystem("TeleportPoint")
  local TeleportPointID, TeleportPointDistance = TeleportPointSystem:GetNearestUnlockedTeleportPointInWorldID(self.CharacterTransform.location, nil, true)
  local SavePointSystem = LocationPointModule:GetSubModuleSystem("SavePoint")
  local SavePointID, SavePointDistance = SavePointSystem:GetNearestUnlockedSavePointInWorldID(self.CharacterTransform.location, nil)
  if nil == TeleportPointID then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelForStuckEscape, no valid teleport, direct travel"))
    self:TravelToMap(TargetMapID)
  end
  if nil == SavePointID and nil ~= TeleportPointID then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelForStuckEscape, no valid savepoint, use teleport, ID=%s", tostring(TeleportPointID)))
    self:TravelToTeleportPoint(TeleportPointID)
  end
  if nil ~= TeleportPointDistance and nil ~= SavePointDistance then
    _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelForStuckEscape, TeleportPointDistance=%s, ID=%s, SavePointDistance=%s, ID=%s", tostring(TeleportPointDistance), tostring(TeleportPointID), tostring(SavePointDistance), tostring(SavePointID)))
    if TeleportPointDistance < SavePointDistance then
      self:TravelToTeleportPoint(TeleportPointID)
    else
      self:TravelToMap(TargetMapID)
    end
  end
end

function s_Common_RegionTransition:TravelToMapFormal(TargetMapID, bNeedHold, bLockNet, CallbackObject, CallbackFunc)
  if nil == CallbackObject or nil == CallbackFunc then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:TravelToMapFormal, CallbackObject or Func is nil, not allowed!"))
    return false
  end
  self.bNeedHold = bNeedHold
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  local TargetMapData, CurrentMapData
  if nil ~= MapDataTable then
    TargetMapData = MapDataTable[TargetMapID]
    CurrentMapData = MapDataTable[self.CurrentMapID]
  end
  if nil == TargetMapData then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:TravelToMapFormal, TargetMapData is nil, TargetMapID = %s", tostring(TargetMapID)))
    return false
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelToMapFormal, Request, %s -> %s", tostring(self.CurrentMapID), tostring(TargetMapID)))
  local bClientOnly = TargetMapData.bClientOnly
  self:PrepareBeforeTravelMap(TargetMapID)
  if 0 == bClientOnly then
    self.OnRecEnterMapMsgDelegate:UnBind()
    self.OnRecEnterMapMsgDelegate:Bind(CallbackObject, CallbackFunc)
    self:RequestSwitchLevel(TargetMapID, nil, nil, bLockNet)
  else
    self:ClientSwitchLevel(TargetMapID, CurrentMapData, TargetMapData, TargetMapData.ModuleType, "TravelToMapFormal")
  end
  return true
end

function s_Common_RegionTransition:TravelToMapAfterGameplay(TargetMapID, bLockNet)
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  local TargetMapData, CurrentMapData
  if nil ~= MapDataTable then
    TargetMapData = MapDataTable[TargetMapID]
    CurrentMapData = MapDataTable[self.CurrentMapID]
  end
  if nil == TargetMapData then
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:TravelToMapAfterGameplay, TargetMapData is nil[Map:%s]", tostring(TargetMapID)))
    return false
  end
  _SP.Logger.Log(string.format("s_Common_RegionTransition:TravelToMapAfterGameplay, Request, %s -> %s[Map:%s]", tostring(self.CurrentMapID), tostring(TargetMapID), tostring(TargetMapID)))
  local bClientOnly = TargetMapData.bClientOnly
  self:PrepareBeforeTravelMap(TargetMapID)
  if 0 == bClientOnly then
    local Dispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
    if nil == Dispatcher then
      _SP.Logger.LogError(string.format("s_Common_RegionTransition:TravelToMapAfterGameplay, GameplaySystemDispatcher is nil[Map:%s]", tostring(TargetMapID)))
      return false
    end
    self.bNeedHold = true
    self.GameplayTravelTargetMapID = TargetMapID
    self.GameplayTravelLockNet = bLockNet
    if self.GameplayStartDelegateID then
      Dispatcher:UnRegisterLatestSystemStartPrepareDelegate(self.GameplayStartDelegateID)
    end
    if self.GameplayStopDelegateID then
      Dispatcher:UnRegisterLatestSystemStopPrepareDelegate(self.GameplayStopDelegateID)
    end
    self.GameplayStartDelegateID = Dispatcher:RegisterLatestSystemStartPrepareDelegate(self, self.OnGameplayStartForTravel)
    self.GameplayStopDelegateID = Dispatcher:RegisterSystemDispatchEndDelegate(self, self.OnGameplayStopForTravel)
  else
    self:ClientSwitchLevel(TargetMapID, CurrentMapData, TargetMapData, TargetMapData.ModuleType, "TravelToMapAfterGameplay")
  end
  return true
end

function s_Common_RegionTransition:OnGameplayStartForTravel()
  _SP.Logger.Log(string.format("s_Common_RegionTransition:OnGameplayStartForTravel[Map:%s]", tostring(self.GameplayTravelTargetMapID)))
  self:RequestSwitchLevel(self.GameplayTravelTargetMapID, nil, nil, self.GameplayTravelLockNet)
end

function s_Common_RegionTransition:OnGameplayStopForTravel()
  _SP.Logger.Log(string.format("s_Common_RegionTransition:OnGameplayStopForTravel[Map:%s]", tostring(self.GameplayTravelTargetMapID)))
  self:ReleaseHoldForTravelToMap(self.GameplayTravelTargetMapID)
end

function s_Common_RegionTransition:RegisterConditionForTravel(CallbackObject, CallbackFunc)
  _SP.Logger.Log("s_Common_RegionTransition:RegisterConditionForTravel")
  if nil == CallbackObject or nil == CallbackFunc then
    _SP.Logger.LogError("s_Common_RegionTransition:RegisterConditionForTravel, CallbackObject or Func is nil")
    return
  end
  self:MakeWaitingList()
  CallbackFunc(CallbackObject, self.TravelConditionWaitingList)
  _SP.Logger.Log(string.format("s_Common_RegionTransition:RegisterConditionForTravel.WaitingList:%s", self.TravelConditionWaitingList:ToString()))
  self.TravelConditionWaitingList:StartCheck()
end

function s_Common_RegionTransition:ForceClearTravelCondition()
  _SP.Logger.Log("s_Common_RegionTransition:ForceClearTravelCondition")
  if self.TravelConditionWaitingList ~= nil then
    self.TravelConditionWaitingList:EmptyWaitingList()
  end
  if nil ~= self.GameplayTravelTargetMapID then
    self:OnGameplayStopForTravel()
  end
end

function s_Common_RegionTransition:ClearTravelCondition()
  _SP.Logger.Log("s_Common_RegionTransition:ClearTravelCondition")
  if self.TravelConditionWaitingList ~= nil then
    self.TravelConditionWaitingList:StopCheck()
    self.TravelConditionWaitingList:UnBindCallBack()
    self.TravelConditionWaitingList:EmptyWaitingList()
  end
  self.TravelConditionWaitingList = nil
end

function s_Common_RegionTransition:MakeWaitingList()
  if self.TravelConditionWaitingList ~= nil then
    return
  end
  self.TravelConditionWaitingList = _SP.DeclarationUtil.WaitingList("TravelMapCondition")
  self.TravelConditionWaitingList:BindCallBack(self, self.OnTravelConditionWaitingListOver)
  
  function self.TravelConditionWaitingList.BindCallBack()
    _SP.Logger.LogError("s_Common_RegionTransition:TravelConditionWaitingList.BindCallBack is reserved, external override is not allowed!")
  end
end

function s_Common_RegionTransition:OnTravelConditionWaitingListOver()
  local Data = self.CacheSwitchLevelData
  local PendingMapID = Data and Data.TargetMapID or nil
  _SP.Logger.Log(string.format("s_Common_RegionTransition:OnTravelConditionWaitingListOver[Map:%s]", tostring(PendingMapID)))
  if nil == PendingMapID then
    _SP.Logger.LogWarn("s_Common_RegionTransition:OnTravelConditionWaitingListOver. Do not try switch level,cached map id is nil!")
    return
  end
  self:ClearTravelCondition()
  self:RequestSwitchLevel(Data.TargetMapID, Data.TeleportPointID, Data.SavePointID, Data.bLockNet)
end

function s_Common_RegionTransition:ClearGameplayTravelState()
  if self.GameplayStartDelegateID ~= nil then
    local Dispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
    if Dispatcher then
      Dispatcher:UnRegisterLatestSystemStartPrepareDelegate(self.GameplayStartDelegateID)
    end
    self.GameplayStartDelegateID = nil
  end
  if nil ~= self.GameplayStopDelegateID then
    local Dispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
    if Dispatcher then
      Dispatcher:UnRegisterSystemDispatchEndDelegate(self.GameplayStopDelegateID)
    end
    self.GameplayStopDelegateID = nil
  end
  self:ClearTravelCondition()
  self.GameplayTravelTargetMapID = nil
  self.GameplayTravelLockNet = nil
end

function s_Common_RegionTransition:PrepareBeforeTravelMap(TargetMapID)
  _SP.Logger.Log(string.format("s_Common_RegionTransition:PrepareBeforeTravelMap[Map:%s]", tostring(TargetMapID)))
  self.OnTryTravelToMap:Broadcast(TargetMapID)
  _SP.GameSettingSystem:SaveCustomSettingForTravelToMap()
end

function s_Common_RegionTransition:RequestSwitchLevel(TargetMapID, teleportPointID, savePointID, bInLockNet)
  local bWaitingListEmpty = self.TravelConditionWaitingList == nil or self.TravelConditionWaitingList:CheckWaitingListIsEmpty()
  _SP.Logger.Log(string.format("s_Common_RegionTransition:RequestSwitchLevel[Map:%s].WaitingListEmpty=%s", tostring(TargetMapID), tostring(bWaitingListEmpty)))
  self.CacheSwitchLevelData = nil
  if not bWaitingListEmpty then
    self.CacheSwitchLevelData = {
      TargetMapID = TargetMapID,
      TeleportPointID = teleportPointID,
      SavePointID = savePointID,
      bLockNet = bInLockNet
    }
    _SP.Logger.Log(string.format("s_Common_RegionTransition:RequestSwitchLevel, Block by TravelConditionWaitingList[Map:%s] list:%s", tostring(TargetMapID), self.TravelConditionWaitingList:ToString()))
    return
  end
  self.EnterMapCore:RequestEnterMap(TargetMapID, teleportPointID, savePointID, bInLockNet)
  self.EnterMapCore:RegisterEnterMapMsgCallback(self, self.OnReceiveEnterMapMsg)
  self.ServerReadyMapID = nil
  self.ReceiveEnterMapMsgResult = nil
end

function s_Common_RegionTransition:OnReceiveEnterMapMsg(InEnterMapMsg)
  _SP.Logger.Log("s_Common_RegionTransition:OnReceiveEnterMapMsg")
  self.EnterMapCore:UnRegisterEnterMapMsgCallback(self)
  self:ReceiveEnterMapMsg(InEnterMapMsg)
  self.OnRecEnterMapMsgDelegate:ExecuteIfBind(InEnterMapMsg)
  self.OnRecEnterMapMsgDelegate:UnBind()
end

function s_Common_RegionTransition:ReceiveEnterMapMsg(InEnterMapMsg)
  _SP.Logger.Log("s_Common_RegionTransition:ReceiveEnterMapMsg")
  if 0 == InEnterMapMsg.result then
    self.ReceiveEnterMapMsgResult = true
  else
    self.ReceiveEnterMapMsgResult = false
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:ReceiveEnterMapMsg, result = %d", InEnterMapMsg.result))
    return
  end
  local IsNetMode = _SP.NetWork:IsNetMode()
  if not IsNetMode then
    self.ServerReadyMapID = InEnterMapMsg.map_id
    _SP.Logger.Log(string.format("s_Common_RegionTransition:ReceiveEnterMapMsg.Not NetMode, fake ServerReadyMapID=%s", tostring(self.ServerReadyMapID)))
  end
  self:TryRealSwitchLevel(InEnterMapMsg.map_id)
end

function s_Common_RegionTransition:OnServerMapReadyNtf(InMsg)
  _SP.Logger.Log(string.format("s_Common_RegionTransition:OnServerMapReadyNtf, InMsg.map_id = %s", tostring(InMsg.map_id)))
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  local SavePointSystem = LocationPointModule:GetSubModuleSystem("SavePoint")
  local SavePointID = SavePointSystem:SelectStartSavePoint(InMsg)
  local TeleportPointID = InMsg.teleport_id or 0
  local InitialCoordinatorSystem = self.ParentSubModule:GetSubModuleSystem("InitialCoordinator")
  local BornType, SpawnTransform = InitialCoordinatorSystem:PrepareSpawnTransform(InMsg)
  if self.WorldRegionSystemUE then
    self.WorldRegionSystemUE:SetSpawnInfo(SavePointID, TeleportPointID, SpawnTransform, BornType)
  else
    _SP.Logger.LogError(string.format("s_Common_RegionTransition:OnServerMapReadyNtf, WorldRegionSystemUE is nil"))
  end
  self.ServerReadyMapID = InMsg.map_id
  self:TryRealSwitchLevel(self.ServerReadyMapID)
end

function s_Common_RegionTransition:ClientSwitchLevel(TargetMapID, CurrentMapData, TargetMapData, TargetModuleType, LogStr)
  local bNeedChangeMainLevel = nil == CurrentMapData or TargetMapData.LevelPath ~= CurrentMapData.LevelPath
  _SP.NetWork:SetTargetMapID(TargetMapID)
  if bNeedChangeMainLevel then
    _SP.SceneManager:SwitchMainLevel(TargetMapData.LevelPath, TargetModuleType, false, TargetMapID)
  else
    _SP.Logger.Log(string.format("s_Common_RegionTransition:ClientSwitchLevel[%s], don't need change main level, TargetMapID = %s, CurrentMapID = %s", LogStr, tostring(TargetMapID), tostring(self.CurrentMapID)))
  end
end

function s_Common_RegionTransition:OnGameTimePeriodChange(NewTime, NewWeather)
  self.GameTimeID = NewTime
  self.GameWeatherID = NewWeather
  self.EnvironmentChanged = true
  _SP.Logger.Log(string.format("s_Common_RegionTransition: OnGameTimePeriodChange Time %s, Weather %s", tostring(self.GameTimeID), tostring(self.GameWeatherID)))
end

function s_Common_RegionTransition:OnGameWeatherChange(NewWeather)
  self.GameWeatherID = NewWeather
  self.EnvironmentChanged = true
  _SP.Logger.Log(string.format("s_Common_RegionTransition: OnGameWeatherChange Time %s, Weather %s", tostring(self.GameTimeID), tostring(self.GameWeatherID)))
end

function s_Common_RegionTransition:GetMoveType()
  return self.MoveState
end

function s_Common_RegionTransition:GetMoveVehicleType()
  return self.MoveVehicleType
end

function s_Common_RegionTransition:Construct_Track()
  self.MoveState = nil
  self.MoveVehicleType = 1
  self.bTrackMoveActive = false
  self.Track_MoveType = self.ParentSubModule.SubModuleConfig.TrackMoveType.Other
  self.Track_MoveVehicleType = 1
  self.Track_ResourceID = nil
  self.Track_SpecialMoveState = nil
  self.Track_MoveGaitState = nil
  self.Track_IsRiding = false
  self.Track_IsRidingFly = false
  self.Track_IsActiveVehicleDismount = false
end

function s_Common_RegionTransition:Initialize_Track()
  _SP.Logger.Log("s_Common_RegionTransition:Initialize_Track,CurrentModule:", self.CurrentMapData and tostring(self.CurrentMapData.ModuleType) or "Empty")
  if not self.CurrentMapData or self.CurrentMapData.ModuleType ~= _SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.CreateRole then
    self:StartTrackMove()
  end
end

function s_Common_RegionTransition:Active_Track()
  if self.bTrackMoveActive or not self.Track_SystemObserverModule then
    return
  end
  local SDS = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
  self.Track_SystemObserverModule:ForceUpdateObserverMonitor(SDS.SpecialMoveAccurate)
  self.Track_SystemObserverModule:ForceUpdateObserverMonitor(SDS.CommonMoveGait)
  self.Track_SystemObserverModule:ForceUpdateObserverMonitor(SDS.Riding)
  self.Track_SystemObserverModule:ForceUpdateObserverMonitor(SDS.RidingFly)
  self:TrackMove_RefreshMove()
  self.bTrackMoveActive = true
  self:TrackMove_ModeSwitch()
end

function s_Common_RegionTransition:UnInitialize_Track()
  self.bTrackMoveActive = false
  if not self.Track_SystemObserverModule then
    return
  end
  local SDS = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
  if self.Track_SpecialMoveAccurateHandle then
    self.Track_SystemObserverModule:UnRegisterStateChanged(SDS.SpecialMoveAccurate, self.Track_SpecialMoveAccurateHandle)
    self.Track_SpecialMoveAccurateHandle = nil
  end
  if self.Track_CommonMoveGaitHandle then
    self.Track_SystemObserverModule:UnRegisterStateChanged(SDS.CommonMoveGait, self.Track_CommonMoveGaitHandle)
    self.Track_CommonMoveGaitHandle = nil
  end
  if self.Track_RidingHandle then
    self.Track_SystemObserverModule:UnRegisterStateChanged(SDS.Riding, self.Track_RidingHandle)
    self.Track_RidingHandle = nil
  end
  if self.Track_RidingFlyHandle then
    self.Track_SystemObserverModule:UnRegisterStateChanged(SDS.RidingFly, self.Track_RidingFlyHandle)
    self.Track_RidingFlyHandle = nil
  end
  self.Track_SystemObserverModule = nil
end

function s_Common_RegionTransition:StartTrackMove()
  if self.Track_SystemObserverModule then
    self:UnInitialize_Track()
  end
  local SystemObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if not SystemObserverModule then
    _SP.Logger.LogWarn("s_Common_RegionTransition:StartTrackMove, SystemStateObserver not found")
    return
  end
  self.Track_SystemObserverModule = SystemObserverModule
  local SDS = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
  self.Track_SpecialMoveAccurateHandle = SystemObserverModule:RegisterStateChanged(SDS.SpecialMoveAccurate, self, self.OnTrack_SpecialMoveStateChanged)
  self.Track_CommonMoveGaitHandle = SystemObserverModule:RegisterStateChanged(SDS.CommonMoveGait, self, self.OnTrack_MoveGaitChanged)
  self.Track_RidingHandle = SystemObserverModule:RegisterStateChanged(SDS.Riding, self, self.OnTrack_RidingStateChanged)
  self.Track_RidingFlyHandle = SystemObserverModule:RegisterStateChanged(SDS.RidingFly, self, self.OnTrack_RidingFlyStateChanged)
  self.Track_IsRiding = SystemObserverModule:GetConditionState(SDS.Riding) or false
  self.Track_IsRidingFly = SystemObserverModule:GetConditionState(SDS.RidingFly) or false
  self.Track_SpecialMoveState = SystemObserverModule:GetConditionState(SDS.SpecialMoveAccurate)
  self.Track_MoveGaitState = SystemObserverModule:GetConditionState(SDS.CommonMoveGait)
  self.MoveState = self:Track_ComputeMoveType()
  self.MoveVehicleType = self:Track_ComputeVehicleType()
  _SP.Logger.Log("s_Common_RegionTransition:StartTrackMove")
end

function s_Common_RegionTransition:OnTrack_SpecialMoveStateChanged(newState, sourceType)
  self.Track_SpecialMoveState = newState
  self:TrackMove_ModeSwitch()
  if self.bTrackMoveActive and newState == UE.ECharacterSpecialMoveState.CS_SM_EnterFall then
    self:TrackDataReport_EdgeBreakthrough()
  end
end

function s_Common_RegionTransition:OnTrack_MoveGaitChanged(newState, sourceType)
  self.Track_MoveGaitState = newState
  self:TrackMove_ModeSwitch()
end

function s_Common_RegionTransition:OnTrack_RidingStateChanged(newState, sourceType)
  self.Track_IsRiding = newState
  self:TrackMove_ModeSwitch()
end

function s_Common_RegionTransition:OnTrack_RidingFlyStateChanged(newState, sourceType)
  self.Track_IsRidingFly = newState
  self:TrackMove_ModeSwitch()
end

function s_Common_RegionTransition:Track_ComputeMoveType()
  return WorldMoveUtil.GetMoveType(self.Track_SpecialMoveState, self.Track_MoveGaitState)
end

function s_Common_RegionTransition:Track_ComputeVehicleType()
  return WorldMoveUtil.GetVehicleType(self.Track_IsRiding, self.Track_IsRidingFly)
end

function s_Common_RegionTransition:Track_ComputeResourceID(specialMoveState)
  local ECSMS = UE.ECharacterSpecialMoveState
  if specialMoveState == ECSMS.CS_SM_HookMove then
    local SpecialMove = self:GetOtherSubModule("SpecialMove")
    if SpecialMove then
      local hookID = SpecialMove:GetCurrentHookID()
      return hookID and hookID >= 0 and hookID or nil
    end
  elseif specialMoveState == ECSMS.CS_SM_TrackFlying then
    local SpecialMove = self:GetOtherSubModule("SpecialMove")
    if SpecialMove then
      local trackFlyingID = SpecialMove:GetCurrentTrackFlyingID()
      return trackFlyingID and trackFlyingID >= 0 and trackFlyingID or nil
    end
  end
  return nil
end

function s_Common_RegionTransition:TrackMove_ComputeSwitchType(currentMoveType, beforeVehicleType, currentVehicleType)
  local TMT = self.ParentSubModule.SubModuleConfig.TrackMoveType
  local TVT = self.ParentSubModule.SubModuleConfig.TrackVehicleType
  local TST = self.ParentSubModule.SubModuleConfig.TrackSwitchType
  if currentMoveType == TMT.Crouch or currentMoveType == TMT.NarrowWalking then
    return TST.Passive
  end
  if (beforeVehicleType == TVT.GroundHorse or beforeVehicleType == TVT.FlyingHorse) and currentVehicleType == TVT.Human then
    local bIsActiveVehicleDismount = self.Track_IsActiveVehicleDismount
    self.Track_IsActiveVehicleDismount = false
    if bIsActiveVehicleDismount then
      return TST.Active
    end
    return TST.Passive
  end
  return TST.Active
end

function s_Common_RegionTransition:TrackMarkActiveVehicleDismount(bActive)
  self.Track_IsActiveVehicleDismount = bActive
end

function s_Common_RegionTransition:TrackMove_RefreshMove()
  local SystemObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if not SystemObserverModule then
    _SP.Logger.LogWarn("s_Common_RegionTransition:TrackMove_RefreshMove, SystemStateObserver not found")
    return
  end
  local SDS = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
  self.Track_MoveGaitState = SystemObserverModule:GetConditionState(SDS.CommonMoveGait)
  self.Track_SpecialMoveState = SystemObserverModule:GetConditionState(SDS.SpecialMoveAccurate)
  self.Track_IsRiding = SystemObserverModule:GetConditionState(SDS.Riding) or false
  self.Track_IsRidingFly = SystemObserverModule:GetConditionState(SDS.RidingFly) or false
  self:TrackMove_ModeSwitch()
end

function s_Common_RegionTransition:TrackMove_ModeSwitch_TravelMap()
  if not self.bTrackMoveActive then
    return
  end
  self.bTrackMoveActive = false
  local TMT = self.ParentSubModule.SubModuleConfig.TrackMoveType
  local beforeMoveType = self.Track_MoveType or TMT.Other
  local beforeVehicleType = self.Track_MoveVehicleType or 1
  local beforeResourceID = self.Track_ResourceID
  self.Track_MoveType = TMT.Other
  self.Track_MoveVehicleType = self.ParentSubModule.SubModuleConfig.TrackVehicleType.Human
  self.Track_ResourceID = nil
  self.MoveState = self.Track_MoveType
  self.MoveVehicleType = self.Track_MoveVehicleType
  if beforeMoveType ~= self.Track_MoveType or beforeVehicleType ~= self.Track_MoveVehicleType or nil ~= beforeResourceID then
    self:TrackDataReport_MoveModeSwitch(beforeMoveType, TMT.Other, beforeVehicleType, self.Track_MoveVehicleType, beforeResourceID, nil)
  end
end

function s_Common_RegionTransition:TrackMove_ModeSwitch()
  local newMoveType = self:Track_ComputeMoveType()
  local newVehicleType = self:Track_ComputeVehicleType()
  local newResourceID = self:Track_ComputeResourceID(self.Track_SpecialMoveState)
  self.MoveState = newMoveType
  self.MoveVehicleType = newVehicleType
  if not self.bTrackMoveActive then
    return
  end
  if newMoveType == self.Track_MoveType and newVehicleType == self.Track_MoveVehicleType and newResourceID == self.Track_ResourceID then
    return
  end
  local TMT = self.ParentSubModule.SubModuleConfig.TrackMoveType
  local beforeMoveType = self.Track_MoveType or TMT.Other
  local beforeVehicleType = self.Track_MoveVehicleType or 1
  local beforeResourceID = self.Track_ResourceID
  self.Track_MoveType = newMoveType
  self.Track_MoveVehicleType = newVehicleType
  self.Track_ResourceID = newResourceID
  self:TrackDataReport_MoveModeSwitch(beforeMoveType, newMoveType, beforeVehicleType, newVehicleType, beforeResourceID, newResourceID)
end

function s_Common_RegionTransition:TrackDataReport_MoveModeSwitch(MoveTypeBefore, CurrentMoveType, VehicleTypeBefore, CurrentVehicleType, ResourceIDBefore, CurrentResourceID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Move_Mode_Switch")
  event_data.move_type = CurrentMoveType
  event_data.move_type_before = MoveTypeBefore
  event_data.move_vehicle_type = CurrentVehicleType
  event_data.move_vehicle_type_before = VehicleTypeBefore
  event_data.resource_id = CurrentResourceID
  event_data.before_resource_id = ResourceIDBefore
  event_data.type = self:TrackMove_ComputeSwitchType(CurrentMoveType, VehicleTypeBefore, CurrentVehicleType)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Subregion_Move, config.SubCategoryType.Move_Mode_Switch, event_data)
end

function s_Common_RegionTransition:GetWorldIDByMapID(InMapID)
  return math.floor(InMapID / 1.0E9)
end

function s_Common_RegionTransition:NotifyMapIDChange(NewMapID, OldMapID)
  self.OnMapIDChange:Broadcast(NewMapID, OldMapID)
  local NewWorldID = self:GetWorldIDByMapID(NewMapID)
  local OldWorldID = self:GetWorldIDByMapID(OldMapID)
  if NewWorldID ~= OldWorldID then
    self.OnWorldIDChange:Broadcast(NewWorldID, OldWorldID)
  end
end

function s_Common_RegionTransition:TrackDataReport_Subregion(bEnter)
  local ReprotStr = "Subregion_EnterAndLeave"
  local config = _SP.TrackSystem.Config
  local SubregionID = bEnter and _SP.TrackSystem:UpdateActionID(ReprotStr) or _SP.TrackSystem:GetActionID(ReprotStr)
  local SubCategory = bEnter and config.SubCategoryType.Subregion_Enter or config.SubCategoryType.Subregion_Leave
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = SubregionID
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Subregion_Move, SubCategory, event_data)
end

function s_Common_RegionTransition:TrackDataReport_EdgeBreakthrough()
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Edge_Breakthrough, config.SubCategoryType.Edge_Breakthrough, {})
end

return s_Common_RegionTransition
