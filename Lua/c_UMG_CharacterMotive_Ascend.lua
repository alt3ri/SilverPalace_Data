local c_UMG_CharacterMotive_Ascend = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterMotive_Ascend:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_Ascend_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Ascend_Text_PreUpgrade_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Image_AttributeIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharShow_PrimaryAttr_Text_Attribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_PrimaryAttr_Text_AttributeValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ascend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ascend_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ascend_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ascend_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.MotiveSubAttrData = {}
  self.ConsumeData = {}
  self.CurrencyData = {}
  self.ItemWidgetDelegateList = {}
  self.bindItemClick = {}
  self:SetWidgetLuaBindingLocalizedText("CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Btn_Ascend_Key_Console_Txt_Key_Text", 1000001004)
end

function c_UMG_CharacterMotive_Ascend:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterMotive_Ascend:OnShow()
  self:OnShowWidgetText()
end

function c_UMG_CharacterMotive_Ascend:OnShowWidgetText()
  self.WidgetBinding.CharShow_IntroTitle_Text_Introduction_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900004)
  self.WidgetBinding.CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = 1
  self.WidgetBinding.Btn_Ascend_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900079)
end

function c_UMG_CharacterMotive_Ascend:OnShowMotiveInfo()
  local curMotiveUID = self.ParentSubModule:OnGetCurMotiveUID()
  if not curMotiveUID or 0 == curMotiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveInfo CurMotiveUID is nil or zero")
    return
  end
  self.CurMotiveData = self.PlayerDetailDataModule:GetMotiveData(curMotiveUID)
  if not self.CurMotiveData or 0 == _SP.SPUtil.CountTableNum(self.CurMotiveData) then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveInfo CurMotiveData is nil or empty curMotiveUID: " .. curMotiveUID)
    return
  end
  self:OnShowMotiveCanBreak()
  self:OnShowMotiveBreak()
  self:OnShowMotiveAttribute()
  self:OnShowMotiveConsumeItemList()
end

function c_UMG_CharacterMotive_Ascend:OnShowMotiveCanBreak()
  local motiveUID = self.CurMotiveData.UniqueID
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveCanBreak motiveUID is nil")
    return
  end
  local canMotiveBreak = self.PlayerDetailDataModule:IsMotiveCanBreak(motiveUID)
  if canMotiveBreak then
    self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Ascend_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_Ascend_bDisable = false
  else
    local hadEnoughBreakCost = self.PlayerDetailDataModule:IsMotiveBreakCostEnough(motiveUID)
    local isWorldLevelEnough = self.PlayerDetailDataModule:IsMotiveReachBreakWorldLevel(motiveUID)
    if not isWorldLevelEnough then
      self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Btn_Ascend_Visibility = UE.ESlateVisibility.Collapsed
      self:SetWidgetLuaBindingLocalizedText("Btn_LimitedText_Text_Limited_Text", 1000200003)
    elseif not hadEnoughBreakCost then
      self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Btn_Ascend_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Btn_Ascend_bDisable = true
    end
  end
end

function c_UMG_CharacterMotive_Ascend:OnShowMotiveBreak()
  self._show_attr_current_only = false
  local motiveUID = self.CurMotiveData.UniqueID
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveCanBreak motiveUID is nil")
    return
  end
  local motiveLevel = self.CurMotiveData.Level or 0
  local motiveNextLevel = self.PlayerDetailDataModule:GetAfterBreakMaxLevel(self.CurMotiveData.UniqueID)
  self.WidgetBinding.CharShow_Ascend_Text_Level_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveLevel .. "/" .. motiveLevel
  self.WidgetBinding.CharShow_Ascend_Text_PreUpgrade_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveLevel .. "/" .. motiveNextLevel
  local motiveBreak = self.CurMotiveData.Break or 0
  _SP.Logger.Log("c_UMG_CharacterMotive_Ascend:OnShowMotiveBreak motiveBreak: " .. motiveBreak)
  local motiveMaxBreak = self.PlayerDetailDataModule:GetMotiveBreakLevelShowMax()
  if not motiveMaxBreak or 0 == motiveMaxBreak then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveBreak motiveMaxBreak is nil motiveUID: " .. motiveUID)
    return
  end
  self.ListItem = self.WidgetBP.CharShow_Ascend.UniFallView_StarList
  if not self.ListItem then
    _SP.Logger.LogError("c_UMG_Character_Weapon_Breakthrough UniFallView_StarList is nil ! bug from Layout")
    return
  end
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  self.breakInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ListItem.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ListItem:BP_SetListItems(motiveMaxBreak)
end

function c_UMG_CharacterMotive_Ascend:OnEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  Widget:StopAllAnimations()
  local motiveBreak = self.CurMotiveData.Break or 0
  if Index <= motiveBreak then
    Widget.Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:PlayAnimation(Widget.Star_UpNormal)
  elseif Index == motiveBreak + 1 then
    Widget.Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:PlayAnimation(Widget.Star_Upgradable_Loop, 0, 0)
  else
    Widget.Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget:PlayAnimation(Widget.Star_Normal)
  end
end

function c_UMG_CharacterMotive_Ascend:OnShowMotiveAttribute()
  local motiveUID = self.CurMotiveData.UniqueID
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveCanBreak motiveUID is nil")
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
    _SP.Logger.Log("c_UMG_CharacterMotive_Ascend:OnShowMotiveAttribute motiveMainAttr is nil or empty motiveMainAttrEnum: " .. motiveMainAttrEnum)
    self.WidgetBinding.CharShow_PrimaryAttr_Visibility = UE.ESlateVisibility.Collapsed
  end
  self:OnShowMotiveSubAttr()
end

function c_UMG_CharacterMotive_Ascend:OnShowMotiveMainAttr(AttrData)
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

function c_UMG_CharacterMotive_Ascend:OnShowMotiveSubAttr()
  local lenAttr = #self.MotiveSubAttrData
  if 0 == lenAttr then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveSubAttr MotiveSubAttrData is nil or empty motiveUID: " .. self.CurMotiveData.UniqueID)
    return
  end
  if self.bindInitAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitAttr)
    self.bindInitAttr = nil
  end
  self.bindInitAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
  self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(lenAttr)
end

function c_UMG_CharacterMotive_Ascend:OnSubAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnSubAttrBreakEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  local attrData = self.MotiveSubAttrData[Index]
  if not attrData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnSubAttrBreakEntryInitialized attrData is nil Index: " .. Index)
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

function c_UMG_CharacterMotive_Ascend:OnLoadAttrIcon(Image, Index)
  if not Image then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnLoadAttrIcon Image is nil")
    return
  end
  if Index then
    local Widget = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnLoadAttrIcon Widget is nil Index: " .. Index)
      return
    end
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  elseif self.CharShow_PrimaryAttr then
    self.CharShow_PrimaryAttr.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterMotive_Ascend:OnShowMotiveConsumeItemList()
  local motiveUID = self.CurMotiveData.UniqueID
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveConsumeItemList motiveUID is nil")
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
    _SP.Logger.LogError("c_UMG_CharacterMotive_Ascend UniFallView_Item is nil ! bug from Layout")
    return
  end
  if self.bindCostItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCostItem)
    self.bindCostItem = nil
  end
  self.bindCostItem = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ItemList.BP_OnEntryInitialized, self, self.OnCostItemEntryInitialized)
  self.ItemList:BP_SetListItems(#self.ConsumeData)
  local TextID = 1010900079
  if costCurrency <= ownCurrency and self:IsCanUseExchangePopup() then
    TextID = 1010900180
    self.WidgetBinding.Btn_Ascend_bDisable = false
  end
  self.WidgetBinding.Btn_Ascend_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(TextID)
end

function c_UMG_CharacterMotive_Ascend:OnCostItemEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnCostItemEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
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
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnCostItemEntryInitialized consumeItem is nil Index: " .. Index)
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

function c_UMG_CharacterMotive_Ascend:OnClickedItem(DeleID, Index)
  local itemList = {}
  for _, v in pairs(self.ConsumeData) do
    itemList[#itemList + 1] = v.item_id
  end
  local args = {ItemListIds = itemList, CurClickIndex = Index}
  self:GetTrainingModule():OnShowPropsTips(args)
end

function c_UMG_CharacterMotive_Ascend:OnHidden()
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

function c_UMG_CharacterMotive_Ascend:BindEvent_Btn_Ascend_ButtonClickedEvent()
  local motiveID = self.CurMotiveData.UniqueID
  if not motiveID or 0 == motiveID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:BindEvent_Btn_Ascend_ButtonClickedEvent motiveID is nil")
    return
  end
  local canBreak = self.PlayerDetailDataModule:IsMotiveCanBreak(motiveID)
  if canBreak then
    self.ParentSubModule:EnterBreakUpFlow(motiveID)
  elseif self:IsCanUseExchangePopup() then
    self:ShowMultiItemExchangePopup()
  else
    local training_module = self:GetTrainingModule()
    if nil ~= training_module then
      training_module:ShowToastWidgetByID(1010900063)
    end
  end
end

function c_UMG_CharacterMotive_Ascend:PlayMotiveBreakUpAnimation(motiveUID, oldBreakLevel, newBreakLevel)
  if newBreakLevel > self.PlayerDetailDataModule:GetMotiveBreakLevelShowMax() then
    return
  end
  local Widget = self.ListItem:GetEntryWidgetFromItem(newBreakLevel - 1)
  if Widget then
    Widget:StopAllAnimations()
    Widget:PlayAnimation(Widget.Star_Up)
  end
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if Controller then
    Controller:PlayCardAnimation(2)
  end
  self:_RefreshBreakInfoWithoutStars()
end

function c_UMG_CharacterMotive_Ascend:_RefreshBreakInfoWithoutStars()
  local curMotiveUID = self.ParentSubModule:OnGetCurMotiveUID()
  if not curMotiveUID or 0 == curMotiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:_RefreshBreakInfoWithoutStars CurMotiveUID is nil or zero")
    return
  end
  self.CurMotiveData = self.PlayerDetailDataModule:GetMotiveData(curMotiveUID)
  if not self.CurMotiveData or 0 == _SP.SPUtil.CountTableNum(self.CurMotiveData) then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:_RefreshBreakInfoWithoutStars CurMotiveData is nil or empty curMotiveUID: " .. curMotiveUID)
    return
  end
  local motiveLevel = self.CurMotiveData.Level or 0
  local motiveMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevel(curMotiveUID)
  self.WidgetBinding.CharShow_Ascend_Text_Level_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveLevel .. "/" .. motiveLevel
  self.WidgetBinding.CharShow_Ascend_Text_PreUpgrade_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveLevel .. "/" .. motiveMaxLevel
  self._show_attr_current_only = true
  self:OnShowMotiveAttribute()
  if self.ItemList then
    self.ItemList:ResetAllItems()
  end
end

function c_UMG_CharacterMotive_Ascend:OnItemLongPressByGamepad()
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

function c_UMG_CharacterMotive_Ascend:ShowMultiItemExchangePopup()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local is_show = training_module:TryShowMultiItemExchangePopup(self:GetExchangePopupData(), self, self.MotiveBreak)
  if not is_show then
    training_module:ShowToastWidgetByID(1010900063)
  end
end

function c_UMG_CharacterMotive_Ascend:IsCanUseExchangePopup()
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

function c_UMG_CharacterMotive_Ascend:GetExchangePopupData()
  local args = {}
  for _, v in pairs(self.ConsumeData) do
    if v.cost_count - v.current_count > 0 then
      table.insert(args, {
        item_id = v.item_id,
        count = v.cost_count - v.current_count
      })
    end
  end
  return args
end

function c_UMG_CharacterMotive_Ascend:MotiveBreak(result)
  if 0 ~= result then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:MotiveBreak: Exchange failed")
    return
  end
  local motiveID = self.CurMotiveData.UniqueID
  if not motiveID or 0 == motiveID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:BindEvent_Btn_Ascend_ButtonClickedEvent motiveID is nil")
    return
  end
  local canBreak = self.PlayerDetailDataModule:IsMotiveCanBreak(motiveID)
  if canBreak then
    self.ParentSubModule:EnterBreakUpFlow(motiveID)
  end
end

return c_UMG_CharacterMotive_Ascend
