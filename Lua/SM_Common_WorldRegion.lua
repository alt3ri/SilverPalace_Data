local SM_Common_WorldRegion = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WorldRegion.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_WorldRegion/SMC_Common_WorldRegion"):New()
SM_Common_WorldRegion.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_WorldRegion/SL_Common_WorldRegion"):New()

function SM_Common_WorldRegion:OnConstruct()
  self.C_WorldDataMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldData)
  self:InitWorldIDMapping()
end

function SM_Common_WorldRegion:OnInitialize(MainModuleConfig)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:OnInitialize"))
end

function SM_Common_WorldRegion:OnUnInitialize()
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:OnUnInitialize"))
end

function SM_Common_WorldRegion:TravelToTeleportPoint(TeleportPointID)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:TravelToTeleportPoint TeleportPointID : %s", TeleportPointID))
  return self.SubSystems.RegionTransition:TravelToTeleportPoint(TeleportPointID)
end

function SM_Common_WorldRegion:TravelToTransmitID(TransmitID)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:TravelToTransmitID TransmitID : %s", TransmitID))
  return self.SubSystems.RegionTransition:TravelToTransmitID(TransmitID)
end

function SM_Common_WorldRegion:TransmitTo(Transform)
  local TransmitSystem = self.SubSystems.TransmitSystem
  if nil == TransmitSystem then
    _SP.Logger.LogWarn("SM_Common_WorldRegion:TransmitTo TransmitSystem is nil")
    return false
  end
  return TransmitSystem:TransmitTo(Transform)
end

function SM_Common_WorldRegion:UpdateMapIDByTransmitFinish(NewMapID)
  local CurrentMapID = self:GetCurrentMapID()
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:UpdateMapIDByTransmitFinish CurrentMapID : %s NewMapID : %s", CurrentMapID, NewMapID))
  if CurrentMapID == NewMapID then
    return
  end
  self.SubSystems.EnterMapCore:SetCurrentMapID(NewMapID)
  return self.SubSystems.RegionTransition:UpdateMapIDByTransmitFinish(NewMapID)
end

function SM_Common_WorldRegion:TravelToMapFormal(TargetMapID, bNeedHold, bLockNet, CallbackObject, CallbackFunc)
  local result = self.SubSystems.RegionTransition:TravelToMapFormal(TargetMapID, bNeedHold, bLockNet, CallbackObject, CallbackFunc)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:TravelToMapFormal, TargetMapID : %s , result : %s", tostring(TargetMapID), tostring(result)))
  return result
end

function SM_Common_WorldRegion:TravelToMap(TargetMapID, DesignateModuleType)
  local result = self.SubSystems.RegionTransition:TravelToMap(TargetMapID, false, DesignateModuleType)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:TravelToMap TargetMapID : %s , result : %s", TargetMapID, result))
  return result
end

function SM_Common_WorldRegion:TravelToMapAndHold(TargetMapID)
  local result = self.SubSystems.RegionTransition:TravelToMap(TargetMapID, true)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:TravelToMapAndHold TargetMapID : %s , result : %s", TargetMapID, result))
  return result
end

function SM_Common_WorldRegion:ReleaseHoldForTravelToMap(TargetMapID)
  self.SubSystems.RegionTransition:ReleaseHoldForTravelToMap(TargetMapID)
end

function SM_Common_WorldRegion:TravelToMapAfterGameplay(TargetMapID, bLockNet)
  local result = self.SubSystems.RegionTransition:TravelToMapAfterGameplay(TargetMapID, bLockNet)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:TravelToMapAfterGameplay[Map:%s], result : %s", tostring(TargetMapID), tostring(result)))
  return result
end

function SM_Common_WorldRegion:RegisterConditionForTravel(CallbackObject, CallbackFunc)
  self.SubSystems.RegionTransition:RegisterConditionForTravel(CallbackObject, CallbackFunc)
end

function SM_Common_WorldRegion:ForceClearTravelCondition()
  self.SubSystems.RegionTransition:ForceClearTravelCondition()
end

function SM_Common_WorldRegion:TravelForStuckEscape(CurrentMapID)
  self.SubSystems.RegionTransition:TravelForStuckEscape(CurrentMapID)
end

function SM_Common_WorldRegion:TravelToMindPalace()
  local MapID = self.SubSystems.MindPalaceConfig:GetMindPalaceMapID()
  local result = false
  if nil == MapID then
    _SP.Logger.LogWarn(string.format("SM_Common_WorldRegion:TravelToMindPalace MindPalaceConfig:GetMindPalaceMapID fail"))
    return result
  end
  result = self.SubSystems.RegionTransition:TravelToMap(MapID, false, nil)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:TravelToMindPalace TargetMapID : %s , result : %s", MapID, result))
  return result
end

function SM_Common_WorldRegion:BackToServerMap()
  return self.SubSystems.RegionTransition:BackToServerMap()
end

function SM_Common_WorldRegion:GetCurrentMapID()
  local MapID = self.SubSystems.EnterMapCore:GetCurrentMapID()
  if nil == MapID then
    return 0
  end
  return MapID
end

function SM_Common_WorldRegion:GetCurrentWorldID()
  local MapID = self.SubSystems.EnterMapCore:GetCurrentMapID()
  if nil == MapID then
    return 0
  end
  return math.floor(MapID / 1.0E9)
end

function SM_Common_WorldRegion:GetCurrentHostAndSewerWorldIDs()
  local HostWorldID = self:GetCurrentHostWorldID()
  local SewerRegionModule = self:GetOtherSubModule("SewerRegionModule")
  if nil == SewerRegionModule then
    return {HostWorldID}
  end
  local WorldIDList = SewerRegionModule:GetAllSewerWorldIDByHostWorldID(HostWorldID)
  WorldIDList[#WorldIDList + 1] = HostWorldID
  return WorldIDList
end

function SM_Common_WorldRegion:GetCurrentHostMapID()
  local MapID = self.SubSystems.EnterMapCore:GetCurrentHostMapID()
  if nil == MapID then
    return 0
  end
  return MapID
end

function SM_Common_WorldRegion:GetCurrentHostWorldID()
  local MapID = self.SubSystems.EnterMapCore:GetCurrentHostMapID()
  if nil == MapID then
    return 0
  end
  return math.floor(MapID / 1.0E9)
end

function SM_Common_WorldRegion:GetCurrentWorldMapIDs()
  local CurrentMapID = self:GetCurrentHostMapID()
  if nil == CurrentMapID or 0 == CurrentMapID then
    _SP.Logger.LogWarn("SM_Common_WorldRegion:GetCurrentWorldMapIDs current MapID is invalid")
    return {}
  end
  local CurrentWorldID = self:GetCurrentHostWorldID()
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  if nil == MapDataTable then
    _SP.Logger.LogWarn("SM_Common_WorldRegion:GetCurrentWorldMapIDs P_MapDataTable is nil")
    return {}
  end
  local Result = {}
  local AddedMapIDs = {}
  for _, MapData in pairs(MapDataTable) do
    if MapData.WorldID == CurrentWorldID and nil ~= MapData.ID and AddedMapIDs[MapData.ID] ~= true then
      AddedMapIDs[MapData.ID] = true
      table.insert(Result, MapData.ID)
    end
  end
  table.sort(Result)
  return Result
end

function SM_Common_WorldRegion:GetHostWorldID(MapID)
  local WorldID = self:GetWorldID(MapID)
  if self.WorldIDMapping[WorldID] ~= nil then
    return self.WorldIDMapping[WorldID]
  end
  return WorldID
end

function SM_Common_WorldRegion:GetWorldID(MapID)
  if nil == MapID then
    MapID = self.SubSystems.EnterMapCore:GetCurrentMapID()
    if nil == MapID then
      return 0
    end
  end
  return math.floor(MapID / 1.0E9)
end

function SM_Common_WorldRegion:GetZoneID(MapID)
  if nil == MapID then
    MapID = self.SubSystems.EnterMapCore:GetCurrentMapID()
    if nil == MapID then
      return 0
    end
  end
  return math.floor(MapID / 1000000.0)
end

function SM_Common_WorldRegion:GetRegionID(MapID)
  if nil == MapID then
    MapID = self.SubSystems.EnterMapCore:GetCurrentMapID()
    if nil == MapID then
      return 0
    end
  end
  return math.floor(MapID / 1000.0)
end

function SM_Common_WorldRegion:CheckPlayerInID(ID)
  return ID == self:GetWorldID() or ID == self:GetZoneID() or ID == self:GetRegionID() or ID == self:GetCurrentMapID()
end

function SM_Common_WorldRegion:GetWorldIDByRegionID(RegionID)
  return math.floor(RegionID / 1000000.0)
end

function SM_Common_WorldRegion:GetSpawnTransform()
  return self.SubSystems.InitialCoordinator:GetSpawnTransform()
end

function SM_Common_WorldRegion:IsInitialSpawnResolved()
  return self.SubSystems.InitialCoordinator.bInitialSpawnResolved == true
end

function SM_Common_WorldRegion:GetInitialSpawnTransform()
  return self.SubSystems.InitialCoordinator.FinalSpawnTransform
end

function SM_Common_WorldRegion:GetCurrentMapData()
  return self.SubSystems.EnterMapCore:GetCurrentMapData()
end

function SM_Common_WorldRegion:GetMapDataForID(MapID)
  return self.SubSystems.EnterMapCore:GetMapDataForID(MapID)
end

function SM_Common_WorldRegion:HasRequestedEnterMap()
  return self.SubSystems.EnterMapCore.bHasRequestedEnterMap
end

function SM_Common_WorldRegion:GetCurrentFinishEnterMapMsg()
  return self.SubSystems.EnterMapCore.FinishEnterMapMsg
end

function SM_Common_WorldRegion:GetCurrentEnterMapMsg()
  return self.SubSystems.EnterMapCore.EnterMapMsg
end

function SM_Common_WorldRegion:RegisterFinishEnterMap(luaObject, callback)
  return self.SubSystems.EnterMapCore:RegisterFinishEnterMapMsgCallback(luaObject, callback)
end

function SM_Common_WorldRegion:UnregisterFinishEnterMap(luaObject)
  self.SubSystems.EnterMapCore:UnRegisterFinishEnterMapMsgCallback(luaObject)
end

function SM_Common_WorldRegion:RegisterMapIDChange(luaobject, callback, ...)
  if self.SubSystems.RegionTransition.OnMapIDChange then
    return self.SubSystems.RegionTransition.OnMapIDChange:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_WorldRegion:UnregisterMapIDChange(bindID)
  if self.SubSystems.RegionTransition.OnMapIDChange then
    self.SubSystems.RegionTransition.OnMapIDChange:UnRegister(bindID)
  end
end

function SM_Common_WorldRegion:RegisterWorldIDChange(luaobject, callback, ...)
  if self.SubSystems.RegionTransition.OnWorldIDChange then
    return self.SubSystems.RegionTransition.OnWorldIDChange:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_WorldRegion:UnregisterWorldIDChange(bindID)
  if self.SubSystems.RegionTransition.OnWorldIDChange then
    self.SubSystems.RegionTransition.OnWorldIDChange:UnRegister(bindID)
  end
end

function SM_Common_WorldRegion:GetIsInPerforming()
  return self.SubSystems.InitialCoordinator.bIsInPerforming
end

function SM_Common_WorldRegion:QueryMapIDByWorldPosition(WorldID, WorldPosition)
  local WorldSubRegionManager = self.SubSystems.WorldSubRegionManager
  if nil == WorldSubRegionManager then
    return nil
  end
  return WorldSubRegionManager:QueryMapIDByWorldPosition(WorldID, WorldPosition)
end

function SM_Common_WorldRegion:GetSubRegionsByRange(Center, Radius)
  return self.SubSystems.WorldSubRegionManager:GetSubRegionsByRange(Center, Radius)
end

function SM_Common_WorldRegion:GetCurrentSubRegionAverageGroundSurface()
  return self.SubSystems.WorldSubRegionManager:GetCurrentSubRegionAverageGroundSurface()
end

function SM_Common_WorldRegion:GetAverageGroundSurfaceBySubRegionID(SubRegionID)
  return self.SubSystems.WorldSubRegionManager:GetAverageGroundSurfaceBySubRegionID(SubRegionID)
end

function SM_Common_WorldRegion:GetCurrentWorldOceanHorizon()
  return self.SubSystems.WorldSubRegionManager:GetCurrentWorldOceanHorizon()
end

function SM_Common_WorldRegion:GetWorldOceanHorizonByWorldID(WorldID)
  return self.SubSystems.WorldSubRegionManager:GetWorldOceanHorizonByWorldID(WorldID)
end

function SM_Common_WorldRegion:GetCharacterSpawnLocation()
  return self.SubSystems.InitialCoordinator.SpawnLocation
end

function SM_Common_WorldRegion:GetCharacterSpawnRotator()
  return self.SubSystems.InitialCoordinator.SpawnRotator
end

function SM_Common_WorldRegion:GetCharacterSpawnSavePointID()
  return self.SubSystems.InitialCoordinator.SavePointID
end

function SM_Common_WorldRegion:ResolveLoadingMapID(MapID)
  if self.SubSystems.RegionTransition then
    return self.SubSystems.RegionTransition:ResolveLoadingMapID(MapID)
  else
    return MapID
  end
end

function SM_Common_WorldRegion:RegisterOnTryTravelToMap(luaobject, callback, ...)
  if self.SubSystems.RegionTransition.OnTryTravelToMap then
    return self.SubSystems.RegionTransition.OnTryTravelToMap:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_WorldRegion:UnregisterOnTryTravelToMap(bindID)
  if self.SubSystems.RegionTransition.OnTryTravelToMap then
    self.SubSystems.RegionTransition.OnTryTravelToMap:UnRegister(bindID)
  end
end

function SM_Common_WorldRegion:RegisterOnTravelToMapConfirm(luaobject, callback, ...)
  if self.SubSystems.RegionTransition.OnTravelToMapConfirm then
    return self.SubSystems.RegionTransition.OnTravelToMapConfirm:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_WorldRegion:UnregisterOnTravelToMapConfirm(bindID)
  if self.SubSystems.RegionTransition.OnTravelToMapConfirm then
    self.SubSystems.RegionTransition.OnTravelToMapConfirm:UnRegister(bindID)
  end
end

function SM_Common_WorldRegion:RegisterSubLevelLoadedDelegate(luaObject, callback)
  return self.SubSystems.LevelStreamingManager:RegisterSubLevelLoadedDelegate(luaObject, callback)
end

function SM_Common_WorldRegion:IsPlayerInClosedLI()
  local Manager = self.SubSystems.LevelStreamingManager
  return nil ~= Manager and Manager.bPlayerInClosedLI == true
end

function SM_Common_WorldRegion:RefreshPlayerClosedLIState()
  local Manager = self.SubSystems.LevelStreamingManager
  if Manager then
    Manager:RefreshPlayerClosedLIState()
  end
end

function SM_Common_WorldRegion:UnregisterSubLevelLoadedDelegate(BindID)
  self.SubSystems.LevelStreamingManager:UnregisterSubLevelLoadedDelegate(BindID)
end

function SM_Common_WorldRegion:RequestExternalLILoad(SubLevelID)
  return self.SubSystems.LevelStreamingManager:RequestExternalLILoad(SubLevelID)
end

function SM_Common_WorldRegion:RequestExternalLIUnload(SubLevelID)
  return self.SubSystems.LevelStreamingManager:RequestExternalLIUnload(SubLevelID)
end

function SM_Common_WorldRegion:RegisterExternalLILoadCompleted(CallbackObject, CallbackFunc)
  return self.SubSystems.LevelStreamingManager:RegisterExternalLILoadCompleted(CallbackObject, CallbackFunc)
end

function SM_Common_WorldRegion:UnregisterExternalLILoadCompleted(BindID)
  self.SubSystems.LevelStreamingManager:UnregisterExternalLILoadCompleted(BindID)
end

function SM_Common_WorldRegion:LoadSubLevelDynamic(InLevelPath, InLevelRelativeLoc, InLevelRelativeRot, OptionalLevelNameOverride)
  return self.SubSystems.LevelStreamingManager:LoadSubLevelDynamic(InLevelPath, InLevelRelativeLoc, InLevelRelativeRot, OptionalLevelNameOverride)
end

function SM_Common_WorldRegion:LoadSubLevelDynamicByID(SubLevelID)
  return self.SubSystems.LevelStreamingManager:LoadSubLevelDynamicByID(SubLevelID)
end

function SM_Common_WorldRegion:UnloadSubLevelDynamic(InLoadHandle)
  self.SubSystems.LevelStreamingManager:UnloadSubLevelDynamic(InLoadHandle)
end

function SM_Common_WorldRegion:UnloadSubLevelDynamicByLevelPath(InLevelPath)
  self.SubSystems.LevelStreamingManager:UnloadSubLevelDynamicByLevelPath(InLevelPath)
end

function SM_Common_WorldRegion:RequestStreamingSourceLazyLILoad(HandleID, SubLevelID)
  self.SubSystems.LevelStreamingManager:RequestStreamingSourceLazyLILoad(HandleID, SubLevelID)
end

function SM_Common_WorldRegion:RemoveStreamingSourceLazyLIWaitingHandle(HandleID)
  self.SubSystems.LevelStreamingManager:RemoveStreamingSourceLazyLIWaitingHandle(HandleID)
end

function SM_Common_WorldRegion:RegisterCharacterTransformUpdate(luaobject, callback, ...)
  if self.SubSystems.RegionTransition.OnCharacterTransformUpdate then
    return self.SubSystems.RegionTransition.OnCharacterTransformUpdate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_WorldRegion:UnregisterCharacterTransformUpdate(bindID)
  if self.SubSystems.RegionTransition.OnCharacterTransformUpdate then
    self.SubSystems.RegionTransition.OnCharacterTransformUpdate:UnRegister(bindID)
  end
end

function SM_Common_WorldRegion:TrackMarkActiveVehicleDismount(bActive)
  self.SubSystems.RegionTransition:TrackMarkActiveVehicleDismount(bActive)
end

function SM_Common_WorldRegion:EnterSewer(SewerWorldID, SewerMapID)
  if not self.SubSystems.EnterMapCore:EnterSewer(SewerWorldID, SewerMapID) then
    return false
  end
  self.SubSystems.RegionTransition:EnterSewer()
  return true
end

function SM_Common_WorldRegion:ExitSewer(bAreaDrivenBGM)
  self.SubSystems.EnterMapCore:ExitSewer()
  self.SubSystems.RegionTransition:ExitSewer(bAreaDrivenBGM)
end

function SM_Common_WorldRegion:InitWorldIDMapping()
  self.WorldIDMapping = {}
  local WPSewerNetworkTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPSewerNetwork)
  if nil == WPSewerNetworkTable then
    return
  end
  for _, SewerMapData in pairs(WPSewerNetworkTable) do
    self.WorldIDMapping[SewerMapData.SewerWorldID] = SewerMapData.HostWorldID
  end
end

function SM_Common_WorldRegion:TryBeginPlayerLITransition(TargetPosition, ForceCheck)
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  if ScalePlatform ~= _SP.CommonEnumType.EDynamicScalePlatform.Mobile then
    return false
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if not WorldRegionSystemUE then
    return false
  end
  if nil == ForceCheck then
    ForceCheck = false
  end
  return WorldRegionSystemUE:TryBeginPlayerLITransitionWithParam(TargetPosition, ForceCheck)
end

function SM_Common_WorldRegion:CommitPlayerLITransition(TargetPosition)
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  if ScalePlatform ~= _SP.CommonEnumType.EDynamicScalePlatform.Mobile then
    return
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if not WorldRegionSystemUE then
    return
  end
  WorldRegionSystemUE:CommitPlayerLITransition(TargetPosition)
end

function SM_Common_WorldRegion:CancelPlayerLITransition()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  if ScalePlatform ~= _SP.CommonEnumType.EDynamicScalePlatform.Mobile then
    return
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if not WorldRegionSystemUE then
    return
  end
  WorldRegionSystemUE:CancelPlayerLITransition()
end

function SM_Common_WorldRegion:Debug_SetSkipLoadBigworld(bSkipLoadBigworld)
  self.SubSystems.RegionTransition.bSkipLoadBigworld = false
end

function SM_Common_WorldRegion:Debug_GMPlaySavePointStandUpGE()
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:Debug_GMPlaySavePointStandUpGE"))
  self.SubSystems.InitialCoordinator:DebugPlayPerformGameEffect()
end

function SM_Common_WorldRegion:GetWorldBelong(WorldID)
  local WorldCfg = self.C_WorldDataMap[WorldID]
  return WorldCfg and WorldCfg.BelongWorldID or WorldID
end

function SM_Common_WorldRegion:IsWorldBelongSame(WorldID1, WorldID2)
  return self:GetWorldBelong(WorldID1) == self:GetWorldBelong(WorldID2)
end

return SM_Common_WorldRegion
