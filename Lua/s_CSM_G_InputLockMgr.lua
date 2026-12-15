local s_CSM_G_InputLockMgr = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local UI_INPUT_LOCK_SOURCE = "Guide.StepTransition"

function s_CSM_G_InputLockMgr:OnConstruct()
  self._holders = {}
  self._locked = false
  self._ui_lock_applied = false
  self._bindings_lock_applied = false
  self._lock_input_states = nil
  self._running_holders = {}
  self._running_lock_applied = false
  self._running_bindings_applied = false
  self._running_ui_keys_applied = false
  self._running_key_unlocks = {}
end

function s_CSM_G_InputLockMgr:OnUnInitialize()
  self:ForceClearGuideInputLock()
  self._lock_input_states = nil
end

function s_CSM_G_InputLockMgr:HoldGuideInputLock(entry_id, reason)
  if type(entry_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:HoldGuideInputLock: invalid entry_id = %s", tostring(entry_id))
    return
  end
  if self._holders[entry_id] ~= nil then
    return
  end
  local was_empty = nil == next(self._holders)
  self._holders[entry_id] = {entry_id = entry_id, reason = reason}
  if was_empty then
    self:_ApplyInputLock()
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:HoldGuideInputLock: entry_id=%q, reason=%q, holder_count=%d", entry_id, tostring(reason), self:GetHolderCount())
end

function s_CSM_G_InputLockMgr:ReleaseGuideInputLock(entry_id)
  if type(entry_id) ~= "number" then
    return
  end
  if self._holders[entry_id] == nil then
    return
  end
  self._holders[entry_id] = nil
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:ReleaseGuideInputLock: entry_id=%q, holder_count=%d", entry_id, self:GetHolderCount())
  if nil == next(self._holders) then
    self:_RemoveInputLock()
  end
end

function s_CSM_G_InputLockMgr:ForceClearGuideInputLock()
  if next(self._holders) ~= nil then
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:ForceClearGuideInputLock: clear %d holder(s)", self:GetHolderCount())
    self._holders = {}
    self:_RemoveInputLock()
  end
  if nil ~= next(self._running_holders) then
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:ForceClearGuideInputLock: clear %d running holder(s)", self:GetRunningHolderCount())
    self._running_holders = {}
    self:_RemoveRunningInputLock()
  end
end

function s_CSM_G_InputLockMgr:IsGuideInputLockHeld()
  return next(self._holders) ~= nil
end

function s_CSM_G_InputLockMgr:GetHolderCount()
  local count = 0
  for _ in pairs(self._holders) do
    count = count + 1
  end
  return count
end

function s_CSM_G_InputLockMgr:HoldGuideRunningInputLock(entry_id, reason)
  if type(entry_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:HoldGuideRunningInputLock: invalid entry_id = %s", tostring(entry_id))
    return
  end
  if self._running_holders[entry_id] ~= nil then
    return
  end
  local was_empty = nil == next(self._running_holders)
  self._running_holders[entry_id] = {entry_id = entry_id, reason = reason}
  if was_empty then
    self:_ApplyRunningInputLock()
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:HoldGuideRunningInputLock: entry_id=%q, reason=%q, holder_count=%d", entry_id, tostring(reason), self:GetRunningHolderCount())
end

function s_CSM_G_InputLockMgr:ReleaseGuideRunningInputLock(entry_id)
  if type(entry_id) ~= "number" then
    return
  end
  if self._running_holders[entry_id] == nil then
    return
  end
  self._running_holders[entry_id] = nil
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:ReleaseGuideRunningInputLock: entry_id=%q, holder_count=%d", entry_id, self:GetRunningHolderCount())
  if nil == next(self._running_holders) then
    self:_RemoveRunningInputLock()
  end
end

function s_CSM_G_InputLockMgr:IsGuideRunningInputLockHeld()
  return next(self._running_holders) ~= nil
end

function s_CSM_G_InputLockMgr:GetRunningHolderCount()
  local count = 0
  for _ in pairs(self._running_holders) do
    count = count + 1
  end
  return count
end

function s_CSM_G_InputLockMgr:UnlockGuideRunningKey(logic_key, reason)
  if not self._running_lock_applied then
    return
  end
  if type(logic_key) ~= "number" then
    return
  end
  if self._running_key_unlocks[logic_key] ~= nil then
    return
  end
  local InputSystem = self:_GetInputSystem()
  if nil ~= InputSystem then
    for _, input_state in ipairs(self:_GetLockInputStates()) do
      InputSystem:SetLogicKeyBindingEnableAtState(true, input_state, logic_key)
    end
  end
  if nil ~= _SP.UIManager then
    _SP.UIManager:SetUIInputKeyEnable(logic_key, true)
  end
  self._running_key_unlocks[logic_key] = true
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:UnlockGuideRunningKey: logic_key=%d, reason=%q", logic_key, tostring(reason))
end

function s_CSM_G_InputLockMgr:RelockGuideRunningKey(logic_key)
  if type(logic_key) ~= "number" then
    return
  end
  if self._running_key_unlocks[logic_key] == nil then
    return
  end
  self._running_key_unlocks[logic_key] = nil
  if not self._running_lock_applied then
    return
  end
  local InputSystem = self:_GetInputSystem()
  if nil ~= InputSystem then
    for _, input_state in ipairs(self:_GetLockInputStates()) do
      InputSystem:SetLogicKeyBindingEnableAtState(false, input_state, logic_key)
    end
  end
  if nil ~= _SP.UIManager then
    _SP.UIManager:SetUIInputKeyEnable(logic_key, false)
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:RelockGuideRunningKey: logic_key=%d", logic_key)
end

function s_CSM_G_InputLockMgr:GM_GetInputLockStatus()
  local holders = {}
  for _, record in pairs(self._holders) do
    holders[#holders + 1] = string.format("entry_id=%s(%s)", tostring(record.entry_id), tostring(record.reason))
  end
  table.sort(holders)
  local running_holders = {}
  for _, record in pairs(self._running_holders) do
    running_holders[#running_holders + 1] = string.format("entry_id=%s(%s)", tostring(record.entry_id), tostring(record.reason))
  end
  table.sort(running_holders)
  local running_key_unlocks = {}
  for logic_key in pairs(self._running_key_unlocks) do
    running_key_unlocks[#running_key_unlocks + 1] = logic_key
  end
  table.sort(running_key_unlocks)
  return {
    locked = self._locked,
    holder_count = #holders,
    holders = holders,
    running_locked = self._running_lock_applied,
    running_holder_count = #running_holders,
    running_holders = running_holders,
    running_key_unlocks = running_key_unlocks
  }
end

function s_CSM_G_InputLockMgr:_ApplyInputLock()
  self._locked = true
  if _SP.UIManager ~= nil then
    _SP.UIManager:DisableInput(UI_INPUT_LOCK_SOURCE)
    self._ui_lock_applied = true
  else
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_ApplyInputLock: UIManager not found !")
  end
  local InputSystem = self:_GetInputSystem()
  if nil == InputSystem then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_ApplyInputLock: Module \"InputSystem\" not found !")
    return
  end
  for _, input_state in ipairs(self:_GetLockInputStates()) do
    InputSystem:SetAllInputBindingEnableAtState(false, input_state)
  end
  self._bindings_lock_applied = true
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:_ApplyInputLock: input locked")
end

function s_CSM_G_InputLockMgr:_RemoveInputLock()
  self._locked = false
  if self._ui_lock_applied then
    if _SP.UIManager ~= nil then
      _SP.UIManager:EnableInput(UI_INPUT_LOCK_SOURCE)
      self._ui_lock_applied = false
    else
      _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_RemoveInputLock: UIManager not found, ui lock residue !")
    end
  end
  if not self._ui_lock_applied and nil == next(self._running_holders) then
    self:_RestoreRunningUIInputKeys()
  end
  if not self._bindings_lock_applied then
    return
  end
  local InputSystem = self:_GetInputSystem()
  if nil == InputSystem then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_RemoveInputLock: Module \"InputSystem\" not found, binding lock residue !")
    return
  end
  for _, input_state in ipairs(self:_GetLockInputStates()) do
    InputSystem:SetAllInputBindingEnableAtState(true, input_state)
  end
  self._bindings_lock_applied = false
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:_RemoveInputLock: input unlocked")
end

function s_CSM_G_InputLockMgr:_GetInputSystem()
  return _SP.ModuleManager.CurrentModule:GetSubModule("InputSystem")
end

function s_CSM_G_InputLockMgr:_GetLockInputStates()
  if self._lock_input_states == nil then
    local InputState = _SP.DataManager.DataEnumTypeConfig.InputState
    self._lock_input_states = {
      InputState.NewPlayerGuide,
      InputState.UISystem,
      InputState.BigWorldNormal
    }
  end
  return self._lock_input_states
end

function s_CSM_G_InputLockMgr:_ApplyRunningInputLock()
  self._running_lock_applied = true
  self._running_key_unlocks = {}
  local InputSystem = self:_GetInputSystem()
  if nil ~= InputSystem then
    self:_WithBindingRefreshSuppressed(InputSystem, function()
      for _, input_state in ipairs(self:_GetLockInputStates()) do
        self:_ForEveryLogicKey(function(logic_key)
          InputSystem:SetLogicKeyBindingEnableAtState(false, input_state, logic_key)
        end)
        self:_ForEveryInputAction(function(input_action)
          InputSystem:SetInputActionBindingEnableAtState(false, input_state, input_action)
        end)
      end
    end)
    self._running_bindings_applied = true
  else
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_ApplyRunningInputLock: Module \"InputSystem\" not found !")
  end
  if nil ~= _SP.UIManager then
    self:_ForEveryLogicKey(function(logic_key)
      _SP.UIManager:SetUIInputKeyEnable(logic_key, false)
    end)
    self._running_ui_keys_applied = true
  else
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_ApplyRunningInputLock: UIManager not found !")
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:_ApplyRunningInputLock: running input locked")
end

function s_CSM_G_InputLockMgr:_RemoveRunningInputLock()
  self._running_lock_applied = false
  self._running_key_unlocks = {}
  if self._running_bindings_applied then
    local InputSystem = self:_GetInputSystem()
    if nil ~= InputSystem then
      self:_WithBindingRefreshSuppressed(InputSystem, function()
        for _, input_state in ipairs(self:_GetLockInputStates()) do
          self:_ForEveryLogicKey(function(logic_key)
            InputSystem:SetLogicKeyBindingEnableAtState(true, input_state, logic_key)
          end)
          self:_ForEveryInputAction(function(input_action)
            InputSystem:SetInputActionBindingEnableAtState(true, input_state, input_action)
          end)
        end
      end)
      self._running_bindings_applied = false
    else
      _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_RemoveRunningInputLock: Module \"InputSystem\" not found, binding lock residue !")
    end
  end
  if not self._ui_lock_applied then
    self:_RestoreRunningUIInputKeys()
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_InputLockMgr:_RemoveRunningInputLock: running input unlocked")
end

function s_CSM_G_InputLockMgr:_RestoreRunningUIInputKeys()
  if not self._running_ui_keys_applied then
    return
  end
  if _SP.UIManager ~= nil then
    self:_ForEveryLogicKey(function(logic_key)
      _SP.UIManager:SetUIInputKeyEnable(logic_key, true)
    end)
    self._running_ui_keys_applied = false
  else
    _SP.Logger.LogWarn("[Guide] s_CSM_G_InputLockMgr:_RestoreRunningUIInputKeys: UIManager not found, ui key residue !")
  end
end

function s_CSM_G_InputLockMgr:_WithBindingRefreshSuppressed(InputSystem, body_func)
  local original_refresh = InputSystem.RefreshAllInputBindingHandleEnableState
  local can_suppress = type(original_refresh) == "function"
  if can_suppress then
    function InputSystem.RefreshAllInputBindingHandleEnableState()
    end
  end
  local ok, err = pcall(body_func)
  if can_suppress then
    InputSystem.RefreshAllInputBindingHandleEnableState = original_refresh
    original_refresh(InputSystem)
  end
  if not ok then
    _SP.Logger.LogError("[Guide] s_CSM_G_InputLockMgr:_WithBindingRefreshSuppressed: body_func failed: %s", tostring(err))
    return false
  end
  return true
end

function s_CSM_G_InputLockMgr:_ForEveryLogicKey(func)
  local enum_table = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  for _, value in pairs(enum_table) do
    if type(value) == "number" and value > 0 then
      func(value)
    end
  end
end

function s_CSM_G_InputLockMgr:_ForEveryInputAction(func)
  local enum_table = _SP.DataManager.DataEnumTypeConfig.InputAction
  for _, value in pairs(enum_table) do
    if type(value) == "number" and value > 0 then
      func(value)
    end
  end
end

return s_CSM_G_InputLockMgr
