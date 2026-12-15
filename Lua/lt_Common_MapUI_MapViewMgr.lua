local lt_Common_MapUI_MapViewMgr = {}
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local ResetTable = _SP.SPUtil.ResetTable
local SPUILib = UE.USPUIFunctionLibrary

function lt_Common_MapUI_MapViewMgr:OnConstruct(MapID, MapType, MapView, MapConfig)
  self.MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
  self.MapUIModule = _SP.ModuleManager.CurrentModule.SubModules.MapUISubModule
  self.MapUISubModuleConfig = self.MapUIModule.SubModuleConfig
  self.MapUISys = self.MapUIModule.SubSystems.MapUI
  self.IconLoader = _SP.UIManager:CreateIconLoader("MapUI")
  self.MapView = MapView
  self.MapType = MapType
  self:UpdateQueryWorldID()
  self.AssetMapID = MapID
  self.MapConfig = MapConfig
  if not self.MapConfig then
    self.MapConfig = self.MapSys:GetMapConfigByMapID(MapID)
  end
  self.MapStatus = self.MapView:InitMap(MapID, MapType, self.MapConfig, self)
  if MapType ~= BigMapEnum then
    self.TagInfoList = self.MapUISys.MiniMapTagCache
    self.TrackTagList = self.MapUISys.MiniMapTrackTagCache
  else
    self.TagInfoList = {}
    self.TrackTagList = {}
  end
  self.bMapViewLastUpdate = false
  self.TrackTagFlag = {}
  self.TagWidgetTable = {}
  self.TrackTagWidgetTable = {}
  self.TagWrapReleasePendingMap = {}
  self.LastZoomLevel = nil
  self.TagParent = nil
  self.TrackTagParent = nil
  self.ImgIndoorMask = nil
  self.IndoorUIMgr = self.MapUISys.SubModuleConfig.IndoorUIMgrClass.New(self, MapType)
  self.MapTileMgr = self.MapUISys.SubModuleConfig.MapTileMgrClass.New(self, MapView)
  self.MapDuctMgr = self.MapUISys.SubModuleConfig.MapDuctMgrClass.New(self)
  self.TagPoolTable = {}
  local IconPoolsNumTable = self.MapUISys:GetIconTypePoolNumTable(MapType)
  self.PendingCreatePoolNum = _SP.SPUtil.CountTableNum(IconPoolsNumTable)
  self.PoolHandleList = self.MapUISys:CreateTagIconPools(IconPoolsNumTable, self, self.SetTagIconPoolHandle)
  self.TickQueue = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.TagDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TrackTagDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnWaitingHandleOver = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BindID_MapDataUpdated = self.MapSys.Delegate_MapDataUpdated:Register(self, self.OnMapDataUpdated)
  self:InitTempMembers()
end

function lt_Common_MapUI_MapViewMgr:InitTempMembers()
  self.UpdateTagList = {}
  self.RemoveTagList = {}
  self.TrackUpdateTagList = {}
  self.TrackRemoveTagTable = {}
end

function lt_Common_MapUI_MapViewMgr:OnDestroy()
  self.IndoorUIMgr:OnDestroy()
  self.MapTileMgr:OnDestroy()
  self.MapDuctMgr:OnDestroy()
  if self.BindID_MapDataUpdated then
    self.MapSys.Delegate_MapDataUpdated:UnRegister(self.BindID_MapDataUpdated)
    self.BindID_MapDataUpdated = nil
  end
  self:ClearAllTag()
  if self.PoolHandleList then
    for _, PoolHandle in ipairs(self.PoolHandleList) do
      _SP.UIManager:DestroyUIPool(PoolHandle)
    end
    self.PoolHandleList = nil
  end
  self.TagPoolTable = {}
  if self.MapSys then
    self.MapSys:ReleaseTagWrapCacheByMapType(self.MapType)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function lt_Common_MapUI_MapViewMgr:ClearAllTag()
  for _, TagWidgetData in pairs(self.TagWidgetTable) do
    for _, TagWidget in pairs(TagWidgetData) do
      TagWidget:OnPlayOutEnd()
    end
  end
  for _, TagWidgetData in pairs(self.TrackTagWidgetTable) do
    for _, TagWidget in pairs(TagWidgetData) do
      TagWidget:OnPlayOutEnd()
    end
  end
end

function lt_Common_MapUI_MapViewMgr:OnMapDataUpdated()
  self.bMapDataUpdated = true
end

function lt_Common_MapUI_MapViewMgr:SetWaitingHandle(WaitHandle)
  self.WaitHandle = WaitHandle
end

function lt_Common_MapUI_MapViewMgr:SetTagIconPoolHandle(UIPoolHandle, TagIconType)
  if not UIPoolHandle then
    self.PendingCreatePoolNum = self.PendingCreatePoolNum - 1
    _SP.Logger.LogError("lt_Common_MapUI_MapViewMgr:SetTagIconPoolHandle UIPoolHandle is nil, TagIconType: %q", TagIconType)
    return
  end
  if not self.TagPoolTable[TagIconType] then
    self.TagPoolTable[TagIconType] = UIPoolHandle
    self.PendingCreatePoolNum = self.PendingCreatePoolNum - 1
    _SP.Logger.LogFormat("lt_Common_MapUI_MapViewMgr:SetTagIconPoolHandle TagIconType PoolHandle Loaded, TagIconType: %q", TagIconType)
  else
    _SP.Logger.LogError("lt_Common_MapUI_MapViewMgr:SetTagIconPoolHandle TagIconType already exist, TagIconType: %q", TagIconType)
  end
end

function lt_Common_MapUI_MapViewMgr:GetTagIconPoolHandle(TagType)
  local IconType = self:GetTagIconType(TagType)
  local PoolHandle = self.TagPoolTable[IconType]
  if not PoolHandle then
    _SP.Logger.LogError("lt_Common_MapUI_MapViewMgr:GetTagIconPoolHandle TagIconType not exist, TagIconType: %q", IconType)
    return nil
  end
  return PoolHandle
end

function lt_Common_MapUI_MapViewMgr:OnPoolExpansion(handleID)
  self.bMapDataUpdated = true
end

function lt_Common_MapUI_MapViewMgr:SetTagParent(TagParent, SlotPoolNum)
  self.TagParent = TagParent
  self.TagParent:SetSlotPoolNum(SlotPoolNum or 10)
  SPUILib.SetWidgetPixelSnapping(self.TagParent, false)
end

function lt_Common_MapUI_MapViewMgr:SetTrackTagParent(TrackTagParent, SlotPoolNum)
  self.TrackTagParent = TrackTagParent
  self.TrackTagParent:SetSlotPoolNum(SlotPoolNum or 5)
  SPUILib.SetWidgetPixelSnapping(self.TrackTagParent, false)
end

function lt_Common_MapUI_MapViewMgr:SetIndoorMaskImage(IndoorMask)
  self.ImgIndoorMask = IndoorMask
  if not self.TagParent then
    _SP.Logger.LogError("lt_Common_MapUI_MapViewMgr:SetIndoorMaskImage TagParent is nil, please set TagParent first.")
    return
  end
  local Order = self.MapSys:GetOrderByOrderType(_SP.DataManager.DataEnumTypeConfig.MapOrderType.IndoorMask)
  self.TagParent:AddTagChildWidget(IndoorMask, Order)
  local Slot = SPUILib.SlotAsMapTagPanelSlot(IndoorMask)
  local Anchors = Slot:GetAnchors()
  Anchors.Maximum = UE.FVector2D(1, 1)
  Slot:SetAnchors(Anchors)
  Slot:SetOffsets(UE.FMargin(0, 0, 0, 0))
  self:SetIndoorMaskVisible(false)
end

function lt_Common_MapUI_MapViewMgr:HasTagWidget(TagType, TagID)
  return self.TagWidgetTable[TagType] and self.TagWidgetTable[TagType][TagID]
end

function lt_Common_MapUI_MapViewMgr:IsTrackTag(TagType, TagID)
  return self.MapSys:IsTrackTag(self.QueryMapID, TagType, TagID)
end

function lt_Common_MapUI_MapViewMgr:RefreshMapView(DeltaTime)
  local bRefreshed = self.MapView:TickRefresh(DeltaTime)
  self.bMapViewRefreshed = bRefreshed or self.bMapViewRefreshed
  if self.bMapViewRefreshed then
    self.bMapViewLastUpdate = true
  end
end

function lt_Common_MapUI_MapViewMgr:Refresh(DeltaTime, MapPos, ViewSize)
  self.ViewSize = ViewSize
  if self.bMapViewRefreshed then
    self.MapView:ArrangeBackground()
  end
  for IconObject, _ in pairs(self.TickQueue) do
    IconObject:OnTick(DeltaTime)
  end
  self.MapDuctMgr:OnTick(DeltaTime)
  if self.PendingCreatePoolNum > 0 then
    return
  end
  local bNeedRefreshTag = self.bMapViewRefreshed or self.bMapDataUpdated
  if self.MapType == BigMapEnum then
    bNeedRefreshTag = true
  end
  if bNeedRefreshTag then
    self.bMapViewRefreshed = false
    self.bMapDataUpdated = false
    self.MapTileMgr:OnRefreshUpdate(MapPos.X, MapPos.Y, ViewSize.X, ViewSize.Y)
    self:RefreshTrackTag()
    self:RefreshTagByMapPos(MapPos, ViewSize)
  end
  self.IndoorUIMgr:OnTick(DeltaTime, ViewSize, bNeedRefreshTag)
  self.MapTileMgr:OnTick(DeltaTime)
  self:HandleTagWrapRelease()
  self:CheckTagPoolNumAndExpansion()
  if self.WaitHandle then
    self:HandleWaiting()
  end
end

function lt_Common_MapUI_MapViewMgr:HandleWaiting()
  if self.WaitHandle and self.PendingCreatePoolNum <= 0 and self.IconLoader:IsAllIconsLoadFinished() then
    self.WaitHandle:OnWaitingOver()
    self.WaitHandle = nil
    self.Delegate_OnWaitingHandleOver:Broadcast()
  end
end

function lt_Common_MapUI_MapViewMgr:IsInitFinished()
  return self.PendingCreatePoolNum <= 0 and self.IconLoader:IsAllIconsLoadFinished()
end

function lt_Common_MapUI_MapViewMgr:RefreshTagByMapPos(MapPos, ViewSize)
  if self.MapType == BigMapEnum then
    ResetTable(self.TagInfoList)
    self.MapSys:QueryBigMapTagData(self.QueryMapID, self.MapType, MapPos, ViewSize, self.TagInfoList)
  end
  self:RefreshTag()
end

function lt_Common_MapUI_MapViewMgr:CheckTagPoolNumAndExpansion()
  for _, PoolHandle in pairs(self.TagPoolTable) do
    if PoolHandle:IsCreateFinishedAndIdle() and 0 == PoolHandle:GetFreeNum() then
      _SP.UIManager:ExpandUIPoolAsync(PoolHandle, 1, self, self.OnPoolExpansion)
    end
  end
end

function lt_Common_MapUI_MapViewMgr:GetTagIconType(TagType)
  local TagTypeCfg = self.MapSys:GetTagTypeConfig(TagType)
  if not TagTypeCfg then
    _SP.Logger.LogError("GetTagIconType TagIconType Config not exist, TagType: %q", TagType)
    return _SP.DataManager.DataEnumTypeConfig.TagIconType.Icon
  end
  return TagTypeCfg.TagIconType
end

function lt_Common_MapUI_MapViewMgr:MakeTagIconObject(TagType, TagInfoWrap)
  local TagIconType = self:GetTagIconType(TagType)
  local Class = self.MapUISubModuleConfig.IconType2Class[TagIconType]
  return Class.New(self, TagType, TagInfoWrap)
end

function lt_Common_MapUI_MapViewMgr:TryCreateAndInitTagWidget(TagType, TagID, IconObject)
  local PoolHandle = self:GetTagIconPoolHandle(TagType)
  if not PoolHandle then
    _SP.Logger.LogWarn("lt_Common_MapUI_MapViewMgr:TryCreateAndInitTagWidget PoolHandle is nil, TagType: %q", TagType)
    return false
  end
  local TagWidget = IconObject:TryCreateWidget(PoolHandle)
  if not TagWidget then
    return false
  end
  IconObject.Widget = TagWidget
  TagWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local bNeedAnim = not self:IsLastTrackTag(TagType, TagID)
  IconObject:InitWidget(false, bNeedAnim)
  IconObject:AddToParent(self.TagParent)
  return true
end

function lt_Common_MapUI_MapViewMgr:TryCreateAndInitTrackWidget(TagType, TagID, IconObject)
  local PoolHandle = self:GetTagIconPoolHandle(TagType)
  if not PoolHandle then
    _SP.Logger.LogWarn("lt_Common_MapUI_MapViewMgr:TryCreateAndInitTrackWidget PoolHandle is nil, TagType: %q", TagType)
    return false
  end
  local TagWidget = IconObject:TryCreateWidget(PoolHandle)
  if not TagWidget then
    return false
  end
  IconObject.Widget = TagWidget
  IconObject.Handle = PoolHandle
  SPUILib.SetWidgetVisibility(TagWidget, UE.ESlateVisibility.SelfHitTestInvisible)
  IconObject:InitWidget(true, false)
  IconObject:AddToParent(self.TrackTagParent)
  return true
end

function lt_Common_MapUI_MapViewMgr:RefreshTag()
  ResetTable(self.UpdateTagList)
  for i = 1, #self.TagInfoList do
    local TagInfoWrap = self.TagInfoList[i]
    local TagType = TagInfoWrap.TagInfo.TagType
    local TagID = TagInfoWrap.TagInfo.TagID
    local IconObject = self.TagWidgetTable[TagType] and self.TagWidgetTable[TagType][TagID]
    if not self:IsTrackTag(TagType, TagID) or self.MapType == MiniMapEnum and TagInfoWrap.RangeX > 0 then
      if IconObject then
        IconObject.TagInfoWrap = TagInfoWrap
        self.UpdateTagList[#self.UpdateTagList + 1] = IconObject
      else
        self.UpdateTagList[#self.UpdateTagList + 1] = self:MakeTagIconObject(TagType, TagInfoWrap)
      end
    end
  end
  local TagInfoWrap, TagType, TagID
  for i, IconObject in ipairs(self.UpdateTagList) do
    if not IconObject.Widget then
      TagInfoWrap = IconObject.TagInfoWrap
      TagType = TagInfoWrap.TagInfo.TagType
      TagID = TagInfoWrap.TagInfo.TagID
      self:TryCreateAndInitTagWidget(TagType, TagID, IconObject)
      IconObject.IsValid = true
      if self.TagWidgetTable[TagType] == nil then
        self.TagWidgetTable[TagType] = {}
      end
      self.TagWidgetTable[TagType][TagID] = IconObject
    end
    if IconObject.Widget then
      IconObject.IsValid = true
      IconObject:RefreshWidget(false)
    end
  end
  ResetTable(self.RemoveTagList)
  for _, TypeIconObjectTable in pairs(self.TagWidgetTable) do
    for _, TagWidgetData in pairs(TypeIconObjectTable) do
      if TagWidgetData.IsValid then
        TagWidgetData.IsValid = false
      else
        self.RemoveTagList[#self.RemoveTagList + 1] = TagWidgetData
      end
    end
  end
  for _, IconObject in ipairs(self.RemoveTagList) do
    local bNeedAnim = not self:IsTrackTag(IconObject.TagInfoWrap.TagInfo.TagType, IconObject.TagInfoWrap.TagInfo.TagID)
    IconObject:PlayOut(bNeedAnim)
  end
end

function lt_Common_MapUI_MapViewMgr:RefreshTrackTag()
  if self.MapType == BigMapEnum then
    ResetTable(self.TrackTagList)
    self.MapSys:QueryTrackTagsData(self.MapType, self.TrackTagList)
  end
  ResetTable(self.TrackUpdateTagList)
  for i = 1, #self.TrackTagList do
    local TagInfoWrap = self.TrackTagList[i]
    if TagInfoWrap.TagInfo.MapID == self.QueryMapID then
      local TagType = TagInfoWrap.TagInfo.TagType
      local TagID = TagInfoWrap.TagInfo.TagID
      local tagWidgetData = self.TrackTagWidgetTable[TagType] and self.TrackTagWidgetTable[TagType][TagID]
      if tagWidgetData then
        tagWidgetData.TagInfoWrap = TagInfoWrap
        self.TrackUpdateTagList[#self.TrackUpdateTagList + 1] = tagWidgetData
      else
        self.TrackUpdateTagList[#self.TrackUpdateTagList + 1] = self:MakeTagIconObject(TagType, TagInfoWrap)
      end
    end
  end
  local TagInfoWrap, TagType, TagID
  for i, IconObject in ipairs(self.TrackUpdateTagList) do
    if not IconObject.Widget then
      TagInfoWrap = IconObject.TagInfoWrap
      TagType = TagInfoWrap.TagInfo.TagType
      TagID = TagInfoWrap.TagInfo.TagID
      self:TryCreateAndInitTrackWidget(TagType, TagID, IconObject)
      IconObject.IsValid = true
      if self.TrackTagWidgetTable[TagType] == nil then
        self.TrackTagWidgetTable[TagType] = {}
      end
      self.TrackTagWidgetTable[TagType][TagID] = IconObject
    end
    if IconObject.Widget then
      IconObject.IsValid = true
      IconObject:RefreshWidget(true)
    end
  end
  ResetTable(self.TrackRemoveTagTable)
  for _, TypeIconObjectTable in pairs(self.TrackTagWidgetTable) do
    for _, TagWidgetData in pairs(TypeIconObjectTable) do
      if TagWidgetData.IsValid then
        TagWidgetData.IsValid = false
      else
        self.TrackRemoveTagTable[#self.TrackRemoveTagTable + 1] = TagWidgetData
      end
    end
  end
  for _, TagWidgetData in ipairs(self.TrackRemoveTagTable) do
    TagWidgetData:PlayOut(false)
  end
end

function lt_Common_MapUI_MapViewMgr:HandleTagWrapRelease()
  if not self.MapSys then
    return
  end
  local TagInfo
  for TagInfoWrap, _ in pairs(self.TagWrapReleasePendingMap) do
    TagInfo = TagInfoWrap.TagInfo
    if not self:GetTagWidget(TagInfo.TagType, TagInfo.TagID) and not self:GetTrackTagWidget(TagInfo.TagType, TagInfo.TagID) then
      self.MapSys:ReleaseTagWrapCache(self.MapType, TagInfo)
    end
    self.TagWrapReleasePendingMap[TagInfoWrap] = nil
  end
end

function lt_Common_MapUI_MapViewMgr:IsLastTrackTag(TagType, TagID)
  if 0 == #self.TrackRemoveTagTable then
    return false
  end
  for _, IconObject in ipairs(self.TrackRemoveTagTable) do
    if IconObject.TagType == TagType and IconObject.TagInfoWrap.TagInfo.TagID == TagID then
      return true
    end
  end
  return false
end

function lt_Common_MapUI_MapViewMgr:TagOnClick(ID, TagWidget, TagType, TagID)
  self.TagDelegate:Broadcast(ID, TagWidget, TagType, TagID)
end

function lt_Common_MapUI_MapViewMgr:TrackTagOnClick(ID, TagWidget, TagType, TagID)
  self.TrackTagDelegate:Broadcast(ID, TagWidget, TagType, TagID)
end

function lt_Common_MapUI_MapViewMgr:GetOverlapTag(TagType, TagID)
  local OverlapTagList = {}
  local ClickTagInfo
  if self.TagWidgetTable[TagType] and self.TagWidgetTable[TagType][TagID] then
    ClickTagInfo = self.TagWidgetTable[TagType][TagID].TagInfoWrap
  end
  if self.TrackTagWidgetTable[TagType] and self.TrackTagWidgetTable[TagType][TagID] then
    ClickTagInfo = self.TrackTagWidgetTable[TagType][TagID].TagInfoWrap
  end
  if nil == ClickTagInfo then
    return OverlapTagList
  end
  return self:GetOverlapTagList(ClickTagInfo.MapPosX, ClickTagInfo.MapPosY, self.MapSys.ClickDetectRadius)
end

function lt_Common_MapUI_MapViewMgr:GetOverlapTagOfCenter()
  local centerPos = self.ViewSize / 2
  return self:GetOverlapTagList(centerPos.X, centerPos.Y, self.MapSys.FocusCheckRange)
end

function lt_Common_MapUI_MapViewMgr:GetOverlapTagList(CheckPosX, CheckPosY, CheckRange)
  local OverlapTagList = {}
  local ClickRange = CheckRange
  for TagType, TypeTable in pairs(self.TrackTagWidgetTable) do
    for TagID, TagWidget in pairs(TypeTable) do
      local v = TagWidget.TagInfoWrap
      local TagTypeCfg = self.MapSys:GetTagTypeConfig(v.TagInfo.TagType)
      if TagTypeCfg.TagTipsType ~= nil then
        local distanceX = v.MapPosX - CheckPosX
        local distanceY = v.MapPosY - CheckPosY
        local distance = math.sqrt(distanceX * distanceX + distanceY * distanceY)
        if ClickRange >= distance and self.TrackTagWidgetTable[v.TagInfo.TagType][v.TagInfo.TagID] then
          OverlapTagList[#OverlapTagList + 1] = self.TrackTagWidgetTable[v.TagInfo.TagType][v.TagInfo.TagID]
        end
      end
    end
  end
  for TagType, TypeTable in pairs(self.TagWidgetTable) do
    for TagID, TagWidget in pairs(TypeTable) do
      local v = TagWidget.TagInfoWrap
      if not self:IsTrackTag(v.TagInfo.TagType, v.TagInfo.TagID) then
        local TagTypeCfg = self.MapSys:GetTagTypeConfig(v.TagInfo.TagType)
        if TagTypeCfg.TagTipsType ~= nil then
          local distanceX = v.MapPosX - CheckPosX
          local distanceY = v.MapPosY - CheckPosY
          local distance = math.sqrt(distanceX * distanceX + distanceY * distanceY)
          if ClickRange >= distance and self.TagWidgetTable[v.TagInfo.TagType][v.TagInfo.TagID] then
            OverlapTagList[#OverlapTagList + 1] = self.TagWidgetTable[v.TagInfo.TagType][v.TagInfo.TagID]
          end
        end
      end
    end
  end
  return OverlapTagList
end

function lt_Common_MapUI_MapViewMgr:SetIndoorMaskVisible(bShow)
  if not self.ImgIndoorMask then
    _SP.Logger.LogWarn("lt_Common_MapUI_MapViewMgr:SetIndoorMaskVisible ImgIndoorMask is nil, please set ImgIndoorMask first.")
    return
  end
  local Visibility = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.ImgIndoorMask:SetVisibility(Visibility)
end

function lt_Common_MapUI_MapViewMgr:GetTrackTagWidget(TagType, TagID)
  if not self.TrackTagWidgetTable[TagType] then
    return
  end
  return self.TrackTagWidgetTable[TagType][TagID]
end

function lt_Common_MapUI_MapViewMgr:SetTrackTagWidget(TagType, TagID, TagWidget)
  if not self.TrackTagWidgetTable[TagType] then
    return
  end
  self.TrackTagWidgetTable[TagType][TagID] = TagWidget
end

function lt_Common_MapUI_MapViewMgr:GetTagIconObject(TagType, TagID)
  local IconObject = self:GetTagWidget(TagType, TagID)
  if not IconObject then
    return self:GetTrackTagWidget(TagType, TagID)
  end
  return IconObject
end

function lt_Common_MapUI_MapViewMgr:GetTagWidget(TagType, TagID)
  if not self.TagWidgetTable[TagType] then
    return
  end
  return self.TagWidgetTable[TagType][TagID]
end

function lt_Common_MapUI_MapViewMgr:SetTagWidget(TagType, TagID, TagWidget)
  if not self.TagWidgetTable[TagType] then
    return
  end
  self.TagWidgetTable[TagType][TagID] = TagWidget
end

function lt_Common_MapUI_MapViewMgr:GetTrackTagList()
  return self.TrackTagList
end

function lt_Common_MapUI_MapViewMgr:GetTrackTagAndPlayerIsInEllipse()
  local roleManager = _SP.ModuleManager.CurrentModule.SubModules.RoleManager
  if not roleManager then
    return true
  end
  local X, Y = roleManager:GetCharacterLocation()
  local InEllipse = self.MapView:CalcRectIndicator(X, Y)
  if InEllipse then
    return true
  end
  for i, v in ipairs(self.TrackTagList) do
    local TagInfo = v.TagInfo
    InEllipse = self.MapView:CalcRectIndicator(TagInfo.LocationX, TagInfo.LocationY)
    if InEllipse then
      return true
    end
  end
  return false
end

function lt_Common_MapUI_MapViewMgr:SetTargetRotation(TargetRotation)
  self.TargetRotation = TargetRotation
end

function lt_Common_MapUI_MapViewMgr:GetTargetRotation()
  return self.TargetRotation
end

function lt_Common_MapUI_MapViewMgr:CreateIconState(TagType, IconObject)
  local TagCfg = self.MapSys:GetTagTypeConfig(TagType)
  local TagStateType = TagCfg.TagStateType or _SP.DataManager.DataEnumTypeConfig.TagStateType.Default
  local Class = self.MapUISys.SubModuleConfig.TagState2Class[TagStateType]
  return Class.New(IconObject)
end

function lt_Common_MapUI_MapViewMgr:GetQueryWorldID()
  return self.QueryMapID
end

function lt_Common_MapUI_MapViewMgr:UpdateQueryWorldID(WorldID)
  if not WorldID then
    WorldID = self.MapSys.WorldRegionModule:GetCurrentWorldID()
    if self.MapType == BigMapEnum then
      WorldID = self:GetBelongWorldID(WorldID)
    end
  end
  self.QueryMapID = WorldID
  self.bMapDataUpdated = true
  self.bMapViewLastUpdate = true
end

function lt_Common_MapUI_MapViewMgr:UpdateAssetWorldID(WorldID)
end

function lt_Common_MapUI_MapViewMgr:GetBelongWorldID(WorldID)
  local WorldCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldData, WorldID)
  if WorldCfg then
    return WorldCfg.BelongWorldID or WorldID
  end
  return WorldID
end

return lt_Common_MapUI_MapViewMgr
