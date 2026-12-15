local c_UMG_CharacterIdentity_Popup_Upgrade = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterIdentity_Popup_Upgrade:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Breakthrough_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Breakthrough_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_StarList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CharacterAttributeList = {}
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_Text_Tips_Text", 1900999014)
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text", 1000002004)
  self._commonInEndHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self._commonInEndHandleID then
    self:UnRegisterCommonInAnimationEndDelegate(self._commonInEndHandleID)
    self._commonInEndHandleID = nil
  end
end

function c_UMG_CharacterIdentity_Popup_Upgrade:_OnCommonInAnimationEnd()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnShow()
  if self.WidgetBP.CharShow_Popup and self.WidgetBP.CharShow_Popup.Common_In then
    self.WidgetBP.CharShow_Popup:PlayAnimation(self.WidgetBP.CharShow_Popup.Common_In)
  end
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnInputDeviceChanged(DeviceType)
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnShowCharacterLevelUp(instID, levelBefore, levelAfter)
  self.ViewModel:OpenWidget(self.WidgetName)
  self.ParentSubModule:OnLevelUpResultOpen()
  if not (instID and levelBefore) or not levelAfter then
    _SP.Logger.LogError(" c_UMG_CharacterIdentity_Popup_Upgrade:OnShowCharacterLevelUp params is nil instID : " .. instID .. " levelBefore : " .. levelBefore .. " levelAfter : " .. levelAfter)
    return
  end
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900112)
  self.WidgetBP.Text_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBinding.UniFallView_StarList_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_Breakthrough_1_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. levelBefore
  self.WidgetBinding.Text_Breakthrough_2_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. levelAfter
  self.CharacterAttributeList = self.PlayerDetailDataModule:GetCharacterAttributesIncreaseWhenLevelUp(instID, levelAfter, levelBefore)
  if not self.CharacterAttributeList or 0 == #self.CharacterAttributeList then
    _SP.Logger.LogWarn(" c_UMG_CharacterIdentity_Popup_Upgrade:OnShowCharacterLevelUp CharacterAttributeList is nil or empty instID : " .. instID)
    return
  end
  if self.BindCharacterAttrInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindCharacterAttrInit)
    self.BindCharacterAttrInit = nil
  end
  self.BindCharacterAttrInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnAttrEntryInitialized)
  self.WidgetBP.UniFallView:BP_SetListItems(3)
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnShowCharacterBreakUp(instID, levelBefore, levelAfter)
  self.ViewModel:OpenWidget(self.WidgetName)
  if not (instID and levelBefore) or not levelAfter then
    _SP.Logger.LogError(" c_UMG_CharacterIdentity_Popup_Upgrade:OnShowCharacterLevelUp params is nil instID : " .. instID .. " levelBefore : " .. levelBefore .. " levelAfter : " .. levelAfter)
    return
  end
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900069)
  local curLevel = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData"):GetLevel(instID)
  local curMaxLevel = self.PlayerDetailDataModule:GetCharacterCurrentMaxLevel(instID)
  local breakMax = self.PlayerDetailDataModule:GetCharacterMaxBreakLevel(instID)
  self.breakLevel = levelAfter
  self.WidgetBinding.UniFallView_StarList_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900142), nil, levelAfter)
  self.WidgetBP.Text_Tips:SetText(Text)
  self.WidgetBP.Text_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.breakInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_StarList.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView_StarList:BP_SetListItems(breakMax)
  local LvText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134)
  self.WidgetBinding.Text_Breakthrough_1_Text = curLevel
  self.WidgetBinding.Text_Breakthrough_2_Text = curMaxLevel
  local CharacterID = self.PlayerDetailDataModule:GetCharacterIDByInstID(instID)
  self.CharacterAttributeList = self.PlayerDetailDataModule:GetCharacterAttributesIncreaseWhenBreakUpFromTable(CharacterID, curLevel, levelBefore, levelAfter)
  if not self.CharacterAttributeList or 0 == #self.CharacterAttributeList then
    _SP.Logger.LogWarn(" c_UMG_CharacterIdentity_Popup_Upgrade:OnShowCharacterLevelUp CharacterAttributeList is nil or empty instID : " .. instID)
    return
  end
  if self.BindCharacterAttrInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindCharacterAttrInit)
    self.BindCharacterAttrInit = nil
  end
  self.BindCharacterAttrInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnAttrEntryInitialized)
  self.WidgetBP.UniFallView:BP_SetListItems(3)
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnEntryInitialized(DelegateID, Index, Widget)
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
  else
    Widget.Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget:PlayAnimation(Widget.Star_Normal)
  end
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnAttrEntryInitialized(DeleID, i, Widget)
  i = i + 1
  if not Widget then
    return
  end
  local attributeData = self.CharacterAttributeList[i]
  local attrName = attributeData.ShowName
  Widget.Text_Attribute:SetText(attrName)
  local attrIconPath = attributeData.Icon
  if attrIconPath then
    self.IconLoader:LoadIcon(attrIconPath, self, self.OnLoadAttributeIcon, i)
  end
  if Widget.Overlay_ReinforcemenTimes then
    Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local ValueBefore = attributeData.ValueBefore or 0
  local ValueAfter = attributeData.ValueAfter or 0
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
  Widget.Text_AttributePreValue:SetText(ValueBefore)
  Widget.Text_AttributeNextValue:SetText(ValueAfter)
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnLoadAttributeIcon(Image, index)
  local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(index - 1)
  if Image and widget then
    widget.Icon_Attribute:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnExitKeyExecute()
  self.ViewModel:CloseWidget(self.WidgetName)
  return true
end

function c_UMG_CharacterIdentity_Popup_Upgrade:OnHidden()
  if self.BindCharacterAttrInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindCharacterAttrInit)
    self.BindCharacterAttrInit = nil
  end
  self.ParentSubModule:OnLevelUpResultClose()
  if self.breakInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.breakInitHandle)
    self.breakInitHandle = nil
  end
  self.ParentSubModule:OnBreakUpResultClose()
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
end

function c_UMG_CharacterIdentity_Popup_Upgrade:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  self:OnExitKeyExecute()
end

return c_UMG_CharacterIdentity_Popup_Upgrade
