local c_UMG_SpecialTop_SkipUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SpecialTop_SkipUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SkipSystem = self:GetSubModuleSystem("SpecialTopSkipUI")
  self:SetWidgetLuaBindingValue("Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_SpecialTop_SkipUI:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
end

function c_UMG_SpecialTop_SkipUI:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Btn_Skip_UMG_InputPrompt_Txt_Key_Text", 1000001026)
end

function c_UMG_SpecialTop_SkipUI:OnHidden()
end

function c_UMG_SpecialTop_SkipUI:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Skip_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_SpecialTop_SkipUI:BindEvent_Btn_Skip_Btn_Skip_OnClicked()
  self.SkipSystem:OnSkipClicked()
end

function c_UMG_SpecialTop_SkipUI:ShowSkipBtn()
  self.WidgetBP.Btn_Skip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_SpecialTop_SkipUI:HideSkipBtn()
  self.WidgetBP.Btn_Skip:SetVisibility(UE.ESlateVisibility.Hidden)
end

return c_UMG_SpecialTop_SkipUI
