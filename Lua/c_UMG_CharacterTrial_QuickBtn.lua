local c_UMG_CharacterTrial_QuickBtn = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTrial_QuickBtn:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Handle_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Handle_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterTrial_QuickBtn:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
end

function c_UMG_CharacterTrial_QuickBtn:OnShow()
end

function c_UMG_CharacterTrial_QuickBtn:OnHidden()
end

function c_UMG_CharacterTrial_QuickBtn:BindEvent_Button_Quit_OnClicked()
  _SP.Logger.Log("c_UMG_CharacterTrial_QuickBtn:BindEvent_Button_Quit_OnClicked")
  local CharacterTrialSystem = self:GetOtherSubModule("CharacterTrailSystem")
  if CharacterTrialSystem and CharacterTrialSystem:GetCurrentDungeonTrailInfo() then
    CharacterTrialSystem:OpenCharacterTrailUI()
  end
end

function c_UMG_CharacterTrial_QuickBtn:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse then
    self:SetWidgetLuaBindingValue("Handle_Key_Text", "<img id=\"H\"/>")
    self:SetWidgetLuaBindingValue("Handle_Key_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("Handle_Key_Text", "<img id=\"Gamepad_Special_Left\"/>")
    self:SetWidgetLuaBindingValue("Handle_Key_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Handle_Key_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_CharacterTrial_QuickBtn
