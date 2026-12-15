local c_UMG_CharacterIdentity_Enhance = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local RADIAL_BAR_PREVIEW_DURATION = 0.25
local RADIAL_BAR_CONFIRM_DURATION = 0.3
local RADIAL_BAR_LEVEL_FULL_DURATION = 0.25
local RADIAL_BAR_LEVEL_CURRENT_DURATION = 0.3
local LEVEL_NUMBER_ANIMATION_DURATION = 0.3

function c_UMG_CharacterIdentity_Enhance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_RadialBar_Text_LevelTip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_RadialBar_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_CurrentLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_NextLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_Exp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_ExpGained_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsertion_Text_AutoInsertion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_LevelUp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_LevelUp_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_RadialBar_Text_ExpGained_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsertion_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LevelUp_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DataSystem = self:GetSubModuleSystem("Data")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.ShowItemBPDelegateList = {}
  self.bindClick = {}
  self.longPressBtns = {}
  self.bindReduce = {}
  self.bindReduceOnGamepad = {}
  self.ShowLevelUp = false
  self._radial_bar_animation = nil
  self._radial_bar_preview_percent = nil
  self._radial_bar_preview_level = nil
  self._radial_bar_level_up_context = nil
  self._radial_bar_tick_handle = nil
  self:SetWidgetLuaBindingLocalizedText("CharShow_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Btn_LevelUp_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("CharShow_AutoInsertion_UMG_InputPrompt_Txt_Key_Text", 1000001010)
end

function c_UMG_CharacterIdentity_Enhance:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterIdentity_Enhance:OnShow()
  self.isShowAuto = true
  self:SetWidgetLuaBindingLocalizedText("Btn_LevelUp_Text_Info_Text", 1010900015)
  self.WidgetBinding.CharShow_RadialBar_Text_LevelTip_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134)
  self.WidgetBinding.CharShow_IntroductionTitle_Text_Introduction_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900019)
  self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
  local AutoText = self.isShowAuto and _SP.MultiLanguageManager:GetLanguageTransData(1011900022) or _SP.MultiLanguageManager:GetLanguageTransData(1011900037)
  self.WidgetBinding.CharShow_AutoInsertion_Text_AutoInsertion_Text = AutoText
  self.curInstID = self:GetCurrentCharacterInstID()
  if self._radial_bar_tick_handle == nil then
    self._radial_bar_tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_CharacterIdentity_Enhance:OnHidden()
  self:_ClearRadialBarAnimation()
  if self._radial_bar_tick_handle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._radial_bar_tick_handle)
    self._radial_bar_tick_handle = nil
  end
  self.WidgetLevel = nil
  for _, v in ipairs(self.ShowItemBPDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ShowItemBPDelegateList = {}
  for _, v in ipairs(self.bindClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindClick = {}
  for _, v in ipairs(self.bindReduce) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for _, v in ipairs(self.bindReduceOnGamepad) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for _, btn in pairs(self.longPressBtns) do
    btn:Detach()
    btn:UnBindLongPressCallback()
    self.DataSystem:DestroyLongPressBtns(btn)
  end
  _SP.SPUtil.ResetTable(self.longPressBtns)
  self.bindReduce = {}
  self.bindReduceOnGamepad = {}
  if nil ~= self.CostList then
    self.CostList:ClearItems()
    self.CostList = nil
  end
  if self.materialEntry then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.materialEntry)
    self.materialEntry = nil
  end
  if self.attrInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.attrInitHandle)
    self.attrInitHandle = nil
  end
  self.WidgetBP.UniFallView_SecondaryAttr:ClearItems()
  self.ShowLevelUp = false
  self.materialItemList = {}
end

function c_UMG_CharacterIdentity_Enhance:ShowCharacterLevelUp()
  self:OnShowCharacterLevel()
end

function c_UMG_CharacterIdentity_Enhance:OnShowCharacterLevel()
  self.isShowAuto = true
  self.WidgetBinding.CharShow_AutoInsertion_Text_AutoInsertion_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900022)
  self:SetWidgetLuaBindingLocalizedText("Btn_LevelUp_Text_Info_Text", 1010900015)
  local CurCharacterData = self:GetCurrentCharacterData()
  local level = CurCharacterData.level or 0
  local maxLevel = self.PlayerDetailDataModule:GetCharacterMaxLevel(CurCharacterData.inst_id)
  self.WidgetLevel = self.WidgetBP.CharShow_RadialBar
  self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharShow_RadialBar_Text_CurrentLevel_Text = level
  self.WidgetBinding.CharShow_RadialBar_Text_Level_Text = level
  self:_ClearRadialBarAnimation()
  if self.WidgetLevel and self.WidgetLevel:IsValid() then
    self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local curExp = CurCharacterData.exp or 0
  if level == maxLevel then
    self.WidgetBP.CharShow_IntroductionTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharShow_AutoInsertion:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBinding.CharShow_RadialBar_Text_Exp_Text = curExp .. "/" .. curExp
    self.WidgetBinding.CharShow_ConsumeProp_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_LevelUp_Visibility = UE.ESlateVisibility.Collapsed
    if self.WidgetLevel and self.WidgetLevel:IsValid() then
      self:_SetRadialBarCurrentPercent(1)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Enhance:OnShowCharacterLevel CharShow_RadialBar is nil")
    end
  else
    local curMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExp(self.curInstID)
    self.WidgetBinding.CharShow_ConsumeProp_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_LevelUp_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.CharShow_IntroductionTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CharShow_AutoInsertion:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.CharShow_RadialBar_Text_Exp_Text = curExp .. "/" .. curMaxExp
    if self.WidgetLevel and self.WidgetLevel:IsValid() then
      self:_SetRadialBarCurrentPercent(curMaxExp > 0 and curExp / curMaxExp or 0)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Enhance:OnShowCharacterLevel CharShow_RadialBar is nil")
    end
    if self.materialItemList then
      for _, v in ipairs(self.materialItemList) do
        v.count = 0
      end
    end
    self:OnShowMaterialItem()
  end
  self:OnShowCharacterAttribute()
  self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, 0)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_CharacterIdentity_Enhance:OnShowMaterialItem()
  if self.CostList ~= nil then
    self.CostList:ResetAllItems()
    return
  end
  self.materialItemList = self.PlayerDetailDataModule:GetCharacterExpItemList()
  if not self.materialItemList then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_Enhance:OnShowMaterialItem() materialItemList is nil")
    return
  end
  for _, v in ipairs(self.materialItemList) do
    v.count = 0
  end
  local costItemLen = _SP.SPUtil.CountTableNum(self.materialItemList)
  if costItemLen <= 0 then
    return
  end
  if self.materialEntry then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.materialEntry)
    self.materialEntry = nil
  end
  self.CostList = self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item
  self.materialEntry = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.CostList.BP_OnEntryInitialized, self, self.OnMateriaEntryInitialized)
  self.CostList:BP_SetListItems(costItemLen)
end

function c_UMG_CharacterIdentity_Enhance:OnMateriaEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Enhance:OnMateriaEntryInitialized Widget is nil")
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 3, false)
  Index = Index + 1
  if self.ShowItemBPDelegateList[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ShowItemBPDelegateList[Index])
    self.ShowItemBPDelegateList[Index] = nil
  end
  if self.bindClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindClick[Index])
    self.bindClick[Index] = nil
  end
  self.bindClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedItem, Index, Widget)
  local longPressBtn = self.longPressBtns[Index]
  if nil == longPressBtn then
    longPressBtn = self.DataSystem:CreateLongPressBtns(self)
    longPressBtn:Attach(Widget.Btn_ClickArea)
    longPressBtn:BindLongPressCallback(self, self.OnItemLongPress, Index, Widget)
    self.longPressBtns[Index] = longPressBtn
  elseif longPressBtn:GetWidget() ~= Widget then
    longPressBtn:Detach()
    longPressBtn:Attach(Widget.Btn_ClickArea)
  end
  if self.bindReduce[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindReduce[Index])
    self.bindReduce[Index] = nil
  end
  if self.bindReduceOnGamepad[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindReduceOnGamepad[Index])
    self.bindReduceOnGamepad[Index] = nil
  end
  local consumeItem = self.materialItemList[Index]
  if not consumeItem then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_Enhance:OnMateriaEntryInitialized() consumeItem is nil")
    return
  end
  local ItemID = consumeItem.item_id
  local ItemCount = consumeItem.count or 0
  local OwnCount = self.PlayerDetailDataModule:GetItemCount(ItemID)
  local Text = ItemCount .. "/" .. OwnCount
  self.ShowItemBPDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, Text, nil, true)
  local ShowReduce = ItemCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.Slot_Reduce:SetVisibility(ShowReduce)
  Widget.Slot_Reduce:SetActiveByTag("Reduce")
  local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
  self.bindReduce[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index, Widget)
  self.bindReduceOnGamepad[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index, Widget)
end

function c_UMG_CharacterIdentity_Enhance:OnClickedItem(DelegateID, Index, Widget)
  local itemNum = self.PlayerDetailDataModule:GetItemCount(self.materialItemList[Index].item_id) or 0
  if itemNum <= 0 or itemNum <= self.materialItemList[Index].count then
    self:GetTrainingModule():OnShowPropsTips({
      ItemListIds = {
        self.materialItemList[Index].item_id
      },
      CurClickIndex = 1
    }, "c_UMG_CharacterIdentity_Enhance")
    return
  end
  local canLevelUp = self:OnCharacterCanLevelUp()
  if not canLevelUp then
    self:GetTrainingModule():ShowToastWidgetByID(1010900068)
    return
  end
  self.materialItemList[Index].count = self.materialItemList[Index].count + 1
  Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.ItemContent.Txt_Num:SetText(self.materialItemList[Index].count .. "/" .. itemNum)
  self:OnShowCharacterChangeLevel()
end

function c_UMG_CharacterIdentity_Enhance:OnItemLongPress(Index, Widget)
  local material = self.materialItemList[Index]
  if nil == material then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:OnShowPropsTips({
    ItemListIds = {
      material.item_id
    },
    CurClickIndex = 1
  }, "c_UMG_CharacterIdentity_Enhance")
end

function c_UMG_CharacterIdentity_Enhance:OnClickedItemReduce(DelegateID, Index, Widget)
  if self.materialItemList[Index] then
    self.materialItemList[Index].count = self.materialItemList[Index].count - 1 < 0 and 0 or self.materialItemList[Index].count - 1
    local ShowReduce = self.materialItemList[Index].count > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    Widget.Slot_Reduce:SetVisibility(ShowReduce)
    local itemNum = self.PlayerDetailDataModule:GetItemCount(self.materialItemList[Index].item_id) or 0
    Widget.ItemContent.Txt_Num:SetText(self.materialItemList[Index].count .. "/" .. itemNum)
    self:OnShowCharacterChangeLevel(true)
  end
end

function c_UMG_CharacterIdentity_Enhance:OnCharacterCanLevelUp()
  local allExp, costCoin, toLevel, toExp = self.PlayerDetailDataModule:GetCharacterDestLevelByExpItem(self.curInstID, self.materialItemList)
  local maxLevel = self.PlayerDetailDataModule:GetCharacterCurrentMaxLevel(self.curInstID)
  return toLevel < maxLevel
end

function c_UMG_CharacterIdentity_Enhance:OnShowCharacterChangeLevel(instant_finish)
  local allExp, costCoin, toLevel, toExp = self.PlayerDetailDataModule:GetCharacterDestLevelByExpItem(self.curInstID, self.materialItemList)
  local CurCharacterData = self:GetCurrentCharacterData()
  local level = CurCharacterData.level or 1
  local curCharacterID = self:GetCurrentCharacterTableID()
  local curLevelMaxEXP = self.PlayerDetailDataModule:GetCharacterMaxExpFromTable(curCharacterID, toLevel)
  allExp = math.floor(allExp)
  if toLevel == level then
    self.ShowLevelUp = false
    self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
    local curLevelMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExpFromTable(curCharacterID, level)
    local current_percent = curLevelMaxExp > 0 and (CurCharacterData.exp or 0) / curLevelMaxExp or 0
    local target_percent = curLevelMaxEXP > 0 and toExp / curLevelMaxEXP or 0
    self:_StartRadialBarPreview(false, current_percent, target_percent, level, instant_finish)
    self:_CacheRadialBarLevelUpContext(current_percent, target_percent, level, toLevel)
    self:OnShowCharacterAttribute()
  else
    self.ShowLevelUp = true
    local curLevelMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExpFromTable(curCharacterID, level)
    local current_percent = curLevelMaxExp > 0 and (CurCharacterData.exp or 0) / curLevelMaxExp or 0
    local target_percent = curLevelMaxEXP > 0 and toExp / curLevelMaxEXP or 0
    self:_StartRadialBarPreview(true, current_percent, target_percent, toLevel, instant_finish)
    self:_CacheRadialBarLevelUpContext(current_percent, target_percent, level, toLevel)
    self:OnShowCharacterAttribute(level, toLevel)
  end
  if allExp > 0 then
    self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Text = "+" .. math.floor(allExp)
  else
    self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
    self:_ClearRadialBarAnimation()
    local curLevelMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExpFromTable(curCharacterID, level)
    self:_SetRadialBarCurrentPercent(curLevelMaxExp > 0 and (CurCharacterData.exp or 0) / curLevelMaxExp or 0)
  end
  costCoin = costCoin or 0
  local moneyType = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData"):GetMoneyType()
  local curCoinNum = _SP.NetWork:GetMoneyAmount(moneyType)
  local costNum = ""
  if costCoin > curCoinNum then
    costNum = "<S_Red20>" .. costCoin .. "</>"
    self.WidgetBP.Btn_LevelUp:WBPSetDisable(true)
    self.HasEnoughMoney = false
  else
    costNum = costCoin
    self.WidgetBP.Btn_LevelUp:WBPSetDisable(false)
    self.HasEnoughMoney = true
  end
  self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, costNum)
  local hasMaterial = false
  for _, v in ipairs(self.materialItemList) do
    if v.count > 0 then
      hasMaterial = true
      break
    end
  end
  if not hasMaterial then
    self.isShowAuto = true
  end
  local AutoText = self.isShowAuto and _SP.MultiLanguageManager:GetLanguageTransData(1011900022) or _SP.MultiLanguageManager:GetLanguageTransData(1011900037)
  self.WidgetBinding.CharShow_AutoInsertion_Text_AutoInsertion_Text = AutoText
end

function c_UMG_CharacterIdentity_Enhance:OnShowCharacterAttribute(Level, ToLevel)
  local attributeData = {}
  if not Level then
    attributeData = self.PlayerDetailDataModule:GetCharacterAttributesWhenLevelUp(self.curInstID)
  else
    attributeData = self.PlayerDetailDataModule:GetCharacterAttributesIncreaseWhenLevelUp(self.curInstID, ToLevel, Level)
  end
  self.characterAttributeList = {}
  for _, v in ipairs(attributeData) do
    self.characterAttributeList[#self.characterAttributeList + 1] = v
  end
  if #self.characterAttributeList < 1 then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_Enhance:OnShowCharacterAttr() characterAttributeList is nil")
    return
  end
  if not self.WidgetBP.UniFallView_SecondaryAttr then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_Enhance:OnShowCharacterAttr() self.WidgetBP.UniFallView_SecondaryAttr is nil")
    return
  end
  local lenAttrList = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryListNum()
  if lenAttrList > 0 then
    self.WidgetBP.UniFallView_SecondaryAttr:ResetAllItems()
  else
    if self.attrInitHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.attrInitHandle)
      self.attrInitHandle = nil
    end
    self.attrInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnAttrEntryInitialized)
    self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(3)
  end
end

function c_UMG_CharacterIdentity_Enhance:OnAttrEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Enhance:OnSubAttrBreakEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  local attrData = self.characterAttributeList[Index]
  if not attrData then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Enhance:OnSubAttrBreakEntryInitialized attrData is nil Index: " .. Index)
    return
  end
  local attrName = attrData.ShowName
  Widget.Text_Attribute:SetText(attrName)
  local attrIconPath = attrData.Icon
  if attrIconPath then
    self.IconLoader:LoadIcon(attrIconPath, self, self.OnLoadAttrIcon, Index)
  end
  local ValueBefore = attrData.ValueBefore or 0
  local ValueAfter = attrData.ValueAfter or 0
  if self.ShowLevelUp then
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    Widget.Text_AttributeValue_1:SetText(ValueBefore)
    Widget.Text_AttributeValue_2:SetText(ValueAfter)
  else
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
    Widget.Text_AttributeValue:SetText(ValueBefore)
  end
end

function c_UMG_CharacterIdentity_Enhance:OnLoadAttrIcon(Image, Index)
  if not Image then
    return
  end
  if self.WidgetBP.UniFallView_SecondaryAttr then
    local Widget = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
    end
  end
end

function c_UMG_CharacterIdentity_Enhance:BindEvent_CharShow_AutoInsertion_Btn_Click_OnClicked()
  if self.isShowAuto then
    local costMaterial = self.PlayerDetailDataModule:GetCharacterAutoMatchExpItem(self.curInstID)
    if not costMaterial or _SP.SPUtil.CountTableNum(costMaterial) <= 0 then
      self:GetTrainingModule():ShowToastWidgetByID(1010900067)
      return
    end
    for k, v in pairs(self.materialItemList) do
      v.count = 0
      for _, item in pairs(costMaterial) do
        if item.item_id == v.item_id then
          v.count = item.count
        end
      end
    end
    self.isShowAuto = false
  else
    for k, v in pairs(self.materialItemList) do
      v.count = 0
    end
    self.isShowAuto = true
  end
  self.CostList:ResetAllItems()
  self:OnShowCharacterChangeLevel()
end

function c_UMG_CharacterIdentity_Enhance:BindEvent_Btn_LevelUp_ButtonClickedEvent()
  local hasMaterial = false
  for _, v in ipairs(self.materialItemList) do
    if v.count > 0 then
      hasMaterial = true
      break
    end
  end
  if not hasMaterial then
    self:GetTrainingModule():ShowToastWidgetByID(1010900066)
    return
  end
  local allExp, costCoin, toLevel, toExp = self.PlayerDetailDataModule:GetCharacterDestLevelByExpItem(self.curInstID, self.materialItemList)
  local CurCharacterData = self:GetCurrentCharacterData()
  local level = CurCharacterData.level or 1
  local curCharacterID = self:GetCurrentCharacterTableID()
  local curLevelMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExpFromTable(curCharacterID, level)
  local toLevelMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExpFromTable(curCharacterID, toLevel)
  self:_CacheRadialBarLevelUpContext(curLevelMaxExp > 0 and (CurCharacterData.exp or 0) / curLevelMaxExp or 0, toLevelMaxExp > 0 and toExp / toLevelMaxExp or 0, level, toLevel)
  local moneyType = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData"):GetMoneyType()
  local curCoinNum = _SP.NetWork:GetMoneyAmount(moneyType)
  if costCoin > curCoinNum then
    self:GetTrainingModule():ShowToastWidgetByID(1010900065)
    return
  end
  local materialItemList = {}
  for _, materialItem in ipairs(self.materialItemList) do
    if materialItem.count > 0 then
      materialItemList[#materialItemList + 1] = {
        item_id = materialItem.item_id,
        count = materialItem.count
      }
    end
  end
  self.ParentSubModule:EnterLevelUpFlow(self.curInstID, materialItemList)
  for _, v in ipairs(self.materialItemList) do
    v.count = 0
  end
  if self.CostList ~= nil then
    self.CostList:ResetAllItems()
  end
  self.ShowLevelUp = false
  self.isShowAuto = true
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharShow_AutoInsertion_Text_AutoInsertion_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900022)
  self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, 0)
end

function c_UMG_CharacterIdentity_Enhance:PlayCharacterLevelNotChangeAnimation(flow, step_name, action_name)
  if self.WidgetLevel and self.WidgetLevel:IsValid() then
    self.WidgetLevel:PlayAnimation(self.WidgetLevel.Up_Not)
  end
  self.ShowLevelUp = false
  self:_ImmediateRefreshOnLevelUp()
  self:_StartRadialBarConfirm(false, flow, step_name, action_name)
end

function c_UMG_CharacterIdentity_Enhance:PlayCharacterLevelChangeAnimation(flow, step_name, action_name)
  local context = self._radial_bar_level_up_context or {
    StartPercent = 0,
    TargetPercent = 0,
    LevelAfter = 0
  }
  self:_ImmediateRefreshOnLevelUp()
  self:_StartLevelNumberAnimation(context.LevelAfter or 0)
  self:_StartRadialBarConfirm(true, flow, step_name, action_name)
end

function c_UMG_CharacterIdentity_Enhance:OnCoreTick(delta_time)
  self:_TickRadialBarAnimation(delta_time)
end

function c_UMG_CharacterIdentity_Enhance:_ClampRadialBarPercent(percent)
  percent = percent or 0
  if percent < 0 then
    return 0
  end
  if percent > 1 then
    return 1
  end
  return percent
end

function c_UMG_CharacterIdentity_Enhance:_SetRadialBarCurrentPercent(percent)
  if not self.WidgetLevel or not self.WidgetLevel:IsValid() then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Enhance:_SetRadialBarCurrentPercent CharShow_RadialBar is nil")
    return false
  end
  self.WidgetLevel.Bar_Yellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetLevel.Bar_Yellow:SetPercent(self:_ClampRadialBarPercent(percent))
  self._radial_bar_preview_percent = nil
  self._radial_bar_preview_level = nil
  return true
end

function c_UMG_CharacterIdentity_Enhance:_SetRadialBarAnimationPercent(percent)
  if self._radial_bar_animation == nil or nil == self._radial_bar_animation.Bar then
    return
  end
  self._radial_bar_animation.Bar:SetPercent(self:_ClampRadialBarPercent(percent))
end

function c_UMG_CharacterIdentity_Enhance:_CacheRadialBarLevelUpContext(start_percent, target_percent, level_before, level_after)
  self._radial_bar_level_up_context = {
    StartPercent = self:_ClampRadialBarPercent(start_percent),
    TargetPercent = self:_ClampRadialBarPercent(target_percent),
    LevelBefore = level_before or 0,
    LevelAfter = level_after or level_before or 0
  }
end

function c_UMG_CharacterIdentity_Enhance:_ClearRadialBarAnimation()
  self._radial_bar_animation = nil
  self._radial_bar_preview_percent = nil
  self._radial_bar_preview_level = nil
  self._bar_anim_finished = false
  self._level_number_anim_finished = false
  self._level_number_anim_elapsed = nil
  self._pending_flow = nil
  self._pending_step_name = nil
  self._pending_action_name = nil
end

function c_UMG_CharacterIdentity_Enhance:_StartLevelNumberAnimation(level_after)
  self.WidgetBinding.CharShow_RadialBar_Text_Level_Text = level_after
  self.WidgetBinding.CharShow_RadialBar_Text_CurrentLevel_Text = level_after
  self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
  if self.WidgetLevel and self.WidgetLevel:IsValid() then
    self.WidgetLevel:PlayAnimation(self.WidgetLevel.Up_In)
  end
  self._level_number_anim_elapsed = 0
  self._level_number_anim_finished = false
end

function c_UMG_CharacterIdentity_Enhance:_ImmediateRefreshOnLevelUp()
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
  self.ShowLevelUp = false
  local CurCharacterData = self:GetCurrentCharacterData()
  local curLevel = CurCharacterData and CurCharacterData.level or 0
  local maxLevel = self.PlayerDetailDataModule:GetCharacterMaxLevel(self.curInstID)
  if curLevel >= maxLevel then
    self._is_max_level = true
    self.WidgetBinding.CharShow_RadialBar_Text_Exp_Text = ""
    self.WidgetBinding.CharShow_ConsumeProp_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_LevelUp_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.CharShow_IntroductionTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharShow_AutoInsertion:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Btn_LimitedText_Text_Limited_Text", 1010900023)
    self.WidgetBinding.Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = 1
    self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    if self.materialItemList then
      for _, v in ipairs(self.materialItemList) do
        v.count = 0
      end
    end
    if self.CostList ~= nil then
      self.CostList:ResetAllItems()
    end
    self.isShowAuto = true
    self.WidgetBinding.CharShow_AutoInsertion_Text_AutoInsertion_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900022)
    self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, 0)
    if CurCharacterData then
      local curExp = CurCharacterData.exp or 0
      local curMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExp(self.curInstID)
      self.WidgetBinding.CharShow_RadialBar_Text_Exp_Text = curExp .. "/" .. curMaxExp
    end
  end
  self:OnShowMaterialItem()
  self:OnShowCharacterAttribute()
end

function c_UMG_CharacterIdentity_Enhance:_StartRadialBarPreview(is_level_up, current_percent, target_percent, preview_level, instant_finish)
  if not self.WidgetLevel or not self.WidgetLevel:IsValid() then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Enhance:_StartRadialBarPreview CharShow_RadialBar is nil")
    return
  end
  current_percent = self:_ClampRadialBarPercent(current_percent)
  target_percent = self:_ClampRadialBarPercent(target_percent)
  if instant_finish then
    self._radial_bar_animation = nil
    self._radial_bar_preview_percent = target_percent
    self._radial_bar_preview_level = preview_level
    if is_level_up then
      self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 1
      self.WidgetBinding.CharShow_RadialBar_Text_NextLevel_Text = preview_level or 0
      self.WidgetLevel.Bar_Yellow:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_Dark:SetPercent(1)
      self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_DarkYellow:SetPercent(target_percent)
    else
      self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
      self.WidgetLevel.Bar_Yellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_Yellow:SetPercent(current_percent)
      self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_DarkYellow:SetPercent(target_percent)
    end
    return
  end
  if self._radial_bar_animation ~= nil and nil ~= self._radial_bar_animation.Mode and 1 == string.find(self._radial_bar_animation.Mode, "Preview") then
    local animation = self._radial_bar_animation
    if animation.Mode == "PreviewLevelToFull" or animation.Mode == "PreviewLevelFromZero" then
      local context = animation.Context or {}
      self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 1
      self.WidgetBinding.CharShow_RadialBar_Text_NextLevel_Text = context.LevelAfter or preview_level or 0
      self.WidgetLevel.Bar_Yellow:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_Dark:SetPercent(1)
      self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_DarkYellow:SetPercent(self:_ClampRadialBarPercent(context.TargetPercent or animation.TargetPercent))
    else
      self:_SetRadialBarAnimationPercent(animation.TargetPercent)
    end
  end
  local previous_preview_level = self._radial_bar_preview_level
  local previous_preview_percent = self._radial_bar_preview_percent
  local start_percent = current_percent
  if previous_preview_level == preview_level and nil ~= previous_preview_percent then
    start_percent = previous_preview_percent
  end
  self._radial_bar_preview_percent = target_percent
  self._radial_bar_preview_level = preview_level
  if is_level_up then
    local is_showing_preview_level = 1 == self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex
    local level_start_percent = current_percent
    if nil ~= previous_preview_percent then
      level_start_percent = previous_preview_percent
    end
    if not is_showing_preview_level then
      self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
    end
    self.WidgetLevel.Bar_Yellow:SetVisibility(is_showing_preview_level and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetLevel.Bar_Yellow:SetPercent(level_start_percent)
    self.WidgetLevel.Bar_Dark:SetVisibility(is_showing_preview_level and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.WidgetLevel.Bar_Dark:SetPercent(1)
    self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetLevel.Bar_DarkYellow:SetPercent(level_start_percent)
    if is_showing_preview_level and previous_preview_level == preview_level then
      self._radial_bar_animation = {
        Mode = "PreviewLevelFromZero",
        Bar = self.WidgetLevel.Bar_DarkYellow,
        StartPercent = level_start_percent,
        TargetPercent = target_percent,
        Duration = RADIAL_BAR_PREVIEW_DURATION,
        Elapsed = 0
      }
      return
    end
    self._radial_bar_animation = {
      Mode = "PreviewLevelToFull",
      Bar = self.WidgetLevel.Bar_DarkYellow,
      StartPercent = level_start_percent,
      TargetPercent = 1,
      Duration = RADIAL_BAR_PREVIEW_DURATION,
      Elapsed = 0,
      Context = {
        LevelAfter = preview_level or 0,
        TargetPercent = target_percent
      }
    }
    return
  end
  self.WidgetLevel.Bar_Yellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetLevel.Bar_Yellow:SetPercent(current_percent)
  self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetLevel.Bar_DarkYellow:SetPercent(start_percent)
  self._radial_bar_animation = {
    Mode = "Preview",
    Bar = self.WidgetLevel.Bar_DarkYellow,
    StartPercent = start_percent,
    TargetPercent = target_percent,
    Duration = RADIAL_BAR_PREVIEW_DURATION,
    Elapsed = 0
  }
end

function c_UMG_CharacterIdentity_Enhance:_StartRadialBarConfirm(is_level_up, flow, step_name, action_name)
  if not self.WidgetLevel or not self.WidgetLevel:IsValid() then
    self:_FinishRadialBarFlow(flow, step_name, action_name)
    return
  end
  local context = self._radial_bar_level_up_context or {
    StartPercent = 0,
    TargetPercent = 0,
    LevelAfter = 0
  }
  self._bar_anim_finished = false
  self._pending_flow = flow
  self._pending_step_name = step_name
  self._pending_action_name = action_name
  if not is_level_up then
    self._level_number_anim_finished = true
  end
  self._radial_bar_animation = nil
  self._radial_bar_preview_percent = nil
  self._radial_bar_preview_level = nil
  self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetLevel.Bar_Yellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetLevel.Bar_Yellow:SetPercent(context.StartPercent)
  self._radial_bar_animation = {
    Mode = is_level_up and "ConfirmLevelToFull" or "ConfirmNoLevel",
    Bar = self.WidgetLevel.Bar_Yellow,
    StartPercent = context.StartPercent,
    TargetPercent = is_level_up and 1 or context.TargetPercent,
    Duration = is_level_up and RADIAL_BAR_LEVEL_FULL_DURATION or RADIAL_BAR_CONFIRM_DURATION,
    Elapsed = 0,
    Context = context
  }
end

function c_UMG_CharacterIdentity_Enhance:_TickRadialBarAnimation(delta_time)
  local dt = delta_time or 0
  if self._level_number_anim_elapsed ~= nil and not self._level_number_anim_finished then
    self._level_number_anim_elapsed = self._level_number_anim_elapsed + dt
    if self._level_number_anim_elapsed >= LEVEL_NUMBER_ANIMATION_DURATION then
      self._level_number_anim_finished = true
      self._level_number_anim_elapsed = nil
      if self._bar_anim_finished then
        self:_FinishRadialBarFlow(self._pending_flow, self._pending_step_name, self._pending_action_name)
        self._pending_flow = nil
        self._pending_step_name = nil
        self._pending_action_name = nil
        return
      end
    end
  end
  local animation = self._radial_bar_animation
  if nil == animation then
    return
  end
  animation.Elapsed = animation.Elapsed + dt
  local rate = animation.Duration > 0 and animation.Elapsed / animation.Duration or 1
  if rate > 1 then
    rate = 1
  end
  local percent = animation.StartPercent + (animation.TargetPercent - animation.StartPercent) * rate
  animation.Bar:SetPercent(self:_ClampRadialBarPercent(percent))
  if rate < 1 then
    return
  end
  if animation.Mode == "PreviewLevelToFull" then
    local context = animation.Context or {}
    self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 1
    self.WidgetBinding.CharShow_RadialBar_Text_NextLevel_Text = context.LevelAfter or 0
    if self.WidgetLevel and self.WidgetLevel:IsValid() then
      self.WidgetLevel.Bar_Yellow:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetLevel.Bar_Dark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_Dark:SetPercent(1)
      self.WidgetLevel.Bar_DarkYellow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetLevel.Bar_DarkYellow:SetPercent(0)
    end
    animation.Mode = "PreviewLevelFromZero"
    animation.StartPercent = 0
    animation.TargetPercent = context.TargetPercent or 0
    animation.Duration = RADIAL_BAR_PREVIEW_DURATION
    animation.Elapsed = 0
    return
  end
  if animation.Mode == "ConfirmLevelToFull" then
    if self._is_max_level then
      self._is_max_level = false
      self:_FinishRadialBarAnimation()
      return
    end
    local context = animation.Context or {}
    if self.WidgetLevel and self.WidgetLevel:IsValid() then
      self.WidgetLevel.Bar_Yellow:SetPercent(0)
    end
    animation.Mode = "ConfirmLevelFromZero"
    animation.StartPercent = 0
    animation.TargetPercent = context.TargetPercent or 0
    animation.Duration = RADIAL_BAR_LEVEL_CURRENT_DURATION
    animation.Elapsed = 0
    return
  end
  if animation.Mode == "Preview" or animation.Mode == "PreviewLevelFromZero" then
    self._radial_bar_animation = nil
    return
  end
  self:_FinishRadialBarAnimation()
end

function c_UMG_CharacterIdentity_Enhance:_FinishRadialBarAnimation()
  local animation = self._radial_bar_animation
  if nil == animation then
    return
  end
  self._radial_bar_animation = nil
  self._bar_anim_finished = true
  if self._level_number_anim_finished then
    self:_FinishRadialBarFlow(self._pending_flow, self._pending_step_name, self._pending_action_name)
    self._pending_flow = nil
    self._pending_step_name = nil
    self._pending_action_name = nil
  end
end

function c_UMG_CharacterIdentity_Enhance:_FinishRadialBarFlow(flow, step_name, action_name)
  if nil ~= flow and nil ~= step_name and nil ~= action_name and flow:IsCurrentStep(step_name) then
    flow:OnStepActionFinish(step_name, action_name)
  end
end

function c_UMG_CharacterIdentity_Enhance:GetWidgetByMaterialID(MaterialID)
  local costItemLen = _SP.SPUtil.CountTableNum(self.materialItemList)
  if costItemLen <= 0 then
    return nil
  end
  for Index, v in pairs(self.materialItemList) do
    if v.item_id == MaterialID then
      local Widget = self.CostList:GetEntryWidgetFromItem(Index - 1)
      if Widget then
        return Widget
      else
        return nil
      end
    end
  end
  return nil
end

function c_UMG_CharacterIdentity_Enhance:OnItemLongPressByGamepad()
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
  training_module:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = 1}, "c_UMG_CharacterIdentity_Enhance")
end

function c_UMG_CharacterIdentity_Enhance:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and not self.PlayerDetailDataModule:IsCharacterNeedBreak(self.curInstID) and UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Button and self.materialItemList and #self.materialItemList > 0 then
    self:OnItemLongPressByGamepad()
    return true
  end
  return false
end

return c_UMG_CharacterIdentity_Enhance
