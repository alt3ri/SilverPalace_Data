local Func = require("Module.MainModule_WantedPoster.SM_WP_WantedPosterGameplay.ChallengeEndlessContent.lt_WP_WPG_EndlessStageData").Func
local c_UMG_CharacterMotive_Enhance = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local RADIAL_BAR_PREVIEW_DURATION = 0.25
local RADIAL_BAR_CONFIRM_DURATION = 0.3
local RADIAL_BAR_LEVEL_FULL_DURATION = 0.25
local RADIAL_BAR_LEVEL_CURRENT_DURATION = 0.3
local LEVEL_NUMBER_ANIMATION_DURATION = 0.3

function c_UMG_CharacterMotive_Enhance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_RadialBar_Text_LevelTip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_PrimaryAttr_Image_AttributeIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharShow_PrimaryAttr_Text_Attribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_PrimaryAttr_Text_AttributeValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ItemFilter_Text_FilterConditions_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsert_Text_AutoInsertion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_RadialBar_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_CurrentLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_NextLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_ExpGained_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_ExpGained_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_RadialBar_Text_Exp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ItemFilter_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsert_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Deepen_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DataSystem = self:GetSubModuleSystem("Data")
  self.MaterialCostList = {}
  self.CurMotiveData = {}
  self.MotiveList = {}
  self.MotiveSubAttrs = {}
  self.bindItemClick = {}
  self.longPressBtns = {}
  self.bindItemReduceClick = {}
  self.bindItemReduceClickOnGamepad = {}
  self.ShowLevelUp = false
  self.ItemWidgetDelegateList = {}
  self.EnhanceMatRareFilter = self.ParentSubModule.SubModuleConfig.EnhanceMatRareFilter
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.IsAuto = true
  self.HasEnoughMoney = true
  self._radial_bar_animation = nil
  self._radial_bar_preview_percent = nil
  self._radial_bar_preview_level = nil
  self._radial_bar_level_up_context = nil
  self._radial_bar_tick_handle = nil
  self:SetWidgetLuaBindingLocalizedText("CharShow_ItemFilter_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("CharShow_AutoInsert_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Btn_Deepen_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("CharShow_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text", 1000001025)
end

function c_UMG_CharacterMotive_Enhance:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterMotive_Enhance:OnShow()
  self:OnShowWidgetText()
  self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item:ClearItems()
  self.WidgetBP.UniFallView_SecondaryAttr:ClearItems()
  self.WidgetBP.CharShow_RadialBar.WidgetSwitcher:SetRenderOpacity(1)
  self.bindMotiveLocked = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnRemoveLockedMotive)
  if self._radial_bar_tick_handle == nil then
    self._radial_bar_tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharShow_IntroductionTitle, 1, false)
end

function c_UMG_CharacterMotive_Enhance:OnRemoveLockedMotive(MotiveUID, LockState)
  for k, v in ipairs(self.MaterialCostList) do
    if v.UniqueID == MotiveUID and LockState then
      table.remove(self.MaterialCostList, k)
      break
    end
  end
  self.ParentSubModule:SetAutoMotiveLVItemList(self.MaterialCostList)
  self:OnShowMotiveConsumeItemList(self.MaterialCostList)
end

function c_UMG_CharacterMotive_Enhance:OnShowWidgetText()
  self.WidgetBinding.CharShow_RadialBar_Text_LevelTip_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134)
  self.WidgetBinding.CharShow_IntroductionTitle_Text_Introduction_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900019)
  self.WidgetBinding.Btn_Deepen_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900018)
  self.WidgetBinding.Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
  if self.bindFilterRareChanged then
    self.ParentSubModule:UnRegisterFilterRareChangedDelegate(self.bindFilterRareChanged)
    self.bindFilterRareChanged = nil
  end
  self.bindFilterRareChanged = self.ParentSubModule:RegisterFilterRareChangedDelegate(self, self.OnShowFilterRare)
  self:OnShowFilterRare()
end

function c_UMG_CharacterMotive_Enhance:OnShowFilterRare()
  local rareFilterIndex = self.ParentSubModule:GetFilterRareIndex() or 1
  self.WidgetBinding.CharShow_ItemFilter_Text_FilterConditions_Text = _SP.MultiLanguageManager:GetLanguageTransData(self.EnhanceMatRareFilter[rareFilterIndex].KeyTran)
end

function c_UMG_CharacterMotive_Enhance:OnShowMotiveInfo()
  local curMotiveUID = self.ParentSubModule:OnGetCurMotiveUID()
  if not curMotiveUID or 0 == curMotiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnShowMotiveInfo CurMotiveUID is nil or zero")
    return
  end
  self.CurMotiveData = self.PlayerDetailDataModule:GetMotiveData(curMotiveUID)
  if not self.CurMotiveData or 0 == _SP.SPUtil.CountTableNum(self.CurMotiveData) then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnShowMotiveInfo CurMotiveData is nil or empty curMotiveUID: " .. curMotiveUID)
    return
  end
  if self.BindMotiveLvListChanged then
    self.ParentSubModule:UnRegisterMotiveLvListChangedDelegate(self.BindMotiveLvListChanged)
    self.BindMotiveLvListChanged = nil
  end
  self.BindMotiveLvListChanged = self.ParentSubModule:RegisterMotiveLvListChangedDelegate(self, self.OnShowMotiveConsumeItemList)
  self:OnShowMotiveConsumeItemList()
end

function c_UMG_CharacterMotive_Enhance:OnShowMotiveLevel()
  local level = self.CurMotiveData.Level or 0
  local maxLevel = self.PlayerDetailDataModule:GetMotiveMaxLevel(self.CurMotiveData.UniqueID)
  self.WidgetLevel = self.WidgetBP.CharShow_RadialBar
  self:_ClearRadialBarAnimation()
  if level ~= maxLevel then
    self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
    self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharShow_RadialBar_Text_CurrentLevel_Text = level
    self.WidgetBinding.CharShow_RadialBar_Text_Level_Text = level
    local curMotiveExp = self.CurMotiveData.Exp or 0
    local curMotiveMaxExp = self.PlayerDetailDataModule:GetMotiveMaxExp(self.CurMotiveData.UniqueID)
    self.WidgetBinding.CharShow_RadialBar_Text_Exp_Text = string.format("%d/%d", curMotiveExp, curMotiveMaxExp)
    if self.WidgetLevel and self.WidgetLevel:IsValid() then
      self:_SetRadialBarCurrentPercent(curMotiveMaxExp > 0 and curMotiveExp / curMotiveMaxExp or 0)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnShowMotiveLevel CharShow_RadialBar is nil")
    end
    self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, 0)
    self.WidgetBP.CharShow_ConsumeProp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CharShow_ItemFilter:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CharShow_AutoInsert:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CharShow_IntroductionTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.Btn_Deepen_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.Btn_LimitedText:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
    self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharShow_RadialBar_Text_CurrentLevel_Text = level
    self.WidgetBinding.CharShow_RadialBar_Text_Level_Text = level
    self.WidgetBP.CharShow_ConsumeProp:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharShow_ItemFilter:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharShow_AutoInsert:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharShow_IntroductionTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_LimitedText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.Btn_Deepen_Visibility = UE.ESlateVisibility.Collapsed
    local hasExtraBreak = self.CurMotiveData:IsBreakSkinClaimed()
    local text = hasExtraBreak and 1010900157 or 1010900083
    self.WidgetBinding.Btn_LimitedText_Text_Limited_Text = _SP.MultiLanguageManager:GetLanguageTransData(text)
    self.WidgetBinding.Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = 1
    self.WidgetBinding.CharShow_RadialBar_Text_Exp_Text = ""
    if self.WidgetLevel and self.WidgetLevel:IsValid() then
      self:_SetRadialBarCurrentPercent(1)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnShowMotiveLevel Img_Bar_Yellow is nil")
    end
  end
end

function c_UMG_CharacterMotive_Enhance:OnShowMotiveChangeLevel(allExp, costCoin, toExp, toLevel, instant_finish)
  local level = self.CurMotiveData.Level or 0
  local curLevelMaxEXP = self.PlayerDetailDataModule:GetMotiveMaxExpInternal(self.CurMotiveData.Rare, toLevel)
  local currentLevelMaxEXP = self.PlayerDetailDataModule:GetMotiveMaxExpInternal(self.CurMotiveData.Rare, level)
  local current_percent = currentLevelMaxEXP > 0 and (self.CurMotiveData.Exp or 0) / currentLevelMaxEXP or 0
  local target_percent = curLevelMaxEXP > 0 and toExp / curLevelMaxEXP or 0
  allExp = math.floor(allExp)
  if toLevel == level then
    self.ShowLevelUp = false
    self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
    self:_StartRadialBarPreview(false, current_percent, target_percent, level, instant_finish)
    self:_CacheRadialBarLevelUpContext(current_percent, target_percent, level, toLevel)
  else
    self.ShowLevelUp = true
    self:_StartRadialBarPreview(true, current_percent, target_percent, toLevel, instant_finish)
    self:_CacheRadialBarLevelUpContext(current_percent, target_percent, level, toLevel)
  end
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Text = "+" .. math.floor(allExp)
  costCoin = costCoin or 0
  local moneyType = self.PlayerDetailDataModule:GetSubModuleSystem("MotiveData"):GetMoneyType()
  local curCoinNum = _SP.NetWork:GetMoneyAmount(moneyType)
  local costNum = ""
  if costCoin > curCoinNum then
    costNum = "<S_Red20>" .. costCoin .. "</>"
    self.WidgetBP.Btn_Deepen:WBPSetDisable(true)
    self.HasEnoughMoney = false
  else
    costNum = costCoin
    self.WidgetBP.Btn_Deepen:WBPSetDisable(false)
    self.HasEnoughMoney = true
  end
  self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, costNum)
end

function c_UMG_CharacterMotive_Enhance:OnShowMotiveAttribute(toLevel)
  local motiveMainAttrEnum = self.CurMotiveData.MainAttribute or 101
  local motiveAttr = {}
  if self.ShowLevelUp then
    local ToLevel = toLevel or self.CurMotiveData.Level
    motiveAttr = self.PlayerDetailDataModule:GetMotiveLevelUpAttributeDifference(self.CurMotiveData.UniqueID, ToLevel)
  else
    motiveAttr = self.PlayerDetailDataModule:GetMotiveLevelUpAttribute(self.CurMotiveData.UniqueID)
  end
  local motiveMainAttr = {}
  local subAttrs = {}
  for _, v in ipairs(motiveAttr) do
    table.insert(subAttrs, v)
  end
  if _SP.SPUtil.CountTableNum(motiveMainAttr) > 0 then
    self.WidgetBinding.CharShow_PrimaryAttr_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:OnShowMotiveMainAttr(motiveMainAttr)
  else
    _SP.Logger.Log("c_UMG_CharacterMotive_Enhance:OnShowMotiveAttribute motiveMainAttr is nil or empty motiveMainAttrEnum: " .. motiveMainAttrEnum)
    self.WidgetBinding.CharShow_PrimaryAttr_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.MotiveSubAttrs = subAttrs
  self:OnShowMotiveSubAttr()
end

function c_UMG_CharacterMotive_Enhance:OnShowMotiveMainAttr(AttrData)
  local attrName = AttrData.ShowName or ""
  self.WidgetBinding.CharShow_PrimaryAttr_Text_Attribute_Text = attrName
  local attrIconPath = self.OutsideAttributeModule:GetAttributeIconPath(AttrData.ID)
  if attrIconPath then
    self.IconLoader:LoadIcon(attrIconPath, self, self.OnLoadAttrIcon)
  end
  if self.ShowLevelUp then
    self.WidgetBinding.CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = 1
    local ValueBefore = AttrData.ValueBefore or 0
    local ValueAfter = AttrData.ValueAfter or 0
    self.WidgetBinding.CharShow_PrimaryAttr_Text_AttributeValue_1_Text = ValueBefore
    self.WidgetBinding.CharShow_PrimaryAttr_Text_AttributeValue_2_Text = ValueAfter
  else
    self.WidgetBinding.CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = 0
    local ValueBefore = AttrData.ValueBefore or 0
    self.WidgetBinding.CharShow_PrimaryAttr_Text_AttributeValue_Text = ValueBefore
  end
end

function c_UMG_CharacterMotive_Enhance:OnShowMotiveSubAttr()
  local lenAttr = #self.MotiveSubAttrs
  if 0 == lenAttr then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnShowMotiveSubAttr motiveSubAttrs is nil or empty motiveUID: " .. self.CurMotiveData.UniqueID)
    return
  end
  local lenAttrList = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryListNum()
  if lenAttrList > 0 then
    if lenAttr == lenAttrList then
      self.WidgetBP.UniFallView_SecondaryAttr:ResetAllItems()
    else
      self.WidgetBP.UniFallView_SecondaryAttr:BP_ResetItems(lenAttr)
    end
  else
    if self.bindInitAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitAttr)
      self.bindInitAttr = nil
    end
    self.bindInitAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
    self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(lenAttr)
  end
end

function c_UMG_CharacterMotive_Enhance:OnSubAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnSubAttrBreakEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  local attrData = self.MotiveSubAttrs[Index]
  if not attrData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnSubAttrBreakEntryInitialized attrData is nil Index: " .. Index)
    return
  end
  local attrName = attrData.ShowName or ""
  Widget.Text_Attribute:SetText(attrName)
  local attrIconPath = self.OutsideAttributeModule:GetAttributeIconPath(attrData.ID)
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

function c_UMG_CharacterMotive_Enhance:OnLoadAttrIcon(Image, Index)
  if not Image then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnLoadAttrIcon Image is nil")
    return
  end
  if Index then
    local Widget = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnLoadAttrIcon Widget is nil Index: " .. Index)
      return
    end
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  elseif self.WidgetBP.CharShow_PrimaryAttr then
    self.WidgetBP.CharShow_PrimaryAttr.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterMotive_Enhance:OnShowMotiveConsumeItemList(ConsumeItemList, instant_finish)
  self.MaterialCostList = ConsumeItemList or {}
  self.ConsumeWidgetList = self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item
  local lenAttrList = self.ConsumeWidgetList:GetEntryListNum()
  if lenAttrList > 0 then
    self.ConsumeWidgetList:ResetAllItems()
  else
    if self.bindInitConsumeItem then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitConsumeItem)
      self.bindInitConsumeItem = nil
    end
    self.bindInitConsumeItem = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ConsumeWidgetList.BP_OnEntryInitialized, self, self.OnConsumeItemEntryInitialized)
    if self.bindReleaseConsumeItem then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleaseConsumeItem)
      self.bindReleaseConsumeItem = nil
    end
    self.bindReleaseConsumeItem = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ConsumeWidgetList.BP_OnEntryReleased, self, self.OnConsumeItemEntryReleased)
    self.ConsumeWidgetList:BP_SetListItems(50)
  end
  if #self.MaterialCostList > 0 then
    local costList = {}
    for i, v in ipairs(self.MaterialCostList) do
      costList[i] = {}
      if v.UniqueID then
        costList[i].motive_unique_id = v.UniqueID
        costList[i].count = 1
      else
        costList[i].item_id = v.ItemID
        costList[i].count = v.count
      end
    end
    local allExp, costCoin, toLevel, toExp = self.PlayerDetailDataModule:GetMotiveDestLevelByExpItem(self.CurMotiveData.UniqueID, costList)
    if not instant_finish and nil ~= self._last_preview_exp and allExp <= self._last_preview_exp then
      instant_finish = true
    end
    self._last_preview_exp = allExp
    self:OnShowMotiveChangeLevel(allExp, costCoin, toExp, toLevel, instant_finish)
    if toLevel > self.CurMotiveData.Level then
      self:OnShowMotiveAttribute(toLevel)
    else
      self:OnShowMotiveAttribute()
    end
  else
    self._last_preview_exp = nil
    self.IsAuto = true
    self.ShowLevelUp = false
    self:OnShowMotiveLevel()
    self:OnShowMotiveAttribute()
  end
  local AutoText = self.IsAuto and _SP.MultiLanguageManager:GetLanguageTransData(1011900022) or _SP.MultiLanguageManager:GetLanguageTransData(1011900037)
  self.WidgetBinding.CharShow_AutoInsert_Text_AutoInsertion_Text = AutoText
end

function c_UMG_CharacterMotive_Enhance:OnConsumeItemEntryReleased(DeleID, Index, Widget)
  Index = Index + 1
  if self.bindItemClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindItemClick[Index])
    self.bindItemClick[Index] = nil
  end
  if self.bindItemReduceClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindItemReduceClick[Index])
    self.bindItemReduceClick[Index] = nil
  end
  if self.bindItemReduceClickOnGamepad[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindItemReduceClickOnGamepad[Index])
    self.bindItemReduceClickOnGamepad[Index] = nil
  end
  if self.ItemWidgetDelegateList[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ItemWidgetDelegateList[Index])
    self.ItemWidgetDelegateList[Index] = nil
  end
  local longPressBtn = self.longPressBtns[Index]
  if nil ~= longPressBtn then
    longPressBtn:UnBindLongPressCallback()
    longPressBtn:Detach()
  end
end

function c_UMG_CharacterMotive_Enhance:OnConsumeItemEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnConsumeItemEntryInitialized Widget is nil")
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 3, false)
  Index = Index + 1
  if self.ItemWidgetDelegateList[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ItemWidgetDelegateList[Index])
    self.ItemWidgetDelegateList[Index] = nil
  end
  if self.bindItemClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindItemClick[Index])
    self.bindItemClick[Index] = nil
  end
  self.bindItemClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedItem, Index, Widget)
  local longPressBtn = self.longPressBtns[Index]
  if nil == longPressBtn then
    longPressBtn = self.DataSystem:CreateLongPressBtns(self)
    longPressBtn:Attach(Widget.Btn_ClickArea)
    longPressBtn:BindLongPressCallback(self, self.OnItemLongPress, Index, Widget)
    self.longPressBtns[Index] = longPressBtn
  elseif longPressBtn:GetWidget() ~= Widget then
    longPressBtn:UnBindLongPressCallback()
    longPressBtn:Detach()
    longPressBtn:Attach(Widget.Btn_ClickArea)
    longPressBtn:BindLongPressCallback(self, self.OnItemLongPress, Index, Widget)
  end
  if self.bindItemReduceClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindItemReduceClick[Index])
    self.bindItemReduceClick[Index] = nil
  end
  if self.bindItemReduceClickOnGamepad[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindItemReduceClickOnGamepad[Index])
    self.bindItemReduceClickOnGamepad[Index] = nil
  end
  local consumeItem = self.MaterialCostList[Index]
  if not consumeItem then
    self.ItemWidgetDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, -1)
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local ItemID = 0
    local UID = consumeItem.UniqueID or 0
    local ItemCount = consumeItem.count
    local Text = ""
    if 0 ~= UID then
      local MotiveData = self.PlayerDetailDataModule:GetMotiveData(UID)
      if MotiveData then
        Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. MotiveData.Level
        ItemID = MotiveData.ItemID
      end
    else
      ItemID = consumeItem.ItemID
      local OwnCount = self.PlayerDetailDataModule:GetItemCount(ItemID)
      Text = ItemCount .. "/" .. OwnCount
    end
    if 0 ~= ItemID then
      self.ItemWidgetDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, Text, nil, true)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:OnConsumeItemEntryInitialized ItemID is 0 UID: " .. UID)
    end
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_Reduce:SetActiveByTag("Reduce")
    local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
    self.bindItemReduceClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index)
    self.bindItemReduceClickOnGamepad[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index)
    if 0 ~= UID then
      local MotiveData = self.PlayerDetailDataModule:GetMotiveData(UID)
      if MotiveData and MotiveData:IsBreakSkinClaimed() then
        local iconPath = MotiveData:GetMotiveIconPath()
        if iconPath then
          self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, Widget.ItemContent.Img_Item)
        end
      end
    end
  end
end

function c_UMG_CharacterMotive_Enhance:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_CharacterMotive_Enhance:OnClickedItem(DeleID, Index, Widget)
  _SP.Logger.Log("c_UMG_CharacterMotive_Enhance:OnClickedItem Index: " .. Index)
  local MaterialCost = self.MaterialCostList[Index]
  if MaterialCost and not MaterialCost.UniqueID then
    if self.ParentSubModule:OnCanAddMotiveLvCostItem() then
      local OwnCount = self.PlayerDetailDataModule:GetItemCount(MaterialCost.ItemID)
      if OwnCount <= self.MaterialCostList[Index].count then
        self:GetTrainingModule():ShowToastWidgetByID(1011900011)
        return
      end
      self.MaterialCostList[Index].count = self.MaterialCostList[Index].count + 1
      Widget.ItemContent.Txt_Num:SetText(self.MaterialCostList[Index].count .. "/" .. OwnCount)
      self.ParentSubModule:SetAutoMotiveLVItemList(self.MaterialCostList)
      self:OnShowMotiveConsumeItemList(self.MaterialCostList)
    else
      self:GetTrainingModule():ShowToastWidgetByID(1010900077)
    end
  else
    local Controller = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
    if Controller then
      Controller:OnSetListVis(true, false)
    end
    self.ParentSubModule:OnShowMotiveLvUptList(true)
  end
end

function c_UMG_CharacterMotive_Enhance:OnItemLongPress(Index, Widget)
  local material = self.MaterialCostList[Index]
  if nil == material then
    return
  end
  local ItemID = material.ItemID
  if nil == ItemID then
    if nil ~= material.UniqueID then
      local MotiveData = nil ~= self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetMotiveData(material.UniqueID) or nil
      if nil ~= MotiveData then
        ItemID = MotiveData.ItemID
      end
    end
    if nil == ItemID then
      return
    end
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:OnShowPropsTips({
    ItemListIds = {ItemID},
    CurClickIndex = 1
  }, "c_UMG_CharacterMotive_Enhance")
end

function c_UMG_CharacterMotive_Enhance:OnClickedItemReduce(DeleID, Index)
  local MaterialCost = self.MaterialCostList[Index]
  if MaterialCost then
    if not MaterialCost.UniqueID then
      self.MaterialCostList[Index].count = self.MaterialCostList[Index].count - 1
      if self.MaterialCostList[Index].count < 1 then
        table.remove(self.MaterialCostList, Index)
      end
    else
      table.remove(self.MaterialCostList, Index)
    end
    self.ParentSubModule:SetAutoMotiveLVItemList(self.MaterialCostList)
    self:OnShowMotiveConsumeItemList(self.MaterialCostList, true)
  end
end

function c_UMG_CharacterMotive_Enhance:OnHidden()
  self:_ClearRadialBarAnimation()
  if self._radial_bar_tick_handle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._radial_bar_tick_handle)
    self._radial_bar_tick_handle = nil
  end
  for _, v in pairs(self.ItemWidgetDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ItemWidgetDelegateList = {}
  for _, v in pairs(self.bindItemClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindItemClick = {}
  for _, btn in pairs(self.longPressBtns) do
    btn:Detach()
    btn:UnBindLongPressCallback()
    self.DataSystem:DestroyLongPressBtns(btn)
  end
  _SP.SPUtil.ResetTable(self.longPressBtns)
  for _, v in pairs(self.bindItemReduceClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindItemReduceClick = {}
  for _, v in pairs(self.bindItemReduceClickOnGamepad) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindItemReduceClickOnGamepad = {}
  if self.bindInitAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitAttr)
    self.bindInitAttr = nil
  end
  if self.bindInitConsumeItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitConsumeItem)
    self.bindInitConsumeItem = nil
  end
  if self.bindFilterRareChanged then
    self.ParentSubModule:UnRegisterFilterRareChangedDelegate(self.bindFilterRareChanged)
    self.bindFilterRareChanged = nil
  end
  if self.BindMotiveLvListChanged then
    self.ParentSubModule:UnRegisterMotiveLvListChangedDelegate(self.BindMotiveLvListChanged)
    self.BindMotiveLvListChanged = nil
  end
  if self.bindReleaseConsumeItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleaseConsumeItem)
    self.bindReleaseConsumeItem = nil
  end
  if self.bindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    self.bindMotiveLocked = nil
  end
  self.ParentSubModule:SetAutoMotiveLVItemList({})
  self.WidgetLevel = nil
  self.MaterialCostList = {}
end

function c_UMG_CharacterMotive_Enhance:BindEvent_CharShow_ItemFilter_Btn_Filter_OnClicked()
  self.ViewModel:OpenWidget("UMG_CharacterMotive_Popup_InsRules")
end

function c_UMG_CharacterMotive_Enhance:BindEvent_CharShow_AutoInsert_Btn_Click_OnClicked()
  local MaterialCostList = {}
  if self.IsAuto then
    local CanAddCostItem = self.ParentSubModule:OnCanAddMotiveLvCostItem() or false
    if not CanAddCostItem then
      self:GetTrainingModule():ShowToastWidgetByID(1010900077)
      return
    end
    local constCostCountMax = self.PlayerDetailDataModule:GetConstCostCountMax()
    if constCostCountMax <= #self.MaterialCostList then
      self:GetTrainingModule():ShowToastWidgetByID(1011900038)
      return
    end
    local rareFilterIndex = self.ParentSubModule:GetFilterRareIndex() or 1
    local rare = self.EnhanceMatRareFilter[rareFilterIndex].Rare
    for _, existing_material in ipairs(self.MaterialCostList) do
      local material = {}
      if existing_material.UniqueID then
        material.motive_unique_id = existing_material.UniqueID
        material.count = 1
      else
        material.item_id = existing_material.ItemID
        material.count = existing_material.count
      end
      MaterialCostList[#MaterialCostList + 1] = material
    end
    MaterialCostList = self.PlayerDetailDataModule:GetMotiveAutoMatchExpItem(self.CurMotiveData.UniqueID, 50, rare, MaterialCostList)
    if not MaterialCostList or 0 == #MaterialCostList then
      self:GetTrainingModule():ShowToastWidgetByID(1010900067)
      return
    end
  else
    MaterialCostList = {}
  end
  self.IsAuto = not self.IsAuto
  local costList = {}
  for i, v in ipairs(MaterialCostList) do
    costList[i] = {}
    if v.motive_unique_id then
      costList[i].UniqueID = v.motive_unique_id
    end
    if v.item_id then
      costList[i].ItemID = v.item_id
    end
    costList[i].count = v.count or 0
  end
  self.ParentSubModule:SetAutoMotiveLVItemList(costList)
  self:OnShowMotiveConsumeItemList(costList)
end

function c_UMG_CharacterMotive_Enhance:BindEvent_Btn_Deepen_ButtonClickedEvent()
  if not self.HasEnoughMoney then
    self:GetTrainingModule():ShowToastWidgetByID(1010900065)
    return
  end
  if not self.MaterialCostList or 0 == #self.MaterialCostList then
    self:GetTrainingModule():ShowToastWidgetByID(1011900015)
    return
  end
  local costList = {}
  for i, v in ipairs(self.MaterialCostList) do
    costList[i] = {}
    if v.UniqueID then
      costList[i].motive_unique_id = v.UniqueID
      costList[i].count = 1
    else
      costList[i].item_id = v.ItemID
      costList[i].count = v.count
    end
  end
  local hasRare = false
  local hasLevel = false
  local hasRefine = false
  for _, v in pairs(costList) do
    if v.motive_unique_id then
      local motive_data = self.PlayerDetailDataModule:GetMotiveData(v.motive_unique_id)
      if nil == motive_data then
        _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance: MotiveData not found by unique id = %s", tostring(v.motive_unique_id))
        return
      end
      local rare = motive_data.Rare
      local level = motive_data.Level
      local refine = motive_data.Refine
      if rare >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple then
        hasRare = true
        break
      end
      if level > 1 then
        hasLevel = true
        break
      end
      if refine > 1 then
        hasRefine = true
        break
      end
    end
  end
  if hasRare or hasLevel or hasRefine then
    local args = {}
    local tipsID = hasRare and 1010900091 or 1010900131
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    local tips = _SP.MultiLanguageManager:GetLanguageTransData(tipsID)
    args.content = tips
    args.confirmCallBack = self.MotiveLevelUp
    args.cancelCallBack = self.OnClickCancel
    args.luaObject = self
    self:GetTrainingModule():OnOpenDialog(args)
  else
    self:_CacheRadialBarLevelUpContextByCostList(costList)
    self.ParentSubModule:EnterLevelUpFlow(self.CurMotiveData.UniqueID, costList)
    self.ParentSubModule:SetAutoMotiveLVItemList({})
    self:_ClearMaterialSelection()
  end
end

function c_UMG_CharacterMotive_Enhance:MotiveLevelUp()
  local costList = {}
  for i, v in ipairs(self.MaterialCostList) do
    costList[i] = {}
    if v.UniqueID then
      costList[i].motive_unique_id = v.UniqueID
      costList[i].count = 1
    else
      costList[i].item_id = v.ItemID
      costList[i].count = v.count
    end
  end
  self:_CacheRadialBarLevelUpContextByCostList(costList)
  self.ParentSubModule:EnterLevelUpFlow(self.CurMotiveData.UniqueID, costList)
  self.ParentSubModule:SetAutoMotiveLVItemList({})
  self:_ClearMaterialSelection()
end

function c_UMG_CharacterMotive_Enhance:_ClearMaterialSelection()
  self.MaterialCostList = {}
  self._last_preview_exp = nil
  if self.ConsumeWidgetList then
    self.ConsumeWidgetList:ResetAllItems()
  end
  self.IsAuto = true
  self.ShowLevelUp = false
  self.WidgetBinding.CharShow_AutoInsert_Text_AutoInsertion_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900022)
  self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1010900032, nil, 0)
end

function c_UMG_CharacterMotive_Enhance:OnClickCancel()
end

function c_UMG_CharacterMotive_Enhance:PlayMotiveLevelNotChangeAnimation(flow, step_name, action_name)
  if self.WidgetLevel and self.WidgetLevel:IsValid() then
    self.WidgetLevel:PlayAnimation(self.WidgetLevel.Up_Not)
  end
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if Controller then
    Controller:PlayCardAnimation(1)
  end
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
  self.ShowLevelUp = false
  self:_ImmediateRefreshOnLevelUp()
  self:_StartRadialBarConfirm(false, flow, step_name, action_name)
end

function c_UMG_CharacterMotive_Enhance:PlayMotiveLevelChangeAnimation(flow, step_name, action_name)
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if Controller then
    Controller:PlayCardAnimation(1)
  end
  local context = self._radial_bar_level_up_context or {
    StartPercent = 0,
    TargetPercent = 0,
    LevelAfter = 0
  }
  self:_ImmediateRefreshOnLevelUp()
  self:_StartLevelNumberAnimation(context.LevelAfter or 0)
  self:_StartRadialBarConfirm(true, flow, step_name, action_name)
end

function c_UMG_CharacterMotive_Enhance:OnCoreTick(delta_time)
  self:_TickRadialBarAnimation(delta_time)
end

function c_UMG_CharacterMotive_Enhance:_ClampRadialBarPercent(percent)
  percent = percent or 0
  if percent < 0 then
    return 0
  end
  if percent > 1 then
    return 1
  end
  return percent
end

function c_UMG_CharacterMotive_Enhance:_SetRadialBarCurrentPercent(percent)
  if not self.WidgetLevel or not self.WidgetLevel:IsValid() then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:_SetRadialBarCurrentPercent CharShow_RadialBar is nil")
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

function c_UMG_CharacterMotive_Enhance:_SetRadialBarAnimationPercent(percent)
  if self._radial_bar_animation == nil or nil == self._radial_bar_animation.Bar then
    return
  end
  self._radial_bar_animation.Bar:SetPercent(self:_ClampRadialBarPercent(percent))
end

function c_UMG_CharacterMotive_Enhance:_CacheRadialBarLevelUpContext(start_percent, target_percent, level_before, level_after)
  self._radial_bar_level_up_context = {
    StartPercent = self:_ClampRadialBarPercent(start_percent),
    TargetPercent = self:_ClampRadialBarPercent(target_percent),
    LevelBefore = level_before or 0,
    LevelAfter = level_after or level_before or 0
  }
end

function c_UMG_CharacterMotive_Enhance:_CacheRadialBarLevelUpContextByCostList(cost_list)
  if self.CurMotiveData == nil or nil == self.CurMotiveData.UniqueID then
    return
  end
  local _, _, toLevel, toExp = self.PlayerDetailDataModule:GetMotiveDestLevelByExpItem(self.CurMotiveData.UniqueID, cost_list)
  local level = self.CurMotiveData.Level or 0
  local currentMaxExp = self.PlayerDetailDataModule:GetMotiveMaxExpInternal(self.CurMotiveData.Rare, level)
  local targetMaxExp = self.PlayerDetailDataModule:GetMotiveMaxExpInternal(self.CurMotiveData.Rare, toLevel)
  local currentPercent = currentMaxExp > 0 and (self.CurMotiveData.Exp or 0) / currentMaxExp or 0
  local targetPercent = targetMaxExp > 0 and toExp / targetMaxExp or 0
  self:_CacheRadialBarLevelUpContext(currentPercent, targetPercent, level, toLevel)
end

function c_UMG_CharacterMotive_Enhance:_ClearRadialBarAnimation()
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

function c_UMG_CharacterMotive_Enhance:_StartLevelNumberAnimation(level_after)
  self.WidgetBinding.CharShow_RadialBar_Text_Level_Text = level_after
  self.WidgetBinding.CharShow_RadialBar_Text_CurrentLevel_Text = level_after
  self.WidgetBinding.CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = 0
  if self.WidgetLevel and self.WidgetLevel:IsValid() then
    self.WidgetLevel:PlayAnimation(self.WidgetLevel.Up_In)
  end
  self._level_number_anim_elapsed = 0
  self._level_number_anim_finished = false
end

function c_UMG_CharacterMotive_Enhance:_ImmediateRefreshOnLevelUp()
  self.WidgetBinding.CharShow_RadialBar_Text_ExpGained_Visibility = UE.ESlateVisibility.Collapsed
  self.ShowLevelUp = false
  if self.CurMotiveData then
    local curLevel = self.CurMotiveData.Level or 0
    local maxLevel = self.PlayerDetailDataModule:GetMotiveMaxLevel(self.CurMotiveData.UniqueID)
    if curLevel >= maxLevel then
    else
      local curLevel = self.CurMotiveData.Level or 0
      self.WidgetBinding.CharShow_RadialBar_Text_CurrentLevel_Text = curLevel
      self.WidgetBinding.CharShow_RadialBar_Text_Level_Text = curLevel
      local curMotiveExp = self.CurMotiveData.Exp or 0
      local curMotiveMaxExp = self.PlayerDetailDataModule:GetMotiveMaxExp(self.CurMotiveData.UniqueID)
      self.WidgetBinding.CharShow_RadialBar_Text_Exp_Text = string.format("%d/%d", curMotiveExp, curMotiveMaxExp)
      if self.WidgetLevel and self.WidgetLevel:IsValid() then
        self:_SetRadialBarCurrentPercent(curMotiveMaxExp > 0 and curMotiveExp / curMotiveMaxExp or 0)
      end
      self:OnShowMotiveAttribute()
    end
  end
end

function c_UMG_CharacterMotive_Enhance:_StartRadialBarPreview(is_level_up, current_percent, target_percent, preview_level, instant_finish)
  if not self.WidgetLevel or not self.WidgetLevel:IsValid() then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance:_StartRadialBarPreview CharShow_RadialBar is nil")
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

function c_UMG_CharacterMotive_Enhance:_StartRadialBarConfirm(is_level_up, flow, step_name, action_name)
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

function c_UMG_CharacterMotive_Enhance:_TickRadialBarAnimation(delta_time)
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

function c_UMG_CharacterMotive_Enhance:_FinishRadialBarAnimation()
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

function c_UMG_CharacterMotive_Enhance:_FinishRadialBarFlow(flow, step_name, action_name)
  if nil ~= flow and nil ~= step_name and nil ~= action_name and flow:IsCurrentStep(step_name) then
    flow:OnStepActionFinish(step_name, action_name)
  end
end

function c_UMG_CharacterMotive_Enhance:OnItemLongPressByGamepad()
  local ItemListIds = {}
  if self.MaterialCostList then
    for _, v in ipairs(self.MaterialCostList) do
      table.insert(ItemListIds, v.ItemID)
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

return c_UMG_CharacterMotive_Enhance
