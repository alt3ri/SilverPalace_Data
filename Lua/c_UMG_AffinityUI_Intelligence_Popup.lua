local c_UMG_AffinityUI_Intelligence_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Intelligence_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
end

function c_UMG_AffinityUI_Intelligence_Popup:OnUnInitialize()
end

function c_UMG_AffinityUI_Intelligence_Popup:OnShow()
  self.OnSelectIntelligenceItemDelID = self.AffinityMainUI:RegisterOnSelectIntelligenceItem(self, self.OnSelectIntelligenceItem)
  self:RefreshPopupIntelligence()
end

function c_UMG_AffinityUI_Intelligence_Popup:OnHidden()
  if self.OnSelectIntelligenceItemDelID then
    self.AffinityMainUI:UnRegisterOnSelectIntelligenceItem(self.OnSelectIntelligenceItemDelID)
    self.OnSelectIntelligenceItemDelID = nil
  end
end

function c_UMG_AffinityUI_Intelligence_Popup:OnSelectIntelligenceItem()
  self:RefreshPopupIntelligence()
end

function c_UMG_AffinityUI_Intelligence_Popup:RefreshPopupIntelligence()
  local _, CurrIndex = self.AffinityMainUI:GetSelectedIntelligenceItemIndex()
  if CurrIndex then
    local AffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
    local AffinityIntelligenceData = AffinityCharacterDetailData.Intelligence[CurrIndex]
    if AffinityIntelligenceData then
      self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", AffinityIntelligenceData.Title)
      self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Content_Text", AffinityIntelligenceData.Content)
    end
  end
end

return c_UMG_AffinityUI_Intelligence_Popup
