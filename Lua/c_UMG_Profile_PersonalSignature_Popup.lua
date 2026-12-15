local c_UMG_Profile_PersonalSignature_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_PersonalSignature_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.SignatureSys = self:GetSubModuleSystem("SignatureUI")
end

function c_UMG_Profile_PersonalSignature_Popup:OnUnInitialize()
end

function c_UMG_Profile_PersonalSignature_Popup:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1011200084)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1011200085)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Decision_TextBlock_Title_Text", 1011220004)
  self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.Collapsed)
  self:_InitEditableText()
  self:SetButtonState(true)
  if self._on_text_changed_bind_id == nil then
    self._on_text_changed_bind_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.EditableText_Name.OnTextChanged, self, self._OnTextChanged)
  end
  self.SignatureSys:InitData()
end

function c_UMG_Profile_PersonalSignature_Popup:OnHidden()
  if self._on_text_changed_bind_id ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._on_text_changed_bind_id)
    self._on_text_changed_bind_id = nil
  end
end

function c_UMG_Profile_PersonalSignature_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget("UMG_Profile_PersonalSignature_Popup")
end

function c_UMG_Profile_PersonalSignature_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self.ViewModel:CloseWidget("UMG_Profile_PersonalSignature_Popup")
    return true
  end
  return false
end

function c_UMG_Profile_PersonalSignature_Popup:_CheckSignatureText(text)
  if nil == text or "" == text then
    return true, nil
  end
  local is_valid, tip_id = self.SignatureSys:CheckSensitiveBlock(text)
  if not is_valid then
    return false, tip_id
  end
  return self.SignatureSys:LocalCheckName(text)
end

function c_UMG_Profile_PersonalSignature_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local fullText = self.WidgetBP.EditableText_Name:GetText()
  local PopupSystem = self.SignatureSys:GetPopupSystem()
  if nil == PopupSystem then
    return
  end
  if nil == fullText or "" == fullText then
    self.SignatureSys:OnConfirmSignature("", false)
    self.ViewModel:CloseWidget("UMG_Profile_PersonalSignature_Popup")
    return
  end
  local bValid, tips = self:_CheckSignatureText(fullText)
  if not bValid then
    self:SetButtonState(false)
    if nil ~= tips then
      self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", tips)
      self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.Visible)
    end
    if PopupSystem then
      PopupSystem:ShowToastWidgetByID(tips)
    end
    return
  end
  self.SignatureSys:OnConfirmSignature(fullText, true)
  self.ViewModel:CloseWidget("UMG_Profile_PersonalSignature_Popup")
end

function c_UMG_Profile_PersonalSignature_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_Profile_PersonalSignature_Popup")
end

function c_UMG_Profile_PersonalSignature_Popup:_OnTextChanged(text)
  local ContentText = self.WidgetBP.EditableText_Name:GetText()
  local bIsCheck, tip_id = self:_CheckSignatureText(ContentText)
  self:SetButtonState(bIsCheck)
  if bIsCheck then
    self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if nil ~= tip_id then
    self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", tip_id)
  end
  self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.Visible)
end

function c_UMG_Profile_PersonalSignature_Popup:_InitEditableText()
  local EditableTextWidget = self.WidgetBP.EditableText_Name
  local Socialization = self.SignatureSys:GetSocialization()
  local PlayerIntroduction = Socialization:GetPlayerIntroduction()
  if nil == EditableTextWidget or nil == Socialization or nil == PlayerIntroduction then
    return
  end
  if "" == PlayerIntroduction then
    EditableTextWidget:SetText("")
  else
    EditableTextWidget:SetText(PlayerIntroduction)
  end
  EditableTextWidget:SetHintText(_SP.MultiLanguageManager:GetLanguageTransData(1011220027))
end

function c_UMG_Profile_PersonalSignature_Popup:SetButtonState(unlock)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisable(not unlock)
  if unlock then
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Btn_ClickArea_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Hover_Visibility", UE.ESlateVisibility.HitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Btn_ClickArea_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Profile_PersonalSignature_Popup
