local gs_Trigger_AxisKey = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_AxisKey:Initialize(bIsForced, input_state, input_logic_key, input_lock_mgr)
  self._inputSystem = _SP.ModuleManager:GetSubModule("InputSystem")
  self.IsForced = bIsForced or false
  self._input_lock_mgr = input_lock_mgr
  self._input_logic_key = input_logic_key
  self._input_state_cache = input_state
  self._bind_handle = nil
  self._key_exempted = false
  self:_BindDesiredKey(input_state, input_logic_key)
end

function gs_Trigger_AxisKey:OnMinDurationSatisfied()
  if not self.IsForced or self._key_exempted then
    return
  end
  local input_logic_key = self._input_logic_key
  if type(input_logic_key) ~= "number" then
    return
  end
  local InputSystem = self._inputSystem
  if nil == InputSystem then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_AxisKey:OnMinDurationSatisfied: Module \"InputSystem\" not found !")
    return
  end
  local input_state_for_play_control = _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuide
  InputSystem:SetPlayControlKeyEnableAtStateToCPP(true, input_state_for_play_control, input_logic_key)
  if nil ~= self._input_lock_mgr then
    self._input_lock_mgr:UnlockGuideRunningKey(input_logic_key, "AxisKey")
  end
  self._key_exempted = true
end

function gs_Trigger_AxisKey:UnInitialize()
  self:_UnBindDesiredKey()
end

function gs_Trigger_AxisKey:_BindDesiredKey(input_state, input_logic_key)
  if type(input_state) ~= "number" or type(input_logic_key) ~= "number" then
    return
  end
  if self._bind_handle then
    self:_UnBindDesiredKey()
  end
  local InputSystem = self._inputSystem
  if nil == InputSystem then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_AxisKey:_BindDesiredKey: Module \"InputSystem\" not found !")
    return
  end
  local Handle = InputSystem:BindLogicKeyAxisValueEvent(input_state, input_logic_key, self, self._OnAxisValue)
  if not Handle or Handle <= 0 then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_AxisKey:_BindDesiredKey: bind failed, input_state = %q, input_logic_key = %q", input_state, input_logic_key)
    return
  end
  self._bind_handle = Handle
  _SP.Logger.LogFormat("[Guide] gs_Trigger_AxisKey:_BindDesiredKey: input_state = %q, input_logic_key = %q, handle = %q", input_state, input_logic_key, Handle)
end

function gs_Trigger_AxisKey:_UnBindDesiredKey()
  local InputSystem = self._inputSystem
  if nil ~= InputSystem and self._bind_handle then
    InputSystem:UnBindLogicKeyEvent(self._bind_handle)
    if self.IsForced and self._key_exempted then
      InputSystem:ResetPlayControlKeyConfigWithInputState(_SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuide)
      if nil ~= self._input_lock_mgr then
        self._input_lock_mgr:RelockGuideRunningKey(self._input_logic_key)
      end
    end
  end
  self._bind_handle = nil
  self._key_exempted = false
end

function gs_Trigger_AxisKey:_OnAxisValue(_, KeyValue)
  if self._bind_handle == nil or nil == KeyValue then
    return
  end
  local X = KeyValue.X
  local Y = KeyValue.Y
  if type(X) ~= "number" or type(Y) ~= "number" or 0 == X and 0 == Y then
    return
  end
  _SP.Logger.LogFormat("[Guide] gs_Trigger_AxisKey:_OnAxisValue: X = %s, Y = %s", tostring(X), tostring(Y))
  self:OnTriggered()
end

return gs_Trigger_AxisKey
