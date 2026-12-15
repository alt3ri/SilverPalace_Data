local c_UMG_MonthCard_RulesPopup_MallUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MonthCard_RulesPopup_MallUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Rules_Content = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_TitleName = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_MonthCard_RulesPopup_MallUI:OnUnInitialize()
end

function c_UMG_MonthCard_RulesPopup_MallUI:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Rules_Content", 1010700101)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Rules_BtnConfirmText", 1010700007)
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_Common_Bg.Common_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_Common_Popup_2.Common_In)
end

function c_UMG_MonthCard_RulesPopup_MallUI:OnHidden()
end

function c_UMG_MonthCard_RulesPopup_MallUI:Close_Btn_OnButtonClicked()
  self:CloseThisWidget()
end

function c_UMG_MonthCard_RulesPopup_MallUI:Confirm_Btn_OnButtonClicked()
  self:CloseThisWidget()
end

function c_UMG_MonthCard_RulesPopup_MallUI:CloseThisWidget()
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_Common_Bg.Common_Out)
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_Common_Popup_2.Common_Out)
  self.ParentSubModule:SetMonthCardRulesUIShow(false)
end

return c_UMG_MonthCard_RulesPopup_MallUI
