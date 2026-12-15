local lt_DT_FC_Fight = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_FlowController/Phase/lt_DT_FC_PhaseBase")
local json = require("Util/Json/dkjson")

function lt_DT_FC_Fight:OnInitialize(system)
  self._character_info_facade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self._input_module = system:GetOtherSubModule("InputSystem")
  self._gameplay_module = system:GetOtherSubModule("DungeonTestGameplay")
  self._battle_field_module = system:GetOtherSubModule("BattleFieldModule")
  self._ui_controller_module = system:GetOtherSubModule("CommonUISubModule")
end

function lt_DT_FC_Fight:OnActive()
  self._total_time = 0
  self._is_fighting = false
  self._report_run = nil
  self._report_capture = nil
  self._report_victory = false
  self._report_begin_attempted = false
  self._result_handled = false
  if nil ~= self._input_module then
    self._input_module:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.OpenMenu, true, self, self._OnPause)
    self._input_module:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.FightPause, true, self, self._OnPause)
  else
    _SP.Logger:LogError("[Fight] Input module not found")
  end
  if nil == self._gameplay_module then
    _SP.UIManager:ShowErrorPanel("[Fight] DungeonTestGameplay module not found", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  self._dungeon_state_bind_id = self._gameplay_module:RegisterDungeonStateChange(self, self._OnDungeonStateChanged)
  self._dungeon_result_bind_id = self._gameplay_module:RegisterDungeonResult(self, self._OnDungeonResult)
end

function lt_DT_FC_Fight:OnCoreTick(delta_secs)
  if self._is_fighting then
    self:_UpdateFightTime()
  end
end

function lt_DT_FC_Fight:OnDeActive()
  self:_CancelUnfinishedReplay()
  self._total_time = 0
  self._is_fighting = false
  self._report_run = nil
  self._report_begin_attempted = true
  self._result_handled = true
  if nil ~= self._input_module then
    self._input_module:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.OpenMenu, true, self)
    self._input_module:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.FightPause, true, self)
  end
  if nil ~= self._switcher_handle then
    self._switcher_handle:OnSystemExit()
    self._switcher_handle = nil
  end
  if nil ~= self._gameplay_module then
    if nil ~= self._dungeon_state_bind_id then
      self._gameplay_module:UnRegisterDungeonStateChange(self._dungeon_state_bind_id)
      self._dungeon_state_bind_id = nil
    end
    if nil ~= self._dungeon_result_bind_id then
      self._gameplay_module:UnRegisterDungeonResult(self._dungeon_result_bind_id)
      self._dungeon_result_bind_id = nil
    end
  end
  if nil ~= self._countdown_controller then
    self._countdown_controller:DeActivate()
    self._countdown_controller:Release()
    self._countdown_controller = nil
  end
end

function lt_DT_FC_Fight:OnUnInitialize()
  self:_CancelUnfinishedReplay()
  self._report_run = nil
  self._report_begin_attempted = true
  self._result_handled = true
  self._input_module = nil
  self._gameplay_module = nil
  self._battle_field_module = nil
  self._ui_controller_module = nil
end

function lt_DT_FC_Fight:_UpdateFightTime()
  if self._battle_field_module == nil then
    return
  end
  self._total_time = self._battle_field_module:GetDungeonBattleTime()
  self._system:SetFightTotalTime(self._total_time)
  if nil ~= self._countdown_controller then
    self._countdown_controller:SetTime(self._total_time)
  end
end

function lt_DT_FC_Fight:_BeginReportRun()
  local reporter = _SP.DungeonTestReportSystem
  if nil == reporter then
    return nil, "DungeonTestReportSystem is unavailable"
  end
  local gameplay = self._gameplay_module and self._gameplay_module:GetGameplaySystem()
  self._report_capture = gameplay and gameplay:TakeHighScoreReplayCapture() or nil
  local player_data = self._system:GetOtherSubModule("PlayerDetailDataModule")
  local team_data = player_data and player_data:GetSubModuleSystem("TeamData")
  local character_ids = team_data and team_data:GetCurrentTeamCharacterIDsConst()
  if nil == character_ids then
    return nil, "Current team data is unavailable"
  end
  local roster = {}
  for slot_index = 1, team_data.MaxTeamMember or 4 do
    local inst_id = character_ids[slot_index]
    if nil ~= inst_id and 0 ~= inst_id then
      local character_data = player_data:GetCharacterData(inst_id, nil, true)
      if nil == character_data then
        return nil, string.format("Character data is unavailable in slot %d", slot_index)
      end
      local character_id = character_data.character_id
      local level = character_data.level
      if type(character_id) ~= "number" or character_id <= 0 or 0 ~= character_id % 1 or type(level) ~= "number" or level <= 0 or 0 ~= level % 1 then
        return nil, string.format("Invalid character ID or actual level in slot %d", slot_index)
      end
      local constellation_level = player_data:GetCharacterConstellationLevel(inst_id)
      if type(constellation_level) ~= "number" or constellation_level < 0 or constellation_level > 9007199254740991 or 0 ~= constellation_level % 1 then
        return nil, string.format("Invalid actual constellation level in slot %d", slot_index)
      end
      local motive = player_data:GetCharacterMotiveData(inst_id)
      local refinement
      if nil ~= motive then
        refinement = motive.Refine
        if type(refinement) ~= "number" or refinement < 1 or refinement > 9007199254740991 or 0 ~= refinement % 1 then
          return nil, string.format("Invalid actual weapon refinement in slot %d", slot_index)
        end
      elseif 0 == character_data.motive_uniq_id and nil ~= player_data:GetSubModuleSystem("MotiveData") then
        refinement = json.null
      else
        return nil, string.format("Actual equipped weapon data is unavailable in slot %d", slot_index)
      end
      local client_config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, character_id)
      local character_name = client_config and _SP.MultiLanguageManager:GetLanguageTransData(client_config.Name)
      if "string" ~= type(character_name) or "" == character_name then
        return nil, string.format("Character name is unavailable in slot %d", slot_index)
      end
      roster[#roster + 1] = {
        character_id = tostring(character_id),
        character_name = character_name,
        level = level,
        constellation_level = constellation_level,
        weapon_refinement_level = refinement
      }
    end
  end
  if 0 == #roster then
    return nil, "Current team is empty"
  end
  return reporter:BeginRun(self._system:GetCurrentDungeonID(), roster, self._report_capture)
end

function lt_DT_FC_Fight:_CancelUnfinishedReplay()
  local capture = self._report_capture
  self._report_capture = nil
  if capture and not self._report_victory and _SP.DungeonTestReportSystem then
    pcall(_SP.DungeonTestReportSystem.CancelReplayCapture, _SP.DungeonTestReportSystem, capture)
  end
  if not self._report_victory then
    local gameplay = self._gameplay_module and self._gameplay_module:GetGameplaySystem()
    if gameplay then
      pcall(gameplay.CancelHighScoreReplayCapture, gameplay)
    end
  end
end

function lt_DT_FC_Fight:_TryBeginReportRun()
  if self._report_begin_attempted then
    return
  end
  self._report_begin_attempted = true
  local ok, run, error_msg = pcall(self._BeginReportRun, self)
  if ok and type(run) == "table" then
    self._report_run = run
  else
    self:_CancelUnfinishedReplay()
    _SP.Logger.LogWarn("[Fight][HighScore] Reporting disabled for this battle: %s", tostring(ok and error_msg or run))
  end
end

function lt_DT_FC_Fight:_OnPause()
  if self._character_info_facade and self._character_info_facade:IsHeroDuringUltimateSkillPlayingSequence() then
    _SP.Logger.LogWithGFrameNumber("lt_DT_FC_Fight:_OnPause: Can't pause during ultimate skill sequence")
    return
  end
  if self._switcher_handle ~= nil then
    return
  end
  self._switcher_handle = _SP.SystemFunctionController:SwitchGroupByUserOperation("DungeonTestUI_Pause", self)
  if self._switcher_handle ~= nil then
    if self._is_fighting then
      self:_UpdateFightTime()
    end
    self._is_fighting = false
  else
    _SP.Logger.LogError("[Fight] Failed to open pause UI !")
  end
end

function lt_DT_FC_Fight:_OnDungeonStateChanged(state_before, state_current)
  if self._result_handled then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Fight] On dungeon state changed: %s -> %s", tostring(state_before), tostring(state_current))
  if self._gameplay_module == nil then
    return
  end
  if state_before == self._gameplay_module.SubModuleConfig.DungeonState.Fighting then
    self:_UpdateFightTime()
  end
  self._is_fighting = state_current == self._gameplay_module.SubModuleConfig.DungeonState.Fighting
  if self._is_fighting then
    self:_TryBeginReportRun()
  end
  if state_current == self._gameplay_module.SubModuleConfig.DungeonState.End and nil ~= self._input_module then
    self._input_module:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.OpenMenu, true, self)
    self._input_module:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.FightPause, true, self)
  end
  if nil == self._ui_controller_module then
    return
  end
  if self._is_fighting then
    self._countdown_controller = self._ui_controller_module:GetCountdownController("lt_DT_FC_Fight", -1)
    if nil ~= self._countdown_controller then
      self:_UpdateFightTime()
      self._countdown_controller:Activate()
    end
  elseif nil ~= self._countdown_controller then
    self._countdown_controller:DeActivate()
    self._countdown_controller:Release()
    self._countdown_controller = nil
  end
end

function lt_DT_FC_Fight:_OnDungeonResult(result)
  if self._result_handled then
    return
  end
  self._result_handled = true
  if self._is_fighting then
    self:_UpdateFightTime()
  end
  self._is_fighting = false
  if true == result and self._report_run ~= nil then
    self._report_victory = true
    local ok, accepted, error_msg = pcall(function()
      return _SP.DungeonTestReportSystem:CompleteRun(self._report_run, self._total_time)
    end)
    if not ok or not accepted then
      _SP.Logger.LogWarn("[Fight][HighScore] Victory reporting failed: %s", tostring(ok and error_msg or accepted))
    end
  else
    self:_CancelUnfinishedReplay()
  end
  self:OnFinish("Settlement", not not result)
end

function lt_DT_FC_Fight:RequestPause()
  if self._result_handled then
    _SP.Logger.LogWithGFrameNumber("[DungeonTestHUDQuit] Pause request ignored: battle result already handled.")
    return false
  end
  local gameplay_system = self._gameplay_module and self._gameplay_module:GetGameplaySystem()
  if nil == gameplay_system then
    _SP.Logger.LogError("[DungeonTestHUDQuit] Pause request failed: DungeonTestGameplay is unavailable.")
    return false
  end
  if gameplay_system.CurrentState == self._gameplay_module.SubModuleConfig.DungeonState.End then
    _SP.Logger.LogWithGFrameNumber("[DungeonTestHUDQuit] Pause request ignored: dungeon state is End.")
    return false
  end
  self:_OnPause()
  return nil ~= self._switcher_handle
end

function lt_DT_FC_Fight:OnContinue()
  if self._switcher_handle == nil then
    return false
  end
  local result = self._switcher_handle:OnSystemExit()
  self._switcher_handle = nil
  if nil ~= self._gameplay_module then
    self._is_fighting = self._gameplay_module:GetGameplaySystem().CurrentState == self._gameplay_module.SubModuleConfig.DungeonState.Fighting
  end
  return result
end

function lt_DT_FC_Fight:OnRestart()
  return self:OnFinish("BuildTeam")
end

function lt_DT_FC_Fight:OnSelectDungeon()
  return self:OnFinish("SelectDungeon")
end

return lt_DT_FC_Fight
