local s_DT_FC_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_DT_FC_Main:OnConstruct(waiting_list)
  self._phase_list = {}
  self._phase_map = {}
end

function s_DT_FC_Main:OnInitialize(waiting_list)
  local waiting_handle = waiting_list:RegisterWaitingList("s_DT_FC_Main:OnInitialize")
  local phase_path_base = self.ParentSubModule.SubModuleConfig.PhasePathBase
  for _, phase_name in ipairs(self.ParentSubModule.SubModuleConfig.PhaseList) do
    local phase = require(phase_path_base .. phase_name).New()
    self._phase_list[#self._phase_list + 1] = phase
    self._phase_map[phase_name] = phase
    phase:OnInitialize_Base(self)
  end
  waiting_handle:OnWaitingOver()
end

function s_DT_FC_Main:OnActive(waiting_list)
  self:ProceedNextPhase()
end

function s_DT_FC_Main:OnCoreTick(delta_secs)
  if self._current_phase ~= nil then
    self._current_phase:OnCoreTick_Base(delta_secs)
  end
end

function s_DT_FC_Main:OnClear(waiting_list)
end

function s_DT_FC_Main:OnUnInitialize()
  for i = #self._phase_list, 1, -1 do
    self._phase_list[i]:OnUnInitialize_Base()
  end
  _SP.SPUtil.ResetTable(self._phase_list)
  _SP.SPUtil.ResetTable(self._phase_map)
end

function s_DT_FC_Main:_GetPhaseName(phase_instance)
  if nil == phase_instance then
    return "None"
  end
  for name, phase in pairs(self._phase_map) do
    if phase == phase_instance then
      return name
    end
  end
  return "Unknown"
end

function s_DT_FC_Main:_ChangeCurrentPhase(phase, ...)
  _SP.Logger.LogWithGFrameNumber("[Flow] Change phase from %s to %s", self:_GetPhaseName(self._current_phase), self:_GetPhaseName(phase))
  if self._current_phase ~= nil then
    self._current_phase:OnDeActive_Base()
  end
  self._current_phase = phase
  if self._current_phase ~= nil then
    self._current_phase:OnActive_Base(...)
  end
  return true
end

function s_DT_FC_Main:GetPhase(name, try)
  local phase = self._phase_map[name]
  if nil == phase and not try then
    _SP.Logger.LogWarn("s_DT_FC_Main:GetPhase: Phase not found by name = %s", tostring(name))
  end
  return phase
end

function s_DT_FC_Main:GetPhaseIndex(name)
  local target_phase = self:GetPhase(name)
  if nil == target_phase then
    return 0
  end
  for index, phase in ipairs(self._phase_list) do
    if phase == target_phase then
      return index
    end
  end
  _SP.Logger.LogWarn("s_DT_FC_Main:GetPhaseIndex: Phase not found in list by name = %s", tostring(name))
  return 0
end

function s_DT_FC_Main:GetCurrentPhase()
  return self._current_phase
end

function s_DT_FC_Main:GetCurrentPhaseIndex()
  if self._current_phase == nil then
    return 0
  end
  for index, phase in ipairs(self._phase_list) do
    if phase == self._current_phase then
      return index
    end
  end
  _SP.Logger.LogWarn("s_DT_FC_Main:GetPhaseIndex: Current phase not found in list")
  return 0
end

function s_DT_FC_Main:IsCurrentPhase(name)
  return self._phase_map[name] == self._current_phase
end

function s_DT_FC_Main:SetCurrentPhase(name, ...)
  local phase = self:GetPhase(name)
  if nil == phase then
    return false
  end
  return self:_ChangeCurrentPhase(phase, ...)
end

function s_DT_FC_Main:ProceedNextPhase()
  local phase_count = #self._phase_list
  if phase_count < 1 then
    _SP.Logger.LogWarn("s_DT_FC_Main:ProceedNextPhase: No phase found in list")
    return false
  end
  local index = self:GetCurrentPhaseIndex()
  index = index + 1
  if phase_count < index then
    index = 1
  end
  local phase = self._phase_list[index]
  if nil == phase then
    _SP.Logger.LogWarn("s_DT_FC_Main:ProceedNextPhase: Phase not found in list by index = %s", tostring(index))
    return false
  end
  return self:_ChangeCurrentPhase(phase)
end

function s_DT_FC_Main:GetCurrentDungeonID()
  return self._dungeon_id
end

function s_DT_FC_Main:SetCurrentDungeonID(dungeon_id)
  self._dungeon_id = dungeon_id
end

function s_DT_FC_Main:GetCurrentTeamMemberList()
  return self._team_member_list
end

function s_DT_FC_Main:SetCurrentTeamMemberList(team_member_list)
  self._team_member_list = team_member_list
end

function s_DT_FC_Main:GetFightTotalTime()
  return self._fight_total_time
end

function s_DT_FC_Main:GetFormattedFightTotalTime()
  local fight_total_time = self:GetFightTotalTime()
  if type(fight_total_time) ~= "number" then
    return nil
  end
  fight_total_time = math.floor(fight_total_time * 100)
  local m = math.floor(fight_total_time / 6000)
  local s = math.floor(fight_total_time % 6000 / 100)
  local ms = fight_total_time % 100
  return string.format("%02d:%02d:%02d", m, s, ms)
end

function s_DT_FC_Main:SetFightTotalTime(fight_total_time)
  self._fight_total_time = fight_total_time
end

function s_DT_FC_Main:ClearData()
  self._dungeon_id = nil
  self._team_member_list = nil
  self._fight_total_time = nil
end

return s_DT_FC_Main
