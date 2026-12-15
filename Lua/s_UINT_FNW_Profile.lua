local s_UINT_FNW_Profile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_Profile:OnConstruct()
  self.ProfileQueryDelaySeconds = 0.5
  self.DisplayCharacterQueryDelaySeconds = 0.5
  self._PendingTimerList = {}
  self._ProfileDataMap = {}
  self._DisplayCharacterDataMap = {}
  self._CharacterGenerationCountMap = {}
  self._GeneratedCharacterInstID = 1000000
  self._UnlockedHeadIconList = {}
  self._UnlockedHeadFrameList = {}
  self._UnlockedTitleList = {}
  self._UnlockedDecorationList = {}
  self._UnlockedHeadIconMap = {}
  self._UnlockedHeadFrameMap = {}
  self._UnlockedTitleMap = {}
  self._UnlockedDecorationMap = {}
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_FULL_DATA_RSP.cmd, self, self.FakeResponse_Data)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_QUERY_RSP.cmd, self, self.FakeResponse_QueryProfile)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_QUERY_DISPLAY_CHARACTERS_RSP.cmd, self, self.FakeResponse_QueryDisplayCharacters)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_ICON_RSP.cmd, self, self.FakeResponse_ChangeHeadIcon)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_FRAME_RSP.cmd, self, self.FakeResponse_ChangeHeadFrame)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_TITLE_RSP.cmd, self, self.FakeResponse_ChangeTitle)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DECORATION_RSP.cmd, self, self.FakeResponse_ChangeDecoration)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_INTRODUCTION_RSP.cmd, self, self.FakeResponse_ChangeIntroduction)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DISPLAY_CHARACTERS_RSP.cmd, self, self.FakeResponse_ChangeDisplayCharacters)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_FULL_DATA_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_FULL_DATA_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_QUERY_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_QUERY_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_QUERY_DISPLAY_CHARACTERS_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_QUERY_DISPLAY_CHARACTERS_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_HEAD_ICON_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_ICON_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_HEAD_FRAME_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_FRAME_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_TITLE_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_TITLE_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_DECORATION_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DECORATION_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_INTRODUCTION_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_INTRODUCTION_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_DISPLAY_CHARACTERS_REQ.cmd, _SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DISPLAY_CHARACTERS_RSP.cmd)
  self._CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_UINT_FNW_Profile:OnInitializeNetworkData(waiting_list)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule ~= nil then
    self.TalentDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TalentData")
    self.ConstellationDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("ConstellationData")
  end
  local SocializationModule = self:GetOtherSubModule("Socialization")
  if nil ~= SocializationModule then
    self.ProfileSystem = SocializationModule:GetSubModuleSystem("Profile")
  end
  self:_BuildUnlockState()
  self:_EnsureLocalProfile()
  if nil ~= self.ProfileSystem then
    local callback = rawget(self.ProfileSystem, "_Response_Data")
    if type(callback) == "function" then
      self:FakeResponse_Data(self.ProfileSystem, callback)
    end
  end
end

function s_UINT_FNW_Profile:OnInitialize()
end

function s_UINT_FNW_Profile:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_FULL_DATA_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_QUERY_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_QUERY_DISPLAY_CHARACTERS_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_ICON_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_FRAME_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_TITLE_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DECORATION_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_INTRODUCTION_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DISPLAY_CHARACTERS_RSP.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_FULL_DATA_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_QUERY_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_QUERY_DISPLAY_CHARACTERS_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_HEAD_ICON_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_HEAD_FRAME_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_TITLE_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_DECORATION_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_INTRODUCTION_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_DISPLAY_CHARACTERS_REQ.cmd)
  if self._CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._CoreTickHandle)
    self._CoreTickHandle = nil
  end
  for _, timer_entry in ipairs(self._PendingTimerList) do
    timer_entry.timer:Reset()
    timer_entry.timer:UnBind()
  end
  self._PendingTimerList = {}
end

function s_UINT_FNW_Profile:OnCoreTick(delta_time)
  for index = #self._PendingTimerList, 1, -1 do
    local timer_entry = self._PendingTimerList[index]
    if timer_entry.timer:TickEvent(delta_time) then
      timer_entry.timer:UnBind()
      table.remove(self._PendingTimerList, index)
    end
  end
end

function s_UINT_FNW_Profile:_ScheduleResponse(delay_seconds, lua_obj, callback, msg)
  local timer_entry = {
    timer = _SP.DeclarationUtil.LuaTimerEvent(),
    lua_obj = lua_obj,
    callback = callback,
    msg = msg
  }
  timer_entry.timer:Bind(self, self._OnResponseTimer, timer_entry)
  timer_entry.timer:Start(false, delay_seconds)
  self._PendingTimerList[#self._PendingTimerList + 1] = timer_entry
end

function s_UINT_FNW_Profile:_OnResponseTimer(timer_entry)
  self.ParentSubModule:Call(timer_entry.lua_obj, timer_entry.callback, timer_entry.msg)
end

function s_UINT_FNW_Profile:_CollectTableIDList(table_name)
  local id_list = {}
  local table_type = _SP.DataManager.DBConfig.TableType[table_name]
  local config_table = nil ~= table_type and _SP.DataManager:GetTable(table_type) or nil
  if nil ~= config_table then
    for table_key, row in pairs(config_table) do
      id_list[#id_list + 1] = row.ID or table_key
    end
  end
  return id_list
end

function s_UINT_FNW_Profile:_BuildUnlockState()
  self._UnlockedHeadIconList = self:_CollectTableIDList("P_HeadIconTable")
  self._UnlockedHeadFrameList = self:_CollectTableIDList("P_HeadFrameTable")
  self._UnlockedTitleList = self:_CollectTableIDList("P_TitleTable")
  self._UnlockedDecorationList = self:_CollectTableIDList("P_ProfileDecorationTable")
  for _, id in ipairs(self._UnlockedHeadIconList) do
    self._UnlockedHeadIconMap[id] = true
  end
  for _, id in ipairs(self._UnlockedHeadFrameList) do
    self._UnlockedHeadFrameMap[id] = true
  end
  for _, id in ipairs(self._UnlockedTitleList) do
    self._UnlockedTitleMap[id] = true
  end
  for _, id in ipairs(self._UnlockedDecorationList) do
    self._UnlockedDecorationMap[id] = true
  end
end

function s_UINT_FNW_Profile:_RandomGender()
  if 1 == math.random(0, 1) then
    return _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  end
  return _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
end

function s_UINT_FNW_Profile:_GetLocalOrRandomGender()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  local Gender = nil ~= PlayerInfo and PlayerInfo.gender or nil
  local EnmGender = _SP.MsgEnum.EnmGender
  if type(Gender) == "number" and Gender > EnmGender.ENM_GENDER_INVALID and Gender < EnmGender.ENM_GENDER_MAX then
    return Gender
  end
  return self:_RandomGender()
end

function s_UINT_FNW_Profile:_RandomListValue(value_list, default_value)
  if nil == value_list or 0 == #value_list then
    return default_value
  end
  return value_list[math.random(1, #value_list)]
end

function s_UINT_FNW_Profile:_BuildBriefDisplayCharacterData(display_character_data)
  local character_data = display_character_data.character_data
  local points = display_character_data.constellation_data ~= nil and display_character_data.constellation_data.points or {}
  local constellation = 0
  for index = #points, 1, -1 do
    if 0 ~= points[index] then
      constellation = index
      break
    end
  end
  return {
    inst_id = character_data.inst_id,
    character_id = character_data.character_id,
    level = character_data.level,
    constellation = constellation,
    skin_id = 0
  }
end

function s_UINT_FNW_Profile:_BuildTalentProtocolData(inst_id)
  local protocol_data = {
    inst_id = inst_id,
    nodes = {}
  }
  if self.TalentDataSystem == nil then
    return protocol_data
  end
  local getter = rawget(self.TalentDataSystem, "_GetCharacterTalentData")
  local talent_data = type(getter) == "function" and getter(self.TalentDataSystem, inst_id, true) or nil
  if nil == talent_data then
    return protocol_data
  end
  for _, node_data in pairs(talent_data.SkillNodeMap) do
    protocol_data.nodes[#protocol_data.nodes + 1] = {
      node_id = node_data.ID,
      level = node_data.Level,
      extra_level = node_data.ExtraLevel
    }
  end
  for _, node_data in pairs(talent_data.AttributeNodeMap) do
    protocol_data.nodes[#protocol_data.nodes + 1] = {
      node_id = node_data.ID,
      level = node_data.Level,
      extra_level = node_data.ExtraLevel
    }
  end
  return protocol_data
end

function s_UINT_FNW_Profile:_BuildMotiveProtocolData(inst_id)
  local motive_data = self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:GetCharacterMotiveData(inst_id) or nil
  if nil == motive_data then
    return nil
  end
  return {
    motive_uniq_id = motive_data.UniqueID,
    claim_time = motive_data.GainTimestamp,
    level = motive_data.Level,
    refine = motive_data.Refine,
    lock_state = motive_data.LockState,
    exp = motive_data.Exp,
    break_level = motive_data.Break
  }
end

function s_UINT_FNW_Profile:_BuildEquipmentProtocolDataList(inst_id)
  local protocol_data_list = {}
  local character_equipment_data = self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:GetCharacterEquipmentData(inst_id) or nil
  if nil == character_equipment_data then
    return protocol_data_list
  end
  for _, equipment_data in pairs(character_equipment_data.EquipmentDataMap) do
    local enchant_data
    if equipment_data.IsMainEquipment then
      enchant_data = {
        slots = {},
        id_candidate = equipment_data.EnchantIDCandidate or 0,
        total_count = equipment_data.TotalEnchantCount or 0
      }
      for slot_index = 1, 4 do
        enchant_data.slots[slot_index] = {
          id = equipment_data:GetEnchantID(slot_index),
          level = equipment_data:GetEnchantLevel(slot_index)
        }
      end
    end
    protocol_data_list[#protocol_data_list + 1] = {
      tid = equipment_data.TID,
      uid = equipment_data.UID,
      owner_uid = equipment_data.OwnerUID,
      is_lock = equipment_data.LockState,
      refine_level_array = equipment_data.RefineLevels,
      enchant_data = enchant_data
    }
  end
  return protocol_data_list
end

function s_UINT_FNW_Profile:_BuildLocalDisplayCharacterData(character_data)
  local points = {}
  if self.ConstellationDataSystem ~= nil and nil ~= self.ConstellationDataSystem.ConstellationData then
    points = _SP.DeepCopyTable(self.ConstellationDataSystem.ConstellationData[character_data.inst_id] or {}, {})
  end
  return {
    character_data = {
      inst_id = character_data.inst_id,
      character_id = character_data.character_id,
      level = character_data.level,
      exp = character_data.exp,
      break_level = character_data.break_level,
      motive_uniq_id = character_data.motive_uniq_id
    },
    talent_data = self:_BuildTalentProtocolData(character_data.inst_id),
    motive_data = self:_BuildMotiveProtocolData(character_data.inst_id),
    equip_data_list = self:_BuildEquipmentProtocolDataList(character_data.inst_id),
    constellation_data = {
      unique_id = character_data.inst_id,
      points = points
    }
  }
end

function s_UINT_FNW_Profile:_EnsureLocalProfile()
  local uid = _SP.NetWork:GetPlayerUID()
  local display_character_data_map = {}
  local display_character_list = {}
  local count_limit = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_ProfileConstConfig, "DisplayCharacterCountLimit")) or 3
  local character_data_map = self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:GetCharacterDataMap() or nil
  if nil ~= character_data_map then
    for _, character_data in pairs(character_data_map) do
      local display_character_data = self:_BuildLocalDisplayCharacterData(character_data)
      display_character_data_map[character_data.inst_id] = display_character_data
      if count_limit > #display_character_list then
        display_character_list[#display_character_list + 1] = self:_BuildBriefDisplayCharacterData(display_character_data)
      end
    end
  end
  self._DisplayCharacterDataMap[uid] = display_character_data_map
  self._ProfileDataMap[uid] = {
    uid = uid,
    name = _SP.NetWork:GetMainRoleName() or "Munin",
    name_code = 1,
    level = _SP.NetWork:GetPlayerTeamLevel() or 1,
    head_icon_id = self:_RandomListValue(self._UnlockedHeadIconList, 0),
    head_frame_id = self:_RandomListValue(self._UnlockedHeadFrameList, 0),
    title_id = self:_RandomListValue(self._UnlockedTitleList, 0),
    decoration_id = self:_RandomListValue(self._UnlockedDecorationList, 0),
    gender = self:_GetLocalOrRandomGender(),
    introduction = "Introduction: local player",
    display_character_list = display_character_list,
    show_game_progress = true,
    world_level = _SP.NetWork:GetWorldLevelMax() or 0,
    character_unlock_count = nil ~= character_data_map and _SP.CountOfTableValue(character_data_map) or 0,
    motive_unlock_count = 0,
    intel_center_level = math.random(1, 10),
    realty_level = math.random(1, 10),
    achievement_low_count = math.random(0, 100),
    achievement_middle_count = math.random(0, 50),
    achievement_high_count = math.random(0, 20)
  }
end

function s_UINT_FNW_Profile:_GetValidCharacterRowList()
  local row_list = {}
  local character_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  if nil ~= character_table then
    for _, row in pairs(character_table) do
      local client_row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, row.ID)
      if nil ~= client_row then
        row_list[#row_list + 1] = row
      end
    end
  end
  return row_list
end

function s_UINT_FNW_Profile:_BuildOrdinal(value)
  local suffix = "th"
  local mod100 = value % 100
  if mod100 < 11 or mod100 > 13 then
    local mod10 = value % 10
    if 1 == mod10 then
      suffix = "st"
    elseif 2 == mod10 then
      suffix = "nd"
    elseif 3 == mod10 then
      suffix = "rd"
    end
  end
  return string.format("%d%s", value, suffix)
end

function s_UINT_FNW_Profile:_GetCharacterName(character_id)
  local client_row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, character_id)
  if nil == client_row then
    return string.format("Character_%s", tostring(character_id))
  end
  return tostring(_SP.MultiLanguageManager:GetLanguageTransData(client_row.Name))
end

function s_UINT_FNW_Profile:_GetCharacterHeadIconID(character_row)
  for _, item_id in ipairs(character_row.UnlockGainItems or {}) do
    local head_icon_config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadIconTable, item_id)
    if nil ~= head_icon_config then
      return item_id
    end
  end
  return self:_RandomListValue(self._UnlockedHeadIconList, 0)
end

function s_UINT_FNW_Profile:_BuildGeneratedConstellationData(character_id, inst_id)
  local points = {}
  local active_count = math.random(0, 6)
  local constellation_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ConstellationTable)
  if nil ~= constellation_table then
    for _, row in pairs(constellation_table) do
      if row.CharacterID == character_id and nil ~= row.Point then
        points[row.Point] = active_count >= row.Point and row.ID or 0
      end
    end
  end
  return {unique_id = inst_id, points = points}
end

function s_UINT_FNW_Profile:_BuildGeneratedDisplayCharacterData(character_row)
  self._GeneratedCharacterInstID = self._GeneratedCharacterInstID + 1
  local inst_id = self._GeneratedCharacterInstID
  return {
    character_data = {
      inst_id = inst_id,
      character_id = character_row.ID,
      level = math.random(1, 80),
      exp = 0,
      break_level = math.random(0, 6),
      motive_uniq_id = 0
    },
    talent_data = {
      inst_id = inst_id,
      nodes = {}
    },
    motive_data = nil,
    equip_data_list = {},
    constellation_data = self:_BuildGeneratedConstellationData(character_row.ID, inst_id)
  }
end

function s_UINT_FNW_Profile:_GenerateProfile(uid)
  local character_row_list = self:_GetValidCharacterRowList()
  if 0 == #character_row_list then
    return nil
  end
  local base_character_row = character_row_list[math.random(1, #character_row_list)]
  local generation = (self._CharacterGenerationCountMap[base_character_row.ID] or 0) + 1
  self._CharacterGenerationCountMap[base_character_row.ID] = generation
  local name = self:_GetCharacterName(base_character_row.ID)
  local display_character_data_map = {}
  for _, character_row in ipairs(character_row_list) do
    local display_character_data = self:_BuildGeneratedDisplayCharacterData(character_row)
    display_character_data_map[display_character_data.character_data.inst_id] = display_character_data
  end
  local display_character_list = {}
  local count_limit = math.min(tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_ProfileConstConfig, "DisplayCharacterCountLimit")) or 3, #character_row_list)
  local start_index = math.random(1, #character_row_list)
  for offset = 0, count_limit - 1 do
    local character_row = character_row_list[(start_index + offset - 1) % #character_row_list + 1]
    for _, display_character_data in pairs(display_character_data_map) do
      if display_character_data.character_data.character_id == character_row.ID then
        display_character_list[#display_character_list + 1] = self:_BuildBriefDisplayCharacterData(display_character_data)
        break
      end
    end
  end
  self._DisplayCharacterDataMap[uid] = display_character_data_map
  local profile_data = {
    uid = uid,
    name = name,
    name_code = generation,
    level = math.random(1, 80),
    head_icon_id = self:_GetCharacterHeadIconID(base_character_row),
    head_frame_id = self:_RandomListValue(self._UnlockedHeadFrameList, 0),
    title_id = self:_RandomListValue(self._UnlockedTitleList, 0),
    decoration_id = self:_RandomListValue(self._UnlockedDecorationList, 0),
    gender = self:_RandomGender(),
    introduction = string.format("Introduction: %s generation based on %s(%s)", self:_BuildOrdinal(generation), name, tostring(base_character_row.ID)),
    display_character_list = display_character_list,
    show_game_progress = 1 == math.random(0, 1),
    world_level = math.random(0, 7),
    character_unlock_count = math.random(1, #character_row_list),
    motive_unlock_count = math.random(0, #character_row_list),
    intel_center_level = math.random(1, 10),
    realty_level = math.random(1, 10),
    achievement_low_count = math.random(0, 100),
    achievement_middle_count = math.random(0, 50),
    achievement_high_count = math.random(0, 20),
    profile_visibility = 0
  }
  local VisibilityMap = self.ParentSubModule.SubModuleConfig.MockProfileVisibilityMap
  if nil ~= VisibilityMap then
    local Item = VisibilityMap[uid]
    if nil ~= Item then
      profile_data.name = Item.Name
      profile_data.profile_visibility = Item.ProfileVisibility
    end
  end
  self._ProfileDataMap[uid] = profile_data
  return profile_data
end

function s_UINT_FNW_Profile:_GetOrGenerateProfile(uid)
  local profile_data = self._ProfileDataMap[uid]
  if nil == profile_data and 0 ~= uid then
    profile_data = self:_GenerateProfile(uid)
  end
  return profile_data
end

function s_UINT_FNW_Profile:_AppendUnlockedID(id, id_list, id_map)
  if type(id) ~= "number" or id_map[id] then
    return false
  end
  id_map[id] = true
  id_list[#id_list + 1] = id
  return true
end

function s_UINT_FNW_Profile:FakeResponse_Data(lua_obj, callback, body)
  local uid = _SP.NetWork:GetPlayerUID()
  local profile_data = self:_GetOrGenerateProfile(uid)
  self.ParentSubModule:Call(lua_obj, callback, {
    result = nil ~= profile_data and 0 or -1,
    profile_data = profile_data,
    unlocked_head_icon_list = self._UnlockedHeadIconList,
    unlocked_head_frame_list = self._UnlockedHeadFrameList,
    unlocked_title_list = self._UnlockedTitleList,
    unlocked_decoration_list = self._UnlockedDecorationList
  })
end

function s_UINT_FNW_Profile:FakeResponse_QueryProfile(lua_obj, callback, body)
  if nil == body or type(body.uid_list) ~= "table" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local msg = {
    result = 0,
    query_result_list = {}
  }
  for _, uid in ipairs(body.uid_list) do
    local profile_data = self:_GetOrGenerateProfile(uid)
    msg.query_result_list[#msg.query_result_list + 1] = {
      result = nil ~= profile_data and 0 or -1,
      profile_data = profile_data or {uid = uid}
    }
  end
  self:_ScheduleResponse(self.ProfileQueryDelaySeconds, lua_obj, callback, msg)
end

function s_UINT_FNW_Profile:FakeResponse_QueryDisplayCharacters(lua_obj, callback, body)
  if nil == body or type(body.uid) ~= "number" or type(body.display_character_id_list) ~= "table" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self:_GetOrGenerateProfile(body.uid)
  local display_character_data_map = self._DisplayCharacterDataMap[body.uid] or {}
  local msg = {
    result = 0,
    uid = body.uid,
    query_result_list = {}
  }
  for _, inst_id in ipairs(body.display_character_id_list) do
    local display_character_data = display_character_data_map[inst_id]
    msg.query_result_list[#msg.query_result_list + 1] = {
      result = nil ~= display_character_data and 0 or -1,
      display_character_data = display_character_data or {
        character_data = {inst_id = inst_id}
      }
    }
  end
  self:_ScheduleResponse(self.DisplayCharacterQueryDelaySeconds, lua_obj, callback, msg)
end

function s_UINT_FNW_Profile:FakeResponse_ChangeHeadIcon(lua_obj, callback, body)
  local profile_data = self._ProfileDataMap[_SP.NetWork:GetPlayerUID()]
  if nil == profile_data or nil == body or not self._UnlockedHeadIconMap[body.head_icon_id] then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  profile_data.head_icon_id = body.head_icon_id
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    head_icon_id = body.head_icon_id
  })
end

function s_UINT_FNW_Profile:FakeResponse_ChangeHeadFrame(lua_obj, callback, body)
  local profile_data = self._ProfileDataMap[_SP.NetWork:GetPlayerUID()]
  if nil == profile_data or nil == body or not self._UnlockedHeadFrameMap[body.head_frame_id] then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  profile_data.head_frame_id = body.head_frame_id
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    head_frame_id = body.head_frame_id
  })
end

function s_UINT_FNW_Profile:FakeResponse_ChangeTitle(lua_obj, callback, body)
  local profile_data = self._ProfileDataMap[_SP.NetWork:GetPlayerUID()]
  if nil == profile_data or nil == body or 0 ~= body.title_id and not self._UnlockedTitleMap[body.title_id] then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  profile_data.title_id = body.title_id
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    title_id = body.title_id
  })
end

function s_UINT_FNW_Profile:FakeResponse_ChangeDecoration(lua_obj, callback, body)
  local profile_data = self._ProfileDataMap[_SP.NetWork:GetPlayerUID()]
  if nil == profile_data or nil == body or not self._UnlockedDecorationMap[body.decoration_id] then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  profile_data.decoration_id = body.decoration_id
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    decoration_id = body.decoration_id
  })
end

function s_UINT_FNW_Profile:FakeResponse_ChangeIntroduction(lua_obj, callback, body)
  local profile_data = self._ProfileDataMap[_SP.NetWork:GetPlayerUID()]
  if nil == profile_data or nil == body or type(body.introduction) ~= "string" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  profile_data.introduction = body.introduction
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    introduction = body.introduction
  })
end

function s_UINT_FNW_Profile:FakeResponse_ChangeDisplayCharacters(lua_obj, callback, body)
  local uid = _SP.NetWork:GetPlayerUID()
  local profile_data = self._ProfileDataMap[uid]
  local display_character_data_map = self._DisplayCharacterDataMap[uid]
  if nil == profile_data or nil == display_character_data_map or nil == body or type(body.display_character_id_list) ~= "table" then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local display_character_list = {}
  for _, inst_id in ipairs(body.display_character_id_list) do
    local display_character_data = display_character_data_map[inst_id]
    if nil == display_character_data then
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    display_character_list[#display_character_list + 1] = self:_BuildBriefDisplayCharacterData(display_character_data)
  end
  profile_data.display_character_list = display_character_list
  self.ParentSubModule:Call(lua_obj, callback, {result = 0, display_character_list = display_character_list})
end

function s_UINT_FNW_Profile:UnlockHeadIcon(id_list)
  local notify_id_list = {}
  local visited_id_map = {}
  for _, id in ipairs(id_list or {}) do
    if type(id) == "number" and not visited_id_map[id] then
      visited_id_map[id] = true
      self:_AppendUnlockedID(id, self._UnlockedHeadIconList, self._UnlockedHeadIconMap)
      notify_id_list[#notify_id_list + 1] = id
    end
  end
  if #notify_id_list > 0 then
    self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_PROFILE_HEAD_ICON_UNLOCK_NTF, {unlocked_head_icon_list = notify_id_list})
  end
  return #notify_id_list > 0
end

function s_UINT_FNW_Profile:UnlockHeadFrame(id_list)
  local notify_id_list = {}
  local visited_id_map = {}
  for _, id in ipairs(id_list or {}) do
    if type(id) == "number" and not visited_id_map[id] then
      visited_id_map[id] = true
      self:_AppendUnlockedID(id, self._UnlockedHeadFrameList, self._UnlockedHeadFrameMap)
      notify_id_list[#notify_id_list + 1] = id
    end
  end
  if #notify_id_list > 0 then
    self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_PROFILE_HEAD_FRAME_UNLOCK_NTF, {unlocked_head_frame_list = notify_id_list})
  end
  return #notify_id_list > 0
end

function s_UINT_FNW_Profile:UnlockTitle(id_list)
  local notify_id_list = {}
  local visited_id_map = {}
  for _, id in ipairs(id_list or {}) do
    if type(id) == "number" and not visited_id_map[id] then
      visited_id_map[id] = true
      self:_AppendUnlockedID(id, self._UnlockedTitleList, self._UnlockedTitleMap)
      notify_id_list[#notify_id_list + 1] = id
    end
  end
  if #notify_id_list > 0 then
    self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_PROFILE_TITLE_UNLOCK_NTF, {unlocked_title_list = notify_id_list})
  end
  return #notify_id_list > 0
end

function s_UINT_FNW_Profile:UnlockDecoration(id_list)
  local notify_id_list = {}
  local visited_id_map = {}
  for _, id in ipairs(id_list or {}) do
    if type(id) == "number" and not visited_id_map[id] then
      visited_id_map[id] = true
      self:_AppendUnlockedID(id, self._UnlockedDecorationList, self._UnlockedDecorationMap)
      notify_id_list[#notify_id_list + 1] = id
    end
  end
  if #notify_id_list > 0 then
    self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_PROFILE_DECORATION_UNLOCK_NTF, {unlocked_decoration_list = notify_id_list})
  end
  return #notify_id_list > 0
end

return s_UINT_FNW_Profile
