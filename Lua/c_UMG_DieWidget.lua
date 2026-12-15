local c_UMG_DieWidget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DieWidget:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DieWidgetTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DieWidgetTipsName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DieWidgetTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RestartText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DeathSystem = self:GetSubModuleSystem("Death")
end

function c_UMG_DieWidget:OnUnInitialize()
end

function c_UMG_DieWidget:OnShow()
  self:SetWidgetLuaBindingLocalizedText("RestartText", 1019900027)
  self:SetWidgetLuaBindingLocalizedText("DieWidgetTitle", 1010600006)
  self:SetWidgetLuaBindingLocalizedText("DieWidgetTipsName", 1010600008)
  self:SetWidgetLuaBindingLocalizedText("DieWidgetTips", 1010600009)
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Settlement_Fail_In)
end

function c_UMG_DieWidget:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
end

function c_UMG_DieWidget:SetDeathUIText(TextType)
  if nil == TextType then
    return
  elseif 1 == TextType then
    self:SetWidgetLuaBindingLocalizedText("RestartText", 1010600059)
  end
end

function c_UMG_DieWidget:RebornBtn_OnButtonClicked()
  self.DeathSystem.OnClickRebirthDelegate:ExecuteIfBind()
end

function c_UMG_DieWidget:OnClickConfirmKey()
  self:RebornBtn_OnButtonClicked()
end

return c_UMG_DieWidget
