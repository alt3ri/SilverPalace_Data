local gs_Trigger_PressKey = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_PressKey:Initialize(bIsForced, input_state, input_logic_key, need_release, input_lock_mgr)
  self._desired_key_handle_map = {}
  self._inputSystem = _SP.ModuleManager:GetSubModule("InputSystem")
  self.IsForced = bIsForced or false
  self._need_release = need_release or false
  self._desired_key_pressed = false
  self._input_lock_mgr = input_lock_mgr
  self._desired_key_trigger_types = {
    UE.ESPInputTriggerType.Pressed
  }
  self._input_logic_key = input_logic_key
  self._key_exempted = false
  self:_BindDesiredKey(input_state, input_logic_key)
end

function gs_Trigger_PressKey:OnMinDurationSatisfied()
  if not self.IsForced or self._key_exempted then
    return
  end
  local input_logic_key = self._input_logic_key
  if type(input_logic_key) ~= "number" then
    return
  end
  local InputSystem = self._inputSystem
  if nil == InputSystem then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_PressKey:OnMinDurationSatisfied: Module \"InputSystem\" not found !")
    return
  end
  local input_state_for_play_control = _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuide
  InputSystem:SetPlayControlKeyEnableAtStateToCPP(true, input_state_for_play_control, input_logic_key)
  if nil ~= self._input_lock_mgr then
    self._input_lock_mgr:UnlockGuideRunningKey(input_logic_key, "PressKey")
  end
  if input_logic_key == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_V then
    local Enum_RidingSystem = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Ride
    local Str_Disable_Source = "Guiding"
    if _SP.SystemFunctionController:IsSystemFunctionDisableByReason(Enum_RidingSystem, Str_Disable_Source) then
      _SP.SystemFunctionController:StopSystemFunctionDisable(Enum_RidingSystem, Str_Disable_Source)
    end
  end
  self._key_exempted = true
end

function gs_Trigger_PressKey:UnInitialize()
  self:_UnBindDesiredKey()
  self._need_release = nil
  self._desired_key_trigger_types = nil
end

function gs_Trigger_PressKey:_BindDesiredKey(input_state, input_logic_key)
  if type(input_state) ~= "number" or type(input_logic_key) ~= "number" then
    return
  end
  _SP.Logger.LogFormat("[Guide] gs_Trigger_PressKey:_BindDesiredKey: input_state = %q, input_logic_key = %q, need_release = %s", input_state, input_logic_key, tostring(self._need_release))
  if self._desired_key_handle_map ~= nil and nil ~= next(self._desired_key_handle_map) then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_PressKey:_BindDesiredKey: Already bind key... handle = %q", self._desired_key_handle_map)
    self:_UnBindDesiredKey()
  end
  local InputSystem = self._inputSystem
  if nil ~= InputSystem then
    self._desired_key_handle_map = {}
    self._input_state_cache = input_state
    for _, trigger_type in ipairs(self._desired_key_trigger_types) do
      local handle = InputSystem:BindLogicKeyClickEvent(input_state, input_logic_key, trigger_type, self, function()
        self:_OnDesiredKey(trigger_type)
      end)
      self._desired_key_handle_map[trigger_type] = handle
      _SP.Logger.LogFormat("[Guide] gs_Trigger_PressKey:_BindDesiredKey: trigger_type = %q, handle = %q", trigger_type, handle)
    end
  else
    _SP.Logger.LogWarn("[Guide] gs_Trigger_PressKey:_BindDesiredKey: Module \"InputSystem\" not found !")
  end
end

function gs_Trigger_PressKey:_UnBindDesiredKey()
  if self._desired_key_handle_map ~= nil then
    local InputSystem = self._inputSystem
    if nil ~= InputSystem then
      for trigger_type, handle in pairs(self._desired_key_handle_map) do
        _SP.Logger.LogFormat("[Guide] gs_Trigger_PressKey:_UnBindDesiredKey: trigger_type = %q, handle = %q", trigger_type, handle)
        InputSystem:UnBindLogicKeyEvent(handle)
      end
      if self.IsForced and self._key_exempted then
        InputSystem:ResetPlayControlKeyConfigWithInputState(_SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuide)
        if nil ~= self._input_lock_mgr then
          self._input_lock_mgr:RelockGuideRunningKey(self._input_logic_key)
        end
      end
    end
  end
  self._desired_key_handle_map = nil
  self._desired_key_pressed = false
  self._key_exempted = false
end

function gs_Trigger_PressKey:GetInputState()
  return self._input_state_cache
end

function gs_Trigger_PressKey:_OnDesiredKey(trigger_type)
  if self._desired_key_handle_map == nil then
    return
  end
  if trigger_type == UE.ESPInputTriggerType.Pressed then
    _SP.Logger.Log("[Guide] gs_Trigger_PressKey:_OnDesiredKey: Key Pressed")
    self:OnTriggered()
  elseif trigger_type == UE.ESPInputTriggerType.Released then
  elseif trigger_type == UE.ESPInputTriggerType.Click then
    _SP.Logger.Log("[Guide] gs_Trigger_PressKey:_OnDesiredKey: Key Click")
    if not self._need_release then
      self:OnTriggered()
    end
  end
end

return gs_Trigger_PressKey
