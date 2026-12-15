local s_CSM_M_MapDebug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local TagListModeAll = "All"
local TagListModeMiniMap = "MiniMap"
local TagListModeMiniMapDisplay = "MiniMapDisplay"
local TagListModeBigMap = "BigMap"
local TagListModeMiniGrid = "MiniGrid"
local TagListModeBigGrid = "BigGrid"

function s_CSM_M_MapDebug:OnConstruct()
end

function s_CSM_M_MapDebug:OnInitialize()
  self.MapSystem = self:GetSubModuleOtherSystem("Map")
  self.MapUISystem = self:GetOtherSubModule("MapUISubModule")
end

function s_CSM_M_MapDebug:OnUnInitialize()
end

function s_CSM_M_MapDebug:OnCoreTick(DeltaTime)
end

function s_CSM_M_MapDebug:ApplyPanelData()
end

function s_CSM_M_MapDebug:OnStartDebugClick(BEnable)
  self.ParentSubModule:SetEnableDebug(BEnable)
end

function s_CSM_M_MapDebug:OnShowAllTagClick()
  self.TagListMode = TagListModeAll
  self:UpdatePanelData()
end

function s_CSM_M_MapDebug:OnShowMiniMapTagClick()
  self.TagListMode = TagListModeMiniMap
  self:UpdatePanelData()
end

function s_CSM_M_MapDebug:OnShowMiniMapDisplayClick()
  self.TagListMode = TagListModeMiniMapDisplay
  self:UpdatePanelData()
end

function s_CSM_M_MapDebug:OnShowBigMapTagClick()
  self.TagListMode = TagListModeBigMap
  self:UpdatePanelData()
end

function s_CSM_M_MapDebug:OnShowMiniGridClick()
  self.TagListMode = TagListModeMiniGrid
  self:UpdatePanelData()
end

function s_CSM_M_MapDebug:OnShowBigGridClick()
  self.TagListMode = TagListModeBigGrid
  self:UpdatePanelData()
end

function s_CSM_M_MapDebug:OnSearchClick(SearchText)
  self.SearchText = tostring(SearchText or "")
  self:UpdatePanelData()
end

function s_CSM_M_MapDebug:ApplySearchFilter(TextList)
  if self.SearchText == "" then
    return TextList
  end
  local ResultList = {
    TextList[1]
  }
  for Index = 2, #TextList do
    local Text = TextList[Index]
    if string.find(Text, self.SearchText, 1, true) then
      ResultList[#ResultList + 1] = Text
    end
  end
  return ResultList
end

function s_CSM_M_MapDebug:GetMiniMapTagList()
  return self:GetTagListByMode(TagListModeMiniMap)
end

function s_CSM_M_MapDebug:GetMiniMapDisplayTagList()
  local TagList = {}
  if not self.MapUISystem then
    return TagList
  end
  local MapUISystem = self.MapUISystem.SubSystems and self.MapUISystem.SubSystems.MapUI or self.MapUISystem
  local MapDataMode = MapUISystem.CurMapDataMode
  local ModeParam = MapUISystem.MapDataModeParamMap and MapUISystem.MapDataModeParamMap[MapDataMode]
  if not ModeParam then
    return TagList
  end
  self.MapSystem:QueryMiniMapTagData(ModeParam.MapID, ModeParam.MapType, ModeParam.MapPos, ModeParam.ViewSize, TagList)
  return TagList
end

function s_CSM_M_MapDebug:GetBigMapTagList()
  return self:GetTagListByMode(TagListModeBigMap)
end

function s_CSM_M_MapDebug:GetTagListByMode(TagListMode)
  local TagList = {}
  local TagSignMap = {}
  for _, WorldMapData in pairs(self.MapSystem.WorldMaps) do
    for LayerType, LayerData in pairs(WorldMapData.LayerData) do
      if self:IsLayerVisible(LayerType) then
        local SourceTagMap = TagListMode == TagListModeMiniMap and LayerData.MiniMapTags or LayerData.LayerTags
        for TagSign, TagInfo in pairs(SourceTagMap) do
          if not TagSignMap[TagSign] then
            TagSignMap[TagSign] = true
            TagList[#TagList + 1] = TagInfo
          end
        end
      end
    end
  end
  return TagList
end

function s_CSM_M_MapDebug:IsLayerVisible(LayerType)
  if not self.MapSystem.CurFilterType then
    return true
  end
  return self.MapSystem.CurFilterLayerMap[LayerType] == true
end

function s_CSM_M_MapDebug:MakeCellTagText(TagUIDList, UniqueTagUIDMap)
  local TagStrList = {}
  for _, TagUID in ipairs(TagUIDList) do
    local TagInfo = self.MapSystem.TagUniqueMap[TagUID]
    if TagInfo then
      TagStrList[#TagStrList + 1] = string.format("%d(%s)", TagInfo.TagID, self.ParentSubModule:GetTagTypeName(TagInfo.TagType))
    else
      TagStrList[#TagStrList + 1] = string.format("Unknown(%d)", TagUID)
    end
    UniqueTagUIDMap[TagUID] = true
  end
  return string.format("[%d] %s", #TagUIDList, table.concat(TagStrList, ","))
end

function s_CSM_M_MapDebug:GetUniqueTagUIDCount(UniqueTagUIDMap)
  local TagCnt = 0
  for _ in pairs(UniqueTagUIDMap) do
    TagCnt = TagCnt + 1
  end
  return TagCnt
end

function s_CSM_M_MapDebug:GetMiniGridData()
  local GridDataList = {}
  local UniqueTagUIDMap = {}
  for MapID, WorldMapData in pairs(self.MapSystem.WorldMaps) do
    for LayerType, LayerData in pairs(WorldMapData.LayerData) do
      if LayerData.MiniGridID then
        local MiniGrid = self.MapSystem.CppMapSystem:GetMapMiniGrid(LayerData.MiniGridID)
        if MiniGrid then
          GridDataList[#GridDataList + 1] = string.format("WorldID: %s, LayerType: %s, MiniGridID: %d", tostring(MapID), self.ParentSubModule:GetLayerTypeName(LayerType), LayerData.MiniGridID)
          local CoordList = MiniGrid.CellCoordToCellUID:Keys()
          for Index = 1, CoordList:Length() do
            local Coord = CoordList:Get(Index)
            local CellUID = MiniGrid.CellCoordToCellUID:Find(Coord)
            if nil ~= CellUID then
              local Cell = MiniGrid.CellMap:FindRef(CellUID)
              if Cell then
                local CellTagUIDList = Cell.TagUIDs:ToTable()
                GridDataList[#GridDataList + 1] = string.format("(%d, %d): %s", Coord.X, Coord.Y, self:MakeCellTagText(CellTagUIDList, UniqueTagUIDMap))
              end
            end
          end
        end
      end
    end
  end
  return GridDataList, self:GetUniqueTagUIDCount(UniqueTagUIDMap)
end

function s_CSM_M_MapDebug:GetBigGridData()
  local GridDataList = {}
  local UniqueTagUIDMap = {}
  for MapID, WorldMapData in pairs(self.MapSystem.WorldMaps) do
    for LayerType, LayerData in pairs(WorldMapData.LayerData) do
      for ZoomLevel, GridID in pairs(LayerData.ZoomLevel2GridID) do
        if GridID then
          local MapGrid = self.MapSystem.CppMapSystem:GetMapGrid(GridID)
          if MapGrid then
            GridDataList[#GridDataList + 1] = string.format("WorldID: %s, LayerType: %s, ZoomLevel: %s, GridID: %d", tostring(MapID), self.ParentSubModule:GetLayerTypeName(LayerType), tostring(ZoomLevel), GridID)
            local CoordList = MapGrid.CellCoordToCellUID:Keys()
            for Index = 1, CoordList:Length() do
              local Coord = CoordList:Get(Index)
              local CellUID = MapGrid.CellCoordToCellUID:Find(Coord)
              if nil ~= CellUID then
                local Cell = MapGrid.CellMap:FindRef(CellUID)
                if Cell then
                  local CellTagUIDList = Cell.TagUIDs:ToTable()
                  GridDataList[#GridDataList + 1] = string.format("(%d, %d): %s", Coord.X, Coord.Y, self:MakeCellTagText(CellTagUIDList, UniqueTagUIDMap))
                end
              end
            end
          end
        end
      end
    end
  end
  return GridDataList, self:GetUniqueTagUIDCount(UniqueTagUIDMap)
end

function s_CSM_M_MapDebug:UpdatePanelData()
  local TagCnt = 0
  local TagModeName = "\230\128\187\228\189\147"
  if self.TagListMode == TagListModeMiniMap then
    TagModeName = "\229\176\143\229\156\176\229\155\190\230\149\176\230\141\174"
  elseif self.TagListMode == TagListModeMiniMapDisplay then
    TagModeName = "\229\176\143\229\156\176\229\155\190\230\152\190\231\164\186"
  elseif self.TagListMode == TagListModeBigMap then
    TagModeName = "\229\164\167\229\156\176\229\155\190"
  elseif self.TagListMode == TagListModeMiniGrid then
    TagModeName = "\229\176\143\229\156\176\229\155\190Grid"
  elseif self.TagListMode == TagListModeBigGrid then
    TagModeName = "\229\164\167\229\156\176\229\155\190Grid"
  end
  local TagStrList = {
    string.format("\229\189\147\229\137\141\230\168\161\229\188\143: %s", TagModeName)
  }
  if self.TagListMode == TagListModeMiniGrid then
    local GridDataList
    GridDataList, TagCnt = self:GetMiniGridData()
    for _, GridData in ipairs(GridDataList) do
      TagStrList[#TagStrList + 1] = GridData
    end
    self.LoadedTagNum[3] = tostring(TagCnt)
    self.TagData[3] = table.concat(self:ApplySearchFilter(TagStrList), "\n")
    self.BigMapStatus[3] = self:GetMapStatusText(BigMapEnum)
    self.MiniMapStatus[3] = self:GetMapStatusText(MiniMapEnum)
    self:ApplyPanelData()
    return
  end
  if self.TagListMode == TagListModeBigGrid then
    local GridDataList
    GridDataList, TagCnt = self:GetBigGridData()
    for _, GridData in ipairs(GridDataList) do
      TagStrList[#TagStrList + 1] = GridData
    end
    self.LoadedTagNum[3] = tostring(TagCnt)
    self.TagData[3] = table.concat(self:ApplySearchFilter(TagStrList), "\n")
    self.BigMapStatus[3] = self:GetMapStatusText(BigMapEnum)
    self.MiniMapStatus[3] = self:GetMapStatusText(MiniMapEnum)
    self:ApplyPanelData()
    return
  end
  local TagList = self.MapSystem.TagUniqueMap
  if self.TagListMode == TagListModeMiniMap then
    TagList = self:GetMiniMapTagList()
  elseif self.TagListMode == TagListModeMiniMapDisplay then
    TagList = self:GetMiniMapDisplayTagList()
  elseif self.TagListMode == TagListModeBigMap then
    TagList = self:GetBigMapTagList()
  end
  for _, TagInfo in pairs(TagList) do
    local TagData = TagInfo.TagInfo or TagInfo
    TagCnt = TagCnt + 1
    TagStrList[#TagStrList + 1] = string.format("Type: %s, ID: %d, UID: %d, WorldID: %q, SubRegionID: %q, bUnlock: %q", self.ParentSubModule:GetTagTypeName(TagData.TagType), TagData.TagID, TagData.TagSign, TagData.MapID, TagData.SubRegionID, TagData.bUnlock)
  end
  self.LoadedTagNum[3] = tostring(TagCnt)
  self.TagData[3] = table.concat(self:ApplySearchFilter(TagStrList), "\n")
  self.BigMapStatus[3] = self:GetMapStatusText(BigMapEnum)
  self.MiniMapStatus[3] = self:GetMapStatusText(MiniMapEnum)
  self:ApplyPanelData()
end

function s_CSM_M_MapDebug:GetMapStatusText(MapType)
  local MapStatus = self.MapSystem:GetMapStatus(MapType)
  if not MapStatus then
    return "None"
  end
  local CppMapStatus = MapStatus.CppMapStatus
  return string.format("Offset: %s, Scale: %f", tostring(CppMapStatus.Offset), CppMapStatus.ScaleValue)
end

return s_CSM_M_MapDebug
