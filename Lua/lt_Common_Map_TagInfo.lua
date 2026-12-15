local lt_Common_Map_TagInfo = {}
local MathMax = math.max

function lt_Common_Map_TagInfo:OnConstruct(MapID, TagType, TagID, TagSign)
  self.TagID = TagID
  self.TagType = TagType
  self.MapID = MapID
  self.TagSign = TagSign
  self.bUnlock = true
end

function lt_Common_Map_TagInfo:UpdateParam(MapSys, Param)
  for k, v in pairs(Param) do
    self[k] = v
  end
  if not self:IsLocationValid() then
    _SP.Logger.LogError("lt_Common_Map_TagInfo:UpdateParam Location is invalid! MapID: %q, TagType: %q TagID: %q, X: %q, Y: %q, Z: %q", self.MapID, self.TagType, self.TagID, self.LocationX, self.LocationY, self.LocationZ)
  end
  self.SizeX = MathMax(self.SizeX or 1, 1)
  self.SizeY = MathMax(self.SizeY or 1, 1)
  self.MinX, self.MinY, self.MaxX, self.MaxY = MapSys:GetBounds(self.LocationX, self.LocationY, self.SizeX, self.SizeY)
  if self.bNeedShowRange then
    if 0 == self.RangeShowDistance or self.RangeShowDistance == nil then
      self.RangeShowDistance = self.SizeX * 0.5
    end
    self.CloseTrackDistance = self.CloseTrackDistance or self.RangeShowDistance
    if self.CloseTrackDistance <= 0 then
      self.CloseTrackDistance = self.SizeX * 0.5
    end
  end
  if nil == self.SystemIndex then
    self.SystemIndex = MapSys.SubModuleConfig.FixedSystemIndex
  end
  if self.FloorID then
    self:UpdateIndoorID()
  end
end

function lt_Common_Map_TagInfo:UpdateIndoorID()
  if not self.FloorID then
    return
  end
  local IndoorModule = _SP.ModuleManager.CurrentModule:GetSubModule("IndoorModule")
  if not IndoorModule then
    return
  end
  self.IndoorID = IndoorModule:GetIndoorIDByFloorID(self.FloorID)
end

function lt_Common_Map_TagInfo:IsInCurZoomLevel(MapSys, CurZoomLevel)
  local TagCfg = MapSys.TagType2Config[self.TagType]
  local ZoomCfg = MapSys.ZoomType2Config[TagCfg.ZoomType]
  return ZoomCfg.ZoomLevelMap[CurZoomLevel] == true
end

function lt_Common_Map_TagInfo:IsLocationValid()
  return self.LocationX ~= nil and nil ~= self.LocationY and nil ~= self.LocationZ
end

return lt_Common_Map_TagInfo
