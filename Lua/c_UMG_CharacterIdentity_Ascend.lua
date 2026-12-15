local c_UMG_CharacterIdentity_Ascend = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterIdentity_Ascend:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Ascend_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Ascend_Text_PreUpgrade_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Breakthrough_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.ShowItemBPDelegateList = {}
  self.bindClick = {}
  self.materialItemNum = {}
  self:SetWidgetLuaBindingLocalizedText("CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Btn_Breakthrough_Key_Console_Txt_Key_Text", 1000001004)
end

function c_UMG_CharacterIdentity_Ascend:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterIdentity_Ascend:OnShow()
  self.WidgetBinding.CharShow_IntroTitle_Text_Introduction_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900004)
  self.WidgetBinding.Btn_Breakthrough_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900017)
  self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_CharacterIdentity_Ascend:ShowCharacterBreak()
  self._show_attr_current_only = false
  self.curInstID = self:GetCurrentCharacterInstID()
  local hadEnoughBreakCost = self.PlayerDetailDataModule:IsCharacterBreakCostEnough(self.curInstID)
  local isWorldLevelEnough = self.PlayerDetailDataModule:IsCharacterReachBreakWorldLevel(self.curInstID)
  local curLevel = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData"):GetLevel(self.curInstID)
  local curMaxLevel = self.PlayerDetailDataModule:GetCharacterCurrentMaxLevel(self.curInstID)
  local breakMax = self.PlayerDetailDataModule:GetCharacterMaxBreakLevel(self.curInstID)
  self.breakLevel = self.PlayerDetailDataModule:GetCharacterBreakLevel(self.curInstID)
  local breakAfterLevel = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData"):GetAfterBreakMaxLevel(self.curInstID, self.breakLevel)
  if not isWorldLevelEnough then
    self:SetWidgetLuaBindingValue("Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_LimitedText_Text_Limited_Text", _SP.MultiLanguageManager:GetLanguageTransData(1000200003))
    self:SetWidgetLuaBindingValue("Btn_LimitedText_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif not hadEnoughBreakCost then
    self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_LimitedText_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Breakthrough:WBPSetDisable(true)
  else
    self.WidgetBP.Btn_Breakthrough:WBPSetDisable(false)
    self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_LimitedText_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingValue("CharShow_Ascend_Text_Level_Text", curLevel .. "/" .. curMaxLevel)
  self:SetWidgetLuaBindingValue("CharShow_Ascend_Text_PreUpgrade_Text", curLevel .. "/" .. breakAfterLevel)
  self:OnShowCharacterAttr()
  self:OnShowMaterialItem()
  if not self.WidgetBP.CharShow_Ascend.UniFallView_StarList then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_Ascend self.WidgetBP.CharShow_Ascend.UniFallView_StarList is nil ! bug from Layout")
    return
  end
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  self.WidgetBP.CharShow_Ascend.UniFallView_StarList:ClearItems()
  self.breakInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CharShow_Ascend.UniFallView_StarList.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.CharShow_Ascend.UniFallView_StarList:BP_SetListItems(breakMax)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_CharacterIdentity_Ascend:OnEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Ascend:OnEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  Widget:StopAllAnimations()
  if Index <= self.breakLevel then
    Widget.Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:PlayAnimation(Widget.Star_UpNormal)
  elseif Index == self.breakLevel + 1 then
    Widget.Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:PlayAnimation(Widget.Star_Upgradable_Loop, 0, 0)
  else
    Widget.Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget:PlayAnimation(Widget.Star_Normal)
  end
end

function c_UMG_CharacterIdentity_Ascend:OnShowCharacterAttr()
  self.attributeList = {}
  local attributeData
  if self._show_attr_current_only then
    attributeData = self.PlayerDetailDataModule:GetCharacterAttributesWhenLevelUp(self.curInstID)
  else
    attributeData = self.PlayerDetailDataModule:GetCharacterAttributesIncreaseWhenBreakUp(self.curInstID, nil, false)
  end
  local attributeChangeData = self.PlayerDetailDataModule:GetCharacterAttributesIncreaseWhenBreakUp(self.curInstID, nil, true)
  local attributeOrderData = {}
  local attributeChangeOrderData = {}
  if not attributeData then
    return
  end
  for _, v in ipairs(attributeData) do
    self.attributeList[#self.attributeList + 1] = v
  end
  if not self.WidgetBP.UniFallView_SecondaryAttr then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_Ascend:OnShowCharacterAttr() self.WidgetBP.UniFallView_SecondaryAttr is nil")
    return
  end
  if self.attrInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.attrInitHandle)
    self.attrInitHandle = nil
  end
  self.attrInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnAttrEntryInitialized)
  self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(3)
end

function c_UMG_CharacterIdentity_Ascend:OnAttrEntryInitialized(DeleID, i, Widget)
  i = i + 1
  if not Widget then
    return
  end
  local attributeData = self.attributeList[i]
  local attrName = attributeData.ShowName
  Widget.Text_Attribute:SetText(attrName)
  local attrIconPath = attributeData.Icon
  if attrIconPath then
    self.IconLoader:LoadIcon(attrIconPath, self, self.OnLoadAttributeIcon, i)
  end
  local ValueBefore = attributeData.ValueBefore or 0
  local ValueAfter = attributeData.ValueAfter or 0
  if self._show_attr_current_only then
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
    Widget.Text_AttributeValue:SetText(ValueBefore)
  else
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    Widget.Text_AttributeValue_1:SetText(ValueBefore)
    Widget.Text_AttributeValue_2:SetText(ValueAfter)
  end
end

function c_UMG_CharacterIdentity_Ascend:OnLoadAttributeIcon(Image, index)
  local widget = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(index - 1)
  if Image and widget then
    widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterIdentity_Ascend:OnShowMaterialItem()
  local costItems, costCurrency = self.PlayerDetailDataModule:GetCharacterBreakUpCost(self.curInstID)
  if not costItems or _SP.SPUtil.CountTableNum(costItems) <= 0 then
    return
  end
  self.materialItemList = {}
  for _, v in pairs(costItems) do
    self.materialItemList[#self.materialItemList + 1] = v
  end
  local costItemLen = #self.materialItemList
  if not costCurrency or costItemLen < 1 then
    _SP.Logger.LogError("c_UMG_Character_LevelBreakthrough:OnShowMaterialItem() materialItemList is nil")
    return
  end
  if costCurrency.cost_count and costCurrency.current_count then
    local costNum = ""
    if costCurrency.cost_count > costCurrency.current_count then
      costNum = "<S_Red20>" .. costCurrency.cost_count .. "</>"
    else
      costNum = costCurrency.cost_count
    end
    self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, costNum)
  end
  self.materialEntry = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item.BP_OnEntryInitialized, self, self.OnMateriaEntryInitialized)
  self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item:BP_SetListItems(costItemLen)
  local TextID = 1010900017
  if costCurrency.cost_count <= costCurrency.current_count and self:IsCanUseExchangePopup() then
    TextID = 1010900180
    self.WidgetBP.Btn_Breakthrough:WBPSetDisable(false)
  end
  self.WidgetBinding.Btn_Breakthrough_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(TextID)
end

function c_UMG_CharacterIdentity_Ascend:OnMateriaEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnConsumeItemEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  if self.ShowItemBPDelegateList[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ShowItemBPDelegateList[Index])
    self.ShowItemBPDelegateList[Index] = nil
  end
  if self.bindClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindClick[Index])
    self.bindClick[Index] = nil
  end
  self.bindClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedItem, Index)
  local consumeItem = self.materialItemList[Index]
  if not consumeItem then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_Enhance:OnMateriaEntryInitialized() consumeItem is nil")
    return
  end
  local ItemID = consumeItem.item_id
  local ItemCount = consumeItem.cost_count or 0
  local OwnCount = self.PlayerDetailDataModule:GetItemCount(ItemID)
  local Text = ""
  if ItemCount > OwnCount then
    Text = "<S_Red20>" .. OwnCount .. "</>" .. "/" .. ItemCount
  else
    Text = OwnCount .. "/" .. ItemCount
  end
  self.ShowItemBPDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, Text, nil, true)
end

function c_UMG_CharacterIdentity_Ascend:OnClickedItem(DelegateID, Index)
  local itemList = {}
  for _, v in pairs(self.materialItemList) do
    itemList[#itemList + 1] = v.item_id
  end
  local args = {ItemListIds = itemList, CurClickIndex = Index}
  self:GetTrainingModule():OnShowPropsTips(args, "MainHUD_CharacterShow")
end

function c_UMG_CharacterIdentity_Ascend:OnHidden()
  if self.attrInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.attrInitHandle)
    self.attrInitHandle = nil
  end
  if self.materialEntry then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.materialEntry)
    self.materialEntry = nil
  end
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  for _, v in pairs(self.ShowItemBPDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ShowItemBPDelegateList = {}
  for _, v in pairs(self.bindClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindClick = {}
  self.materialItemList = {}
end

function c_UMG_CharacterIdentity_Ascend:BindEvent_Btn_Breakthrough_ButtonClickedEvent()
  local hadEnoughBreakCost = self.PlayerDetailDataModule:IsCharacterBreakCostEnough(self.curInstID)
  if hadEnoughBreakCost then
    self.ParentSubModule:EnterBreakUpFlow(self.curInstID)
  else
    local costItems, costCurrency = self.PlayerDetailDataModule:GetCharacterBreakUpCost(self.curInstID)
    if not costItems or _SP.SPUtil.CountTableNum(costItems) <= 0 or not costCurrency then
      _SP.Logger.LogError("c_UMG_Character_LevelBreakthrough:OnShowMaterialItem() costItems is nil")
      return
    end
    if costCurrency.cost_count and costCurrency.current_count then
      if costCurrency.cost_count > costCurrency.current_count then
        self:GetTrainingModule():ShowToastWidgetByID(1010900130)
      elseif self:IsCanUseExchangePopup() then
        self:ShowMultiItemExchangePopup()
      else
        self:GetTrainingModule():ShowToastWidgetByID(1010900063)
      end
    end
  end
end

function c_UMG_CharacterIdentity_Ascend:PlayCharacterBreakUpAnimation()
  local widget = self.WidgetBP.CharShow_Ascend.UniFallView_StarList:GetEntryWidgetFromItem(self.breakLevel)
  if widget then
    widget:StopAllAnimations()
    widget:PlayAnimation(widget.Star_Up)
  end
  self:_RefreshBreakInfoWithoutStars()
end

function c_UMG_CharacterIdentity_Ascend:_RefreshBreakInfoWithoutStars()
  self.curInstID = self:GetCurrentCharacterInstID()
  local curLevel = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData"):GetLevel(self.curInstID)
  local curMaxLevel = self.PlayerDetailDataModule:GetCharacterCurrentMaxLevel(self.curInstID)
  self.breakLevel = self.PlayerDetailDataModule:GetCharacterBreakLevel(self.curInstID)
  self:SetWidgetLuaBindingValue("CharShow_Ascend_Text_Level_Text", curLevel .. "/" .. curLevel)
  self:SetWidgetLuaBindingValue("CharShow_Ascend_Text_PreUpgrade_Text", curLevel .. "/" .. curMaxLevel)
  self._show_attr_current_only = true
  self:OnShowCharacterAttr()
  if self.WidgetBP.CharShow_ConsumeProp and self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item then
    self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item:ResetAllItems()
  end
end

function c_UMG_CharacterIdentity_Ascend:OnItemLongPressByGamepad()
  local ItemListIds = {}
  if self.materialItemList then
    for _, v in ipairs(self.materialItemList) do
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
  training_module:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = 1}, "c_UMG_CharacterIdentity_Ascend")
end

function c_UMG_CharacterIdentity_Ascend:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and self.PlayerDetailDataModule:IsCharacterNeedBreak(self.curInstID) and UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Button and self.materialItemList and #self.materialItemList > 0 then
    self:OnItemLongPressByGamepad()
    return true
  end
  return false
end

function c_UMG_CharacterIdentity_Ascend:ShowMultiItemExchangePopup()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local is_show = training_module:TryShowMultiItemExchangePopup(self:GetExchangePopupData(), self, self.RoleBreakthrough)
  if not is_show then
    training_module:ShowToastWidgetByID(1010900063)
  end
end

function c_UMG_CharacterIdentity_Ascend:IsCanUseExchangePopup()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return false
  end
  local requirements = self:GetExchangePopupData()
  if type(requirements) ~= "table" or 0 == #requirements then
    return false
  end
  return training_module:HasItemExchangeRecipe(requirements)
end

function c_UMG_CharacterIdentity_Ascend:GetExchangePopupData()
  local args = {}
  for _, v in pairs(self.materialItemList) do
    local ItemNum = self.PlayerDetailDataModule:GetItemCount(v.item_id)
    if v.cost_count - ItemNum > 0 then
      table.insert(args, {
        item_id = v.item_id,
        count = v.cost_count - ItemNum
      })
    end
  end
  return args
end

function c_UMG_CharacterIdentity_Ascend:RoleBreakthrough(result)
  if 0 ~= result then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Ascend:RoleBreakthrough: Exchange failed")
    return
  end
  local hadEnoughBreakCost = self.PlayerDetailDataModule:IsCharacterBreakCostEnough(self.curInstID)
  if hadEnoughBreakCost then
    self.ParentSubModule:EnterBreakUpFlow(self.curInstID)
  end
end

return c_UMG_CharacterIdentity_Ascend
