local c_UMG_MobileOperation_JoystickButton_Base = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_JoystickButton_Base:OnInitialize_Base()
  self.bTouch = false
  if self.WidgetBP.OnTouchStart and self.WidgetBP.OnTouchMove and self.WidgetBP.OnTouchEnd then
    self.OnTouchedStartHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchStart, self, self.OnTouchedStart_Base)
    self.OnTouchedMoveHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchMove, self, self.OnTouchedMove_Base)
    self.OnTouchedEndHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchEnd, self, self.OnTouchedEnd_Base)
  end
  if self.WidgetBP.SizeBox_Image and self.WidgetBP.SizeBox_SkillsButton then
    self.WidgetBP.SizeBox_Image:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.SizeBox_SkillsButton:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  self.RegionInfoMap = {
    Left = {Start_Angle = 230, End_Angle = 319.999},
    Up = {Start_Angle = 320, End_Angle = 40}
  }
  self.HandleAngle = 0
  self.Distance_Absolute = 0
  self.CurRegionName = nil
  self.ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Button_HeadItem then
    self.WidgetBP.Skills_Button.Button_HeadItem:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.BgRadius = 82
  if self.WidgetBP.SizeBox_Bg then
    self.BgRadius = self.WidgetBP.SizeBox_Bg.HeightOverride / 2
  end
  self.BgRadius_Absolute = self.BgRadius * self.ViewportScale
  self.CenterAbsolutePos = UE.FVector2D(0, 0)
  self.SkillsButtonPos = UE.FVector2D(0, 0)
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
end

function c_UMG_MobileOperation_JoystickButton_Base:OnUnInitialize_Base()
  if self.OnTouchedEndHandle and self.OnTouchedMoveHandle and self.OnTouchedEndHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedStartHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedMoveHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedEndHandle)
    self.OnTouchedStartHandle = nil
    self.OnTouchedMoveHandle = nil
    self.OnTouchedEndHandle = nil
  end
  self:StopTouch()
end

function c_UMG_MobileOperation_JoystickButton_Base:OnShow_Base()
end

function c_UMG_MobileOperation_JoystickButton_Base:OnHidden_Base()
  self:StopTouch()
end

function c_UMG_MobileOperation_JoystickButton_Base:SetIsActive(bIsActive)
  local Skills_Button = self.WidgetBP.Skills_Button
  if not Skills_Button then
    return
  end
  local Image_Longpress = Skills_Button.Image_Longpress
  local Panel_LongPress = Skills_Button.Panel_LongPress
  if not Panel_LongPress or not Image_Longpress then
    return
  end
  Panel_LongPress:SetVisibility(bIsActive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Image_Longpress:SetVisibility(bIsActive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_MobileOperation_JoystickButton_Base:SetIsCombo(bIsCombo)
  local Skills_Button = self.WidgetBP.Skills_Button
  if not Skills_Button then
    return
  end
  local SKills_Combo = Skills_Button.Skills_Combo
  if not SKills_Combo then
    return
  end
  self:StopUserWidgetAnimation(SKills_Combo, "Combo_In")
  self:StopUserWidgetAnimation(SKills_Combo, "Combo_Out")
  SKills_Combo:StopAllAnimations()
  if bIsCombo then
    local Args = {
      WidgetBP = SKills_Combo,
      AnimationName = "Combo_In",
      LuaObject = self,
      Callback = self._OnAnimationEnd_Combo_In,
      CallbackParams = {SKills_Combo}
    }
    self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
    SKills_Combo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif SKills_Combo:GetVisibility() == UE.ESlateVisibility.SelfHitTestInvisible then
    local Args = {
      WidgetBP = SKills_Combo,
      AnimationName = "Combo_Out",
      LuaObject = self,
      Callback = self._OnAnimationEnd_Combo_Out,
      CallbackParams = {SKills_Combo}
    }
    self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  end
end

local TempZeroVector2D = UE.FVector2D(0, 0)

function c_UMG_MobileOperation_JoystickButton_Base:InitWidgetData()
  if not self.WidgetBP.Overlay_Center then
    return
  end
  local Center_CachedGeometry = self.WidgetBP.Overlay_Center:GetCachedGeometry()
  if not Center_CachedGeometry then
    return
  end
  self.CenterAbsolutePos = UE.USlateBlueprintLibrary.LocalToAbsolute(Center_CachedGeometry, TempZeroVector2D)
end

function c_UMG_MobileOperation_JoystickButton_Base:UpdateSKillsButtonPos()
  if self.CurTouchAbsolutePos then
    local Dir = self.CurTouchAbsolutePos - self.CenterAbsolutePos
    self.Distance_Absolute = UE.UKismetMathLibrary.Distance2D(self.CurTouchAbsolutePos, self.CenterAbsolutePos)
    local Distance = math.min(self.Distance_Absolute / self.ViewportScale, self.BgRadius)
    local AngleInRadians = UE.UKismetMathLibrary.Atan2(-Dir.Y, Dir.X)
    local X = math.cos(AngleInRadians) * Distance
    local Y = -math.sin(AngleInRadians) * Distance
    self.HandleAngle = 90 - UE.UKismetMathLibrary.RadiansToDegrees(AngleInRadians)
    if self.HandleAngle < 0 then
      self.HandleAngle = self.HandleAngle + 360
    end
    self.SkillsButtonPos.X = X
    self.SkillsButtonPos.Y = Y
    if self.WidgetBP.SizeBox_SkillsButton then
      self.WidgetBP.SizeBox_SkillsButton:SetRenderTranslation(self.SkillsButtonPos)
    end
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:OnSystemFunctionEnableChanged(bIsEnabled)
  if self.WidgetBP.Image_Icon then
    self.WidgetBP.Image_Icon:SetRenderOpacity(bIsEnabled and 1 or 0.2)
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:_OnAnimationEnd_Combo_In(Widget)
  if not Widget then
    return
  end
  Widget:PlayAnimation(Widget.Combo_Loop, 0, 0)
end

function c_UMG_MobileOperation_JoystickButton_Base:_OnAnimationEnd_Combo_Out(Widget)
  if not Widget then
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_MobileOperation_JoystickButton_Base:ResetSkillsButtonPos()
  self.SkillsButtonPos.X = 0
  self.SkillsButtonPos.Y = 0
  if self.WidgetBP.SizeBox_SkillsButton then
    self.WidgetBP.SizeBox_SkillsButton:SetRenderTranslation(self.SkillsButtonPos)
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:OnTouchedStart_Base(DelegateID)
  self:ResetSkillsButtonPos()
  self:SetCurRegionName(nil)
  self.CurTouchAbsolutePos = self.WidgetBP.CurTouchPos
  self:InitWidgetData()
  self:UpdateSKillsButtonPos()
  self.bTouch = true
  if self.bIsShow then
    self:OnTouchedStart()
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:OnTouchedMove_Base(DelegateID)
  self.CurTouchAbsolutePos = self.WidgetBP.CurTouchPos
  self:UpdateSKillsButtonPos()
  self:CheckIsEnterRegion()
  if self.bIsShow then
    self:OnTouchedMove()
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:OnTouchedEnd_Base(DelegateID)
  self:ResetSkillsButtonPos()
  if self.bIsShow then
    self:OnRegionReleased(self.CurRegionName)
    self:OnTouchedEnd()
  end
  self:SetCurRegionName(nil)
  self.bTouch = false
end

function c_UMG_MobileOperation_JoystickButton_Base:StopTouch()
  if self.bTouch then
    self.bTouch = false
    self:OnTouchedEnd_Base()
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:NotifyParentShownChanged(bIsShow)
  if not self.WidgetBP.GenericTouchWidget then
    return
  end
  if bIsShow then
    self.WidgetBP.GenericTouchWidget:OnParentVisibilityChanged(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.GenericTouchWidget:OnParentVisibilityChanged(UE.ESlateVisibility.Collapsed)
    self:StopTouch()
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:CheckIsEnterRegion()
  if self.Distance_Absolute > self.BgRadius_Absolute then
    for RegionName, Config in pairs(self.RegionInfoMap) do
      local OffsetAngle = math.fmod(self.HandleAngle - Config.Start_Angle + 360, 360)
      local OffsetEnd = math.fmod(Config.End_Angle - Config.Start_Angle + 360, 360)
      if OffsetAngle <= OffsetEnd then
        self:SetCurRegionName(RegionName)
        return
      end
    end
  end
  self:SetCurRegionName(nil)
end

function c_UMG_MobileOperation_JoystickButton_Base:SetCurRegionName(RegionName)
  if RegionName == self.CurRegionName then
    return
  end
  local OldRegionName = self.CurRegionName
  self:OnRegionExited(OldRegionName)
  self:OnRegionEntered(RegionName)
  self.CurRegionName = RegionName
  _SP.Logger.Log("c_UMG_MobileOperation_JoystickButton_Base:SetCurRegionName", self.CurRegionName, self.HandleAngle)
end

function c_UMG_MobileOperation_JoystickButton_Base:SetIconTexture(Texture)
  if not Texture then
    return
  end
  local Skills_Button = self.WidgetBP.Skills_Button
  if not Skills_Button then
    return
  end
  Skills_Button:SetTexture(Texture)
  if self.WidgetBP.Texture then
    self.WidgetBP.Texture = Texture
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:SetShowSkillsButton(bIsShow)
  if not self.WidgetBP.SizeBox_Image and not self.WidgetBP.SizeBox_SkillsButton then
    return
  end
  if bIsShow then
    self:SetIsActive(true)
    self.WidgetBP.SizeBox_Image:SetVisibility(UE.ESlateVisibility.Hidden)
    self.WidgetBP.SizeBox_SkillsButton:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.SizeBox_Image:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.SizeBox_SkillsButton:SetVisibility(UE.ESlateVisibility.Hidden)
    self:SetIsActive(false)
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:SetSkillsButtonColor(LinearColor)
  if not LinearColor then
    return
  end
  if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Image_Icon then
    self.WidgetBP.Skills_Button.Image_Icon:SetColorAndOpacity(LinearColor)
  end
end

function c_UMG_MobileOperation_JoystickButton_Base:OnTouchedStart()
end

function c_UMG_MobileOperation_JoystickButton_Base:OnTouchedMove()
end

function c_UMG_MobileOperation_JoystickButton_Base:OnTouchedEnd()
end

function c_UMG_MobileOperation_JoystickButton_Base:OnRegionEntered(RegionName)
end

function c_UMG_MobileOperation_JoystickButton_Base:OnRegionExited(RegionName)
end

function c_UMG_MobileOperation_JoystickButton_Base:OnRegionReleased(RegionName)
end

return c_UMG_MobileOperation_JoystickButton_Base
