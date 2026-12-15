local lt_MUI_Icon_Indoor = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local SPUILib = UE.USPUIFunctionLibrary
local ImagePathList = {}
local CoordXList = {}
local CoordYList = {}

function lt_MUI_Icon_Indoor:InitWidget()
  self:ResetWidget()
  self.OriginSizeX = nil
  self.OriginSizeY = nil
  self.CurNewScaleX = nil
  self.CurNewScaleY = nil
  self.CurFloorID = nil
  self.CurPixelRate = nil
  self.FloorHandleMap = {}
  self.LoadingFloorID = nil
  SPUILib.SetWidgetVisibility(self.Widget, UE.ESlateVisibility.Collapsed)
  self.MapUIModule = self.MapViewMgr.MapUIModule
  self.IndoorModule = self.MapSys:GetOtherSubModule("IndoorModule")
  self.IndoorID = self.TagInfoWrap.TagInfo.TagID
  self.MapViewMgr.IndoorUIMgr:AddIndoorTag(self.IndoorID, self)
end

function lt_MUI_Icon_Indoor:OnDestroy()
  for FloorID, Handle in pairs(self.FloorHandleMap) do
    self.MapViewMgr.IconLoader:ReleaseHandle(Handle)
    self.FloorHandleMap[FloorID] = nil
  end
  self.Widget.ImageTileView:ClearTiles()
  self.MapViewMgr.IndoorUIMgr:RemoveIndoorTag(self.TagInfoWrap.TagInfo.TagID)
  self.MapViewMgr:SetTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
end

function lt_MUI_Icon_Indoor:RefreshWidget()
  self:AdjustIndoorImageScale()
  SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
end

function lt_MUI_Icon_Indoor:ResetWidget()
  self.Widget.ImageTileView:ClearTiles()
  self.Widget.ImageTileView:SetRenderOpacity(1)
end

function lt_MUI_Icon_Indoor:ShowFloor(FloorID)
  if not self.IndoorModule then
    return
  end
  self:UnSetCurFloor()
  self.CurFloorID = FloorID
  self:LoadFloorImages(FloorID)
end

function lt_MUI_Icon_Indoor:LoadFloorImages(FloorID)
  if self.LoadingFloorID == FloorID then
    return
  end
  if self.LoadingFloorID then
    local OldHandle = self.FloorHandleMap[self.LoadingFloorID]
    if OldHandle then
      self.MapViewMgr.IconLoader:ReleaseHandle(OldHandle)
      self.FloorHandleMap[self.LoadingFloorID] = nil
    end
    self.LoadingFloorID = nil
  end
  _SP.SPUtil.ResetTable(ImagePathList)
  _SP.SPUtil.ResetTable(CoordXList)
  _SP.SPUtil.ResetTable(CoordYList)
  local FloorTileMap = self.IndoorModule:GetFloorTileMap(FloorID)
  if FloorTileMap then
    local FloorCfg = self.IndoorModule:GetFloorCfg(FloorID)
    local TileImagePath = self.IndoorModule:GetFloorTileImagePath(FloorID)
    for Row = 0, FloorCfg.TileRowNum - 1 do
      for Col = 0, FloorCfg.TileColNum - 1 do
        local TileID = self.IndoorModule:GetFloorTileID(FloorID, Row, Col)
        if TileID and 0 ~= TileID then
          ImagePathList[#ImagePathList + 1] = string.format(TileImagePath, TileID, TileID)
          CoordXList[#CoordXList + 1] = Col
          CoordYList[#CoordYList + 1] = Row
        end
      end
    end
  else
    local ImagePath = self.IndoorModule:GetFloorImagePath(FloorID, self.MapType)
    if not ImagePath or "" == ImagePath then
      _SP.Logger.LogError("lt_MUI_Icon_Indoor:LoadFloorImages no ImagePath, FloorID: %q", FloorID)
      return
    end
    ImagePathList[1], CoordXList[1], CoordYList[1] = ImagePath, 0, 0
  end
  if 0 == #ImagePathList then
    _SP.Logger.LogError("lt_MUI_Icon_Indoor:LoadFloorImages empty tiles, FloorID: %q", FloorID)
    return
  end
  self.LoadingFloorID = FloorID
  local Handle = self.MapViewMgr.IconLoader:LoadIconList(ImagePathList, self, self.OnLoadIndoorImage, FloorID)
  if Handle then
    self.FloorHandleMap[FloorID] = Handle
  else
    self.LoadingFloorID = nil
  end
end

function lt_MUI_Icon_Indoor:UnSetCurFloor()
  self.CurFloorID = nil
  self.CurNewScaleX, self.CurNewScaleY = nil, nil
end

function lt_MUI_Icon_Indoor:AdjustIndoorImageScale()
  if not self.OriginSizeX or not self.CurPixelRate then
    return
  end
  local MapScale = self.MapViewMgr.MapView:GetScaleValue()
  local MapPixelRate = self.MapViewMgr.MapView:GetPixelSizeRate()
  local PixelRateDelta = MapPixelRate / self.CurPixelRate
  local NewSizeX = self.OriginSizeX * MapScale / PixelRateDelta
  local NewSizeY = self.OriginSizeY * MapScale / PixelRateDelta
  local NewScaleX = NewSizeX / self.OriginSizeX
  local NewScaleY = NewSizeY / self.OriginSizeY
  if self.CurNewScaleX == NewScaleX and self.CurNewScaleY == NewScaleY then
    return
  end
  self.CurNewScaleX, self.CurNewScaleY = NewScaleX, NewScaleY
  SPUILib.SetRenderScale(self.Widget.Panel_Icon, NewScaleX, NewScaleY)
  SPUILib.SetCanvasSlotAutoSize(self.Widget, false)
  SPUILib.SetCanvasSlotSize(self.Widget, NewSizeX, NewSizeY)
end

function lt_MUI_Icon_Indoor:OnLoadIndoorImage(IconObjectList, FloorID)
  if self.LoadingFloorID ~= FloorID then
    return
  end
  self.LoadingFloorID = nil
  if self.CurFloorID ~= FloorID then
    return
  end
  local ImageSize = self.IndoorModule:GetFloorImageSize(FloorID, self.MapType)
  local FloorTileMap = self.IndoorModule:GetFloorTileMap(FloorID)
  local TileSize = FloorTileMap and self.IndoorModule:GetFloorTileSize(FloorID) or ImageSize
  local ImageTileView = self.Widget.ImageTileView
  ImageTileView:ClearTiles()
  ImageTileView:SetTileSize(TileSize.x, TileSize.y)
  ImageTileView:SetTotalSize(ImageSize.x, ImageSize.y)
  for Index = 1, #CoordXList do
    local IconObject = IconObjectList and IconObjectList[Index]
    if IconObject then
      ImageTileView:AddTile(CoordXList[Index], CoordYList[Index], IconObject)
    else
      local Col = CoordXList[Index]
      local Row = CoordYList[Index]
      local TileID = self.IndoorModule:GetFloorTileID(FloorID, Row, Col)
      _SP.Logger.LogError("lt_MUI_Icon_Indoor:OnLoadIndoorImage missing tile, FloorID: %q, TileID: %q, Col: %q, Row: %q, Path: %q", FloorID, TileID, Col, Row, ImagePathList[Index])
    end
  end
  self.OriginSizeX, self.OriginSizeY = ImageSize.x, ImageSize.y
  self.CurPixelRate = self.IndoorModule:GetFloorPixelSizeRate(FloorID, self.MapType)
  self.CurNewScaleX, self.CurNewScaleY = nil, nil
  SPUILib.SetWidgetVisibility(self.Widget, UE.ESlateVisibility.SelfHitTestInvisible)
  self:AdjustIndoorImageScale()
  for OldFloorID, Handle in pairs(self.FloorHandleMap) do
    if OldFloorID ~= FloorID then
      self.MapViewMgr.IconLoader:ReleaseHandle(Handle)
      self.FloorHandleMap[OldFloorID] = nil
    end
  end
  self.MapViewMgr.MapUIModule.Delegate_FloorLoadFinish:Broadcast(FloorID, self.MapType)
end

function lt_MUI_Icon_Indoor:PlayFloorIn()
  if self.bHasFadeIn then
    return
  end
  self.Widget:PlayAnimation(self.Widget.Floor_In)
  self.bHasFadeIn = true
end

function lt_MUI_Icon_Indoor:PlayFloorOut()
  self.Widget:PlayAnimation(self.Widget.Floor_Out)
end

function lt_MUI_Icon_Indoor:LeaveIndoor()
  self:UnSetCurFloor()
  self:PlayFloorOut()
  self.bHasFadeIn = nil
end

return lt_MUI_Icon_Indoor
