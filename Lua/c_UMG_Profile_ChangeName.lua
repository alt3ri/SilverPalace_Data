local c_UMG_Profile_ChangeName = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_ChangeName:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_1_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TipsTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_1_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.RenameSys = self:GetSubModuleSystem("RenameUI")
  self.RenameTimeHandle = nil
  self.RenameUnlockHandle = nil
  self._bWaitingServer = false
end

function c_UMG_Profile_ChangeName:OnUnInitialize()
  self:UnRegisterInferredBindings()
  if self.RenameTimeHandle then
    self.RenameSys:UnRegisterRenameTimeToUIDelegate(self.RenameTimeHandle)
    self.RenameTimeHandle = nil
  end
  if self.RenameUnlockHandle then
    self.RenameSys:UnRegisterUnlockRenameUIDelegate(self.RenameUnlockHandle)
    self.RenameUnlockHandle = nil
  end
end

function c_UMG_Profile_ChangeName:OnShow()
  self._bWaitingServer = false
  self.RenameTimeHandle = self.RenameSys:RegisterRenameTimeToUIDelegate(self, self.OnRenameTimeChanged)
  self.RenameUnlockHandle = self.RenameSys:RegisterUnlockRenameUIDelegate(self, self.UnlockAfterRenameFailed)
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_Decision_TextBlock_Title_Text", self.RenameSys:GetTitleText() or "")
  local playerName = self.RenameSys:GetCurrentTargetName() or ""
  local NameEmptyStr = self.RenameSys:localizationTextByKey("NameEmpty")
  self.WidgetBP.EditableText.EditableText_Name:SetText(playerName)
  self.WidgetBP.EditableText.EditableText_Name:SetHintText(NameEmptyStr)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", self.RenameSys:localizationTextIDByKey("CancelBtn") or 0)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", self.RenameSys:localizationTextIDByKey("ConfirmBtn") or 0)
  self:SetButtonState(true)
  self:SetCancelButtonState(true)
  self:RegisterInferredBindings()
  self.WidgetBP.EditableText.EditableText_Name:SetIsEnabled(true)
  self:SetWidgetLuaBindingLocalizedText("EditableText_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self.WidgetBP.EditableText.EditableText_Name:SetSelectAllTextWhenFocused(true)
  self:RefreshAllState()
  self:UpdateTime()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2, 1, false)
end

function c_UMG_Profile_ChangeName:OnHidden()
  self:UnRegisterInferredBindings()
  if self.RenameTimeHandle then
    self.RenameSys:UnRegisterRenameTimeToUIDelegate(self.RenameTimeHandle)
    self.RenameTimeHandle = nil
  end
  if self.RenameUnlockHandle then
    self.RenameSys:UnRegisterUnlockRenameUIDelegate(self.RenameUnlockHandle)
    self.RenameUnlockHandle = nil
  end
  self.RenameSys:OnChangeNameWidgetHide()
end

function c_UMG_Profile_ChangeName:RegisterInferredBindings()
  local InputWidget = self.WidgetBP.EditableText.EditableText_Name
  if self.Bind_OnEditableTextChangedEvent == nil then
    self.Bind_OnEditableTextChangedEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(InputWidget.OnTextChanged, self, self.EditableText_Text_OnTextChanged)
  end
  if InputWidget.OnFocusReceived and nil == self.Bind_OnEditableTextFocusReceivedEvent then
    self.Bind_OnEditableTextFocusReceivedEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(InputWidget.OnFocusReceived, self, self.OnInputFocusReceived)
  end
  if InputWidget.OnFocusLost and nil == self.Bind_OnEditableTextFocusLostEvent then
    self.Bind_OnEditableTextFocusLostEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(InputWidget.OnFocusLost, self, self.OnInputFocusLost)
  end
end

function c_UMG_Profile_ChangeName:UnRegisterInferredBindings()
  if self.Bind_OnEditableTextChangedEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Bind_OnEditableTextChangedEvent)
    self.Bind_OnEditableTextChangedEvent = nil
  end
  if self.Bind_OnEditableTextFocusReceivedEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Bind_OnEditableTextFocusReceivedEvent)
    self.Bind_OnEditableTextFocusReceivedEvent = nil
  end
  if self.Bind_OnEditableTextFocusLostEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Bind_OnEditableTextFocusLostEvent)
    self.Bind_OnEditableTextFocusLostEvent = nil
  end
end

function c_UMG_Profile_ChangeName:RefreshAllState()
  self:UpdateInputNum()
  self:RefreshSensitiveState()
end

function c_UMG_Profile_ChangeName:RefreshSensitiveState()
  local NameStr = self.WidgetBP.EditableText.EditableText_Name:GetText()
  local bCanClick, tips = self.RenameSys:CheckSensitiveBlock(NameStr)
  self:UpdateSensitiveTips(tips)
  self:SetButtonState(bCanClick)
end

function c_UMG_Profile_ChangeName:UpdateInputNum()
  local NameStr = self.WidgetBP.EditableText.EditableText_Name:GetText() or ""
  local TextNum = self.RenameSys:GetNameLength(NameStr)
  local NameLengthLimit = self.RenameSys:GetNameLengthLimit()
  local NumStr = tostring(TextNum)
  if TextNum > NameLengthLimit then
    NumStr = "<H_Red36_B>" .. NumStr .. "</>"
  end
  self:SetWidgetLuaBindingValue("EditableText_Text_Number_Text", NumStr .. "/" .. NameLengthLimit)
end

function c_UMG_Profile_ChangeName:UpdateSensitiveTips(Text)
  if nil == Text or "" == Text then
    self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Text_Tips_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Text_Tips_Text", Text)
end

function c_UMG_Profile_ChangeName:UpdateTime()
  local tipsText, timeText = self.RenameSys:GetRenameTimeDisplayInfo()
  self:SetTimeDisplay(tipsText, timeText)
end

function c_UMG_Profile_ChangeName:SetTimeDisplay(tipsText, timeText)
  if nil == timeText then
    self:SetWidgetLuaBindingValue("HorizontalBox_Time_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_Time_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:SetWidgetLuaBindingValue("Text_TipsTime_Text", tipsText)
  self:SetWidgetLuaBindingValue("Text_Time_Text", timeText or "")
end

function c_UMG_Profile_ChangeName:OnRenameTimeChanged(tipsText, timeText)
  self:SetTimeDisplay(tipsText, timeText)
end

function c_UMG_Profile_ChangeName:SetButtonState(unlock)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisable(not unlock)
  if unlock then
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Btn_ClickArea_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Hover_Visibility", UE.ESlateVisibility.HitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Btn_ClickArea_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Profile_ChangeName:SetCancelButtonState(unlock)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2:WBPSetDisable(not unlock)
  if unlock then
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Btn_ClickArea_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Hover_Visibility", UE.ESlateVisibility.HitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Btn_ClickArea_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Hover_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Profile_ChangeName:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if self.WidgetBinding.UMG_Popup_Bottom_Button_Btn_1_bDisable then
    return
  end
  local NameStr = self.WidgetBP.EditableText.EditableText_Name:GetText()
  if self.RenameSys:IsSameAsCurrentName(NameStr) then
    self.RenameSys:ShowSameNameToastAndExit()
    return
  end
  local bValid, tips = self.RenameSys:LocalCheckName(NameStr)
  if not bValid then
    self.RenameSys:ShowToastByID(tips)
    return
  end
  if self.RenameSys:IsInRenameCooldown() then
    self.RenameSys:ShowToastByID(self.RenameSys:localizationTextIDByKey("RenameCooldown"))
    return
  end
  local PopupSystem = self:GetPopupSystem()
  if not PopupSystem then
    return
  end
  local args = {}
  args.title = self.RenameSys:GetTitleText()
  local dialog_content = self.RenameSys:GetTwiceConfirmPopupContent() or ""
  args.content = _SP.LocalizeUtil.FormatText(dialog_content, NameStr)
  args.confirmCallBack = self.OnConfirmRename
  args.cancelCallBack = self.PopUpTipsClose
  args.luaObject = self
  args.dates = self.RenameSys:localizationTextByKey("DialogConfirmLabel")
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_Profile_ChangeName:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  if self.WidgetBinding.UMG_Popup_Bottom_Button_Btn_2_bDisable then
    return
  end
  self.RenameSys:TryExitSystem()
end

function c_UMG_Profile_ChangeName:GetPopupSystem()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Profile_ChangeName: \232\142\183\229\143\150 Popup \229\173\144\230\168\161\229\157\151\229\164\177\232\180\165")
    return nil
  end
  return Popup:GetSubModuleSystem("PopupSystem")
end

function c_UMG_Profile_ChangeName:PopUpTipsClose()
end

function c_UMG_Profile_ChangeName:OnConfirmRename()
  self:_SetWaitingServerState(true)
  local NameStr = self.WidgetBP.EditableText.EditableText_Name:GetText()
  local bSent = self.RenameSys:OnConfirmName(NameStr)
  if not bSent then
    self:_SetWaitingServerState(false)
  end
end

function c_UMG_Profile_ChangeName:_SetWaitingServerState(lock)
  self._bWaitingServer = lock
  self.WidgetBP.EditableText.EditableText_Name:SetIsEnabled(not lock)
  self:SetCancelButtonState(not lock)
  self:SetButtonState(not lock)
end

function c_UMG_Profile_ChangeName:UnlockAfterRenameFailed(luaobject)
  self:_SetWaitingServerState(false)
  self:RefreshAllState()
  self:UpdateTime()
end

function c_UMG_Profile_ChangeName:EditableText_Text_OnTextChanged(delegateID)
  self:RefreshAllState()
end

function c_UMG_Profile_ChangeName:OnInputFocusReceived()
  local InputWidget = self.WidgetBP.EditableText.EditableText_Name
  if nil ~= InputWidget then
    InputWidget:SetHintText("")
  end
end

function c_UMG_Profile_ChangeName:OnInputFocusLost()
  local InputWidget = self.WidgetBP.EditableText.EditableText_Name
  if nil ~= InputWidget then
    InputWidget:SetHintText(self.RenameSys:localizationTextByKey("NameEmpty") or "")
  end
end

function c_UMG_Profile_ChangeName:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if self._bWaitingServer then
      return true
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self.RenameSys:TryExitSystem()
      return true
    end
  end
  return false
end

return c_UMG_Profile_ChangeName
