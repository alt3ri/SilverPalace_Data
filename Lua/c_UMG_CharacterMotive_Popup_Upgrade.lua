local c_UMG_CharacterMotive_Popup_Upgrade = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_Popup_Upgrade:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Ascend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LevelMax_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Breakthrough_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Breakthrough_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttributeModule")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text", 1000002004)
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnShow()
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1900999014)
  if self.bindMoitveAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMoitveAttr)
    self.bindMoitveAttr = nil
  end
  self.bindMoitveAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryAttrInitialized)
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnShowMotiveLvUp(UID, NewLevel, OldLevel)
  self.ViewModel:OpenWidget(self.WidgetName)
  self.ParentSubModule:OnLevelUpResultOpen()
  self.WidgetBP.Text_LevelMax:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBinding.Overlay_Ascend_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900073)
  self.WidgetBinding.Text_Breakthrough_1_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. OldLevel
  self.WidgetBinding.Text_Breakthrough_2_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. NewLevel
  _SP.UIManager:SwitchFocus(self.WidgetBP)
  local motiveData = self.PlayerDetailDataModule:GetMotiveData(UID)
  if not motiveData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_Upgrade:OnShowMotiveLvUp MotiveData is nil, UID: %s", tostring(UID))
    return
  end
  self.attributeList = {}
  self.attributeList = self.PlayerDetailDataModule:GetMotiveLevelUpAttributeDifferenceByTableID(motiveData.ID, motiveData.Break, motiveData.Refine, NewLevel, OldLevel, true)
  if not self.attributeList or 0 == #self.attributeList then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_Upgrade:OnShowMotiveLvUp attributeList is nil")
    return
  end
  self.WidgetBP.UniFallView:BP_SetListItems(#self.attributeList)
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnShowMotiveBreakthrough(UID, OldLevel, NewLevel)
  self.ViewModel:OpenWidget(self.WidgetName)
  self.WidgetBinding.Overlay_Ascend_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900069)
  _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900142), nil, NewLevel)
  self.WidgetBinding.Text_LevelMax_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900142)
  local motiveData = self.PlayerDetailDataModule:GetMotiveData(UID)
  if not motiveData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_Upgrade:OnShowMotiveBreakthrough MotiveData is nil, UID: %s", tostring(UID))
    return
  end
  local breakMax = self.PlayerDetailDataModule:GetMotiveBreakLevelShowMax()
  self.breakLv = NewLevel
  local newMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevel(UID)
  self.WidgetBinding.Text_Breakthrough_1_Text = motiveData.Level
  self.WidgetBinding.Text_Breakthrough_2_Text = newMaxLevel
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  self.WidgetBP.Text_LevelMax:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.breakInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_StarList.BP_OnEntryInitialized, self, self.OnEntryAfterInitialized)
  self.WidgetBP.UniFallView_StarList:BP_SetListItems(breakMax)
  self.attributeList = {}
  self.attributeList = self.PlayerDetailDataModule:GetBreakUpAttributeDifferenceByTableID(motiveData.ID, motiveData.Level, motiveData.Refine, NewLevel, OldLevel, true)
  if not self.attributeList or 0 == #self.attributeList then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_Upgrade:OnShowMotiveLvUp attributeList is nil")
    return
  end
  self.WidgetBP.UniFallView:BP_SetListItems(#self.attributeList)
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnEntryAttrInitialized(DeleID, i, Widget)
  i = i + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_Popup_Character_UpSuccess OnAttrEntryInitialized Widget is nil ! ")
    return
  end
  local attributeData = self.attributeList[i]
  if not attributeData then
    _SP.Logger.Log("c_UMG_Character_LevelBreakthrough:OnAttrEntryInitialized() attributeData is nil")
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local attributeIconPath = attributeData.Icon
  local attributeValue = attributeData.ValueBefore
  local attributeChangeValue = attributeData.ValueAfter or 0
  if Widget.Overlay_ReinforcemenTimes then
    Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if 0 == attributeChangeValue then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    local attributeShowName = attributeData.ShowName
    Widget.Text_Attribute:SetText(attributeShowName)
    Widget.Text_AttributePreValue:SetText(attributeValue)
    Widget.Text_AttributeNextValue:SetText(attributeChangeValue)
    self.IconLoader:LoadIcon(attributeIconPath, self, self.OnLoadAttributeIcon, i)
  end
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnLoadAttributeIcon(attributeIcon, index)
  local attributeItem = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(index - 1)
  if attributeIcon and attributeItem then
    attributeItem.Icon_Attribute:SetBrushFromTexture(attributeIcon)
  end
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnEntryAfterInitialized(DeleID, i, Widget)
  if not Widget then
    return
  end
  i = i + 1
  Widget:StopAllAnimations()
  if i <= self.breakLv then
    Widget.Bright:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:PlayAnimation(Widget.Star_UpNormal)
  else
    Widget:PlayAnimation(Widget.Star_Normal)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterMotive_Popup_Upgrade:OnHidden()
  if self.bindMoitveAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMoitveAttr)
    self.bindMoitveAttr = nil
  end
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  self.ParentSubModule:OnLevelUpResultClose()
  self.ParentSubModule:OnBreakUpResultClose()
end

function c_UMG_CharacterMotive_Popup_Upgrade:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterMotive_Popup_Upgrade
