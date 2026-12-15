local lt_Common_Map_MapLayerBase = {}
local TagClass = _SP.MakeClass("/Module/CommonSubModule/SubModule_Map/ModuleSystem/lt_Common_Map_TagInfo")
local RecordQueryTagUIDMap = {}

function lt_Common_Map_MapLayerBase:OnConstruct(MapID, LayerType)
  self.MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
  self.MapID = MapID
  self.LayerType = LayerType
  self.ZoomLevel2GridID = {}
  self.LayerTags = {}
  self.MiniMapTags = {}
  if not self.MapSys.SubModuleConfig.NoUseMiniGridLayers[self.LayerType] then
    local MiniGridObj = self.MapSys.CppMapSystem:CreateMapMiniGrid()
    MiniGridObj.CellSize = 5000
    self.MiniGridID = MiniGridObj.GridID
  end
end

function lt_Common_Map_MapLayerBase:MakeTagInfo(MapID, TagType, TagID, TagSign)
  return TagClass.New(MapID, TagType, TagID, TagSign)
end

function lt_Common_Map_MapLayerBase:SetLayerTagData(TagType, TagID, TagParam)
  local TagSign = TagParam.TagSign
  local TagInfo
  if self.LayerTags[TagSign] == nil then
    TagInfo = self:MakeTagInfo(self.MapID, TagType, TagID, TagSign)
    self.LayerTags[TagInfo.TagSign] = TagInfo
    TagInfo:UpdateParam(self.MapSys, TagParam)
    self:OnAddToLayer(TagInfo)
  else
    TagInfo = self.LayerTags[TagSign]
    self:CheckNeedRefreshMiniGrid(TagInfo, TagParam)
    TagInfo:UpdateParam(self.MapSys, TagParam)
  end
  if not self.MiniMapTags[TagInfo.TagSign] then
    self:TryAddTagToMiniMap(TagInfo)
  else
    self:UpdateTagInMiniMap(TagInfo)
  end
  return true
end

function lt_Common_Map_MapLayerBase:CheckNeedRefreshMiniGrid(TagInfo, TagParam)
  if not self.MiniGridID then
    return
  end
  if not self.MiniMapTags[TagInfo.TagSign] then
    return
  end
  if TagParam.LocationX or TagParam.LocationY or TagParam.SizeX or TagParam.SizeY then
    TagInfo.OldLocationX = TagInfo.LocationX
    TagInfo.OldLocationY = TagInfo.LocationY
    TagInfo.OldSizeX = TagInfo.SizeX
    TagInfo.OldSizeY = TagInfo.SizeY
    TagInfo.bNeedUpdateMiniMap = true
  end
end

function lt_Common_Map_MapLayerBase:OnAddToLayer(TagInfo)
  self.MapSys.TagUniqueMap[TagInfo.TagSign] = TagInfo
  if TagInfo.SubRegionID or TagInfo.UnlockCondition then
    self:HandleTagUnlock(TagInfo)
  end
end

function lt_Common_Map_MapLayerBase:TryAddTagToMiniMap(TagInfo)
  if not self.MapSys.bNeedSetTagInMiniMap then
    return
  end
  if not self.MapSys.TagType2Config[TagInfo.TagType].ShowInMiniMap then
    return
  end
  self.MiniMapTags[TagInfo.TagSign] = TagInfo
  if self.MiniGridID then
    self.MapSys.CppMapSystem:SetTagToMapMiniGrid(self.MiniGridID, TagInfo.TagSign, TagInfo.LocationX, TagInfo.LocationY, TagInfo.SizeX, TagInfo.SizeY)
  end
end

function lt_Common_Map_MapLayerBase:UpdateTagInMiniMap(TagInfo)
  if not self.MiniMapTags[TagInfo.TagSign] then
    return
  end
  if not TagInfo.bNeedUpdateMiniMap then
    return
  end
  if self.MiniGridID then
    self.MapSys.CppMapSystem:RemoveTagFromMiniGrid(self.MiniGridID, TagInfo.TagSign, TagInfo.OldLocationX, TagInfo.OldLocationY, TagInfo.OldSizeX, TagInfo.OldSizeY)
    self.MapSys.CppMapSystem:SetTagToMapMiniGrid(self.MiniGridID, TagInfo.TagSign, TagInfo.LocationX, TagInfo.LocationY, TagInfo.SizeX, TagInfo.SizeY)
  end
  TagInfo.bNeedUpdateMiniMap = false
end

function lt_Common_Map_MapLayerBase:OnRemoveFromLayer(TagInfo)
  if self.MiniMapTags[TagInfo.TagSign] then
    self.MiniMapTags[TagInfo.TagSign] = nil
    if self.MiniGridID then
      self.MapSys.CppMapSystem:RemoveTagFromMiniGrid(self.MiniGridID, TagInfo.TagSign, TagInfo.LocationX, TagInfo.LocationY, TagInfo.SizeX, TagInfo.SizeY)
    end
  end
  if self.MapSys.TagUniqueMap[TagInfo.TagSign] then
    self.MapSys.TagUniqueMap[TagInfo.TagSign] = nil
  end
  if not TagInfo.bUnlock then
    self.MapSys.MapTagUnlock:RemoveTagFromWaitUnlock(TagInfo)
  end
end

function lt_Common_Map_MapLayerBase:RemoveLayerTagData(TagSign)
  if not self.LayerTags[TagSign] then
    return false
  end
  local TagInfo = self.LayerTags[TagSign]
  self.LayerTags[TagSign] = nil
  self:OnRemoveFromLayer(TagInfo)
  return true
end

function lt_Common_Map_MapLayerBase:HandleTagUnlock(TagInfo)
  local MapTagUnlockSys = self.MapSys.MapTagUnlock
  if not MapTagUnlockSys:IsRegionUnlock(TagInfo.TagType, TagInfo.SubRegionID) then
    MapTagUnlockSys:SetTagToWaitRegionUnlock(TagInfo)
    TagInfo.bUnlock = false
  end
  if not MapTagUnlockSys:IsConditionUnlock(TagInfo.UnlockCondition) then
    MapTagUnlockSys:SetTagToWaitConditionUnlock(TagInfo)
    TagInfo.bUnlock = false
  end
end

function lt_Common_Map_MapLayerBase:BuildLayerGrids()
  local CppMapSystem = self.MapSys.CppMapSystem
  for Level, Cfg in pairs(self.MapSys.ZoomLevel2Config) do
    local MapGridObj = CppMapSystem:CreateMapGrid()
    MapGridObj.CellSize = Cfg.CellSize
    MapGridObj.MaxDepth = Cfg.MaxDepth
    MapGridObj.MaxLeafElements = Cfg.MaxLeafElements
    self.ZoomLevel2GridID[Level] = MapGridObj.GridID
  end
  for TagUID, TagInfo in pairs(self.LayerTags) do
    for Level, GridID in pairs(self.ZoomLevel2GridID) do
      if TagInfo:IsInCurZoomLevel(self.MapSys, Level) and TagInfo:IsLocationValid() then
        CppMapSystem:SetTagToGrid(GridID, TagUID, TagInfo.LocationX, TagInfo.LocationY, TagInfo.SizeX, TagInfo.SizeY)
      end
    end
  end
  for _, GridID in pairs(self.ZoomLevel2GridID) do
    CppMapSystem:BuildMapGrid(GridID)
  end
end

function lt_Common_Map_MapLayerBase:RemoveAllGrid()
  self.MapSys.CppMapSystem:DestroyAllMapGrid()
  _SP.SPUtil.ResetTable(self.ZoomLevel2GridID)
end

function lt_Common_Map_MapLayerBase:QueryLayerTagsData(CurZoomLevel, PosX, PosY, SizeX, SizeY, OutTagUIDList)
  local GridID = self.ZoomLevel2GridID[CurZoomLevel]
  if not GridID then
    _SP.Logger.LogError("lt_Common_Map_MapLayerBase:QueryLayerTagsData no GridID, LayerType: %q, ZoomLevel: %q", self.LayerType, CurZoomLevel)
    return
  end
  self.MapSys.CppMapSystem:QueryTagsData(GridID, PosX, PosY, SizeX, SizeY)
  local TagUIDs = self.MapSys.CppMapSystem.QueryTagUIDsResult
  local TagUID
  _SP.SPUtil.ResetTable(RecordQueryTagUIDMap)
  for i = 1, TagUIDs:Num() do
    TagUID = TagUIDs:Get(i)
    if not RecordQueryTagUIDMap[TagUID] then
      RecordQueryTagUIDMap[TagUID] = true
      OutTagUIDList[#OutTagUIDList + 1] = TagUID
    end
  end
end

function lt_Common_Map_MapLayerBase:QueryLayerMiniMapTagData(PosX, PosY, SizeX, SizeY, OutTagUIDList)
  if self.MiniGridID then
    self.MapSys.CppMapSystem:QueryMapMiniGridTagsData(self.MiniGridID, PosX, PosY, SizeX, SizeY)
    local TagUIDs = self.MapSys.CppMapSystem.QueryTagUIDsResult
    local TagUID
    _SP.SPUtil.ResetTable(RecordQueryTagUIDMap)
    for i = 1, TagUIDs:Num() do
      TagUID = TagUIDs:Get(i)
      if not RecordQueryTagUIDMap[TagUID] then
        RecordQueryTagUIDMap[TagUID] = true
        OutTagUIDList[#OutTagUIDList + 1] = TagUID
      end
    end
  else
    for TagUID, _ in pairs(self.MiniMapTags) do
      OutTagUIDList[#OutTagUIDList + 1] = TagUID
    end
  end
end

function lt_Common_Map_MapLayerBase:QueryBattleRadarTagData(OutTagUIDList)
  for TagUID, _ in pairs(self.MiniMapTags) do
    OutTagUIDList[#OutTagUIDList + 1] = TagUID
  end
end

return lt_Common_Map_MapLayerBase
