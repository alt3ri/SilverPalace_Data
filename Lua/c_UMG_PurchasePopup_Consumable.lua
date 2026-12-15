local c_UMG_PurchasePopup_Consumable = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Base")

function c_UMG_PurchasePopup_Consumable:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_Icon_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FoodEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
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
    ItemDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self:OnInitialize_Base()
  self.Handle_AttrData = nil
end

function c_UMG_PurchasePopup_Consumable:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_PurchasePopup_Consumable:OnShow()
  self:OnShow_Base(true)
  self:InitGoodsCommonUI()
  self:InitItemDesc()
  self:OnShowSatietyItem(self.GoodsClickPopupCommonSys:GetItemInfoWithAttrData())
  self:RegisterTick_Base()
end

function c_UMG_PurchasePopup_Consumable:OnHidden()
  self:OnHidden_Base()
  if self.Handle_AttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_AttrData)
    self.Handle_AttrData = nil
  end
end

function c_UMG_PurchasePopup_Consumable:OnShowSatietyItem(ItemData)
  if not (ItemData and ItemData.AttrData) or not ItemData.AttrData.BuffList then
    self:SetWidgetLuaBindingValue("FoodEffect_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.attrDescTextList = {}
  local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
  local BuffList = ItemData.AttrData.BuffList
  if OutsideBuffModule and BuffList then
    for index, buff_id in ipairs(BuffList) do
      self.attrDescTextList[index] = OutsideBuffModule:GetBuffDescText(buff_id) or ""
    end
  end
  self.attrIconPath = {}
  local PlayerDetailDataModule = self.GoodsClickPopupCommonSys.PlayerDetailDataModule
  if PlayerDetailDataModule then
    local ItemTableReader = self.GoodsClickPopupCommonSys:GetItemTableReader()
    local iconList = ItemTableReader and ItemTableReader:GetShowEffectIconByID(ItemData.item_id)
    if iconList then
      _SP.CopyTable(iconList, self.attrIconPath)
    end
  end
  if self.attrDescTextList and _SP.SPUtil.CountTableNum(self.attrDescTextList) > 0 then
    self.Handle_AttrData = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FoodEffect.UniFallView.BP_OnEntryInitialized, self, self.AttrDescEntryInitialized)
    self.WidgetBP.FoodEffect.UniFallView:BP_SetListItems(_SP.SPUtil.CountTableNum(self.attrDescTextList))
  end
end

function c_UMG_PurchasePopup_Consumable:AttrDescEntryInitialized(delegateID, index, widget)
  index = index + 1
  local DescText = self.attrDescTextList and self.attrDescTextList[index]
  local iconPath = self.attrIconPath and self.attrIconPath[index]
  if not widget or not DescText then
    return
  end
  if widget.SPRichTextBlock then
    widget.SPRichTextBlock:SetText(DescText)
  end
  if widget.Buff_Icon and iconPath and "" ~= iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, widget.Buff_Icon)
  end
end

return c_UMG_PurchasePopup_Consumable
