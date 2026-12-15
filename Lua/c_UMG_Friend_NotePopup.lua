local c_UMG_Friend_NotePopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local REMARK_REQUEST_TIMEOUT_SECONDS = 1

function c_UMG_Friend_NotePopup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EditableText_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Number_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_EditableText_Name_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local Socialization = self:GetOtherSubModule("Socialization")
  self.RemarkNameMaxLength = Socialization and Socialization.GetRemarkNameLength and tonumber(Socialization:GetRemarkNameLength()) or 14
  self.PlayerID = nil
  self.OldRemarkName = ""
  self.TextChangedBindID = nil
  self.TextCommittedBindID = nil
  self.UpdateFriendRemarkNameResultBindID = nil
  self.RemarkRequestTimeoutTimerHandleID = nil
  self.bRemarkRequesting = false
end

function c_UMG_Friend_NotePopup:SetFriendData(Friend)
  self.PlayerID = Friend and Friend.Profile and Friend.Profile.UID or nil
  local RemarkName = Friend and Friend.RemarkName
  self.OldRemarkName = type(RemarkName) == "string" and RemarkName or ""
end

function c_UMG_Friend_NotePopup:OnUnInitialize()
  self:ClearRemarkRequestingState()
  self:UnBindRemarkResultDelegate()
  self:UnBindRemarkTextChanged()
  self.PlayerID = nil
  self.OldRemarkName = ""
end

function c_UMG_Friend_NotePopup:OnShow()
  self:SetWidgetLuaBindingValue("EditableText_Text_Number_Visibility", UE.ESlateVisibility.Collapsed)
  self:InitLocalizedTexts()
  self:BindRemarkResultDelegate()
  self:BindRemarkTextChanged()
  self:ClearRemarkRequestingState()
  self:RefreshRemarkInput(self.OldRemarkName or "")
end

function c_UMG_Friend_NotePopup:OnHidden()
  self:ClearRemarkRequestingState()
  self:UnBindRemarkResultDelegate()
end

function c_UMG_Friend_NotePopup:Common_Out_OnAnimationEnd()
  self:ClearRemarkRequestingState()
  self:UnBindRemarkResultDelegate()
  self:UnBindRemarkTextChanged()
  self.PlayerID = nil
  self.OldRemarkName = ""
  c_UMG_Friend_NotePopup.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Friend_NotePopup:InitLocalizedTexts()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2, 1, false)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Decision_TextBlock_Title_Text", 1011200041)
  self:SetWidgetLuaBindingLocalizedText("EditableText_EditableText_Name_HintText", 1011200104)
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1011200106)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1000002001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010300232)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("EditableText_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_3_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Friend_NotePopup:GetRemarkTextWidget()
  local EditableText = self.WidgetBP and self.WidgetBP.EditableText
  return EditableText and EditableText.EditableText_Name or nil
end

function c_UMG_Friend_NotePopup:GetRemarkInputText()
  local TextContent = self:GetRemarkTextWidget()
  if TextContent and TextContent.GetText then
    return tostring(TextContent:GetText()) or ""
  end
  return ""
end

function c_UMG_Friend_NotePopup:SetRemarkInputText(Text)
  local TextContent = self:GetRemarkTextWidget()
  if not TextContent or not TextContent.SetText then
    _SP.Logger.LogWarn("[c_UMG_Friend_NotePopup:SetRemarkInputText] Text_Content missing")
    return
  end
  TextContent:SetText(Text and tostring(Text) or "")
end

function c_UMG_Friend_NotePopup:GetRemarkNameLength(name)
  if type(name) ~= "string" then
    return 0
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local length = 0
  local index = 1
  while index <= #name do
    local char_length = GetUtf8CharLength(string.byte(name, index))
    if char_length > 1 then
      length = length + 2
    else
      length = length + 1
    end
    index = index + char_length
  end
  return length
end

function c_UMG_Friend_NotePopup:ClipRemarkInputString(InText)
  local text = tostring(InText)
  local MaxLen = self.RemarkNameMaxLength
  local count = 0
  local result = {}
  for _, code in utf8.codes(text) do
    local char = utf8.char(code)
    local charCount = self:GetRemarkNameLength(char)
    if MaxLen < count + charCount then
      break
    end
    count = count + charCount
    result[#result + 1] = char
  end
  return table.concat(result)
end

function c_UMG_Friend_NotePopup:TryClipRemarkName(Text)
  local InText = nil ~= Text and tostring(Text) or self:GetRemarkInputText()
  local MaxLen = self.RemarkNameMaxLength
  if MaxLen < self:GetRemarkNameLength(InText) then
    local NewText = self:ClipRemarkInputString(InText)
    self:SetRemarkInputText(NewText)
    return NewText
  end
  return InText
end

function c_UMG_Friend_NotePopup:BindRemarkTextChanged()
  local TextContent = self:GetRemarkTextWidget()
  if not TextContent then
    _SP.Logger.LogWarn("[c_UMG_Friend_NotePopup:BindRemarkTextChanged] Text_Content missing")
    return
  end
  if self.TextChangedBindID == nil and TextContent.OnTextChanged then
    self.TextChangedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(TextContent.OnTextChanged, self, self.OnRemarkTextChangedDelegate)
  end
  if nil == self.TextCommittedBindID and TextContent.OnTextCommitted then
    self.TextCommittedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(TextContent.OnTextCommitted, self, self.OnRemarkTextCommittedDelegate)
  end
end

function c_UMG_Friend_NotePopup:UnBindRemarkTextChanged()
  if self.TextChangedBindID ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TextChangedBindID)
    self.TextChangedBindID = nil
  end
  if nil ~= self.TextCommittedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TextCommittedBindID)
    self.TextCommittedBindID = nil
  end
end

function c_UMG_Friend_NotePopup:OnRemarkTextChangedDelegate(_, Text)
  local TextContent = self:GetRemarkTextWidget()
  if TextContent and TextContent.IsComposing and TextContent:IsComposing() then
    return
  end
  local NewText = nil ~= Text and tostring(Text) or self:GetRemarkInputText()
  self:UpdateRemarkCharCount(NewText)
end

function c_UMG_Friend_NotePopup:OnRemarkTextCommittedDelegate(_, Text)
  local NewText = nil ~= Text and tostring(Text) or self:GetRemarkInputText()
  self:UpdateRemarkCharCount(NewText)
end

function c_UMG_Friend_NotePopup:RefreshRemarkInput(Text)
  local RemarkText = Text and tostring(Text) or ""
  self:SetRemarkInputText(RemarkText)
  self:UpdateRemarkCharCount(RemarkText)
end

function c_UMG_Friend_NotePopup:UpdateRemarkCharCount(Text)
  local RemarkText = Text and tostring(Text) or ""
  local CurLen = self:GetRemarkNameLength(RemarkText)
  local MaxLen = self.RemarkNameMaxLength
  local bOverLimit = CurLen > MaxLen
  self:SetWidgetLuaBindingValue("Text_Tips_Visibility", bOverLimit and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:RefreshConfirmButtonDisableState(bOverLimit)
end

function c_UMG_Friend_NotePopup:RefreshConfirmButtonDisableState(bOverLimit)
  local Btn = self.WidgetBP and self.WidgetBP.UMG_Popup_Bottom_Button and self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1
  if nil == Btn then
    return
  end
  if nil == bOverLimit then
    bOverLimit = self:GetRemarkNameLength(self:GetRemarkInputText()) > self.RemarkNameMaxLength
  end
  local bDisabled = true == bOverLimit
  if Btn.WBPSetDisable then
    Btn:WBPSetDisable(bDisabled)
  end
  local ClickArea = Btn.Btn_ClickArea
  if ClickArea and ClickArea.SetEnableInteraction then
    ClickArea:SetEnableInteraction(not bDisabled)
  end
end

function c_UMG_Friend_NotePopup:BindRemarkResultDelegate()
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil == Socialization or nil == Socialization.RegisterOnUpdateFriendRemarkNameResultDelegate then
    return
  end
  if nil ~= self.UpdateFriendRemarkNameResultBindID then
    return
  end
  self.UpdateFriendRemarkNameResultBindID = Socialization:RegisterOnUpdateFriendRemarkNameResultDelegate(self, self.OnUpdateFriendRemarkNameResult)
end

function c_UMG_Friend_NotePopup:UnBindRemarkResultDelegate()
  if self.UpdateFriendRemarkNameResultBindID == nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if Socialization and Socialization.UnRegisterOnUpdateFriendRemarkNameResultDelegate then
    Socialization:UnRegisterOnUpdateFriendRemarkNameResultDelegate(self.UpdateFriendRemarkNameResultBindID)
  end
  self.UpdateFriendRemarkNameResultBindID = nil
end

function c_UMG_Friend_NotePopup:ClearRemarkRequestTimeoutTimer()
  if self.RemarkRequestTimeoutTimerHandleID ~= nil and nil ~= self.ViewModel then
    self.ViewModel:ClearTimer(self.RemarkRequestTimeoutTimerHandleID)
  end
  self.RemarkRequestTimeoutTimerHandleID = nil
end

function c_UMG_Friend_NotePopup:ClearRemarkRequestingState()
  self:ClearRemarkRequestTimeoutTimer()
  self.bRemarkRequesting = false
end

function c_UMG_Friend_NotePopup:BeginRemarkRequesting()
  self.bRemarkRequesting = true
  self:ClearRemarkRequestTimeoutTimer()
  if self.ViewModel ~= nil and nil ~= self.ViewModel.StartTimer_Callback then
    self.RemarkRequestTimeoutTimerHandleID = self.ViewModel:StartTimer_Callback(REMARK_REQUEST_TIMEOUT_SECONDS, self, self.OnRemarkRequestTimeout, {})
  end
end

function c_UMG_Friend_NotePopup:OnRemarkRequestTimeout()
  self.RemarkRequestTimeoutTimerHandleID = nil
  if self.bRemarkRequesting ~= true then
    return
  end
  _SP.Logger.LogWarn("[c_UMG_Friend_NotePopup:OnRemarkRequestTimeout] unlock confirm after timeout")
  self.bRemarkRequesting = false
end

function c_UMG_Friend_NotePopup:OnUpdateFriendRemarkNameResult(UID, bSuccess)
  local TargetUID = tonumber(UID)
  if nil == TargetUID or nil == self.PlayerID or tonumber(self.PlayerID) ~= TargetUID then
    return
  end
  local bOk = true == bSuccess or 1 == tonumber(bSuccess)
  if bOk then
    self:ClearRemarkRequestingState()
    self:ClosePopup()
    return
  end
  self:ClearRemarkRequestingState()
end

function c_UMG_Friend_NotePopup:ClosePopup()
  if self.ViewModel and self.ViewModel.CloseWidget and self.WidgetName then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Friend_NotePopup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:ClosePopup()
end

function c_UMG_Friend_NotePopup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:ClosePopup()
end

function c_UMG_Friend_NotePopup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if self.bRemarkRequesting then
    return
  end
  local RemarkText = self:GetRemarkInputText()
  if RemarkText == (self.OldRemarkName or "") then
    self:ClosePopup()
    return
  end
  local CurLen = self:GetRemarkNameLength(RemarkText)
  if CurLen > self.RemarkNameMaxLength then
    self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    return
  end
  _SP.Logger.Log(string.format("[c_UMG_Friend_NotePopup:Confirm] playerID=%s remark=%s", tostring(self.PlayerID), tostring(RemarkText)))
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (Socialization and Socialization.Request_UpdateFriendRemarkName) or self.PlayerID == nil then
    _SP.Logger.LogWarn("[c_UMG_Friend_NotePopup:Confirm] Socialization or PlayerID missing")
    return
  end
  self:BeginRemarkRequesting()
  Socialization:Request_UpdateFriendRemarkName(self.PlayerID, RemarkText)
end

return c_UMG_Friend_NotePopup
