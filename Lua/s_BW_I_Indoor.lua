local s_BW_I_Indoor = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap

function s_BW_I_Indoor:OnConstruct()
  self.CheckAccTime = 0
  self.CurrentFloorID = nil
  self.FloorCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FloorTable)
  self.IndoorCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IndoorTable)
  self.FloorTileTable = {}
  self.FloorImageSizeMap = {}
  self.InstanceID2FloorID = {}
  self.InstanceStateMap = {}
  self:InitInstance2FloorMap()
  self:InitFloorTileConfig()
  self:InitFloorImageSizeMap()
end

function s_BW_I_Indoor:OnInitialize()
  self.AreaControlModule = self:GetOtherSubModule("AreaControl")
  if not self.AreaControlModule then
    _SP.Logger.LogError("s_BW_I_Indoor:OnInitialize AreaControlModule is nil")
  else
    self.AreaCheckerSystem = self.AreaControlModule:GetSubModuleSystem("AreaControl")
    if self.AreaCheckerSystem then
      self.AreaCheckBindID = self.AreaCheckerSystem.AreaCheckConfigLoadedDelegate:Register(self, self.RegisterAllIndoorDataToMap)
    end
    self.BindInstanceChange = self.AreaControlModule:RegisterInstanceActiveChange(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IndoorRegion, self, self.OnIndoorInstanceChange)
  end
  self.MapModule = self:GetOtherSubModule("MapSubModule")
  if not self.MapModule then
    _SP.Logger.LogError("s_BW_I_Indoor:OnInitialize MapModule is nil")
  else
    self.MapSystem = self.MapModule:GetSubModuleSystem("Map")
    self.BindOpenBigMap = self.MapModule:RegisterOpenBigMapCallback(self, self.OnOpenBigMap)
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.SystemIndex = UE.ESPLESystemType.SystemFunctionControllerEditMode
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.IndoorRegion)
  if self.SystemHandle ~= nil then
    self.SystemHandle:RegisterOnSystemFunctionEnable(self, self.OnFunctionEnable)
    self.SystemHandle:RegisterOnSystemFunctionDisable(self, self.OnFunctionDisable)
  end
end

function s_BW_I_Indoor:OnUnInitialize()
  if self.SystemHandle then
    self.SystemHandle:UnRegisterOnSystemFunctionEnable()
    self.SystemHandle:UnRegisterOnSystemFunctionDisable()
    self.SystemHandle = nil
  end
  if self.AreaCheckBindID then
    self.AreaCheckerSystem.AreaCheckConfigLoadedDelegate:UnRegister(self.AreaCheckBindID)
    self.AreaCheckBindID = nil
  end
  if self.BindInstanceChange then
    self.AreaControlModule:UnRegisterInstanceActiveChange(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IndoorRegion, self.BindInstanceChange)
    self.BindInstanceChange = nil
  end
  if self.BindOpenBigMap then
    self.MapModule:UnRegisterOpenBigMapCallback(self.BindOpenBigMap)
    self.BindOpenBigMap = nil
  end
end

function s_BW_I_Indoor:OnFunctionEnable(Params)
  if not Params.EnableParams[Source_AreaChecker] then
    return
  end
  local InstanceID = Params.EnableParams[Source_AreaChecker].InstanceID
  self.NeedHandleInstanceID = InstanceID
end

function s_BW_I_Indoor:OnFunctionDisable(Params)
  self.NeedHandleInstanceID = 0
end

function s_BW_I_Indoor:OnCoreTick(DeltaTime)
  self:CheckIndoorFloor(DeltaTime)
end

function s_BW_I_Indoor:OnOpenBigMap()
  self:RegisterAllIndoorDataToMap()
end

function s_BW_I_Indoor:CheckIndoorFloor(DeltaTime)
  if self.NeedHandleInstanceID == nil then
    return
  end
  if not self.AreaControlModule then
    return
  end
  self.CheckAccTime = self.CheckAccTime + DeltaTime
  if self.CheckAccTime < self.SubModuleConfig.CheckIndoorInterval then
    return
  end
  self.CheckAccTime = 0
  local InstanceID = self.NeedHandleInstanceID
  self.NeedHandleInstanceID = nil
  local bLeaveIndoorNoEnter = 0 == InstanceID and nil ~= self.CurrentFloorID
  local bMaybeEnterNewIndoor = 0 ~= InstanceID
  local EnterFloorID, LeaveFloorID
  if bLeaveIndoorNoEnter then
    LeaveFloorID = self.CurrentFloorID
    EnterFloorID = nil
  end
  if bMaybeEnterNewIndoor then
    local FloorID = self.InstanceID2FloorID[InstanceID]
    if FloorID and self.CurrentFloorID ~= FloorID then
      EnterFloorID = FloorID
      LeaveFloorID = self.CurrentFloorID
    end
  end
  if nil == EnterFloorID and nil == LeaveFloorID then
    return
  end
  if self.CurrentFloorID == EnterFloorID then
    return
  end
  self.CurrentFloorID = EnterFloorID
  self.ParentSubModule.Delegate_IndoorChange:Broadcast(EnterFloorID, LeaveFloorID)
end

function s_BW_I_Indoor:RegisterAllIndoorDataToMap()
  if not self.MapSystem or not self.AreaControlModule then
    return
  end
  if not self.AreaCheckerSystem then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterAllIndoorDataToMap AreaCheckerSystem is nil")
    return
  end
  for _, Row in pairs(self.IndoorCfgTable) do
    if Row.DefaultIndex then
      local FloorID = Row.FloorIDList[Row.DefaultIndex]
      if FloorID then
        local FloorData = self.FloorCfgTable[FloorID]
        if FloorData then
          self:RegisterIndoorTag(Row.ID, Row, FloorData)
        else
          _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterAllIndoorDataToMap Floor Config not found, FloorID: %q", FloorID)
        end
      else
        _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterAllIndoorDataToMap DefaultIndex FloorID not found for IndoorID: %q", Row.ID)
      end
    else
      _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterAllIndoorDataToMap has no DefaultIndex, IndoorID: %q", Row.ID)
    end
  end
end

function s_BW_I_Indoor:OnIndoorInstanceChange(InstanceID, bActive)
  self.InstanceStateMap[InstanceID] = bActive
  if bActive then
    self:RegisterIndoorToMap(InstanceID)
  else
    self:UnRegisterIndoorFromMap(InstanceID)
  end
end

function s_BW_I_Indoor:RegisterIndoorToMap(InstanceID)
  if not (self.MapSystem and self.AreaControlModule) or not self.WorldRegionModule then
    return
  end
  local FloorID = self.InstanceID2FloorID[InstanceID]
  if not FloorID then
    _SP.Logger.LogFormat("s_BW_I_Indoor:RegisterIndoorToMap FloorID not found for InstanceID: %q", InstanceID)
    return
  end
  local FloorData = self.FloorCfgTable[FloorID]
  if not FloorData then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap Floor Config not found, FloorID: %q", FloorID)
    return
  end
  local IndoorID = self.ParentSubModule:GetIndoorIDByFloorID(FloorID)
  if not IndoorID then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap IndoorID not found for FloorID: %q", FloorID)
    return
  end
  local IndoorData = self.IndoorCfgTable[IndoorID]
  if not IndoorData then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap Indoor Config not found, IndoorID: %q", IndoorID)
    return
  end
  self:RegisterIndoorTag(IndoorID, IndoorData, FloorData)
end

function s_BW_I_Indoor:UnRegisterIndoorFromMap(InstanceID)
  if not (self.MapSystem and self.AreaControlModule) or not self.WorldRegionModule then
    return
  end
  local FloorID = self.InstanceID2FloorID[InstanceID]
  if not FloorID then
    _SP.Logger.LogFormat("s_BW_I_Indoor:UnRegisterIndoorFromMap FloorID not found for InstanceID: %q", InstanceID)
    return
  end
  local FloorData = self.FloorCfgTable[FloorID]
  if not FloorData then
    _SP.Logger.LogWarn("s_BW_I_Indoor:UnRegisterIndoorFromMap Floor Config not found, FloorID: %q", FloorID)
    return
  end
  local InstanceIDList = FloorData.InstanceIDList
  if not InstanceIDList then
    _SP.Logger.LogWarn("s_BW_I_Indoor:UnRegisterIndoorFromMap Floor InstanceIDList is nil, FloorID: %q", FloorID)
    return
  end
  for _, CheckInstanceID in ipairs(InstanceIDList) do
    if self.InstanceStateMap[CheckInstanceID] then
      return
    end
  end
  local IndoorID = self.ParentSubModule:GetIndoorIDByFloorID(FloorID)
  if not IndoorID then
    _SP.Logger.LogWarn("s_BW_I_Indoor:UnRegisterIndoorFromMap IndoorID not found for FloorID: %q", FloorID)
    return
  end
  local IndoorData = self.IndoorCfgTable[IndoorID]
  if not IndoorData then
    _SP.Logger.LogWarn("s_BW_I_Indoor:UnRegisterIndoorFromMap Indoor Config not found, IndoorID: %q", IndoorID)
    return
  end
  if not IndoorData.MapID then
    _SP.Logger.LogWarn("s_BW_I_Indoor:UnRegisterIndoorFromMap Indoor MapID is nil, IndoorID: %q", IndoorID)
    return
  end
  local WorldID = self.WorldRegionModule:GetWorldID(IndoorData.MapID)
  if 0 == WorldID then
    _SP.Logger.LogWarn("s_BW_I_Indoor:UnRegisterIndoorFromMap Indoor WorldID is invalid, IndoorID: %q", IndoorID)
    return
  end
  self.MapSystem:RemoveTagData(WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.Indoor, IndoorData.ID)
  local ShowIconWorldID = IndoorData.ShowIconInWorld
  if ShowIconWorldID and 0 ~= ShowIconWorldID and ShowIconWorldID ~= WorldID then
    self.MapSystem:RemoveTagData(ShowIconWorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.Indoor, IndoorData.ID)
  end
end

function s_BW_I_Indoor:RegisterIndoorTag(IndoorID, IndoorData, FloorData)
  if not IndoorData.NameID then
    _SP.Logger.LogWithGFrameNumber("s_BW_I_Indoor:RegisterIndoorTag Indoor no NameID, IndoorID: %q", IndoorID)
    return
  end
  if not IndoorData.MapID then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap Indoor MapID is nil, IndoorID: %q", IndoorID)
    return
  end
  local WorldID = self.WorldRegionModule:GetWorldID(IndoorData.MapID)
  if 0 == WorldID then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap Indoor WorldID is invalid, IndoorID: %q", IndoorID)
    return
  end
  local InstanceIDList = FloorData.InstanceIDList
  if not InstanceIDList then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap Floor InstanceIDList is nil, FloorID: %q", FloorData.ID)
    return
  end
  local bHasValidBox = false
  local UnionMinX, UnionMinY, UnionMaxX, UnionMaxY = 0, 0, 0, 0
  local MinX, MinY, MaxX, MaxY
  for _, InstanceID in ipairs(InstanceIDList) do
    local RoughBox = self.AreaCheckerSystem.SPSystemFunctionController:GetRoughBoxByInstanceID(InstanceID)
    MinX, MinY, MaxX, MaxY = RoughBox.Min.X, RoughBox.Min.Y, RoughBox.Max.X, RoughBox.Max.Y
    local bIsInvalidBox = 0 == MinX and 0 == MinY and 0 == MaxX and 0 == MaxY
    if bIsInvalidBox then
      _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap Floor RoughBox is invalid, FloorID: %q, InstanceID: %q", FloorData.ID, InstanceID)
    elseif not bHasValidBox then
      UnionMinX, UnionMinY = MinX, MinY
      UnionMaxX, UnionMaxY = MaxX, MaxY
      bHasValidBox = true
    else
      UnionMinX = math.min(UnionMinX, MinX)
      UnionMinY = math.min(UnionMinY, MinY)
      UnionMaxX = math.max(UnionMaxX, MaxX)
      UnionMaxY = math.max(UnionMaxY, MaxY)
    end
  end
  if not bHasValidBox then
    _SP.Logger.LogWarn("s_BW_I_Indoor:RegisterIndoorToMap Floor has no valid RoughBox, FloorID: %q", FloorData.ID)
    return
  end
  local SizeX = UnionMaxX - UnionMinX
  local SizeY = UnionMaxY - UnionMinY
  local Param = self.MapSystem:GetTagParam()
  Param.LocationX = IndoorData.WorldLocation.x
  Param.LocationY = IndoorData.WorldLocation.y
  Param.LocationZ = 0
  Param.SizeX = SizeX
  Param.SizeY = SizeY
  Param.SubRegionID = IndoorData.MapID
  Param.SystemIndex = self.SystemIndex
  local ShowIconWorldID = IndoorData.ShowIconInWorld
  local Param2
  if ShowIconWorldID then
    Param2 = {}
    _SP.SPUtil.MergeTable(Param2, Param)
  end
  self.MapSystem:SetTagData(WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.Indoor, IndoorData.ID, Param)
  if Param2 then
    self.MapSystem:SetTagData(ShowIconWorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.Indoor, IndoorData.ID, Param2)
  end
end

function s_BW_I_Indoor:InitInstance2FloorMap()
  if not self.FloorCfgTable then
    _SP.Logger.LogError("s_BW_I_Indoor:InitInstance2FloorMap C_FloorTable is nil")
    return
  end
  for _, Row in pairs(self.FloorCfgTable) do
    if Row.InstanceIDList then
      for _, InstanceID in ipairs(Row.InstanceIDList) do
        local ExistingFloorID = self.InstanceID2FloorID[InstanceID]
        if ExistingFloorID then
          _SP.Logger.LogError("s_BW_I_Indoor:InitInstance2FloorMap duplicate InstanceID, InstanceID: %q, Existing FloorID: %q, Current FloorID: %q", InstanceID, ExistingFloorID, Row.ID)
        else
          self.InstanceID2FloorID[InstanceID] = Row.ID
        end
      end
    end
  end
end

function s_BW_I_Indoor:GetFloorTileMap(FloorID)
  return self.FloorTileTable[FloorID]
end

function s_BW_I_Indoor:GetFloorCfg(FloorID)
  return self.FloorCfgTable and self.FloorCfgTable[FloorID] or nil
end

function s_BW_I_Indoor:GetFloorTileID(FloorID, Row, Col)
  local FloorTileMap = self.FloorTileTable[FloorID]
  local RowTileMap = FloorTileMap and FloorTileMap[Row]
  return RowTileMap and RowTileMap[Col] or nil
end

function s_BW_I_Indoor:GetFloorTileSize(FloorID)
  local FloorCfg = self.FloorCfgTable and self.FloorCfgTable[FloorID]
  return FloorCfg and FloorCfg.TileSize or nil
end

function s_BW_I_Indoor:GetFloorTileImagePath(FloorID)
  local FloorCfg = self.FloorCfgTable and self.FloorCfgTable[FloorID]
  return FloorCfg and FloorCfg.TileImagePath or ""
end

function s_BW_I_Indoor:InitFloorImageSizeMap()
  if not self.FloorCfgTable then
    _SP.Logger.LogError("s_BW_I_Indoor:InitFloorImageSizeMap C_FloorTable is nil")
    return
  end
  for FloorID, FloorCfg in pairs(self.FloorCfgTable) do
    local DefaultSize = FloorCfg.ImageSize
    local MiniSize = FloorCfg.MiniImageSize
    if self.FloorTileTable[FloorID] then
      local TileSize = FloorCfg.TileSize
      if not (TileSize and TileSize.x and TileSize.y and not (TileSize.x <= 0) and not (TileSize.y <= 0) and FloorCfg.TileRowNum and FloorCfg.TileColNum) or FloorCfg.TileRowNum <= 0 or FloorCfg.TileColNum <= 0 then
        _SP.Logger.LogError("s_BW_I_Indoor:InitFloorImageSizeMap invalid tile config, FloorID: %q", FloorID)
      else
        DefaultSize = _SP.BaseType.FVector2D:new(TileSize.x * FloorCfg.TileColNum, TileSize.y * FloorCfg.TileRowNum)
        MiniSize = DefaultSize
        self.FloorImageSizeMap[FloorID] = {Default = DefaultSize, Mini = MiniSize}
      end
    else
      self.FloorImageSizeMap[FloorID] = {Default = DefaultSize, Mini = MiniSize}
    end
  end
end

function s_BW_I_Indoor:GetFloorImageSize(FloorID, MapType)
  local SizeMap = self.FloorImageSizeMap[FloorID]
  if not SizeMap then
    _SP.Logger.LogCfgError("s_BW_I_Indoor:GetFloorImageSize image size not found, FloorID: %q", FloorID)
    return nil
  end
  if MapType == MiniMapEnum then
    return SizeMap.Mini
  end
  return SizeMap.Default
end

function s_BW_I_Indoor:InitFloorTileConfig()
  if not self.FloorCfgTable then
    _SP.Logger.LogError("s_BW_I_Indoor:InitFloorTileConfig C_FloorTable is nil")
    return
  end
  for FloorID, FloorCfg in pairs(self.FloorCfgTable) do
    local SheetName = FloorCfg.TileSheetName
    if SheetName and "" ~= SheetName then
      local TileType = _SP.DataManager.DBConfig.TableType[SheetName]
      local TileCfgTable = TileType and _SP.DataManager:GetTable(TileType)
      if not TileCfgTable then
        _SP.Logger.LogError("s_BW_I_Indoor:InitFloorTileConfig TileCfgTable not found, SheetName: %q, FloorID: %q", SheetName, FloorID)
      elseif not FloorCfg.TileRowNum or not FloorCfg.TileColNum then
        _SP.Logger.LogError("s_BW_I_Indoor:InitFloorTileConfig TileRowNum and TileColNum is nil, FloorID: %q", FloorID)
      else
        local FloorTileMap = {}
        self.FloorTileTable[FloorID] = FloorTileMap
        for Row = 0, FloorCfg.TileRowNum - 1 do
          local RowTileMap = {}
          FloorTileMap[Row] = RowTileMap
          for Col = 0, FloorCfg.TileColNum - 1 do
            local TileIDList = TileCfgTable[Row] and TileCfgTable[Row]["ID_" .. Col]
            RowTileMap[Col] = TileIDList and TileIDList[1] or 0
          end
        end
      end
    end
  end
end

return s_BW_I_Indoor
