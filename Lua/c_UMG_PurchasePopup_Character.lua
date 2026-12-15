local c_asePopup_Character = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Base")

function c_asePopup_Character:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_Icon_Character_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Slider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PurchasePopup_ExchangeCount_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PurchasePopup_ExchangeCount_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTarget_Text_Target_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Icon_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Icon_Identity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self:OnInitialize_Base()
end

function c_asePopup_Character:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_asePopup_Character:OnShow()
  self:OnShow_Base()
  local ItemInfo = self.GoodsClickPopupCommonSys:GetItemInfoData()
  local CharacterID = ItemInfo and ItemInfo.Param and ItemInfo.Param[1]
  local CharacterInfo = CharacterID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID) or nil
  self:InitGoodsIcon(self.GoodsClickPopupCommonSys:GetGoodsIcon())
  local CharacterItemName = CharacterInfo and CharacterInfo.Name or self.GoodsClickPopupCommonSys:GetGoodsName()
  self:InitGoodsTitle(CharacterItemName)
  self:InitGoodsTypeTitle(_SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard)
  self:InitItemDesc()
  self:SetWidgetLuaBindingValue("ItemTarget_Text_Target_Visibility", UE.ESlateVisibility.Collapsed)
  self:InitElementAndIdentityIcon(self.GoodsClickPopupCommonSys:GetGoodsItemID())
  self:RegisterTick_Base()
end

function c_asePopup_Character:OnHidden()
  self:OnHidden_Base()
end

function c_asePopup_Character:InitGoodsIcon(Icon)
  self.WidgetBP.ItemPopup_Icon.SW_Icon:SetActiveWidgetIndex(1)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Character_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IconLoader:LoadIcon(Icon, self, self.OnLoadTexture, self.WidgetBP.ItemPopup_Icon.Icon_Character)
end

function c_asePopup_Character:InitElementAndIdentityIcon(characterID)
  local characterConfig = type(characterID) == "number" and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, characterID) or nil
  local ElementType = nil ~= characterConfig and characterConfig.Element_Type or _SP.DataManager.DataEnumTypeConfig.ElementType.Fire
  local identityType = nil ~= characterConfig and characterConfig.Identity_Type or _SP.DataManager.DataEnumTypeConfig.IdentityType.Hero
  local characterElementTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
  if characterElementTable then
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Element_Visibility", UE.ESlateVisibility.HitTestInvisible)
    self.IconLoader:LoadIcon(characterElementTable.ElementIconColor, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon.Icon_Element)
  end
  local identityTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, identityType)
  if identityTable and identityTable.IconPath and identityTable.IconPath ~= "" then
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Identity_Visibility", UE.ESlateVisibility.HitTestInvisible)
    self.IconLoader:LoadIcon(identityTable.IconPath, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon.Icon_Identity)
  end
end

return c_asePopup_Character
