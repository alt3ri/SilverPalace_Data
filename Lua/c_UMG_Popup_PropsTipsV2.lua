local c_UMG_Popup_PropsTipsV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_PropsTipsV2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemPopup_Icon_SW_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemPopup_Icon_Icon_Identity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Icon_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_QuantityTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Quantity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_ItemType_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemTarget_Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Character_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Basic_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Consumable_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Equipment_Core_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Equipment_Core_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Equipment_Core_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveId_Motive_Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Motive_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Motive_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipSkill_Equipment_Core_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Equipment_Core_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Character_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveEffect_Motive_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveId_Motive_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEffect_Equipment_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FoodEffect_Consumable_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Character_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Basic_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemTarget_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Consumable_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_Equipment_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_Equipment_Core_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_Motive_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Overlay_CharEquipment_Refine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GetMethodLuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GetMethod)
  if not self.GetMethodLuaObject then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:GetMethodLuaObject is nil")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:PlayerDetailDataModule is nil")
  end
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  if not self.OutsideAttributeModule then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OutsideAttributeModule is nil")
  end
  self.SelectedIndex = 1
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700178)
  self.BindScrollBarChangedID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ScrollBox.SPScrollBox.OnScrollBarVisibilityChanged, self, self.OnScrollBarVisibilityChanged)
end

function c_UMG_Popup_PropsTipsV2:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindScrollBarChangedID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindScrollBarChangedID)
    self.BindScrollBarChangedID = nil
  end
  self:UnBindAllEvent()
end

function c_UMG_Popup_PropsTipsV2:_SetItemDescription(KeyName, DescID, DescParams)
  if type(DescParams) == "string" and "" ~= DescParams then
    DescParams = _SP.SPUtil.split(DescParams, "#", true)
  end
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.WidgetBP.ItemInfo_Basic.Text_Description, DescID)
  if bHasTranslated then
    if type(DescParams) == "table" and #DescParams > 0 then
      self:SetWidgetLuaBindingValue(KeyName, _SP.LocalizeUtil.FormatText(TransContent, table.unpack(DescParams)))
    else
      self:SetWidgetLuaBindingValue(KeyName, TransContent)
    end
  elseif type(DescParams) == "table" and #DescParams > 0 then
    self:SetWidgetLuaBindingLocalizedText(KeyName, DescID, nil, table.unpack(DescParams))
  else
    self:SetWidgetLuaBindingLocalizedText(KeyName, DescID)
  end
end

function c_UMG_Popup_PropsTipsV2:OnScrollBarVisibilityChanged(DelegateID)
  local ScrollWidget = self.WidgetBP.ScrollBox.SPScrollBox
  if ScrollWidget then
    local TempVal = ScrollWidget:GetViewFraction()
    self.IsNeedScrollBar = 1 ~= TempVal
    self:ResetNavigationContextIdByState()
  end
end

function c_UMG_Popup_PropsTipsV2:Common_In_OnAnimationEnd()
  self:ResetNavigationContextIdByState()
  self.Super.Super.Common_In_OnAnimationEnd(self)
end

function c_UMG_Popup_PropsTipsV2:OnShow()
  if self.GetMethodLuaObject then
    self.GetMethodLuaObject:BindHoverEvent_JumpBtn(self, self.ScrollGetMethodToView)
  end
  self.WidgetBP.ScrollBox.SPScrollBox:SetSPScrollOffset(0)
end

function c_UMG_Popup_PropsTipsV2:OnHidden()
  self:UnBindAllEvent()
  self.ItemDataList = {}
  self.ItemNumList = {}
  self.ItemIdIntTab = {}
  self.SuitIDList = {}
  self.MotiveMainAttr = {}
  self.MotiveSubAttr = {}
  self.EquipMainAttr = {}
  self.EquipSubAttr = {}
  self.FoodAttrDescTextList = {}
  self.ItemLen = 0
  self.SelectedIndex = 1
  self.SwitcherHandle = nil
  if self.GetMethodLuaObject then
    self.GetMethodLuaObject:UnBindHoverEvent_JumpBtn()
  end
end

function c_UMG_Popup_PropsTipsV2:UnBindAllEvent()
  local DelegateNames = {
    "BindFoodEffectID",
    "BindMotiveMainAttrID",
    "BindMotiveSubAttrID",
    "BindEquipMainAttrID",
    "BindEquipSubAttrID",
    "BindSuitID"
  }
  for _, Name in ipairs(DelegateNames) do
    local Handle = self[Name]
    if Handle then
      _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
      self[Name] = nil
    end
  end
end

function c_UMG_Popup_PropsTipsV2:InitData(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local SourceParams = Params
  if self.SwitcherHandle then
    SourceParams = Params.ActiveParams.CommonPropsTips
  end
  local ItemIdIntTab = SourceParams.ItemListIds or {}
  local ItemNumList = SourceParams.ItemNumList or {}
  self.ItemLen = #ItemIdIntTab
  if self.ItemLen <= 0 then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2 :ItemIdIntTab is empty")
    return
  end
  self.ItemIdIntTab = {}
  self.ItemDataList = {}
  for i = 1, self.ItemLen do
    self.ItemIdIntTab[i] = ItemIdIntTab[i]
  end
  self.ItemNumList = ItemNumList
  self.IsShowJumpLocked = SourceParams.isShowJumpLocked or false
  self:SetSelectedItemData(SourceParams.CurClickIndex or 1)
  self:BottomContentShowLogic()
end

function c_UMG_Popup_PropsTipsV2:BottomContentShowLogic()
  self.WidgetBP:WBP_ShowItemList(self.ItemLen > 1)
  self.WidgetBP.UniFallView_Item:BP_SetListItems(self.ItemLen)
end

function c_UMG_Popup_PropsTipsV2:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:BindEvent_UniFallView_Item_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:BindEvent_UniFallView_Item_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  local ItemID = self.ItemIdIntTab[LuaIndex]
  EntryController:InitView()
  local BottomText = 0
  if self.ItemNumList[LuaIndex] and self.ItemNumList[LuaIndex] > 0 then
    BottomText = self.ItemNumList[LuaIndex] or 0
  end
  EntryController:SetItemID(ItemID, BottomText)
  EntryController:SetSelect(self.SelectedIndex == LuaIndex)
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedItem, 0, LuaIndex)
end

function c_UMG_Popup_PropsTipsV2:BindEvent_UniFallView_Item_BP_OnEntryReleased(Index, Widget, EntryControllerID)
end

function c_UMG_Popup_PropsTipsV2:OnClickedItem(DelegateID, LuaIndex)
  if self.SelectedIndex == LuaIndex then
    return
  end
  local OldWidget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(self.SelectedIndex - 1)
  if OldWidget then
    OldWidget:WBPSetSelect(false)
  end
  local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    Widget:WBPSetSelect(true)
  end
  self:PlayAnimation("Anim_Change")
  self:SetSelectedItemData(LuaIndex)
end

function c_UMG_Popup_PropsTipsV2:BindEvent_Btn_Left_ButtonClickedEvent()
  local AimIndex = self.SelectedIndex - 1
  if AimIndex <= 0 then
    AimIndex = self.ItemLen
  end
  self:OnClickedItem(0, AimIndex)
end

function c_UMG_Popup_PropsTipsV2:BindEvent_Btn_Right_ButtonClickedEvent()
  local AimIndex = self.SelectedIndex + 1
  if AimIndex > self.ItemLen then
    AimIndex = 1
  end
  self:OnClickedItem(0, AimIndex)
end

function c_UMG_Popup_PropsTipsV2:SetSelectedItemData(SelectedIndex)
  local ItemID = self.ItemIdIntTab[SelectedIndex]
  if not ItemID then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetSelectedItemData : ItemID is nil, SelectedIndex = " .. SelectedIndex)
    return
  end
  if not self.ItemDataList[SelectedIndex] then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local ItemData = ItemTableReader and ItemTableReader:GetItemInfoById(ItemID)
    if not ItemData then
      _SP.Logger.LogError("c_UMG_Popup_PropsTipsV2:SetSelectedItemData() ItemData is nil  ItemID = " .. ItemID)
      return
    end
    self.ItemDataList[SelectedIndex] = ItemData
  end
  self.SelectedItemData = self.ItemDataList[SelectedIndex]
  self.SelectedIndex = SelectedIndex
  self:ItemContentShowLogic()
  self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(self.SelectedIndex - 1)
end

function c_UMG_Popup_PropsTipsV2:ItemContentShowLogic()
  self:UnBindAllEvent()
  self:SetItemData()
end

function c_UMG_Popup_PropsTipsV2:SetItemData()
  local ItemData = self.SelectedItemData
  if not ItemData then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetItemData : ItemData is nil")
    return
  end
  local ItemType = ItemData.ItemType
  local FakeMotiveUseType = _SP.DataManager.DataEnumTypeConfig.UseEffectType.FakeMotive
  local bIsFakeMotive = ItemData.UseType == FakeMotiveUseType
  local MotiveData
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyBuff then
    self:SetConsumableItemData(ItemData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    self:SetCharacterItemData(ItemData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive or bIsFakeMotive then
    MotiveData = self:SetMotiveItemData(ItemData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
    self:SetEquipmentItemData(ItemData, false)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.MainEquipment then
    self:SetEquipmentItemData(ItemData, true)
  else
    self:SetBasicItemData(ItemData)
  end
  local ItemName = ItemData.Name or ""
  local BackgroundDesc = ItemData.BackgroundDesc
  if MotiveData and not bIsFakeMotive then
    ItemName = self.PlayerDetailDataModule:GetMotiveNameByTableID(MotiveData.ID, MotiveData.Level)
    BackgroundDesc = self.PlayerDetailDataModule:GetMotiveDescByTableID(MotiveData.ID)
  end
  if ItemData.ShowType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.WidgetBP.ItemPopup_Title.Text_Title, ItemName)
    if not bHasTranslated then
      self:SetWidgetLuaBindingLocalizedText("ItemPopup_Title_Text_Title_Text", ItemName)
    else
      self:SetWidgetLuaBindingValue("ItemPopup_Title_Text_Title_Text", TransContent)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("ItemPopup_Title_Text_Title_Text", ItemName)
  end
  if BackgroundDesc and "" ~= BackgroundDesc and -1 ~= BackgroundDesc then
    self:SetWidgetLuaBindingValue("Description_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Description_Text_PropDescription_Text", BackgroundDesc)
  else
    self:SetWidgetLuaBindingValue("Description_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.GetMethodLuaObject then
    self.GetMethodLuaObject:SetGetMethodByItemID(ItemData.ItemID, self.IsShowJumpLocked)
    self.GetMethodLuaObject:SetCloseSourceParam(self, "BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent")
    local IsExistMethod = self.GetMethodLuaObject:IsExistMethod()
    self:SetWidgetLuaBindingValue("Description_Img_Line_Visibility", IsExistMethod and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.IsExistMethod = IsExistMethod
    self:ResetNavigationContextIdByState()
  end
  self.WidgetBP.ScrollBox.SPScrollBox:SetSPScrollOffset(0)
end

function c_UMG_Popup_PropsTipsV2:ScrollGetMethodToView(LuaIndex)
  local Widget = self.WidgetBP.GetMethod.UniFallView_MethodList:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    self.WidgetBP.ScrollBox.SPScrollBox:SPScrollWidgetIntoView(Widget, true, UE.EDescendantScrollDestination.Center, 0)
  end
end

function c_UMG_Popup_PropsTipsV2:SetBasicItemData(ItemData)
  self:SetWidgetLuaBindingLocalizedText("ItemPopup_Title_Text_Desc_Text", ItemData.TypeDesc)
  self:SetWidgetLuaBindingValue("Switcher_ItemType_ActiveWidgetIndex", 1)
  self:_SetItemDescription("ItemInfo_Basic_Text_Description_Text", ItemData.Desc, ItemData.DescParams)
  self:SetWidgetLuaBindingValue("ItemInfo_Basic_Img_Line_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_SW_Icon_ActiveWidgetIndex", 0)
  self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Prop", "BaseColorTexture")
  local stateIndex = (ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddCharacterSkin or ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddVehicleSkin) and 0 or 1
  self:LeftContextLogicByData(ItemData, stateIndex, nil, nil)
end

function c_UMG_Popup_PropsTipsV2:SetConsumableItemData(ItemData)
  self:SetWidgetLuaBindingLocalizedText("ItemPopup_Title_Text_Desc_Text", ItemData.TypeDesc)
  self:SetWidgetLuaBindingValue("Switcher_ItemType_ActiveWidgetIndex", 2)
  self:_SetItemDescription("ItemInfo_Consumable_Text_Description_Text", ItemData.Desc, ItemData.DescParams)
  self.FoodAttrDescTextList = {}
  local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
  local BuffList = ItemData.AttrData and ItemData.AttrData.BuffList
  if not BuffList then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetConsumableItemData : ItemData.AttrData.BuffList is nil, ItemData.ItemID = " .. ItemData.item_id)
  elseif OutsideBuffModule then
    for index, buff_id in ipairs(BuffList) do
      self.FoodAttrDescTextList[index] = OutsideBuffModule:GetBuffDescText(buff_id) or ""
    end
  end
  local UniFallViewWidget = self.WidgetBP.FoodEffect_Consumable.UniFallView
  if not self.BindFoodEffectID then
    self.BindFoodEffectID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(UniFallViewWidget.BP_OnEntryInitialized, self, self.AttrDescEntryInitialized)
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.IconPath = ItemTableReader and ItemTableReader:GetShowEffectIconByID(ItemData.item_id) or {}
  UniFallViewWidget:BP_SetListItems(#self.FoodAttrDescTextList)
  self:SetWidgetLuaBindingValue("FoodEffect_Consumable_Img_Line_Visibility", #self.FoodAttrDescTextList > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ItemInfo_Consumable_Img_Line_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_SW_Icon_ActiveWidgetIndex", 0)
  self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Prop", "BaseColorTexture")
  self:LeftContextLogicByData(ItemData, 1, nil, nil)
end

function c_UMG_Popup_PropsTipsV2:AttrDescEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local DescText = self.FoodAttrDescTextList[LuaIndex]
  local IconPath = self.IconPath[LuaIndex]
  if not DescText or not IconPath then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:AttrDescEntryInitialized : DescText or IconPath is nil, LuaIndex = " .. LuaIndex)
    return
  end
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadUniFallViewIcon, self.WidgetBP.FoodEffect_Consumable.UniFallView, LuaIndex, "Buff_Icon")
  Widget.SPRichTextBlock:SetText(DescText)
end

function c_UMG_Popup_PropsTipsV2:SetCharacterItemData(ItemData)
  self:SetWidgetLuaBindingValue("ItemPopup_Title_Text_Desc_Text", "")
  self:SetWidgetLuaBindingValue("Switcher_ItemType_ActiveWidgetIndex", 0)
  self:_SetItemDescription("ItemTarget_Text_Target_Text", ItemData.Desc, ItemData.DescParams)
  self:SetWidgetLuaBindingValue("ItemInfo_Character_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ItemTarget_Img_Line_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ItemInfo_Character_Img_Line_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_SW_Icon_ActiveWidgetIndex", 1)
  self.IconLoader:LoadIcon(ItemData.HudIcon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Character", "BaseColorTexture")
  local CharacterID = tonumber(ItemData.Param[1])
  if not CharacterID then
    _SP.Logger.LogError("c_UMG_Popup_PropsTipsV2:SetCharacterItemData : CharacterID is nil")
    return
  end
  local IdentityIcon, ElementIcon = self:GetCharacterIconData(CharacterID)
  self:LeftContextLogicByData(ItemData, 0, IdentityIcon, ElementIcon)
end

function c_UMG_Popup_PropsTipsV2:SetMotiveItemData(ItemData)
  local bIsFakeMotive = ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.FakeMotive
  self:SetWidgetLuaBindingValue("Switcher_ItemType_ActiveWidgetIndex", 5)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_Popup_PropsTipsV2:SetMotiveItemData : PlayerDetailDataModule is nil")
    return
  end
  local MotiveData = self.PlayerDetailDataModule:BuildMotivePreviewData(ItemData.item_id)
  if not MotiveData then
    _SP.Logger.LogError("c_UMG_Popup_PropsTipsV2:SetMotiveItemData : MotiveData is nil")
    return
  end
  local MotiveMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevelByTableID(MotiveData.ID, 0) or 0
  local levelText = _SP.MultiLanguageManager:GetLanguageTransData(1010700061)
  self:SetWidgetLuaBindingValue("ItemPopup_Title_Text_Desc_Text", levelText .. math.floor(MotiveData.Level) .. "/" .. math.floor(MotiveMaxLevel))
  local IdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, MotiveData.Identity)
  local IdentityIcon = IdentityData and IdentityData.IconPath or ""
  if bIsFakeMotive then
    self:LeftContextLogicByData(MotiveData, -1, IdentityIcon, nil)
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_SW_Icon_ActiveWidgetIndex", 0)
    self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Prop", "BaseColorTexture")
  else
    self:LeftContextLogicByData(MotiveData, 0, IdentityIcon, nil)
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_SW_Icon_ActiveWidgetIndex", 2)
    local MotiveIconPath = self.PlayerDetailDataModule:GetMotiveIconPathByTableID(MotiveData.ID, MotiveData.Level)
    self.IconLoader:LoadIcon(MotiveIconPath, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Weapon")
  end
  local MotiveAttrData = self.PlayerDetailDataModule:GetMotiveLevelUpAttributeByTableID(MotiveData.ID, MotiveData.Level, MotiveData.Break, MotiveData.Refine) or {}
  table.sort(MotiveAttrData, function(a, b)
    local AmainAttr = a.ID == MotiveData.MainAttribute and not a.IsPercentValue
    local BmainAttr = b.ID == MotiveData.MainAttribute and not b.IsPercentValue
    if AmainAttr ~= BmainAttr then
      return AmainAttr and not BmainAttr
    elseif a.order ~= b.order then
      return a.order < b.order
    elseif a.IsPercent ~= b.IsPercent then
      return a.IsPercent and not b.IsPercent
    end
    return false
  end)
  self.MotiveMainAttr = {}
  self.MotiveSubAttr = {}
  for _, attr in pairs(MotiveAttrData) do
    local AttrData = {
      Name = attr.ShowName,
      Value = attr.ValueAfter,
      IconPath = attr.Icon
    }
    if attr.ID == MotiveData.MainAttribute then
      self.MotiveMainAttr[#self.MotiveMainAttr + 1] = AttrData
    else
      self.MotiveSubAttr[#self.MotiveSubAttr + 1] = AttrData
    end
  end
  local UniFallViewMainWidget = self.WidgetBP.AttrUniFallView_Motive.UniFallView_AttrText_P
  if not self.BindMotiveMainAttrID then
    self.BindMotiveMainAttrID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(UniFallViewMainWidget.BP_OnEntryInitialized, self, self.MotiveMainAttrEntryInitialized)
  end
  local UniFallViewSubWidget = self.WidgetBP.AttrUniFallView_Motive.UniFallView_AttrText_S
  if not self.BindMotiveSubAttrID then
    self.BindMotiveSubAttrID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(UniFallViewSubWidget.BP_OnEntryInitialized, self, self.MotiveSubAttrEntryInitialized)
  end
  UniFallViewMainWidget:BP_SetListItems(#self.MotiveMainAttr)
  UniFallViewSubWidget:BP_SetListItems(#self.MotiveSubAttr)
  local IsShowAttrLine = #self.MotiveMainAttr + #self.MotiveSubAttr > 0
  self:SetWidgetLuaBindingValue("AttrUniFallView_Motive_Img_Line_Visibility", IsShowAttrLine and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("MotiveId_Motive_Text_Target_Text", 1010900037, _SP.LocalizeUtil.LocalizeMark(0), IdentityData and IdentityData.Name or "")
  local MotiveRefine = MotiveData.Refine
  self:SetWidgetLuaBindingLocalizedText("MotiveEffect_Motive_Text_EffectName_Text", 1010700079, nil, MotiveRefine)
  local MotiveEffectDesc, MotiveEffectParams = self.PlayerDetailDataModule:GetMotiveEffectDescByTableID(MotiveData.EffectID)
  if -1 ~= MotiveEffectDesc then
    self:SetWidgetLuaBindingLocalizedText("MotiveEffect_Motive_Text_EffectDesc_Text", MotiveEffectDesc, nil, table.unpack(MotiveEffectParams))
  else
    _SP.Logger.LogCfgError("C_MotiveEffectTable", MotiveData.EffectID, nil, "c_UMG_Popup_PropsTipsV2:SetMotiveItemData: Motive effect not found, MotiveID=%s", tostring(MotiveData.ID))
  end
  self:SetWidgetLuaBindingValue("MotiveId_Motive_Img_Line_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("MotiveEffect_Motive_Img_Line_Visibility", bIsFakeMotive and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  return MotiveData
end

function c_UMG_Popup_PropsTipsV2:MotiveMainAttrEntryInitialized(DelegateID, Index, Widget)
  self:SetMotiveAttrContent(self.MotiveMainAttr, Widget, Index, self.WidgetBP.AttrUniFallView_Motive.UniFallView_AttrText_P, "MotiveMainAttr")
end

function c_UMG_Popup_PropsTipsV2:MotiveSubAttrEntryInitialized(DelegateID, Index, Widget)
  self:SetMotiveAttrContent(self.MotiveSubAttr, Widget, Index, self.WidgetBP.AttrUniFallView_Motive.UniFallView_AttrText_S, "MotiveSubAttr")
end

function c_UMG_Popup_PropsTipsV2:SetMotiveAttrContent(MotiveAttrList, Widget, Index, UniFallViewWidget, LogFlag)
  local LuaIndex = Index + 1
  local MotiveAttrData = MotiveAttrList and MotiveAttrList[LuaIndex]
  if not MotiveAttrData then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetMotiveAttrContent LogFlag = %s: MotiveAttrData is nil, LuaIndex = %s", LogFlag, tostring(LuaIndex))
    return
  end
  local IconPath = MotiveAttrData.IconPath or ""
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadUniFallViewIcon, UniFallViewWidget, LuaIndex, "Icon_Attribute")
  Widget.Text_Attribute:SetText(MotiveAttrData.Name)
  Widget.Text_AttributeValue:SetText(MotiveAttrData.Value)
end

function c_UMG_Popup_PropsTipsV2:SetEquipmentItemData(ItemData, IsCore)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_Popup_PropsTipsV2:SetEquipmentItemData : PlayerDetailDataModule is nil")
    return
  end
  local item_id = ItemData.item_id
  local EquipmentData = self.PlayerDetailDataModule:CreatePreviewEquipmentDataByItemID(item_id)
  if not EquipmentData then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetEquipmentItemData : EquipmentData is nil, item_id = " .. item_id)
    return
  end
  self:SetWidgetLuaBindingValue("Switcher_ItemType_ActiveWidgetIndex", IsCore and 4 or 3)
  local IsEquipRefine = false
  if IsCore then
    IsEquipRefine = self.PlayerDetailDataModule:IsMainEquipmentRefineFunctionUnlocked()
  else
    IsEquipRefine = self.PlayerDetailDataModule:IsSubEquipmentRefineFunctionUnlocked()
  end
  self.EquipmentData = EquipmentData
  self:LeftContextLogicByData(ItemData, -1, nil, nil, IsEquipRefine)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_SW_Icon_ActiveWidgetIndex", 0)
  self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Prop", "BaseColorTexture")
  self.EquipMainAttr = EquipmentData.MainAttributes or {}
  self.EquipSubAttr = EquipmentData.SubAttributes or {}
  local ParentWidget = IsCore and self.WidgetBP.AttrUniFallView_Equipment_Core or self.WidgetBP.AttrUniFallView_Equipment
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
  local AttrLineBindName = IsCore and "AttrUniFallView_Equipment_Core_Img_Line_Visibility" or "AttrUniFallView_Equipment_Img_Line_Visibility"
  local IsShowLine = #self.EquipMainAttr + #self.EquipSubAttr > 0
  self:SetWidgetLuaBindingValue(AttrLineBindName, IsShowLine and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local EquipmentDataLevel = EquipmentData.Level
  self:SetWidgetLuaBindingValue("ItemPopup_Title_Text_Desc_Text", IsCore and _SP.MultiLanguageManager:GetLanguageTransData(ItemData.TypeDesc) or "lv." .. EquipmentDataLevel)
  if not IsCore then
    self.SuitIDList = {}
    local SuitID = self.PlayerDetailDataModule:GetSubEquipmentSuitID(EquipmentData.TID)
    if SuitID then
      table.insert(self.SuitIDList, SuitID)
    end
    if not self.BindSuitID then
      self.BindSuitID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.EquipEffect_Equipment.UniFallView.BP_OnEntryInitialized, self, self.OnSuitListEntryInitialized)
    end
    self.WidgetBP.EquipEffect_Equipment.UniFallView:BP_ResetItems(#self.SuitIDList)
    self:SetWidgetLuaBindingValue("EquipEffect_Equipment_Img_Line_Visibility", #self.SuitIDList > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    local EquipTID = EquipmentData.ItemTID or 0
    local MainEquipAffixData = self.PlayerDetailDataModule:GetMainEquipmentClientConfig(EquipTID)
    if not MainEquipAffixData then
      _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:SetEquipmentItemData MainEquipAffixData is nil, EquipTID = " .. EquipTID)
    else
      self:SetWidgetLuaBindingLocalizedText("EquipSkill_Equipment_Core_Text_EffectName_Text", 1011900017)
      self:SetWidgetLuaBindingValue("EquipSkill_Equipment_Core_Text_EffectDesc_Text", self.PlayerDetailDataModule:GetMainEquipmentAffixDesc(EquipTID, true))
    end
    self:SetWidgetLuaBindingValue("EquipSkill_Equipment_Core_Visibility", MainEquipAffixData and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    local IsEquipEnchant = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
    local HasAnyEnchant = EquipmentData:HasAnyEnchant()
    if IsEquipEnchant and HasAnyEnchant then
      self:SetWidgetLuaBindingLocalizedText("EquipEnchant_Equipment_Core_Text_EffectName_Text", 1011910046)
      local EquipSkill_Equipment_Core = self.WidgetBP.EquipEnchant_Equipment_Core
      local WidgetNamePrefix = "Text_EffectDesc_"
      local EnchantIDs = EquipmentData.EnchantIDs or {}
      for i = 1, 4 do
        local EnchantID = EnchantIDs[i] or 0
        if EnchantID > 0 then
          EquipSkill_Equipment_Core[WidgetNamePrefix .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          local EnchantLevel = EquipmentData:GetEnchantLevel(i) or 0
          local Desc = self.PlayerDetailDataModule:GetMainEquipmentEnchantEffectDesc(EnchantID, EnchantLevel)
          EquipSkill_Equipment_Core[WidgetNamePrefix .. i]:SetText(Desc)
        else
          EquipSkill_Equipment_Core[WidgetNamePrefix .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
      self:SetWidgetLuaBindingValue("EquipEnchant_Equipment_Core_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("EquipEnchant_Equipment_Core_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Popup_PropsTipsV2:EquipMainAttrEntryInitialized(DelegateID, Index, Widget)
  self:SetEquipAttrContent(self.EquipMainAttr, Widget, Index, true, "EquipMain")
end

function c_UMG_Popup_PropsTipsV2:EquipSubAttrEntryInitialized(DelegateID, Index, Widget)
  self:SetEquipAttrContent(self.EquipSubAttr, Widget, Index, false, "EquipSub")
end

function c_UMG_Popup_PropsTipsV2:SetEquipAttrContent(EquipAttrList, Widget, Index, IsMainAttr, LogFlag)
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
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadUniFallViewIcon, UniFallViewWidget, LuaIndex, "Icon_Attribute")
  Widget.Text_Attribute:SetText(AttrConfig.ShowName)
  local Value = AttrConfig.Value or AttrConfig.ValueBefore
  Widget.Text_AttributeValue:SetText(Value)
end

function c_UMG_Popup_PropsTipsV2:OnSuitListEntryInitialized(DelegateID, Index, Widget)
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
  local Desc = self.PlayerDetailDataModule:GetSubEquipmentSuitEffectDesc(SuitID, LuaIndex, true)
  Widget.Text_EffectDesc:SetText(Desc)
end

function c_UMG_Popup_PropsTipsV2:LeftContextLogicByData(ItemData, StateIndex, IdentityIcon, ElementIcon, IsEquipRefine)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_CornerTag_Discount_Visibility", UE.ESlateVisibility.Collapsed)
  if IdentityIcon then
    self.IconLoader:LoadIcon(IdentityIcon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Identity")
  end
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Identity_Visibility", IdentityIcon and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if ElementIcon then
    self.IconLoader:LoadIcon(ElementIcon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Icon_Element")
  end
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Element_Visibility", ElementIcon and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.PopupBig_2K, tonumber(ItemData.Rare))
  if RareIconPath then
    self.IconLoader:LoadIcon(RareIconPath, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon, "Img_Quality")
  else
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTips:UpdateCurSelectedInfo : Item RareIconPath  is nil")
  end
  if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.HomeFurniture then
    local DecorationItemID = ItemData.Param and ItemData.Param[1]
    local P_HomeDecorationItemDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HomeDecorationItemTable, DecorationItemID)
    if P_HomeDecorationItemDataRow then
      self:SetCornerTag(self.WidgetBP.ItemPopup_Icon, P_HomeDecorationItemDataRow.SizeType)
    end
  else
    self.WidgetBP.ItemPopup_Icon.CornerTag_Size:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if IsEquipRefine then
    local EquipSubAttr = self.EquipmentData.SubAttributes or {}
    local AttrNum = _SP.SPUtil.CountTableNum(EquipSubAttr)
    local IsCore = self.EquipmentData.IsMainEquipment
    local RefineMax = IsCore and self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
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
  if -1 == StateIndex then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", StateIndex)
  if 1 == StateIndex then
    if ItemData.HoldNum and 1 == ItemData.HoldNum then
      self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
      return
    end
    local ItemNum = 0
    local TitleTextID
    if #self.ItemNumList > 0 then
      ItemNum = self.ItemNumList[self.SelectedIndex] or 0
      if ItemNum > 0 then
        TitleTextID = 1010700138
      end
    else
      local ItemID = tonumber(ItemData.item_id)
      ItemNum = self:_GetOwnedItemNum(ItemID)
      TitleTextID = 1010700072
    end
    if TitleTextID then
      self:SetWidgetLuaBindingValue("Text_Quantity_Text", ItemNum)
      self:SetWidgetLuaBindingLocalizedText("Text_QuantityTitle_Text", TitleTextID)
    end
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", TitleTextID and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Popup_PropsTipsV2:_GetOwnedItemNum(ItemID)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local UseEffectType = ItemTableReader and ItemTableReader:GetItemUseEffectTypeByID(ItemID) or 0
  local UseEffectTypeEnum = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  if UseEffectType == UseEffectTypeEnum.ConvertFurniture then
    local HomesteadModule = self:GetOtherSubModule("Homestead")
    if nil ~= HomesteadModule then
      return HomesteadModule:GetFurnitureCountByItemID(ItemID) or 0
    end
    local HouseModule = self:GetOtherSubModule("House")
    return nil ~= HouseModule and HouseModule:GetFurnitureCountByItemID(ItemID) or 0
  end
  if not self.PlayerDetailDataModule then
    return 0
  end
  if UseEffectType == UseEffectTypeEnum.AddCharacterSkin then
    local SkinID = self.PlayerDetailDataModule:GetSkinIDByUnlockItemID(ItemID)
    return SkinID and self.PlayerDetailDataModule:IsCharacterSkinUnlocked(SkinID) and 1 or 0
  elseif UseEffectType == UseEffectTypeEnum.AddVehicleSkin then
    local VehicleModule = self:GetOtherSubModule("Vehicle")
    return VehicleModule and VehicleModule:IsHorseSkinOwnedByItemID(ItemID) and 1 or 0
  end
  return self.PlayerDetailDataModule:GetItemCount(ItemID) or 0
end

function c_UMG_Popup_PropsTipsV2:BindEvent_Btn_Preview_ButtonClickedEvent()
  local ItemData = self.SelectedItemData
  if ItemData then
    local ItemType = ItemData.ItemType
    if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
      if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
        local PopupModule = self:GetOtherSubModule("Popup")
        if PopupModule then
          PopupModule:ShowToastWidgetByID(1010900093)
        end
        return
      end
      self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
      local CharacterID = tonumber(ItemData.Param[1])
      self.SwitcherHandle = _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {CharacterID = CharacterID}, "Preview")
    elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
      local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
      if not ItemTableReader then
        _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:BindEvent_Btn_Preview_ButtonClickedEvent : ItemTableReader is nil")
        return
      end
      local PreviewItemList = {}
      for _, v in pairs(self.ItemIdIntTab) do
        local ItemData = ItemTableReader and ItemTableReader:GetItemInfoById(v)
        if ItemData and ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddMotive then
          PreviewItemList[#PreviewItemList + 1] = ItemData.Param and ItemData.Param[1]
        end
      end
      local Args = {
        PreviewItemID = tonumber(ItemData.Param[1]),
        PreviewItemList = PreviewItemList
      }
      _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterMotivePreviewUI", Args, "CharacterMotivePreviewUI")
      self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
    elseif ItemData.UseType and ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddCharacterSkin then
      _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterSkin", {
        ItemID = ItemData.ItemID
      })
      self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
    elseif ItemData.UseType and ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddVehicleSkin then
      _SP.SystemFunctionController:SwitchGroupByUserOperation("VehicleUI", {
        bSingleItemPreview = true,
        ItemID = ItemData.ItemID
      }, "VehicleUI")
      self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
    end
  else
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:BindEvent_Btn_Preview_ButtonClickedEvent : self.SelectedItemData is nil")
  end
end

function c_UMG_Popup_PropsTipsV2:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Popup_PropsTipsV2:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_Popup_PropsTipsV2:OnLoadIcon(IconTexture, Widget, IconName, MaterialParam)
  if not IconTexture then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : IconTexture is nil")
    return
  end
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : Widget is nil")
    return
  end
  if IconName and Widget[IconName] then
    if MaterialParam then
      local ImageMaterial = Widget[IconName]:GetDynamicMaterial()
      if ImageMaterial then
        ImageMaterial:SetTextureParameterValue(MaterialParam, IconTexture)
      else
        _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : ImageMaterial is nil")
      end
    else
      Widget[IconName]:SetBrushFromTexture(IconTexture)
    end
  else
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : IconName is nil")
  end
end

function c_UMG_Popup_PropsTipsV2:OnLoadUniFallViewIcon(IconTexture, UniFallViewWidget, LuaIndex, IconName)
  if not IconTexture then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : IconTexture is nil")
    return
  end
  if not UniFallViewWidget then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : Widget is nil")
    return
  end
  local Widget = UniFallViewWidget:GetEntryWidgetFromItem(LuaIndex - 1)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : Widget is nil")
    return
  end
  if IconName and Widget[IconName] then
    Widget[IconName]:SetBrushFromTexture(IconTexture)
  else
    _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2:OnLoadIcon : IconName is nil")
  end
end

function c_UMG_Popup_PropsTipsV2:GetCharacterIconData(CharacterID)
  local DBConfig = _SP.DataManager.DBConfig
  local EnumConfig = _SP.DataManager.DataEnumTypeConfig
  local CharacterConfig = CharacterID and _SP.DataManager:GetTableRowByID(DBConfig.TableType.P_CharacterTable, CharacterID)
  local IdentityType = CharacterConfig and CharacterConfig.Identity_Type or EnumConfig.IdentityType.Hero
  local IdentityConfig = _SP.DataManager:GetTableRowByID(DBConfig.TableType.C_IdentityTable, IdentityType)
  local ElementType = CharacterConfig and CharacterConfig.Element_Type or EnumConfig.ElementType.Fire
  local ElementConfig = _SP.DataManager:GetTableRowByID(DBConfig.TableType.C_CharacterElementTable, ElementType)
  return IdentityConfig and IdentityConfig.IconPath or "", ElementConfig and ElementConfig.ElementIconColor or ""
end

function c_UMG_Popup_PropsTipsV2:GetNavigationContextIdByState()
  if self.IsExistMethod and self.IsNeedScrollBar then
    return 1
  elseif not self.IsExistMethod and self.IsNeedScrollBar then
    return 2
  elseif self.IsExistMethod and not self.IsNeedScrollBar then
    return 3
  elseif not self.IsExistMethod and not self.IsNeedScrollBar then
    return 4
  end
end

function c_UMG_Popup_PropsTipsV2:ResetNavigationContextIdByState()
  local ID = self:GetNavigationContextIdByState()
  if self.CurNavigationContextID ~= ID then
    self.CurNavigationContextID = ID
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, ID, true)
  end
end

function c_UMG_Popup_PropsTipsV2:SetCornerTag(ItemListChild, SizeType)
  local SizeEnum = _SP.DataManager.DataEnumTypeConfig.HomeDecorationSizeType
  local SizeTexts = {
    [SizeEnum.XS] = "XS",
    [SizeEnum.S] = "S",
    [SizeEnum.M] = "M",
    [SizeEnum.L] = "L",
    [SizeEnum.XL] = "XL",
    [SizeEnum.XXL] = "XXL",
    [SizeEnum.XXXL] = "XXXL"
  }
  local SizeText = SizeTexts[SizeType]
  ItemListChild.CornerTag_Size.Text_Size:SetText(SizeText or "")
  local SizeVisibility = SizeText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ItemListChild.CornerTag_Size:SetVisibility(SizeVisibility)
end

return c_UMG_Popup_PropsTipsV2
