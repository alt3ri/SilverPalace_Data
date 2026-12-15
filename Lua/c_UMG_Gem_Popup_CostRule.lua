local c_UMG_Gem_Popup_CostRule = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Popup_CostRule:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DefaultCostRuleBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GemCostRuleTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemCostRuleDesc = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Gem_Popup_CostRule:OnUnInitialize()
end

function c_UMG_Gem_Popup_CostRule:OnShow()
  self:RefreshTrans()
end

function c_UMG_Gem_Popup_CostRule:OnHidden()
end

function c_UMG_Gem_Popup_CostRule:RefreshTrans()
  self:SetWidgetLuaBindingLocalizedText("GemCostRuleTitle", 1700000021)
  self:SetWidgetLuaBindingLocalizedText("GemCostRuleDesc", 1700000022)
end

function c_UMG_Gem_Popup_CostRule:Button_Close_OnButtonClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Gem_Popup_CostRule:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    _SP.UIUtil.SPScrollBoxNavigationHappened(self.WidgetBP.ScrollBox, UIInputEvent.AxisValue)
    return true
  end
  return false
end

return c_UMG_Gem_Popup_CostRule
