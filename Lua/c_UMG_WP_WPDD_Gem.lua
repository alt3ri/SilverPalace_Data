local c_UMG_WP_WPDD_Gem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPDD_Gem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CardController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Card)
  self.WidgetBinding.SPTextBlock_Tip_Text = ""
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Tip_Text", 1910000010)
end

function c_UMG_WP_WPDD_Gem:OnUnInitialize()
end

function c_UMG_WP_WPDD_Gem:OnShow()
end

function c_UMG_WP_WPDD_Gem:OnHidden()
end

function c_UMG_WP_WPDD_Gem:Open(GemID, Level)
  local GemData = {GemID = GemID, GemLevel = Level}
  self.CardController:SetGemData(GemData)
  self.CardController:PlayAnimation("Switch_In")
  self.CardController:ControlDetailPromptOverlayShow(true)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_WP_WPDD_Gem:BindEvent_Btn_Close_OnClicked()
  self.ParentSubModule:Exit()
end

return c_UMG_WP_WPDD_Gem
