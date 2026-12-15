local lt_Common_MUI_MapDuctMgr = {}
local Handle_AddDuct = 1
local Handle_RemoveDuct = 2
local Handle_CalcDuctPoint = 3
local Handle_UpdateDuctWidget = 5
local Handle_AddDuctToMap = 6
local SPUILib = UE.USPUIFunctionLibrary

function lt_Common_MUI_MapDuctMgr:OnConstruct(MapViewMgr)
  self.MapViewMgr = MapViewMgr
  self.MapUISys = self.MapViewMgr.MapUISys
  self.MapSys = self.MapViewMgr.MapSys
  self.PoolHandle = _SP.UIManager:CreateUIPool(self.MapUISys.SubModuleConfig.DuctLineWidgetPath, 1, self.MapViewMgr.MapUIModule, nil, self, self.OnPoolCreateFinish)
  self.CacheAddDuctMap = {}
  self.CacheRemoveDuctMap = {}
  self.CreatingWidgetMap = {}
  self.TagSign2Widget = {}
  self.CacheInitWidget = {}
  self.CurInitTagSign = nil
  self.HandleQueue = _SP.BaseType.LuaQueue:new()
  self.QueueItemPool = _SP.BaseType.SimpleObjectPool:new(nil)
  self.QueueItemPool:Prepare(10)
  self.WidgetCreatedCallbackObjectMap = {}
  self.WidgetCreatedCallbackMap = {}
  local FilterMode = self.MapSys:GetMapLayerFilterType()
  self.bIsDuctMode = FilterMode == _SP.DataManager.DataEnumTypeConfig.MapFilterType.Duct
  self.BindID_FilterUpdate = self.MapSys.Delegate_MapFilterUpdate:Register(self, self.OnFilterTypeSwitch)
  if self.MapViewMgr.MapType == _SP.DataManager.DataEnumTypeConfig.MapType.BigMap then
    self.TickHandleNum = 15
  else
    self.TickHandleNum = 1
  end
end

function lt_Common_MUI_MapDuctMgr:OnDestroy()
  if self.BindID_FilterUpdate then
    self.MapSys.Delegate_MapFilterUpdate:UnRegister(self.BindID_FilterUpdate)
    self.BindID_FilterUpdate = nil
  end
  for _, Widget in pairs(self.TagSign2Widget) do
    if Widget and self.PoolHandle then
      self.PoolHandle:Push(Widget)
    end
  end
  _SP.SPUtil.ResetTable(self.TagSign2Widget)
  if self.PoolHandle then
    _SP.UIManager:DestroyUIPool(self.PoolHandle)
    self.PoolHandle = nil
  end
end

function lt_Common_MUI_MapDuctMgr:OnPoolCreateFinish(UIPoolHandle)
  self.PoolHandle = UIPoolHandle
end

function lt_Common_MUI_MapDuctMgr:OnPoolExpansion(handleID)
end

function lt_Common_MUI_MapDuctMgr:OnFilterTypeSwitch(FilterType)
  self.bIsDuctMode = FilterType == _SP.DataManager.DataEnumTypeConfig.MapFilterType.Duct
  if self.bIsDuctMode and self.MapViewMgr and self.MapViewMgr.MapView then
    self.MapViewMgr.MapView.DuctFrame:SetSlotPoolNum(4)
  end
end

function lt_Common_MUI_MapDuctMgr:OnAddDuct(TagInfo)
  if self.CacheAddDuctMap[TagInfo.TagSign] then
    return
  end
  self.CacheAddDuctMap[TagInfo.TagSign] = true
  local Item = self.QueueItemPool:PopObject()
  Item.HandleType = Handle_AddDuct
  Item.TagSign = TagInfo.TagSign
  self.HandleQueue:Enqueue(Item)
end

function lt_Common_MUI_MapDuctMgr:OnRemoveDuct(TagInfo)
  if self.CacheRemoveDuctMap[TagInfo.TagSign] then
    return
  end
  self.CacheRemoveDuctMap[TagInfo.TagSign] = true
  local Item = self.QueueItemPool:PopObject()
  Item.HandleType = Handle_RemoveDuct
  Item.TagSign = TagInfo.TagSign
  self.HandleQueue:Enqueue(Item)
end

function lt_Common_MUI_MapDuctMgr:RegisterSplineWidgetCreatedCallback(TagSign, LuaObject, Callback)
  self.WidgetCreatedCallbackObjectMap[TagSign] = LuaObject
  self.WidgetCreatedCallbackMap[TagSign] = Callback
end

function lt_Common_MUI_MapDuctMgr:UnRegisterSplineWidgetCreatedCallback(TagSign)
  if self.WidgetCreatedCallbackObjectMap[TagSign] then
    self.WidgetCreatedCallbackObjectMap[TagSign] = nil
  end
  if self.WidgetCreatedCallbackMap[TagSign] then
    self.WidgetCreatedCallbackMap[TagSign] = nil
  end
end

function lt_Common_MUI_MapDuctMgr:GetDuctSplineWidget(TagSign)
  local Widget = self.TagSign2Widget[TagSign]
  if not Widget then
    return nil
  end
  local SplineWidget = Widget.SplineWidget
  return SplineWidget
end

function lt_Common_MUI_MapDuctMgr:OnTick(DeltaTime)
  for i = 1, self.TickHandleNum do
    if not self:HandleOneQueueItem() then
      break
    end
  end
  self:CheckPoolNumAndExpansion()
end

function lt_Common_MUI_MapDuctMgr:HandleOneQueueItem()
  local HandleItem = self.HandleQueue:Dequeue()
  if not HandleItem then
    return false
  end
  local HandleType = HandleItem.HandleType
  if not HandleType then
    return false
  end
  if HandleType == Handle_AddDuct then
    self:HandleAddDuct(HandleItem)
  elseif HandleType == Handle_RemoveDuct then
    self:HandleRemoveDuct(HandleItem)
  elseif HandleType == Handle_CalcDuctPoint then
    self:CalcDuctPoints(HandleItem)
  elseif HandleType == Handle_UpdateDuctWidget then
    self:UpdateDuctWidget(HandleItem)
  elseif HandleType == Handle_AddDuctToMap then
    self:AddDuctToMap(HandleItem)
  else
    _SP.Logger.LogWarn("lt_Common_MUI_MapDuctMgr:HandleOneQueueItem unknown HandleType: %d", HandleType)
    return false
  end
  return true
end

function lt_Common_MUI_MapDuctMgr:CheckPoolNumAndExpansion()
  if not self.PoolHandle then
    return
  end
  if not self.PoolHandle:IsCreateFinishedAndIdle() then
    return
  end
  if 0 == self.PoolHandle:GetFreeNum() then
    _SP.UIManager:ExpandUIPoolAsync(self.PoolHandle, 1, self, self.OnPoolExpansion)
  end
end

function lt_Common_MUI_MapDuctMgr:HandleAddDuct(HandleItem)
  local TagSign = HandleItem.TagSign
  if not TagSign then
    return
  end
  local TagInfo = self.MapSys:GetTagInfoByUnique(TagSign)
  if not TagInfo then
    return
  end
  if self.TagSign2Widget[TagSign] then
    return
  end
  if not self.PoolHandle or not self.PoolHandle.bCreateFinished then
    HandleItem.HandleType = Handle_AddDuct
    self.HandleQueue:Enqueue(HandleItem)
    return
  end
  local Widget = self.PoolHandle:Pick(self.MapViewMgr.MapUIModule, nil)
  if not Widget then
    if not self.CreatingWidgetMap[TagSign] then
      self.CreatingWidgetMap[TagSign] = true
      _SP.UIManager:ExpandUIPoolAsync(self.PoolHandle, 1, self, self.OnPoolExpansion)
    end
    HandleItem.HandleType = Handle_AddDuct
    self.HandleQueue:Enqueue(HandleItem)
    return
  end
  if self.CreatingWidgetMap[TagSign] then
    self.CreatingWidgetMap[TagSign] = nil
  end
  self.CacheAddDuctMap[TagSign] = nil
  self.TagSign2Widget[TagSign] = Widget
  self.CacheInitWidget[TagSign] = true
  HandleItem.HandleType = Handle_CalcDuctPoint
  self.HandleQueue:Enqueue(HandleItem)
end

function lt_Common_MUI_MapDuctMgr:HandleRemoveDuct(HandleItem)
  local TagSign = HandleItem.TagSign
  if not TagSign then
    return
  end
  local TagInfoWrap = self.MapSys:GetCacheTagInfoWrap(self.MapViewMgr.MapType, TagSign)
  if TagInfoWrap then
    local TagInfo = TagInfoWrap.TagInfo
    if TagInfo then
      local IconObj = self.MapViewMgr:GetTagIconObject(TagInfo.TagType, TagInfo.TagID)
      if IconObj and not IconObj.bOut then
        return
      end
    end
  end
  self.CacheRemoveDuctMap[TagSign] = nil
  if self.CacheInitWidget[TagSign] then
    self.CacheInitWidget[TagSign] = nil
  end
  if self.CreatingWidgetMap[TagSign] then
    self.CreatingWidgetMap[TagSign] = nil
  end
  if self.CurInitTagSign == TagSign then
    self.CurInitTagSign = nil
  end
  local Widget = self.TagSign2Widget[TagSign]
  if Widget then
    self.MapViewMgr.MapView:RemoveDuctFrameChild(Widget)
    self.TagSign2Widget[TagSign] = nil
    if self.PoolHandle then
      self.PoolHandle:Push(Widget)
    end
  end
  self:UnRegisterSplineWidgetCreatedCallback(TagSign)
  self.QueueItemPool:PushObject(HandleItem)
end

function lt_Common_MUI_MapDuctMgr:CalcDuctPoints(HandleItem)
  local TagSign = HandleItem.TagSign
  if not TagSign then
    return
  end
  local TagWrap = self.MapSys:GetCacheTagInfoWrap(self.MapViewMgr.MapType, TagSign)
  if not TagWrap then
    self.CacheInitWidget[TagSign] = nil
    return
  end
  if not TagWrap.TagInfo then
    self.CacheInitWidget[TagSign] = nil
    return
  end
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if not DuctSystem then
    self.CacheInitWidget[TagSign] = nil
    return
  end
  self.CacheInitWidget[TagSign] = nil
  local CppMapStatus = self.MapViewMgr.MapView.CppMapStatus
  CppMapStatus:CalcDuctMapPoints(DuctSystem, TagWrap.TagInfo.TagID)
  self:InitDuctWidget(HandleItem)
end

function lt_Common_MUI_MapDuctMgr:InitDuctWidget(HandleItem)
  local TagSign = HandleItem.TagSign
  local Widget = self.TagSign2Widget[TagSign]
  if not Widget then
    return
  end
  local SplineWidget = Widget.SplineWidget
  SplineWidget:RemoveAllSplinePoint(false)
  local CppMapStatus = self.MapViewMgr.MapView.CppMapStatus
  local PointNum = CppMapStatus.DuctMapPosList:Num()
  if 0 == PointNum then
    return
  end
  for i = 1, PointNum do
    local Pos = CppMapStatus.DuctMapPosList:GetRef(i)
    local Dir = CppMapStatus.DuctMapDirList:GetRef(i)
    if Pos and Dir then
      SplineWidget:AddSplinePoint_CPP(Pos.X, Pos.Y, Dir.X, Dir.Y, false)
    end
  end
  HandleItem.HandleType = Handle_UpdateDuctWidget
  self.HandleQueue:Enqueue(HandleItem)
end

function lt_Common_MUI_MapDuctMgr:UpdateDuctWidget(HandleItem)
  local TagSign = HandleItem.TagSign
  local Widget = self.TagSign2Widget[TagSign]
  if not Widget then
    return
  end
  local SplineWidget = Widget.SplineWidget
  SplineWidget:UpdateSpline()
  HandleItem.HandleType = Handle_AddDuctToMap
  self.HandleQueue:Enqueue(HandleItem)
  local CallbackObj = self.WidgetCreatedCallbackObjectMap[TagSign]
  local Callback = self.WidgetCreatedCallbackMap[TagSign]
  if CallbackObj and Callback then
    Callback(CallbackObj, TagSign, SplineWidget)
  end
end

function lt_Common_MUI_MapDuctMgr:AddDuctToMap(HandleItem)
  local TagSign = HandleItem.TagSign
  local Widget = self.TagSign2Widget[TagSign]
  if not Widget then
    return
  end
  local SplineWidget = Widget.SplineWidget
  self.MapViewMgr.MapView:AddDuctFrameChild(Widget)
  local MapOriginSize = self.MapViewMgr.MapView.MapImageOriginSize
  SPUILib.SetCanvasSlotSize(Widget, MapOriginSize.X, MapOriginSize.Y)
  SPUILib.SetCanvasSlotSize(SplineWidget, MapOriginSize.X, MapOriginSize.Y)
  SPUILib.SetCanvasSlotAnchors(Widget, 0, 0, 0, 0)
  SPUILib.SetCanvasSlotAnchors(SplineWidget, 0, 0, 0, 0)
  self.QueueItemPool:PushObject(HandleItem)
end

function lt_Common_MUI_MapDuctMgr:HandleInitWidget(TagSign, Widget)
  local TagWrap = self.MapSys:GetCacheTagInfoWrap(self.MapViewMgr.MapType, TagSign)
  if not TagWrap then
    return
  end
  local TagInfo = self.MapSys:GetTagInfoByUnique(TagSign)
  if not TagInfo then
    return
  end
  local DuctInstanceID = TagInfo.TagID
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  local OK, SplineData = DuctSystem:GetSplineDataByID(DuctInstanceID)
  if not OK then
    _SP.Logger.LogWarn("lt_Common_MUI_MapDuctMgr:HandleInitWidget SplineData is nil, DuctInstanceID: %d", DuctInstanceID)
    return
  end
  local SplineTransform = SplineData.SplineTransform
  local PointList = SplineData.Position.Points
  local SplineWidget = Widget.SplineWidget
  SplineWidget:RemoveAllSplinePoint(false)
  local CppMapStatus = self.MapViewMgr.MapView.CppMapStatus
  local PixelSizeRate = CppMapStatus.PixelSizeRate
  local Num = PointList:Num()
  for i = 1, Num do
    local Point = PointList:GetRef(i)
    local Position = SplineTransform:TransformPosition(Point.OutVal)
    local TangentWorld = SplineTransform:TransformVector(Point.LeaveTangent)
    local MapOriPosX, MapOriPosY = CppMapStatus:WorldPosToMapOriginPos(Position.X, Position.Y, 0, 0)
    local TangentOriginX = TangentWorld.X / PixelSizeRate
    local TangentOriginY = TangentWorld.Y / PixelSizeRate
    SplineWidget:AddSplinePoint_CPP(MapOriPosX, MapOriPosY, TangentOriginX, TangentOriginY, false)
  end
  SplineWidget.SplineInfo.CustomVertsVCoordScale = 0.11
  SplineWidget:UpdateSpline()
  self.MapViewMgr.MapView:AddMapFrameChild(Widget)
  local MapOriginSize = self.MapViewMgr.MapView.MapImageOriginSize
  SPUILib.SetCanvasSlotSize(Widget, MapOriginSize.X, MapOriginSize.Y)
  SPUILib.SetCanvasSlotSize(SplineWidget, MapOriginSize.X, MapOriginSize.Y)
  SPUILib.SetCanvasSlotAnchors(Widget, 0, 0, 0, 0)
end

return lt_Common_MUI_MapDuctMgr
