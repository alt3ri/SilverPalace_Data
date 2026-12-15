local lt_Common_Map_WorldMapData = {}
local LayerClassMap = {}
local DefaultLayerClass = _SP.MakeClass("/Module/CommonSubModule/SubModule_Map/ModuleSystem/lt_Common_Map_MapLayerBase")
local QueryTagUIDList = {}
local ResetTable = _SP.SPUtil.ResetTable
local MonsterLayerType = _SP.DataManager.DataEnumTypeConfig.MapLayerType.Monster

function lt_Common_Map_WorldMapData:OnConstruct(MapID)
  self.MapID = MapID
  self.LayerData = {}
  self.MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
end

function lt_Common_Map_WorldMapData:GetLayer(LayerType)
  return self.LayerData[LayerType]
end

function lt_Common_Map_WorldMapData:CreateLayer(LayerType)
  local LayerObj
  if LayerClassMap[LayerType] then
    LayerObj = LayerClassMap[LayerType].New(self.MapID, LayerType)
  else
    LayerObj = DefaultLayerClass.New(self.MapID, LayerType)
  end
  return LayerObj
end

function lt_Common_Map_WorldMapData:SetMapTagData(LayerType, TagType, TagID, TagParam)
  if not self.MapSys.LayerType2Config[LayerType] then
    _SP.Logger.LogError("lt_Common_Map_WorldMapData SetMapTagData LayerType: %d not exist, TagType: %d, TagID: %d, TagParam: %s", LayerType, TagType, TagID, _SP.SPUtil.print_r_dump(TagParam))
    return false
  end
  if not self.LayerData[LayerType] then
    if not self.MapSys:CanSetTagWhenLimitLayer(TagType) then
      _SP.Logger.LogFormat("lt_Common_Map_WorldMapData SetMapTagData LayerType cannot create, LayerType: %d, TagType: %d, TagID: %d", LayerType, TagType, TagID)
      return false
    end
    self.LayerData[LayerType] = self:CreateLayer(LayerType)
  end
  return self.LayerData[LayerType]:SetLayerTagData(TagType, TagID, TagParam)
end

function lt_Common_Map_WorldMapData:RemoveMapTagData(LayerType, TagSign)
  local Layer = self.LayerData[LayerType]
  if not Layer then
    return false
  end
  return Layer:RemoveLayerTagData(TagSign)
end

function lt_Common_Map_WorldMapData:BuildWorldMapGrid()
  for _, Layer in pairs(self.LayerData) do
    Layer:BuildLayerGrids()
  end
end

function lt_Common_Map_WorldMapData:RemoveAllMapGrid()
  for _, Layer in pairs(self.LayerData) do
    Layer:RemoveAllGrid()
  end
end

function lt_Common_Map_WorldMapData:QueryWorldMapTagsData(MapStatus, PosX, PosY, SizeX, SizeY, OutTagInfoWrapList)
  local MapSys = self.MapSys
  local CurZoomLevel = MapStatus:GetCurZoomLevel()
  local Layer, TagInfo, TagWrap
  ResetTable(QueryTagUIDList)
  if MapSys.CurFilterType then
    for LayerType, _ in pairs(MapSys.CurFilterLayerMap) do
      Layer = self.LayerData[LayerType]
      if Layer then
        Layer:QueryLayerTagsData(CurZoomLevel, PosX, PosY, SizeX, SizeY, QueryTagUIDList)
      end
    end
  else
    for _, InLayer in pairs(self.LayerData) do
      InLayer:QueryLayerTagsData(CurZoomLevel, PosX, PosY, SizeX, SizeY, QueryTagUIDList)
    end
  end
  for _, TagUID in ipairs(QueryTagUIDList) do
    TagInfo = MapSys.TagUniqueMap[TagUID]
    if TagInfo then
      TagWrap = MapSys:GetTagInfoWrap(MapStatus, TagInfo)
      if TagWrap then
        OutTagInfoWrapList[#OutTagInfoWrapList + 1] = TagWrap
      end
    end
  end
end

function lt_Common_Map_WorldMapData:QueryWorldMiniMapTagsData(MapStatus, PosX, PosY, SizeX, SizeY, OutTagInfoWrapList)
  local MapSys = self.MapSys
  local MinX, MinY, MaxX, MaxY = MapSys:GetBounds(PosX, PosY, SizeX, SizeY)
  local Layer, TagInfo, TagWrap
  ResetTable(QueryTagUIDList)
  if MapSys.CurFilterType then
    for LayerType, _ in pairs(MapSys.CurFilterLayerMap) do
      Layer = self.LayerData[LayerType]
      if Layer then
        Layer:QueryLayerMiniMapTagData(PosX, PosY, SizeX, SizeY, QueryTagUIDList)
      end
    end
  else
    for _, InLayer in pairs(self.LayerData) do
      InLayer:QueryLayerMiniMapTagData(PosX, PosY, SizeX, SizeY, QueryTagUIDList)
    end
  end
  for _, TagUID in ipairs(QueryTagUIDList) do
    TagInfo = self.MapSys.TagUniqueMap[TagUID]
    if TagInfo and MapSys:IsBoundsInteract(TagInfo.MinX, TagInfo.MinY, TagInfo.MaxX, TagInfo.MaxY, MinX, MinY, MaxX, MaxY) then
      TagWrap = MapSys:GetTagInfoWrap(MapStatus, TagInfo)
      if TagWrap then
        OutTagInfoWrapList[#OutTagInfoWrapList + 1] = TagWrap
      end
    end
  end
end

function lt_Common_Map_WorldMapData:QueryWorldMonsterTagsData(MapStatus, OutTagInfoWrapList)
  local MapSys = self.MapSys
  local Layer, TagInfo, TagWrap
  ResetTable(QueryTagUIDList)
  Layer = self.LayerData[MonsterLayerType]
  if Layer then
    Layer:QueryBattleRadarTagData(QueryTagUIDList)
  end
  for _, TagUID in ipairs(QueryTagUIDList) do
    TagInfo = self.MapSys.TagUniqueMap[TagUID]
    if TagInfo then
      TagWrap = MapSys:GetTagInfoWrap(MapStatus, TagInfo)
      if TagWrap then
        OutTagInfoWrapList[#OutTagInfoWrapList + 1] = TagWrap
      end
    end
  end
end

return lt_Common_Map_WorldMapData
