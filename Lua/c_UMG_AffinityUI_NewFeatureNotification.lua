local c_UMG_AffinityUI_NewFeatureNotification = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_NewFeatureNotification:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_CharacterIllustration_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.CharacterTableConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
end

function c_UMG_AffinityUI_NewFeatureNotification:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AffinityUI_NewFeatureNotification:OnShow()
end

function c_UMG_AffinityUI_NewFeatureNotification:OnHidden()
end

function c_UMG_AffinityUI_NewFeatureNotification:OnLoadData(TipInfo)
  self.TipInfo = TipInfo
  if not TipInfo then
    _SP.Logger.LogError("c_UMG_AffinityUI_NewFeatureNotification:OnLoadData TipInfo is nil.")
    return
  end
  if not self.CharacterTableConfig then
    _SP.Logger.LogError("c_UMG_AffinityUI_NewFeatureNotification:OnLoadData C_CharacterClientTable is nil.")
    return
  end
  local characterInfo = self.CharacterTableConfig[TipInfo.CharacterID]
  if not characterInfo then
    _SP.Logger.LogError("c_UMG_AffinityUI_NewFeatureNotification:OnLoadData characterInfo is nil. characterID : %d", TipInfo.CharacterID)
    return
  end
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  local team_head_icon_path = nil ~= player_detail_data and player_detail_data:GetCharacterTeamHeadIconFromTable(TipInfo.CharacterID) or nil
  self.IconLoader:LoadIcon(team_head_icon_path, self, self.OnCharacterIconLoaded)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", 1951000178)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Des_Text", TipInfo.TextID)
end

function c_UMG_AffinityUI_NewFeatureNotification:OnCharacterIconLoaded(texture)
  if texture then
    self.WidgetBinding.Image_CharacterIllustration_SetBrushFromTexture = texture
  end
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

return c_UMG_AffinityUI_NewFeatureNotification
