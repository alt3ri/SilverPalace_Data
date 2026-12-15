local SM_Common_InputSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_InputSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InputSystem/SMC_Common_InputSystem"):New()
SM_Common_InputSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InputSystem/SL_Common_InputSystem"):New()

function SM_Common_InputSystem:OnInitialize(MainModuleConfig)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function SM_Common_InputSystem:OnInputDeviceChanged(DeviceType)
  _SP.Logger.Log("SM_Common_InputSystem:OnInputDeviceChanged " .. tostring(DeviceType))
  self.SubSystems.InputSystem:RefreshControlSettings()
end

function SM_Common_InputSystem:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
end

function SM_Common_InputSystem:NeedAutoTickSystem()
  return true
end

function SM_Common_InputSystem:GetMouseInputStateInfo()
  return self.SubSystems.InputSystem:GetMouseInputStateInfo()
end

function SM_Common_InputSystem:GetActivePointInScreenSpace()
  return self.SubSystems.InputSystem:GetActivePointInScreenSpace()
end

function SM_Common_InputSystem:BindInputStateAndInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject, Callback)
  self.SubSystems.InputSystem:BindInputStateAndInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject, Callback)
end

function SM_Common_InputSystem:UnBindInputStateAndInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject)
  self.SubSystems.InputSystem:UnBindInputStateAndInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject)
end

function SM_Common_InputSystem:BindLogicKeyClickEvent(IN_InputState, IN_LogicKey, IN_TriggerType, IN_luaObject, IN_Callback)
  return self.SubSystems.InputSystem:BindLogicKeyClickEvent(IN_InputState, IN_LogicKey, IN_TriggerType, IN_luaObject, IN_Callback)
end

function SM_Common_InputSystem:BindLogicKeyAxisValueEvent(IN_InputState, IN_LogicKey, IN_luaObject, IN_Callback)
  return self.SubSystems.InputSystem:BindLogicKeyAxisValueEvent(IN_InputState, IN_LogicKey, IN_luaObject, IN_Callback)
end

function SM_Common_InputSystem:UnBindLogicKeyEvent(Handle)
  self.SubSystems.InputSystem:UnBindLogicKeyEvent(Handle)
end

function SM_Common_InputSystem:SetLogicKeyBindingEnableAtState(bEnable, InputState, LogicKey)
  return self.SubSystems.InputSystem:SetLogicKeyBindingEnableAtState(bEnable, InputState, LogicKey)
end

function SM_Common_InputSystem:SetLogicKeyBindingWhitelistAtState(bEnable, InputState, LogicKey)
  return self.SubSystems.InputSystem:SetLogicKeyBindingWhitelistAtState(bEnable, InputState, LogicKey)
end

function SM_Common_InputSystem:SetInputActionBindingEnableAtState(bEnable, InputState, InputAction)
  return self.SubSystems.InputSystem:SetInputActionBindingEnableAtState(bEnable, InputState, InputAction)
end

function SM_Common_InputSystem:SetAllInputBindingEnableAtState(bEnable, InputState)
  return self.SubSystems.InputSystem:SetAllInputBindingEnableAtState(bEnable, InputState)
end

function SM_Common_InputSystem:SetPlayControlKeyEnableAtStateToCPP(bEnable, InputStateForPlayControlEnum, LogicKeyEnum)
  self.SubSystems.InputSystem:SetPlayControlKeyEnableAtStateToCPP(bEnable, InputStateForPlayControlEnum, LogicKeyEnum)
end

function SM_Common_InputSystem:FreezePlayControlState(InputStateForPlayControlEnum)
  self.SubSystems.InputSystem:FreezePlayControlState(InputStateForPlayControlEnum)
end

function SM_Common_InputSystem:ResetPlayControlKeyConfig()
  self.SubSystems.InputSystem:ResetPlayControlKeyConfig()
end

function SM_Common_InputSystem:ResetPlayControlKeyConfigWithInputState(InputStateForPlayControlEnum)
  self.SubSystems.InputSystem:ResetPlayControlKeyConfigWithInputState(InputStateForPlayControlEnum)
end

function SM_Common_InputSystem:UpdateCurrentInputState()
  self.SubSystems.InputSystem:UpdateCurrentInputState()
end

function SM_Common_InputSystem:ShowMouseCursor(bShow, Instigator)
  self.SubSystems.InputSystem:ShowMouseCursor(bShow, Instigator)
end

function SM_Common_InputSystem:ResetMousePositionToCenter()
  self.SubSystems.InputSystem:ResetMousePositionToCenter()
end

function SM_Common_InputSystem:SimulateMoveInput(X, Y, bIsOverride)
  self.SubSystems.InputSystem:SimulateMoveInput(X, Y, bIsOverride)
end

function SM_Common_InputSystem:SimulateLookInput(PitchInput, YawInput, bIsOverride)
  self.SubSystems.InputSystem:SimulateLookInput(PitchInput, YawInput, bIsOverride)
end

function SM_Common_InputSystem:SimulateLogicKeyInput(LogicKey, X, Y, bIsOverride, TriggerType)
  self.SubSystems.InputSystem:SimulateLogicKeyInput(LogicKey, X, Y, bIsOverride, TriggerType)
end

function SM_Common_InputSystem:SetRadialMenuState(bEnable)
  self.SubSystems.InputSystem:SetRadialMenuState(bEnable)
end

function SM_Common_InputSystem:SetHorseRaceState(bEnable)
  self.SubSystems.InputSystem:SetHorseRaceState(bEnable)
end

function SM_Common_InputSystem:SetNewPlayerGuideState(bEnable)
  self.SubSystems.InputSystem:SetNewPlayerGuideState(bEnable)
end

function SM_Common_InputSystem:SetFightGuideState(bEnable)
  self.SubSystems.InputSystem:SetFightGuideState(bEnable)
end

function SM_Common_InputSystem:SetForbidPlayerLookInput(bIsForbid)
  self.SubSystems.InputSystem:SetForbidPlayerLookInput(bIsForbid)
end

function SM_Common_InputSystem:SetInputAssistEnable(bEnable)
  return self.SubSystems.InputSystem:SetInputAssistEnable(bEnable)
end

function SM_Common_InputSystem:GetInputAssistEnable()
  return self.SubSystems.InputSystem:GetInputAssistEnable()
end

function SM_Common_InputSystem:GetControlSettingID(BaseSettingID)
  return self.SubSystems.InputSystem:GetControlSettingID(BaseSettingID)
end

function SM_Common_InputSystem:GetControlSettingValue(BaseSettingID)
  return self.SubSystems.InputSystem:GetControlSettingValue(BaseSettingID)
end

function SM_Common_InputSystem:SetGameplaySensitivity(GameplayName, AxisScale, bRightStick)
  return self.SubSystems.InputSystem:SetGameplaySensitivity(GameplayName, AxisScale, bRightStick)
end

function SM_Common_InputSystem:SetGameplaySensitivityUniform(GameplayName, Scalar, bRightStick)
  return self.SubSystems.InputSystem:SetGameplaySensitivityUniform(GameplayName, Scalar, bRightStick)
end

function SM_Common_InputSystem:ResetGameplaySensitivity(GameplayName, bRightStick)
  return self.SubSystems.InputSystem:ResetGameplaySensitivity(GameplayName, bRightStick)
end

function SM_Common_InputSystem:SetViewportCaptureMouseMode(bCaptureMouse)
  self.SubSystems.InputSystem:SetViewportCaptureMouseMode(bCaptureMouse)
end

function SM_Common_InputSystem:SwitchGamepadInputConfig(Index)
  self.SubSystems.InputSystem:SwitchGamepadInputConfig(Index)
end

function SM_Common_InputSystem:GetMouseSmoothData()
  return self.SubSystems.InputSystem:GetMouseSmoothData()
end

function SM_Common_InputSystem:GetNoSmoothMouseInputDelta()
  return self.SubSystems.InputSystem:GetNoSmoothMouseInputDelta()
end

function SM_Common_InputSystem:GetMouseWheelDelta()
  return self.SubSystems.InputSystem:GetMouseWheelDelta()
end

function SM_Common_InputSystem:GetActionNameToLogicKeyMap()
  return self.SubSystems.InputSystem.ActionNameToLogicKeyMap
end

function SM_Common_InputSystem:GetInputActionBindingRows(InputActionName)
  return self.SubSystems.InputSystem:GetInputActionBindingRows(InputActionName)
end

function SM_Common_InputSystem:GetGamepadMappingKeyFromConfig(PlayerMappingName, InputState)
  return self.SubSystems.InputSystem:GetGamepadMappingKeyFromConfig(PlayerMappingName, InputState)
end

function SM_Common_InputSystem:GetCurrentInputState()
  return self.SubSystems.InputSystem:GetCurrentInputState()
end

function SM_Common_InputSystem:RegisterOnInputStateChanged(luaobject, callback, ...)
  return self.SubSystems.InputSystem:RegisterOnInputStateChanged(luaobject, callback, ...)
end

function SM_Common_InputSystem:UnRegisterOnInputStateChanged(BindID)
  self.SubSystems.InputSystem:UnRegisterOnInputStateChanged(BindID)
end

return SM_Common_InputSystem
