local s_BW_Foc_InputListenerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_Foc_InputListenerSystem:OnConstruct(ParentSubModule, WaitingList)
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  self.DevicesChangedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPInputDevicesChanged, self, self.OnSPInputDevicesChangedCallbackFunc)
end

function s_BW_Foc_InputListenerSystem:OnInitialize(WaitingList)
  self.LKGamepadEventID = {}
  self.CaptureAimInfo = {AccumulateA = 0, AccumulateB = 0}
  self.InputSystem = _SP.ModuleManager:GetSubModule("InputSystem")
end

function s_BW_Foc_InputListenerSystem:RegisterFocusInputActions()
  if not self.InputSystem then
    _SP.Logger.LogError("s_BW_Foc_InputListenerSystem:RegisterFocusInputActions InputSystem is nil!")
    return
  end
  local InputSystem = self.InputSystem
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterFocus, true, self, self.OnFocusKeyPress)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterFocus, false, self, self.OnFocusKeyRelease)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitFocus, true, self, self.OnFocusKeyPress)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitFocus, false, self, self.OnFocusKeyRelease)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self, self.OnActionInFocusPress)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self, self.OnActionInFocusRelease)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, true, self, self.OnAbsorbKeyPress)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, false, self, self.OnAbsorbKeyRelease)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitAbsorb, true, self, self.OnAbsorbKeyPress)
  InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitAbsorb, false, self, self.OnAbsorbKeyRelease)
  self.LKGamepadEventID.LK_Gamepad_D_Up_Press = InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Focus, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up, UE.ESPInputTriggerType.Pressed, self, self.OnCaptureAimUpKeyPress)
  self.LKGamepadEventID.LK_Gamepad_D_Up_Pressed = InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Focus, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up, UE.ESPInputTriggerType.Released, self, self.OnCaptureAimUpKeyRelease)
  self.LKGamepadEventID.LK_Gamepad_D_Down_Press = InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Focus, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down, UE.ESPInputTriggerType.Pressed, self, self.OnCaptureAimDownKeyPress)
  self.LKGamepadEventID.LK_Gamepad_D_Down_Pressed = InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Focus, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down, UE.ESPInputTriggerType.Released, self, self.OnCaptureAimDownKeyRelease)
  self:InitFocusInputActions()
end

function s_BW_Foc_InputListenerSystem:InitFocusInputActions()
  self:OnSPInputDevicesChangedCallbackFunc()
end

function s_BW_Foc_InputListenerSystem:UnRegisterFocusInputActions()
  if not self.InputSystem then
    _SP.Logger.LogError("s_BW_Foc_InputListenerSystem:UnRegisterFocusInputActions InputSystem is nil!")
    return
  end
  local InputSystem = self.InputSystem
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterFocus, true, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterFocus, false, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitFocus, true, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitFocus, false, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, true, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, false, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitAbsorb, false, self)
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ExitAbsorb, true, self)
  InputSystem:UnBindLogicKeyEvent(self.LKGamepadEventID.LK_Gamepad_D_Up_Press)
  InputSystem:UnBindLogicKeyEvent(self.LKGamepadEventID.LK_Gamepad_D_Up_Pressed)
  InputSystem:UnBindLogicKeyEvent(self.LKGamepadEventID.LK_Gamepad_D_Down_Press)
  InputSystem:UnBindLogicKeyEvent(self.LKGamepadEventID.LK_Gamepad_D_Down_Pressed)
  self.LKGamepadEventID = {}
  self:ClearFocusInputActions()
end

function s_BW_Foc_InputListenerSystem:ClearFocusInputActions()
  self.DeviceType = 0
  self.CaptureAimInfo = {AccumulateA = 0, AccumulateB = 0}
end

function s_BW_Foc_InputListenerSystem:OnCoreTick(DeltaTime)
end

function s_BW_Foc_InputListenerSystem:OnActive(WaitingList)
end

function s_BW_Foc_InputListenerSystem:OnClear(WaitingList)
  _SP.CppEventCenter:UnRegisterCppEvent(self.DevicesChangedEventID)
  self.CPPInputHubSystem = nil
end

function s_BW_Foc_InputListenerSystem:OnUnInitialize()
  self.InputSystem = nil
end

function s_BW_Foc_InputListenerSystem:OnAbsorbKeyPress()
  self:GetSubModuleOtherSystem("FocusStateManager"):OnLKeyPressed("OnAbsorbKeyPress")
end

function s_BW_Foc_InputListenerSystem:OnAbsorbKeyRelease()
  self:GetSubModuleOtherSystem("FocusStateManager"):OnLKeyReleased("OnAbsorbKeyRelease")
end

function s_BW_Foc_InputListenerSystem:OnActionInFocusPress()
  self:GetSubModuleOtherSystem("FocusStateManager"):OnLKeyPressed("OnActionInFocusPress")
end

function s_BW_Foc_InputListenerSystem:OnActionInFocusRelease()
  self:GetSubModuleOtherSystem("FocusStateManager"):OnLKeyReleased("OnActionInFocusRelease")
end

function s_BW_Foc_InputListenerSystem:OnFocusKeyPress()
  self:GetSubModuleOtherSystem("FocusStateManager"):OnRKeyPressed("OnFocusKeyPress")
end

function s_BW_Foc_InputListenerSystem:OnFocusKeyRelease()
  self:GetSubModuleOtherSystem("FocusStateManager"):OnRKeyReleased("OnFocusKeyRelease")
end

function s_BW_Foc_InputListenerSystem:OnSPInputDevicesChangedCallbackFunc()
  if self.CPPInputHubSystem then
    self.DeviceType = self.CPPInputHubSystem.CurrentDevicePrimaryType
  else
    self.DeviceType = UE.EHardwareDevicePrimaryType.Unspecified
  end
end

function s_BW_Foc_InputListenerSystem:OnCaptureAimUpKeyPress()
  self.CaptureAimInfo.AccumulateA = 1
end

function s_BW_Foc_InputListenerSystem:OnCaptureAimUpKeyRelease()
  if self.DeviceType == UE.EHardwareDevicePrimaryType.Gamepad or self.DeviceType == UE.EHardwareDevicePrimaryType.Touch then
    self.CaptureAimInfo.AccumulateA = 0
  end
end

function s_BW_Foc_InputListenerSystem:OnCaptureAimDownKeyPress()
  self.CaptureAimInfo.AccumulateB = -1
end

function s_BW_Foc_InputListenerSystem:OnCaptureAimDownKeyRelease()
  if self.DeviceType == UE.EHardwareDevicePrimaryType.Gamepad or self.DeviceType == UE.EHardwareDevicePrimaryType.Touch then
    self.CaptureAimInfo.AccumulateB = 0
  end
end

function s_BW_Foc_InputListenerSystem:GetCaptureAimInfo()
  local AccDelta = 0
  if self.DeviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse then
    if self.InputSystem then
      AccDelta = self.InputSystem:GetMouseWheelDelta()
    end
  elseif self.DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    AccDelta = self.CaptureAimInfo.AccumulateA + self.CaptureAimInfo.AccumulateB
  elseif self.DeviceType == UE.EHardwareDevicePrimaryType.Touch then
    AccDelta = self.CaptureAimInfo.AccumulateA + self.CaptureAimInfo.AccumulateB
  end
  return self.DeviceType, AccDelta
end

return s_BW_Foc_InputListenerSystem
