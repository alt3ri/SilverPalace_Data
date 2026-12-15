local lt_Common_Map_MapStatus = {}
local TempX, TempY

function lt_Common_Map_MapStatus:OnConstruct(MapSys, MapID, MapType, MapConfig)
  self.CppMapStatus = MapSys.CppMapSystem:CreateMapStatus(MapType)
  self.CppMapStatus:SetMapType(MapType)
  self.CppMapStatus:SetScaleMin(MapConfig.ScaleMin)
  self.CppMapStatus:SetScaleMax(MapConfig.ScaleMax)
  self.CppMapStatus:SetAlpha(MapConfig.BeginAlpha)
  self.CppMapStatus:SetOffset(0, 0)
  self.CppMapStatus:SetMinOffset(MapConfig.MinOffset.x, MapConfig.MinOffset.y)
  self.CppMapStatus:SetMaxOffset(MapConfig.MaxOffset.x, MapConfig.MaxOffset.y)
  local OriginSizeX = MapConfig.TileColNum * MapConfig.TileSize.x
  local OriginSizeY = MapConfig.TileRowNum * MapConfig.TileSize.y
  self.CppMapStatus:SetMapImageOriginSize(OriginSizeX, OriginSizeY)
  self.CppMapStatus:SetMapCenterPosInWorld(MapConfig.MapCenterPosInWorld.x, MapConfig.MapCenterPosInWorld.y)
  self.CppMapStatus:SetPixelSizeRate(MapConfig.PixelSizeRate)
  local MapSizeInWorld = self.CppMapStatus.MapImageOriginSize * MapConfig.PixelSizeRate
  self.CppMapStatus:SetMapSizeInWorld(MapSizeInWorld.x, MapSizeInWorld.y)
  self.CppMapStatus:SetScaleValueByAlpha(self.CppMapStatus.Alpha)
  self.MapID = MapID
  self.MapType = MapType
  self.MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
end

function lt_Common_Map_MapStatus:GetScaleValueByAlpha(Alpha)
  return self.CppMapStatus:CalcScaleValueByAlpha(Alpha)
end

function lt_Common_Map_MapStatus:GetAlphaByScaleValue(ScaleValue)
  return self.CppMapStatus:CalcAlphaByScaleValue(ScaleValue)
end

function lt_Common_Map_MapStatus:PosWorldToMap(TagWorldPosX, TagWorldPosY)
  TempX, TempY = self.CppMapStatus:PosWorldToMap(TagWorldPosX, TagWorldPosY, 0, 0)
  return TempX, TempY
end

function lt_Common_Map_MapStatus:PosMapToWorld(TagMapPosX, TagMapPosY)
  TempX, TempY = self.CppMapStatus:PosMapToWorld(TagMapPosX, TagMapPosY, 0, 0)
  return TempX, TempY
end

function lt_Common_Map_MapStatus:SizeMapToWorld(ViewSizeX, ViewSizeY)
  TempX, TempY = self.CppMapStatus:SizeMapToWorld(ViewSizeX, ViewSizeY, 0, 0)
  return TempX, TempY
end

function lt_Common_Map_MapStatus:SizeWorldToMap(WorldSizeX, WorldSizeY)
  TempX, TempY = self.CppMapStatus:SizeWorldToMap(WorldSizeX, WorldSizeY, 0, 0)
  return TempX, TempY
end

function lt_Common_Map_MapStatus:GetCurZoomLevel()
  local ScaleValue = self.CppMapStatus.ScaleValue
  for i = #self.MapSys.ZoomLevelScales, 1, -1 do
    if ScaleValue > self.MapSys.ZoomLevelScales[i] then
      return i
    end
  end
  return 1
end

return lt_Common_Map_MapStatus
