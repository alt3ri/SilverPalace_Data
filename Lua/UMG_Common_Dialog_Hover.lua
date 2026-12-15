local UMG_Common_Dialog_Hover = UnLua.Class()

local function SetIsVisible(Widget, bShow)
  if not Widget then
    return
  end
  if bShow then
    if Widget.__name == "UButton" then
      Widget:SetVisibility(UE.ESlateVisibility.Visible)
    else
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

local function ExecuteDialogCallback(self, callback, audioId)
  if self._isHandlingClick then
    return
  end
  self._isHandlingClick = true
  local callbackHere = callback
  local luaObjectHere = self.luaObject
  _SP.UIManager:HideCommonDialogWidget_Hover()
  _SP.AudioUtil.PlayAudioAt2DSync(audioId)
  if callbackHere then
    if luaObjectHere then
      callbackHere(luaObjectHere)
    else
      callbackHere()
    end
  end
end

function UMG_Common_Dialog_Hover:Construct()
  self.UMG_Btn.Btn_1.Btn_ClickArea.OnClicked:Add(self, self.OnClickedButtonConfirm)
  self.UMG_Btn.Btn_2.Btn_ClickArea.OnClicked:Add(self, self.OnClickedButtonCancel)
  self.UMG_Popup_Top.UMG_Common_Btn_CloseGroup.Btn_ClickArea.OnClicked:Add(self, self.OnClickedButtonClose)
  self.UMG_Btn.Btn_1.Key_Console.Txt_Key:SetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
  self.UMG_Btn.Btn_2.Key_Console.Txt_Key:SetText("<img id=\"Gamepad_FaceButton_Right\"/>")
end

function UMG_Common_Dialog_Hover:Init(args)
  self.isNotShowClose = args.isNotShowClose or false
  self.UMG_Popup_Top.TextBlock_Title:SetText(args.title or "")
  self.TextBlock_Content:SetText(args.content or "")
  self.confirmCallBack = args.confirmCallBack
  self.cancelCallBack = args.cancelCallBack
  self.closeCallBack = args.closeCallBack
  self.luaObject = args.luaObject
  self._isHandlingClick = false
  SetIsVisible(self.UMG_Btn.Btn_1, self.confirmCallBack ~= nil or self.cancelCallBack == nil)
  SetIsVisible(self.UMG_Btn.Btn_2, self.cancelCallBack ~= nil)
  SetIsVisible(self.UMG_Popup_Top.UMG_Common_Btn_CloseGroup, not self.isNotShowClose)
  self.UMG_Btn.Btn_1.Text_Info:SetText(self:GetTextUseID(args.ConfirmDescId or 1010300233))
  self.UMG_Btn.Btn_2.Text_Info:SetText(self:GetTextUseID(args.CancelDescId or 1010300232))
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:BindInputEvent()
  self:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.AudioUtil.PlayAudioAt2DSync(14029)
end

function UMG_Common_Dialog_Hover:UnInit()
  self:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:UnBindInputEvent()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  self._isHandlingClick = false
  self.confirmCallBack = nil
  self.cancelCallBack = nil
  self.closeCallBack = nil
  self.luaObject = nil
  self:SetTickGamepadFocus(false)
end

function UMG_Common_Dialog_Hover:OnShow()
end

function UMG_Common_Dialog_Hover:OnHide()
  self:UnInit()
end

function UMG_Common_Dialog_Hover:OnClickedButtonConfirm()
  ExecuteDialogCallback(self, self.confirmCallBack, 14007)
end

function UMG_Common_Dialog_Hover:OnClickedButtonCancel()
  ExecuteDialogCallback(self, self.cancelCallBack, 14012)
end

function UMG_Common_Dialog_Hover:OnClickedButtonClose()
  ExecuteDialogCallback(self, self.closeCallBack, 14012)
end

function UMG_Common_Dialog_Hover:OnInputDeviceChanged(InputDevice)
  if 2 == InputDevice then
    self:SetTickGamepadFocus(true)
    self.UMG_Btn.Btn_1.Key_Console:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.UMG_Btn.Btn_2.Key_Console:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetTickGamepadFocus(false)
    self.UMG_Btn.Btn_1.Key_Console:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.UMG_Btn.Btn_2.Key_Console:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function UMG_Common_Dialog_Hover:BindInputEvent(InputDevice)
  if not self.LK_Gamepad_A_Handle then
    self.LK_Gamepad_A_Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Gamepad_A_Event, self, self.OnClickedButtonConfirm)
  end
  if not self.LK_Gamepad_B_Handle then
    self.LK_Gamepad_B_Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Gamepad_B_Event, self, self.OnClickedButtonCancel)
  end
end

function UMG_Common_Dialog_Hover:UnBindInputEvent()
  if self.LK_Gamepad_A_Handle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LK_Gamepad_A_Handle)
    self.LK_Gamepad_A_Handle = nil
  end
  if self.LK_Gamepad_B_Handle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LK_Gamepad_B_Handle)
    self.LK_Gamepad_B_Handle = nil
  end
end

function UMG_Common_Dialog_Hover:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

return UMG_Common_Dialog_Hover
