local c_UMG_CharacterMotive_Popup_InsRules = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterMotive_Popup_InsRules:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.checkBoxBinds = {}
  self.bindClick = {}
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001004)
end

function c_UMG_CharacterMotive_Popup_InsRules:OnUnInitialize()
end

function c_UMG_CharacterMotive_Popup_InsRules:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1951000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700064)
  self:onShowFilter()
end

function c_UMG_CharacterMotive_Popup_InsRules:onShowFilter()
  self.identityList = {}
  self.isChangeFilter = {}
  local IdentityTable = self.ParentSubModule.SubModuleConfig.EnhanceMatRareFilter
  self.curSelectedIndex = self.ParentSubModule:GetFilterRareIndex()
  for i, v in pairs(IdentityTable) do
    self.identityList[#self.identityList + 1] = v
    self.isChangeFilter[#self.isChangeFilter + 1] = self.curSelectedIndex == i
  end
  self.bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView:BP_SetListItems(#self.identityList)
end

function c_UMG_CharacterMotive_Popup_InsRules:OnEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  Widget:WBPSetState(1)
  Widget.UMG_Common_CheckBox_Single:WBPSetActive(self.isChangeFilter[Index])
  local filterData = self.identityList[Index]
  if self.checkBoxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
    self.checkBoxBinds[Index] = nil
  end
  self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_CheckBox_Single.ButtonClickedEvent, self, self.OnClickedButtonOption, Index, Widget)
  if self.bindClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindClick[Index])
    self.bindClick[Index] = nil
  end
  self.bindClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickedButtonOption, Index, Widget)
  Widget.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(filterData.KeyTran))
end

function c_UMG_CharacterMotive_Popup_InsRules:OnClickedButtonOption(DeleID, Index, Widget)
  _SP.AudioUtil.PlayAudioAt2DSync(14005)
  self.isChangeFilter[Index] = not self.isChangeFilter[Index]
  Widget.UMG_Common_CheckBox_Single:WBPSetActive(self.isChangeFilter[Index])
  if self.curSelectedIndex and self.curSelectedIndex ~= Index then
    self.isChangeFilter[self.curSelectedIndex] = false
    local LastWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(self.curSelectedIndex - 1)
    if LastWidget then
      LastWidget.UMG_Common_CheckBox_Single:WBPSetActive(false)
    end
  end
  self.curSelectedIndex = Index
end

function c_UMG_CharacterMotive_Popup_InsRules:OnHidden()
  for _, v in pairs(self.checkBoxBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.checkBoxBinds = {}
  for _, v in pairs(self.bindClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindClick = {}
  if self.bind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bind)
  end
  self.bind = nil
end

function c_UMG_CharacterMotive_Popup_InsRules:CloseSelfWidget()
  if self.isChangeFilter[self.curSelectedIndex] then
    self.ParentSubModule:SetFilterRareIndex(self.curSelectedIndex)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterMotive_Popup_InsRules:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterMotive_Popup_InsRules:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  self:CloseSelfWidget()
end

function c_UMG_CharacterMotive_Popup_InsRules:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterMotive_Popup_InsRules
