local c_UMG_Scenario_Skip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_Skip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_AutoPlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.SkipSystem = self:GetSubModuleSystem("SkipUI")
  self.SkipLogicKey = {
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS] = true,
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape] = true
  }
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Scenario_Skip:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
end

function c_UMG_Scenario_Skip:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Btn_Skip_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  if _SP.SystemFunctionController:IsGroupActive("ShopBuySequence") then
    self:SetWidgetLuaBindingValue("Btn_AutoPlay_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Skip:OnHidden()
end

function c_UMG_Scenario_Skip:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Skip:BindEvent_Btn_Skip_Btn_Skip_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_Skip:BindEvent_Btn_Skip_Btn_Skip_OnClicked")
  self.SkipSystem:UserSkip()
end

function c_UMG_Scenario_Skip:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if self.SkipLogicKey[UIInputEvent.InputLogicKey] then
    self:BindEvent_Btn_Skip_Btn_Skip_OnClicked()
    return true
  end
  return false
end

return c_UMG_Scenario_Skip
