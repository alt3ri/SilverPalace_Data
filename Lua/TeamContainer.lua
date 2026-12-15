local TeamContainer = {}
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function TeamContainer:new(teamTempIndex, maxTeamMember)
  local instance = setmetatable({
    teamList = {},
    tempTeam = false,
    TempCharacterTeam = {},
    ClientCharacterTeam = {
      IsClientTeam = false,
      lastTeamData = {},
      lastActiveIndex = -1,
      lastActiveRoleIndex = 1,
      TeamData = {}
    },
    CurTmpTeamType = 0,
    activeIndex = -1,
    tempTeamIndex = teamTempIndex,
    maxTeamMember = maxTeamMember,
    CurTeamData = {
      team_type = 0,
      team_src = 0,
      using_member_slot = 0,
      team_data = {},
      character_temporary_liquid = {},
      attrib_data = {},
      team_id = 0
    }
  }, TeamContainer)
  return instance
end

function TeamContainer:__newindex(key, value)
  _SP.Logger.Log("This is a protected meta table function, use Initialize(teamList) instead.")
end

function TeamContainer:__index(key)
  return TeamContainer[key]
end

function TeamContainer:Initialize(teamList, curTeam)
  self.teamList = {}
  self.activeIndex = 1
  for index = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAMS do
    local msgData = {
      characters = {},
      character_ids = {},
      name = "",
      team_type = 0,
      team_src = index
    }
    for i = 1, self.maxTeamMember do
      if not msgData.characters[i] then
        msgData.characters[i] = 0
      end
      if not msgData.character_ids[i] then
        msgData.character_ids[i] = 0
      end
    end
    self.teamList[index] = msgData
  end
  for i, teamData in pairs(teamList) do
    local newTeam = {
      characters = {},
      character_ids = {},
      name = teamData.name,
      team_type = 0,
      team_src = teamData.team_id
    }
    for _, char in pairs(teamData.member_data) do
      newTeam.characters[char.member_slot_id] = char.inst_id
      newTeam.character_ids[char.member_slot_id] = char.character_id
    end
    for i = 1, self.maxTeamMember do
      if not newTeam.characters[i] then
        newTeam.characters[i] = 0
      end
      if not newTeam.character_ids[i] then
        newTeam.character_ids[i] = 0
      end
    end
    self.teamList[teamData.team_id] = newTeam
  end
  self.TempCharacterTeam = {}
  self:UpdateCurTeamData(curTeam)
  self:InitTeamTemporaryLiquid()
  self:InitClientCharacterTeam()
end

function TeamContainer:InitClientCharacterTeam()
  self.ClientCharacterTeam.lastTeamData = self.CurTeamData
  local teamData = {
    team_type = -1,
    team_src = -1,
    using_member_slot = 1,
    team_data = {
      characters = {},
      character_ids = {},
      name = "Client_Team"
    },
    team_id = -1
  }
  for i = 1, self.maxTeamMember do
    if not teamData.team_data.characters[i] then
      teamData.team_data.characters[i] = 0
    end
    if not teamData.team_data.character_ids[i] then
      teamData.team_data.character_ids[i] = 0
    end
  end
  self.ClientCharacterTeam.TeamData = teamData
end

function TeamContainer:InitTeamTemporaryLiquid()
  self.CurTeamData.character_temporary_liquid = {}
end

function TeamContainer:UpdateTeamData(TeamMsgData)
  local TeamData = TeamMsgData.team_data
  local team = self.teamList[TeamData.team_id]
  if not team then
    team = {
      characters = {},
      character_ids = {},
      name = TeamData.name
    }
    self.teamList[TeamData.team_id] = team
  end
  team.name = TeamData.name
  team.characters = {}
  team.character_ids = {}
  for _, teamData in pairs(TeamData.member_data) do
    if teamData.member_slot_id >= 1 and teamData.member_slot_id <= self.maxTeamMember then
      team.characters[teamData.member_slot_id] = teamData.inst_id
      team.character_ids[teamData.member_slot_id] = teamData.character_id
    else
      _SP.Logger.Log("Warning: member_slot_id " .. teamData.member_slot_id .. " is out of bounds!")
    end
  end
  for i = 1, self.maxTeamMember do
    if not team.characters[i] then
      team.characters[i] = 0
    end
    if not team.character_ids[i] then
      team.character_ids[i] = 0
    end
  end
  self:CheckUpdateCurTeamData(TeamMsgData)
end

function TeamContainer:CheckUpdateCurTeamData(TeamMsgData)
  local TeamData = TeamMsgData.team_data
  if TeamData.team_id == self.activeIndex then
    for i = 1, self.maxTeamMember do
      self.CurTeamData.team_data.characters[i] = 0
      self.CurTeamData.team_data.character_ids[i] = 0
    end
    local memberData = TeamData.member_data
    for _, char in pairs(memberData) do
      self.CurTeamData.team_data.characters[char.member_slot_id] = char.inst_id
      self.CurTeamData.team_data.character_ids[char.member_slot_id] = char.character_id
    end
  end
end

function TeamContainer:GetActiveTeamIndex()
  return self.activeIndex
end

function TeamContainer:IsTempTeam()
  if self.CurTeamData.team_type ~= _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    return true
  end
  return false
end

function TeamContainer:CanUseAffix()
  if self.CurTeamData.team_type ~= _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    return true
  end
  return false
end

function TeamContainer:IsNormalTeam()
  local ret = true
  if self.CurTeamData.team_type ~= _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    ret = false
  end
  local retTable = {
    IsNormalTeam = ret,
    teamType = self.CurTeamData.team_type
  }
  return retTable
end

function TeamContainer:SetActiveTeamIndex(newIndex)
  if not self.teamList and newIndex ~= self.tempTeamIndex then
    return false
  end
  if (newIndex < 1 or newIndex > #self.teamList) and newIndex ~= self.tempTeamIndex then
    return false
  end
  if newIndex == self.activeIndex then
    return false
  end
  self.activeIndex = newIndex
  return true
end

function TeamContainer:GetAllTeamList()
  local teamList = {}
  for i, team in pairs(self.teamList) do
    local teamCopy = {}
    teamCopy.characters = _SP.CopyTable(team.characters, {})
    teamCopy.name = team.name or ""
    teamCopy.character_ids = _SP.CopyTable(team.character_ids, {})
    teamList[i] = teamCopy
  end
  return teamList
end

function TeamContainer:GetTeam(index)
  local team
  if self.ClientCharacterTeam.IsClientTeam then
    team = self:GetClientCharacterTeamData()
  elseif index == self.tempTeamIndex then
    team = self:GetCurTeamCharacter()
  else
    team = self.teamList[index]
  end
  return nil ~= team and _SP.DeepCopyTable(team, {}) or nil
end

function TeamContainer:GetTeamRef(index)
  if index == self.tempTeamIndex then
    return self:GetCurTeamCharacter()
  else
    return self.teamList[index]
  end
end

function TeamContainer:GetPlayerTeamConst(index)
  local team
  team = self.teamList[index]
  return nil ~= team and _SP.SPUtil.MakeDeepConst(team) or nil
end

function TeamContainer:GetActiveTeam()
  local team
  if self:GetActiveClientCharacterTeam() then
    team = self:GetClientCharacterTeamData()
  else
    team = self.teamList[self.activeIndex]
  end
  if not team then
    return nil
  end
  return _SP.CopyTable(team, {})
end

function TeamContainer:GetCurTeam()
  local team
  if self:GetActiveClientCharacterTeam() then
    team = self:GetClientCharacterTeamData()
  elseif self.CurTeamData.team_type == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    team = self.teamList[self.activeIndex]
  else
    team = self:GetCurTeamCharacter()
  end
  return _SP.CopyTable(team, {})
end

function TeamContainer:GetTeamByTypeAndID(team_type, team_ids)
  local team = {}
  if team_type == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    for _, team_id in pairs(team_ids) do
      team[team_id] = self:GetPlayerTeamConst(team_id)
    end
  else
    for _, team_id in pairs(team_ids) do
      team[team_id] = self:GetCurTeamData_Temp_Const(team_type, team_id)
    end
  end
  return team
end

function TeamContainer:GetAllTeamListConst()
  return _SP.SPUtil.MakeDeepConst(self.teamList)
end

function TeamContainer:GetTeamConst(index)
  local team = {}
  if self.ClientCharacterTeam.IsClientTeam then
    team = self:GetClientCharacterTeamData()
    return nil ~= team and _SP.DeepCopyTable(team, {}) or nil
  end
  if index == self.tempTeamIndex then
    team = self:GetCurTeamCharacter()
  else
    team = self.teamList[index]
  end
  if not team then
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(team)
end

function TeamContainer:GetActiveTeamConst()
  local team = self:GetCurTeam()
  if not team then
    return nil
  end
  return team
end

function TeamContainer:InitTempTeamData(team_type, team_src)
  self.CurTmpTeamType = team_type
  if not self.TempCharacterTeam[team_type] then
    self.TempCharacterTeam[team_type] = {}
  end
  for _, value in pairs(team_src) do
    if not self.TempCharacterTeam[team_type] then
      self.TempCharacterTeam[team_type] = {}
    end
    if not self.TempCharacterTeam[team_type][value] then
      self.TempCharacterTeam[team_type][value] = {}
    end
    local teamData = {
      characters = {},
      character_ids = {},
      name = "temp_team",
      team_type = team_type,
      team_src = value
    }
    for i = 1, self.maxTeamMember do
      if not teamData.characters[i] then
        teamData.characters[i] = 0
      end
      if not teamData.character_ids[i] then
        teamData.character_ids[i] = 0
      end
    end
    self.TempCharacterTeam[team_type][value] = teamData
  end
end

function TeamContainer:UpdateTempCharacterTeamData(team_type, curTeam)
  local teamData = {
    characters = {},
    character_ids = {},
    name = "temp_team",
    team_type = 0,
    team_src = 0
  }
  teamData.team_id = 0
  teamData.team_name = ""
  teamData.team_type = team_type or 0
  teamData.team_src = 0
  if curTeam then
    teamData.team_src = curTeam.team_src.src or 0
    teamData.team_id = curTeam.team_data.team_id or 0
    teamData.team_name = curTeam.team_data.team_name or ""
    if curTeam.team_data.member_data then
      for _, team in pairs(curTeam.team_data.member_data) do
        if team then
          if team.member_slot_id >= 1 and team.member_slot_id <= self.maxTeamMember then
            teamData.characters[team.member_slot_id] = team.inst_id
            teamData.character_ids[team.member_slot_id] = team.character_id
          else
            SP.Logger.Log("Warning: member_slot_id " .. team.member_slot_id .. " is out of bounds!")
          end
        end
      end
    end
  end
  for i = 1, self.maxTeamMember do
    if not teamData.characters[i] then
      teamData.characters[i] = 0
    end
    if not teamData.character_ids[i] then
      teamData.character_ids[i] = 0
    end
  end
  if not self.TempCharacterTeam[team_type] then
    self.TempCharacterTeam[team_type] = {}
  end
  if not self.TempCharacterTeam[team_type][teamData.team_src] then
    self.TempCharacterTeam[team_type][teamData.team_src] = {}
  end
  self.TempCharacterTeam[team_type][teamData.team_src] = teamData
end

function TeamContainer:GetCharacterTeam(index)
  local team = self:_getCharacterTeamByIndex(index)
  if not team then
    return nil
  end
  return {
    characters = _SP.CopyTable(team.characters, {}),
    character_ids = _SP.CopyTable(team.character_ids, {}),
    name = team.name or ""
  }
end

function TeamContainer:GetCharacterTeamRef(index)
  return self:_getCharacterTeamByIndex(index)
end

function TeamContainer:GetActiveCharacterTeam()
  return _SP.CopyTable(self:_getCharacterTeamByIndex(self.activeIndex), {})
end

function TeamContainer:GetCharacterTeamConst(index)
  local team = self:_getCharacterTeamByIndex(index)
  if not team then
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(team)
end

function TeamContainer:GetActiveCharacterTeamConst()
  local team = self:_getCharacterTeamByIndex(self.activeIndex)
  if not team then
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(team)
end

function TeamContainer:_getCharacterTeamByIndex(index)
  if index == self.tempTeamIndex then
    return self:GetCurTeamCharacter()
  else
    return self.teamList[index]
  end
end

function TeamContainer:InitCurTeam()
  local teamData = {
    characters = {},
    character_ids = {},
    name = "temp_team"
  }
  self.CurTeamData.team_type = -1
  self.CurTeamData.team_src = 0
  self.CurTeamData.team_src_ext = 0
  self.CurTeamData.using_member_slot = 0
  self.CurTeamData.team_data = teamData
  self.CurTeamData.attrib_data = {}
  self.CurTeamData.team_id = 0
  for i = 1, self.maxTeamMember do
    if not self.CurTeamData.team_data.characters[i] then
      self.CurTeamData.team_data.characters[i] = 0
    end
    if not self.CurTeamData.team_data.character_ids[i] then
      self.CurTeamData.team_data.character_ids[i] = 0
    end
  end
end

function TeamContainer:UpdateCurTeamData(TeamData)
  if TeamData then
    self:InitCurTeam()
    if TeamData.team_type ~= _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
      self.CurTeamData.team_type = TeamData.team_type or 0
      self.CurTeamData.team_src = TeamData.team_src.src or 0
      self.CurTeamData.team_src_ext = TeamData.team_src.src_ext or 0
      self.CurTeamData.using_member_slot = TeamData.using_member_slot or 0
      self.CurTeamData.team_id = TeamData.team_data.team_id or 0
      for i = 1, self.maxTeamMember do
        self.CurTeamData.team_data.characters[i] = 0
        self.CurTeamData.team_data.character_ids[i] = 0
      end
      local memberData = TeamData.team_data.member_data
      for _, char in pairs(memberData) do
        self.CurTeamData.team_data.characters[char.member_slot_id] = char.inst_id
        self.CurTeamData.team_data.character_ids[char.member_slot_id] = char.character_id
      end
      self.activeIndex = self.tempTeamIndex
      self:UpdateTempCharacterTeamData(TeamData.team_type, TeamData)
    else
      self.CurTeamData.team_type = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE
      self.activeIndex = TeamData.team_data.team_id or 1
      self.CurTeamData.team_src = self.activeIndex
      self:UpdateCurrentTeamData(TeamData)
    end
  end
end

function TeamContainer:UpdateCurrentTeamData(TeamData)
  if TeamData.team_type == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE and self.activeIndex ~= TeamData.team_data.team_id then
    return
  end
  self.CurTeamData.team_type = TeamData.team_type or 0
  self.CurTeamData.team_src = 0
  self.CurTeamData.using_member_slot = TeamData.using_member_slot or 0
  self.CurTeamData.team_id = TeamData.team_data.team_id or 0
  for i = 1, self.maxTeamMember do
    self.CurTeamData.team_data.characters[i] = 0
    self.CurTeamData.team_data.character_ids[i] = 0
  end
  local memberData = TeamData.team_data.member_data
  for _, char in pairs(memberData) do
    self.CurTeamData.team_data.characters[char.member_slot_id] = char.inst_id
    self.CurTeamData.team_data.character_ids[char.member_slot_id] = char.character_id
  end
end

function TeamContainer:UpdateTempTeamData(team_type, TeamData)
  if not team_type or team_type == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    return
  end
  for _, teamData in pairs(TeamData) do
    self:UpdateTempCharacterTeamData(team_type, teamData)
  end
end

function TeamContainer:GetCurTeamData()
  return self.CurTeamData
end

function TeamContainer:GetCurTeamCharacter()
  if not self.CurTeamData then
    return nil
  end
  if not self.CurTeamData.team_data then
    return nil
  end
  return self.CurTeamData.team_data
end

function TeamContainer:GetCurTeamDataRealId()
  return self.CurTeamData.team_id
end

function TeamContainer:GetCurTeamTemporaryLiquid()
  return self.CurTeamData.character_temporary_liquid or {}
end

function TeamContainer:GetCurTeamData_Temp(team_type, index)
  if not self.TempCharacterTeam[team_type] then
    return nil
  end
  if not self.TempCharacterTeam[team_type][index] then
    return nil
  end
  return self.TempCharacterTeam[team_type][index]
end

function TeamContainer:GetCurTeamData_Temp_Const(team_type, index)
  if not self.TempCharacterTeam[team_type] then
    return nil
  end
  if not self.TempCharacterTeam[team_type][index] then
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(self.TempCharacterTeam[team_type][index])
end

function TeamContainer:UpdateTempLiquidPool(character_temporary_liquid)
  local liquid = {}
  if character_temporary_liquid then
    for _, character_liquid in pairs(character_temporary_liquid) do
      liquid[#liquid + 1] = {
        chara_uid = character_liquid.chara_uid or 0,
        value = (character_liquid.value or 0) * 1.0E-4
      }
    end
  end
  self.CurTeamData.character_temporary_liquid = liquid
end

function TeamContainer:UpdateUsingMemberSlot(using_member_slot)
  self.CurTeamData.using_member_slot = using_member_slot
end

function TeamContainer:UpdateCurTeamDataOnSwitch(newTeamIndex, using_member_slot)
  self:InitCurTeam()
  self.CurTeamData.team_type = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE
  self.CurTeamData.team_src = newTeamIndex
  self.CurTeamData.using_member_slot = using_member_slot or 0
  self.CurTeamData.team_id = newTeamIndex
  local team = self.teamList[newTeamIndex]
  if team then
    for i = 1, self.maxTeamMember do
      self.CurTeamData.team_data.characters[i] = team.characters[i] or 0
      self.CurTeamData.team_data.character_ids[i] = team.character_ids[i] or 0
    end
  end
end

function TeamContainer:GetCurTeamData_Temp_Copy(team_type, index)
  if not self.TempCharacterTeam[team_type] then
    return nil
  end
  if not self.TempCharacterTeam[team_type][index] then
    return nil
  end
  return self.TempCharacterTeam[team_type][index] ~= nil and _SP.DeepCopyTable(self.TempCharacterTeam[team_type][index], {}) or nil
end

function TeamContainer:GetCurrentTeamData()
  local CurTeamData = {
    team_type = 0,
    team_src = 0,
    name = "",
    characters = {},
    character_ids = {}
  }
  CurTeamData.team_type = self.CurTeamData.team_type or 0
  CurTeamData.team_src = self.CurTeamData.team_src or 0
  CurTeamData.name = self.CurTeamData.team_data.name or ""
  CurTeamData.characters = self.CurTeamData.team_data.characters or {}
  CurTeamData.character_ids = self.CurTeamData.team_data.character_ids or {}
  local teamid = self.CurTeamData.team_id or 0
  if CurTeamData.team_type ~= _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    teamid = self.CurTeamData.team_src or 0
  else
    CurTeamData.team_src = teamid
  end
  local ret = {}
  ret[teamid] = CurTeamData
  return _SP.DeepCopyTable(ret, {})
end

function TeamContainer:GetCurrentTeamDataCopy()
  return _SP.DeepCopyTable(self.CurTeamData, {})
end

function TeamContainer:GetCurrentTeamType()
  if not self.CurTeamData then
    return 0
  end
  if not self.CurTeamData.team_type then
    return 0
  end
  return self.CurTeamData.team_type
end

function TeamContainer:GetCurrentTeamID()
  if not self.CurTeamData then
    return 0
  end
  if not self.CurTeamData.team_id then
    return 0
  end
  return self.CurTeamData.team_id
end

function TeamContainer:DeActiveClientCharacterTeam()
  self.ClientCharacterTeam.IsClientTeam = false
  self:SetActiveTeamIndex(self.ClientCharacterTeam.lastActiveIndex)
end

function TeamContainer:GetClientCharacterTeamData()
  return self.ClientCharacterTeam.TeamData.team_data
end

function TeamContainer:GetActiveClientCharacterTeam()
  return self.ClientCharacterTeam.IsClientTeam
end

function TeamContainer:ActiveClientCharacterTeam(characterID, roleIndex)
  self.ClientCharacterTeam.IsClientTeam = true
  self.ClientCharacterTeam.lastActiveIndex = self:GetActiveTeamIndex()
  self.ClientCharacterTeam.lastTeamData = self.CurTeamData
  self.ClientCharacterTeam.lastActiveRoleIndex = roleIndex
  if self.ClientCharacterTeam.TeamData and characterID then
    self.ClientCharacterTeam.TeamData.team_data.characters[1] = characterID
    self.ClientCharacterTeam.TeamData.team_data.character_ids[1] = characterID
  end
end

function TeamContainer:GetClientCharacterIndex()
  return self.ClientCharacterTeam.lastActiveRoleIndex
end

return TeamContainer
