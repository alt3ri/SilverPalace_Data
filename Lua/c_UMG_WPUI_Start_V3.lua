local c_UMG_WPUI_Start_V3 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Start_V3:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    StaticText_WantedPosterStart = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Decor_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ParentSubModule = self:GetParentSubModule()
  self.OverlaySlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Overlay_Tips)
  self.EnterPos = self.OverlaySlot:GetPosition() + self.WidgetBP.Location[1]
  self.EventEndPos = self.OverlaySlot:GetPosition() + self.WidgetBP.Location[2]
end

function c_UMG_WPUI_Start_V3:OnUnInitialize()
end

function c_UMG_WPUI_Start_V3:OnShow()
  if self.ParentSubModule and self.ParentSubModule.bIsEventEnd then
    self:SetWidgetLuaBindingLocalizedText("StaticText_WantedPosterStart", 1910000327)
    self.OverlaySlot:SetPosition(self.EventEndPos)
    self:SetWidgetLuaBindingValue("SizeBox_Decor_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self.OverlaySlot:SetPosition(self.EnterPos)
    self:SetWidgetLuaBindingLocalizedText("StaticText_WantedPosterStart", 1910000003)
    self:SetWidgetLuaBindingValue("SizeBox_Decor_Visibility", UE.ESlateVisibility.Visible)
  end
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Anim_Show",
    LuaObject = self,
    Callback = self.Anim_Show_OnAnimationEnd,
    CallbackParams = {},
    AnimationParams = {}
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
end

function c_UMG_WPUI_Start_V3:OnHidden()
end

function c_UMG_WPUI_Start_V3:Anim_Show_OnAnimationEnd()
  if self.ParentSubModule then
    self.ParentSubModule:Exit()
  end
end

return c_UMG_WPUI_Start_V3
