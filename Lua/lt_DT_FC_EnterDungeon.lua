local lt_DT_FC_EnterDungeon = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_FlowController/Phase/lt_DT_FC_PhaseBase")

function lt_DT_FC_EnterDungeon:OnInitialize(system)
  self._gameplay_module = system:GetOtherSubModule("DungeonTestGameplay")
end

function lt_DT_FC_EnterDungeon:OnActive()
  self._system:SetFightTotalTime(nil)
  if self._gameplay_module == nil then
    _SP.UIManager:ShowErrorPanel("[EnterDungeon] DungeonTestGameplay module not found", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  _SP.Logger.LogWithGFrameNumber("[EnterDungeon] Wait for enter dungeon...")
  _SP.UIManager:DisableInput("lt_DT_FC_EnterDungeon")
  _SP.WorldStateSystem:OnTransmitStart()
  self._transition_handle = _SP.UIManager:StartTransition(1, 0.2, "lt_DT_FC_EnterDungeon:OnActive")
  self._dungeon_state_bind_id = self._gameplay_module:RegisterDungeonStateChange(self, self._OnDungeonStateChanged)
  local dungeon_id = self._system:GetCurrentDungeonID()
  if not self._gameplay_module:IsDungeonReady(dungeon_id) then
    self._gameplay_module:StartDungeon(dungeon_id)
  else
    self:OnFinish()
  end
end

function lt_DT_FC_EnterDungeon:OnDeActive()
  _SP.WorldStateSystem:OnTransmitEnd()
  _SP.UIManager:EnableInput("lt_DT_FC_EnterDungeon")
  if self._transition_handle ~= nil then
    _SP.UIManager:EndTransition(self._transition_handle, 0.2, "lt_DT_FC_EnterDungeon:OnDeActive")
    self._transition_handle = nil
  end
  if nil ~= self._gameplay_module and nil ~= self._dungeon_state_bind_id then
    self._gameplay_module:UnRegisterDungeonStateChange(self._dungeon_state_bind_id)
    self._dungeon_state_bind_id = nil
  end
end

function lt_DT_FC_EnterDungeon:OnUnInitialize()
  self._gameplay_module = nil
end

function lt_DT_FC_EnterDungeon:_OnDungeonStateChanged(state_before, state_current)
  _SP.Logger.LogWithGFrameNumber("[EnterDungeon] On dungeon state changed: %s -> %s", tostring(state_before), tostring(state_current))
  if self._gameplay_module == nil then
    return
  end
  if state_current == self._gameplay_module.SubModuleConfig.DungeonState.Ready then
    self:OnFinish()
  end
end

return lt_DT_FC_EnterDungeon
