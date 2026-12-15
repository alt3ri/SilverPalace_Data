local c_UMG_DungeonTestUI_CharacterHeadIcon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicListControllerBase)

function c_UMG_DungeonTestUI_CharacterHeadIcon:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Rare_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_HeadIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Element_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:OnEntryWidgetInitialized(index, widget)
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterHeadIcon:OnEntryWidgetInitialized: Parent controller not found (index = %s)", tostring(index))
    return
  end
  self:SetCharacterID(parent_controller:GetCharacterID(index + 1))
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:OnShow()
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:OnHidden()
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:OnEntryWidgetReleased(index, widget)
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:OnUnInitialize()
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:_OnHeadIconLoaded(icon_texture)
  self:SetWidgetLuaBindingValue("Img_HeadIcon_SetBrushFromTexture", icon_texture)
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:_CancelHeadIconLoad()
  self:CancelLoadIcon(self, self._OnHeadIconLoaded)
  self:SetWidgetLuaBindingValue("Img_HeadIcon_SetBrushFromTexture", nil)
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:_OnRareIconLoaded(icon_texture)
  self:SetWidgetLuaBindingValue("Img_Rare_SetBrushFromTexture", icon_texture)
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:_CancelRareIconLoad()
  self:CancelLoadIcon(self, self._OnRareIconLoaded)
  self:SetWidgetLuaBindingValue("Img_Rare_SetBrushFromTexture", nil)
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:_OnElementIconLoaded(icon_texture)
  self:SetWidgetLuaBindingValue("Img_Element_SetBrushFromTexture", icon_texture)
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:_CancelElementIconLoad()
  self:CancelLoadIcon(self, self._OnElementIconLoaded)
  self:SetWidgetLuaBindingValue("Img_Element_SetBrushFromTexture", nil)
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:BindEvent_Btn_ClickArea_OnClicked()
  if self._character_id == nil then
    return
  end
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    return
  end
  if parent_controller:IsTeamMember(self._character_id) then
    parent_controller:RemoveTeamMember(self._character_id)
  else
    parent_controller:AddTeamMember(self._character_id)
  end
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:GetCharacterID()
  return self._character_id
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:SetCharacterID(character_id)
  if self._character_id ~= character_id then
    self:SetWidgetLuaBindingValue("Img_Select_RenderOpacity", 0)
  end
  self._character_id = character_id
  self:Update()
end

function c_UMG_DungeonTestUI_CharacterHeadIcon:Update()
  if self._character_id == nil then
    self:_CancelHeadIconLoad()
    self:_CancelRareIconLoad()
    self:_CancelElementIconLoad()
    self:SetWidgetLuaBindingValue("Txt_Info_Text", "")
    self:SetWidgetLuaBindingValue("Img_Select_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Decrease_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local character_public_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, self._character_id)
  if nil == character_public_cfg then
    character_public_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, 1001)
  end
  local character_client_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, self._character_id)
  if nil == character_client_cfg then
    character_client_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, 1001)
  end
  local head_icon_path = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(self._character_id)
  if nil ~= head_icon_path then
    self:LoadIcon(head_icon_path, self, self._OnHeadIconLoaded)
  else
    self:_CancelHeadIconLoad()
  end
  local rare_icon_path = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, nil ~= character_public_cfg and character_public_cfg.Rare_Type or _SP.DataManager.DataEnumTypeConfig.ItemRare.White)
  if nil ~= rare_icon_path then
    self:LoadIcon(rare_icon_path, self, self._OnRareIconLoaded)
  else
    self:_CancelRareIconLoad()
  end
  local element_client_cfg = nil ~= character_public_cfg and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, character_public_cfg.Element_Type) or nil
  if nil ~= element_client_cfg and nil ~= element_client_cfg.ElementIconColor then
    self:LoadIcon(element_client_cfg.ElementIconColor, self, self._OnElementIconLoaded)
  else
    self:_CancelElementIconLoad()
  end
  self:SetWidgetLuaBindingValue("Txt_Info_Text", string.format("%s(%d)", nil ~= character_client_cfg and _SP.MultiLanguageManager:GetLanguageTransData(character_client_cfg.Name) or "Unknown", self._character_id))
  self:SetWidgetLuaBindingValue("Img_Select_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local parent_controller = self:GetParentController()
  self:SetWidgetLuaBindingValue("Img_Decrease_Visibility", nil ~= parent_controller and parent_controller:IsTeamMember(self._character_id) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return c_UMG_DungeonTestUI_CharacterHeadIcon
