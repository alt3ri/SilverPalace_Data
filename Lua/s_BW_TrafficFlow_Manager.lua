local s_BW_TrafficFlow_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_TrafficFlow_Manager:OnConstruct(WaitingList)
  self.bTrafficFlowAssetsLoaded = false
  self.bTrafficFlowDisabledByWorldState = false
  self.bTrafficFlowDisabledByFunctionalState = false
  self.PlayerObstacleID = nil
  self.TransmitStartHandle = nil
  self.TransmitFinishHandle = nil
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.TrafficFlowAssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTrafficFlowAssetsPrepared, self, self.CPPCallBack_OnTrafficFlowAssetsPrepared)
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("TrafficFlow_Manager")
  end
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    local TrafficFlowConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_TrafficFlowConfig, "TrafficFlowConfigDAPath")
    TrafficFlowManager:SetConfigPath(TrafficFlowConfigPath)
    TrafficFlowManager:PrepareSystemAssets()
  end
end

function s_BW_TrafficFlow_Manager:GetTrafficFlowManager()
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local TrafficFlowManager = SystemManager and SystemManager:GetGameSystem(UE.UTrafficFlowManager.StaticClass()) or nil
  if nil == TrafficFlowManager then
    _SP.Logger.LogWarn("TrafficFlowManager is nil")
  end
  return TrafficFlowManager
end

function s_BW_TrafficFlow_Manager:OnInitialize(WaitingList)
  self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if nil == TrafficFlowManager then
    return
  end
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    self.TransmitStartHandle = TransmitModule:RegisterOnTransmitStart(self, self.OnTransmitStart)
    self.TransmitFinishHandle = TransmitModule:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinish)
  end
  TrafficFlowManager:InitializeSystem()
  TrafficFlowManager:OnSystemPostInitialize()
  self:OnScaleLevelChanged()
  TrafficFlowManager:SetTrafficSystemEnabled(true)
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= self.InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.TrafficEditMode
    self.InstanceStateChangedEventID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChanged)
  end
  self.GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
  if self.GameBigWorldTime then
    self.TimePeriodChangeListener = self.GameBigWorldTime:RegisterGameTimePeriodChange(self, self.OnGameTimePeriodChange)
    self.WeatherChangeListener = self.GameBigWorldTime:RegisterGameWeatherChange(self, self.OnGameWeatherChange)
    self:SyncCurrentTODPeriodAndWeather()
  else
    _SP.Logger.LogWarn("s_BW_TrafficFlow_Manager:OnInitialize GameBigWorldTime is nil")
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.TrafficFlowEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.TrafficFlow, self, self.OnTrafficFlowStateChanged)
  end
  self:GMAddDebugPanel()
end

function s_BW_TrafficFlow_Manager:OnTransmitStart()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetLoading(true)
  end
end

function s_BW_TrafficFlow_Manager:OnTransmitFinish(TransmitFinishData)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetLoading(false)
  end
end

function s_BW_TrafficFlow_Manager:OnScaleLevelChanged()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local Config = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig
  local PlatformConfig = Config and Config[ScalePlatform]
  local LevelConfig = PlatformConfig and PlatformConfig[ScaleLevel]
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetScalePlatformAndLevel(ScalePlatform, ScaleLevel)
  end
  if nil == LevelConfig then
    _SP.Logger.LogWarn(string.format("[TrafficFlow] Missing scale config, Platform=%s, Level=%s", tostring(ScalePlatform), tostring(ScaleLevel)))
    return
  end
  if TrafficFlowManager then
    TrafficFlowManager:UpdateScaleLevelConfig(LevelConfig.MaxVehicleDataCount, LevelConfig.MaxAcquirePerFrame, LevelConfig.NiagaraEnableDistance, LevelConfig.SpawnRangeDistance, LevelConfig.NearDistance, LevelConfig.MidDistance, LevelConfig.FarDistance, LevelConfig.MaxDataDistance, LevelConfig.HysteresisDistance)
    TrafficFlowManager:UpdatePassengerMaxPoolSize(LevelConfig.PassengerMaxPoolSize)
    TrafficFlowManager:UpdateStaticMeshPoolCapacity(LevelConfig.StaticMeshPoolCapacity)
    TrafficFlowManager:UpdateLightConfig(LevelConfig.MaxLightVehicleCount, LevelConfig.PointMaxCreatePerFrame, LevelConfig.SpotMaxCreatePerFrame)
    TrafficFlowManager:UpdateNiagaraConfig(LevelConfig.NiagaraPoolCapacity, LevelConfig.bEnableNiagara)
  end
end

function s_BW_TrafficFlow_Manager:CPPCallBack_OnTrafficFlowAssetsPrepared()
  _SP.Logger.Log("[TrafficFlow] assets prepared")
  self.bTrafficFlowAssetsLoaded = true
  self:TryReleaseWaitingList()
end

function s_BW_TrafficFlow_Manager:TryReleaseWaitingList()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_TrafficFlow_Manager:OnActive()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:ActivateSystem()
  end
  self:SyncCurrentTODPeriodAndWeather()
end

function s_BW_TrafficFlow_Manager:OnClear(WaitingList)
  self.bTrafficFlowDisabledByWorldState = false
  if self.OnScaleLevelChangedBindID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
    self.OnScaleLevelChangedBindID = nil
  end
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetTrafficSystemEnabled(false)
  end
end

function s_BW_TrafficFlow_Manager:OnUnInitialize()
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    if nil ~= self.TransmitStartHandle then
      TransmitModule:UnRegisterOnTransmitStart(self.TransmitStartHandle)
      self.TransmitStartHandle = nil
    end
    if nil ~= self.TransmitFinishHandle then
      TransmitModule:UnRegisterOnTransmitFinishWithData(self.TransmitFinishHandle)
      self.TransmitFinishHandle = nil
    end
  end
  self.TransmitStartHandle = nil
  self.TransmitFinishHandle = nil
  self.bTrafficFlowDisabledByWorldState = false
  self.bTrafficFlowDisabledByFunctionalState = false
  if self.SystemStateObserver and self.TrafficFlowEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.TrafficFlowEnableHandle)
  end
  self.TrafficFlowEnableHandle = nil
  self.SystemStateObserver = nil
  if self.OnScaleLevelChangedBindID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
    self.OnScaleLevelChangedBindID = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  if self.OnLeaveWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
    self.OnLeaveWorldStateHandle = nil
  end
  if self.TrafficFlowAssetsPreparedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.TrafficFlowAssetsPreparedID)
    self.TrafficFlowAssetsPreparedID = nil
  end
  if self.GameBigWorldTime then
    if self.TimePeriodChangeListener then
      self.GameBigWorldTime:UnregisterGameTimePeriodChange(self.TimePeriodChangeListener)
      self.TimePeriodChangeListener = nil
    end
    if self.WeatherChangeListener then
      self.GameBigWorldTime:UnregisterGameWeatherChange(self.WeatherChangeListener)
      self.WeatherChangeListener = nil
    end
  end
  self.GameBigWorldTime = nil
  if nil ~= self.InstanceSystem and nil ~= self.InstanceStateChangedEventID then
    self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangedEventID)
    self.InstanceStateChangedEventID = nil
  end
  self.InstanceSystem = nil
  self.SystemNameIndex = nil
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:DeactivateSystem()
  end
  self.PlayerObstacleID = nil
end

function s_BW_TrafficFlow_Manager:OnInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local bActive = InstanceState == UE.ESPLEInstancesState.Active
  local bDeactive = InstanceState == UE.ESPLEInstancesState.Deactive
  if not bActive and not bDeactive then
    return
  end
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if nil == TrafficFlowManager then
    return
  end
  if not InstanceIDs then
    return
  end
  for _, InstanceID in pairs(InstanceIDs) do
    if InstanceID > 0 and InstanceID <= 2147483647 then
      if bActive then
        TrafficFlowManager:RegisterRouteFromLua(InstanceID)
      elseif bDeactive then
        TrafficFlowManager:UnregisterRouteFromLua(InstanceID)
      end
    end
  end
end

function s_BW_TrafficFlow_Manager:SetTrafficFlowSystemEnabled(bEnable)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetTrafficSystemEnabled(bEnable)
  end
end

function s_BW_TrafficFlow_Manager:OnTrafficFlowStateChanged(bDisable)
  self.bTrafficFlowDisabledByFunctionalState = bDisable
  self:SetTrafficFlowSystemEnabled(not bDisable and not self.bTrafficFlowDisabledByWorldState)
end

function s_BW_TrafficFlow_Manager:OnEnterWorldState(fromState, toState)
  local ToEWS = toState and toState.EWS
  if ToEWS == UE.EWorldState.EWS_PreFight and not self.bTrafficFlowDisabledByWorldState then
    _SP.Logger.Log("[TrafficFlow] OnEnterWorldState: PreFight - DisableSystem + HideVehicles")
    if self.SystemStateObserver then
      self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.TrafficFlow, true, "s_BW_TrafficFlow_Manager")
    end
    self.bTrafficFlowDisabledByWorldState = true
  end
end

function s_BW_TrafficFlow_Manager:OnLeaveWorldState(fromState, toState)
  if self.bTrafficFlowDisabledByWorldState ~= true then
    return
  end
  local FromEWS = fromState and fromState.EWS
  local ToEWS = toState and toState.EWS
  local Manager = self
  
  local function callFunc()
    _SP.Logger.Log("[TrafficFlow] OnLeaveWorldState: \232\167\163\233\153\164\230\136\152\230\150\151\231\166\129\231\148\168")
    Manager.bTrafficFlowDisabledByWorldState = false
    if Manager.SystemStateObserver then
      Manager.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.TrafficFlow, false, "s_BW_TrafficFlow_Manager")
    end
  end
  
  if ToEWS == UE.EWorldState.EWS_Normal then
    callFunc()
  elseif FromEWS == UE.EWorldState.EWS_Fight and ToEWS ~= UE.EWorldState.EWS_PostFight and ToEWS ~= UE.EWorldState.EWS_UISystem then
    callFunc()
  elseif FromEWS == UE.EWorldState.EWS_PostFight then
    callFunc()
  elseif FromEWS == UE.EWorldState.EWS_Die then
    callFunc()
  end
end

function s_BW_TrafficFlow_Manager:SyncCurrentTODPeriodAndWeather()
  if self.GameBigWorldTime == nil then
    return
  end
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetCurrentTODPeriodAndWeather(self.GameBigWorldTime:GetCurrentGameTimePeriod(), self.GameBigWorldTime:GetCurrentGameWeather())
  end
end

function s_BW_TrafficFlow_Manager:OnGameTimePeriodChange(NewTimePeriod, NewWeather)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetCurrentTODPeriodAndWeather(NewTimePeriod, NewWeather)
  end
end

function s_BW_TrafficFlow_Manager:OnGameWeatherChange(NewWeather)
  if self.GameBigWorldTime == nil then
    return
  end
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetCurrentTODPeriodAndWeather(self.GameBigWorldTime:GetCurrentGameTimePeriod(), NewWeather)
  end
end

function s_BW_TrafficFlow_Manager:IsTrafficFlowSystemActive()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  return nil ~= TrafficFlowManager and TrafficFlowManager:GetIsSystemActive()
end

function s_BW_TrafficFlow_Manager:IsTrafficFlowSystemEnabled()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  return nil ~= TrafficFlowManager and TrafficFlowManager:GetIsSystemEnabled()
end

function s_BW_TrafficFlow_Manager:RegisterObstacleActor(Actor, Radius)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if nil == TrafficFlowManager or nil == Actor then
    return 0
  end
  return TrafficFlowManager:RegisterObstacleActor(Actor, Radius or 100.0)
end

function s_BW_TrafficFlow_Manager:RegisterObstacleTransform(Transform, Radius)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if nil == TrafficFlowManager or nil == Transform then
    return 0
  end
  return TrafficFlowManager:RegisterObstacleTransform(Transform, Radius or 100.0)
end

function s_BW_TrafficFlow_Manager:UpdateObstacleTransform(ObstacleID, NewTransform)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  ObstacleID = tonumber(ObstacleID)
  if not (nil ~= TrafficFlowManager and ObstacleID) or ObstacleID <= 0 or nil == NewTransform then
    return false
  end
  return TrafficFlowManager:UpdateObstacleTransform(ObstacleID, NewTransform)
end

function s_BW_TrafficFlow_Manager:DeleteObstacle(ObstacleID)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  ObstacleID = tonumber(ObstacleID)
  if not (nil ~= TrafficFlowManager and ObstacleID) or ObstacleID <= 0 then
    return false
  end
  return TrafficFlowManager:DeleteObstacle(ObstacleID)
end

function s_BW_TrafficFlow_Manager:GMAddDebugPanel()
  local BoxContent_Minimap = {
    "DrawTrafficFlowMinimap",
    "HideTrafficFlowMinimap"
  }
  local ScrollBoxInfo_Minimap = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_Minimap
  }
  local BoxContent_WorldDebug = {
    "ShowTrafficFlowWorldDebug",
    "HideTrafficFlowWorldDebug"
  }
  local ScrollBoxInfo_WorldDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_WorldDebug
  }
  local BoxContent_ObstacleDebug = {
    "ShowTrafficFlowObstacleDebug",
    "HideTrafficFlowObstacleDebug"
  }
  local ScrollBoxInfo_ObstacleDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_ObstacleDebug
  }
  local BoxContent_StateInfo = {
    "ShowTrafficFlowStateInfo",
    "HideTrafficFlowStateInfo"
  }
  local ScrollBoxInfo_StateInfo = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_StateInfo
  }
  local BoxContent_VehicleCountInfo = {
    "OpenVehicleCountInfo",
    "CloseVehicleCountInfo"
  }
  local ScrollBoxInfo_VehicleCountInfo = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_VehicleCountInfo
  }
  local BoxContent_VehicleDebugLog = {
    "EnableTrafficFlowVehicleDebugLog",
    "DisableTrafficFlowVehicleDebugLog"
  }
  local ScrollBoxInfo_VehicleDebugLog = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_VehicleDebugLog
  }
  local InputData_TODPeriod = {
    type = "input",
    hinttext = "TOD Period: 1 Morning, 2 Noon, 3 Dusk, 4 Night, 5 EarlyNight",
    width = 300,
    value = "4"
  }
  local InputData_Weather = {
    type = "input",
    hinttext = "Weather: 1 Sunny, 2 Rainy, 3 AfterRain, 4 Foggy",
    width = 300,
    value = "1"
  }
  local InputData_Scale = {
    type = "input",
    hinttext = "input TrafficFlow DrawDebugScale here",
    width = 500,
    value = "0.03"
  }
end

function s_BW_TrafficFlow_Manager:OnTrafficSystemEnableCheckbox(bEnable)
  self:SetTrafficFlowSystemEnabled(bEnable)
end

function s_BW_TrafficFlow_Manager:DrawTrafficFlowMinimap()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:DrawMinimap()
    _SP.Logger.Log("[TrafficFlow] Minimap Enabled")
  end
end

function s_BW_TrafficFlow_Manager:HideTrafficFlowMinimap()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:HideMinimap()
    _SP.Logger.Log("[TrafficFlow] Minimap Disabled")
  end
end

function s_BW_TrafficFlow_Manager:SetTrafficFlowDrawDebugScale(Scale)
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetDrawDebugScale(tonumber(Scale))
    _SP.Logger.LogFormat("[TrafficFlow] DrawDebugScale set to %s", tostring(Scale))
  end
end

function s_BW_TrafficFlow_Manager:ShowTrafficFlowWorldDebug()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:ShowWorldDebug()
    _SP.Logger.Log("[TrafficFlow] WorldDebug Enabled")
  end
end

function s_BW_TrafficFlow_Manager:HideTrafficFlowWorldDebug()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:HideWorldDebug()
    _SP.Logger.Log("[TrafficFlow] WorldDebug Disabled")
  end
end

function s_BW_TrafficFlow_Manager:ShowTrafficFlowObstacleDebug()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:ShowObstacleDebug()
    _SP.Logger.Log("[TrafficFlow] ObstacleDebug Enabled")
  end
end

function s_BW_TrafficFlow_Manager:HideTrafficFlowObstacleDebug()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:HideObstacleDebug()
    _SP.Logger.Log("[TrafficFlow] ObstacleDebug Disabled")
  end
end

function s_BW_TrafficFlow_Manager:GetCurrentPlayerObstacleTransform()
  local World = _SP.GetWorld()
  if nil == World then
    _SP.Logger.LogWarn("[TrafficFlow] World is nil")
    return nil
  end
  local PlayerPawn = UE.UGameplayStatics.GetPlayerPawn(World, 0)
  if nil == PlayerPawn or not PlayerPawn:IsValid() then
    _SP.Logger.LogWarn("[TrafficFlow] Player pawn is invalid")
    return nil
  end
  local Location = PlayerPawn:K2_GetActorLocation()
  local Rotation = PlayerPawn:K2_GetActorRotation()
  if nil == Location or nil == Rotation then
    _SP.Logger.LogWarn("[TrafficFlow] Player transform is invalid")
    return nil
  end
  return _SP.TypeConversion.NewTransform(Location, Rotation)
end

function s_BW_TrafficFlow_Manager:AddOrUpdateTrafficFlowPlayerObstacle()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  local Transform = self:GetCurrentPlayerObstacleTransform()
  if nil == TrafficFlowManager or nil == Transform then
    return
  end
  local ObstacleID = tonumber(self.PlayerObstacleID)
  if ObstacleID and ObstacleID > 0 then
    if TrafficFlowManager:UpdateObstacleTransform(ObstacleID, Transform) then
      _SP.Logger.LogFormat("[TrafficFlow] Player obstacle updated, ID=%d", ObstacleID)
      return
    end
    self.PlayerObstacleID = nil
  end
  local NewObstacleID = self:RegisterObstacleTransform(Transform)
  if NewObstacleID and tonumber(NewObstacleID) and tonumber(NewObstacleID) > 0 then
    self.PlayerObstacleID = NewObstacleID
    _SP.Logger.LogFormat("[TrafficFlow] Player obstacle registered, ID=%d", tonumber(NewObstacleID))
  end
end

function s_BW_TrafficFlow_Manager:UpdateTrafficFlowPlayerObstacle()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  local Transform = self:GetCurrentPlayerObstacleTransform()
  local ObstacleID = tonumber(self.PlayerObstacleID)
  if not (nil ~= TrafficFlowManager and nil ~= Transform and ObstacleID) or ObstacleID <= 0 then
    _SP.Logger.LogWarn("[TrafficFlow] Player obstacle ID is invalid")
    return
  end
  if TrafficFlowManager:UpdateObstacleTransform(ObstacleID, Transform) then
    _SP.Logger.LogFormat("[TrafficFlow] Player obstacle updated, ID=%d", ObstacleID)
  else
    self.PlayerObstacleID = nil
    _SP.Logger.LogWarn("[TrafficFlow] Player obstacle update failed")
  end
end

function s_BW_TrafficFlow_Manager:DeleteTrafficFlowPlayerObstacle()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  local ObstacleID = tonumber(self.PlayerObstacleID)
  if not (nil ~= TrafficFlowManager and ObstacleID) or ObstacleID <= 0 then
    _SP.Logger.LogWarn("[TrafficFlow] Player obstacle ID is invalid")
    return
  end
  TrafficFlowManager:DeleteObstacle(ObstacleID)
  self.PlayerObstacleID = nil
  _SP.Logger.LogFormat("[TrafficFlow] Player obstacle deleted, ID=%d", ObstacleID)
end

function s_BW_TrafficFlow_Manager:ShowTrafficFlowStateInfo()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:ShowStateInfo()
    _SP.Logger.Log("[TrafficFlow] StateInfo Enabled")
  end
end

function s_BW_TrafficFlow_Manager:HideTrafficFlowStateInfo()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:HideStateInfo()
    _SP.Logger.Log("[TrafficFlow] StateInfo Disabled")
  end
end

function s_BW_TrafficFlow_Manager:EnableTrafficFlowVehicleDebugLog()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:EnableVehicleDebugLog()
    _SP.Logger.Log("TrafficFlowDebug01: Vehicle debug log enabled")
  end
end

function s_BW_TrafficFlow_Manager:DisableTrafficFlowVehicleDebugLog()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:DisableVehicleDebugLog()
    _SP.Logger.Log("TrafficFlowDebug01: Vehicle debug log disabled")
  end
end

function s_BW_TrafficFlow_Manager:SetTrafficFlowTOD(TODPeriod, Weather)
  TODPeriod = tonumber(TODPeriod)
  Weather = tonumber(Weather)
  if not (TODPeriod and 0 == TODPeriod % 1 and not (TODPeriod < 1) and not (TODPeriod > 5) and Weather) or 0 ~= Weather % 1 or Weather < 1 or Weather > 4 then
    _SP.Logger.LogWarn("[TrafficFlow] Invalid TOD period or weather")
    return
  end
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:SetCurrentTODPeriodAndWeather(TODPeriod, Weather)
    _SP.Logger.LogFormat("[TrafficFlow] TOD period=%d, weather=%d", TODPeriod, Weather)
  end
end

function s_BW_TrafficFlow_Manager:OpenVehicleCountInfo()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:OpenVehicleCountInfo()
  end
end

function s_BW_TrafficFlow_Manager:CloseVehicleCountInfo()
  local TrafficFlowManager = self:GetTrafficFlowManager()
  if TrafficFlowManager then
    TrafficFlowManager:CloseVehicleCountInfo()
  end
end

return s_BW_TrafficFlow_Manager
