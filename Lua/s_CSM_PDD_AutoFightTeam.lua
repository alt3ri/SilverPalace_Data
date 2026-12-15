local s_CSM_AF_AutoFightTeam = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEBUG_CHARACTER_GROUP_TABLE_NAME = "C_CharacterTmpGroupTable"
local DEBUG_MAX_TEAM_MEMBER = 4
local DEBUG_START_INST_ID = 100000
local DEBUG_CONSTELLATION_REASON = {
  None = "None",
  EmptyInput = "EmptyInputDefaultZero",
  InvalidInput = "InvalidInputDefaultZero",
  NoExactConfig = "NoExactConstellationDefaultZero"
}

local function ToNumber(value)
  if type(value) == "number" then
    return value
  end
  if type(value) == "string" then
    return tonumber(value)
  end
  return nil
end

local function ToDebugConstellation(value)
  local number = ToNumber(value)
  local constellation = nil ~= number and math.tointeger(number) or nil
  if nil == constellation or constellation < 0 then
    return nil
  end
  return constellation
end

local function NormalizeDebugConstellation(value)
  if nil == value or type(value) == "string" and nil ~= string.match(value, "^%s*$") then
    return 0, DEBUG_CONSTELLATION_REASON.EmptyInput
  end
  local constellation = ToDebugConstellation(value)
  if nil == constellation then
    return 0, DEBUG_CONSTELLATION_REASON.InvalidInput
  end
  return constellation, DEBUG_CONSTELLATION_REASON.None
end

function s_CSM_AF_AutoFightTeam:_AcquireDebugStartInstID(character_num)
  if self._debug_next_inst_id == nil or self._debug_next_inst_id < DEBUG_START_INST_ID then
    self._debug_next_inst_id = DEBUG_START_INST_ID
  end
  local start_inst_id = self._debug_next_inst_id
  self._debug_next_inst_id = self._debug_next_inst_id + (character_num or DEBUG_MAX_TEAM_MEMBER)
  return start_inst_id
end

function s_CSM_AF_AutoFightTeam:_UpdateDebugNextInstID(start_inst_id, character_num)
  if nil == start_inst_id or start_inst_id < DEBUG_START_INST_ID then
    return
  end
  local next_inst_id = start_inst_id + (character_num or DEBUG_MAX_TEAM_MEMBER)
  if nil == self._debug_next_inst_id or next_inst_id > self._debug_next_inst_id then
    self._debug_next_inst_id = next_inst_id
  end
end

function s_CSM_AF_AutoFightTeam:_GetTeamDataSystem()
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  return PDDModule and PDDModule:GetSubModuleSystem("TeamData") or nil
end

function s_CSM_AF_AutoFightTeam:_BuildCurrentAutoFightTeamSnapshot(TeamDataSystem)
  if nil == TeamDataSystem then
    return nil, nil, "TeamData is nil"
  end
  local current_inst_id_list = TeamDataSystem:GetCurrentTeamCharacterIDsConst()
  if nil == current_inst_id_list then
    return nil, nil, "Current team is nil"
  end
  local max_team_member = TeamDataSystem.MaxTeamMember or DEBUG_MAX_TEAM_MEMBER
  if max_team_member < DEBUG_MAX_TEAM_MEMBER then
    max_team_member = DEBUG_MAX_TEAM_MEMBER
  end
  local snapshot_list = {}
  local inst_id_list = {}
  for slot_index = 1, max_team_member do
    local inst_id = current_inst_id_list[slot_index] or 0
    inst_id_list[slot_index] = inst_id
    if 0 ~= inst_id then
      local character_data = self._character_data_map[inst_id]
      if nil == character_data or nil == character_data.tmp_character_id then
        return nil, nil, "Current team is not AutoFight team"
      end
      snapshot_list[#snapshot_list + 1] = {
        SlotIndex = slot_index,
        InstID = inst_id,
        TmpCharacterID = character_data.tmp_character_id,
        CharacterGroupID = character_data.character_id,
        MatchedLevel = character_data.level,
        DebugConstellationEnabled = self:IsDebugConstellationEnabled(inst_id)
      }
    end
  end
  if #snapshot_list <= 0 then
    return nil, nil, "Current AutoFight team is empty"
  end
  return snapshot_list, inst_id_list, nil
end

function s_CSM_AF_AutoFightTeam:OnConstruct()
  self._character_data_map = {}
  self._debug_constellation_inst_ids = {}
  self._debug_constellation_affixes = {}
  self._debug_next_inst_id = DEBUG_START_INST_ID
  local OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  if nil ~= OutsideAttribute then
    self.OutsideAttributeSystem = OutsideAttribute:GetSubModuleSystem("AutoFightCharacterOutsideAttribute")
  else
    _SP.Logger.LogError("s_CSM_AF_CharacterAutoFightTempData:OnConstruct: OutsideAttribute is nil")
  end
end

function s_CSM_AF_AutoFightTeam:OnInitialize()
end

function s_CSM_AF_AutoFightTeam:OnUnInitialize()
  _SP.SPUtil.ResetTable(self._character_data_map)
  _SP.SPUtil.ResetTable(self._debug_constellation_inst_ids)
  _SP.SPUtil.ResetTable(self._debug_constellation_affixes)
  self._debug_next_inst_id = DEBUG_START_INST_ID
end

function s_CSM_AF_AutoFightTeam:_BuildCharacterData(character_id, inst_id)
  local CharacterDataClass = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/CharacterData")
  return CharacterDataClass.New(character_id, inst_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.AutoFight)
end

function s_CSM_AF_AutoFightTeam:_SetupLevel(character_data, training_group_cfg, character_data_system)
  local level = training_group_cfg.Level or 1
  local CharacterDataClass = self.ParentSubModule.CharacterDataClass
  character_data.level = level
  character_data.break_level = CharacterDataClass.GetBreakLevelByCharacterLevel(level)
  local attribute_data_map = character_data_system:BuildCharacterLevelAttributeDataMap(character_data.character_id, level, character_data.break_level)
  if nil ~= attribute_data_map then
    character_data:SetAttributeDataMap(_SP.SPUtil.MakeDeepConst(attribute_data_map))
  end
end

function s_CSM_AF_AutoFightTeam:_GetCharacterTempDataSystem()
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  return PDDModule and PDDModule:GetSubModuleSystem("CharacterTempData") or nil
end

function s_CSM_AF_AutoFightTeam:_CanAssembleDebugTmpCharacter(tmp_character_id)
  tmp_character_id = ToNumber(tmp_character_id)
  if nil == tmp_character_id then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] invalid TmpCharacterID.")
    return false
  end
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  local TalentDataSystem = PDDModule and PDDModule:GetSubModuleSystem("TalentData")
  local MotiveDataSystem = PDDModule and PDDModule:GetSubModuleSystem("MotiveData")
  local EquipmentDataSystem = PDDModule and PDDModule:GetSubModuleSystem("EquipmentData")
  local ConstellationDataSystem = PDDModule and PDDModule:GetSubModuleSystem("ConstellationData")
  local OutsideAttributeSystem = OutsideAttribute and OutsideAttribute:GetSubModuleSystem("AutoFightCharacterOutsideAttribute")
  local CharacterDataSystem = PDDModule and PDDModule:GetSubModuleSystem("CharacterData")
  if not (PDDModule and TalentDataSystem and MotiveDataSystem and EquipmentDataSystem and ConstellationDataSystem and OutsideAttributeSystem) or not CharacterDataSystem then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] debug tmp character dependencies are not ready.")
    return false
  end
  local tmp_character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TmpCharacterTable, tmp_character_id)
  if not (tmp_character_cfg and tmp_character_cfg.CharacterID) or tmp_character_cfg.CharacterID <= 0 then
    _SP.Logger.LogWarn(string.format("[CharacterTmpTeamDebug] TmpCharacterID=%s has no valid C_TmpCharacterTable config.", tostring(tmp_character_id)))
    return false
  end
  return true
end

function s_CSM_AF_AutoFightTeam:_GetTableByTypeName(table_type_name)
  local table_type_config = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  local table_type = table_type_config and table_type_config[table_type_name]
  if nil == table_type then
    return nil
  end
  return _SP.DataManager:GetTable(table_type)
end

function s_CSM_AF_AutoFightTeam:_AddDebugCharacterCandidate(candidates_by_group, character_group_id, character_level, tmp_character_id, constellation, config_id)
  if nil == character_group_id or nil == tmp_character_id or tmp_character_id <= 0 then
    return
  end
  local candidate_constellation = nil == constellation and 0 or ToDebugConstellation(constellation)
  if nil == candidate_constellation then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] SkipInvalidConstellationConfig CharacterGroupID=%s Level=%s ConfigID=%s TmpCharacterID=%s Constellation=%s.", tostring(character_group_id), tostring(character_level), tostring(config_id), tostring(tmp_character_id), tostring(constellation))
    return
  end
  local candidate_list = candidates_by_group[character_group_id]
  if nil == candidate_list then
    candidate_list = {}
    candidates_by_group[character_group_id] = candidate_list
  end
  candidate_list[#candidate_list + 1] = {
    CharacterGroupID = character_group_id,
    CharacterLevel = character_level or 1,
    Constellation = candidate_constellation,
    ConfigID = config_id,
    TmpCharacterID = tmp_character_id
  }
end

function s_CSM_AF_AutoFightTeam:_CollectDebugCharacterCandidates()
  local candidates_by_group = {}
  local debug_group_table = self:_GetTableByTypeName(DEBUG_CHARACTER_GROUP_TABLE_NAME)
  if nil ~= debug_group_table then
    for _, row in pairs(debug_group_table) do
      self:_AddDebugCharacterCandidate(candidates_by_group, ToNumber(row.CharacterGroupID), ToNumber(row.CharacterLevel) or 1, ToNumber(row.TmpCharacterID), row.Constellation, row.ID)
    end
  end
  for _, candidate_list in pairs(candidates_by_group) do
    table.sort(candidate_list, function(a, b)
      if a.CharacterLevel == b.CharacterLevel then
        return a.TmpCharacterID < b.TmpCharacterID
      end
      return a.CharacterLevel < b.CharacterLevel
    end)
  end
  return candidates_by_group
end

function s_CSM_AF_AutoFightTeam:_ApplyDebugConstellationEffects(character_data, constellation_data_system, outside_attribute_system, outside_attribute_module)
  local inst_id = character_data.inst_id
  if not self:IsDebugConstellationEnabled(inst_id) then
    return
  end
  local character_id = character_data.character_id
  local constellation_level = math.max(0, math.min(constellation_data_system:GetCharacterConstellationLevel(inst_id), constellation_data_system:GetMaxConstellationLevel()))
  local constellation_table = constellation_data_system.P_ConstellationTable
  local character_constellation_info = constellation_data_system.CharacterConstellationInfo[character_id]
  local attribute_value_map = self.ParentSubModule:BorrowTempTable()
  local affix_id_list = {}
  local attribute_count = 0
  for point = 1, constellation_level do
    local point_id = character_constellation_info and character_constellation_info[point]
    local config = point_id and constellation_table and constellation_table[point_id]
    if nil == config then
      _SP.Logger.LogWarn("[CharacterTmpTeamDebug] ConstellationConfigMissing InstID=%s CharacterID=%s Level=%s Point=%s ConfigID=%s Table=P_ConstellationTable.", tostring(inst_id), tostring(character_id), tostring(constellation_level), tostring(point), tostring(point_id))
    else
      for _, affix_id in ipairs(config.AffixID or {}) do
        if type(affix_id) == "number" and affix_id > 0 and affix_id < math.huge and 0 == affix_id % 1 then
          affix_id_list[#affix_id_list + 1] = affix_id
        else
          _SP.Logger.LogWarn("[CharacterTmpTeamDebug] InvalidConstellationAffix InstID=%s CharacterID=%s Point=%s ConfigID=%s AffixID=%s.", tostring(inst_id), tostring(character_id), tostring(point), tostring(point_id), tostring(affix_id))
        end
      end
      for attr_index, attr_name in ipairs(config.AttributeType or {}) do
        local attr_enum = outside_attribute_module:GetAttributeEnum(attr_name)
        local attr_value = config.AttributeValue and config.AttributeValue[attr_index]
        if nil ~= attr_enum and type(attr_value) == "number" and attr_value == attr_value and attr_value ~= math.huge and attr_value ~= -math.huge then
          if nil == attribute_value_map[attr_enum] then
            attribute_count = attribute_count + 1
          end
          attribute_value_map[attr_enum] = (attribute_value_map[attr_enum] or 0) + attr_value
        else
          _SP.Logger.LogWarn("[CharacterTmpTeamDebug] InvalidConstellationAttribute InstID=%s CharacterID=%s Point=%s ConfigID=%s Attribute=%s Value=%s.", tostring(inst_id), tostring(character_id), tostring(point), tostring(point_id), tostring(attr_name), tostring(attr_value))
        end
      end
    end
  end
  self._debug_constellation_affixes[inst_id] = affix_id_list
  outside_attribute_system:SetLocalAttributeValueMap(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Constellation, attribute_count > 0 and attribute_value_map or nil)
  self.ParentSubModule:ReturnTempTable(attribute_value_map)
  _SP.Logger.LogWithGFrameNumber("[CharacterTmpTeamDebug] ConstellationEffectsPrepared TmpCharacterID=%s InstID=%s CharacterID=%s Level=%s AttributeCount=%s CachedAffixCount=%s SkillExtraLevel=Skipped", tostring(character_data.tmp_character_id), tostring(inst_id), tostring(character_id), tostring(constellation_level), tostring(attribute_count), tostring(#affix_id_list))
end

function s_CSM_AF_AutoFightTeam:InitializeFromAutoFightTeam(tmp_character_id, inst_id, enable_debug_constellation)
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  local TalentDataSystem = PDDModule and PDDModule:GetSubModuleSystem("TalentData")
  local MotiveDataSystem = PDDModule and PDDModule:GetSubModuleSystem("MotiveData")
  local EquipmentDataSystem = PDDModule and PDDModule:GetSubModuleSystem("EquipmentData")
  local ConstellationDataSystem = PDDModule and PDDModule:GetSubModuleSystem("ConstellationData")
  local OutsideAttributeSystem = OutsideAttribute and OutsideAttribute:GetSubModuleSystem("AutoFightCharacterOutsideAttribute")
  local CharacterDataSystem = PDDModule and PDDModule:GetSubModuleSystem("CharacterData")
  if not (PDDModule and TalentDataSystem and MotiveDataSystem and EquipmentDataSystem and ConstellationDataSystem and OutsideAttributeSystem) or not CharacterDataSystem then
    return nil
  end
  local tmp_character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TmpCharacterTable, tmp_character_id)
  if not (tmp_character_cfg and tmp_character_cfg.CharacterID) or tmp_character_cfg.CharacterID <= 0 then
    return nil
  end
  local character_data = self:_BuildCharacterData(tmp_character_cfg.CharacterID, inst_id)
  if not character_data then
    return nil
  end
  character_data.tmp_character_id = tmp_character_cfg.ID
  self._character_data_map[inst_id] = character_data
  self._debug_constellation_inst_ids[inst_id] = true == enable_debug_constellation or nil
  self._debug_constellation_affixes[inst_id] = nil
  local C_TmpTrainingGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpTrainingGroupTable)
  local training_group_cfg
  for _, row in pairs(C_TmpTrainingGroupTable or {}) do
    if row.GroupID == tmp_character_cfg.TrainingGroupID then
      training_group_cfg = row
      break
    end
  end
  if not training_group_cfg then
    return character_data:Const()
  end
  self:_SetupLevel(character_data, training_group_cfg, CharacterDataSystem)
  OutsideAttributeSystem:InitAttributeContainerFromLocalData(character_data, true)
  local constellation_info = PDDModule:BorrowTempTable()
  constellation_info.unique_id = inst_id
  constellation_info.points = PDDModule:BorrowTempTable()
  for i = 1, ConstellationDataSystem:GetMaxConstellationLevel() do
    if i <= (training_group_cfg.Constellation or 0) then
      constellation_info.points[i] = i
    else
      break
    end
  end
  ConstellationDataSystem:AddTempConstellationData(constellation_info)
  PDDModule:RecursiveReturnTempTable(constellation_info)
  local equip_info_map = PDDModule:BorrowTempTable()
  local out_skill_extra_level_map = PDDModule:BorrowTempTable()
  local C_TmpSubEquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpSubEquipmentTable)
  for i = 1, 4 do
    local key = "SubEquipmentID" .. tostring(i)
    local sub_equipment_data_id = training_group_cfg[key]
    if sub_equipment_data_id and sub_equipment_data_id > 0 then
      local sub_equipment_data_cfg = C_TmpSubEquipmentTable and C_TmpSubEquipmentTable[sub_equipment_data_id] or nil
      if nil == sub_equipment_data_cfg then
        _SP.Logger.LogCfgError("C_TmpSubEquipmentTable", sub_equipment_data_id, key, "s_CSM_AF_AutoFightTeam:InitializeFromAutoFightTeam: C_TmpSubEquipmentTable row not found by ID = %s, TrainingGroupID = %s", tostring(sub_equipment_data_id), tostring(training_group_cfg.ID))
      elseif not sub_equipment_data_cfg.EquipmentID or sub_equipment_data_cfg.EquipmentID <= 0 then
        _SP.Logger.LogCfgError("C_TmpSubEquipmentTable", sub_equipment_data_id, "EquipmentID", "s_CSM_AF_AutoFightTeam:InitializeFromAutoFightTeam: invalid EquipmentID = %s", tostring(sub_equipment_data_cfg.EquipmentID))
      else
        local equip_info = PDDModule:BorrowTempTable()
        equip_info.tid = sub_equipment_data_cfg.EquipmentID
        equip_info.owner_uid = inst_id
        equip_info.is_lock = false
        equip_info.refine_level_array = sub_equipment_data_cfg.RefineLevel and _SP.CopyTable(sub_equipment_data_cfg.RefineLevel, PDDModule:BorrowTempTable()) or nil
        equip_info_map[i] = equip_info
      end
    end
  end
  if training_group_cfg.MainEquipmentDataID and training_group_cfg.MainEquipmentDataID > 0 then
    local C_TmpMainEquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpMainEquipmentTable)
    local main_equip_data_cfg = C_TmpMainEquipmentTable and C_TmpMainEquipmentTable[training_group_cfg.MainEquipmentDataID] or nil
    if main_equip_data_cfg and main_equip_data_cfg.EquipmentID and main_equip_data_cfg.EquipmentID > 0 then
      local equip_info = PDDModule:BorrowTempTable()
      equip_info.tid = main_equip_data_cfg.EquipmentID
      equip_info.owner_uid = inst_id
      equip_info.is_lock = false
      equip_info.refine_level_array = main_equip_data_cfg.RefineLevel and _SP.CopyTable(main_equip_data_cfg.RefineLevel, PDDModule:BorrowTempTable()) or nil
      equip_info.enchant_data = PDDModule:BorrowTempTable()
      equip_info.enchant_data.slots = PDDModule:BorrowTempTable()
      local enchant_id_list = main_equip_data_cfg.EnchantID
      local enchant_level_list = main_equip_data_cfg.EnchantLevel
      local enchant_id_count = nil ~= enchant_id_list and #enchant_id_list or 0
      local enchant_level_count = nil ~= enchant_level_list and #enchant_level_list or 0
      if enchant_id_count ~= enchant_level_count then
        _SP.Logger.LogCfgError("C_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantLevel", "s_CSM_AF_AutoFightTeam:InitializeFromAutoFightTeam: EnchantID count = %s does not match EnchantLevel count = %s, missing levels use 0", tostring(enchant_id_count), tostring(enchant_level_count))
      end
      if enchant_id_count > 4 then
        _SP.Logger.LogCfgError("C_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantID", "s_CSM_AF_AutoFightTeam:InitializeFromAutoFightTeam: EnchantID count = %s exceeds four slots, extra entries ignored", tostring(enchant_id_count))
      end
      local used_enchant_id_map = PDDModule:BorrowTempTable()
      for slot_index = 1, 4 do
        local enchant_id = nil ~= enchant_id_list and enchant_id_list[slot_index] or 0
        local enchant_level = nil ~= enchant_level_list and enchant_level_list[slot_index] or 0
        if 0 == enchant_id and 0 ~= enchant_level then
          _SP.Logger.LogCfgError("C_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantLevel", "s_CSM_AF_AutoFightTeam:InitializeFromAutoFightTeam: slot %s has EnchantLevel = %s without EnchantID", tostring(slot_index), tostring(enchant_level))
          enchant_level = 0
        elseif 0 ~= enchant_id and used_enchant_id_map[enchant_id] then
          _SP.Logger.LogCfgError("C_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantID", "s_CSM_AF_AutoFightTeam:InitializeFromAutoFightTeam: duplicate EnchantID = %s at slot %s, slot skipped", tostring(enchant_id), tostring(slot_index))
          enchant_id = 0
          enchant_level = 0
        elseif 0 ~= enchant_id then
          used_enchant_id_map[enchant_id] = true
        end
        local slot_info = PDDModule:BorrowTempTable()
        slot_info.id = enchant_id
        slot_info.level = enchant_level
        equip_info.enchant_data.slots[slot_index] = slot_info
        if 0 ~= enchant_id then
          local enchant_cfg = EquipmentDataSystem:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
          if enchant_cfg and enchant_cfg.SkillType then
            local factor = 10000
            if enchant_cfg.UpgradeID then
              factor = EquipmentDataSystem:GetMainEquipmentEnchantLevelFactor(enchant_cfg.UpgradeID, enchant_level)
            end
            local skill_level_cfg = enchant_cfg.SkillLevel
            for index, skill_type in ipairs(enchant_cfg.SkillType) do
              local skill_level = math.floor((skill_level_cfg and skill_level_cfg[index] or 0) * factor * 1.0E-4)
              out_skill_extra_level_map[skill_type] = (out_skill_extra_level_map[skill_type] or 0) + skill_level
            end
          end
        end
      end
      PDDModule:ReturnTempTable(used_enchant_id_map)
      equip_info_map[5] = equip_info
    end
  end
  EquipmentDataSystem:AddTempCharacterEquipmentData(inst_id, equip_info_map)
  PDDModule:RecursiveReturnTempTable(equip_info_map)
  if training_group_cfg.MotiveDataID and training_group_cfg.MotiveDataID > 0 then
    local C_TmpMotiveTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpMotiveTable)
    local motive_data_cfg = C_TmpMotiveTable and C_TmpMotiveTable[training_group_cfg.MotiveDataID]
    if motive_data_cfg and motive_data_cfg.MotiveID and motive_data_cfg.MotiveID > 0 then
      local motive_info = PDDModule:BorrowTempTable()
      motive_info.motive_id = motive_data_cfg.MotiveID
      motive_info.owner = inst_id
      motive_info.level = motive_data_cfg.Level or 1
      motive_info.refine = motive_data_cfg.Refine or 1
      character_data.motive_uniq_id = MotiveDataSystem:AddTempMotiveData(motive_info)
      PDDModule:ReturnTempTable(motive_info)
    end
  end
  local character_talent_template_data = TalentDataSystem:GetCharacterTalentTemplateData(character_data.character_id)
  if character_talent_template_data then
    local talent_info = PDDModule:BorrowTempTable()
    talent_info.inst_id = inst_id
    talent_info.nodes = PDDModule:BorrowTempTable()
    local skill_node_map = PDDModule:BorrowTempTable()
    local C_TmpTalentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpTalentTable)
    if C_TmpTalentTable then
      for _, row in pairs(C_TmpTalentTable) do
        if row.DataID == training_group_cfg.TalentDataID and row.NodeID and row.Level and row.Level > 0 then
          local tpl = character_talent_template_data.SkillNodeTemplateMap[row.NodeID] or character_talent_template_data.AttributeNodeTemplateMap[row.NodeID]
          if tpl then
            local node_info = PDDModule:BorrowTempTable()
            node_info.node_id = row.NodeID
            node_info.level = row.Level
            node_info.extra_level = 0
            talent_info.nodes[#talent_info.nodes + 1] = node_info
            if character_talent_template_data.SkillNodeTemplateMap[row.NodeID] then
              skill_node_map[character_talent_template_data.SkillNodeTemplateMap[row.NodeID].SkillType] = node_info
            end
          end
        end
      end
    end
    ConstellationDataSystem:GetSkillExtraLevelFromConstellation(inst_id, out_skill_extra_level_map)
    for node_id, skill_node_template_data in pairs(character_talent_template_data.SkillNodeTemplateMap) do
      local extra_level = out_skill_extra_level_map[skill_node_template_data.SkillType]
      if extra_level and extra_level > 0 then
        local skill_node_info = skill_node_map[skill_node_template_data.SkillType]
        if not skill_node_info then
          skill_node_info = PDDModule:BorrowTempTable()
          skill_node_info.node_id = node_id
          skill_node_info.level = 0
          skill_node_info.extra_level = extra_level
          talent_info.nodes[#talent_info.nodes + 1] = skill_node_info
        else
          skill_node_info.extra_level = extra_level
        end
      end
    end
    TalentDataSystem:AddTempTalentData(inst_id, character_data.character_id, talent_info)
    PDDModule:ReturnTempTable(skill_node_map)
    PDDModule:RecursiveReturnTempTable(talent_info)
  end
  PDDModule:ReturnTempTable(out_skill_extra_level_map)
  OutsideAttributeSystem:FillFixedAttributeData(inst_id, character_data.Fixed_Attribute_Id, true)
  self:_ApplyDebugConstellationEffects(character_data, ConstellationDataSystem, OutsideAttributeSystem, OutsideAttribute)
  local Attr_Enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local OutsideAttributeSource = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource
  local final_max_hp = OutsideAttributeSystem:GetAttributeValue(inst_id, Attr_Enum.MAXHP)
  if final_max_hp > 0 then
    character_data.current_hp = final_max_hp
    OutsideAttributeSystem:SetLocalAttributeValue(inst_id, OutsideAttributeSource.Init, Attr_Enum.HP, final_max_hp)
  end
  local attribute_data_map = OutsideAttributeSystem:GetAttributeDataMap(inst_id)
  if nil ~= attribute_data_map then
    character_data:SetAttributeDataMap(attribute_data_map)
  end
  if CharacterDataSystem then
    CharacterDataSystem:AutoFightUpdateConstCharacterData(character_data)
  end
  if self:IsDebugConstellationEnabled(inst_id) then
    _SP.Logger.LogWithGFrameNumber("[CharacterTmpTeamDebug] ConstellationConfigReady TmpCharacterID=%s InstID=%s CharacterID=%s Constellation=%s EnabledParts=Attribute/Affix SkillExtraLevel=Skipped", tostring(tmp_character_id), tostring(inst_id), tostring(character_data.character_id), tostring(ConstellationDataSystem:GetCharacterConstellationLevel(inst_id)))
  end
  return character_data:Const()
end

function s_CSM_AF_AutoFightTeam:Assemble(tmp_character_id, inst_id, enable_debug_constellation)
  if type(tmp_character_id) ~= "number" or type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_AF_CharacterAutoFightTempData:Assemble: Invalid params tmp_character_id = %s, inst_id = %s", tostring(tmp_character_id), tostring(inst_id))
    return nil
  end
  return self:InitializeFromAutoFightTeam(tmp_character_id, inst_id, enable_debug_constellation)
end

function s_CSM_AF_AutoFightTeam:AssembleList(tmp_character_id_list, start_inst_id, enable_debug_constellation)
  local result = {}
  local inst_id = start_inst_id or 1
  for _, tmp_character_id in ipairs(tmp_character_id_list) do
    local character_data = self:Assemble(tmp_character_id, inst_id, enable_debug_constellation)
    if nil ~= character_data then
      result[#result + 1] = character_data
    end
    inst_id = inst_id + 1
  end
  return result
end

function s_CSM_AF_AutoFightTeam:AssembleTeamByID(team_id, start_inst_id)
  if type(team_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_AF_CharacterAutoFightTempData:AssembleTeamByID: Invalid team_id = %s", tostring(team_id))
    return {}
  end
  local C_AutoFightTeamTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AutoFightTeamTable)
  if nil == C_AutoFightTeamTable then
    _SP.Logger.LogCfgError("C_AutoFightTeamTable", nil, nil, "s_CSM_AF_CharacterAutoFightTempData:AssembleTeamByID: C_AutoFightTeamTable not found")
    return {}
  end
  local team_cfg
  for _, row in pairs(C_AutoFightTeamTable) do
    if row.TeamId == team_id then
      team_cfg = row
      break
    end
  end
  if nil == team_cfg then
    _SP.Logger.LogWarn("s_CSM_AF_CharacterAutoFightTempData:AssembleTeamByID: C_AutoFightTeamTable row not found by TeamId = %s", tostring(team_id))
    return {}
  end
  local team_mate_key_list = {
    "TeamMateOne",
    "TeamMateTwo",
    "TeamMateThree",
    "TeamMateFour"
  }
  local tmp_character_id_list = {}
  for _, key in ipairs(team_mate_key_list) do
    local mate_id = team_cfg[key]
    if nil ~= mate_id and mate_id > 0 then
      tmp_character_id_list[#tmp_character_id_list + 1] = mate_id
    end
  end
  return self:AssembleList(tmp_character_id_list, start_inst_id or 1)
end

function s_CSM_AF_AutoFightTeam:GetDebugCharacterList()
  local candidates_by_group = self:_CollectDebugCharacterCandidates()
  local result = {}
  for character_group_id, candidate_list in pairs(candidates_by_group) do
    local levels = {}
    local constellations = {}
    local tmp_character_ids = {}
    for index, candidate in ipairs(candidate_list) do
      levels[index] = candidate.CharacterLevel
      constellations[index] = candidate.Constellation
      tmp_character_ids[index] = candidate.TmpCharacterID
    end
    result[#result + 1] = {
      CharacterGroupID = character_group_id,
      CharacterID = character_group_id,
      DisplayName = string.format("CharacterGroup_%s", tostring(character_group_id)),
      MinLevel = levels[1],
      Levels = levels,
      Constellations = constellations,
      TmpCharacterIDs = tmp_character_ids
    }
  end
  table.sort(result, function(a, b)
    return a.CharacterGroupID < b.CharacterGroupID
  end)
  return result
end

function s_CSM_AF_AutoFightTeam:ResolveDebugTmpCharacterID(character_group_id, target_level, target_constellation)
  character_group_id = ToNumber(character_group_id)
  target_level = ToNumber(target_level)
  local constellation, fallback_reason = NormalizeDebugConstellation(target_constellation)
  if nil == character_group_id then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] invalid CharacterGroupID.")
    return nil, nil, nil
  end
  if fallback_reason == DEBUG_CONSTELLATION_REASON.InvalidInput then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] CharacterGroupID=%s invalid Constellation=%s, using 0.", tostring(character_group_id), tostring(target_constellation))
  end
  local candidates_by_group = self:_CollectDebugCharacterCandidates()
  local candidate_list = candidates_by_group[character_group_id]
  if nil == candidate_list or #candidate_list <= 0 then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] CharacterGroupID=%s has no tmp character config.", tostring(character_group_id))
    return nil, nil, nil
  end
  local matched_level = candidate_list[1].CharacterLevel
  if nil ~= target_level and target_level > 0 then
    local best_lower_level
    for _, candidate in ipairs(candidate_list) do
      if target_level >= candidate.CharacterLevel and (nil == best_lower_level or best_lower_level < candidate.CharacterLevel) then
        best_lower_level = candidate.CharacterLevel
      end
    end
    matched_level = best_lower_level or matched_level
  end
  local candidates_by_constellation = {}
  for _, candidate in ipairs(candidate_list) do
    if candidate.CharacterLevel == matched_level then
      local candidate_constellation = candidate.Constellation
      local existing_candidate = candidates_by_constellation[candidate_constellation]
      if nil ~= existing_candidate then
        _SP.Logger.LogWarn("[CharacterTmpTeamDebug] CharacterGroupID=%s MatchedLevel=%s Constellation=%s has duplicate configs: ConfigIDs=%s/%s TmpCharacterIDs=%s/%s.", tostring(character_group_id), tostring(matched_level), tostring(candidate_constellation), tostring(existing_candidate.ConfigID), tostring(candidate.ConfigID), tostring(existing_candidate.TmpCharacterID), tostring(candidate.TmpCharacterID))
        return nil, nil, nil
      end
      candidates_by_constellation[candidate_constellation] = candidate
    end
  end
  local selected_candidate = candidates_by_constellation[constellation]
  if nil == selected_candidate then
    selected_candidate = candidates_by_constellation[0]
    fallback_reason = DEBUG_CONSTELLATION_REASON.NoExactConfig
    if nil ~= selected_candidate then
      _SP.Logger.LogWarn("[CharacterTmpTeamDebug] CharacterGroupID=%s Level=%s MatchedLevel=%s RequestedConstellation=%s has no exact config, fallback to Constellation=0 ConfigID=%s TmpCharacterID=%s.", tostring(character_group_id), tostring(target_level), tostring(matched_level), tostring(target_constellation), tostring(selected_candidate.ConfigID), tostring(selected_candidate.TmpCharacterID))
    end
  end
  if nil == selected_candidate then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] CharacterGroupID=%s Level=%s MatchedLevel=%s RequestedConstellation=%s Constellation=%s cannot resolve TmpCharacterID: exact constellation and zero fallback configs are missing.", tostring(character_group_id), tostring(target_level), tostring(matched_level), tostring(target_constellation), tostring(constellation))
    return nil, nil, nil
  end
  return selected_candidate.TmpCharacterID, matched_level, selected_candidate, fallback_reason
end

function s_CSM_AF_AutoFightTeam:AssembleDebugTeam(selection_list, start_inst_id)
  local resolved_list = {}
  local tmp_character_id_list = {}
  if type(selection_list) ~= "table" then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] AssembleDebugTeam invalid selection_list.")
    return {}, resolved_list
  end
  for i, selection in ipairs(selection_list) do
    if i > DEBUG_MAX_TEAM_MEMBER then
      break
    end
    local character_group_id = ToNumber(selection.CharacterGroupID) or ToNumber(selection[1])
    local target_level = ToNumber(selection.Level) or ToNumber(selection.CharacterLevel) or ToNumber(selection[2])
    local target_constellation = selection.Constellation
    if nil == target_constellation then
      target_constellation = selection[3]
    end
    local tmp_character_id, matched_level, candidate, constellation_fallback_reason = self:ResolveDebugTmpCharacterID(character_group_id, target_level, target_constellation)
    if nil == tmp_character_id then
      return {}, resolved_list
    end
    tmp_character_id_list[#tmp_character_id_list + 1] = tmp_character_id
    resolved_list[#resolved_list + 1] = {
      CharacterGroupID = character_group_id,
      Level = target_level,
      MatchedLevel = matched_level,
      RequestedConstellation = target_constellation,
      Constellation = NormalizeDebugConstellation(target_constellation),
      MatchedConstellation = candidate.Constellation,
      ConstellationFallbackReason = constellation_fallback_reason,
      ConfigID = candidate.ConfigID,
      TmpCharacterID = tmp_character_id,
      InstID = 0
    }
  end
  if #tmp_character_id_list <= 0 then
    _SP.Logger.LogWarn("[CharacterTmpTeamDebug] AssembleDebugTeam empty selection.")
    return {}, resolved_list
  end
  for _, tmp_character_id in ipairs(tmp_character_id_list) do
    if not self:_CanAssembleDebugTmpCharacter(tmp_character_id) then
      return {}, resolved_list
    end
  end
  self:ClearAll()
  start_inst_id = start_inst_id or 1
  local character_data_list = self:AssembleList(tmp_character_id_list, start_inst_id, true)
  if #character_data_list ~= #tmp_character_id_list then
    _SP.Logger.LogWarn(string.format("[CharacterTmpTeamDebug] AssembleTeam failed, expected=%d actual=%d.", #tmp_character_id_list, #character_data_list))
    self:ClearAll()
    for _, resolved in ipairs(resolved_list) do
      resolved.InstID = 0
    end
    return {}, resolved_list
  end
  for i, character_data in ipairs(character_data_list) do
    if nil ~= resolved_list[i] then
      resolved_list[i].InstID = character_data.inst_id
    end
  end
  self:_UpdateDebugNextInstID(start_inst_id, DEBUG_MAX_TEAM_MEMBER)
  for _, resolved in ipairs(resolved_list) do
    _SP.Logger.LogWithGFrameNumber("[CharacterTmpTeamDebug] CharacterGroupID=%s Level=%s MatchedLevel=%s RequestedConstellation=%s Constellation=%s MatchedConstellation=%s ConstellationFallbackReason=%s ConfigID=%s TmpCharacterID=%s InstID=%s", tostring(resolved.CharacterGroupID), tostring(resolved.Level), tostring(resolved.MatchedLevel), tostring(resolved.RequestedConstellation), tostring(resolved.Constellation), tostring(resolved.MatchedConstellation), tostring(resolved.ConstellationFallbackReason), tostring(resolved.ConfigID), tostring(resolved.TmpCharacterID), tostring(resolved.InstID))
  end
  _SP.Logger.Log(string.format("[CharacterTmpTeamDebug] AssembleTeam Success Count=%d", #character_data_list))
  return character_data_list, resolved_list
end

function s_CSM_AF_AutoFightTeam:RecreateCurrentAutoFightTeamWithCurrentData(request_exit_team, write_team_data)
  if nil == write_team_data then
    write_team_data = true
  end
  local TeamDataSystem = self:_GetTeamDataSystem()
  if nil == TeamDataSystem then
    return false, "TeamData is nil", nil, nil
  end
  local snapshot_list, inst_id_list, error_msg = self:_BuildCurrentAutoFightTeamSnapshot(TeamDataSystem)
  if nil == snapshot_list then
    return false, error_msg, nil, nil
  end
  for _, snapshot in ipairs(snapshot_list) do
    if not self:_CanAssembleDebugTmpCharacter(snapshot.TmpCharacterID) then
      return false, "Current AutoFight character config is invalid", nil, nil
    end
  end
  local new_inst_id_list = {}
  for slot_index = 1, #inst_id_list do
    new_inst_id_list[slot_index] = 0
  end
  local start_inst_id = write_team_data and self:_AcquireDebugStartInstID(#inst_id_list) or nil
  self:ClearAll()
  for _, snapshot in ipairs(snapshot_list) do
    local new_inst_id = write_team_data and start_inst_id + snapshot.SlotIndex - 1 or snapshot.InstID
    local old_inst_id = snapshot.InstID
    local character_data = self:Assemble(snapshot.TmpCharacterID, new_inst_id, snapshot.DebugConstellationEnabled)
    if nil == character_data then
      return false, "Assemble AutoFight character failed", nil, nil
    end
    snapshot.OldInstID = old_inst_id
    snapshot.InstID = new_inst_id
    snapshot.CharacterGroupID = character_data.character_id
    snapshot.MatchedLevel = character_data.level
    new_inst_id_list[snapshot.SlotIndex] = new_inst_id
  end
  if write_team_data then
    local max_team_member = #new_inst_id_list
    if nil ~= TeamDataSystem.Debug_SetLocalTeamCharacterNum then
      TeamDataSystem:Debug_SetLocalTeamCharacterNum(max_team_member)
    end
    local team_index = TeamDataSystem:GetCurrentTeamID()
    if nil == team_index or team_index <= 0 then
      team_index = 1
    end
    local set_result = TeamDataSystem:SetTeamCharacterIDList(team_index, new_inst_id_list)
    if not set_result then
      return false, "Set current AutoFight team failed", nil, nil
    end
  end
  if false ~= request_exit_team then
    TeamDataSystem:OnRequestExitTeam()
  end
  return true, nil, snapshot_list, new_inst_id_list
end

function s_CSM_AF_AutoFightTeam:RecreateCurrentTeamWithCurrentData(request_exit_team, write_team_data)
  return self:RecreateCurrentAutoFightTeamWithCurrentData(request_exit_team, write_team_data)
end

function s_CSM_AF_AutoFightTeam:GetCharacterData(inst_id)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    return nil
  end
  return character_data:Const()
end

function s_CSM_AF_AutoFightTeam:RemoveCharacterData(inst_id)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    return
  end
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  local TalentDataSystem = PDDModule and PDDModule:GetSubModuleSystem("TalentData")
  local MotiveDataSystem = PDDModule and PDDModule:GetSubModuleSystem("MotiveData")
  local EquipmentDataSystem = PDDModule and PDDModule:GetSubModuleSystem("EquipmentData")
  local ConstellationDataSystem = PDDModule and PDDModule:GetSubModuleSystem("ConstellationData")
  local OutsideAttributeSystem = OutsideAttribute and OutsideAttribute:GetSubModuleSystem("AutoFightCharacterOutsideAttribute")
  if nil ~= TalentDataSystem then
    TalentDataSystem:RemoveTempTalentData(inst_id)
  end
  if nil ~= MotiveDataSystem and nil ~= character_data.motive_uniq_id then
    MotiveDataSystem:RemoveTempMotiveData(character_data.motive_uniq_id)
  end
  if nil ~= EquipmentDataSystem then
    EquipmentDataSystem:RemoveTempCharacterEquipmentData(inst_id)
  end
  if nil ~= ConstellationDataSystem then
    ConstellationDataSystem:RemoveTempConstellationData(inst_id)
  end
  if nil ~= OutsideAttributeSystem then
    OutsideAttributeSystem:RemoveAttributeContainer(inst_id)
  end
  self._debug_constellation_affixes[inst_id] = nil
  self._debug_constellation_inst_ids[inst_id] = nil
  self._character_data_map[inst_id] = nil
end

function s_CSM_AF_AutoFightTeam:ClearAll()
  local inst_id_list = {}
  for inst_id, _ in pairs(self._character_data_map) do
    inst_id_list[#inst_id_list + 1] = inst_id
  end
  for _, inst_id in ipairs(inst_id_list) do
    self:RemoveCharacterData(inst_id)
  end
end

function s_CSM_AF_AutoFightTeam:GetCharacterDataByTID(character_id, try)
  for _, character_data in pairs(self._character_data_map) do
    if character_data.character_id == character_id then
      return character_data:Const()
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterTempData:GetCharacterDataByTID: Character data not found by character id = %s", tostring(character_id))
  end
  return nil
end

function s_CSM_AF_AutoFightTeam:IsDebugConstellationEnabled(inst_id)
  return self._debug_constellation_inst_ids ~= nil and self._debug_constellation_inst_ids[inst_id] == true
end

function s_CSM_AF_AutoFightTeam:GetDebugConstellationAffixes(inst_id)
  if not self:IsDebugConstellationEnabled(inst_id) then
    return nil
  end
  return self._debug_constellation_affixes[inst_id]
end

function s_CSM_AF_AutoFightTeam:HasCharacterByInstID(inst_id)
  return self._character_data_map[inst_id] ~= nil
end

function s_CSM_AF_AutoFightTeam:GetCharacterDataMap()
  local character_data_map = {}
  for _, character_data in pairs(self._character_data_map) do
    character_data_map[character_data.inst_id] = character_data:Const()
  end
  return character_data_map
end

function s_CSM_AF_AutoFightTeam:GetSortedCharacterList(entry_type, team_index)
  local character_list = {}
  for _, character_data in pairs(self._character_data_map) do
    character_list[#character_list + 1] = character_data:Const()
  end
  return character_list
end

function s_CSM_AF_AutoFightTeam:GetInstIDByCharacterID(character_id, try)
  for _, character_data in pairs(self._character_data_map) do
    if character_data.character_id == character_id then
      return character_data.inst_id
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_AF_CharacterAutoFightTempData:GetInstIDByCharacterID: Character data not found by character id = %s", tostring(character_id))
  end
  return 0
end

return s_CSM_AF_AutoFightTeam
