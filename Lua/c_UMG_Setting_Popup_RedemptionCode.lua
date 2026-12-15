local c_UMG_Setting_Popup_RedemptionCode = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local REDEMPTION_CODE_HINT_TEXT_LOCALIZE_ID = 1010300381

function c_UMG_Setting_Popup_RedemptionCode:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Warn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Warn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Btn_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EditableText_EditableText_Name_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EditableText_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EditableText_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Common_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Setting_Popup_RedemptionCode:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_Setting_Popup_RedemptionCode:OnShow()
  self.CDKeyModule = self:GetOtherSubModule("CDKey")
  self.bCanRedeem = false
  self:InitTransText()
  self:InitBaseState()
  self:RegisterDelegateEvents()
end

function c_UMG_Setting_Popup_RedemptionCode:OnHidden()
  self:UnRegisterDelegateEvents()
end

function c_UMG_Setting_Popup_RedemptionCode:OnCDKeyExchange(ResultCode)
  if 0 == ResultCode then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Setting_Popup_RedemptionCode:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Txt_Warn_Text", 1010300383)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Common_TextBlock_Title_Text", 1010300380)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EditableText_EditableText_Name_HintText", REDEMPTION_CODE_HINT_TEXT_LOCALIZE_ID)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_WBPText", 1000002001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_WBPText", 1000002012)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EditableText_UMG_InputPrompt_WBPText", 1000001009)
end

function c_UMG_Setting_Popup_RedemptionCode:InitBaseState()
  self.WidgetBP.UMG_Btn.Btn_1:WBPSetDisableNotHit(true)
  self:SetWidgetLuaBindingValue("Txt_Warn_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_EditableText_Text_Number_Text", "0/" .. tostring(self.ParentSubModule.SubModuleConfig.RedemptionCodeMaxLen))
  local InputWidget = self:GetInputWidget()
  if InputWidget then
    InputWidget:SetText("")
    InputWidget.SelectAllTextWhenFocused = true
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_EditableText, 1)
end

function c_UMG_Setting_Popup_RedemptionCode:GetInputWidget()
  local CommonEditableText = self.WidgetBP.UMG_Common_EditableText
  return CommonEditableText and CommonEditableText.EditableText_Name or nil
end

function c_UMG_Setting_Popup_RedemptionCode:GetInputText()
  local InputWidget = self:GetInputWidget()
  return InputWidget and tostring(InputWidget:GetText()) or ""
end

function c_UMG_Setting_Popup_RedemptionCode:GetInputTextLength(Text)
  if type(Text) ~= "string" then
    return 0
  end
  local Length = 0
  local Index = 1
  while Index <= #Text do
    local CharByteLen = _SP.SPUtil.GetUtf8CharLength(string.byte(Text, Index))
    Length = Length + (CharByteLen > 1 and 2 or 1)
    Index = Index + CharByteLen
  end
  return Length
end

function c_UMG_Setting_Popup_RedemptionCode:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.CDKeyModule and not self.OnCDKeyExchangeBindID then
    self.OnCDKeyExchangeBindID = self.CDKeyModule:RegisterCDKeyExchangeResult(self, self.OnCDKeyExchange)
  end
  local InputWidget = self:GetInputWidget()
  if InputWidget then
    if InputWidget.OnFocusReceived and not self.InputFocusReceivedBindID then
      self.InputFocusReceivedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(InputWidget.OnFocusReceived, self, self.OnInputFocusReceived)
    end
    if InputWidget.OnFocusLost and not self.InputFocusLostBindID then
      self.InputFocusLostBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(InputWidget.OnFocusLost, self, self.OnInputFocusLost)
    end
  end
end

function c_UMG_Setting_Popup_RedemptionCode:UnRegisterDelegateEvents()
  if self.OnCDKeyExchangeBindID then
    if self.CDKeyModule then
      self.CDKeyModule:UnRegisterCDKeyExchangeResult(self.OnCDKeyExchangeBindID)
    end
    self.OnCDKeyExchangeBindID = nil
  end
  if self.InputFocusReceivedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InputFocusReceivedBindID)
    self.InputFocusReceivedBindID = nil
  end
  if self.InputFocusLostBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InputFocusLostBindID)
    self.InputFocusLostBindID = nil
  end
end

function c_UMG_Setting_Popup_RedemptionCode:OnInputFocusReceived()
  self:SetWidgetLuaBindingValue("UMG_Common_EditableText_EditableText_Name_HintText", "")
end

function c_UMG_Setting_Popup_RedemptionCode:OnInputFocusLost()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EditableText_EditableText_Name_HintText", REDEMPTION_CODE_HINT_TEXT_LOCALIZE_ID)
end

function c_UMG_Setting_Popup_RedemptionCode:SanitizeRedemptionCode(Text)
  if type(Text) ~= "string" then
    return ""
  end
  return string.upper((string.gsub(Text, "[^%w]", "")))
end

function c_UMG_Setting_Popup_RedemptionCode:BindEvent_UMG_Common_EditableText_EditableText_Name_OnTextChanged(NewText)
  local InputWidget = self:GetInputWidget()
  if InputWidget and InputWidget:IsComposing() then
    return
  end
  NewText = tostring(NewText or "")
  local SanitizedText = self:SanitizeRedemptionCode(NewText)
  if SanitizedText ~= NewText and InputWidget then
    InputWidget:SetText(SanitizedText)
    return
  end
  local MaxLen = self.ParentSubModule.SubModuleConfig.RedemptionCodeMaxLen
  local RedemptionCodeLen = self:GetInputTextLength(NewText)
  local bIsValidLen = MaxLen >= RedemptionCodeLen
  local bHasContent = RedemptionCodeLen > 0
  local bCanRedeem = bIsValidLen and bHasContent
  local WarningTextVis = bIsValidLen and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Txt_Warn_Visibility", WarningTextVis)
  self:SetWidgetLuaBindingValue("UMG_Common_EditableText_Text_Number_Text", RedemptionCodeLen .. "/" .. tostring(MaxLen))
  self.WidgetBP.UMG_Btn.Btn_1:WBPSetDisableNotHit(not bCanRedeem)
  self.bCanRedeem = bCanRedeem
end

function c_UMG_Setting_Popup_RedemptionCode:BindEvent_UMG_Common_EditableText_EditableText_Name_OnTextCommitted(NewText)
  _SP.Logger.Log("c_UMG_Setting_Popup_RedemptionCode:BindEvent_UMG_Common_EditableText_EditableText_Name_OnTextCommitted NewText:%s", NewText)
end

function c_UMG_Setting_Popup_RedemptionCode:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  if self.bCanRedeem then
    local RedemptionCode = self:GetInputText()
    if self.CDKeyModule then
      _SP.Logger.Log("c_UMG_Setting_Popup_RedemptionCode:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent RedemptionCode:%s", RedemptionCode)
      self.CDKeyModule:ReqCDKeyExchange(RedemptionCode)
    end
  end
end

function c_UMG_Setting_Popup_RedemptionCode:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Setting_Popup_RedemptionCode:BindEvent_UMG_Popup_Top_Common_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Setting_Popup_RedemptionCode
