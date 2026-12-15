local lt_Common_MUI_MapTileMgr = {}
local DefaultColor = UE.FLinearColor(0, 0, 0, 0)
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local TempNewCoordMap = {}
local ResetTable = _SP.SPUtil.ResetTable
local KeyOffset = 100000
local Handle_QueryCoords = 1
local Handle_AddTiles = 2
local Handle_RemoveTiles = 3
local Handle_MoveWaitLoadTile = 4
local Handle_MoveView = 5
local Handle_SubRegionUnlock = 6
local LoadImageList = {}
local MaskDissolveParamID = 1
local MaskDissolveExtraParamID = 2
local MapTexParamID = 3
local DissolveTexParamID = 4
local ExtraDissolveTexParamID = 5

function lt_Common_MUI_MapTileMgr:OnConstruct(MapViewMgr, MapViewWidget)
  self.MapViewMgr = MapViewMgr
  self.MapView = MapViewWidget
  self.SPMapView = self.MapView.SPMapView
  self.MapStatus = self.MapViewMgr.MapStatus
  self.MapConfig = self.MapViewMgr.MapConfig
  self.MapCfgID = self.MapConfig.ID
  self.TileSizeX = self.MapConfig.TileSize.x
  self.TileSizeY = self.MapConfig.TileSize.y
  self.MapImagePath = self.MapConfig.MapImagePath
  self.MapMaskPath = self.MapConfig.MapMaskPath
  self.MapSys = self.MapViewMgr.MapSys
  self.MapUIModule = self.MapViewMgr.MapUIModule
  self.TileIDMap = self.MapSys:GetMapTileTable(self.MapCfgID)
  self.ExtraTileIDMap = self.MapSys:GetMapTileExtraTable(self.MapCfgID)
  self.TileSubRegionMap = self.MapSys:GetTileSubregionIDTable(self.MapCfgID)
  self.SubRegionExtraTileMap = self.MapSys:GetSubRegionExtraTileTable(self.MapCfgID)
  self.MiniMapScale = self.MapViewMgr.MapStatus:GetScaleValueByAlpha(self.MapViewMgr.MapConfig.MiniMapAlpha)
  self.TileID2Row = {}
  self.TileID2Col = {}
  self:InitTileIDRowColMap()
  self.TileIDStateMap = {}
  self.CurCoordMap = {}
  self.ImagePath2Handle = {}
  self.AddCoordsX = {}
  self.AddCoordsY = {}
  self.QueryCoordsX = {}
  self.QueryCoordsY = {}
  self.MoveParam = {}
  self.WaitRemoveTileList = {}
  self.WaitRegionUnlockList = {}
  self.ColorPool = {}
  self.ColorPoolMaxNum = 4
  for i = 1, self.ColorPoolMaxNum do
    self.ColorPool[i] = UE.FLinearColor(1, 1, 1, 1)
  end
  self.MinX, self.MinY, self.MaxX, self.MaxY = 0, 0, 0, 0
  self.CoordMinX, self.CoordMinY, self.CoordMaxX, self.CoordMaxY = 0, 0, 0, 0
  self.IconLoader = self.MapViewMgr.IconLoader
  self.HandleQueue = _SP.BaseType.LuaQueue:new()
  self.SPMapView:SetMaterialInstancePoolNum(6)
  self.SPMapView:SetMaterialParamID(MaskDissolveParamID, "MaskDissolve")
  self.SPMapView:SetMaterialParamID(MaskDissolveExtraParamID, "MaskDissolveExtra")
  self.SPMapView:SetMaterialParamID(MapTexParamID, "MapTex")
  self.SPMapView:SetMaterialParamID(DissolveTexParamID, "DissolveTex")
  self.SPMapView:SetMaterialParamID(ExtraDissolveTexParamID, "ExtraDissolveTex")
  self.MapExplorationModule = self.MapSys:GetOtherSubModule("MapExplorationManger")
  if self.MapExplorationModule then
    self.BindID_Unlock = self.MapExplorationModule:BindEnterNewSubRegionDelegate(self, self.OnUnlockSubRegion)
  end
  self.MaskTween = self.MapViewMgr.MapUISys.SubModuleConfig.TweenClass.New()
  self.MaskTween:BindUpdateCallback(self, self.OnMaskTweenUpdate)
  self.TickHandleNum = 1
  if self.MapViewMgr.MapType == _SP.DataManager.DataEnumTypeConfig.MapType.BigMap then
    self.TickHandleNum = 15
  end
end

function lt_Common_MUI_MapTileMgr:OnDestroy()
  if self.BindID_Unlock then
    self.MapExplorationModule:UnBindEnterNewSubRegionDelegate(self.BindID_Unlock)
    self.BindID_Unlock = nil
  end
  self.MaskTween:StopAndResetTween()
end

function lt_Common_MUI_MapTileMgr:OnTick(DeltaTime)
  if self.MaskTween then
    self.MaskTween:TickTween(DeltaTime)
  end
  if not self.HandleQueue:Peek() then
    self:CheckHandleRemoveTiles()
    return
  end
  for i = 1, self.TickHandleNum do
    if not self:HandleOneQueueItem() then
      break
    end
  end
end

function lt_Common_MUI_MapTileMgr:HandleOneQueueItem()
  local CurHandleType = self.HandleQueue:Dequeue()
  if not CurHandleType then
    return false
  end
  if CurHandleType == Handle_QueryCoords then
    self:QueryCoords()
  elseif CurHandleType == Handle_AddTiles then
    self:CheckAddTiles()
  elseif CurHandleType == Handle_MoveWaitLoadTile then
    if self:IsLoadTilesFinish() then
      self.HandleQueue:Enqueue(Handle_MoveView)
      return false
    else
      self.HandleQueue:Enqueue(Handle_MoveWaitLoadTile)
      return false
    end
  elseif CurHandleType == Handle_MoveView then
    self:HandleMoveView()
  elseif CurHandleType == Handle_RemoveTiles then
    self:CheckHandleRemoveTiles()
  elseif CurHandleType == Handle_SubRegionUnlock then
    self:HandleSubRegionUnlock()
  else
    _SP.Logger.LogWarn("lt_Common_MUI_MapTileMgr:HandleOneQueueItem, unknown handle type: %q", CurHandleType)
  end
  return true
end

function lt_Common_MUI_MapTileMgr:OnRefreshUpdate(PosX, PosY, SizeX, SizeY)
  if not self.MapImagePath or not self.TileIDMap then
    return
  end
  local WorldX, WorldY = self.MapStatus:PosMapToWorld(PosX, PosY)
  self:UpdateTilesByWorldPos(WorldX, WorldY, SizeX, SizeY)
end

function lt_Common_MUI_MapTileMgr:UpdateTilesByWorldPos(WorldPosX, WorldPosY, SizeX, SizeY)
  local OffsetX, OffsetY = self.MapStatus.CppMapStatus:WorldPosToMapOffset(WorldPosX, WorldPosY, 0, 0)
  local ImagePosX, ImagePosY = OffsetX * self.MapView.MapImageOriginSize.X, OffsetY * self.MapView.MapImageOriginSize.Y
  local ScaleValue = self.MapStatus.CppMapStatus.ScaleValue
  if self.MapViewMgr.MapType == MiniMapEnum then
    ScaleValue = self.MiniMapScale
  end
  local ScaledSizeX, ScaledSizeY = SizeX / ScaleValue * 1.2, SizeY / ScaleValue * 1.2
  local NewMinX, NewMinY, NewMaxX, NewMaxY = self.MapSys:GetBounds(ImagePosX, ImagePosY, ScaledSizeX, ScaledSizeY)
  local CoordMinX, CoordMinY, CoordMaxX, CoordMaxY = self:GetCoordX(NewMinX), self:GetCoordY(NewMinY), self:GetCoordX(NewMaxX), self:GetCoordY(NewMaxY)
  if CoordMinX == self.CoordMinX and CoordMinY == self.CoordMinY and CoordMaxX == self.CoordMaxX and CoordMaxY == self.CoordMaxY then
    return
  end
  self.CoordMinX, self.CoordMinY = CoordMinX, CoordMinY
  self.CoordMaxX, self.CoordMaxY = CoordMaxX, CoordMaxY
  self:TryUpdateTiles()
end

function lt_Common_MUI_MapTileMgr:MoveToCenterPos(TagWorldPosX, TagWorldPosY, ViewSize, ViewCenterPos, bUseInterp, bNoClamp)
  if not self.MapImagePath or not self.TileIDMap then
    return
  end
  if self.MoveParam.bStarted then
    return
  end
  self:UpdateTilesByWorldPos(TagWorldPosX, TagWorldPosY, ViewSize.X, ViewSize.Y)
  self.MoveParam.bStarted = true
  self.MoveParam.TagWorldPosX = TagWorldPosX
  self.MoveParam.TagWorldPosY = TagWorldPosY
  self.MoveParam.ViewSize = ViewSize
  self.MoveParam.ViewCenterPos = ViewCenterPos
  self.MoveParam.bUseInterp = bUseInterp
  self.MoveParam.bNoClamp = bNoClamp
  self.HandleQueue:Enqueue(Handle_MoveWaitLoadTile)
end

function lt_Common_MUI_MapTileMgr:HandleMoveView()
  if not self.MoveParam.bStarted then
    return
  end
  local TagWorldPosX = self.MoveParam.TagWorldPosX
  local TagWorldPosY = self.MoveParam.TagWorldPosY
  self.MapView:SetOffsetByCenterPos(UE.FVector2D(TagWorldPosX, TagWorldPosY), self.MoveParam.ViewSize, self.MoveParam.ViewCenterPos, self.MoveParam.bUseInterp, self.MoveParam.bNoClamp)
  self.MoveParam.bStarted = false
end

function lt_Common_MUI_MapTileMgr:GetCoordX(Value)
  return math.floor(Value / self.TileSizeX)
end

function lt_Common_MUI_MapTileMgr:GetCoordY(Value)
  return math.floor(Value / self.TileSizeY)
end

function lt_Common_MUI_MapTileMgr:GetAllCoordByBounds(OutCoordsX, OutCoordsY)
  for X = self.CoordMinX, self.CoordMaxX do
    for Y = self.CoordMinY, self.CoordMaxY do
      OutCoordsX[#OutCoordsX + 1] = X
      OutCoordsY[#OutCoordsY + 1] = Y
    end
  end
end

function lt_Common_MUI_MapTileMgr:QueryCoords()
  ResetTable(self.QueryCoordsX)
  ResetTable(self.QueryCoordsY)
  self:GetAllCoordByBounds(self.QueryCoordsX, self.QueryCoordsY)
  ResetTable(self.AddCoordsX)
  ResetTable(self.AddCoordsY)
  self:CalcDiffCoords(self.CurCoordMap, self.QueryCoordsX, self.QueryCoordsY, self.AddCoordsX, self.AddCoordsY, self.WaitRemoveTileList)
end

function lt_Common_MUI_MapTileMgr:CheckAddTiles()
  for i = 1, #self.AddCoordsX do
    local X, Y = self.AddCoordsX[i], self.AddCoordsY[i]
    local TileID = self:GetTileID(Y, X)
    if TileID and 0 ~= TileID then
      ResetTable(LoadImageList)
      LoadImageList[1] = string.format(self.MapImagePath, TileID, TileID)
      LoadImageList[2] = string.format(self.MapMaskPath, TileID, TileID)
      local ExtraTileID = self:GetExtraTileID(Y, X)
      if ExtraTileID then
        LoadImageList[3] = string.format(self.MapMaskPath, ExtraTileID, ExtraTileID)
      end
      local Handle = self.IconLoader:LoadIconList(LoadImageList, self, self.OnImageLoaded, X, Y, TileID)
      self.ImagePath2Handle[LoadImageList[1]] = Handle
    elseif 0 == TileID then
      self:SetBlankTile(X, Y)
    end
  end
end

function lt_Common_MUI_MapTileMgr:CheckHandleRemoveTiles()
  if 0 == #self.WaitRemoveTileList then
    return
  end
  for _, TileKey in ipairs(self.WaitRemoveTileList) do
    if not self.CurCoordMap[TileKey] then
      local X, Y = self:GetCoordByKey(TileKey)
      local TileID = self:GetTileID(Y, X)
      if TileID and 0 ~= TileID then
        local ImagePath = string.format(self.MapImagePath, TileID, TileID)
        local ImageHandle = self.ImagePath2Handle[ImagePath]
        if ImageHandle then
          self.IconLoader:ReleaseHandle(ImageHandle)
          self.ImagePath2Handle[ImagePath] = nil
        end
        self.SPMapView:RemoveTile(X, Y)
      elseif 0 == TileID then
        self.SPMapView:RemoveTile(X, Y)
      end
    end
  end
  ResetTable(self.WaitRemoveTileList)
end

function lt_Common_MUI_MapTileMgr:IsLoadTilesFinish()
  return self.IconLoader:IsAllIconsLoadFinished()
end

function lt_Common_MUI_MapTileMgr:TryUpdateTiles()
  self.HandleQueue:Enqueue(Handle_QueryCoords)
  self.HandleQueue:Enqueue(Handle_AddTiles)
  if self.MapViewMgr.MapType == _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap then
    self.HandleQueue:Enqueue(Handle_RemoveTiles)
  end
end

function lt_Common_MUI_MapTileMgr:GetCoordKey(X, Y)
  if X >= 100 or Y >= 100 then
    _SP.Logger.LogWarn("lt_Common_MUI_MapTileMgr:GetCoordKey, X or Y exceed limit, X: %q, Y: %q, MapCfgID: %q", X, Y, self.MapCfgID)
  end
  return X * KeyOffset + Y
end

function lt_Common_MUI_MapTileMgr:GetCoordByKey(Key)
  local X = math.floor(Key / KeyOffset)
  local Y = math.floor(Key % KeyOffset)
  return X, Y
end

function lt_Common_MUI_MapTileMgr:CalcDiffCoords(CurCoordMap, NewCoordsX, NewCoordsY, OutAddCoordsX, OutAddCoordsY, WaitRemoveList)
  ResetTable(TempNewCoordMap)
  for i = 1, #NewCoordsX do
    local X, Y = NewCoordsX[i], NewCoordsY[i]
    local Key = self:GetCoordKey(X, Y)
    TempNewCoordMap[Key] = true
    if not CurCoordMap[Key] then
      OutAddCoordsX[#OutAddCoordsX + 1] = X
      OutAddCoordsY[#OutAddCoordsY + 1] = Y
    end
  end
  for Key, _ in pairs(CurCoordMap) do
    if not TempNewCoordMap[Key] then
      WaitRemoveList[#WaitRemoveList + 1] = Key
      CurCoordMap[Key] = nil
    end
  end
  for Key, _ in pairs(TempNewCoordMap) do
    CurCoordMap[Key] = true
  end
end

function lt_Common_MUI_MapTileMgr:GetTileID(Row, Col)
  if not Row or not Col then
    return nil
  end
  return self.TileIDMap[Row] and self.TileIDMap[Row][Col] or nil
end

function lt_Common_MUI_MapTileMgr:GetExtraTileID(Row, Col)
  if not Row or not Col then
    return nil
  end
  return self.ExtraTileIDMap[Row] and self.ExtraTileIDMap[Row][Col] or nil
end

function lt_Common_MUI_MapTileMgr:GetCoordXYByTileID(TileID)
  return self.TileID2Col[TileID], self.TileID2Row[TileID]
end

function lt_Common_MUI_MapTileMgr:OnImageLoaded(IconObjectList, X, Y, TileID)
  if not IconObjectList then
    return
  end
  local BackgroundImage = IconObjectList[1]
  local MaskImage = IconObjectList[2]
  local ExtraMaskImage = IconObjectList[3]
  local MatDyn = self.SPMapView:AddTile(X, Y)
  if not MatDyn then
    _SP.Logger.LogWarn("lt_Common_MUI_MapTileMgr:OnImageLoaded, MatDyn is nil, MapCfgID: %q, TileID: %q", self.MapCfgID, TileID)
    return
  end
  if BackgroundImage then
    self.SPMapView:SetTileMaterialTextureParam(MapTexParamID, X, Y, BackgroundImage)
  else
    _SP.Logger.LogError("lt_Common_MUI_MapTileMgr:OnImageLoaded, BackgroundImage is nil, MapCfgID: %q, TileID: %q", self.MapCfgID, TileID)
  end
  if MaskImage then
    self.SPMapView:SetTileMaterialTextureParam(DissolveTexParamID, X, Y, MaskImage)
  else
    _SP.Logger.LogError("lt_Common_MUI_MapTileMgr:OnImageLoaded, MaskImage is nil, MapCfgID: %q, TileID: %q", self.MapCfgID, TileID)
  end
  if ExtraMaskImage then
    self.SPMapView:SetTileMaterialTextureParam(ExtraDissolveTexParamID, X, Y, ExtraMaskImage)
  else
    self.SPMapView:SetTileMaterialTextureParam(ExtraDissolveTexParamID, X, Y, self.MapView.TransTex)
  end
  local SubRegionIDMap = self.TileSubRegionMap[TileID]
  if SubRegionIDMap then
    for SubRegionID, _ in pairs(SubRegionIDMap) do
      local bUnlock = true
      if not SubRegionID then
        bUnlock = false
      elseif self.MapExplorationModule then
        bUnlock = self.MapExplorationModule:IsSubRegionUnLock(SubRegionID)
      else
        bUnlock = false
      end
      local ColorChannel = 1
      local RegionCfg = self.MapSys.SubRegionID2InfoConfig[SubRegionID]
      if not RegionCfg then
        bUnlock = false
      else
        ColorChannel = RegionCfg.UnlockChannel
      end
      self:SetTileStateBySubRegion(SubRegionID, TileID, X, Y, ColorChannel, bUnlock and 1 or 0)
    end
  end
  self:UpdateTileMatDyn(TileID)
end

function lt_Common_MUI_MapTileMgr:SetTileStateBySubRegion(SubRegionID, TileID, CoordX, CoordY, ColorChannel, CurValue)
  local ExtraTileMap = self.SubRegionExtraTileMap[SubRegionID]
  if ExtraTileMap and ExtraTileMap[TileID] then
    local ExtraTileID = self:GetExtraTileID(CoordY, CoordX)
    if ExtraTileID then
      self:SetTileState(ExtraTileID, ColorChannel, CurValue)
    else
      _SP.Logger.LogWarn("lt_Common_MUI_MapTileMgr:SetTileStateBySubRegion, ExtraTileID not in Config, MapCfgID: %q, TileID: %q, SubRegionID: %q", self.MapCfgID, TileID, SubRegionID)
    end
  else
    self:SetTileState(TileID, ColorChannel, CurValue)
  end
end

function lt_Common_MUI_MapTileMgr:SetBlankTile(X, Y)
  local MatDyn = self.SPMapView:AddTile(X, Y)
  if not MatDyn then
    return
  end
  self.SPMapView:SetTileMaterialTextureParam(MapTexParamID, X, Y, self.SPMapView.TransTex)
  self.SPMapView:SetTileMaterialTextureParam(DissolveTexParamID, X, Y, self.SPMapView.TransTex)
  self.SPMapView:SetTileMaterialTextureParam(ExtraDissolveTexParamID, X, Y, self.SPMapView.TransTex)
  self.SPMapView:SetTileMaterialVectorParam(MaskDissolveParamID, X, Y, DefaultColor.R, DefaultColor.G, DefaultColor.B, DefaultColor.A)
  self.SPMapView:SetTileMaterialVectorParam(MaskDissolveExtraParamID, X, Y, DefaultColor.R, DefaultColor.G, DefaultColor.B, DefaultColor.A)
end

function lt_Common_MUI_MapTileMgr:GetTileState(TileID)
  local Color = self.TileIDStateMap[TileID]
  Color = Color or DefaultColor
  return Color
end

function lt_Common_MUI_MapTileMgr:UpdateTileMatDyn(TileID)
  local X, Y = self:GetCoordXYByTileID(TileID)
  if not X or not Y then
    return
  end
  local Color = self:GetTileState(TileID)
  self.SPMapView:SetTileMaterialVectorParam(MaskDissolveParamID, X, Y, Color.R, Color.G, Color.B, Color.A)
  local ExtraTileID = self:GetExtraTileID(Y, X)
  if ExtraTileID then
    Color = self:GetTileState(ExtraTileID)
    self.SPMapView:SetTileMaterialVectorParam(MaskDissolveExtraParamID, X, Y, Color.R, Color.G, Color.B, Color.A)
  end
end

function lt_Common_MUI_MapTileMgr:SetTileState(TileID, ColorChannel, Value)
  local Color = self.TileIDStateMap[TileID]
  if not Color then
    Color = UE.FLinearColor(1, 1, 1, 1)
    self.TileIDStateMap[TileID] = Color
  end
  if 1 == ColorChannel then
    Color.R = Value
  elseif 2 == ColorChannel then
    Color.G = Value
  elseif 3 == ColorChannel then
    Color.B = Value
  elseif 4 == ColorChannel then
    Color.A = Value
  end
end

function lt_Common_MUI_MapTileMgr:OnMaskTweenUpdate(Alpha)
  if not self.HandleNewSubRegionID then
    return
  end
  local CurValue = self.MaskTween:GetActionCurValue(self.HandleNewSubRegionID)
  if not CurValue then
    return
  end
  local InfoConfig = self.MapSys.SubRegionID2InfoConfig[self.HandleNewSubRegionID]
  for _, TileID in ipairs(InfoConfig.TileIDList) do
    local X, Y = self:GetCoordXYByTileID(TileID)
    if X and Y then
      self:SetTileStateBySubRegion(self.HandleNewSubRegionID, TileID, X, Y, InfoConfig.UnlockChannel, CurValue)
      self:UpdateTileMatDyn(TileID)
    end
  end
  if 1 == Alpha then
    self.HandleNewSubRegionID = nil
  end
end

function lt_Common_MUI_MapTileMgr:OnUnlockSubRegion(NewSubRegionID)
  if not self.MapSys.SubRegionID2InfoConfig[NewSubRegionID] then
    return
  end
  self.WaitRegionUnlockList[#self.WaitRegionUnlockList + 1] = NewSubRegionID
  self.HandleQueue:Enqueue(Handle_SubRegionUnlock)
end

function lt_Common_MUI_MapTileMgr:HandleSubRegionUnlock()
  local NewSubRegionID = self.WaitRegionUnlockList[1]
  if not NewSubRegionID then
    return
  end
  if self.MaskTween:IsInTween() then
    self.HandleQueue:Enqueue(Handle_SubRegionUnlock)
    return
  end
  self.HandleNewSubRegionID = NewSubRegionID
  self.MaskTween:AddAction(NewSubRegionID, 0, 1)
  self.MaskTween:StartTween(1.5)
  table.remove(self.WaitRegionUnlockList, 1)
  NewSubRegionID = self.WaitRegionUnlockList[1]
  if NewSubRegionID then
    self.HandleQueue:Enqueue(Handle_SubRegionUnlock)
  end
end

function lt_Common_MUI_MapTileMgr:InitTileIDRowColMap()
  if not self.TileIDMap then
    return
  end
  for Row, ColMap in pairs(self.TileIDMap) do
    for Col, TileID in pairs(ColMap) do
      self.TileID2Row[TileID] = Row
      self.TileID2Col[TileID] = Col
    end
  end
end

return lt_Common_MUI_MapTileMgr
