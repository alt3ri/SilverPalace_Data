local c_UMG_CharacterMotive_SpecialTraining = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_SpecialTraining:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_PrimaryAttr_Image_AttributeIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharShow_PrimaryAttr_Text_Attribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_PrimaryAttr_Text_AttributeValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Deepen_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Deepen_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Motive_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.Popup = self:GetOtherSubModule("Popup")
  self.MotiveSubAttrData = {}
  self.ConsumeData = {}
  self.CurrencyData = {}
  self.ItemWidgetDelegateList = {}
  self.bindItemClick = {}
  self:SetWidgetLuaBindingLocalizedText("CharShow_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Btn_Deepen_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1010900158)
  self:SetWidgetLuaBindingLocalizedText("CharShow_IntroductionTitle_Text_Introduction_Text", 1011900019)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1010900186)
end

function c_UMG_CharacterMotive_SpecialTraining:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterMotive_SpecialTraining:OnShow()
  self:OnShowWidgetText()
  self.WidgetBP.CharShow_ConsumeProp.CharShow_MaterialCost:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterMotive_SpecialTraining:OnShowWidgetText()
  self.WidgetBinding.CharShow_IntroTitle_Text_Introduction_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900004)
  self.WidgetBinding.CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = 1
  self.WidgetBinding.Btn_Deepen_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900156)
end

function c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveInfo()
  local curMotiveUID = self.ParentSubModule:OnGetCurMotiveUID()
  if not curMotiveUID or 0 == curMotiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveInfo CurMotiveUID is nil or zero")
    return
  end
  self.CurMotiveData = self.PlayerDetailDataModule:GetMotiveData(curMotiveUID)
  if not self.CurMotiveData or 0 == _SP.SPUtil.CountTableNum(self.CurMotiveData) then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveInfo CurMotiveData is nil or empty curMotiveUID: " .. curMotiveUID)
    return
  end
  local curMotiveIcon = self.CurMotiveData:GetMotiveIconPath()
  if self.CurMotiveData.Rare ~= _SP.DataManager.DataEnumTypeConfig.ItemRare.Blue then
    self.WidgetBinding.SW_Motive_ActiveWidgetIndex = 1
    self.WidgetBP.Panel_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBinding.SW_Motive_ActiveWidgetIndex = 0
    self.WidgetBP.Panel_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
    local curMotiveSkinData = self.ParentSubModule:GetMotiveSkinData(self.CurMotiveData.ID)
    if curMotiveSkinData and curMotiveSkinData.Icon then
      local table_type = _SP.DataManager.DBConfig.TableType.C_MotiveConstConfig
      if nil == table_type then
        return
      end
      local base = _SP.DataManager:GetTablePairValue(table_type, "IconPathBase") or ""
      if "" == base then
        return
      end
      local motiveSkinIcon = base .. curMotiveSkinData.Icon .. "." .. curMotiveSkinData.Icon
      self.IconLoader:LoadIcon(motiveSkinIcon, self, self.OnLoadMotiveSkinIcon)
    end
  end
  if curMotiveIcon then
    self.IconLoader:LoadIcon(curMotiveIcon, self, self.OnLoadMotiveIcon)
  end
  self:OnShowMotiveCanBreak()
  self:OnShowMotiveAttribute()
  self:OnShowMotiveConsumeItemList()
end

function c_UMG_CharacterMotive_SpecialTraining:OnLoadMotiveIcon(Image)
  if not Image then
    return
  end
  self.WidgetBP.Icon_Motive:SetBrushFromTexture(Image)
end

function c_UMG_CharacterMotive_SpecialTraining:OnLoadMotiveSkinIcon(Image)
  if not Image then
    return
  end
  self.WidgetBP.Icon_Motive_SpecialTraining:SetBrushFromTexture(Image)
end

function c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveCanBreak()
  local motiveUID = self.CurMotiveData.UniqueID
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveCanBreak motiveUID is nil")
    return
  end
  local canMotiveBreak = self.PlayerDetailDataModule:IsMotiveCanExtraBreak(motiveUID)
  if canMotiveBreak then
    self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Deepen_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_Deepen_bDisable = false
  else
    local hadEnoughBreakCost = self.PlayerDetailDataModule:IsMotiveBreakCostEnough(motiveUID)
    local isWorldLevelEnough = self.PlayerDetailDataModule:IsMotiveReachBreakWorldLevel(motiveUID)
    if not isWorldLevelEnough then
      self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Btn_Deepen_Visibility = UE.ESlateVisibility.Collapsed
      self:SetWidgetLuaBindingLocalizedText("Btn_LimitedText_Text_Limited_Text", 1000200003)
    elseif not hadEnoughBreakCost then
      self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Btn_Deepen_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Btn_Deepen_bDisable = true
    end
  end
end

function c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveAttribute()
  local motiveUID = self.CurMotiveData.UniqueID
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveCanBreak motiveUID is nil")
    return
  end
  local motiveMainAttrEnum = self.CurMotiveData.MainAttribute or 101
  local motiveAttrData
  if self._show_attr_current_only then
    motiveAttrData = self.PlayerDetailDataModule:GetMotiveLevelUpAttribute(motiveUID)
  else
    motiveAttrData = self.PlayerDetailDataModule:GetMotiveBreakUpAttributeDifference(motiveUID)
  end
  if not motiveAttrData or 0 == #motiveAttrData then
    self.WidgetBinding.CharShow_PrimaryAttr_Visibility = UE.ESlateVisibility.Collapsed
    self.MotiveSubAttrData = {}
    self:OnShowMotiveSubAttr()
    return
  end
  local motiveMainAttrData = {}
  local motiveSubAttrData = {}
  for _, v in ipairs(motiveAttrData) do
    table.insert(motiveSubAttrData, v)
  end
  self.MotiveSubAttrData = motiveSubAttrData
  if _SP.SPUtil.CountTableNum(motiveMainAttrData) > 0 then
    self.WidgetBinding.CharShow_PrimaryAttr_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:OnShowMotiveMainAttr(motiveMainAttrData)
  else
    _SP.Logger.Log("c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveAttribute motiveMainAttr is nil or empty motiveMainAttrEnum: " .. motiveMainAttrEnum)
    self.WidgetBinding.CharShow_PrimaryAttr_Visibility = UE.ESlateVisibility.Collapsed
  end
  self:OnShowMotiveSubAttr()
end

function c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveMainAttr(AttrData)
  local attrName = AttrData.ShowName or ""
  self.WidgetBinding.CharShow_PrimaryAttr_Text_Attribute_Text = attrName
  local attrIconPath = AttrData.Icon
  if attrIconPath then
    self.IconLoader:LoadIcon(attrIconPath, self, self.OnLoadAttrIcon)
  end
  local ValueBefore = AttrData.ValueBefore or 0
  local ValueAfter = AttrData.ValueAfter or 0
  if self._show_attr_current_only then
    self.WidgetBinding.CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = 0
    self.WidgetBinding.CharShow_PrimaryAttr_Text_AttributeValue_Text = ValueBefore
  else
    self.WidgetBinding.CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = 1
    self.WidgetBinding.CharShow_PrimaryAttr_Text_AttributeValue_1_Text = ValueBefore
    self.WidgetBinding.CharShow_PrimaryAttr_Text_AttributeValue_2_Text = ValueAfter
  end
end

function c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveSubAttr()
  local lenAttr = #self.MotiveSubAttrData
  if 0 == lenAttr then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveSubAttr MotiveSubAttrData is nil or empty motiveUID: " .. self.CurMotiveData.UniqueID)
    return
  end
  if self.bindInitAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitAttr)
    self.bindInitAttr = nil
  end
  self.bindInitAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
  self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(lenAttr)
end

function c_UMG_CharacterMotive_SpecialTraining:OnSubAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnSubAttrBreakEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  local attrData = self.MotiveSubAttrData[Index]
  if not attrData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnSubAttrBreakEntryInitialized attrData is nil Index: " .. Index)
    return
  end
  local attrName = attrData.ShowName or ""
  Widget.Text_Attribute:SetText(attrName)
  local attrIconPath = attrData.Icon
  if attrIconPath then
    self.IconLoader:LoadIcon(attrIconPath, self, self.OnLoadAttrIcon, Index)
  end
  local ValueBefore = attrData.ValueBefore or 0
  local ValueAfter = attrData.ValueAfter or 0
  if self._show_attr_current_only then
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
    Widget.Text_AttributeValue:SetText(ValueBefore)
  else
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    Widget.Text_AttributeValue_1:SetText(ValueBefore)
    Widget.Text_AttributeValue_2:SetText(ValueAfter)
  end
end

function c_UMG_CharacterMotive_SpecialTraining:OnLoadAttrIcon(Image, Index)
  if not Image then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnLoadAttrIcon Image is nil")
    return
  end
  if Index then
    local Widget = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnLoadAttrIcon Widget is nil Index: " .. Index)
      return
    end
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  elseif self.CharShow_PrimaryAttr then
    self.CharShow_PrimaryAttr.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveConsumeItemList()
  local motiveUID = self.CurMotiveData.UniqueID
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnShowMotiveConsumeItemList motiveUID is nil")
    return
  end
  local consumeData, currencyData = self.PlayerDetailDataModule:GetMotiveBreakUpCost(motiveUID)
  if consumeData and _SP.SPUtil.CountTableNum(consumeData) > 0 then
    self.ConsumeData = consumeData
  end
  if currencyData and _SP.SPUtil.CountTableNum(currencyData) > 0 then
    self.CurrencyData = currencyData
  end
  local costCurrency = self.CurrencyData.cost_count
  local ownCurrency = self.CurrencyData.current_count
  local costText = ""
  if costCurrency > ownCurrency then
    costText = "<S_Red20>" .. costCurrency .. "</>"
  else
    costText = costCurrency
  end
  self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, costText)
  self.ItemList = self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item
  if not self.ItemList then
    _SP.Logger.LogError("c_UMG_CharacterMotive_SpecialTraining UniFallView_Item is nil ! bug from Layout")
    return
  end
  if self.bindCostItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCostItem)
    self.bindCostItem = nil
  end
  self.bindCostItem = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ItemList.BP_OnEntryInitialized, self, self.OnCostItemEntryInitialized)
  self.ItemList:BP_SetListItems(#self.ConsumeData)
end

function c_UMG_CharacterMotive_SpecialTraining:OnCostItemEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnCostItemEntryInitialized Widget is nil")
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  Index = Index + 1
  if self.ItemWidgetDelegateList[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ItemWidgetDelegateList[Index])
    self.ItemWidgetDelegateList[Index] = nil
  end
  if self.bindItemClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemClick[Index])
    self.bindItemClick[Index] = nil
  end
  self.bindItemClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedItem, Index)
  local consumeItem = self.ConsumeData[Index]
  if not consumeItem then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:OnCostItemEntryInitialized consumeItem is nil Index: " .. Index)
    return
  end
  local ItemID = consumeItem.item_id
  local costItemNum = consumeItem.cost_count
  local ownItemNum = consumeItem.current_count
  local Text = ""
  if costItemNum > ownItemNum then
    Text = "<S_Red20>" .. ownItemNum .. "</>" .. "/" .. costItemNum
  else
    Text = ownItemNum .. "/" .. costItemNum
  end
  self.ItemWidgetDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, Text, nil, true)
end

function c_UMG_CharacterMotive_SpecialTraining:OnClickedItem(DeleID, Index)
  local itemList = {}
  for _, v in pairs(self.ConsumeData) do
    itemList[#itemList + 1] = v.item_id
  end
  local args = {ItemListIds = itemList, CurClickIndex = Index}
  self.TrainingModule:OnShowPropsTips(args)
end

function c_UMG_CharacterMotive_SpecialTraining:OnHidden()
  if self.bindCostItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCostItem)
    self.bindCostItem = nil
  end
  for _, v in pairs(self.bindItemClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindItemClick = {}
  for _, v in pairs(self.ItemWidgetDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ItemWidgetDelegateList = {}
  if self.bindInitAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitAttr)
    self.bindInitAttr = nil
  end
  if self.bindCostItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCostItem)
    self.bindCostItem = nil
  end
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  self.ConsumeData = {}
end

function c_UMG_CharacterMotive_SpecialTraining:BindEvent_Btn_Deepen_ButtonClickedEvent()
  local motiveID = self.CurMotiveData.UniqueID
  if not motiveID or 0 == motiveID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_SpecialTraining:BindEvent_Btn_Deepen_ButtonClickedEvent motiveID is nil")
    return
  end
  local canBreak = self.PlayerDetailDataModule:IsMotiveCanExtraBreak(motiveID)
  if canBreak then
    self.ParentSubModule:EnterExtraBreakUpFlow(motiveID)
  end
end

function c_UMG_CharacterMotive_SpecialTraining:PlayMotiveExtraBreakAnimation(motiveUID, oldBreakLevel, newBreakLevel)
end

function c_UMG_CharacterMotive_SpecialTraining:OnItemLongPressByGamepad()
  local ItemListIds = {}
  if self.ConsumeData then
    for _, v in ipairs(self.ConsumeData) do
      table.insert(ItemListIds, v.item_id)
    end
  end
  if #ItemListIds <= 0 then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = 1}, "c_UMG_CharacterIdentity_Enhance")
end

return c_UMG_CharacterMotive_SpecialTraining
