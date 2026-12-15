local s_BW_PT_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PlayerTransitStateEventTypeMultiplier = 100

function s_BW_PT_Manager:OnConstruct(WaitingList)
  self.OnPlayerTransitStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bPlayerInTransit = false
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.TramAssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTramAssetsPrepared, self, self.CPPCallBack_OnTramAssetsPrepared)
  self.TramSystemPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTramSystemPrepared, self, self.CPPCallBack_OnTramSystemPrepared)
  self.CableCarAssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCableCarAssetsPrepared, self, self.CPPCallBack_OnCableCarAssetsPrepared)
  self.CableCarSystemPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCableCarSystemPrepared, self, self.CPPCallBack_OnCableCarSystemPrepared)
  self.PlayerTransitStateChangeID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPublicTransitPlayerVehicleStateChanged, self, self.CPPCallBack_OnPlayerTransitStateChange)
  local TramConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PublicTransitConfig, "TramConfigDAPath")
  local CableCarConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PublicTransitConfig, "CableCarConfigDAPath")
  local TramSystem = self:GetTramSystem()
  if TramSystem and TramConfigPath then
    TramSystem:SetConfigPath(TramConfigPath)
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem and CableCarConfigPath then
    CableCarSystem:SetConfigPath(CableCarConfigPath)
  end
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("PublicTransit_Manager")
  end
  if TramSystem then
    TramSystem:PrepareSystemAssets()
  end
  if CableCarSystem then
    CableCarSystem:PrepareSystemAssets()
  end
  self.bTramAssetsLoaded = false
  self.bCableCarAssetsLoaded = false
  self.bTramSystemPrepared = false
  self.bCableCarSystemPrepared = false
  self.bTransitDisabledByWorldState = false
  self.NextDynamicObstacleID = 0
  self.DynamicObstacleIDMap = {}
  self.PlayerObstacleID = nil
end

function s_BW_PT_Manager:OnInitialize(WaitingList)
  if WaitingList then
    self.WaitingListHandleInitialize = WaitingList:RegisterWaitingList("PublicTransit_ManagerInitialize")
  end
  self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  local CurrentWorldID = 0
  local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegion then
    CurrentWorldID = WorldRegion:GetCurrentWorldID()
  end
  self.GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
  if not self.GameBigWorldTime then
    _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:OnInitialize GameBigWorldTime is nil")
  else
    self.GameBigWorldTime:RegisterGameTimePeriodChange(self, self.OnGameTimePeriodChange)
  end
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:InitializeSystem()
    TramSystem:OnSystemPostInitialize()
    TramSystem:SetWorldID(CurrentWorldID)
    TramSystem:EnableSystem()
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:InitializeSystem()
    CableCarSystem:OnSystemPostInitialize()
    CableCarSystem:SetWorldID(CurrentWorldID)
    CableCarSystem:EnableSystem()
  end
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  self.TramInstanceStateChangedBindID = nil
  self.CableCarInstanceStateChangedBindID = nil
  if self.InstanceSystem then
    self.TramSystemNameIndex = UE.ESPLESystemType.TramEditMode
    self.TramInstanceStateChangedBindID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.TramSystemNameIndex, self, self.OnTramInstanceStateChanged)
    self.CableCarSystemNameIndex = UE.ESPLESystemType.CableCarEditMode
    self.CableCarInstanceStateChangedBindID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.CableCarSystemNameIndex, self, self.OnCableCarInstanceStateChanged)
  end
  self:OnScaleLevelChanged()
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.TramEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Tram, self, self.OnTramStateChanged)
    self.CableCarEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CableCar, self, self.OnCableCarStateChanged)
  end
  self:GMAddDebugPanel()
end

function s_BW_PT_Manager:OnActive()
  local GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:ActivateSystem()
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:ActivateSystem()
  end
  if GameBigWorldTimeModule then
    if TramSystem then
      TramSystem:SetCurrentTODPeriodAndWeather(GameBigWorldTimeModule:GetCurrentGameTimePeriod(), GameBigWorldTimeModule:GetCurrentGameWeather())
    end
    if CableCarSystem then
      CableCarSystem:SetCurrentTODPeriodAndWeather(GameBigWorldTimeModule:GetCurrentGameTimePeriod(), GameBigWorldTimeModule:GetCurrentGameWeather())
    end
  end
end

function s_BW_PT_Manager:OnClear(WaitingList)
  _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:DisableSystem()
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:DisableSystem()
  end
end

function s_BW_PT_Manager:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
  _SP.CppEventCenter:UnRegisterCppEvent(self.TramAssetsPreparedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.TramSystemPreparedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.CableCarAssetsPreparedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.CableCarSystemPreparedID)
  if self.PlayerTransitStateChangeID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PlayerTransitStateChangeID)
    self.PlayerTransitStateChangeID = nil
  end
  self.bPlayerInTransit = false
  if self.InstanceSystem then
    if self.TramInstanceStateChangedBindID then
      self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.TramSystemNameIndex, self.TramInstanceStateChangedBindID)
      self.TramInstanceStateChangedBindID = nil
    end
    if self.CableCarInstanceStateChangedBindID then
      self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.CableCarSystemNameIndex, self.CableCarInstanceStateChangedBindID)
      self.CableCarInstanceStateChangedBindID = nil
    end
  end
  if self.SystemStateObserver then
    if self.TramEnableHandle then
      self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.TramEnableHandle)
      self.TramEnableHandle = nil
    end
    if self.CableCarEnableHandle then
      self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.CableCarEnableHandle)
      self.CableCarEnableHandle = nil
    end
  end
  local DynamicObstacleIDs = {}
  for ObstacleID in pairs(self.DynamicObstacleIDMap) do
    DynamicObstacleIDs[#DynamicObstacleIDs + 1] = ObstacleID
  end
  for _, ObstacleID in ipairs(DynamicObstacleIDs) do
    self:DeleteObstacle(ObstacleID)
  end
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:DeactivateSystem()
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:DeactivateSystem()
  end
  self.DynamicObstacleIDMap = {}
  self.NextDynamicObstacleID = 0
  self.PlayerObstacleID = nil
end

function s_BW_PT_Manager:OnTramInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.TramSystemNameIndex then
    return
  end
  local TramSystem = self:GetTramSystem()
  if not TramSystem then
    return
  end
  if not InstanceIDs then
    return
  end
  local bActive = InstanceState == UE.ESPLEInstancesState.Active
  local bDeactive = InstanceState == UE.ESPLEInstancesState.Deactive
  if not bActive and not bDeactive then
    return
  end
  for _, RouteID in pairs(InstanceIDs) do
    if bActive then
      TramSystem:ActivateRoute(RouteID)
    elseif bDeactive then
      TramSystem:DeactivateRoute(RouteID)
    end
  end
end

function s_BW_PT_Manager:OnCableCarInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.CableCarSystemNameIndex then
    return
  end
  local CableCarSystem = self:GetCableCarSystem()
  if not CableCarSystem then
    return
  end
  local bActive = InstanceState == UE.ESPLEInstancesState.Active
  local bDeactive = InstanceState == UE.ESPLEInstancesState.Deactive
  if not bActive and not bDeactive then
    return
  end
  if not InstanceIDs then
    return
  end
  for _, RouteID in pairs(InstanceIDs) do
    if bActive then
      CableCarSystem:ActivateRoute(RouteID)
    elseif bDeactive then
      CableCarSystem:DeactivateRoute(RouteID)
    end
  end
end

function s_BW_PT_Manager:CPPCallBack_OnTramAssetsPrepared()
  _SP.Logger.Log("[PublicTransit] Tram assets prepared")
  self.bTramAssetsLoaded = true
  self:TryReleaseWaitingList()
end

function s_BW_PT_Manager:CPPCallBack_OnTramSystemPrepared()
  _SP.Logger.Log("[PublicTransit] Tram system prepared")
  self.bTramSystemPrepared = true
  self:TryReleaseInitializeWaitingList()
end

function s_BW_PT_Manager:CPPCallBack_OnCableCarAssetsPrepared()
  _SP.Logger.Log("[PublicTransit] CableCar assets prepared")
  self.bCableCarAssetsLoaded = true
  self:TryReleaseWaitingList()
end

function s_BW_PT_Manager:CPPCallBack_OnCableCarSystemPrepared()
  _SP.Logger.Log("[PublicTransit] CableCar system prepared")
  self.bCableCarSystemPrepared = true
  self:TryReleaseInitializeWaitingList()
end

function s_BW_PT_Manager:CPPCallBack_OnPlayerTransitStateChange(Param)
  local TransitType = math.floor(Param / PlayerTransitStateEventTypeMultiplier)
  local bEntered = 1 == Param % PlayerTransitStateEventTypeMultiplier
  self.bPlayerInTransit = bEntered
  _SP.Logger.Log("[PublicTransit] PlayerTransitStateChange: TransitType=" .. tostring(TransitType) .. ", bEntered=" .. tostring(bEntered))
  self.OnPlayerTransitStateChange:Broadcast(TransitType, bEntered)
end

function s_BW_PT_Manager:RegisterOnPlayerTransitStateChangeEvent(LuaObject, Callback, ...)
  if self.OnPlayerTransitStateChange then
    return self.OnPlayerTransitStateChange:Register(LuaObject, Callback, ...)
  end
  return nil
end

function s_BW_PT_Manager:UnRegisterOnPlayerTransitStateChangeEvent(BindID)
  if self.OnPlayerTransitStateChange then
    self.OnPlayerTransitStateChange:UnRegister(BindID)
  end
end

function s_BW_PT_Manager:TryReleaseWaitingList()
  if self.bTramAssetsLoaded and self.bCableCarAssetsLoaded and self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_PT_Manager:TryReleaseInitializeWaitingList()
  if self.bTramSystemPrepared and self.bCableCarSystemPrepared and self.WaitingListHandleInitialize then
    self.WaitingListHandleInitialize:OnWaitingOver()
    self.WaitingListHandleInitialize = nil
  end
end

function s_BW_PT_Manager:OnScaleLevelChanged()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local TramConfig = self.ParentSubModule.SubModuleConfig.DynamicTramScaleConfig
  local TramPlatformConfig = TramConfig and TramConfig[ScalePlatform]
  local TramLevelConfig = TramPlatformConfig and TramPlatformConfig[ScaleLevel] or nil
  self:SetTramScaleConfig(ScalePlatform, ScaleLevel, TramLevelConfig, TramPlatformConfig and TramPlatformConfig.bSetCastInsetShadow)
  local CableCarConfig = self.ParentSubModule.SubModuleConfig.DynamicCableCarScaleConfig
  local CableCarPlatformConfig = CableCarConfig and CableCarConfig[ScalePlatform]
  local CableCarLevelConfig = CableCarPlatformConfig and CableCarPlatformConfig[ScaleLevel] or nil
  self:SetCableCarScaleConfig(ScalePlatform, ScaleLevel, CableCarLevelConfig, CableCarPlatformConfig and CableCarPlatformConfig.bSetCastInsetShadow)
end

function s_BW_PT_Manager:SetTramScaleConfig(ScalePlatform, ScaleLevel, TramLevelConfig, bSetCastInsetShadow)
  if nil == TramLevelConfig then
    _SP.Logger.LogWarn(string.format("[PublicTransit] Invalid Tram scale config: platform=%d level=%d", ScalePlatform, ScaleLevel))
    return
  end
  local TramSystem = self:GetTramSystem()
  if nil == TramSystem then
    return
  end
  TramSystem:SetShowShadow(TramLevelConfig.bShowShadow)
  TramSystem:SetCastInsetShadow(bSetCastInsetShadow)
  TramSystem:SetScalePlatformAndLevel(ScalePlatform, ScaleLevel)
  TramSystem:OverrideLODConfig(TramLevelConfig.NearDistance, TramLevelConfig.MidDistance, TramLevelConfig.FarDistance, TramLevelConfig.NearHysteresis, TramLevelConfig.MidHysteresis, TramLevelConfig.FarHysteresis, TramLevelConfig.FOVExpandDegrees)
  TramSystem:OverrideLightConfig(TramLevelConfig.MaxLightVehicleCount, TramLevelConfig.MaxCreatePerFrame, TramLevelConfig.EnableLightDistance, 0)
end

function s_BW_PT_Manager:SetCableCarScaleConfig(ScalePlatform, ScaleLevel, CableCarLevelConfig, bSetCastInsetShadow)
  if nil == CableCarLevelConfig then
    _SP.Logger.LogWarn(string.format("[PublicTransit] Invalid CableCar scale config: platform=%d level=%d", ScalePlatform, ScaleLevel))
    return
  end
  local CableCarSystem = self:GetCableCarSystem()
  if nil == CableCarSystem then
    return
  end
  CableCarSystem:SetShowShadow(CableCarLevelConfig.bShowShadow)
  CableCarSystem:SetCastInsetShadow(bSetCastInsetShadow)
  CableCarSystem:SetScalePlatformAndLevel(ScalePlatform, ScaleLevel)
  CableCarSystem:OverrideLODConfig(CableCarLevelConfig.NearDistance, CableCarLevelConfig.MidDistance, CableCarLevelConfig.FarDistance, CableCarLevelConfig.NearHysteresis, CableCarLevelConfig.MidHysteresis, CableCarLevelConfig.FarHysteresis, CableCarLevelConfig.FOVExpandDegrees)
  CableCarSystem:OverrideLightConfig(CableCarLevelConfig.MaxLightVehicleCount, CableCarLevelConfig.MaxCreatePerFrame, CableCarLevelConfig.EnableLightDistance, 0)
end

function s_BW_PT_Manager:GetTramSystem()
  local TramSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UTramSystem.StaticClass())
  if nil == TramSystem then
    _SP.Logger.LogWarn("TramSystem is nil")
    return nil
  end
  return TramSystem
end

function s_BW_PT_Manager:GetCableCarSystem()
  local CableCarSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UCableCarSystem.StaticClass())
  if nil == CableCarSystem then
    _SP.Logger.LogWarn("CableCarSystem is nil")
    return nil
  end
  return CableCarSystem
end

function s_BW_PT_Manager:SetTramSystemEnabled(bEnable)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    if bEnable then
      TramSystem:EnableSystem()
      TramSystem:SetAllVehiclesVisibility(true)
    else
      TramSystem:DisableSystem()
      TramSystem:SetAllVehiclesVisibility(false)
    end
  end
end

function s_BW_PT_Manager:SetCableCarSystemEnabled(bEnable)
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    if bEnable then
      CableCarSystem:EnableSystem()
      CableCarSystem:SetAllVehiclesVisibility(true)
    else
      CableCarSystem:DisableSystem()
      CableCarSystem:SetAllVehiclesVisibility(false)
    end
  end
end

function s_BW_PT_Manager:OnEnterWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_PreFight and not self.bTransitDisabledByWorldState then
    _SP.Logger.Log("[PublicTransit] OnEnterWorldState: PreFight - DisableSystem + HideVehicles")
    if self.SystemStateObserver then
      self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Tram, true, "s_BW_PT_Manager")
      self.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CableCar, true, "s_BW_PT_Manager")
    end
    self.bTransitDisabledByWorldState = true
  end
end

function s_BW_PT_Manager:OnLeaveWorldState(fromState, toState)
  if self.bTransitDisabledByWorldState ~= true then
    return
  end
  local Manager = self
  local FromEWS = fromState and fromState.EWS
  local ToEWS = toState and toState.EWS
  
  local function callFunc()
    _SP.Logger.Log("[PublicTransit] OnLeaveWorldState: ShowVehicles + EnableSystem ")
    if Manager.SystemStateObserver then
      Manager.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Tram, false, "s_BW_PT_Manager")
      Manager.SystemStateObserver:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CableCar, false, "s_BW_PT_Manager")
    end
    Manager.bTransitDisabledByWorldState = false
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

function s_BW_PT_Manager:OnTramStateChanged(bDisable)
  self:SetTramSystemEnabled(not bDisable)
end

function s_BW_PT_Manager:OnCableCarStateChanged(bDisable)
  self:SetCableCarSystemEnabled(not bDisable)
end

function s_BW_PT_Manager:IsTramSystemActive()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    return TramSystem:GetIsSystemActive()
  end
  return false
end

function s_BW_PT_Manager:IsCableCarSystemActive()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    return CableCarSystem:GetIsSystemActive()
  end
  return false
end

function s_BW_PT_Manager:RegisterObstacleActor(Actor, Radius)
  if nil == Actor then
    return 0
  end
  local ObstacleRadius = Radius or 100.0
  local TramSystem = self:GetTramSystem()
  local CableCarSystem = self:GetCableCarSystem()
  local TramObstacleID = TramSystem and TramSystem:RegisterObstacleActor(Actor, ObstacleRadius) or 0
  local CableCarObstacleID = CableCarSystem and CableCarSystem:RegisterObstacleActor(Actor, ObstacleRadius) or 0
  if 0 == TramObstacleID and 0 == CableCarObstacleID then
    return 0
  end
  self.NextDynamicObstacleID = self.NextDynamicObstacleID + 1
  self.DynamicObstacleIDMap[self.NextDynamicObstacleID] = {TramObstacleID = TramObstacleID, CableCarObstacleID = CableCarObstacleID}
  return self.NextDynamicObstacleID
end

function s_BW_PT_Manager:RegisterObstacleTransform(Transform, Radius)
  if nil == Transform then
    return 0
  end
  local ObstacleRadius = Radius or 100.0
  local TramSystem = self:GetTramSystem()
  local CableCarSystem = self:GetCableCarSystem()
  local TramObstacleID = TramSystem and TramSystem:RegisterObstacleTransform(Transform, ObstacleRadius) or 0
  local CableCarObstacleID = CableCarSystem and CableCarSystem:RegisterObstacleTransform(Transform, ObstacleRadius) or 0
  if 0 == TramObstacleID and 0 == CableCarObstacleID then
    return 0
  end
  self.NextDynamicObstacleID = self.NextDynamicObstacleID + 1
  self.DynamicObstacleIDMap[self.NextDynamicObstacleID] = {TramObstacleID = TramObstacleID, CableCarObstacleID = CableCarObstacleID}
  return self.NextDynamicObstacleID
end

function s_BW_PT_Manager:UpdateObstacleTransform(ObstacleID, NewTransform)
  ObstacleID = tonumber(ObstacleID)
  if not ObstacleID or ObstacleID <= 0 or nil == NewTransform then
    return false
  end
  local ObstacleIDs = self.DynamicObstacleIDMap[ObstacleID]
  if not ObstacleIDs then
    return false
  end
  local bUpdated = false
  local TramSystem = self:GetTramSystem()
  bUpdated = TramSystem and ObstacleIDs.TramObstacleID and ObstacleIDs.TramObstacleID > 0 and TramSystem:UpdateObstacleTransform(ObstacleIDs.TramObstacleID, NewTransform) or bUpdated
  local CableCarSystem = self:GetCableCarSystem()
  bUpdated = CableCarSystem and ObstacleIDs.CableCarObstacleID and ObstacleIDs.CableCarObstacleID > 0 and CableCarSystem:UpdateObstacleTransform(ObstacleIDs.CableCarObstacleID, NewTransform) or bUpdated
  return bUpdated
end

function s_BW_PT_Manager:DeleteObstacle(ObstacleID)
  ObstacleID = tonumber(ObstacleID)
  if not ObstacleID or ObstacleID <= 0 then
    return false
  end
  local ObstacleIDs = self.DynamicObstacleIDMap[ObstacleID]
  if not ObstacleIDs then
    return false
  end
  local bDeleted = false
  local TramSystem = self:GetTramSystem()
  bDeleted = TramSystem and ObstacleIDs.TramObstacleID and ObstacleIDs.TramObstacleID > 0 and TramSystem:DeleteObstacle(ObstacleIDs.TramObstacleID) or bDeleted
  local CableCarSystem = self:GetCableCarSystem()
  bDeleted = CableCarSystem and ObstacleIDs.CableCarObstacleID and ObstacleIDs.CableCarObstacleID > 0 and CableCarSystem:DeleteObstacle(ObstacleIDs.CableCarObstacleID) or bDeleted
  self.DynamicObstacleIDMap[ObstacleID] = nil
  return bDeleted
end

function s_BW_PT_Manager:OnGameTimePeriodChange(NewTime, NewWeather)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:SetCurrentTODPeriodAndWeather(NewTime, NewWeather)
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:SetCurrentTODPeriodAndWeather(NewTime, NewWeather)
  end
end

function s_BW_PT_Manager:PrintPlayerInTransit()
  _SP.Logger.Log("[PublicTransit] \229\189\147\229\137\141\231\142\169\229\174\182\230\152\175\229\144\166\229\156\168\229\133\172\229\133\177\232\189\189\229\133\183\239\188\136\231\148\181\232\189\166/\231\188\134\232\189\166\239\188\137\228\184\173: " .. tostring(self.bPlayerInTransit))
end

function s_BW_PT_Manager:GMAddDebugPanel()
  local BoxContent_SystemEnable = {
    "TramSystemEnabled",
    "CableCarSystemEnabled",
    "StationPuzzleLog"
  }
  local ScrollBoxInfo_SystemEnable = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_SystemEnable
  }
  local BoxContent_TramMinimap = {
    "DrawTramMinimap",
    "HideTramMinimap"
  }
  local ScrollBoxInfo_TramMinimap = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_TramMinimap
  }
  local BoxContent_CableCarMinimap = {
    "DrawCableCarMinimap",
    "HideCableCarMinimap"
  }
  local ScrollBoxInfo_CableCarMinimap = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_CableCarMinimap
  }
  local BoxContent_TramWorldDebug = {
    "ShowTramWorldDebug",
    "HideTramWorldDebug"
  }
  local ScrollBoxInfo_TramWorldDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_TramWorldDebug
  }
  local BoxContent_CableCarWorldDebug = {
    "ShowCableCarWorldDebug",
    "HideCableCarWorldDebug"
  }
  local ScrollBoxInfo_CableCarWorldDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_CableCarWorldDebug
  }
  local BoxContent_ObstacleDebug = {
    "ShowPublicTransitObstacleDebug",
    "HidePublicTransitObstacleDebug"
  }
  local ScrollBoxInfo_ObstacleDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_ObstacleDebug
  }
  local InputData_TramScale = {
    type = "input",
    hinttext = "input Tram DrawDebugScale here",
    width = 500,
    value = "0.03"
  }
  local SetTramDrawDebugScale = {
    "PublicTransit",
    "SetTramDrawDebugScale",
    self,
    self.SetTramDrawDebugScale,
    {InputData_TramScale}
  }
  local InputData_CableCarScale = {
    type = "input",
    hinttext = "input CableCar DrawDebugScale here",
    width = 500,
    value = "0.03"
  }
  local SetCableCarDrawDebugScale = {
    "PublicTransit",
    "SetCableCarDrawDebugScale",
    self,
    self.SetCableCarDrawDebugScale,
    {InputData_CableCarScale}
  }
  local BoxContent_TramScheduleDebug = {
    "ShowTramScheduleDebug",
    "HideTramScheduleDebug"
  }
  local ScrollBoxInfo_TramScheduleDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_TramScheduleDebug
  }
  local InputData_LODNear = {
    type = "input",
    hinttext = "Near (m)",
    width = 150,
    value = "30"
  }
  local InputData_LODMid = {
    type = "input",
    hinttext = "Mid (m)",
    width = 150,
    value = "80"
  }
  local InputData_LODFar = {
    type = "input",
    hinttext = "Far (m)",
    width = 150,
    value = "150"
  }
  local OverrideLODDistances = {
    "PublicTransit",
    "OverrideLODDistances",
    self,
    self.OverrideLODDistances,
    {
      InputData_LODNear,
      InputData_LODMid,
      InputData_LODFar
    }
  }
  local BoxContent_TramRecord = {
    "StartTramRecord",
    "EndTramRecord"
  }
  local ScrollBoxInfo_TramRecord = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_TramRecord
  }
  local BoxContent_CableCarRecord = {
    "StartCableCarRecord",
    "EndCableCarRecord"
  }
  local ScrollBoxInfo_CableCarRecord = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_CableCarRecord
  }
  local InputData_TramReplay = {
    type = "input",
    hinttext = "input Tram .bin filename here",
    width = 500,
    value = ""
  }
  local TramReplayPlay = {
    "PublicTransit",
    "StartTramReplay",
    self,
    self.StartTramReplay,
    {InputData_TramReplay}
  }
  local BoxContent_TramReplay = {
    "TogglePauseTramReplay",
    "RewindTramReplay",
    "ExitTramReplay"
  }
  local ScrollBoxInfo_TramReplay = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_TramReplay
  }
  local InputData_CableCarReplay = {
    type = "input",
    hinttext = "input CableCar .bin filename here",
    width = 500,
    value = ""
  }
  local CableCarReplayPlay = {
    "PublicTransit",
    "StartCableCarReplay",
    self,
    self.StartCableCarReplay,
    {InputData_CableCarReplay}
  }
  local BoxContent_CableCarReplay = {
    "TogglePauseCableCarReplay",
    "RewindCableCarReplay",
    "ExitCableCarReplay"
  }
  local ScrollBoxInfo_CableCarReplay = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_CableCarReplay
  }
  local InputData_LODNearCm = {
    type = "input",
    hinttext = "NearDist (cm)",
    width = 130,
    value = "3000"
  }
  local InputData_LODMidCm = {
    type = "input",
    hinttext = "MidDist (cm)",
    width = 130,
    value = "8000"
  }
  local InputData_LODFarCm = {
    type = "input",
    hinttext = "FarDist (cm)",
    width = 130,
    value = "15000"
  }
  local InputData_LODNearHyst = {
    type = "input",
    hinttext = "NearHyst (cm)",
    width = 130,
    value = "500"
  }
  local InputData_LODMidHyst = {
    type = "input",
    hinttext = "MidHyst (cm)",
    width = 130,
    value = "500"
  }
  local InputData_LODFarHyst = {
    type = "input",
    hinttext = "FarHyst (cm)",
    width = 130,
    value = "500"
  }
  local InputData_LODFOV = {
    type = "input",
    hinttext = "FOVDeg (deg)",
    width = 130,
    value = "10"
  }
  local OverrideLODConfigData = {
    "PublicTransit",
    "OverrideLODConfig",
    self,
    self.OverrideLODConfig,
    {
      InputData_LODNearCm,
      InputData_LODMidCm,
      InputData_LODFarCm,
      InputData_LODNearHyst,
      InputData_LODMidHyst,
      InputData_LODFarHyst,
      InputData_LODFOV
    }
  }
  local InputData_MaxLightVehicle = {
    type = "input",
    hinttext = "MaxLightVehicleCount",
    width = 200,
    value = "0"
  }
  local InputData_MaxLightCreatePerFrame = {
    type = "input",
    hinttext = "MaxCreatePerFrame",
    width = 200,
    value = "1"
  }
  local InputData_EnableLightDist = {
    type = "input",
    hinttext = "EnableLightDist (cm)",
    width = 200,
    value = "2000"
  }
  local InputData_EnableShadowDist = {
    type = "input",
    hinttext = "EnableShadowDist (cm)",
    width = 200,
    value = "500"
  }
  local OverrideLightConfigData = {
    "PublicTransit",
    "OverrideLightConfig",
    self,
    self.OverrideLightConfig,
    {
      InputData_MaxLightVehicle,
      InputData_MaxLightCreatePerFrame,
      InputData_EnableLightDist,
      InputData_EnableShadowDist
    }
  }
  local BoxContent_LightDebug = {
    "ShowTramLightDebug",
    "HideTramLightDebug",
    "ShowCableCarLightDebug",
    "HideCableCarLightDebug"
  }
  local ScrollBoxInfo_LightDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_LightDebug
  }
end

function s_BW_PT_Manager:GetCurrentPlayerObstacleTransform()
  local World = _SP.GetWorld()
  if nil == World then
    _SP.Logger.LogWarn("[PublicTransit] World is nil")
    return nil
  end
  local PlayerPawn = UE.UGameplayStatics.GetPlayerPawn(World, 0)
  if nil == PlayerPawn or not PlayerPawn:IsValid() then
    _SP.Logger.LogWarn("[PublicTransit] Player pawn is invalid")
    return nil
  end
  local Location = PlayerPawn:K2_GetActorLocation()
  local Rotation = PlayerPawn:K2_GetActorRotation()
  if nil == Location or nil == Rotation then
    _SP.Logger.LogWarn("[PublicTransit] Player transform is invalid")
    return nil
  end
  return _SP.TypeConversion.NewTransform(Location, Rotation)
end

function s_BW_PT_Manager:AddOrUpdatePublicTransitPlayerObstacle()
  local Transform = self:GetCurrentPlayerObstacleTransform()
  if nil == Transform then
    return
  end
  local ObstacleID = tonumber(self.PlayerObstacleID)
  if ObstacleID and ObstacleID > 0 then
    if self:UpdateObstacleTransform(ObstacleID, Transform) then
      _SP.Logger.LogFormat("[PublicTransit] Player obstacle updated, ID=%d", ObstacleID)
      return
    end
    self.PlayerObstacleID = nil
  end
  local NewObstacleID = self:RegisterObstacleTransform(Transform)
  if NewObstacleID and tonumber(NewObstacleID) and tonumber(NewObstacleID) > 0 then
    self.PlayerObstacleID = NewObstacleID
    _SP.Logger.LogFormat("[PublicTransit] Player obstacle registered, ID=%d", tonumber(NewObstacleID))
  end
end

function s_BW_PT_Manager:UpdatePublicTransitPlayerObstacle()
  local Transform = self:GetCurrentPlayerObstacleTransform()
  local ObstacleID = tonumber(self.PlayerObstacleID)
  if not (nil ~= Transform and ObstacleID) or ObstacleID <= 0 then
    _SP.Logger.LogWarn("[PublicTransit] Player obstacle ID is invalid")
    return
  end
  if self:UpdateObstacleTransform(ObstacleID, Transform) then
    _SP.Logger.LogFormat("[PublicTransit] Player obstacle updated, ID=%d", ObstacleID)
  else
    self.PlayerObstacleID = nil
    _SP.Logger.LogWarn("[PublicTransit] Player obstacle update failed")
  end
end

function s_BW_PT_Manager:DeletePublicTransitPlayerObstacle()
  local ObstacleID = tonumber(self.PlayerObstacleID)
  if not ObstacleID or ObstacleID <= 0 then
    _SP.Logger.LogWarn("[PublicTransit] Player obstacle ID is invalid")
    return
  end
  self:DeleteObstacle(ObstacleID)
  self.PlayerObstacleID = nil
  _SP.Logger.LogFormat("[PublicTransit] Player obstacle deleted, ID=%d", ObstacleID)
end

function s_BW_PT_Manager:OnTramSystemEnableCheckbox(bEnable)
  self:SetTramSystemEnabled(bEnable)
end

function s_BW_PT_Manager:OnCableCarSystemEnableCheckbox(bEnable)
  self:SetCableCarSystemEnabled(bEnable)
end

function s_BW_PT_Manager:OnStationPuzzleLogCheckbox(bEnable)
  local stationPuzzleModule = self:GetSubModuleOtherSystem("StationPuzzle_Manager")
  if stationPuzzleModule then
    stationPuzzleModule:EnablePrintLog(bEnable)
  end
  _SP.Logger.Log("[PublicTransit] stationPuzzleModule EnablePrintLog set to " .. tostring(bEnable))
end

function s_BW_PT_Manager:DrawTramMinimap()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:DrawMinimap()
    _SP.Logger.Log("[PublicTransit] Tram Minimap Enabled")
  end
end

function s_BW_PT_Manager:HideTramMinimap()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:HideMinimap()
    _SP.Logger.Log("[PublicTransit] Tram Minimap Disabled")
  end
end

function s_BW_PT_Manager:DrawCableCarMinimap()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:DrawMinimap()
    _SP.Logger.Log("[PublicTransit] CableCar Minimap Enabled")
  end
end

function s_BW_PT_Manager:HideCableCarMinimap()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:HideMinimap()
    _SP.Logger.Log("[PublicTransit] CableCar Minimap Disabled")
  end
end

function s_BW_PT_Manager:SetTramDrawDebugScale(Scale)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:SetDrawDebugScale(tonumber(Scale))
    _SP.Logger.LogFormat("[PublicTransit] Tram DrawDebugScale set to %s", Scale)
  end
end

function s_BW_PT_Manager:SetCableCarDrawDebugScale(Scale)
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:SetDrawDebugScale(tonumber(Scale))
    _SP.Logger.LogFormat("[PublicTransit] CableCar DrawDebugScale set to %s", Scale)
  end
end

function s_BW_PT_Manager:ShowTramWorldDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:ShowWorldDebug()
    _SP.Logger.Log("[PublicTransit] Tram WorldDebug Enabled")
  end
end

function s_BW_PT_Manager:HideTramWorldDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:HideWorldDebug()
    _SP.Logger.Log("[PublicTransit] Tram WorldDebug Disabled")
  end
end

function s_BW_PT_Manager:ShowCableCarWorldDebug()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:ShowWorldDebug()
    _SP.Logger.Log("[PublicTransit] CableCar WorldDebug Enabled")
  end
end

function s_BW_PT_Manager:HideCableCarWorldDebug()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:HideWorldDebug()
    _SP.Logger.Log("[PublicTransit] CableCar WorldDebug Disabled")
  end
end

function s_BW_PT_Manager:ShowPublicTransitObstacleDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:ShowObstacleDebug()
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:ShowObstacleDebug()
  end
  _SP.Logger.Log("[PublicTransit] ObstacleDebug Enabled")
end

function s_BW_PT_Manager:HidePublicTransitObstacleDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:HideObstacleDebug()
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:HideObstacleDebug()
  end
  _SP.Logger.Log("[PublicTransit] ObstacleDebug Disabled")
end

function s_BW_PT_Manager:ShowTramScheduleDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:ShowScheduleDebug()
    _SP.Logger.Log("[PublicTransit] Tram ScheduleDebug Enabled")
  end
end

function s_BW_PT_Manager:HideTramScheduleDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:HideScheduleDebug()
    _SP.Logger.Log("[PublicTransit] Tram ScheduleDebug Disabled")
  end
end

function s_BW_PT_Manager:OverrideLODDistances(NearDist, MidDist, FarDist)
  local Near = tonumber(NearDist)
  local Mid = tonumber(MidDist)
  local Far = tonumber(FarDist)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:OverrideLODDistances(Near, Mid, Far)
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:OverrideLODDistances(Near, Mid, Far)
  end
  _SP.Logger.LogFormat("[PublicTransit] LOD distances overridden: Near=%sm Mid=%sm Far=%sm", NearDist, MidDist, FarDist)
end

function s_BW_PT_Manager:StartTramRecord()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:StartRecord()
    _SP.Logger.Log("[PublicTransit] Tram recording started")
  end
end

function s_BW_PT_Manager:EndTramRecord()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:EndRecord()
    _SP.Logger.Log("[PublicTransit] Tram recording stopped")
  end
end

function s_BW_PT_Manager:StartCableCarRecord()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:StartRecord()
    _SP.Logger.Log("[PublicTransit] CableCar recording started")
  end
end

function s_BW_PT_Manager:EndCableCarRecord()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:EndRecord()
    _SP.Logger.Log("[PublicTransit] CableCar recording stopped")
  end
end

function s_BW_PT_Manager:StartTramReplay(FileName)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:StartReplay(FileName)
    _SP.Logger.LogFormat("[PublicTransit] Tram StartReplay: '%s'", FileName)
  end
end

function s_BW_PT_Manager:TogglePauseTramReplay()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:TogglePauseReplay()
    _SP.Logger.Log("[PublicTransit] Tram TogglePauseReplay")
  end
end

function s_BW_PT_Manager:RewindTramReplay()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:RewindReplay()
    _SP.Logger.Log("[PublicTransit] Tram RewindReplay")
  end
end

function s_BW_PT_Manager:ExitTramReplay()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:StopReplay()
    _SP.Logger.Log("[PublicTransit] Tram StopReplay")
  end
end

function s_BW_PT_Manager:StartCableCarReplay(FileName)
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:StartReplay(FileName)
    _SP.Logger.LogFormat("[PublicTransit] CableCar StartReplay: '%s'", FileName)
  end
end

function s_BW_PT_Manager:TogglePauseCableCarReplay()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:TogglePauseReplay()
    _SP.Logger.Log("[PublicTransit] CableCar TogglePauseReplay")
  end
end

function s_BW_PT_Manager:RewindCableCarReplay()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:RewindReplay()
    _SP.Logger.Log("[PublicTransit] CableCar RewindReplay")
  end
end

function s_BW_PT_Manager:ExitCableCarReplay()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:StopReplay()
    _SP.Logger.Log("[PublicTransit] CableCar StopReplay")
  end
end

function s_BW_PT_Manager:OverrideLODConfig(NearDist, MidDist, FarDist, NearHyst, MidHyst, FarHyst, FOVDeg)
  local Near = tonumber(NearDist)
  local Mid = tonumber(MidDist)
  local Far = tonumber(FarDist)
  local NH = tonumber(NearHyst)
  local MH = tonumber(MidHyst)
  local FH = tonumber(FarHyst)
  local FOV = tonumber(FOVDeg)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:OverrideLODConfig(Near, Mid, Far, NH, MH, FH, FOV)
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:OverrideLODConfig(Near, Mid, Far, NH, MH, FH, FOV)
  end
  _SP.Logger.LogFormat("[PublicTransit] LOD config overridden: Near=%s Mid=%s Far=%s NearHyst=%s MidHyst=%s FarHyst=%s FOV=%s", NearDist, MidDist, FarDist, NearHyst, MidHyst, FarHyst, FOVDeg)
end

function s_BW_PT_Manager:OverrideLightConfig(MaxLightVehicleCount, MaxCreatePerFrame, EnableLightDist, EnableShadowDist)
  local MaxVehicleNumber = tonumber(MaxLightVehicleCount)
  local MaxCreateNumber = tonumber(MaxCreatePerFrame)
  if nil == MaxVehicleNumber or nil == MaxCreateNumber then
    _SP.Logger.LogWarn(string.format("[PublicTransit] OverrideLightConfig invalid integer config: MaxLightVehicle=%s MaxCreatePerFrame=%s", tostring(MaxLightVehicleCount), tostring(MaxCreatePerFrame)))
    return
  end
  local MaxVehicle = math.floor(MaxVehicleNumber)
  local MaxCreate = math.floor(MaxCreateNumber)
  local LightDist = tonumber(EnableLightDist)
  local ShadowDist = tonumber(EnableShadowDist)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:OverrideLightConfig(MaxVehicle, MaxCreate, LightDist, ShadowDist)
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:OverrideLightConfig(MaxVehicle, MaxCreate, LightDist, ShadowDist)
  end
  _SP.Logger.LogFormat("[PublicTransit] Light config overridden: MaxLightVehicle=%s MaxCreatePerFrame=%s EnableLightDist=%s EnableShadowDist=%s", MaxLightVehicleCount, MaxCreatePerFrame, EnableLightDist, EnableShadowDist)
end

function s_BW_PT_Manager:ShowTramLightDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:SetLightDebugInfo(true)
  end
end

function s_BW_PT_Manager:HideTramLightDebug()
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    TramSystem:SetLightDebugInfo(false)
  end
end

function s_BW_PT_Manager:ShowCableCarLightDebug()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:SetLightDebugInfo(true)
  end
end

function s_BW_PT_Manager:HideCableCarLightDebug()
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    CableCarSystem:SetLightDebugInfo(false)
  end
end

return s_BW_PT_Manager
