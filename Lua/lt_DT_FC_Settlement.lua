local lt_DT_FC_Settlement = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_FlowController/Phase/lt_DT_FC_PhaseBase")

function lt_DT_FC_Settlement:OnInitialize(system)
  self._gameplay_module = system:GetOtherSubModule("DungeonTestGameplay")
end

function lt_DT_FC_Settlement:OnActive(result)
  self._battle_result = result
  if result then
    self._switcher_handle = _SP.SystemFunctionController:SwitchGroupBySystemLogic("DungeonTestUI_Victory", self)
  else
    self._switcher_handle = _SP.SystemFunctionController:SwitchGroupBySystemLogic("DungeonTestUI_Defeated", self)
  end
  if self._switcher_handle == nil then
    _SP.UIManager:ShowErrorPanel("[Settlement] Failed to open settlement UI !", debug.traceback())
  end
end

function lt_DT_FC_Settlement:OnDeActive()
  self:_StopTransition()
  self._pending_next_phase = nil
  if nil ~= self._switcher_handle then
    self._switcher_handle:OnSystemExit()
    self._switcher_handle = nil
  end
end

function lt_DT_FC_Settlement:OnUnInitialize()
  self._gameplay_module = nil
end

function lt_DT_FC_Settlement:_GetGameplaySystem()
  return self._gameplay_module and self._gameplay_module:GetGameplaySystem() or nil
end

function lt_DT_FC_Settlement:_IsLastBattleFailed()
  if self._battle_result == false then
    return true
  end
  local gameplay_system = self:_GetGameplaySystem()
  return nil ~= gameplay_system and false == gameplay_system.bBattleSuccess
end

function lt_DT_FC_Settlement:_StartTransition(tag)
  if self._transition_handle ~= nil then
    return
  end
  _SP.UIManager:DisableInput("lt_DT_FC_Settlement")
  _SP.WorldStateSystem:OnTransmitStart()
  self._transition_active = true
  self._transition_handle = _SP.UIManager:StartTransition(1, 0.2, tag)
end

function lt_DT_FC_Settlement:_StopTransition()
  if not self._transition_active then
    return
  end
  self._transition_active = false
  _SP.WorldStateSystem:OnTransmitEnd()
  _SP.UIManager:EnableInput("lt_DT_FC_Settlement")
  if self._transition_handle ~= nil then
    _SP.UIManager:EndTransition(self._transition_handle, 0.2, "lt_DT_FC_Settlement")
    self._transition_handle = nil
  end
end

function lt_DT_FC_Settlement:_PrepareFailedBattleAndFinish(next_phase, tag, prepare_func_name)
  if self._pending_next_phase ~= nil then
    return true
  end
  if not self:_IsLastBattleFailed() then
    return self:OnFinish(next_phase)
  end
  local gameplay_system = self:_GetGameplaySystem()
  if nil == gameplay_system or nil == gameplay_system[prepare_func_name] then
    _SP.UIManager:ShowErrorPanel("[Settlement] DungeonTestGameplay system not found", debug.traceback())
    return false
  end
  self._pending_next_phase = next_phase
  self:_StartTransition(tag)
  local success, error_msg = gameplay_system[prepare_func_name](gameplay_system, self, self._OnPrepareFailedBattleFinished)
  if not success then
    self:_OnPrepareFailedBattleFinished(false, error_msg)
    return false
  end
  return true
end

function lt_DT_FC_Settlement:_OnPrepareFailedBattleFinished(success, error_msg)
  local next_phase = self._pending_next_phase
  self._pending_next_phase = nil
  self:_StopTransition()
  if not success then
    _SP.UIManager:ShowErrorPanel("[Settlement] Prepare failed battle failed: " .. tostring(error_msg), debug.traceback())
    return
  end
  if nil ~= next_phase then
    self:OnFinish(next_phase)
  end
end

function lt_DT_FC_Settlement:OnRestart()
  return self:_PrepareFailedBattleAndFinish("BuildTeam", "lt_DT_FC_Settlement:OnRestart", "PrepareFailedBattleForSelectDungeon")
end

function lt_DT_FC_Settlement:OnSelectDungeon()
  return self:_PrepareFailedBattleAndFinish("SelectDungeon", "lt_DT_FC_Settlement:OnSelectDungeon", "PrepareFailedBattleForSelectDungeon")
end

return lt_DT_FC_Settlement
