local c_UMG_CharacterMotive_Popup_SpecialTraining = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local c_UMG_CharacterMotive_Popup_SpecialTraining = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnInitialize()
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

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnShow()
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1900999014)
  if self.bindMoitveAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMoitveAttr)
    self.bindMoitveAttr = nil
  end
  self.bindMoitveAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryAttrInitialized)
end

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnShowMotiveExtraBreakthrough(UID)
  self.ViewModel:OpenWidget(self.WidgetName)
  self.WidgetBinding.Overlay_Ascend_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900157)
  self.WidgetBinding.Text_LevelMax_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900142)
  local motiveData = self.PlayerDetailDataModule:GetMotiveData(UID)
  if not motiveData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_SpecialTraining:OnShowMotiveBreakthrough MotiveData is nil, UID: %s", tostring(UID))
    return
  end
  local IconPath = motiveData:GetMotiveIconPath()
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon)
  end
  self.attributeList = {}
  self.attributeList = self.PlayerDetailDataModule:GetBreakUpAttributeDifferenceByTableID(motiveData.ID, motiveData.Level, motiveData.Refine, motiveData.Break, motiveData.Break - 1, true)
  if not self.attributeList or 0 == #self.attributeList then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_SpecialTraining:OnShowMotiveLvUp attributeList is nil")
    return
  end
  self.WidgetBP.UniFallView:BP_SetListItems(#self.attributeList)
end

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnLoadIcon(Icon)
  if Icon then
    self.WidgetBP.Icon_Motive:SetBrushFromTexture(Icon)
  end
end

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnEntryAttrInitialized(DeleID, i, Widget)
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

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnLoadAttributeIcon(attributeIcon, index)
  local attributeItem = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(index - 1)
  if attributeIcon and attributeItem then
    attributeItem.Icon_Attribute:SetBrushFromTexture(attributeIcon)
  end
end

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnEntryAfterInitialized(DeleID, i, Widget)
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

function c_UMG_CharacterMotive_Popup_SpecialTraining:OnHidden()
  if self.bindMoitveAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMoitveAttr)
    self.bindMoitveAttr = nil
  end
  self.ParentSubModule:OnExtraBreakUpResultClose()
end

function c_UMG_CharacterMotive_Popup_SpecialTraining:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterMotive_Popup_SpecialTraining
