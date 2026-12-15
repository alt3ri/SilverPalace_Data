local c_UMG_CharacterEquipment_Popup_Refine = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Popup_Refine:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SubAttr = {}
  self.oldAttr = {}
  self.RefineLevelArray = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_CharacterEquipment_Popup_Refine:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterEquipment_Popup_Refine:OnShow()
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1900999014)
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000002004)
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900018)
end

function c_UMG_CharacterEquipment_Popup_Refine:OnEquipRefineOver(msg, oldAttr)
  self.RefineLevelArray = msg.refine_level_array
  if 0 == _SP.SPUtil.CountTableNum(self.RefineLevelArray) then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Refine:OnEquipRefineOver msg.refine_level_array is empty")
  end
  local UID = msg.uid
  if not UID then
    return
  end
  self.SubAttr = {}
  self.EquipData = self.PlayerDetailDataModule:GetEquipmentData(UID)
  if not self.EquipData or not self.EquipData.SubAttributes then
    _SP.Logger.LogError("EquipData or SubAttributes is nil UID " .. UID)
    return
  end
  for _, v in pairs(self.EquipData.SubAttributes) do
    self.SubAttr[#self.SubAttr + 1] = v
  end
  self.oldAttr = oldAttr
  local EquipSubAttrLen = #self.SubAttr
  if 0 == EquipSubAttrLen then
    _SP.Logger.LogError("EquipSubAttrLen is 0 UID " .. UID)
    return
  end
  if self.bindEquipAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindEquipAttr)
    self.bindEquipAttr = nil
  end
  self.bindEquipAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEquipEntryInitialized)
  self.WidgetBP.UniFallView:BP_SetListItems(EquipSubAttrLen)
end

function c_UMG_CharacterEquipment_Popup_Refine:OnEquipEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local SubAttr = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, self.SubAttr[Index])
  local RefineLv = self.EquipData:GetRefineLevel(Index) or 0
  RefineLv = math.floor(RefineLv)
  if not SubAttr or not SubAttr.ShowName then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_Popup_Refine:OnEquipEntryInitialized SubAttr is nil, Index: %d", Index)
    return
  end
  local oldAttr = self.oldAttr[Index].AttrData or {}
  local oldAttrLevel = self.oldAttr[Index].RefineLV
  local newLv = self.RefineLevelArray[Index] or 0
  Widget.Text_Attribute:SetText(SubAttr.ShowName)
  local AttributeIconPath = self.ParentSubModule.SubModuleConfig.IconPath.AttributeIconPath .. SubAttr.Icon .. "." .. SubAttr.Icon
  if AttributeIconPath then
    self.IconLoader:LoadIcon(AttributeIconPath, self, self.OnLoadAttrIcon, Index)
  end
  local oldAttrValue = oldAttr and oldAttr.Value or 0
  if oldAttrLevel < newLv then
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    Widget.Text_AttributePreValue:SetText(oldAttrValue)
    Widget.Text_AttributeNextValue:SetText(SubAttr.Value)
    Widget.Text_ReinforcemenTimes:SetText(newLv - oldAttrLevel)
    Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
    Widget.Text_AttributeValue:SetText(SubAttr.Value)
    Widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterEquipment_Popup_Refine:OnLoadAttrIcon(ImageTexture, Index)
  if ImageTexture then
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      Widget.Icon_Attribute:SetBrushFromTexture(ImageTexture)
    end
  end
end

function c_UMG_CharacterEquipment_Popup_Refine:OnHidden()
  if self.bindEquipAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindEquipAttr)
    self.bindEquipAttr = nil
  end
end

function c_UMG_CharacterEquipment_Popup_Refine:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipment_Popup_Refine:BindEvent_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterEquipment_Popup_Refine
