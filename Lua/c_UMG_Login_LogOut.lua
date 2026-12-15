local c_UMG_Login_LogOut = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Login_LogOut:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LoginLogOutQuitAndClearStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginLogOutQuitAndClearDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginLogOutQuitAndSaveStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginLogOutQuitAndSaveDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginOut_Log_Reserve = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LoginOut_Log_Clean = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LoginLogOutTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Cancel_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Quit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingValue("LoginOut_Log_Reserve", UE.ECheckBoxState.Checked)
  self:SetWidgetLuaBindingValue("LoginOut_Log_Clean", UE.ECheckBoxState.Unchecked)
  self.bIsReserve = true
  self.WidgetBP.Btn_Cancel.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Right"))
  self.WidgetBP.Btn_Quit.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Top"))
end

function c_UMG_Login_LogOut:OnUnInitialize()
end

function c_UMG_Login_LogOut:OnShow()
  self:SetWidgetLuaBindingLocalizedText("LoginLogOutTitle", 1010000056)
  self:SetWidgetLuaBindingLocalizedText("LoginLogOutQuitAndClearStr", 1010000057)
  self:SetWidgetLuaBindingLocalizedText("LoginLogOutQuitAndClearDesc", 1010000058)
  self:SetWidgetLuaBindingLocalizedText("LoginLogOutQuitAndSaveStr", 1010000059)
  self:SetWidgetLuaBindingLocalizedText("LoginLogOutQuitAndSaveDesc", 1010000060)
  self:SetWidgetLuaBindingLocalizedText("Btn_Quit_Text_Info_Text", 1010000082)
  self:SetWidgetLuaBindingLocalizedText("Btn_Cancel_Text_Info_Text", 1010700006)
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function c_UMG_Login_LogOut:OnHidden()
end

function c_UMG_Login_LogOut:BindEvent_Btn_Cancel_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Login_LogOut:BindEvent_Btn_Quit_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  if self.bIsReserve then
    _SP.VersionUpdateManager.Authentic:HeLogout(false)
  else
    _SP.VersionUpdateManager.Authentic:HeLogout(true)
  end
  _SP.VersionUpdateManager.Authentic:HeLogin()
end

function c_UMG_Login_LogOut:BindEvent_Button_Clean_OnClicked()
  if self.bIsReserve then
    self.bIsReserve = false
    self:SetWidgetLuaBindingValue("LoginOut_Log_Reserve", UE.ECheckBoxState.Unchecked)
    self:SetWidgetLuaBindingValue("LoginOut_Log_Clean", UE.ECheckBoxState.Checked)
    self.WidgetBP:RequestPaintInvalidation_All()
  end
end

function c_UMG_Login_LogOut:BindEvent_Button_Reserve_OnClicked()
  if not self.bIsReserve then
    self.bIsReserve = true
    self:SetWidgetLuaBindingValue("LoginOut_Log_Reserve", UE.ECheckBoxState.Checked)
    self:SetWidgetLuaBindingValue("LoginOut_Log_Clean", UE.ECheckBoxState.Unchecked)
    self.WidgetBP:RequestPaintInvalidation_All()
  end
end

function c_UMG_Login_LogOut:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:Btn_Quit_OnButtonClicked()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:Btn_Cancel_OnButtonClicked()
    return true
  end
  return false
end

function c_UMG_Login_LogOut:ReplaceButtonIcon(ButtonName)
  return "<img id=\"" .. tostring(ButtonName) .. "\"/>"
end

return c_UMG_Login_LogOut
