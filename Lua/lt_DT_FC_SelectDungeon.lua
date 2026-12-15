local lt_DT_FC_SelectDungeon = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_FlowController/Phase/lt_DT_FC_PhaseBase")

function lt_DT_FC_SelectDungeon:OnInitialize(system)
  self._gameplay_module = system:GetOtherSubModule("DungeonTestGameplay")
  self._pending_dungeon_id = nil
  self._pending_team_member_list = nil
  self._transition_handle = nil
  self._transition_active = false
end

function lt_DT_FC_SelectDungeon:OnActive()
  self._system:ClearData()
  self._switcher_handle = _SP.SystemFunctionController:SwitchGroupBySystemLogic("DungeonTestUI_Entrance", self)
  if self._switcher_handle == nil then
    _SP.UIManager:ShowErrorPanel("[SelectDungeon] Failed to open entrance UI !", debug.traceback())
  end
end

function lt_DT_FC_SelectDungeon:OnDeActive()
  self:_StopTransition()
  self._pending_dungeon_id = nil
  self._pending_team_member_list = nil
  if nil ~= self._switcher_handle then
    self._switcher_handle:OnSystemExit()
    self._switcher_handle = nil
  end
end

function lt_DT_FC_SelectDungeon:OnUnInitialize()
  self._gameplay_module = nil
end

function lt_DT_FC_SelectDungeon:OnDungeonConfirm(dungeon_id, team_member_list)
  if self._switcher_handle == nil then
    _SP.UIManager:ShowErrorPanel("[SelectDungeon] Switcher handle not found !", debug.traceback())
    return false
  end
  if type(dungeon_id) ~= "number" then
    _SP.UIManager:ShowErrorPanel(string.format("[SelectDungeon] Dungeon ID = %s should be a number", tostring(dungeon_id)), debug.traceback())
    return false
  end
  if dungeon_id <= 0 then
    _SP.UIManager:ShowErrorPanel(string.format("[SelectDungeon] Invalid dungeon id = %s", tostring(dungeon_id)), debug.traceback())
    return false
  end
  if type(team_member_list) ~= "table" then
    _SP.UIManager:ShowErrorPanel("[SelectDungeon] Team member list should be a table", debug.traceback())
    return false
  end
  if #team_member_list < 1 or #team_member_list > 4 then
    _SP.UIManager:ShowErrorPanel(string.format("[SelectDungeon] Team member count = %s should between 1 and 4", tostring(#team_member_list)), debug.traceback())
    return false
  end
  local count = 0
  for index, team_member_data in ipairs(team_member_list) do
    if "number" ~= type(team_member_data.character_id) then
      _SP.UIManager:ShowErrorPanel(string.format("[SelectDungeon] Team member %s character id should be a number", tostring(index)), debug.traceback())
      return false
    end
    if team_member_data.character_id > 0 then
      count = count + 1
    end
    local requested_level = team_member_data.level
    local level = type(requested_level) == "number" and math.tointeger(math.floor(requested_level)) or nil
    if nil == level or level < 1 then
      level = 1
    end
    if level ~= requested_level and team_member_data.character_id > 0 then
      _SP.Logger.LogWarn("[CharacterTmpTeamDebug] Slot=%s CharacterGroupID=%s invalid Level=%s, using %s.", tostring(index), tostring(team_member_data.character_id), tostring(requested_level), tostring(level))
    end
    team_member_data.level = level
  end
  if 0 == count then
    _SP.UIManager:ShowErrorPanel("[SelectDungeon] No valid team member found !", debug.traceback())
    return false
  end
  local gameplay_system = self:_GetGameplaySystem()
  if nil ~= gameplay_system and nil ~= gameplay_system.NeedPrepareCurrentBattleForNewDungeon and gameplay_system:NeedPrepareCurrentBattleForNewDungeon() then
    if nil == gameplay_system.PrepareCurrentBattleForNewDungeon then
      _SP.UIManager:ShowErrorPanel("[SelectDungeon] DungeonTestGameplay prepare entry not found", debug.traceback())
      return false
    end
    if nil ~= self._pending_dungeon_id then
      return true
    end
    self._pending_dungeon_id = dungeon_id
    self._pending_team_member_list = team_member_list
    self:_StartTransition("lt_DT_FC_SelectDungeon:OnDungeonConfirm")
    local success, error_msg = gameplay_system:PrepareCurrentBattleForNewDungeon(self, self._OnPrepareCurrentBattleForNewDungeonFinished)
    if not success then
      self:_OnPrepareCurrentBattleForNewDungeonFinished(false, error_msg)
      return false
    end
    return true
  end
  return self:_FinishDungeonConfirm(dungeon_id, team_member_list)
end

function lt_DT_FC_SelectDungeon:_GetGameplaySystem()
  return self._gameplay_module and self._gameplay_module:GetGameplaySystem() or nil
end

function lt_DT_FC_SelectDungeon:_StartTransition(tag)
  if self._transition_handle ~= nil then
    return
  end
  _SP.UIManager:DisableInput("lt_DT_FC_SelectDungeon")
  _SP.WorldStateSystem:OnTransmitStart()
  self._transition_active = true
  self._transition_handle = _SP.UIManager:StartTransition(1, 0.2, tag)
end

function lt_DT_FC_SelectDungeon:_StopTransition()
  if not self._transition_active then
    return
  end
  self._transition_active = false
  _SP.WorldStateSystem:OnTransmitEnd()
  _SP.UIManager:EnableInput("lt_DT_FC_SelectDungeon")
  if self._transition_handle ~= nil then
    _SP.UIManager:EndTransition(self._transition_handle, 0.2, "lt_DT_FC_SelectDungeon:OnDeActive")
    self._transition_handle = nil
  end
end

function lt_DT_FC_SelectDungeon:_FinishDungeonConfirm(dungeon_id, team_member_list)
  self._system:SetCurrentDungeonID(dungeon_id)
  self._system:SetCurrentTeamMemberList(team_member_list)
  self:OnFinish()
  return true
end

function lt_DT_FC_SelectDungeon:_OnPrepareCurrentBattleForNewDungeonFinished(success, error_msg)
  local dungeon_id = self._pending_dungeon_id
  local team_member_list = self._pending_team_member_list
  self._pending_dungeon_id = nil
  self._pending_team_member_list = nil
  self:_StopTransition()
  if not success then
    _SP.UIManager:ShowErrorPanel("[SelectDungeon] Prepare battle cleanup failed: " .. tostring(error_msg), debug.traceback())
    return
  end
  if nil ~= dungeon_id and nil ~= team_member_list then
    self:_FinishDungeonConfirm(dungeon_id, team_member_list)
  end
end

return lt_DT_FC_SelectDungeon
