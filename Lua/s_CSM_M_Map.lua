local s_CSM_M_Map = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TagParamTemplate = {}
local TagQueueItemTemplate = {}
local TagInfoWrapTemplate = {
  MapPosX = 0,
  MapPosY = 0,
  RangeX = 0,
  RangeY = 0
}
local WorldDataClass = _SP.MakeClass("/Module/CommonSubModule/SubModule_Map/ModuleSystem/lt_Common_Map_WorldMapData")
local TickHandleNum = 1
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local MathCeil = math.ceil
local ResetTable = _SP.SPUtil.ResetTable
local PlayerLocX, PlayerLocY, PlayerLocZ = 0, 0, 0
local DeltaX, DeltaY, DeltaZ, RangeDistance = 0, 0, 0, 0

local function ConvertStrToColor(StrValue)
  if not StrValue or "" == StrValue then
    _SP.Logger.LogError("ConvertStrToColor StrValue is nil or empty")
    return UE.FLinearColor(1, 1, 1, 1)
  end
  local NumList = _SP.SPUtil.split(StrValue, "#")
  local R, G, B, A = tonumber(NumList[1]), tonumber(NumList[2]), tonumber(NumList[3]), tonumber(NumList[4])
  if not (R and G and B) or not A then
    _SP.Logger.LogError("ConvertStrToColor StrValue: %s is invalid", StrValue)
    return UE.FLinearColor(1, 1, 1, 1)
  end
  return UE.FLinearColor(R, G, B, A)
end

function s_CSM_M_Map:OnConstruct()
  self.Delegate_MapTagSet = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_MapTagRemove = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_TrackTagSet = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_TrackTagRemove = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_MapDataUpdated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_MapFilterUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AllTrackTagRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAP_GET_ALL_TARGETS.cmd, self, self.OnAllTrackTagRsp)
  self.TrackTagRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAP_TRACK_TARGET.cmd, self, self.OnTrackTagRsp)
  self.CancelTrackTagRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAP_CANCEL_TRACK_TARGET.cmd, self, self.OnCancelTrackTagRsp)
  self.CacheNetTrackTagList = {}
  self.TagUniqueMap = {}
  self.bInBigMap = false
  self.bNeedQueue = false
  self.TagQueueCache = {}
  self.TagQueue = _SP.BaseType.LuaQueue:new()
  self.TagWhitelistQueue = _SP.BaseType.LuaQueue:new()
  self.bNeedSetTagInMiniMap = true
  self.MonsterTagMap = {}
  self.CurUserSetFilterType = _SP.DataManager.DataEnumTypeConfig.MapFilterType.Default
  self.CurFilterType = _SP.DataManager.DataEnumTypeConfig.MapFilterType.Default
  self.CurFilterLayerMap = {}
  self.MapTileTable = {}
  self.MapTileExtraTable = {}
  self.TileID2SubRegionIDTable = {}
  self.SubRegionExtraTileTable = {}
  self.SubRegionID2InfoConfig = {}
  self.bNeedUpdate = false
  self.bChangeUpdate = false
  self.TagParamPool = _SP.BaseType.SimpleObjectPool:new(TagParamTemplate)
  self.TagParamPool:Prepare(1)
  self.TagWrapPool = _SP.BaseType.SimpleObjectPool:new(TagInfoWrapTemplate)
  self.TagWrapPool:Prepare(35)
  self.QueueItemPool = _SP.BaseType.SimpleObjectPool:new(TagQueueItemTemplate)
  self.QueueItemPool:Prepare(10)
  self:InitTempMembers()
end

function s_CSM_M_Map:OnInitializeNetworkData(WaitingList)
  self.MapStream = self:GetSubModuleOtherSystem("MapStreaming")
  self.TagSignCache = self:GetSubModuleOtherSystem("TagSignCache")
  self.MapTagUnlock = self:GetSubModuleOtherSystem("MapTagUnlock")
  self.KeyConfigTable = {}
  self:InitKeyConfigTable()
  self:InitKeyConfigs()
  self.WorldMaps = {}
  self.MapStatusData = {}
  self.TagType2Config = {}
  self:InitMapTagTable()
  self.LayerType2Config = {}
  self:InitLayerTypeConfig()
  self.OrderType2Config = {}
  self:InitOrderTypeConfig()
  self.ZoomType2Config = {}
  self:InitZoomTypeConfig()
  self.FilterType2Config = {}
  self:InitFilterTypeConfig()
  self:InitUserMapLayerFilter()
  self.ZoomLevelScales = {}
  self.ZoomLevel2Config = {}
  self:InitZoomLevels()
  self.MapLayerLimitMap = {}
  self.CurModuleTypeLayerMap = nil
  self.bNeedLimitLayer = false
  self:InitMapLayerLimitMap()
  self.TagWrapCacheMapTypeRecord = {}
  self:InitTagWrapCacheMapTypeRecord()
  self:InitTrackHandle()
  self.NetDataWaitingHandle = nil
  self:ReqTrackTagNetData(WaitingList)
  self.RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if not self.RoleManagerModule then
    _SP.Logger.LogError("s_CSM_M_Map:OnInitializeNetworkData RoleManagerModule is nil")
  end
  self.CppMapSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMapSystem.StaticClass())
  if not self.CppMapSystem then
    _SP.Logger.LogError("s_CSM_M_Map:OnInitializeNetworkData CppMapSystem is nil")
  end
end

function s_CSM_M_Map:InitKeyConfigs()
  self.TrackTagMaxNum = self:GetConfigByKey("TrackTagMaxNum", tonumber)
  self.MoveRate = self:GetConfigByKey("MoveRate", tonumber)
  self.ScaleRate = self:GetConfigByKey("ScaleRate", tonumber)
  self.LongAxisRatio = self:GetConfigByKey("LongAxisRatio", tonumber)
  self.MinorAxisRatio = self:GetConfigByKey("MinorAxisRatio", tonumber)
  self.RectLengthRatio = self:GetConfigByKey("RectLengthRatio", tonumber)
  self.RectWidthRatio = self:GetConfigByKey("RectWidthRatio", tonumber)
  self.InterpTime = self:GetConfigByKey("InterpTime", tonumber)
  self.IndoorBigMapZoomInterpTime = self:GetConfigByKey("IndoorBigMapZoomInterpTime", tonumber)
  self.IndoorMiniMapZoomInterpTime = self:GetConfigByKey("IndoorMiniMapZoomInterpTime", tonumber)
  self.ClickDetectRadius = self:GetConfigByKey("ClickDetectRadius", tonumber)
  self.IndoorViewRatio = self:GetConfigByKey("IndoorViewRatio", tonumber)
  self.PinchZoomDelta = self:GetConfigByKey("PinchZoomDelta", tonumber)
  self.DuctUnlockColor = self:GetConfigByKey("DuctUnlockColor", ConvertStrToColor)
  self.DuctLockColor = self:GetConfigByKey("DuctLockColor", ConvertStrToColor)
  self.FocusCheckRange = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "MapFocusCheckRange"))
  self.FocusSpeed = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "MapFocusMoveSpeed"))
end

function s_CSM_M_Map:InitTempMembers()
  self.PlayerLocation = UE.FVector(0, 0, 0)
  self.TempTrackPairList = {}
end

function s_CSM_M_Map:InitTrackHandle()
  local TrackMaxNumMap = {
    [_SP.DataManager.DataEnumTypeConfig.MapTrackType.MapTag] = self.TrackTagMaxNum,
    [_SP.DataManager.DataEnumTypeConfig.MapTrackType.Task] = 5
  }
  self.TrackHandleMap = {}
  for _, V in pairs(_SP.DataManager.DataEnumTypeConfig.MapTrackType) do
    local Class = self.SubModuleConfig.TrackType2Class[V]
    local MaxNum = TrackMaxNumMap[V] or 3
    if Class then
      self.TrackHandleMap[V] = Class.New(self, MaxNum)
    else
      _SP.Logger.LogWarn("s_CSM_M_Map:InitTrackHandle TrackType not have Class, TrackType: %d", V)
    end
  end
end

function s_CSM_M_Map:OnInitialize()
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if self.WorldRegionModule then
    local WorldID = self.WorldRegionModule:GetCurrentWorldID()
    self:InitMapImageTile(WorldID)
    self:InitMapRegionInfo(WorldID)
    self:InitMapRegionTable(_SP.DataManager.DataEnumTypeConfig.MapTagType.Region, _SP.DataManager.DBConfig.TableType.C_RegionData, self.WorldRegionModule, self.WorldRegionModule.GetWorldIDByRegionID)
    self:InitMapRegionTable(_SP.DataManager.DataEnumTypeConfig.MapTagType.SubRegion, _SP.DataManager.DBConfig.TableType.C_SubRegionData, self.WorldRegionModule, self.WorldRegionModule.GetWorldID)
  else
    _SP.Logger.LogWarn("s_CSM_M_Map:OnInitialize WorldRegionModule is nil")
  end
end

function s_CSM_M_Map:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.AllTrackTagRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.TrackTagRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.CancelTrackTagRspEventID)
  self.CppMapSystem:DestroyAllMapGrid()
  self.CppMapSystem:DestroyAllMapMiniGrid()
end

function s_CSM_M_Map:OnActive(WaitingList)
  self:HandleCacheNetTrackTagList()
  self.bNeedQueue = true
end

function s_CSM_M_Map:InitLayerTypeConfig()
  local Tables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapLayer)
  for _, Table in pairs(Tables) do
    self.LayerType2Config[Table.LayerType] = Table
  end
end

function s_CSM_M_Map:InitOrderTypeConfig()
  local Tables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapOrderType)
  for _, Table in pairs(Tables) do
    self.OrderType2Config[Table.OrderType] = Table
  end
end

function s_CSM_M_Map:InitZoomTypeConfig()
  local Tables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapZoomType)
  for _, Table in pairs(Tables) do
    local ZoomTypeConfigTable = {}
    ZoomTypeConfigTable.ZoomType = Table.ZoomType
    ZoomTypeConfigTable.ZoomLevels = Table.ZoomLevels
    self.ZoomType2Config[Table.ZoomType] = ZoomTypeConfigTable
    ZoomTypeConfigTable.ZoomLevelMap = {}
    for _, Level in ipairs(Table.ZoomLevels) do
      ZoomTypeConfigTable.ZoomLevelMap[Level] = true
    end
  end
end

function s_CSM_M_Map:InitFilterTypeConfig()
  local Tables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapFilter)
  for _, Table in pairs(Tables) do
    self.FilterType2Config[Table.FilterType] = Table
  end
end

function s_CSM_M_Map:InitZoomLevels()
  local Tables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapZoomLevel)
  local LevelScales, JumpScales = {}, {}
  for ID, Table in pairs(Tables) do
    self.ZoomLevel2Config[ID] = Table
    LevelScales[#LevelScales + 1] = Table.ZoomScaleMin
    JumpScales[#JumpScales + 1] = Table.JumpScale
  end
  table.sort(LevelScales)
  table.sort(JumpScales)
  self.ZoomLevelScales = LevelScales
  self.JumpScales = JumpScales
end

function s_CSM_M_Map:InitMapLayerLimitMap()
  local LimitCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapLayerLimit)
  for _, LimitCfg in pairs(LimitCfgTable) do
    if not self.MapLayerLimitMap[LimitCfg.ModuleType] then
      self.MapLayerLimitMap[LimitCfg.ModuleType] = {}
    end
    local LayerTypeTable = self.MapLayerLimitMap[LimitCfg.ModuleType]
    for _, LayerType in pairs(LimitCfg.LayerList) do
      if not LayerTypeTable[LayerType] then
        LayerTypeTable[LayerType] = true
      end
    end
  end
  local ModuleType = _SP.ModuleManager.CurrentModule.ModuleType
  if self.MapLayerLimitMap[ModuleType] then
    self.bNeedLimitLayer = true
    self.CurModuleTypeLayerMap = self.MapLayerLimitMap[ModuleType]
  end
end

function s_CSM_M_Map:InitTagWrapCacheMapTypeRecord()
  for _, MapType in pairs(_SP.DataManager.DataEnumTypeConfig.MapType) do
    self.TagWrapCacheMapTypeRecord[MapType] = {}
  end
end

function s_CSM_M_Map:InitMapTagTable()
  local TagTables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapTagTable)
  for _, TagTable in pairs(TagTables) do
    self.TagType2Config[TagTable.TagType] = TagTable
  end
end

function s_CSM_M_Map:InitMapRegionTable(TagType, TableType, LuaObj, GetWorldIDFunc)
  local TagTables = _SP.DataManager:GetTable(TableType)
  for _, TagTable in pairs(TagTables) do
    local CfgWorldLocation = TagTable.WorldLocation
    if CfgWorldLocation then
      local WorldID = GetWorldIDFunc(LuaObj, TagTable.ID)
      if WorldID then
        local Param = self:GetTagParam()
        Param.LocationX = CfgWorldLocation.x
        Param.LocationY = CfgWorldLocation.y
        Param.LocationZ = CfgWorldLocation.z
        Param.IconPath = TagTable.IconPath
        Param.NameID = TagTable.NameID
        self:SetTagData(WorldID, TagType, TagTable.ID, Param)
      end
    end
  end
end

function s_CSM_M_Map:InitKeyConfigTable()
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapConfigTable)
  for k, v in pairs(ConfigTable) do
    self.KeyConfigTable[k] = v
  end
  ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapConfigTable)
  for k, v in pairs(ConfigTable) do
    self.KeyConfigTable[k] = v
  end
end

function s_CSM_M_Map:ReqTrackTagNetData(WaitingList)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MAP_GET_ALL_TARGETS, {}, false)
  if WaitingList then
    self.NetDataWaitingHandle = WaitingList:RegisterWaitingList("MapTrackTagData_NetWorkData")
  end
end

function s_CSM_M_Map:OnAllTrackTagRsp(MsgInfo)
  _SP.Logger.Log("s_CSM_M_Map:OnAllTrackTagRsp")
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_CSM_M_Map:OnAllTrackTagRsp result = %d", MsgInfo.result)
    self:EndWaitingHandle()
    return
  end
  if not MsgInfo.tracked_target_list then
    _SP.Logger.Log("s_CSM_M_Map:OnAllTrackTagRsp is nil")
    self:EndWaitingHandle()
    return
  end
  self.CacheNetTrackTagList = {}
  for _, TrackInfo in pairs(MsgInfo.tracked_target_list) do
    _SP.Logger.LogFormat("s_CSM_M_Map OnAllTrackTagRsp MapID: %d, TagType: %d, TagID: %d", TrackInfo.map_id, TrackInfo.tag_type, TrackInfo.tag_id)
    self.CacheNetTrackTagList[#self.CacheNetTrackTagList + 1] = {
      MapID = TrackInfo.map_id,
      TagType = TrackInfo.tag_type,
      TagID = TrackInfo.tag_id
    }
  end
  self:EndWaitingHandle()
end

function s_CSM_M_Map:HandleCacheNetTrackTagList()
  for _, TrackTagPair in pairs(self.CacheNetTrackTagList) do
    self:HandleNetTrackTag(TrackTagPair)
  end
  self.CacheNetTrackTagList = {}
end

function s_CSM_M_Map:HandleNetTrackTag(TrackTagPair)
  if not self:CanSetTagWhenLimitLayer(TrackTagPair.TagType) then
    return false
  end
  if not self:CanTrackTag(TrackTagPair.MapID, TrackTagPair.TagType, TrackTagPair.TagID, false) then
    _SP.Logger.LogFormat("s_CSM_M_Map HandleCacheNetTrackTagList TrackTag has not exist MapID: %d, TagType: %d, TagID: %d", TrackTagPair.MapID, TrackTagPair.TagType, TrackTagPair.TagID)
    return
  end
  self:InternalSetTrackTag(_SP.DataManager.DataEnumTypeConfig.MapTrackType.MapTag, TrackTagPair.MapID, TrackTagPair.TagType, TrackTagPair.TagID, false)
end

function s_CSM_M_Map:EndWaitingHandle()
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
    self.NetDataWaitingHandle = nil
  end
end

function s_CSM_M_Map:OnTrackTagRsp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_CSM_M_Map:OnTrackTagRsp result = %d", MsgInfo.result)
    return
  end
  _SP.Logger.Log("s_CSM_M_Map:OnTrackTagRsp")
end

function s_CSM_M_Map:OnCancelTrackTagRsp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_CSM_M_Map:OnCancelTrackTagRsp result = %d", MsgInfo.result)
    return
  end
  _SP.Logger.Log("s_CSM_M_Map:OnCancelTrackTagRsp")
end

function s_CSM_M_Map:SetTagData(MapID, TagType, TagID, TagParam)
  local TagSign = self.TagSignCache:GetTagSign(MapID, TagType, TagID)
  TagParam.TagSign = TagSign
  if self.bNeedSetTagInMiniMap then
    TagParam.bStreaming = true
  end
  if self.bNeedQueue == false then
    self:SetTagDataDirect(MapID, TagType, TagID, TagParam)
    self.TagQueueCache[TagSign] = nil
    return
  end
  local CacheItem = self.TagQueueCache[TagSign]
  if CacheItem then
    CacheItem.bRemove = false
    if CacheItem.TagParam then
      _SP.SPUtil.MergeTable(CacheItem.TagParam, TagParam)
    else
      CacheItem.TagParam = TagParam
    end
  else
    CacheItem = self.QueueItemPool:PopObject()
    CacheItem.MapID = MapID
    CacheItem.TagType = TagType
    CacheItem.TagID = TagID
    CacheItem.TagParam = TagParam
    CacheItem.bRemove = false
    self.TagQueueCache[TagSign] = CacheItem
    if TagParam.bUpdateInWhitelist then
      self.TagWhitelistQueue:Enqueue(TagSign)
    else
      self.TagQueue:Enqueue(TagSign)
    end
  end
end

function s_CSM_M_Map:RemoveTagData(MapID, TagType, TagID, bRemoveTrack)
  local TagSign = self.TagSignCache:GetTagSign(MapID, TagType, TagID)
  if self.bNeedQueue == false then
    self:RemoveTagDataDirect(MapID, TagType, TagID, bRemoveTrack)
    self.TagQueueCache[TagSign] = nil
    return
  end
  local CacheItem = self.TagQueueCache[TagSign]
  if CacheItem then
    CacheItem.bRemove = true
    CacheItem.bRemoveTrack = bRemoveTrack
  else
    CacheItem = self.QueueItemPool:PopObject()
    CacheItem.MapID = MapID
    CacheItem.TagType = TagType
    CacheItem.TagID = TagID
    CacheItem.bRemoveTrack = bRemoveTrack
    CacheItem.bRemove = true
    self.TagQueueCache[TagSign] = CacheItem
    local TagInfo = self:GetTagData(MapID, TagType, TagID)
    if TagInfo and TagInfo.bUpdateInWhitelist then
      self.TagWhitelistQueue:Enqueue(TagSign)
    else
      self.TagQueue:Enqueue(TagSign)
    end
  end
end

function s_CSM_M_Map:SetTagDataDirect(MapID, TagType, TagID, TagParam)
  if not self.TagType2Config[TagType] then
    _SP.Logger.LogError("s_CSM_M_Map SetTagData TagType: %d not exist", TagType)
    return
  end
  self.bNeedUpdate = true
  local MapData = self:GetOrCreateWorldMapData(MapID)
  local bSetSucc = MapData:SetMapTagData(self.TagType2Config[TagType].LayerType, TagType, TagID, TagParam)
  if bSetSucc then
    self.bChangeUpdate = true
    self.Delegate_MapTagSet:Broadcast(MapID, TagType, TagID)
  end
  self:RecoverTagParam(TagParam)
end

function s_CSM_M_Map:RemoveTagDataDirect(MapID, TagType, TagID, bRemoveTrack)
  if not self.TagType2Config[TagType] then
    return
  end
  local TagSign = self.TagSignCache:QueryTagSign(MapID, TagType, TagID)
  if not TagSign then
    return
  end
  local MapData = self.WorldMaps[MapID]
  if not MapData then
    return
  end
  if (false == bRemoveTrack or nil == bRemoveTrack) and self:IsTrackTag(MapID, TagType, TagID) then
    return
  end
  self.bNeedUpdate = true
  local bRemoveSucc = MapData:RemoveMapTagData(self.TagType2Config[TagType].LayerType, TagSign)
  if bRemoveSucc then
    self.bChangeUpdate = true
    if self:IsTrackTag(MapID, TagType, TagID) then
      self:RemoveTrackTag(MapID, TagType, TagID)
    end
    self.Delegate_MapTagRemove:Broadcast(MapID, TagType, TagID)
  end
end

function s_CSM_M_Map:GetOrCreateWorldMapData(MapID)
  if not self.WorldMaps[MapID] then
    self.WorldMaps[MapID] = WorldDataClass.New(MapID)
  end
  return self.WorldMaps[MapID]
end

function s_CSM_M_Map:GetMapConfig(MapCfgID)
  local MapTables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapTable)
  return MapTables[MapCfgID]
end

function s_CSM_M_Map:GetMapCfgIDByMapID(MapID)
  local MapDataRows = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldData)
  if not MapDataRows[MapID] then
    return nil
  end
  return MapDataRows[MapID].MapCfgID
end

function s_CSM_M_Map:GetMapConfigByMapID(MapID)
  local MapCfgID = self:GetMapCfgIDByMapID(MapID)
  if nil == MapCfgID then
    return nil
  end
  local MapCfg = self:GetMapConfig(MapCfgID)
  if not MapCfg then
    _SP.Logger.LogError("s_CSM_M_Map GetMapConfigByMapID MapCfgID: %d not exist", MapCfgID)
    return nil
  end
  return MapCfg
end

function s_CSM_M_Map:MakeMapStatus(MapID, MapType, MapConfig)
  return self.SubModuleConfig.MapStatusClass.New(self, MapID, MapType, MapConfig)
end

function s_CSM_M_Map:GetTagData(MapID, TagType, TagID)
  if not self.TagType2Config[TagType] then
    _SP.Logger.LogError("s_CSM_M_Map GetTagData TagType: %d not exist", TagType)
    return nil
  end
  if not self.WorldMaps[MapID] then
    return nil
  end
  local TagSign = self.TagSignCache:QueryTagSign(MapID, TagType, TagID)
  if not TagSign then
    return nil
  end
  return self.TagUniqueMap[TagSign]
end

function s_CSM_M_Map:GetMapStatus(MapType)
  return self.MapStatusData[MapType]
end

function s_CSM_M_Map:CreateMapStatus(MapID, MapType, MapConfig)
  self.MapStatusData[MapType] = self:MakeMapStatus(MapID, MapType, MapConfig)
  return self.MapStatusData[MapType]
end

function s_CSM_M_Map:QueryBigMapTagData(WorldID, MapType, MapPos, ViewSize, OutTagInfoWrapList)
  local CurMapStatus = self:GetMapStatus(MapType)
  if not CurMapStatus then
    _SP.Logger.LogError("s_CSM_M_Map QueryTagsDataByMapPos MapStatus is not exist, WorldID: %d, MapType: %d", WorldID, MapType)
    return
  end
  self:UpdatePlayerLocation()
  local PosX, PosY, ViewX, ViewY = self:GetWorldPosAndSizeFromMap(CurMapStatus, MapPos.X, MapPos.Y, ViewSize.X, ViewSize.Y)
  self:GetOrCreateWorldMapData(WorldID):QueryWorldMapTagsData(CurMapStatus, PosX, PosY, ViewX, ViewY, OutTagInfoWrapList)
  return OutTagInfoWrapList
end

function s_CSM_M_Map:QueryMiniMapTagData(MapID, MapType, MapPos, ViewSize, OutTagInfoWrapList)
  local CurMapStatus = self:GetMapStatus(MapType)
  if not CurMapStatus then
    _SP.Logger.LogError("s_CSM_M_Map RefreshTagDataByMapPos MapStatus is not exist, MapID: %d, MapType: %d", MapID, MapType)
    return
  end
  self:UpdatePlayerLocation()
  local PosX, PosY, ViewX, ViewY = self:GetWorldPosAndSizeFromMap(CurMapStatus, MapPos.X, MapPos.Y, ViewSize.X, ViewSize.Y)
  self:GetOrCreateWorldMapData(MapID):QueryWorldMiniMapTagsData(CurMapStatus, PosX, PosY, ViewX, ViewY, OutTagInfoWrapList)
  return OutTagInfoWrapList
end

function s_CSM_M_Map:QueryMonsterTagData(MapID, MapType, OutTagInfoWrapList)
  local CurMapStatus = self:GetMapStatus(MapType)
  if not CurMapStatus then
    _SP.Logger.LogError("s_CSM_M_Map RefreshTagDataByMapPos MapStatus is not exist, MapID: %d, MapType: %d", MapID, MapType)
    return
  end
  self:GetOrCreateWorldMapData(MapID):QueryWorldMonsterTagsData(CurMapStatus, OutTagInfoWrapList)
  return OutTagInfoWrapList
end

function s_CSM_M_Map:BuildMapGrid()
  for _, MapData in pairs(self.WorldMaps) do
    MapData:BuildWorldMapGrid()
  end
end

function s_CSM_M_Map:RemoveAllMapGrid()
  for _, MapData in pairs(self.WorldMaps) do
    MapData:RemoveAllMapGrid()
  end
end

function s_CSM_M_Map:GetConfigByKey(Key, ConvFunc)
  local Value = self.KeyConfigTable[Key]
  if ConvFunc then
    return ConvFunc(Value)
  end
  return Value
end

function s_CSM_M_Map:SetTrackTag(TrackType, MapID, TagType, TagID)
  local TagSign = self.TagSignCache:GetTagSign(MapID, TagType, TagID)
  local TagInfo = self:GetTagData(MapID, TagType, TagID)
  if not TagInfo then
    local CacheItem = self.TagQueueCache[TagSign]
    if CacheItem then
      CacheItem.TrackType = TrackType
      CacheItem.bNeedTrack = true
      return
    end
  end
  self:SetTrackTagDirect(TrackType, MapID, TagType, TagID)
end

function s_CSM_M_Map:SetTrackTagDirect(TrackType, MapID, TagType, TagID)
  self.bNeedUpdate = true
  if not self:CanTrackTag(MapID, TagType, TagID, true) then
    return
  end
  local HandleObj = self.TrackHandleMap[TrackType]
  if not HandleObj then
    _SP.Logger.LogError("s_CSM_M_Map SetTrackTag TrackType not exist, TrackType: %d", TrackType)
    return
  end
  HandleObj:SetTrackTag(MapID, TagType, TagID, true)
  self.MapTagUnlock:SetTagLockWhitelist(MapID, TagType, TagID)
end

function s_CSM_M_Map:CanTrackTag(MapID, TagType, TagID, bLog)
  if not self:GetMapCfgIDByMapID(MapID) then
    return false
  end
  if not self:CanSetTagWhenLimitLayer(TagType) then
    return false
  end
  if not self:GetTagData(MapID, TagType, TagID) then
    if bLog then
      _SP.Logger.LogWarn("s_CSM_M_Map CheckTrackTag TagData not exist, MapID: %d, TagType: %d, TagID: %d", MapID, TagType, TagID)
    end
    return false
  end
  if self:IsTrackTag(MapID, TagType, TagID) then
    return false
  end
  return true
end

function s_CSM_M_Map:InternalSetTrackTag(TrackType, MapID, TagType, TagID, bNet)
  local HandleObj = self.TrackHandleMap[TrackType]
  if not HandleObj then
    _SP.Logger.LogError("s_CSM_M_Map InternalSetTrackTag TrackType not exist, TrackType: %d", TrackType)
    return
  end
  HandleObj:SetTrackTag(MapID, TagType, TagID, bNet)
end

function s_CSM_M_Map:RemoveTrackTag(MapID, TagType, TagID)
  local TagSign = self.TagSignCache:GetTagSign(MapID, TagType, TagID)
  local TagInfo = self:GetTagData(MapID, TagType, TagID)
  if not TagInfo then
    local CacheItem = self.TagQueueCache[TagSign]
    if CacheItem then
      CacheItem.bNeedTrack = false
      return
    end
  end
  self:InternalRemoveTrackTag(MapID, TagType, TagID, true)
end

function s_CSM_M_Map:InternalRemoveTrackTag(MapID, TagType, TagID, bNet)
  self.bNeedUpdate = true
  for _, HandleObj in pairs(self.TrackHandleMap) do
    if HandleObj:IsTrackTag(MapID, TagType, TagID) then
      HandleObj:RemoveTrackTag(MapID, TagType, TagID, bNet)
    end
  end
end

function s_CSM_M_Map:QueryTrackTagsData(MapType, OutTagInfoWrapList)
  local MapStatus = self:GetMapStatus(MapType)
  if not MapStatus then
    _SP.Logger.LogError("s_CSM_M_Map RefreshTrackTagsData MapStatus is not exist, MapType: %d", MapType)
    return OutTagInfoWrapList
  end
  self:UpdatePlayerLocation()
  ResetTable(self.TempTrackPairList)
  for _, HandleObj in pairs(self.TrackHandleMap) do
    HandleObj:GetTrackTags(self.TempTrackPairList)
  end
  local TagInfoWrap, TagInfo
  for _, TagPair in pairs(self.TempTrackPairList) do
    TagInfo = self:GetTagData(TagPair.MapID, TagPair.TagType, TagPair.TagID)
    if TagInfo then
      TagInfoWrap = self:GetTagInfoWrap(MapStatus, TagInfo, self.PlayerLocation)
      if TagInfoWrap then
        OutTagInfoWrapList[#OutTagInfoWrapList + 1] = TagInfoWrap
      end
    end
  end
  return OutTagInfoWrapList
end

function s_CSM_M_Map:UpdatePlayerLocation()
  PlayerLocX, PlayerLocY, PlayerLocZ = self.RoleManagerModule:GetCharacterLocation()
end

function s_CSM_M_Map:IsTrackTag(MapID, TagType, TagID)
  local TagInfo = self:GetTagData(MapID, TagType, TagID)
  if TagInfo then
    return TagInfo.bTrack == true
  end
  for _, HandleObj in pairs(self.TrackHandleMap) do
    if HandleObj:IsTrackTag(MapID, TagType, TagID) then
      return true
    end
  end
  return false
end

function s_CSM_M_Map:IsNeedCloseTrack(MapID, TagType, TagID)
  local TagInfo = self:GetTagData(MapID, TagType, TagID)
  if not TagInfo then
    return true
  end
  return TagInfo.bNeedCloseTrack or false
end

function s_CSM_M_Map:GetLayerConfig(LayerType)
  return self.LayerType2Config[LayerType]
end

function s_CSM_M_Map:GetTagTypeConfig(TagType)
  return self.TagType2Config[TagType]
end

function s_CSM_M_Map:GetOrderByTagType(TagType)
  local TagCfg = self.TagType2Config[TagType]
  return self.OrderType2Config[TagCfg.OrderType].ShowZOrder
end

function s_CSM_M_Map:GetOrderByOrderType(OrderType)
  return self.OrderType2Config[OrderType].ShowZOrder
end

function s_CSM_M_Map:GetZoomCfgByTagType(TagType)
  local TagCfg = self.TagType2Config[TagType]
  return self.ZoomType2Config[TagCfg.ZoomType]
end

function s_CSM_M_Map:GetTagInfoByUnique(TagSign)
  return self.TagUniqueMap[TagSign]
end

function s_CSM_M_Map:RemoveTagByUnique(TagSign)
  if not self.TagUniqueMap[TagSign] then
    return
  end
  local TagInfo = self.TagUniqueMap[TagSign]
  self:RemoveTagData(TagInfo.MapID, TagInfo.TagType, TagInfo.TagID)
end

function s_CSM_M_Map:RemoveAllNoStreamingTagData()
  local FixedStreamIndex = self.SubModuleConfig.FixedSystemIndex
  local RemoveList = {}
  for _, TagInfo in pairs(self.TagUniqueMap) do
    if TagInfo.SystemIndex ~= FixedStreamIndex and not TagInfo.bStreaming then
      RemoveList[#RemoveList + 1] = TagInfo
    end
  end
  for _, TagInfo in ipairs(RemoveList) do
    self:RemoveTagData(TagInfo.MapID, TagInfo.TagType, TagInfo.TagID, false)
  end
end

function s_CSM_M_Map:EnableMiniMapStream(MiniMapWorldSize)
  self.MapStream:EnableMiniMapStreaming(MiniMapWorldSize)
end

function s_CSM_M_Map:OnCoreTick(DeltaTime)
  if not self.bInBigMap then
    for i = 1, TickHandleNum do
      self:HandleDequeueTag(self.TagQueue)
    end
  end
  if self.TagWhitelistQueue:Length() > 0 then
    local Num = self.bInBigMap and self.TagWhitelistQueue:Length() or 1
    for i = 1, Num do
      self:HandleDequeueTag(self.TagWhitelistQueue)
    end
  end
  if self.bNeedUpdate then
    self.bNeedUpdate = false
    self.Delegate_MapDataUpdated:Broadcast()
  end
  if self.bChangeUpdate then
    self.bChangeUpdate = false
    self:RebuildBigMapGrid()
  end
end

function s_CSM_M_Map:HandleAllQueueTag()
  for i = 1, self.TagQueue:Length() do
    self:HandleDequeueTag(self.TagQueue)
  end
  for i = 1, self.TagWhitelistQueue:Length() do
    self:HandleDequeueTag(self.TagWhitelistQueue)
  end
end

function s_CSM_M_Map:HandleDequeueTag(TagQueue)
  local TagSign = TagQueue:Dequeue()
  if TagSign then
    self.bNeedUpdate = true
    local CacheItem = self.TagQueueCache[TagSign]
    if CacheItem then
      self.TagQueueCache[TagSign] = nil
      if true == CacheItem.bRemove then
        self:RemoveTagDataDirect(CacheItem.MapID, CacheItem.TagType, CacheItem.TagID, CacheItem.bRemoveTrack)
      else
        self:SetTagDataDirect(CacheItem.MapID, CacheItem.TagType, CacheItem.TagID, CacheItem.TagParam)
        if true == CacheItem.bNeedTrack then
          self:SetTrackTagDirect(CacheItem.TrackType, CacheItem.MapID, CacheItem.TagType, CacheItem.TagID)
        elseif CacheItem.bNeedTrack == false then
          self:InternalRemoveTrackTag(CacheItem.MapID, CacheItem.TagType, CacheItem.TagID, true)
        end
      end
      self.QueueItemPool:PushObject(CacheItem)
    else
      _SP.Logger.LogWarn("s_CSM_M_Map OnCoreTick TagSign: %s not exist in TagQueueCache", TagSign)
    end
  end
end

function s_CSM_M_Map:IsInBigMap()
  return self.bInBigMap
end

function s_CSM_M_Map:SetNeedQueue(bNeedQueue)
  self.bNeedQueue = bNeedQueue
end

function s_CSM_M_Map:SetNeedSetTagInMiniMap(bNeed)
  self.bNeedSetTagInMiniMap = bNeed
end

function s_CSM_M_Map:GetTagInfoWrap(MapStatus, TagInfo)
  if not self:IsNeedRefreshTag(MapStatus, TagInfo) then
    return nil
  end
  local RangeMapSizeX, RangeMapSizeY = 0, 0
  if TagInfo.bNeedShowRange then
    local bInRange, bNeedCloseTrack = self:IsNeedShowTagRange(TagInfo)
    if bInRange then
      RangeMapSizeX, RangeMapSizeY = MapStatus:SizeWorldToMap(TagInfo.SizeX, TagInfo.SizeY)
    end
    TagInfo.bNeedCloseTrack = bNeedCloseTrack
  end
  local TagInfoWrap = self:MakeTagInfoWrap(MapStatus, TagInfo, RangeMapSizeX, RangeMapSizeY)
  return TagInfoWrap
end

function s_CSM_M_Map:MakeTagInfoWrap(MapStatus, TagInfo, RangeMapSizeX, RangeMapSizeY)
  local TagInfoWrap = self.TagWrapCacheMapTypeRecord[MapStatus.MapType][TagInfo.TagSign]
  if not TagInfoWrap then
    TagInfoWrap = self.TagWrapPool:PopObject()
    self.TagWrapCacheMapTypeRecord[MapStatus.MapType][TagInfo.TagSign] = TagInfoWrap
  end
  TagInfoWrap.TagInfo = TagInfo
  TagInfoWrap.MapPosX, TagInfoWrap.MapPosY = MapStatus:PosWorldToMap(TagInfo.LocationX, TagInfo.LocationY)
  TagInfoWrap.RangeX, TagInfoWrap.RangeY = MathCeil(RangeMapSizeX), MathCeil(RangeMapSizeY)
  return TagInfoWrap
end

function s_CSM_M_Map:IsNeedShowTagRange(TagInfo)
  if 1 == self.TagType2Config[TagInfo.TagType].bTrackShowRange and not TagInfo.bTrack then
    return false
  end
  RangeDistance = TagInfo.RangeShowDistance
  DeltaX = PlayerLocX - TagInfo.LocationX
  DeltaY = PlayerLocY - TagInfo.LocationY
  DeltaZ = PlayerLocZ - TagInfo.LocationZ
  local TargetDistanceSqr = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
  local bInRange = RangeDistance <= 0 and true or TargetDistanceSqr <= RangeDistance * RangeDistance
  RangeDistance = TagInfo.CloseTrackDistance
  local bNeedCloseTrack = TargetDistanceSqr <= RangeDistance * RangeDistance
  return bInRange, bNeedCloseTrack
end

function s_CSM_M_Map:IsNeedRefreshTag(MapStatus, TagInfo)
  if not TagInfo:IsLocationValid() or not self.MapTagUnlock:IsTagUnlockCanShow(TagInfo) then
    return false
  end
  local TagCfg = self.TagType2Config[TagInfo.TagType]
  if not TagCfg.ShowInBigMap and MapStatus.MapType == BigMapEnum then
    return false
  end
  if not TagCfg.ShowInMiniMap and MapStatus.MapType == MiniMapEnum then
    return false
  end
  if MapStatus.MapType == MiniMapEnum and TagInfo.TagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.CoreCollectionTrack and not TagInfo.bTrack then
    return false
  end
  return true
end

function s_CSM_M_Map:GetWorldPosAndSizeFromMap(CurMapStatus, MapPosX, MapPosY, ViewSizeX, ViewSizeY)
  local ViewX, ViewY = CurMapStatus:SizeMapToWorld(ViewSizeX, ViewSizeY)
  ViewX, ViewY = ViewX * 1.1, ViewY * 1.1
  local PosX, PosY = CurMapStatus:PosMapToWorld(MapPosX, MapPosY)
  return PosX, PosY, ViewX, ViewY
end

function s_CSM_M_Map:GetBounds(PosX, PosY, SizeX, SizeY)
  if not PosX or not PosY then
    return 0, 0, 0, 0
  end
  DeltaX = SizeX * 0.5
  DeltaY = SizeY * 0.5
  return PosX - DeltaX, PosY - DeltaY, PosX + DeltaX, PosY + DeltaY
end

function s_CSM_M_Map:IsBoundsInteract(MinX, MinY, MaxX, MaxY, OtherMinX, OtherMinY, OtherMaxX, OtherMaxY)
  return not (MaxX < OtherMinX) and not (OtherMaxX < MinX) and not (MaxY < OtherMinY) and not (OtherMaxY < MinY)
end

function s_CSM_M_Map:CanSetTagWhenLimitLayer(TagType)
  if not self.TagType2Config[TagType] then
    return false
  end
  local LayerType = self.TagType2Config[TagType].LayerType
  if self.bNeedLimitLayer and not self.CurModuleTypeLayerMap[LayerType] then
    return false
  end
  return true
end

function s_CSM_M_Map:SetUserMapLayerFilter(FilterType)
  self.CurUserSetFilterType = FilterType
  self:SetMapLayerFilter(FilterType)
  _SP.SystemFunctionController:SetSystemParam(_SP.SystemFunctionController.Config.SystemParamKey.UserMapFilterType, FilterType)
end

function s_CSM_M_Map:ResetUserMapLayerFilter()
  self.CurUserSetFilterType = nil
  self:ResetMapLayerFilter()
  _SP.SystemFunctionController:SetSystemParam(_SP.SystemFunctionController.Config.SystemParamKey.UserMapFilterType, nil)
end

function s_CSM_M_Map:InitUserMapLayerFilter()
  local FilterType = _SP.SystemFunctionController:GetSystemParam(_SP.SystemFunctionController.Config.SystemParamKey.UserMapFilterType)
  if FilterType then
    self:SetUserMapLayerFilter(FilterType)
  else
    self:ResetUserMapLayerFilter()
  end
end

function s_CSM_M_Map:GetUserMapLayerFilter()
  return self.CurUserSetFilterType
end

function s_CSM_M_Map:SetMapLayerFilter(FilterType)
  local FilterCfg = self.FilterType2Config[FilterType]
  if not FilterCfg then
    _SP.Logger.LogWarn("s_CSM_M_Map:SetMapLayerFilter FilterType not exist, FilterType: %d", FilterType)
    return
  end
  self.CurFilterType = FilterType
  _SP.SPUtil.ResetTable(self.CurFilterLayerMap)
  for _, LayerType in ipairs(FilterCfg.FilterLayerList) do
    self.CurFilterLayerMap[LayerType] = true
  end
  self.bNeedUpdate = true
  self.Delegate_MapFilterUpdate:Broadcast(self.CurFilterType)
end

function s_CSM_M_Map:ResetMapLayerFilter()
  if self.CurUserSetFilterType then
    self:SetMapLayerFilter(self.CurUserSetFilterType)
    return
  end
  self:SetMapLayerFilter(_SP.DataManager.DataEnumTypeConfig.MapFilterType.Default)
end

function s_CSM_M_Map:GetMapLayerFilterType()
  return self.CurFilterType
end

function s_CSM_M_Map:SetTagDataByNPCInfo(WorldID, SystemNameIndex, NPCID, Position, NPCInfo, SubRegionID)
  if not NPCInfo then
    return
  end
  if not NPCInfo.TagType then
    return
  end
  if not NPCInfo.IconOffset then
    _SP.Logger.LogWarn("s_CSM_M_Map:SetTagDataByNPCInfo, Config error, NPCInfo.IconOffset is nil, NPCID = %q", NPCID)
    return
  end
  local Param = self:GetTagParam()
  Param.SystemIndex = SystemNameIndex
  Param.LocationX = Position.x + NPCInfo.IconOffset.x
  Param.LocationY = Position.y + NPCInfo.IconOffset.y
  Param.LocationZ = Position.z + NPCInfo.IconOffset.z * 0.5
  Param.SubRegionID = SubRegionID
  Param.IconID = NPCInfo.IconID
  Param.FloorID = NPCInfo.FloorID
  Param.UnlockCondition = NPCInfo.UnlockCondition
  self:SetTagData(WorldID, NPCInfo.TagType, NPCID, Param)
end

function s_CSM_M_Map:GetTagParam()
  local Obj = self.TagParamPool:PopObject()
  Obj._pool_create = true
  return Obj
end

function s_CSM_M_Map:RecoverTagParam(TagParam)
  if not TagParam._pool_create then
    return
  end
  self.TagParamPool:PushObject(TagParam)
end

function s_CSM_M_Map:GetCacheTagInfoWrap(MapType, TagSign)
  if not self.TagWrapCacheMapTypeRecord[MapType] then
    return nil
  end
  return self.TagWrapCacheMapTypeRecord[MapType][TagSign]
end

function s_CSM_M_Map:ReleaseTagWrapCache(MapType, TagInfo)
  if not self.TagWrapCacheMapTypeRecord[MapType] then
    return
  end
  local TagInfoWrap = self.TagWrapCacheMapTypeRecord[MapType][TagInfo.TagSign]
  if not TagInfoWrap then
    return
  end
  self.TagWrapCacheMapTypeRecord[MapType][TagInfo.TagSign] = nil
  self.TagWrapPool:PushObject(TagInfoWrap)
end

function s_CSM_M_Map:ReleaseTagWrapCacheByMapType(MapType)
  if not self.TagWrapCacheMapTypeRecord[MapType] then
    return
  end
  for _, TagInfoWrap in pairs(self.TagWrapCacheMapTypeRecord[MapType]) do
    local TagInfo = TagInfoWrap.TagInfo
    self.TagWrapCacheMapTypeRecord[MapType][TagInfo.TagSign] = nil
    self.TagWrapPool:PushObject(TagInfoWrap)
  end
end

function s_CSM_M_Map:BuildBigMapSystemData()
  self:SetNeedQueue(false)
  self:SetNeedSetTagInMiniMap(false)
  self:HandleAllQueueTag()
  for _, Delegate in pairs(self.ParentSubModule.SetTagNotifyMap) do
    if Delegate then
      Delegate:Broadcast(true, {})
    end
  end
  self.ParentSubModule.Delegate_OnOpenBigMap:Broadcast()
  self:BuildMapGrid()
  self.bChangeUpdate = false
  self:SetNeedQueue(true)
  self:SetNeedSetTagInMiniMap(true)
  self.bInBigMap = true
end

function s_CSM_M_Map:ReleaseBigMapSystemData()
  self:SetNeedQueue(false)
  self:HandleAllQueueTag()
  self:RemoveAllNoStreamingTagData()
  self:RemoveAllMapGrid()
  self.ParentSubModule.Delegate_OnCloseBigMap:Broadcast()
  self:SetNeedQueue(true)
  self.bInBigMap = false
end

function s_CSM_M_Map:RebuildBigMapGrid()
  if not self.bInBigMap then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_M_Map:RebuildBigMapGrid")
  self:RemoveAllMapGrid()
  self:BuildMapGrid()
end

function s_CSM_M_Map:InitMapImageTile(WorldID)
  if not self.WorldRegionModule then
    return
  end
  local MapCfg = self:GetMapConfigByMapID(WorldID)
  if not MapCfg then
    return
  end
  local SheetName = MapCfg.TileSheetName
  if not SheetName or "" == SheetName then
    return
  end
  local TileCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[SheetName])
  if not TileCfgTable then
    _SP.Logger.LogCfgError(SheetName, nil, nil, "s_CSM_M_Map InitMapImageTile TileCfgTable not exist, SheetName: %s, MapCfgID: %d", SheetName, MapCfg.ID)
    return
  end
  local ColName = "ID_"
  local ColIDName
  local TileTable = {}
  local ExtraTileTable = {}
  self.MapTileTable[MapCfg.ID] = TileTable
  self.MapTileExtraTable[MapCfg.ID] = ExtraTileTable
  for i = 0, MapCfg.TileRowNum - 1 do
    for j = 0, MapCfg.TileColNum - 1 do
      ColIDName = ColName .. j
      local TileIDList = TileCfgTable[i][ColIDName]
      if not TileTable[i] then
        TileTable[i] = {}
      end
      if TileIDList and TileIDList[1] then
        TileTable[i][j] = TileIDList[1]
      else
        TileTable[i][j] = 0
      end
      if TileIDList and TileIDList[2] then
        if not ExtraTileTable[i] then
          ExtraTileTable[i] = {}
        end
        ExtraTileTable[i][j] = TileIDList[2]
      end
    end
  end
end

function s_CSM_M_Map:InitMapRegionInfo(WorldID)
  if not self.WorldRegionModule then
    return
  end
  local MapCfg = self:GetMapConfigByMapID(WorldID)
  if not MapCfg then
    return
  end
  local SheetName = MapCfg.RegionSheetName
  if not SheetName or "" == SheetName then
    return
  end
  local RegionCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[SheetName])
  if not RegionCfgTable then
    _SP.Logger.LogCfgError(SheetName, nil, nil, "s_CSM_M_Map InitMapRegionInfo RegionCfgTable not exist, SheetName: %s, MapCfgID: %d", SheetName, MapCfg.ID)
    return
  end
  local TileSubregionMap = {}
  self.TileID2SubRegionIDTable[MapCfg.ID] = TileSubregionMap
  local SubRegionExtraTileMap = {}
  self.SubRegionExtraTileTable[MapCfg.ID] = SubRegionExtraTileMap
  for SubRegionID, RegionCfg in pairs(RegionCfgTable) do
    self.SubRegionID2InfoConfig[SubRegionID] = RegionCfg
    if RegionCfg.TileIDList then
      for _, TileID in ipairs(RegionCfg.TileIDList) do
        if not TileSubregionMap[TileID] then
          TileSubregionMap[TileID] = {}
        end
        TileSubregionMap[TileID][SubRegionID] = true
      end
    else
      _SP.Logger.LogWarn("s_CSM_M_Map InitMapRegionInfo RegionCfg TileIDList is nil, SubRegionID: %d", SubRegionID)
    end
    if RegionCfg.ExtraTileIDList then
      SubRegionExtraTileMap[SubRegionID] = {}
      for _, TileID in ipairs(RegionCfg.ExtraTileIDList) do
        SubRegionExtraTileMap[SubRegionID][TileID] = true
      end
    end
  end
end

function s_CSM_M_Map:GetMapTileTable(MapCfgID)
  return self.MapTileTable[MapCfgID]
end

function s_CSM_M_Map:GetMapTileExtraTable(MapCfgID)
  return self.MapTileExtraTable[MapCfgID]
end

function s_CSM_M_Map:GetTileSubregionIDTable(MapCfgID)
  return self.TileID2SubRegionIDTable[MapCfgID]
end

function s_CSM_M_Map:GetSubRegionExtraTileTable(MapCfgID)
  return self.SubRegionExtraTileTable[MapCfgID]
end

function s_CSM_M_Map:UpdateTagLocationInTrack(MapID, TagType, TagID, X, Y, Z)
  local TagInfo = self:GetTagData(MapID, TagType, TagID)
  if not TagInfo then
    return
  end
  TagInfo.LocationX = X
  TagInfo.LocationY = Y
  TagInfo.LocationZ = Z
  self.bNeedUpdate = true
end

return s_CSM_M_Map
