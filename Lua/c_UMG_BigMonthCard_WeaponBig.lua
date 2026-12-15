local c_UMG_BigMonthCard_WeaponBig = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local EDragDirection = {
  Left = -1,
  Right = 1,
  None = 0,
  Up = -2,
  Down = 2
}
local ECarouselSource = {
  Timer = 1,
  Drag = 2,
  OnShow = 3
}
local DragDistanceThreshold = 30

function c_UMG_BigMonthCard_WeaponBig:OnInitialize()
  self.UISystem = self:GetSubModuleSystem("System")
  self.CarouselTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CarouselTimer:Bind(self, self.UpdateCarousel, EDragDirection.Right, ECarouselSource.Timer)
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_WeaponBig:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  if self.CarouselTimer then
    self.CarouselTimer:UnBind()
    self.CarouselTimer = nil
  end
end

function c_UMG_BigMonthCard_WeaponBig:OnShow()
  self:ResetCarousel()
  self:UpdateCarousel(0, ECarouselSource.OnShow)
  self:CreateCoreTickHandle()
  self.CarouselTimer:Reset()
  self.CarouselTimer:Start(true, 3)
end

function c_UMG_BigMonthCard_WeaponBig:OnHidden()
  self:ClearCoreTickHandle()
  self.CarouselTimer:Pause()
end

function c_UMG_BigMonthCard_WeaponBig:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    local Material = Widget:GetDynamicMaterial()
    if Material then
      Material:SetTextureParameterValue("BaseColorTexture", Texture)
    end
  end
end

function c_UMG_BigMonthCard_WeaponBig:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  self.OnDragDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.Drag_Switch.OnDrag, self, self.OnDrag)
  self.OnDragStartDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.Drag_Switch.OnStartExecute, self, self.OnDragStart)
  self.OnDragEndDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.Drag_Switch.OnEndExecute, self, self.OnDragEnd)
  if self.UISystem then
    self.OnCarouselPointClickedDeleID = self.UISystem:RegisterCarouselPointClickedDelegate(self, self.OnCarouselPointClicked)
  end
end

function c_UMG_BigMonthCard_WeaponBig:UnRegisterDelegateEvents()
  if self.OnDragDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragDeleID)
    self.OnDragDeleID = nil
  end
  if self.OnDragStartDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragStartDeleID)
    self.OnDragStartDeleID = nil
  end
  if self.OnDragEndDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragEndDeleID)
    self.OnDragEndDeleID = nil
  end
  if self.OnCarouselPointClickedDeleID and self.UISystem then
    self.UISystem:UnRegisterCarouselPointClickedDelegate(self.OnCarouselPointClickedDeleID)
    self.OnCarouselPointClickedDeleID = nil
  end
end

function c_UMG_BigMonthCard_WeaponBig:OnDrag(DelegateID, OffsetX, OffsetY, DragReason)
end

function c_UMG_BigMonthCard_WeaponBig:OnDragStart(DelegateID, OffsetX, OffsetY, DragReason)
  if self.CarouselTimer then
    self.CarouselTimer:Pause()
  end
  self.DragStartScreenPos = {X = OffsetX, Y = OffsetY}
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_WeaponBig OnDragStart: StartPos=(%.2f, %.2f), DragReason=%s", OffsetX, OffsetY, tostring(DragReason))
end

function c_UMG_BigMonthCard_WeaponBig:IsScreenPosInsideWidget(TargetWidget, ScreenX, ScreenY)
  if not TargetWidget then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponBig:IsScreenPosInsideWidget \228\188\160\229\133\165\231\154\132 TargetWidget \228\184\186\231\169\186")
    return false
  end
  local Geometry = TargetWidget:GetCachedGeometry()
  local AbsolutePos = UE.FVector2D()
  AbsolutePos.X = ScreenX
  AbsolutePos.Y = ScreenY
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, AbsolutePos)
  local LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
  local bIsInside = LocalPos.X >= 0 and LocalPos.X <= LocalSize.X and LocalPos.Y >= 0 and LocalPos.Y <= LocalSize.Y
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_WeaponBig IsScreenPosInsideWidget | AbsolutePos=(%.2f, %.2f) | LocalPos=(%.2f, %.2f) | LocalSize=(%.2f, %.2f) | bIsInside=%s", AbsolutePos.X, AbsolutePos.Y, LocalPos.X, LocalPos.Y, LocalSize.X, LocalSize.Y, tostring(bIsInside))
  return bIsInside
end

function c_UMG_BigMonthCard_WeaponBig:GetDragDirection(EndX, EndY)
  if not self.DragStartScreenPos then
    return nil, nil
  end
  local dx, dirX = EndX - self.DragStartScreenPos.X, EDragDirection.None
  local dy, dirY = EndY - self.DragStartScreenPos.Y, EDragDirection.None
  if dx > 0 then
    dirX = EDragDirection.Left
  elseif dx < 0 then
    dirX = EDragDirection.Right
  end
  if dy > 0 then
    dirY = EDragDirection.Down
  elseif dy < 0 then
    dirY = EDragDirection.Up
  end
  return dirX, dirY
end

function c_UMG_BigMonthCard_WeaponBig:OnDragEnd(DelegateID, OffsetX, OffsetY, DragReason)
  local bInWidget = self:IsScreenPosInsideWidget(self.WidgetBP, OffsetX, OffsetY)
  local DirectionX, DirectionY = self:GetDragDirection(OffsetX, OffsetY)
  local DirectionTextX = DirectionX == EDragDirection.Left and "Left" or DirectionX == EDragDirection.Right and "Right" or "None"
  local DirectionTextY = DirectionY == EDragDirection.Up and "Up" or DirectionY == EDragDirection.Down and "Down" or "None"
  local DragDistance = self.DragStartScreenPos and math.abs(OffsetX - self.DragStartScreenPos.X) or 0
  local StartPosX = self.DragStartScreenPos and self.DragStartScreenPos.X or 0
  local StartPosY = self.DragStartScreenPos and self.DragStartScreenPos.Y or 0
  local bCanSwitch = bInWidget and nil ~= DirectionX and DirectionX ~= EDragDirection.None and DragDistance >= DragDistanceThreshold
  local bIsClicked = bInWidget and DirectionX == EDragDirection.None and DirectionY == EDragDirection.None and DragDistance < DragDistanceThreshold
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_WeaponBig OnDragEnd: StartPos=(%.2f, %.2f), EndPos=(%.2f, %.2f), bInWidget=%s, DirectionX=%s, DirectionY=%s, DragDistance=%.2f, Threshold=%s, bCanSwitch=%s, DragReason=%s", StartPosX, StartPosY, OffsetX, OffsetY, tostring(bInWidget), DirectionTextX, DirectionTextY, DragDistance, tostring(DragDistanceThreshold), tostring(bCanSwitch), tostring(DragReason))
  if bCanSwitch then
    self:UpdateCarousel(DirectionX, ECarouselSource.Drag)
  end
  if bIsClicked and self.UISystem then
    self.UISystem:BroadcastCarouselClickedEvent()
  end
  if self.CarouselTimer then
    self.CarouselTimer:Reset()
    self.CarouselTimer:Start(true, 3)
  end
end

function c_UMG_BigMonthCard_WeaponBig:OnCarouselPointClicked(PointIndex)
  if self.UISystem then
    local PreviewMotiveIDList = self.UISystem:GetPreviewMotiveIDList()
    PointIndex = math.max(math.min(PointIndex, #PreviewMotiveIDList), 0)
    if PointIndex > 0 then
      if self.CarouselTimer then
        self.CarouselTimer:Pause()
      end
      local CurrPointIndex = self.UISystem:GetCurrCarouselMotiveIndex()
      local CurrCarouselMotiveID = PreviewMotiveIDList[CurrPointIndex]
      local NextCarouselMotiveID = PreviewMotiveIDList[PointIndex]
      self:_LoadMotiveArtwork(CurrCarouselMotiveID, 1)
      self:_LoadMotiveArtwork(NextCarouselMotiveID, 2)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
      self.UISystem:SetCurrCarouselMotiveIndex(PointIndex)
    end
    if self.CarouselTimer then
      self.CarouselTimer:Reset()
      self.CarouselTimer:Start(true, 3)
    end
  end
end

function c_UMG_BigMonthCard_WeaponBig:CreateCoreTickHandle()
  self:ClearCoreTickHandle()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_BigMonthCard_WeaponBig:ClearCoreTickHandle()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_BigMonthCard_WeaponBig:OnCoreTick(DeltaTime)
  self.CarouselTimer:TickEvent(DeltaTime)
end

function c_UMG_BigMonthCard_WeaponBig:ResetCarousel()
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponBig ResetCarousel UISystem is nil")
    return
  end
  self.UISystem:ResetCurrCarouseMotiveIndex()
end

function c_UMG_BigMonthCard_WeaponBig:UpdateCarousel(Dir, Source)
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponBig UpdateCarousel UISystem is nil")
    return
  end
  local CurrCarouselMotiveIndex = self.UISystem:GetCurrCarouselMotiveIndex()
  local PreviewMotiveIDList = self.UISystem:GetPreviewMotiveIDList()
  local MaxLen = _SP.SPUtil.CountTableNum(PreviewMotiveIDList)
  local ValidCarouselMotiveIndex = CurrCarouselMotiveIndex + (Dir or 0)
  local SourceText = Source == ECarouselSource.Timer and "Timer" or Source == ECarouselSource.Drag and "Drag" or Source == ECarouselSource.OnShow and "OnShow" or "Unknown"
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_WeaponBig UpdateCarousel: Source=%s, Dir=%s, DirValue=%s, CurrIndex=%s, ValidIndex=%s, MaxLen=%s", tostring(SourceText), tostring(Dir), tostring(Dir and tonumber(Dir) or 0), tostring(CurrCarouselMotiveIndex), tostring(ValidCarouselMotiveIndex), tostring(MaxLen))
  if MaxLen < ValidCarouselMotiveIndex then
    ValidCarouselMotiveIndex = 1
  end
  if ValidCarouselMotiveIndex <= 0 then
    ValidCarouselMotiveIndex = MaxLen
  end
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_WeaponBig UpdateCarousel AfterClamp: CurrIndex=%s, ValidIndex=%s", tostring(CurrCarouselMotiveIndex), tostring(ValidCarouselMotiveIndex))
  local CurrCarouselMotiveID = PreviewMotiveIDList[CurrCarouselMotiveIndex]
  local NextCarouselMotiveID = PreviewMotiveIDList[ValidCarouselMotiveIndex]
  self:_LoadMotiveArtwork(CurrCarouselMotiveID, 1)
  self:_LoadMotiveArtwork(NextCarouselMotiveID, 2)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
  self.UISystem:SetCurrCarouselMotiveIndex(ValidCarouselMotiveIndex)
end

function c_UMG_BigMonthCard_WeaponBig:_LoadMotiveArtwork(MotiveID, WidgetIndex)
  if MotiveID then
    local IconLoader = self:GetIconLoader()
    local MotiveArtworkPath = self.UISystem:GetMotiveCarouselIconPath(MotiveID)
    if MotiveArtworkPath and IconLoader then
      IconLoader:LoadIcon(MotiveArtworkPath, self, self.OnLoadIcon, self.WidgetBP[string.format("Img_Weapon_%s", WidgetIndex)])
    end
  end
end

function c_UMG_BigMonthCard_WeaponBig:_OnClickMotiveSurface()
end

return c_UMG_BigMonthCard_WeaponBig
