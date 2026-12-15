local c_UMG_Activity_Common_CharacterInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Common_CharacterInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Property_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_View_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1000001009)
  self.DisplayCharacterID = 0
  self.PreviewCharacterIDList = nil
end

function c_UMG_Activity_Common_CharacterInfo:OnUnInitialize()
end

function c_UMG_Activity_Common_CharacterInfo:DisPlayCharacter(CharacterID, PreviewCharacterIDList)
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule:GetSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule or not CharacterID then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_CharacterInfo:PlayerDetailDataModule or CharacterID is nil ")
    return
  end
  self.DisplayCharacterID = CharacterID
  self.PreviewCharacterIDList = PreviewCharacterIDList
  if self.PreviewCharacterIDList == nil then
    self.WidgetBinding.HorizontalBox_View_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.HorizontalBox_View_Visibility = UE.ESlateVisibility.Visible
  end
  if PlayerDetailDataModule.GetCharacterTitleFromTable then
    local CharacterTitle = PlayerDetailDataModule:GetCharacterTitleFromTable(CharacterID)
    self.WidgetBinding.Text_Type_Text = CharacterTitle
  end
  if PlayerDetailDataModule.GetCharacterRareFromTable then
    local CharacterRare = PlayerDetailDataModule:GetCharacterRareFromTable(CharacterID)
    self.WidgetBP.List_Level:BP_SetListItems(CharacterRare)
  end
  if PlayerDetailDataModule.GetCharacterNameFromTable then
    local CharacterNameTransID = PlayerDetailDataModule:GetCharacterNameTransIDFromTable(CharacterID)
    local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.WidgetBinding.Text_Name_Text, CharacterNameTransID)
    if bHasTranslated then
      self.WidgetBinding.Text_Name_Text = TransContent
    else
      local CharacterName = PlayerDetailDataModule:GetCharacterNameFromTable(CharacterID)
      self.WidgetBinding.Text_Name_Text = CharacterName
    end
  end
  if PlayerDetailDataModule.GetCharacterIdentityFromTable then
    local CharacterIdentityID = PlayerDetailDataModule:GetCharacterIdentityFromTable(CharacterID)
    local IdentityConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterIdentityID)
    if IdentityConfig then
      self:SetWidgetLuaBindingLocalizedText("Text_Identity_Text", IdentityConfig.Name or 0)
      local IdentityIconPath = IdentityConfig.IconPath
      self:LoadIcon(IdentityIconPath, self, self.OnLoadIdentityIcon)
    end
  end
  if PlayerDetailDataModule.GetCharacterElementFromTable then
    local ElementID = PlayerDetailDataModule:GetCharacterElementFromTable(CharacterID)
    local ElementConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementID)
    if ElementConfig then
      local ElementIconPath = ElementConfig.ElementIconGradientColor or ""
      self:LoadIcon(ElementIconPath, self, self.OnLoadIconElementIcon)
    end
  end
end

function c_UMG_Activity_Common_CharacterInfo:OnLoadIconElementIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Property_SetBrushFromTexture", Texture)
end

function c_UMG_Activity_Common_CharacterInfo:OnLoadIdentityIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Icon_SetBrushFromTexture", Texture)
end

function c_UMG_Activity_Common_CharacterInfo:OnShow()
end

function c_UMG_Activity_Common_CharacterInfo:OnHidden()
end

function c_UMG_Activity_Common_CharacterInfo:PlayCharacterInfoInAnim(AnimationName)
  self:PlayAnimation(AnimationName)
end

function c_UMG_Activity_Common_CharacterInfo:BindEvent_Btn_View_Character_ButtonClickedEvent()
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
      if PopupSystem then
        PopupSystem:ShowToastWidgetByID(1010900093)
      end
    end
    return
  end
  local CharacterID = self.DisplayCharacterID
  if not CharacterID or 0 == CharacterID then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_CharacterInfo:BindEvent_Btn_View_Character_ButtonClickedEvent() DisplayCharacterID is nil")
    return
  end
  local PreviewCharacterIDList = self.PreviewCharacterIDList or {CharacterID}
  self:GetOtherSubModule("CommonActivityUI"):GetSubModuleSystem("ActivityInfo"):PreviewCharacter({CharacterID = CharacterID, CharacterIDList = PreviewCharacterIDList})
end

return c_UMG_Activity_Common_CharacterInfo
