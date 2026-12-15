local c_UMG_Dungeon_FightExit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_FightExit:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DiaTipsContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Setting = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DiaTipsTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GamepadVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingLocalizedText("Txt_Setting", 1000012141)
end

function c_UMG_Dungeon_FightExit:OnUnInitialize()
end

function c_UMG_Dungeon_FightExit:Init(args)
  self.SwitcherHandle = args.SwitcherHandle
  local params = {}
  if self.SwitcherHandle then
    params = args.ActiveParams.ExitDialog
  else
    params = args
  end
  self.confirmCallBack = params.ConfirmCallBack
  self.cancelCallBack = params.CancelCallBack
  self.closeCallBack = params.CloseCallBack
  self.luaObject = params.LuaObject
  self.isNotShowClose = params.isNotShowClose or false
  self.dates = params.dates or {}
  local TitleId = params.TitleID or 1000012139
  self:SetWidgetLuaBindingLocalizedText("DiaTipsTitle", TitleId)
  local ContentId = params.ContentID or 1010600003
  self:SetWidgetLuaBindingLocalizedText("DiaTipsContent", ContentId)
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Confirm, self.confirmCallBack ~= nil or self.cancelCallBack == nil)
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Cancel, true)
  self:SetIsVisible(self.WidgetBP.CommonPopup.Button_Close, not self.isNotShowClose)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.ConfirmDescId = args.BtnConfirmID or 1000012142
  self.CancelDescId = args.BtnExitID or 1000012140
  self:UpdateButtonText()
end

function c_UMG_Dungeon_FightExit:SetIsVisible(Widget, bShow)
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

function c_UMG_Dungeon_FightExit:Button_Cancel_OnButtonClicked()
  if self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
  self:ClosePopup()
end

function c_UMG_Dungeon_FightExit:Button_Confirm_OnButtonClicked()
  if self.confirmCallBack then
    self.confirmCallBack(self.luaObject, self.dates)
  end
  self:ClosePopup()
end

function c_UMG_Dungeon_FightExit:Button_Close_OnButtonClicked()
  if self.closeCallBack then
    self.closeCallBack(self.luaObject)
  end
  self:ClosePopup()
end

function c_UMG_Dungeon_FightExit:Button_Setting_OnButtonClicked()
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1000012148)
end

function c_UMG_Dungeon_FightExit:ClosePopup()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Dungeon_FightExit:OnShow()
  self.bClose = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Dungeon_FightExit:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_Dungeon_FightExit:UpdateButtonText()
  self:SetWidgetLuaBindingLocalizedText("ButtonConfirm", self.ConfirmDescId, nil)
  self:SetWidgetLuaBindingLocalizedText("ButtonCancel", self.CancelDescId, nil)
end

function c_UMG_Dungeon_FightExit:OnInputDeviceChanged(InputDevice)
  if 2 == InputDevice then
    self:SetWidgetLuaBindingValue("GamepadVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CommonPopup.Button_Close:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("GamepadVisi", UE.ESlateVisibility.Collapsed)
    if not self.isNotShowClose then
      self.WidgetBP.CommonPopup.Button_Close:SetVisibility(UE.ESlateVisibility.Visible)
    end
  end
end

function c_UMG_Dungeon_FightExit:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:Button_Cancel_OnButtonClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      self:Button_Confirm_OnButtonClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:Button_Setting_OnButtonClicked()
      return true
    end
  end
  return false
end

return c_UMG_Dungeon_FightExit
