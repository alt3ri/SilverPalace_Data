local lt_BW_CUI_ZoomMgr = {}

function lt_BW_CUI_ZoomMgr:OnConstruct(TargetWidget, ViewWidget, TargetOriginSize, ZoomCfg)
  self.TargetWidget = TargetWidget
  self.ViewWidget = ViewWidget
  self.TargetOriginSize = TargetOriginSize
  self.ScaleMin = ZoomCfg.ScaleMin
  self.ScaleMax = ZoomCfg.ScaleMax
  self.MinOffset = ZoomCfg.MinOffset
  self.MaxOffset = ZoomCfg.MaxOffset
  self.Alpha = ZoomCfg.Alpha
  self.ScaleRate = ZoomCfg.ScaleRate
  self.MoveRate = ZoomCfg.MoveRate
  self.InterpTime = ZoomCfg.InterpTime or 0.3
  self.CanDrag = false
  self.Offset = UE.FVector2D(0, 0)
  self.ScaleValue = self:CalculateValueFromAlpha(self.Alpha)
  self.CurTargetWidgetSize = TargetOriginSize * self.ScaleValue
  self.bNeedRefresh = true
  self.ZeroVector = UE.FVector2D(0, 0)
  self.OldViewWidgetSize = UE.FVector2D(0, 0)
  self.TickTargetPosition = self.ZeroVector
  self.TargetWidget:SetRenderTransformPivot(self.ZeroVector)
  self.MoveTween = nil
end

function lt_BW_CUI_ZoomMgr:SetAlphaAtLocation(Alpha, Location)
  self.bNeedRefresh = true
  local OldScale = self.ScaleValue
  self.Alpha = Alpha
  self.ScaleValue = self:CalculateValueFromAlpha(self.Alpha)
  local NewScale = self.ScaleValue
  if NewScale == OldScale then
    return
  end
  local MinOffset = self.MinOffset
  local WidgetSize = self:GetViewWidgetSize()
  local NewTargetSize = self.TargetOriginSize * NewScale
  local WidgetRatio = WidgetSize / NewTargetSize
  local MaxOffset = self.MaxOffset - WidgetRatio
  local ClampFunc = UE.UKismetMathLibrary.FClamp
  self.Offset.X = ClampFunc(self.Offset.X + Location.X * (1 / OldScale - 1 / NewScale), MinOffset.X, MaxOffset.X)
  self.Offset.Y = ClampFunc(self.Offset.Y + Location.Y * (1 / OldScale - 1 / NewScale), MinOffset.Y, MaxOffset.Y)
end

function lt_BW_CUI_ZoomMgr:CalculateValueFromAlpha(Alpha)
  return self.ScaleMin + (self.ScaleMax - self.ScaleMin) * Alpha
end

function lt_BW_CUI_ZoomMgr:DoZoomInOut(Delta, Location)
  self.bNeedRefresh = true
  local OldAlpha = self.Alpha
  local DeltaAlpha = Delta * self.ScaleRate
  local Alpha = UE.UKismetMathLibrary.FClamp(OldAlpha + DeltaAlpha, 0, 1)
  self:SetAlphaAtLocation(Alpha, Location)
end

function lt_BW_CUI_ZoomMgr:DoMove(Delta, bUseInterp, InterpTime)
  if bUseInterp and self:IsInTween() then
    return
  end
  local MoveDelta = -Delta * self.MoveRate
  if bUseInterp then
    self:CreateMoveTween(InterpTime, UE.FVector2D(0, 0), MoveDelta, self, self.OnMoveDeltaTweenUpdate)
  else
    self:UpdateOffset(MoveDelta)
  end
end

function lt_BW_CUI_ZoomMgr:UpdateOffset(MoveDelta)
  self.bNeedRefresh = true
  if nil == MoveDelta then
    MoveDelta = self.ZeroVector
  end
  local WidgetSize = self:GetViewWidgetSize()
  self:ClampOffset(self.Offset, WidgetSize, MoveDelta)
end

function lt_BW_CUI_ZoomMgr:ClampOffset(Offset, ViewSize, MoveDelta)
  self.bNeedRefresh = true
  local WidgetSize = ViewSize
  local CurTargetSize = self:GetTargetWidgetSize()
  local WidgetRatio = WidgetSize / CurTargetSize
  local MaxOffset = self.MaxOffset - WidgetRatio
  local MinOffset = self.MinOffset * WidgetRatio
  local ClampFunc = UE.UKismetMathLibrary.FClamp
  Offset.X = ClampFunc(Offset.X + MoveDelta.X, MinOffset.X, MaxOffset.X)
  Offset.Y = ClampFunc(Offset.Y + MoveDelta.Y, MinOffset.Y, MaxOffset.Y)
end

function lt_BW_CUI_ZoomMgr:GetViewWidgetSize()
  local Geometry = self.ViewWidget:GetTickSpaceGeometry()
  local LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
  return LocalSize
end

function lt_BW_CUI_ZoomMgr:GetTargetWidgetSize()
  return self.CurTargetWidgetSize
end

function lt_BW_CUI_ZoomMgr:ArrangeBackground()
  local LocalSize = self.TargetOriginSize
  local NewMinScale = (self.ZeroVector - self.Offset) * self.ScaleValue
  local NewPosition = LocalSize * NewMinScale
  local NewSize = LocalSize * self.ScaleValue
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.TargetWidget)
  Slot:SetPosition(NewPosition)
  local SizeScale = NewSize / LocalSize
  self.TargetWidget:SetRenderScale(SizeScale)
  self.CurTargetWidgetSize = NewSize
end

function lt_BW_CUI_ZoomMgr:IsInTween()
  return self.MoveTween ~= nil
end

function lt_BW_CUI_ZoomMgr:SetOffsetByCenterPos(TargetPos, ViewSize, ViewCenterPos, bUseInterp, InterpTime)
  if bUseInterp and self:IsInTween() then
    return
  end
  local Offset = self:GetPosOffsetRatio(TargetPos)
  Offset = Offset - ViewCenterPos / self.TargetOriginSize / self.ScaleValue
  self:ClampOffset(Offset, ViewSize, self.ZeroVector)
  if bUseInterp then
    self:CreateMoveTween(InterpTime or self.InterpTime, self.Offset, Offset, self, self.OnMoveTweenUpdate)
  else
    self:SetOffset(Offset)
  end
end

function lt_BW_CUI_ZoomMgr:SetOffsetByTargetWidght(TargetWidget_BP, bUseInterp, InterpTime)
  if TargetWidget_BP then
    self.TargetWidget_BP = TargetWidget_BP
  end
  if not self.TargetWidget_BP then
    return
  end
  local TargetGeometry = self.TargetWidget_BP:GetCachedGeometry()
  local TargetWidgetPos = UE.USlateBlueprintLibrary.LocalToAbsolute(TargetGeometry, self.ZeroVector)
  local TargetWidgetSize = UE.USlateBlueprintLibrary.GetLocalSize(TargetGeometry)
  local Geometry = self.TargetWidget:GetTickSpaceGeometry()
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TargetWidgetPos)
  local LocalPosition = LocalPos + TargetWidgetSize / 2
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  local ViewSize = ViewportSize / ViewportScale
  local ViewPos = ViewSize / 2
  print("TargetWidgetPos", TargetWidgetPos.X, TargetWidgetPos.Y, "LocalPos", LocalPos.X, LocalPos.Y)
  local distanceX = self.TickTargetPosition.X - LocalPosition.X
  local distanceY = self.TickTargetPosition.Y - LocalPosition.Y
  if distanceX * distanceX + distanceY * distanceY < 1 then
    self.TargetWidget_BP = nil
    self.TickTargetPosition = self.ZeroVector
    return
  else
    self.TickTargetPosition = LocalPosition
  end
  self:ExitMoveTween()
  self:SetOffsetByCenterPos(LocalPosition, ViewSize, ViewPos, bUseInterp, InterpTime)
end

function lt_BW_CUI_ZoomMgr:SetOffsetByTargetWidghtByLocalPos(TargetWidget_BP, WidgetPos, bUseInterp, InterpTime)
  if TargetWidget_BP then
    self.TargetWidget_BP = TargetWidget_BP
  end
  if not self.TargetWidget_BP then
    return
  end
  local TargetGeometry = self.TargetWidget_BP:GetCachedGeometry()
  WidgetPos.Y = WidgetPos.Y + 0.5 * self.TargetOriginSize.Y
  local TargetWidgetSize = UE.USlateBlueprintLibrary.GetLocalSize(TargetGeometry)
  local LocalPosition = WidgetPos + TargetWidgetSize / 2
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  local ViewSize = ViewportSize / ViewportScale
  local ViewPos = ViewSize / 2
  local distanceX = self.TickTargetPosition.X - LocalPosition.X
  local distanceY = self.TickTargetPosition.Y - LocalPosition.Y
  if distanceX * distanceX + distanceY * distanceY < 1 then
    self.TargetWidget_BP = nil
    self.TickTargetPosition = self.ZeroVector
    return
  else
    self.TickTargetPosition = LocalPosition
  end
  self:ExitMoveTween()
  self:SetOffsetByCenterPos(LocalPosition, ViewSize, ViewPos, bUseInterp, InterpTime)
end

function lt_BW_CUI_ZoomMgr:GetPosOffsetRatio(TargetPos)
  local TargetSize = self:GetTargetWidgetSize()
  if 0 == TargetSize.X then
    return UE.FVector2D(0, 0)
  end
  return TargetPos / TargetSize * self.ScaleValue
end

function lt_BW_CUI_ZoomMgr:OnTick(DeltaTime)
  if self.MoveTween then
    self.MoveTween:TickAction(DeltaTime)
  end
  local bRefreshed = false
  self:CheckViewWidgetSize()
  if self.bNeedRefresh then
    self:ArrangeBackground()
    self.bNeedRefresh = false
    bRefreshed = true
  end
  return bRefreshed
end

function lt_BW_CUI_ZoomMgr:CheckViewWidgetSize()
  local WidgetSize = self:GetViewWidgetSize()
  if UE.UKismetMathLibrary.IsNearlyZero2D(WidgetSize - self.OldViewWidgetSize) then
    self.bNeedRefresh = self.bNeedRefresh or false
  else
    self.bNeedRefresh = true
  end
  self.OldViewWidgetSize = WidgetSize
end

function lt_BW_CUI_ZoomMgr:CreateMoveTween(InterpTime, StartValue, EndValue, LuaObject, Callback)
  self.MoveTween = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MapUI_TweenAction").New(InterpTime, StartValue, EndValue, LuaObject, Callback)
end

function lt_BW_CUI_ZoomMgr:OnMoveTweenUpdate(Alpha, CurValue)
  self:SetOffset(CurValue)
  if 1 == Alpha then
    self:ExitMoveTween()
    self:SetOffsetByTargetWidght(nil, true)
  end
end

function lt_BW_CUI_ZoomMgr:OnMoveDeltaTweenUpdate(Alpha, CurValue)
  self:UpdateOffset(CurValue)
  if 1 == Alpha then
    self:ExitMoveTween()
  end
end

function lt_BW_CUI_ZoomMgr:ExitMoveTween()
  self.MoveTween = nil
end

function lt_BW_CUI_ZoomMgr:SetOffset(Offset)
  self.Offset = Offset
  self.bNeedRefresh = true
end

function lt_BW_CUI_ZoomMgr:SetOffsetByMultipleLineEndPoints(EndPointWidgetList, bUseInterp, InterpTime)
  if not EndPointWidgetList or 0 == #EndPointWidgetList then
    return
  end
  if bUseInterp and self:IsInTween() then
    return
  end
  local LocalPositionList = {}
  local ValidCount = 0
  for _, EndPointWidget in ipairs(EndPointWidgetList) do
    if EndPointWidget then
      local TargetGeometry = EndPointWidget:GetCachedGeometry()
      local TargetWidgetPos = UE.USlateBlueprintLibrary.LocalToAbsolute(TargetGeometry, self.ZeroVector)
      local TargetWidgetSize = UE.USlateBlueprintLibrary.GetLocalSize(TargetGeometry)
      local Geometry = self.TargetWidget:GetTickSpaceGeometry()
      local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TargetWidgetPos)
      local LocalPosition = LocalPos + TargetWidgetSize / 2
      ValidCount = ValidCount + 1
      LocalPositionList[ValidCount] = LocalPosition
    end
  end
  if 0 == ValidCount then
    return
  end
  local SumX = 0
  local SumY = 0
  for _, LocalPos in ipairs(LocalPositionList) do
    SumX = SumX + LocalPos.X
    SumY = SumY + LocalPos.Y
  end
  local AverageLocalPosition = UE.FVector2D(SumX / ValidCount, SumY / ValidCount)
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  local ViewSize = ViewportSize / ViewportScale
  local ViewPos = ViewSize / 2
  self:ExitMoveTween()
  self:SetOffsetByCenterPos(AverageLocalPosition, ViewSize, ViewPos, bUseInterp, InterpTime)
end

return lt_BW_CUI_ZoomMgr
