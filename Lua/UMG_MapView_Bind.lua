local UMG_MapView = UnLua.Class()
local FloatClamp = _SP.BaseTypeUtil.FloatClamp
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local ZoomTweenType = 1
local OffsetTweenType = 2
local SPUILib = UE.USPUIFunctionLibrary
local TweenActionClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MUI_Tween")
local TempX, TempY, ScaleX, ScaleY, TempCenterX, TempCenterY, TempWidgetSizeX, TempWidgetSizeY

function UMG_MapView:Initialize(Initializer)
  self.ZeroVector = UE.FVector2D(0, 0)
  self.Offset = UE.FVector2D(0, 0)
  self.ImageWidgets = {}
  self.MaskWidgets = {}
  self.MapStatus = nil
  self.CanDrag = false
  self.bNeedRefresh = true
  self.OldUserWidgetSize = UE.FVector2D(0, 0)
  self.bInit = false
  self.MaxAlpha = 1
  self.CustomMaxAlpha = nil
  self.TweenActionCache = nil
  self.TweenAction = TweenActionClass.New()
end

function UMG_MapView:PreConstruct(IsDesignTime)
end

function UMG_MapView:Construct()
  self.MapFrame:SetRenderTransformPivot(self.ZeroVector)
  self:InitTempMembers()
end

function UMG_MapView:Destruct()
  self:ExitTween()
end

function UMG_MapView:InitTempMembers()
  self.TempCenterPos = UE.FVector2D(0, 0)
  self.TempTargetPos = UE.FVector2D(0, 0)
end

function UMG_MapView:InitMap(MapID, MapType, MapConfig, MapViewMgr)
  self.bInit = true
  self.MapViewMgr = MapViewMgr
  self.MapType = MapType
  self.MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
  self.MapStatus = self.MapSys:GetMapStatus(MapType)
  if not self.MapStatus then
    self.MapStatus = self.MapSys:CreateMapStatus(MapID, MapType, MapConfig)
  end
  self.CppMapStatus = self.MapStatus.CppMapStatus
  self.MapImageOriginSize = self.CppMapStatus.MapImageOriginSize
  self.TileSize = UE.FVector2D(MapConfig.TileSize.x, MapConfig.TileSize.y)
  self.MapImagePath = MapConfig.MapImagePath
  self.CppMapStatus:SetScaleValueByAlpha(self.CppMapStatus.Alpha)
  self.MoveRate = self.MapSys.MoveRate
  self.ScaleRate = self.MapSys.ScaleRate
  self.LongAxisRatio = self.MapSys.LongAxisRatio
  self.MinorAxisRatio = self.MapSys.MinorAxisRatio
  self.RectLengthRatio = self.MapSys.RectLengthRatio
  self.RectWidthRatio = self.MapSys.RectWidthRatio
  self.InterpTime = self.MapSys.InterpTime
  self.SPMapView:SetTileSize(math.floor(self.TileSize.X), math.floor(self.TileSize.Y))
  self.SPMapView:SetMapSize(self.MapImageOriginSize.X, self.MapImageOriginSize.Y)
  SPUILib.SetCanvasSlotSize(self.MapFrame, self.MapImageOriginSize.X, self.MapImageOriginSize.Y)
  SPUILib.SetCanvasSlotSize(self.DuctFrame, self.MapImageOriginSize.X, self.MapImageOriginSize.Y)
  SPUILib.SetCanvasSlotSize(self.SPMapView, self.MapImageOriginSize.X, self.MapImageOriginSize.Y)
  SPUILib.SetWidgetPixelSnapping(self.MapFrame, false)
  self:UpdateOffset()
  return self.MapStatus
end

function UMG_MapView:OnLoadImage(Texture, WidgetID)
  if not Texture then
    return
  end
  local TileWidget = self.ImageWidgets[WidgetID]
  TileWidget.Image:SetBrushFromTexture(Texture, false)
end

function UMG_MapView:AddMapFrameChild(Widget)
  self.DuctFrame:AddChild(Widget)
end

function UMG_MapView:AddDuctFrameChild(Widget)
  self.DuctFrame:AddTagChildWidget(Widget)
end

function UMG_MapView:RemoveDuctFrameChild(Widget)
  self.DuctFrame:RemoveTagChildWidget(Widget)
end

function UMG_MapView:GetCurUserWidgetSize()
  if self.MapWidgetSize then
    return self.MapWidgetSize.X, self.MapWidgetSize.Y
  end
  return SPUILib.GetGeometrySize(self.Frame, 0, 0)
end

function UMG_MapView:GetCurWidgetCenterPos()
  if self.MapCenterPos then
    return self.MapCenterPos.X, self.MapCenterPos.Y
  end
  local WidgetSizeX, WidgetSizeY = self:GetCurUserWidgetSize()
  return WidgetSizeX * 0.5, WidgetSizeY * 0.5
end

function UMG_MapView:SetSpecifyMapWidgetSize(MapWidgetSize)
  self.MapWidgetSize = MapWidgetSize
  self.MapCenterPos = self.MapWidgetSize * 0.5
  self.CppMapStatus:SetMapWidgetSize(MapWidgetSize.X, MapWidgetSize.Y)
end

function UMG_MapView:DoZoomInOut(Delta, Location)
  if self:IsInTween() then
    return
  end
  self.bNeedRefresh = true
  local DeltaAlpha = Delta * self.ScaleRate
  local Alpha = FloatClamp(self.CppMapStatus.Alpha + DeltaAlpha, 0, self:GetMaxAlpha())
  self:SetAlphaAtLocation(Alpha, Location)
end

function UMG_MapView:ForceStopTween()
  self.TweenAction:StopAndResetTween()
  self.TweenActionCache = nil
end

function UMG_MapView:SetAlphaAtLocation(Alpha, Location, InterpTime, bCacheInterp)
  if self:IsInTween() then
    if bCacheInterp then
      self.TweenActionCache = {
        TweenType = ZoomTweenType,
        Alpha = Alpha,
        Location = Location,
        Time = InterpTime
      }
    end
    return
  end
  self.bNeedRefresh = true
  Alpha = FloatClamp(Alpha, 0, self:GetMaxAlpha())
  if nil ~= InterpTime and InterpTime > 0 then
    self:EnterZoomTween(InterpTime, self.CppMapStatus.Alpha, Alpha, Location)
  else
    self:InternalSetAlphaAtLocation(Alpha, Location)
  end
end

function UMG_MapView:InternalSetAlphaAtLocation(Alpha, Location)
  self.bNeedRefresh = true
  self.CppMapStatus:SetAlphaAtLocation(Alpha, Location.X, Location.Y)
end

function UMG_MapView:TickRefresh(InDeltaTime)
  if not self.bInit then
    return false
  end
  if self.TweenAction:IsInTween() then
    self.TweenAction:TickTween(InDeltaTime)
  end
  local bRefreshed = false
  self:CheckUserWidgetSize()
  if self.bNeedRefresh then
    self:UpdateOffset()
    self.bNeedRefresh = false
    bRefreshed = true
  end
  return bRefreshed
end

function UMG_MapView:DoMove(Delta)
  if self:IsInTween() then
    return
  end
  local MoveDelta = -Delta / math.max(self.CppMapStatus.ScaleValue, 0.01)
  self:UpdateOffset(MoveDelta)
end

function UMG_MapView:UpdateOffset(MoveDelta)
  self.bNeedRefresh = true
  if nil == MoveDelta then
    MoveDelta = self.ZeroVector
  end
  local WidgetSizeX, WidgetSizeY = self:GetCurUserWidgetSize()
  TempX, TempY = self.CppMapStatus:ClampOffset(self.CppMapStatus.Offset.X, self.CppMapStatus.Offset.Y, WidgetSizeX, WidgetSizeY, MoveDelta.X, MoveDelta.Y, 0, 0)
  self:SetOffset(TempX, TempY)
end

function UMG_MapView:IsNeedRefresh()
  return self.bNeedRefresh
end

function UMG_MapView:CheckUserWidgetSize()
  local WidgetSizeX, WidgetSizeY = self:GetCurUserWidgetSize()
  if WidgetSizeX == self.OldUserWidgetSize.X and WidgetSizeY == self.OldUserWidgetSize.Y then
    self.bNeedRefresh = self.bNeedRefresh or false
  else
    self.bNeedRefresh = true
  end
  self.OldUserWidgetSize.X = WidgetSizeX
  self.OldUserWidgetSize.Y = WidgetSizeY
end

function UMG_MapView:ArrangeBackground()
  TempX, TempY, ScaleX, ScaleY = self.CppMapStatus:CalcArrangeBackgroundParam(0, 0, 0, 0)
  SPUILib.SetCanvasSlotPosition(self.MapFrame, TempX, TempY)
  SPUILib.SetRenderScale(self.MapFrame, ScaleX, ScaleY)
  self:ArrangeMask(TempX, TempY, ScaleX, ScaleY)
end

function UMG_MapView:ArrangeMask(PosX, PosY, MaskScaleX, MaskScaleY)
  for _, MaskWidget in pairs(self.MaskWidgets) do
    SPUILib.SetCanvasSlotPosition(MaskWidget, PosX, PosY)
    SPUILib.SetRenderScale(MaskWidget, MaskScaleX, MaskScaleY)
    SPUILib.SetWidgetVisibility(MaskWidget, UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function UMG_MapView:SetOffsetByCenterPos(TagWorldPos, ViewSize, ViewCenterPos, bUseInterp, bNoClamp)
  if self.MapType == BigMapEnum and self:IsInTween() then
    return
  end
  TempX, TempY = self.CppMapStatus:CalcOffsetMoveToViewPos(TagWorldPos.X, TagWorldPos.Y, ViewCenterPos.X, ViewCenterPos.Y, 0, 0)
  if nil == bNoClamp or false == bNoClamp then
    TempX, TempY = self.CppMapStatus:ClampOffset(TempX, TempY, ViewSize.X, ViewSize.Y, 0, 0, 0, 0)
  end
  if bUseInterp then
    local NearX, NearY = self.CppMapStatus:GetNearPointToTarget(self.CppMapStatus.Offset.X, self.CppMapStatus.Offset.Y, TempX, TempY, 100, 0, 0)
    self:EnterOffsetTween(NearX, NearY, TempX, TempY)
  else
    self:SetOffset(TempX, TempY)
  end
end

function UMG_MapView:EnterOffsetTween(StartX, StartY, EndX, EndY)
  self:ExitTween()
  self.TweenAction:BindUpdateCallback(self, self.OnOffsetTweenStep)
  self.TweenAction:AddAction(1, StartX, EndX)
  self.TweenAction:AddAction(2, StartY, EndY)
  self.TweenAction:StartTween(self.InterpTime)
end

function UMG_MapView:EnterZoomTween(InterpTime, StartValue, EndValue, ...)
  self:ExitTween()
  self.TweenAction:BindUpdateCallback(self, self.OnZoomTweenStep, ...)
  self.TweenAction:AddAction(1, StartValue, EndValue)
  self.TweenAction:StartTween(InterpTime)
end

function UMG_MapView:ExitTween()
  self.TweenAction:StopAndResetTween()
  self.UpdateZoomTweenLocationLuaObj = nil
  self.UpdateZoomTweenLocationCallback = nil
end

function UMG_MapView:IsInTween()
  return self.TweenAction:IsInTween()
end

function UMG_MapView:RegisterUpdateZoomTweenLocation(LuaObj, Callback)
  if not self.TweenAction:IsInTween() then
    return
  end
  self.UpdateZoomTweenLocationLuaObj = LuaObj
  self.UpdateZoomTweenLocationCallback = Callback
end

function UMG_MapView:OnOffsetTweenStep(Alpha)
  local CurX = self.TweenAction:GetActionCurValue(1)
  local CurY = self.TweenAction:GetActionCurValue(2)
  self:SetOffset(CurX, CurY)
  if 1 == Alpha then
    self:HandleTweenCache()
  end
end

function UMG_MapView:OnZoomTweenStep(Alpha, Location)
  if self.UpdateZoomTweenLocationCallback then
    Location = self.UpdateZoomTweenLocationCallback(self.UpdateZoomTweenLocationLuaObj)
    _SP.Logger.LogWithGFrameNumber("OnZoomTweenStep UpdateZoomTweenLocationCallback Location: %s", tostring(Location))
  end
  if 1 == Alpha then
    self:HandleTweenCache()
    self.UpdateZoomTweenLocationLuaObj = nil
    self.UpdateZoomTweenLocationCallback = nil
  end
  local CurValue = self.TweenAction:GetActionCurValue(1)
  self:InternalSetAlphaAtLocation(CurValue, Location)
end

function UMG_MapView:HandleTweenCache()
  if not self.TweenActionCache then
    return
  end
  if self.TweenActionCache.TweenType == ZoomTweenType then
    self:EnterZoomTween(self.TweenActionCache.Time, self.CppMapStatus.Alpha, self.TweenActionCache.Alpha, self.TweenActionCache.Location)
  elseif self.TweenActionCache.TweenType == OffsetTweenType then
    self:EnterOffsetTween(self.TweenActionCache.Offset.X, self.TweenAction.Offset.Y, self.TweenActionCache.Location.X, self.TweenActionCache.Location.Y)
  end
  self.TweenActionCache = nil
end

function UMG_MapView:SetOffset(OffsetX, OffsetY)
  self.CppMapStatus:SetOffset(OffsetX, OffsetY)
  self.bNeedRefresh = true
end

function UMG_MapView:SetAlpha(Alpha)
  self.CppMapStatus:SetAlpha(Alpha)
  self.CppMapStatus:SetScaleValueByAlpha(Alpha)
  self.bNeedRefresh = true
end

function UMG_MapView:AddMaskWidget(MaskWidget)
  if _SP.FindValueKeyInTbl(self.MaskWidgets, MaskWidget) ~= nil then
    return
  end
  MaskWidget:SetRenderTransformPivot(self.ZeroVector)
  MaskWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(MaskWidget.Panel_Icon)
  Slot:SetSize(self.MapImageOriginSize)
  local WidgetSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(MaskWidget)
  WidgetSlot:SetSize(self.MapImageOriginSize)
  self.MaskWidgets[#self.MaskWidgets + 1] = MaskWidget
  self.bNeedRefresh = true
end

function UMG_MapView:RemoveMaskWidget(MaskWidget)
  self.Frame:RemoveChild(MaskWidget)
  for i = 1, #self.MaskWidgets do
    if self.MaskWidgets[i] == MaskWidget then
      table.remove(self.MaskWidgets, i)
      break
    end
  end
end

function UMG_MapView:WorldPosToMapLocation(WorldPos)
  TempX, TempY = self.CppMapStatus:WorldPosToMapLocation(WorldPos.X, WorldPos.Y, 0, 0)
  return UE.FVector2D(TempX, TempY)
end

function UMG_MapView:WidgetPosToMapLocation(WidgetPos)
  TempX, TempY = self.CppMapStatus:WidgetPosToMapLocation(WidgetPos.X, WidgetPos.Y, 0, 0)
  return UE.FVector2D(TempX, TempY)
end

function UMG_MapView:CalcEllipseIndicator(TagWorldPosX, TagWorldPosY)
  TempX, TempY = self.MapStatus:PosWorldToMap(TagWorldPosX, TagWorldPosY)
  TempCenterX, TempCenterY = self:GetCurWidgetCenterPos()
  TempWidgetSizeX, TempWidgetSizeY = self:GetCurUserWidgetSize()
  local bInEllipse, TargetX, TargetY, TargetAngle = self.MapSys.CppMapSystem.CalcEllipseIndicator_CPP(TempX, TempY, TempCenterX, TempCenterY, TempWidgetSizeX, TempWidgetSizeY, self.LongAxisRatio, self.MinorAxisRatio)
  return bInEllipse, TargetAngle, TargetX, TargetY
end

function UMG_MapView:CalcRectIndicator(TagWorldPosX, TagWorldPosY)
  TempX, TempY = self.MapStatus:PosWorldToMap(TagWorldPosX, TagWorldPosY)
  TempCenterX, TempCenterY = self:GetCurWidgetCenterPos()
  TempWidgetSizeX, TempWidgetSizeY = self:GetCurUserWidgetSize()
  local bInRect, TargetX, TargetY, TargetAngle = self.MapSys.CppMapSystem.CalcRectIndicator(TempX, TempY, TempCenterX, TempCenterY, TempWidgetSizeX, TempWidgetSizeY, self.RectLengthRatio, self.RectWidthRatio, 0, 0, 0, 0)
  return bInRect, TargetX, TargetY, TargetAngle
end

function UMG_MapView:MapLocationToMapPos(MapLocX, MapLocY)
  TempX = self.MapImageOriginSize.X * MapLocX
  TempY = self.MapImageOriginSize.Y * MapLocY
  return TempX, TempY
end

function UMG_MapView:GetAlpha()
  return self.CppMapStatus.Alpha
end

function UMG_MapView:GetScaleValue()
  return self.CppMapStatus.ScaleValue
end

function UMG_MapView:GetPixelSizeRate()
  return self.CppMapStatus.PixelSizeRate
end

function UMG_MapView:SetCustomMaxAlpha(MaxAlpha)
  self.CustomMaxAlpha = MaxAlpha
end

function UMG_MapView:GetMaxAlpha()
  if self.CustomMaxAlpha ~= nil then
    return self.CustomMaxAlpha
  end
  return self.MaxAlpha
end

function UMG_MapView:SetDefaultBgOpacity(Opacity)
  self.Bg:SetOpacity(Opacity)
end

return UMG_MapView
