return function(GMSystem)
  local function GetCurrentSubModule(SubModuleName)
    local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule or nil
    
    return CurrentModule and CurrentModule:GetSubModule(SubModuleName) or nil
  end
  
  local function GetWorldRegionModule()
    return GetCurrentSubModule("WorldRegionModule")
  end
  
  local function SetRuntimeEditState(bEnter)
    local HomeDecorationModule = GetCurrentSubModule("HomeDecoration")
    if nil == HomeDecorationModule then
      _SP.Logger.LogWarn("[HomeDecoration] GMSystem=>SetHomeDecorationRuntimeEditState  rejected, HomeDecoration module is nil")
      return
    end
    local bBeforeInEditState = HomeDecorationModule:IsRuntimeEditState() == true
    _SP.Logger.Log(string.format("[HomeDecoration] GMSystem=>SetHomeDecorationRuntimeEditState  request, Enter=%s, BeforeInEditState=%s", tostring(bEnter), tostring(bBeforeInEditState)))
    if bEnter then
      HomeDecorationModule:EnterRuntimeEditState()
    else
      HomeDecorationModule:ExitRuntimeEditState()
    end
    local bAfterInEditState = HomeDecorationModule:IsRuntimeEditState() == true
    _SP.Logger.Log(string.format("[HomeDecoration] GMSystem=>SetHomeDecorationRuntimeEditState  done, Enter=%s, AfterInEditState=%s", tostring(bEnter), tostring(bAfterInEditState)))
    if bEnter and not bAfterInEditState then
      _SP.Logger.LogWarn("[HomeDecoration] GMSystem=>SetHomeDecorationRuntimeEditState  deferred, runtime edit state not entered yet, highlight post process volume will be created after entry completes")
    elseif bEnter then
      _SP.Logger.Log("[HomeDecoration] GMSystem=>SetHomeDecorationRuntimeEditState  entered, player character hidden and input disabled by design, highlight post process volume request issued by edit state flow")
    end
  end
  
  local function GetOfflineDesignateModuleType(MapID)
    if _SP.NetWork:IsNetMode() then
      return nil
    end
    local TableType = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType or nil
    local MapDataTableType = TableType and TableType.P_MapDataTable or nil
    local MapData = MapDataTableType and MapID and _SP.DataManager:GetTableRowByID(MapDataTableType, MapID) or nil
    return MapData and MapData.ModuleType or nil
  end
  
  function GMSystem:EnterHomeDecoration(Param1)
    local ConfigID = math.floor(tonumber(Param1 and Param1[1]) or 0)
    if ConfigID <= 0 then
      _SP.Logger.LogWarn("GMSystem:EnterHomeDecoration invalid ConfigID=%s", tostring(Param1 and Param1[1]))
      return
    end
    local TableType = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType or nil
    local MapTableType = TableType and TableType.P_HomeDecorationMapTable or nil
    local MapConfig = MapTableType and ConfigID > 0 and _SP.DataManager:GetTableRowByID(MapTableType, ConfigID) or nil
    local IndoorMapID = MapConfig and math.floor(tonumber(MapConfig.MapId) or 0) or 0
    if IndoorMapID <= 0 then
      _SP.Logger.LogWarn("GMSystem:EnterHomeDecoration config not found or invalid, ConfigID=%d", ConfigID)
      return
    end
    local WorldRegionModule = GetWorldRegionModule()
    if nil == WorldRegionModule then
      _SP.Logger.LogWarn("GMSystem:EnterHomeDecoration WorldRegionModule is nil")
      return
    end
    local OutdoorMapID = math.floor(tonumber(Param1 and Param1[2]) or 0)
    if OutdoorMapID <= 0 then
      OutdoorMapID = math.floor(tonumber(WorldRegionModule:GetCurrentMapID()) or 0)
    end
    if OutdoorMapID <= 0 then
      _SP.Logger.LogWarn("GMSystem:EnterHomeDecoration invalid OutdoorMapID, ConfigID=%d", ConfigID)
      OutdoorMapID = 302001001001
    end
    _SP.SystemFunctionController:SetSystemParam("HomeDecorationConfigID", ConfigID)
    _SP.SystemFunctionController:SetSystemParam("HomeDecorationOutdoorMapID", OutdoorMapID)
    WorldRegionModule:ForceClearTravelCondition()
    local bAccepted = WorldRegionModule:TravelToMap(IndoorMapID, GetOfflineDesignateModuleType(IndoorMapID))
    if true ~= bAccepted then
      _SP.SystemFunctionController:SetSystemParam("HomeDecorationConfigID", nil)
      _SP.SystemFunctionController:SetSystemParam("HomeDecorationOutdoorMapID", nil)
    end
    _SP.Logger.Log("GMSystem:EnterHomeDecoration ConfigID=%d OutdoorMapID=%d IndoorMapID=%d Accepted=%s", ConfigID, OutdoorMapID, IndoorMapID, tostring(bAccepted))
  end
  
  function GMSystem:EnterHomeDecorationRuntimeEditState()
    SetRuntimeEditState(true)
  end
  
  function GMSystem:ExitHomeDecorationRuntimeEditState()
    SetRuntimeEditState(false)
  end
  
  function GMSystem:RunHomeDecorationAttachmentSlotTest(Index)
  end
  
  function GMSystem:ExitHomeDecoration(Param1)
    local WorldRegionModule = GetWorldRegionModule()
    if nil == WorldRegionModule then
      _SP.Logger.LogWarn("GMSystem:ExitHomeDecoration WorldRegionModule is nil")
      return
    end
    local OutdoorMapID = math.floor(tonumber(_SP.SystemFunctionController:GetSystemParam("HomeDecorationOutdoorMapID")) or 0)
    if OutdoorMapID <= 0 then
      _SP.Logger.LogWarn("GMSystem:ExitHomeDecoration missing OutdoorMapID")
      return
    end
    WorldRegionModule:ForceClearTravelCondition()
    local bAccepted = WorldRegionModule:TravelToMap(OutdoorMapID, GetOfflineDesignateModuleType(OutdoorMapID))
    _SP.Logger.Log("GMSystem:ExitHomeDecoration OutdoorMapID=%d Accepted=%s", OutdoorMapID, tostring(bAccepted))
  end
end
