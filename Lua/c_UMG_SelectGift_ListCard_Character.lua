local c_UMG_SelectGift_ListCard_Character = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_SelectGift_ListCard_Character:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichText_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HB_StarNumber_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_OwnerNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CharacterName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_View_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_CardCharacter_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_ElementIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.EntryWidgetIndex = nil
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_View_UMG_InputPrompt_WBPText", 1000001009)
end

function c_UMG_SelectGift_ListCard_Character:OnUnInitialize()
end

function c_UMG_SelectGift_ListCard_Character:OnShow()
end

function c_UMG_SelectGift_ListCard_Character:OnHidden()
end

function c_UMG_SelectGift_ListCard_Character:OnEntryWidgetReleased(index, widget)
  self.CharacterID = nil
  self.EntryWidgetIndex = nil
  local AnimTime = self.WidgetBP.Select_In:GetEndTime() - 0.01
  self:PlayAnimation("Select_In", AnimTime, 1, 1, 1)
end

function c_UMG_SelectGift_ListCard_Character:OnEntryWidgetInitialized(index, widget)
  self.ParentController = self:GetParentController()
  if not self.ParentController then
    _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character:OnInitialize: ParentController is nil ")
    return
  end
  self.EntryWidgetIndex = index
  self:SetCharacterID()
  self:UpdateCharacterUIInfo()
  if 0 == self.EntryWidgetIndex then
    self:UpdateSelectState(self.EntryWidgetIndex)
  end
end

function c_UMG_SelectGift_ListCard_Character:SetCharacterID()
  self.CharacterID = self.ParentController:GetSelectGiftIDByEntryIndex(self.EntryWidgetIndex)
  if not self.CharacterID then
    _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character:SetCharacterID: CharacterID is nil ")
  end
end

function c_UMG_SelectGift_ListCard_Character:UpdateCharacterUIInfo()
  local PlayerDetailDataModule = self.ParentController.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character:PlayerDetailDataModule is nil ")
    return
  end
  local CharacterArtworkPath = PlayerDetailDataModule:GetCharacterCardIllustrationFromTable(self.CharacterID)
  self:LoadIcon(CharacterArtworkPath, self, self.OnLoadCharacterArtwork)
  local CharacterUnlock = PlayerDetailDataModule:IsCharacterUnlockByCharacterID(self.CharacterID)
  if CharacterUnlock then
    local CharacterConstellationLevel = PlayerDetailDataModule:GetCharacterConstellationLevelByCharacterID(self.CharacterID)
    self.WidgetBinding.RichText_Name_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010700196)
    self.WidgetBinding.HB_StarNumber_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Text_OwnerNumber_Text = CharacterConstellationLevel
  else
    self.WidgetBinding.RichText_Name_Text = "<H_Grey28_A>" .. _SP.MultiLanguageManager:GetLanguageTransData(1010700195) .. "</>"
    self.WidgetBinding.HB_StarNumber_Visibility = UE.ESlateVisibility.Collapsed
  end
  local CharacterRare = PlayerDetailDataModule:GetCharacterRareFromTable(self.CharacterID)
  self.WidgetBP.UniFallView_Star:BP_SetListItems(CharacterRare)
  local CharacterName = PlayerDetailDataModule:GetCharacterNameFromTable(self.CharacterID)
  self.WidgetBinding.Text_CharacterName_Text = CharacterName
  local CharacterIdentityID = PlayerDetailDataModule:GetCharacterIdentityFromTable(self.CharacterID)
  local IdentityConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterIdentityID)
  if IdentityConfig then
    self:SetWidgetLuaBindingLocalizedText("Text_Identity_Text", IdentityConfig.Name or 0)
    local IdentityIconPath = IdentityConfig.IconPath
    self:LoadIcon(IdentityIconPath, self, self.OnLoadIdentityIcon)
  end
  local ElementID = PlayerDetailDataModule:GetCharacterElementFromTable(self.CharacterID)
  local ElementConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementID)
  if ElementConfig then
    local ElementIconPath = ElementConfig.ElementIconColor
    self:LoadIcon(ElementIconPath, self, self.OnLoadIconElementIcon)
  end
end

function c_UMG_SelectGift_ListCard_Character:OnLoadCharacterArtwork(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_CardCharacter_SetBrushFromTexture", Texture)
end

function c_UMG_SelectGift_ListCard_Character:OnLoadIdentityIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Icon_SetBrushFromTexture", Texture)
end

function c_UMG_SelectGift_ListCard_Character:OnLoadIconElementIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_ElementIcon_SetBrushFromTexture", Texture)
end

function c_UMG_SelectGift_ListCard_Character:UpdateSelectState(SlectGiftIndex)
  if self.EntryWidgetIndex == SlectGiftIndex then
    self:StopAnimation("Select_Out")
    self:PlayAnimation("Select_In")
  else
    self:StopAnimation("Select_In")
    self:PlayAnimation("Select_Out")
  end
end

function c_UMG_SelectGift_ListCard_Character:BindEvent_Btn_ClickArea_OnClicked()
  self.ParentController:UpdateSelectGiftWidgetSelectState(self.EntryWidgetIndex)
end

function c_UMG_SelectGift_ListCard_Character:BindEvent_UMG_Btn_View_Btn_Click_OnClicked()
  self.ParentController:PreviewCharacterList(self.CharacterID)
end

return c_UMG_SelectGift_ListCard_Character
