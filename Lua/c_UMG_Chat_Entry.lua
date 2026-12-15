local c_UMG_Chat_Entry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_Entry:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.bEnterChatBound = false
end

function c_UMG_Chat_Entry:OnUnInitialize()
  self:UnBindEnterKeyInput()
  self:UnRegisterChatEntryRedDot()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.RedDotUIModule = nil
end

function c_UMG_Chat_Entry:OnShow()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:RegisterChatEntryRedDot()
  self:BindEnterKeyInput()
end

function c_UMG_Chat_Entry:OnHidden()
  self:UnBindEnterKeyInput()
  self:UnRegisterChatEntryRedDot()
end

function c_UMG_Chat_Entry:BindEnterKeyInput()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil == InputSys then
    return
  end
  if not self.bEnterChatBound then
    InputSys:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterChat, true, self, self.OnEnterKeyPressed)
    self.bEnterChatBound = true
  end
end

function c_UMG_Chat_Entry:UnBindEnterKeyInput()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil == InputSys then
    return
  end
  if self.bEnterChatBound then
    InputSys:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterChat, true, self)
    self.bEnterChatBound = false
  end
end

function c_UMG_Chat_Entry:OnEnterKeyPressed()
  self:BindEvent_Btn_Chat_OnClicked()
end

function c_UMG_Chat_Entry:OnInputDeviceChanged(DeviceType)
  local bShow = DeviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Chat_Entry:GetRedDotUIModule()
  if self.RedDotUIModule ~= nil then
    return self.RedDotUIModule
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  return self.RedDotUIModule
end

function c_UMG_Chat_Entry:RegisterChatEntryRedDot()
  self:UnRegisterChatEntryRedDot()
  local RedDotUIModule = self:GetRedDotUIModule()
  local RedDotWidget = self.WidgetBP and self.WidgetBP.UMG_Common_RedDot
  if nil == RedDotUIModule or nil == RedDotWidget then
    _SP.Logger.LogWarn("[c_UMG_Chat_Entry:RegisterChatEntryRedDot] RedDotUI/UMG_Common_RedDot missing")
    return
  end
  self.RedDotRegisterID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Chat_Entry, RedDotWidget)
end

function c_UMG_Chat_Entry:UnRegisterChatEntryRedDot()
  if self.RedDotRegisterID == nil then
    return
  end
  local RedDotUIModule = self:GetRedDotUIModule()
  if nil ~= RedDotUIModule then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRegisterID)
  end
  self.RedDotRegisterID = nil
end

function c_UMG_Chat_Entry:BindEvent_Btn_Chat_OnClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("ChatUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ChatUI", {}, false)
end

return c_UMG_Chat_Entry
