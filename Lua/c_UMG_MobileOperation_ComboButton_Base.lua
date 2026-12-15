local c_UMG_MobileOperation_ComboButton_Base = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_ComboButton_Base:SetIsActive(bIsActive)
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

function c_UMG_MobileOperation_ComboButton_Base:SetIsCombo(bIsCombo)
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

function c_UMG_MobileOperation_ComboButton_Base:_OnAnimationEnd_Combo_In(Widget)
  if not Widget then
    return
  end
  Widget:PlayAnimation(Widget.Combo_Loop, 0, 0)
end

function c_UMG_MobileOperation_ComboButton_Base:_OnAnimationEnd_Combo_Out(Widget)
  if not Widget then
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_MobileOperation_ComboButton_Base:SetIconTexture(Texture)
  if not Texture then
    return
  end
  local Skills_Button = self.WidgetBP.Skills_Button
  if not Skills_Button then
    return
  end
  Skills_Button:SetTexture(Texture)
  if self.WidgetBP.Icon then
    self.WidgetBP.Icon = Texture
  end
end

function c_UMG_MobileOperation_ComboButton_Base:OnSystemFunctionEnableChanged(bIsEnabled)
  if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Image_Icon_Disable then
    self.WidgetBP.Skills_Button.Image_Icon_Disable:SetVisibility(bIsEnabled and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Image_Icon then
    self.WidgetBP.Skills_Button.Image_Icon:SetVisibility(bIsEnabled and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_MobileOperation_ComboButton_Base
