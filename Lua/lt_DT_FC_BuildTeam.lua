local lt_DT_FC_BuildTeam = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_FlowController/Phase/lt_DT_FC_PhaseBase")

function lt_DT_FC_BuildTeam:OnInitialize(system)
  self._gameplay_module = system:GetOtherSubModule("DungeonTestGameplay")
  self._player_detail_data_module = system:GetOtherSubModule("PlayerDetailDataModule")
  if self._player_detail_data_module ~= nil then
    self._auto_fight_team_system = self._player_detail_data_module:GetSubModuleSystem("AutoFightTeam")
    self._team_data_system = self._player_detail_data_module:GetSubModuleSystem("TeamData")
  end
  self._character_id_counter = 1
end

function lt_DT_FC_BuildTeam:OnActive()
  self._is_active = true
  self._is_preparing = false
  local gameplay_system = self._gameplay_module and self._gameplay_module:GetGameplaySystem() or nil
  if nil == gameplay_system then
    _SP.UIManager:ShowErrorPanel("[BuildTeam] DungeonTestGameplay system not found", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  if gameplay_system:NeedPrepareCurrentBattleForNewDungeon() then
    self:_StartTransition()
    self._is_preparing = true
    local success, error_msg = gameplay_system:PrepareCurrentBattleForNewDungeon(self, self._OnPrepareBattleFinished)
    if not success then
      self:_OnPrepareBattleFinished(false, error_msg)
    end
    return
  end
  self:_BuildTeam()
end

function lt_DT_FC_BuildTeam:_BuildTeam()
  if self._player_detail_data_module == nil then
    _SP.UIManager:ShowErrorPanel("[BuildTeam] PlayerDetailData module not found", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  if nil == self._auto_fight_team_system then
    _SP.UIManager:ShowErrorPanel("[BuildTeam] AutoFightTeam system not found", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  if nil == self._team_data_system then
    _SP.UIManager:ShowErrorPanel("[BuildTeam] TeamData system not found", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  local team_member_list = self._system:GetCurrentTeamMemberList()
  if nil == team_member_list then
    _SP.UIManager:ShowErrorPanel("[BuildTeam] Team member list not found !", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  local selection_list = {}
  local selection_log_list = {}
  for _, team_member in ipairs(team_member_list) do
    if type(team_member.character_id) == "number" and team_member.character_id > 0 and "number" == type(team_member.level) and team_member.level > 0 then
      selection_list[#selection_list + 1] = {
        CharacterGroupID = team_member.character_id,
        CharacterLevel = team_member.level,
        Constellation = team_member.constellation
      }
      selection_log_list[#selection_log_list + 1] = string.format("Character(ID=%d, Level=%s, Constellation=%s)", team_member.character_id, tostring(team_member.level), tostring(team_member.constellation or 0))
    end
  end
  _SP.Logger.LogWithGFrameNumber("[BuildTeam] Start build: %s", table.concat(selection_log_list, ", "))
  local character_data_list, resolved_list = self._auto_fight_team_system:AssembleDebugTeam(selection_list, self._character_id_counter)
  if nil == character_data_list or #character_data_list <= 0 then
    _SP.UIManager:ShowErrorPanel(string.format("[BuildTeam] Failed to build: %s", table.concat(selection_log_list, ", ")), debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  if #character_data_list < #selection_list then
    local failed_log_list = {}
    for _, selection in ipairs(selection_list) do
      local found = false
      for _, character_data in ipairs(character_data_list) do
        if selection.CharacterGroupID == character_data.character_id then
          found = true
          break
        end
      end
      if not found then
        failed_log_list[#failed_log_list + 1] = string.format("Character(ID=%d, Level=%s, Constellation=%s)", selection.CharacterGroupID, tostring(selection.CharacterLevel), tostring(selection.Constellation or 0))
      end
    end
    _SP.UIManager:ShowErrorPanel(string.format("[BuildTeam] Failed to build: %s", table.concat(failed_log_list, ", ")), debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  self._character_id_counter = self._character_id_counter + #character_data_list
  self._team_data_system:Debug_SetLocalTeamCharacterNum(4)
  local team_index = self._team_data_system:GetCurrentTeamID()
  if nil == team_index or team_index <= 0 then
    team_index = 1
  end
  local inst_id_list = {}
  for i = 1, 4 do
    local character_data = character_data_list[i]
    inst_id_list[i] = nil ~= character_data and character_data.inst_id or 0
  end
  local role_manager = _SP.GetSPGameSystem(UE.USPRoleManagerSystem)
  local element_manager = UE.USPElementManager.Get(_SP.GetWorld())
  if nil == role_manager or nil == element_manager then
    _SP.UIManager:ShowErrorPanel("[BuildTeam] RoleManager or ElementManager not found", debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  self:_StartTransition()
  role_manager:LuaDeactivateSystem()
  role_manager:LuaUninitializeSystem()
  role_manager:OnConfigLoaded()
  role_manager:LuaInitializeSystem()
  role_manager:LuaActiveSystem()
  element_manager:InitElementAttribute(UE.FSPElementAttributeInitInfo())
  if not self._team_data_system:SetTeamCharacterIDList(team_index, inst_id_list) then
    _SP.UIManager:ShowErrorPanel(string.format("[BuildTeam] Failed to set team character id list { %s } !", table.concat(inst_id_list, ", ")), debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  _SP.Logger.LogWithGFrameNumber("[BuildTeam] Wait for team up...")
  self:_RegisterRoleManagerStateFinish()
  self._team_data_system:OnRequestExitTeam()
end

function lt_DT_FC_BuildTeam:OnDeActive()
  self._is_active = false
  self._is_preparing = false
  self:_UnRegisterRoleManagerStateFinish()
  if self._transition_active then
    self._transition_active = false
    _SP.WorldStateSystem:OnTransmitEnd()
    _SP.UIManager:EnableInput("lt_DT_FC_BuildTeam")
  end
  if self._transition_handle ~= nil then
    _SP.UIManager:EndTransition(self._transition_handle, 0.2, "lt_DT_FC_BuildTeam:OnDeActive")
    self._transition_handle = nil
  end
end

function lt_DT_FC_BuildTeam:OnUnInitialize()
  self._gameplay_module = nil
  self._player_detail_data_module = nil
  self._auto_fight_team_system = nil
  self._team_data_system = nil
end

function lt_DT_FC_BuildTeam:_StartTransition()
  if self._transition_active then
    return
  end
  self._transition_active = true
  _SP.UIManager:DisableInput("lt_DT_FC_BuildTeam")
  _SP.WorldStateSystem:OnTransmitStart()
  self._transition_handle = _SP.UIManager:StartTransition(1, 0.2, "lt_DT_FC_BuildTeam:OnActive")
end

function lt_DT_FC_BuildTeam:_OnPrepareBattleFinished(success, error_msg)
  if not self._is_active or not self._is_preparing then
    return
  end
  self._is_preparing = false
  if not success then
    _SP.UIManager:ShowErrorPanel("[BuildTeam] Prepare battle cleanup failed: " .. tostring(error_msg), debug.traceback())
    self:OnFinish("SelectDungeon")
    return
  end
  self:_BuildTeam()
end

function lt_DT_FC_BuildTeam:_RegisterRoleManagerStateFinish()
  self:_UnRegisterRoleManagerStateFinish()
  self._role_manager_state_finish_bind_id = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self._OnRoleManagerStateFinish)
end

function lt_DT_FC_BuildTeam:_UnRegisterRoleManagerStateFinish()
  if self._role_manager_state_finish_bind_id ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self._role_manager_state_finish_bind_id)
    self._role_manager_state_finish_bind_id = nil
  end
end

function lt_DT_FC_BuildTeam:_OnRoleManagerStateFinish(state)
  _SP.Logger.LogWithGFrameNumber("[BuildTeam] On role manager state finish: %s", tostring(state))
  if state == UE.ESPRoleState.TeamUp then
    self:OnFinish()
  end
end

return lt_DT_FC_BuildTeam
