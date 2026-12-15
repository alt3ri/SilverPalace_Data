local c_UMG_Popup_Dialog = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_Dialog:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DiaTipsContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.isNotShowClose = false
end

function c_UMG_Popup_Dialog:OnUnInitialize()
end

function c_UMG_Popup_Dialog:Init(args, bUpdate)
  self.SwitcherHandle = args.SwitcherHandle
  local params = {}
  if self.SwitcherHandle then
    params = args.ActiveParams.CommonDialog
  else
    params = args
  end
  self.confirmCallBack = params.confirmCallBack
  self.cancelCallBack = params.cancelCallBack
  self.closeCallBack = params.closeCallBack
  self.luaObject = params.luaObject
  self.isNotShowClose = params.isNotShowClose or false
  self.isDisableQuickKeyClose = params.isDisableQuickKeyClose or false
  self.dates = params.dates or {}
  self.WidgetBP.CommonPopup.TextBlock_Title:SetText(params.title or "")
  self.WidgetBP.TextBlock_Content:SetText(_SP.RichTextUtil.TryRichTextConversation(params.content or ""))
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Confirm, self.confirmCallBack ~= nil or self.cancelCallBack == nil)
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Cancel, self.cancelCallBack ~= nil)
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Close, not self.isNotShowClose)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.WidgetBP.CommonPopup.Button_Confirm.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
  self.WidgetBP.CommonPopup.Button_Cancel.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_FaceButton_Right\"/>")
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CommonPopup.Button_Confirm, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CommonPopup.Button_Cancel, 2, false)
  self.ConfirmDescId = params.ConfirmDescId or 1000002001
  self.CancelDescId = params.CancelDescId or 1010300232
  if params.downloadTips then
    self.WidgetBP.RichTxt_GB:SetText(params.downloadTips)
    self:SetIsVisible(self.WidgetBP.Overlay_DownloadTips, true)
  else
    self.WidgetBP.RichTxt_GB:SetText("")
    self:SetIsVisible(self.WidgetBP.Overlay_DownloadTips, false)
  end
  self:UpdateButtonText()
  self.bCloseType = ""
  if bUpdate then
  end
end

function c_UMG_Popup_Dialog:SetIsVisible(Widget, bShow)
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

function c_UMG_Popup_Dialog:Button_Cancel_OnButtonClicked()
  self.bCloseType = "cancel"
  self:CallFunction()
  self:ClosePopup()
end

function c_UMG_Popup_Dialog:Button_Confirm_OnButtonClicked()
  self.bCloseType = "confirm"
  self:CallFunction()
  self:ClosePopup()
end

function c_UMG_Popup_Dialog:Button_Close_OnButtonClicked()
  self.bCloseType = "close"
  self:CallFunction()
  self:ClosePopup()
end

function c_UMG_Popup_Dialog:OnExitKeyExecute()
  if self.isDisableQuickKeyClose then
    _SP.Logger.LogFormat("c_UMG_Popup_Dialog:OnExitKeyExecute is disable quick key close, reject quick key exit")
    return true
  end
  self:Button_Close_OnButtonClicked()
  return c_UMG_Popup_Dialog.Super.OnExitKeyExecute(self)
end

function c_UMG_Popup_Dialog:ClosePopup()
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem and PopupSystem.bHasNextDialog then
    PopupSystem.bHasNextDialog = false
    _SP.Logger.LogFormat("c_UMG_Popup_Dialog:ClosePopup has next dialog")
    return
  end
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Popup_Dialog:OnShow()
  self.bClose = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
end

function c_UMG_Popup_Dialog:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  self.SwitcherHandle = nil
end

function c_UMG_Popup_Dialog:CallFunction()
  if self.bCloseType == "confirm" then
    if self.confirmCallBack then
      self.confirmCallBack(self.luaObject, self.dates)
    end
  elseif self.bCloseType == "cancel" then
    if self.cancelCallBack then
      self.cancelCallBack(self.luaObject)
    end
  elseif self.bCloseType == "close" and self.closeCallBack then
    self.closeCallBack(self.luaObject)
  end
end

function c_UMG_Popup_Dialog:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if true == IsPressed then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      self:Button_Confirm_OnButtonClicked()
      return true
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B and self.cancelCallBack ~= nil then
      self:Button_Cancel_OnButtonClicked()
      return true
    end
  end
  return false
end

function c_UMG_Popup_Dialog:UpdateButtonText()
  self:SetWidgetLuaBindingLocalizedText("ButtonConfirm", self.ConfirmDescId)
  self:SetWidgetLuaBindingLocalizedText("ButtonCancel", self.CancelDescId)
end

function c_UMG_Popup_Dialog:OnInputDeviceChanged(InputDevice)
  if 2 == InputDevice then
    self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Close, false)
  elseif not self.isNotShowClose then
    self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Close, not self.isNotShowClose)
  end
end

return c_UMG_Popup_Dialog
