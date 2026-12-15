local c_UMG_PurchasePopup_Equipment_Core = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Base")

function c_UMG_PurchasePopup_Equipment_Core:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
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
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Slider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PurchasePopup_ExchangeCount_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PurchasePopup_ExchangeCount_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemPopup_Icon_Overlay_CharEquipment_Refine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Icon_Identity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Icon_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipSkill_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:OnInitialize_Base()
  self.Handle_MainAttrData = nil
  self.Handle_OtherAttrData = nil
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  if not self.OutsideAttributeModule then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OutsideAttributeModule is nil")
  end
end

function c_UMG_PurchasePopup_Equipment_Core:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_PurchasePopup_Equipment_Core:OnShow()
  self:OnShow_Base()
  if self.GoodsClickPopupCommonSys.PlayerDetailDataModule == nil then
    _SP.Logger.LogWarn("c_UMG_PurchasePopup_Equipment_Core:OnShow : PlayerDetailDataModule is nil")
    return
  end
  self:InitGoodsIcon(self.GoodsClickPopupCommonSys:GetGoodsIcon())
  self:InitGoodsTitle(self.GoodsClickPopupCommonSys:GetGoodsName())
  self:InitItemDesc()
  self:SetEquipmentItemData(self.GoodsClickPopupCommonSys:GetItemInfoData())
  self:RegisterTick_Base()
end

function c_UMG_PurchasePopup_Equipment_Core:OnHidden()
  self:OnHidden_Base()
  if self.BindEquipMainAttrID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindEquipMainAttrID)
    self.BindEquipMainAttrID = nil
  end
  if self.BindEquipSubAttrID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindEquipSubAttrID)
    self.BindEquipSubAttrID = nil
  end
end

function c_UMG_PurchasePopup_Equipment_Core:LeftContextLogicByData(ItemData, IsEquipRefine)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Identity_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Element_Visibility", UE.ESlateVisibility.Collapsed)
  if IsEquipRefine then
    local EquipSubAttr = self.EquipmentData.SubAttributes or {}
    local AttrNum = _SP.SPUtil.CountTableNum(EquipSubAttr)
    local RefineMax = self.GoodsClickPopupCommonSys.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax()
    RefineMax = (RefineMax or 5) * AttrNum
    local RefineLv = 0
    for i = 1, AttrNum do
      RefineLv = RefineLv + self.EquipmentData:GetRefineLevel(i)
    end
    local Index = 0
    if 0 == RefineLv then
      Index = 0
    elseif RefineLv == RefineMax then
      Index = 5
    else
      Index = 3
    end
    local Refine_Item = self.WidgetBP.ItemPopup_Icon.Refine_Item
    for i = 1, 5 do
      if i <= Index then
        Refine_Item["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Refine_Item["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_Overlay_CharEquipment_Refine_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_Overlay_CharEquipment_Refine_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_PurchasePopup_Equipment_Core:InitItemDesc()
  local BackgroundDesc = self.GoodsClickPopupCommonSys:GetGoodsBackgroundDesc()
  if nil ~= BackgroundDesc and "" ~= BackgroundDesc and -1 ~= BackgroundDesc then
    local TextBgDesc = _SP.MultiLanguageManager:GetLanguageTransData(BackgroundDesc)
    self:SetWidgetLuaBindingValue("ItemDesc_Text_PropDescription_Text", TextBgDesc)
  else
    self:SetWidgetLuaBindingValue("ItemDesc_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_PurchasePopup_Equipment_Core:SetEquipmentItemData(ItemData)
  local PlayerDetailDataModule = self.GoodsClickPopupCommonSys.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_Popup_PropsTipsV2:SetEquipmentItemData : PlayerDetailDataModule is nil")
    return
  end
  local item_id = ItemData.ItemID
  local EquipmentData = PlayerDetailDataModule:CreatePreviewEquipmentDataByItemID(item_id)
  if not EquipmentData then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetEquipmentItemData : EquipmentData is nil, item_id = " .. item_id)
    return
  end
  self:SetWidgetLuaBindingValue("Switcher_ItemType_ActiveWidgetIndex", 4)
  local IsEquipRefine = PlayerDetailDataModule:IsMainEquipmentRefineFunctionUnlocked()
  self.EquipmentData = EquipmentData
  self:LeftContextLogicByData(ItemData, IsEquipRefine)
  self.EquipMainAttr = EquipmentData.MainAttributes or {}
  self.EquipSubAttr = EquipmentData.SubAttributes or {}
  local ParentWidget = self.WidgetBP.AttrUniFallView
  self.UniFallViewMainWidget = ParentWidget.UniFallView_AttrText_P
  if not self.BindEquipMainAttrID then
    self.BindEquipMainAttrID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.UniFallViewMainWidget.BP_OnEntryInitialized, self, self.EquipMainAttrEntryInitialized)
  end
  self.UniFallViewSubWidget = ParentWidget.UniFallView_AttrText_S
  if not self.BindEquipSubAttrID then
    self.BindEquipSubAttrID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.UniFallViewSubWidget.BP_OnEntryInitialized, self, self.EquipSubAttrEntryInitialized)
  end
  self.UniFallViewMainWidget:BP_SetListItems(#self.EquipMainAttr)
  self.UniFallViewSubWidget:BP_SetListItems(#self.EquipSubAttr)
  local IsShowLine = #self.EquipMainAttr + #self.EquipSubAttr > 0
  self:SetWidgetLuaBindingValue("AttrUniFallView_Img_Line_Visibility", IsShowLine and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local EquipmentDataLevel = EquipmentData.Level
  self:SetWidgetLuaBindingValue("ItemPopup_Title_Text_Desc_Text", _SP.MultiLanguageManager:GetLanguageTransData(ItemData.TypeDesc))
  local EquipTID = EquipmentData.ItemTID or 0
  local MainEquipAffixData = PlayerDetailDataModule:GetMainEquipmentClientConfig(EquipTID)
  if not MainEquipAffixData then
    _SP.Logger.LogWarn("c_UMG_PurchasePopup_Equipment_Core:SetEquipmentItemData MainEquipAffixData is nil, EquipTID = " .. EquipTID)
  else
    self:SetWidgetLuaBindingLocalizedText("EquipSkill_Text_EffectName_Text", 1011900017)
    self:SetWidgetLuaBindingValue("EquipSkill_Text_EffectDesc_Text", PlayerDetailDataModule:GetMainEquipmentAffixDesc(EquipTID, true))
  end
  self:SetWidgetLuaBindingValue("EquipSkill_Visibility", MainEquipAffixData and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local IsEquipEnchant = PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
  local HasAnyEnchant = EquipmentData:HasAnyEnchant()
  if IsEquipEnchant and HasAnyEnchant then
    self:SetWidgetLuaBindingLocalizedText("EquipEnchant_Equipment_Core_Text_EffectName_Text", 1011910046)
    local EquipEnchant_Equipment_Core = self.WidgetBP.EquipEnchant
    local WidgetNamePrefix = "Text_EffectDesc_"
    local EnchantIDs = EquipmentData.EnchantIDs or {}
    for i = 1, 4 do
      local EnchantID = EnchantIDs[i] or 0
      if EnchantID > 0 then
        EquipEnchant_Equipment_Core[WidgetNamePrefix .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        local EnchantLevel = EquipmentData:GetEnchantLevel(i) or 0
        local Desc = PlayerDetailDataModule:GetMainEquipmentEnchantEffectDesc(EnchantID, EnchantLevel)
        EquipEnchant_Equipment_Core[WidgetNamePrefix .. i]:SetText(Desc)
      else
        EquipEnchant_Equipment_Core[WidgetNamePrefix .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    self:SetWidgetLuaBindingValue("EquipEnchant_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("EquipEnchant_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_PurchasePopup_Equipment_Core:EquipMainAttrEntryInitialized(DelegateID, Index, Widget)
  self:SetEquipAttrContent(self.EquipMainAttr, Widget, Index, true, "EquipMain")
end

function c_UMG_PurchasePopup_Equipment_Core:EquipSubAttrEntryInitialized(DelegateID, Index, Widget)
  self:SetEquipAttrContent(self.EquipSubAttr, Widget, Index, false, "EquipSub")
end

function c_UMG_PurchasePopup_Equipment_Core:SetEquipAttrContent(EquipAttrList, Widget, Index, IsMainAttr, LogFlag)
  if not self.OutsideAttributeModule then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:EquipMainAttrEntryInitialized self.OutsideAttributeModule   is nil")
    return
  end
  local UniFallViewWidget = IsMainAttr and self.UniFallViewMainWidget or self.UniFallViewSubWidget
  if not UniFallViewWidget then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:EquipMainAttrEntryInitialized UniFallViewWidget   is nil")
    return
  end
  local LuaIndex = Index + 1
  local AttrData = EquipAttrList and EquipAttrList[LuaIndex]
  if not AttrData then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetEquipAttrContent logFlag = %s: AttrData is nil, LuaIndex = %s", LogFlag, tostring(LuaIndex))
    return
  end
  local AttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, AttrData)
  if not AttrConfig or not AttrConfig.ShowName then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetEquipAttrContent logFlag = %s: AttrConfig is nil, AttributeType = %s", LogFlag, tostring(AttrData.Type))
    return
  end
  local IconPath = self.OutsideAttributeModule:GetAttributeIconPath(AttrConfig.ID) or ""
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.Icon_Attribute)
  Widget.Text_Attribute:SetText(AttrConfig.ShowName)
  local Value = AttrConfig.Value or AttrConfig.ValueBefore
  Widget.Text_AttributeValue:SetText(Value)
end

function c_UMG_PurchasePopup_Equipment_Core:OnSuitListEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local SuitID = self.SuitIDList and self.SuitIDList[LuaIndex]
  if not SuitID then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnSuitListEntryInitialized: SuitID is nil, Index = %s", tostring(Index))
    return
  end
  local SuitTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable, SuitID)
  if not SuitTable then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnSuitListEntryInitialized: SuitTable is nil, SuitID = %s", tostring(SuitID))
    return
  end
  Widget.Text_EffectName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SuitTable.Name))
  local Desc = self.GoodsClickPopupCommonSys.PlayerDetailDataModule:GetSubEquipmentSuitEffectDesc(SuitID, LuaIndex, true)
  Widget.Text_EffectDesc:SetText(Desc)
end

return c_UMG_PurchasePopup_Equipment_Core
