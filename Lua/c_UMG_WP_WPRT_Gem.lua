local c_UMG_WP_WPRT_Gem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRT_Gem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.WidgetBinding.Tips_Text_Tip_Text = ""
  self.WidgetBinding.Text_Continue_Text = ""
  self.WidgetBinding.Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = 0
  self.EProgress = {Select = 1, SlotAnimation = 2}
  self.CurProgress = self.EProgress.Select
  self.CardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_GemCard)
  self:SetWidgetLuaBindingLocalizedText("Tips_Text_Tip_Text", 1910000221)
  self:SetWidgetLuaBindingLocalizedText("Text_Continue_Text", 1910000010)
  self.MainSystem = self:GetSubModuleSystem("Main")
  self.GemModule = self:GetOtherSubModule("WantedPosterGemSystem")
end

function c_UMG_WP_WPRT_Gem:OnUnInitialize()
end

function c_UMG_WP_WPRT_Gem:OnShow()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_WP_WPRT_Gem:OnHidden()
end

function c_UMG_WP_WPRT_Gem:Open(InData)
  if not InData then
    return
  end
  self.CurProgress = self.EProgress.Select
  self.GemRewardData = InData
  local GemData = {
    GemID = self.GemRewardData.gem_id,
    GemLevel = self.GemRewardData.level
  }
  if self.CardController then
    self.CardController:SetGemData(GemData)
    self.CardController:PlayAnimation("Gain_In")
  end
end

function c_UMG_WP_WPRT_Gem:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_WP_WPRT_Gem:BindEvent_Btn_Continue_OnClicked()
  if self.CurProgress == self.EProgress.Select then
    if self.GemRewardData.triggered_bonus and self.GemRewardData.bonus_level then
      self:PlaySlotAnimation(self.GemRewardData.bonus_level)
      return
    end
    self.MainSystem:EndShowRewardList()
  elseif self.CurProgress == self.EProgress.SlotAnimation then
    if self.CardController and self.CardController:TryStopSlotAnimation() then
      return
    end
    self.MainSystem:EndShowRewardList()
  end
end

function c_UMG_WP_WPRT_Gem:PlaySlotAnimation(InSlotLevel)
  if not self.CardController then
    return
  end
  self.CurProgress = self.EProgress.SlotAnimation
  self.CardController:PlaySlotAnimation(InSlotLevel, self, self.OnSlotAnimationEnd)
end

function c_UMG_WP_WPRT_Gem:OnSlotAnimationEnd()
end

return c_UMG_WP_WPRT_Gem
