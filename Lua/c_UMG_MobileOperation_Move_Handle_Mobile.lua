local c_UMG_MobileOperation_Move_Handle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MobileOperation_Move_Handle:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Direction_Run_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Direction_Run_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_DirectionBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_DirectionBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Touch_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Touch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Touch_Small_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Image_Touch_RenderOpacity = 0.4
  self.WidgetBinding.Img_DirectionBg_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Direction_Run_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Img_DirectionBg_SetRenderTransformAngle = 0
  self.WidgetBinding.Direction_Run_SetRenderTransformAngle = 0
  self:SetWidgetLuaBindingValue("Overlay_Touch_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_Touch_Small_Visibility", UE.ESlateVisibility.Hidden)
  self.CurCenterAbsolutePos = UE.FVector2D(0, 0)
  self.CurTouchAbsolutePos = UE.FVector2D(0, 0)
  if self.WidgetBP.OnTouchStart and self.WidgetBP.OnTouchMove and self.WidgetBP.OnTouchEnd then
    self.OnTouchedStartHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchStart, self, self.OnTouchedStart)
    self.OnTouchedMoveHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchMove, self, self.OnTouchedMove)
    self.OnTouchedEndHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchEnd, self, self.OnTouchedEnd)
  end
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.TouchImagePos = UE.FVector2D(0, 0)
  self.bInitWidgetData = false
  self.TouchRadius_Absolute = 200
  self.TouchRadius_Local = 200
  self.HandleRadians = 0
  self.TouchRadius_Small_Absolute = 200
  self.TouchRadius_Small_Local = 200
  self.CurTouchRadius_Absolute = 100
  self.CurTouchRadius_Local = 100
  self.ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  self.Overlay_Main_LeftBottomPos_Absolute = UE.FVector2D(0, 0)
  self.BaseCenterAbsolutePos = UE.FVector2D(0, 0)
  self.Area1StartPos_Absolute = UE.FVector2D(0, 0)
  self.Area1EndPos_Absolute = UE.FVector2D(0, 0)
  self.Area3StartPos_Absolute = UE.FVector2D(0, 0)
  self.Area3EndPos_Absolute = UE.FVector2D(0, 0)
  self.bIsDynamicHandle = false
  self:OnGameSettingChanged({
    [_SP.DataManager.DataEnumTypeConfig.ESettingID.MobileMoveJoyStickType] = true
  })
  self.OnGameSettingChangedHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnGameSettingChanged)
end

function c_UMG_MobileOperation_Move_Handle:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedStartHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedMoveHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedEndHandle)
  if self.OnGameSettingChangedHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.OnGameSettingChangedHandle)
    self.OnGameSettingChangedHandle = nil
  end
end

function c_UMG_MobileOperation_Move_Handle:OnShow()
end

function c_UMG_MobileOperation_Move_Handle:OnHidden()
  self:SetHandleAngle(0)
end

local TouchPos = UE.FVector2D(0, 0)

function c_UMG_MobileOperation_Move_Handle:OnTouchedStart(DelegateID)
  self.CurTouchAbsolutePos = self.WidgetBP.CurTouchPos
  self:InitWidgetData()
  self:CalculateHandleCenterPos(self.CurTouchAbsolutePos)
  self:UpdateHandleAngle()
  self:UpdateTouchPos()
  self.WidgetBinding.Image_Touch_RenderOpacity = 0.7
end

function c_UMG_MobileOperation_Move_Handle:OnTouchedMove(DelegateID)
  self.CurTouchAbsolutePos = self.WidgetBP.CurTouchPos
  self:UpdateHandleAngle()
  self.WidgetBinding.Img_DirectionBg_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:UpdateTouchPos()
end

function c_UMG_MobileOperation_Move_Handle:OnTouchedEnd(DelegateID)
  self:SetHandleAngle(0)
  self:ResetView()
end

function c_UMG_MobileOperation_Move_Handle:UpdateHandleAngle()
  local HandleAngle = 0
  if self.CurTouchAbsolutePos then
    local Dir = self.CurTouchAbsolutePos - self.CurCenterAbsolutePos
    local AngleInRadians = UE.UKismetMathLibrary.Atan2(-Dir.Y, Dir.X)
    HandleAngle = 90 - UE.UKismetMathLibrary.RadiansToDegrees(AngleInRadians)
    self.HandleRadians = AngleInRadians
  end
  self:SetHandleAngle(HandleAngle)
end

local TempZeroVector2D = UE.FVector2D(0, 0)

function c_UMG_MobileOperation_Move_Handle:InitWidgetData()
  if self.bInitWidgetData then
    return
  end
  if not (self.WidgetBP.Center and self.WidgetBP.Img_Bg) or not self.WidgetBP.Img_Bg_Small_Fake then
    return
  end
  local Center_CachedGeometry = self.WidgetBP.Center:GetCachedGeometry()
  local Img_Bg_CachedGeometry = self.WidgetBP.Img_Bg:GetCachedGeometry()
  local Img_Bg_Small_CachedGeometry = self.WidgetBP.Img_Bg_Small_Fake:GetCachedGeometry()
  if not (Center_CachedGeometry and Img_Bg_CachedGeometry) or not Img_Bg_Small_CachedGeometry then
    return
  end
  self.BaseCenterAbsolutePos = UE.USlateBlueprintLibrary.LocalToAbsolute(Center_CachedGeometry, TempZeroVector2D)
  local Img_Bg_Size = UE.USlateBlueprintLibrary.GetAbsoluteSize(Img_Bg_CachedGeometry)
  local Img_Bg_LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(Img_Bg_CachedGeometry)
  local Img_Bg_Small_Size = UE.USlateBlueprintLibrary.GetAbsoluteSize(Img_Bg_Small_CachedGeometry)
  local Img_Bg_Small_LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(Img_Bg_Small_CachedGeometry)
  self.TouchRadius_Absolute = Img_Bg_Size.X / 2
  self.TouchRadius_Local = Img_Bg_LocalSize.X / 2
  self.TouchRadius_Small_Absolute = Img_Bg_Small_Size.X / 2
  self.TouchRadius_Small_Local = Img_Bg_Small_LocalSize.X / 2
  if self.WidgetBP.Overlay_Main then
    local Overlay_Main_CachedGeometry = self.WidgetBP.Overlay_Main:GetCachedGeometry()
    if Overlay_Main_CachedGeometry then
      local Overlay_MainPos_Absolute = UE.USlateBlueprintLibrary.LocalToAbsolute(Overlay_Main_CachedGeometry, TempZeroVector2D)
      local Overlay_Main_AbsoluteSize = UE.USlateBlueprintLibrary.GetAbsoluteSize(Overlay_Main_CachedGeometry)
      self.Overlay_Main_LeftBottomPos_Absolute.X = Overlay_MainPos_Absolute.X
      self.Overlay_Main_LeftBottomPos_Absolute.Y = Overlay_MainPos_Absolute.Y + Overlay_Main_AbsoluteSize.Y
    else
      _SP.Logger.LogWarn("c_UMG_MobileOperation_Move_Handle:InitWidgetData() Overlay_Main_CachedGeometry is nil")
    end
  end
  if self.WidgetBP.SizeBox_Area1 then
    local Area1_CachedGeometry = self.WidgetBP.SizeBox_Area1:GetCachedGeometry()
    if Area1_CachedGeometry then
      self.Area1StartPos_Absolute = UE.USlateBlueprintLibrary.LocalToAbsolute(Area1_CachedGeometry, TempZeroVector2D)
      local Area1_AbsoluteSize = UE.USlateBlueprintLibrary.GetAbsoluteSize(Area1_CachedGeometry)
      self.Area1EndPos_Absolute = self.Area1StartPos_Absolute + Area1_AbsoluteSize
    else
      _SP.Logger.LogWarn("c_UMG_MobileOperation_Move_Handle:InitWidgetData() Area1_CachedGeometry is nil")
    end
  end
  if self.WidgetBP.SizeBox_TouchArea then
    local TouchArea_CachedGeometry = self.WidgetBP.SizeBox_TouchArea:GetCachedGeometry()
    if TouchArea_CachedGeometry then
      local TouchAreaStartPos_Absolute = UE.USlateBlueprintLibrary.LocalToAbsolute(TouchArea_CachedGeometry, TempZeroVector2D)
      local TouchArea_AbsoluteSize = UE.USlateBlueprintLibrary.GetAbsoluteSize(TouchArea_CachedGeometry)
      local TouchAreaEndPos_Absolute = TouchAreaStartPos_Absolute + TouchArea_AbsoluteSize
      self.Area3StartPos_Absolute.X = math.max(TouchAreaStartPos_Absolute.X, self.Overlay_Main_LeftBottomPos_Absolute.X)
      self.Area3StartPos_Absolute.Y = TouchAreaStartPos_Absolute.Y + self.TouchRadius_Absolute
      self.Area3EndPos_Absolute.X = TouchAreaEndPos_Absolute.X - self.TouchRadius_Absolute
      self.Area3EndPos_Absolute.Y = math.min(TouchAreaEndPos_Absolute.Y, self.Overlay_Main_LeftBottomPos_Absolute.Y)
    else
      _SP.Logger.LogWarn("c_UMG_MobileOperation_Move_Handle:InitWidgetData() TouchArea_CachedGeometry is nil")
    end
  end
  self.bInitWidgetData = true
end

function c_UMG_MobileOperation_Move_Handle:UpdateTouchPos()
  if not self.CurTouchAbsolutePos then
    return
  end
  local Distance = UE.UKismetMathLibrary.Distance2D(self.CurTouchAbsolutePos, self.CurCenterAbsolutePos)
  if Distance > self.TouchRadius_Small_Absolute then
    self.CurTouchRadius_Absolute = self.TouchRadius_Absolute
    self.CurTouchRadius_Local = self.TouchRadius_Local
    self:SetWidgetLuaBindingValue("Overlay_Touch_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Overlay_Touch_Small_Visibility", UE.ESlateVisibility.Hidden)
  else
    self.CurTouchRadius_Absolute = self.TouchRadius_Small_Absolute
    self.CurTouchRadius_Local = self.TouchRadius_Small_Local
    self:SetWidgetLuaBindingValue("Overlay_Touch_Visibility", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("Overlay_Touch_Small_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local bTouchEdge = Distance > self.CurTouchRadius_Absolute
  Distance = math.min(Distance / self.ViewportScale, self.CurTouchRadius_Local)
  local X = math.cos(self.HandleRadians) * Distance
  local Y = -math.sin(self.HandleRadians) * Distance
  self:SetTouchImagePos(X, Y)
  if bTouchEdge then
    self.WidgetBinding.Direction_Run_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Direction_Run_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_MobileOperation_Move_Handle:SetHandleAngle(InAngle)
  self:SetWidgetLuaBindingValue("Direction_Run_SetRenderTransformAngle", InAngle)
  self:SetWidgetLuaBindingValue("Img_DirectionBg_SetRenderTransformAngle", InAngle)
end

function c_UMG_MobileOperation_Move_Handle:ResetView()
  self.WidgetBinding.Direction_Run_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Img_DirectionBg_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Overlay_Touch_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_Touch_Small_Visibility", UE.ESlateVisibility.Hidden)
  self.WidgetBinding.Image_Touch_RenderOpacity = 0.4
  self:SetTouchImagePos(0, 0)
  self:ClearHandleOffset()
end

function c_UMG_MobileOperation_Move_Handle:SetTouchImagePos(X, Y)
  if not self.WidgetBP.Image_Touch then
    return
  end
  self.TouchImagePos.X = X
  self.TouchImagePos.Y = Y
  self.WidgetBP.Image_Touch:SetRenderTranslation(self.TouchImagePos)
end

function c_UMG_MobileOperation_Move_Handle:IsDynamicHandle()
  return self.bIsDynamicHandle
end

function c_UMG_MobileOperation_Move_Handle:CalculateHandleCenterPos(TouchPos)
  if self:IsDynamicHandle() then
    self:TrySetDynamicHandleCenterPosByTouchPos(TouchPos)
  else
    self.CurCenterAbsolutePos.X = self.BaseCenterAbsolutePos.X
    self.CurCenterAbsolutePos.Y = self.BaseCenterAbsolutePos.Y
  end
end

function c_UMG_MobileOperation_Move_Handle:TrySetDynamicHandleCenterPosByTouchPos(TouchPos)
  if TouchPos.X >= self.Area1StartPos_Absolute.X and TouchPos.X <= self.Area1EndPos_Absolute.X and TouchPos.Y >= self.Area1StartPos_Absolute.Y and TouchPos.Y <= self.Area1EndPos_Absolute.Y or TouchPos.X < self.Area1StartPos_Absolute.X and TouchPos.Y > self.Area1StartPos_Absolute.Y or TouchPos.X < self.Area1EndPos_Absolute.X and TouchPos.Y > self.Area1EndPos_Absolute.Y then
    self.CurCenterAbsolutePos.X = self.BaseCenterAbsolutePos.X
    self.CurCenterAbsolutePos.Y = self.BaseCenterAbsolutePos.Y
    self:UpdateHandleOffset()
    return
  end
  self.CurCenterAbsolutePos.X = math.max(TouchPos.X, self.Area3StartPos_Absolute.X + self.TouchRadius_Absolute)
  self.CurCenterAbsolutePos.X = math.min(self.CurCenterAbsolutePos.X, self.Area3EndPos_Absolute.X)
  self.CurCenterAbsolutePos.Y = math.min(TouchPos.Y, self.Area3EndPos_Absolute.Y - self.TouchRadius_Absolute)
  self.CurCenterAbsolutePos.Y = math.max(self.CurCenterAbsolutePos.Y, self.Area3StartPos_Absolute.Y)
  self:UpdateHandleOffset()
end

function c_UMG_MobileOperation_Move_Handle:UpdateHandleOffset()
  if self.WidgetBP.GenericTouchWidget then
    self.WidgetBP.GenericTouchWidget:SetDynamicOriginOffset(self.CurCenterAbsolutePos - self.CurTouchAbsolutePos)
  end
  if self.WidgetBP.Overlay_Move then
    local CenterOffset = self.CurCenterAbsolutePos - self.BaseCenterAbsolutePos
    self.WidgetBP.Overlay_Move:SetRenderTranslation(CenterOffset / self.ViewportScale)
  end
end

function c_UMG_MobileOperation_Move_Handle:ClearHandleOffset()
  if self.WidgetBP.Overlay_Move then
    self.WidgetBP.Overlay_Move:SetRenderTranslation(TempZeroVector2D)
  end
  if self.WidgetBP.GenericTouchWidget then
    self.WidgetBP.GenericTouchWidget:ClearDynamicOriginOffset()
  end
end

function c_UMG_MobileOperation_Move_Handle:SetIsDynamicHandle(bIsDynamicHandle)
  self.bIsDynamicHandle = bIsDynamicHandle
  if self.bIsDynamicHandle then
    if self.WidgetBP.GenericTouchWidget then
      self.WidgetBP.GenericTouchWidget:SetTouchType(UE.ETouchWidgetType.Dynamic)
    end
  elseif self.WidgetBP.GenericTouchWidget then
    self.WidgetBP.GenericTouchWidget:SetTouchType(UE.ETouchWidgetType.Fixed)
  end
end

function c_UMG_MobileOperation_Move_Handle:OnGameSettingChanged(ChangedSettingIdList)
  for ChangedSettingId, _ in pairs(ChangedSettingIdList) do
    if ChangedSettingId == _SP.DataManager.DataEnumTypeConfig.ESettingID.MobileMoveJoyStickType then
      local SettingValue = _SP.GameSettingSystem:GetSettingValue(ChangedSettingId)
      if 1 == SettingValue then
        self:SetIsDynamicHandle(false)
        break
      end
      if 2 == SettingValue then
        self:SetIsDynamicHandle(true)
      end
      break
    end
  end
end

return c_UMG_MobileOperation_Move_Handle
