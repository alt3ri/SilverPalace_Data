local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local s_CSM_PDD_CharacterTempData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_CharacterTempData:OnConstruct()
  self.CharacterDataSystem = self:GetSubModuleOtherSystem("CharacterData")
  self.TalentDataSystem = self:GetSubModuleOtherSystem("TalentData")
  self.MotiveDataSystem = self:GetSubModuleOtherSystem("MotiveData")
  self.EquipmentDataSystem = self:GetSubModuleOtherSystem("EquipmentData")
  self.ConstellationDataSystem = self:GetSubModuleOtherSystem("ConstellationData")
  local OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  if nil ~= OutsideAttribute then
    self.OutsideAttributeSystem = OutsideAttribute:GetSubModuleSystem("TempCharacterOutsideAttribute")
    self.OutsideAttributeSystem:RegisterAttributeChangedDelegate(self, self._OnAttributeChanged)
  else
    _SP.Logger.LogError("s_CSM_PDD_CharacterTempData:OnConstruct: OutsideAttribute is nil")
  end
  self._character_data_map = {}
  self._data_full_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TMP_CHARACTER_LIST_RSP.cmd, self, self._Response_Data)
  self._data_add_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TMP_CHARACTER_ADD_NTF.cmd, self, self._Notify_Add)
  self._data_remove_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TMP_CHARACTER_DEL_NTF.cmd, self, self._Notify_Remove)
  self._attribute_changed_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TMP_CHARACTER_ATTR_CHANGED_NTF.cmd, self, self._Notify_AttributeChanged)
  self._data_add_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._data_remove_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._attribute_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_PDD_CharacterTempData:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_Data()
  self._data_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_PDD_CharacterTempData")
end

function s_CSM_PDD_CharacterTempData:OnInitialize()
end

function s_CSM_PDD_CharacterTempData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._data_full_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_add_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_remove_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._attribute_changed_event_id)
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
end

function s_CSM_PDD_CharacterTempData:_BuildTrainingGroupIndex(training_group_table)
  local index = {}
  for _, row in pairs(training_group_table) do
    local group_id = row.GroupID
    local world_level = row.WorldLevel
    if nil ~= group_id and type(world_level) == "number" then
      local level_map = index[group_id]
      if nil == level_map then
        level_map = {}
        index[group_id] = level_map
      end
      level_map[world_level] = row
    end
  end
  self._training_group_index = index
end

function s_CSM_PDD_CharacterTempData:_GetTrainingGroupIndex(training_group_table)
  if self._training_group_index == nil then
    self:_BuildTrainingGroupIndex(training_group_table)
  end
  return self._training_group_index
end

function s_CSM_PDD_CharacterTempData:_BuildTalentRowIndex(talent_table)
  local index = {}
  for _, row in pairs(talent_table) do
    local data_id = row.DataID
    if nil ~= data_id then
      local row_list = index[data_id]
      if nil == row_list then
        row_list = {}
        index[data_id] = row_list
      end
      row_list[#row_list + 1] = row
    end
  end
  self._talent_row_index = index
end

function s_CSM_PDD_CharacterTempData:_GetTalentRowsByDataID(talent_data_id)
  local talent_table = self:GetTmpTalentTable()
  if nil == talent_table then
    return nil
  end
  if nil == self._talent_row_index then
    self:_BuildTalentRowIndex(talent_table)
  end
  return self._talent_row_index[talent_data_id]
end

function s_CSM_PDD_CharacterTempData:Request_Data(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_CharacterTempData:Request_Data")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TMP_CHARACTER_LIST_REQ, {}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_CharacterTempData:_OnEstablish()
  self:Request_Data()
end

function s_CSM_PDD_CharacterTempData:_Response_Data(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_CharacterTempData:_Response_Data: result: %s, list: %s", tostring(msg.result), _SP.TableToString(msg.list, 1))
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_CharacterTempData:_Response_Data", msg.result)
    return
  end
  local inst_id_list = self.ParentSubModule:BorrowTempTable()
  for inst_id, _ in pairs(self._character_data_map) do
    inst_id_list[#inst_id_list + 1] = inst_id
  end
  for _, inst_id in pairs(inst_id_list) do
    self:_RemoveTempCharacter(inst_id)
  end
  self.ParentSubModule:ReturnTempTable(inst_id_list)
  _SP.SPUtil.ResetTable(self._character_data_map)
  for _, protocol_data in pairs(msg.list) do
    self:_AddTempCharacter(protocol_data)
  end
end

function s_CSM_PDD_CharacterTempData:_Notify_Add(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_CharacterTempData:_Notify_Add: list: %s", _SP.TableToString(msg.list, 1))
  local character_data_list = {}
  for _, protocol_data in pairs(msg.list) do
    character_data_list[#character_data_list + 1] = self:_AddTempCharacter(protocol_data)
  end
  self._data_add_delegate:Broadcast(character_data_list)
end

function s_CSM_PDD_CharacterTempData:_Notify_Remove(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_CharacterTempData:_Notify_Remove: list: %s", _SP.TableToString(msg.list, 1))
  local character_data_list = {}
  for _, inst_id in pairs(msg.list) do
    character_data_list[#character_data_list + 1] = self:_RemoveTempCharacter(inst_id)
  end
  self._data_remove_delegate:Broadcast(character_data_list)
end

function s_CSM_PDD_CharacterTempData:_Notify_AttributeChanged(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_CharacterTempData:_Notify_AttributeChanged: list: %s", _SP.TableToString(msg.list, 1))
  local character_data_list = {}
  for _, protocol_data in pairs(msg.list) do
    character_data_list[#character_data_list + 1] = self:_UpdateTempCharacterAttribute(protocol_data)
  end
  self._attribute_changed_delegate:Broadcast(character_data_list)
end

function s_CSM_PDD_CharacterTempData:_BuildCharacterData(character_id, inst_id)
  return self.ParentSubModule.CharacterDataClass.New(character_id, inst_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial)
end

function s_CSM_PDD_CharacterTempData:_RawGetCharacterData(inst_id, try)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterTempData:_RawGetCharacterData: Temp character data not found by inst_id = %s", tostring(inst_id))
  end
  return character_data
end

function s_CSM_PDD_CharacterTempData:_AddTempCharacter(protocol_data)
  if nil == protocol_data then
    return nil
  end
  local tmp_character_cfg = self:GetTmpCharacterConfig(protocol_data.tmp_character_id)
  if nil == tmp_character_cfg then
    return nil
  end
  local character_id = tmp_character_cfg.CharacterID
  if self.ParentSubModule:IsMainCharacterID(character_id) and nil ~= tmp_character_cfg.GenderAdaptiveType then
    local GenderAdaptiveType = _SP.DataManager.DataEnumTypeConfig.GenderAdaptiveType
    if tmp_character_cfg.GenderAdaptiveType == GenderAdaptiveType.GenderSame then
      character_id = self.ParentSubModule:GetCurrentMainCharacterID()
    elseif tmp_character_cfg.GenderAdaptiveType == GenderAdaptiveType.GenderRevert then
      character_id = self.ParentSubModule:GetCurrentFamilyCharacterID()
    end
  end
  local character_data = self:_BuildCharacterData(character_id, protocol_data.inst_id)
  if nil == character_data then
    return nil
  end
  character_data.tmp_character_id = protocol_data.tmp_character_id
  self._character_data_map[protocol_data.inst_id] = character_data
  if nil ~= tmp_character_cfg.SkinID and 0 ~= tmp_character_cfg.SkinID then
    if self.CharacterDataSystem:GetSkinCharacterID(tmp_character_cfg.SkinID) == character_id then
      character_data.skin_id = tmp_character_cfg.SkinID
    else
      _SP.Logger.LogCfgError("P_TmpCharacterTable", tmp_character_cfg.ID, "SkinID", "Skin ID %s belongs to Character ID %s, not match Character ID %s", tostring(tmp_character_cfg.SkinID), tostring(self.CharacterDataSystem:GetSkinCharacterID(tmp_character_cfg.SkinID)), tostring(character_id))
    end
  end
  local attr_info = self.ParentSubModule:BorrowTempTable()
  attr_info.inst_id = protocol_data.inst_id
  attr_info.attrib_data = protocol_data.attrib_data
  self.OutsideAttributeSystem:InitAttributeContainerFromProtocolData(attr_info, true)
  self.ParentSubModule:ReturnTempTable(attr_info)
  local training_group_cfg = self:GetTmpTrainingGroupConfig(tmp_character_cfg.TrainingGroupID)
  if nil == training_group_cfg then
    return character_data
  end
  character_data.level = training_group_cfg.Level or 1
  character_data.break_level = self.ParentSubModule.CharacterDataClass.GetBreakLevelByCharacterLevel(character_data.level)
  local level_attribute_data_map = self.CharacterDataSystem:BuildCharacterLevelAttributeDataMap(character_id, character_data.level, character_data.break_level)
  if nil ~= level_attribute_data_map then
    character_data:SetAttributeDataMap(level_attribute_data_map)
  end
  self.OutsideAttributeSystem:InitAttributeContainerFromLocalData(character_data, true)
  local constellation_level = training_group_cfg.Constellation or 0
  if training_group_cfg.ConstellationType == _SP.DataManager.DataEnumTypeConfig.TmpCharacterConstellationType.Mapping then
    constellation_level = self.ConstellationDataSystem:GetCharacterConstellationLevel(self.CharacterDataSystem:GetInstIDByCharacterID(character_id, true))
  end
  local constellation_info = self.ParentSubModule:BorrowTempTable()
  constellation_info.unique_id = protocol_data.inst_id
  constellation_info.points = self.ParentSubModule:BorrowTempTable()
  for i = 1, self.ConstellationDataSystem:GetMaxConstellationLevel() do
    if i <= constellation_level then
      constellation_info.points[i] = i
    else
      break
    end
  end
  self.ConstellationDataSystem:AddTempConstellationData(constellation_info)
  self.ParentSubModule:RecursiveReturnTempTable(constellation_info)
  local equip_info_map = self.ParentSubModule:BorrowTempTable()
  for i = 1, 4 do
    local key = "SubEquipmentID" .. tostring(i)
    local sub_equipment_data_id = training_group_cfg[key]
    if nil ~= sub_equipment_data_id and sub_equipment_data_id > 0 then
      local sub_equipment_data_cfg = self:GetTmpSubEquipmentConfig(sub_equipment_data_id, true)
      if nil == sub_equipment_data_cfg then
        _SP.Logger.LogCfgError("P_TmpSubEquipmentTable", sub_equipment_data_id, key, "s_CSM_PDD_CharacterTempData:_AddTempCharacter: P_TmpSubEquipmentTable row not found by ID = %s, TrainingGroupID = %s", tostring(sub_equipment_data_id), tostring(training_group_cfg.ID))
      elseif nil == sub_equipment_data_cfg.EquipmentID or sub_equipment_data_cfg.EquipmentID <= 0 then
        _SP.Logger.LogCfgError("P_TmpSubEquipmentTable", sub_equipment_data_id, "EquipmentID", "s_CSM_PDD_CharacterTempData:_AddTempCharacter: invalid EquipmentID = %s", tostring(sub_equipment_data_cfg.EquipmentID))
      else
        local equip_info = self.ParentSubModule:BorrowTempTable()
        equip_info.tid = sub_equipment_data_cfg.EquipmentID
        equip_info.owner_uid = protocol_data.inst_id
        equip_info.is_lock = false
        equip_info.refine_level_array = nil ~= sub_equipment_data_cfg.RefineLevel and _SP.CopyTable(sub_equipment_data_cfg.RefineLevel, self.ParentSubModule:BorrowTempTable()) or nil
        equip_info_map[i] = equip_info
      end
    end
  end
  local out_skill_extra_level_map = self.ParentSubModule:BorrowTempTable()
  if nil ~= training_group_cfg.MainEquipmentDataID and training_group_cfg.MainEquipmentDataID > 0 then
    local main_equip_data_cfg = self:GetTmpMainEquipmentConfig(training_group_cfg.MainEquipmentDataID)
    if nil ~= main_equip_data_cfg and nil ~= main_equip_data_cfg.EquipmentID and main_equip_data_cfg.EquipmentID > 0 then
      local equip_info = self.ParentSubModule:BorrowTempTable()
      equip_info.tid = main_equip_data_cfg.EquipmentID
      equip_info.owner_uid = protocol_data.inst_id
      equip_info.is_lock = false
      equip_info.refine_level_array = nil ~= main_equip_data_cfg.RefineLevel and _SP.CopyTable(main_equip_data_cfg.RefineLevel, self.ParentSubModule:BorrowTempTable()) or nil
      equip_info.enchant_data = self.ParentSubModule:BorrowTempTable()
      equip_info.enchant_data.slots = self.ParentSubModule:BorrowTempTable()
      local enchant_id_list = main_equip_data_cfg.EnchantID
      local enchant_level_list = main_equip_data_cfg.EnchantLevel
      local enchant_id_count = nil ~= enchant_id_list and #enchant_id_list or 0
      local enchant_level_count = nil ~= enchant_level_list and #enchant_level_list or 0
      if enchant_id_count ~= enchant_level_count then
        _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantLevel", "s_CSM_PDD_CharacterTempData:_AddTempCharacter: EnchantID count = %s does not match EnchantLevel count = %s, missing levels use 0", tostring(enchant_id_count), tostring(enchant_level_count))
      end
      if enchant_id_count > 4 then
        _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantID", "s_CSM_PDD_CharacterTempData:_AddTempCharacter: EnchantID count = %s exceeds four slots, extra entries ignored", tostring(enchant_id_count))
      end
      local used_enchant_id_map = self.ParentSubModule:BorrowTempTable()
      for slot_index = 1, 4 do
        local enchant_id = nil ~= enchant_id_list and enchant_id_list[slot_index] or 0
        local enchant_level = nil ~= enchant_level_list and enchant_level_list[slot_index] or 0
        if 0 == enchant_id and 0 ~= enchant_level then
          _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantLevel", "s_CSM_PDD_CharacterTempData:_AddTempCharacter: slot %s has EnchantLevel = %s without EnchantID", tostring(slot_index), tostring(enchant_level))
          enchant_level = 0
        elseif 0 ~= enchant_id and used_enchant_id_map[enchant_id] then
          _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantID", "s_CSM_PDD_CharacterTempData:_AddTempCharacter: duplicate EnchantID = %s at slot %s, slot skipped", tostring(enchant_id), tostring(slot_index))
          enchant_id = 0
          enchant_level = 0
        elseif 0 ~= enchant_id then
          used_enchant_id_map[enchant_id] = true
        end
        local slot_info = self.ParentSubModule:BorrowTempTable()
        slot_info.id = enchant_id
        slot_info.level = enchant_level
        equip_info.enchant_data.slots[slot_index] = slot_info
        if 0 ~= enchant_id then
          local enchant_cfg = self.EquipmentDataSystem:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
          if nil ~= enchant_cfg and nil ~= enchant_cfg.SkillType then
            local factor = 10000
            if nil ~= enchant_cfg.UpgradeID then
              factor = self.EquipmentDataSystem:GetMainEquipmentEnchantLevelFactor(enchant_cfg.UpgradeID, enchant_level)
            end
            local skill_level_cfg = enchant_cfg.SkillLevel
            for index, skill_type in ipairs(enchant_cfg.SkillType) do
              local skill_level = math.floor((nil ~= skill_level_cfg and skill_level_cfg[index] or 0) * factor * 1.0E-4)
              out_skill_extra_level_map[skill_type] = (out_skill_extra_level_map[skill_type] or 0) + skill_level
            end
          end
        end
      end
      self.ParentSubModule:ReturnTempTable(used_enchant_id_map)
      equip_info_map[5] = equip_info
    end
  end
  self.EquipmentDataSystem:AddTempCharacterEquipmentData(protocol_data.inst_id, equip_info_map)
  self.ParentSubModule:RecursiveReturnTempTable(equip_info_map)
  local motive_data_cfg = nil ~= training_group_cfg.MotiveDataID and training_group_cfg.MotiveDataID > 0 and self:GetTmpMotiveConfig(training_group_cfg.MotiveDataID) or nil
  if nil ~= motive_data_cfg and nil ~= motive_data_cfg.MotiveID and motive_data_cfg.MotiveID > 0 then
    local motive_info = self.ParentSubModule:BorrowTempTable()
    motive_info.motive_id = motive_data_cfg.MotiveID
    motive_info.owner = protocol_data.inst_id
    motive_info.level = motive_data_cfg.Level or 1
    motive_info.refine = motive_data_cfg.Refine or 1
    character_data.motive_uniq_id = self.MotiveDataSystem:AddTempMotiveData(motive_info)
    self.ParentSubModule:ReturnTempTable(motive_info)
  end
  local character_talent_template_data = self.TalentDataSystem:GetCharacterTalentTemplateData(character_data.character_id)
  if nil ~= character_talent_template_data then
    local talent_info = self.ParentSubModule:BorrowTempTable()
    talent_info.inst_id = protocol_data.inst_id
    talent_info.nodes = self.ParentSubModule:BorrowTempTable()
    local skill_node_map = self.ParentSubModule:BorrowTempTable()
    local talent_row_list = self:_GetTalentRowsByDataID(training_group_cfg.TalentDataID)
    if nil ~= talent_row_list then
      for _, row in ipairs(talent_row_list) do
        if nil ~= row.NodeID and nil ~= row.Level and row.Level > 0 then
          local skill_node_template_data = character_talent_template_data.SkillNodeTemplateMap[row.NodeID]
          if nil ~= skill_node_template_data then
            local node_info = self.ParentSubModule:BorrowTempTable()
            node_info.node_id = row.NodeID
            node_info.level = row.Level
            node_info.extra_level = 0
            talent_info.nodes[#talent_info.nodes + 1] = node_info
            skill_node_map[skill_node_template_data.SkillType] = node_info
          else
            local attr_node_template_data = character_talent_template_data.AttributeNodeTemplateMap[row.NodeID]
            if nil ~= attr_node_template_data then
              local node_info = self.ParentSubModule:BorrowTempTable()
              node_info.node_id = row.NodeID
              node_info.level = row.Level
              node_info.extra_level = 0
              talent_info.nodes[#talent_info.nodes + 1] = node_info
            end
          end
        end
      end
    end
    self.ConstellationDataSystem:GetSkillExtraLevelFromConstellation(protocol_data.inst_id, out_skill_extra_level_map)
    for node_id, skill_node_template_data in pairs(character_talent_template_data.SkillNodeTemplateMap) do
      local extra_level = out_skill_extra_level_map[skill_node_template_data.SkillType]
      if nil ~= extra_level and extra_level > 0 then
        local skill_node_info = skill_node_map[skill_node_template_data.SkillType]
        if nil == skill_node_info then
          skill_node_info = self.ParentSubModule:BorrowTempTable()
          skill_node_info.node_id = node_id
          skill_node_info.level = 0
          skill_node_info.extra_level = extra_level
          talent_info.nodes[#talent_info.nodes + 1] = skill_node_info
        else
          skill_node_info.extra_level = extra_level
        end
      end
    end
    self.TalentDataSystem:AddTempTalentData(protocol_data.inst_id, character_data.character_id, talent_info)
    self.ParentSubModule:ReturnTempTable(skill_node_map)
    self.ParentSubModule:RecursiveReturnTempTable(talent_info)
  end
  self.ParentSubModule:ReturnTempTable(out_skill_extra_level_map)
  self.OutsideAttributeSystem:FillFixedAttributeData(protocol_data.inst_id, character_data.Fixed_Attribute_Id, true)
  local attribute_data_map = self.OutsideAttributeSystem:GetAttributeDataMap(protocol_data.inst_id)
  if nil ~= attribute_data_map then
    character_data:SetAttributeDataMap(attribute_data_map)
  end
  return character_data
end

function s_CSM_PDD_CharacterTempData:_RemoveTempCharacter(inst_id)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    return nil
  end
  self._character_data_map[inst_id] = nil
  self.TalentDataSystem:RemoveTempTalentData(inst_id)
  self.MotiveDataSystem:RemoveTempMotiveData(character_data.motive_uniq_id)
  self.EquipmentDataSystem:RemoveTempCharacterEquipmentData(inst_id)
  self.ConstellationDataSystem:RemoveTempConstellationData(inst_id)
  self.OutsideAttributeSystem:RemoveAttributeContainer(inst_id)
  return character_data
end

function s_CSM_PDD_CharacterTempData:_UpdateTempCharacterAttribute(protocol_data)
  local character_data = self:_RawGetCharacterData(protocol_data.inst_id)
  if nil == character_data then
    return nil
  end
  local tmp_character_cfg = self:GetTmpCharacterConfig(character_data.tmp_character_id)
  if nil == tmp_character_cfg then
    return nil
  end
  self.OutsideAttributeSystem:InitAttributeContainerFromProtocolData(protocol_data)
  local training_group_cfg = self:GetTmpTrainingGroupConfig(tmp_character_cfg.TrainingGroupID)
  if nil == training_group_cfg then
    return character_data
  end
  character_data.level = training_group_cfg.Level or 1
  character_data.break_level = self.ParentSubModule.CharacterDataClass.GetBreakLevelByCharacterLevel(character_data.level)
  local level_attribute_data_map = self.CharacterDataSystem:BuildCharacterLevelAttributeDataMap(character_data.character_id, character_data.level, character_data.break_level)
  if nil ~= level_attribute_data_map then
    character_data:SetAttributeDataMap(level_attribute_data_map)
    self.OutsideAttributeSystem:InitAttributeContainerFromLocalData(character_data, true)
  end
  local constellation_level = training_group_cfg.Constellation or 0
  if training_group_cfg.ConstellationType == _SP.DataManager.DataEnumTypeConfig.TmpCharacterConstellationType.Mapping then
    constellation_level = self.ConstellationDataSystem:GetCharacterConstellationLevel(self.CharacterDataSystem:GetInstIDByCharacterID(character_data.character_id, true))
  end
  local constellation_info = self.ParentSubModule:BorrowTempTable()
  constellation_info.unique_id = protocol_data.inst_id
  constellation_info.points = self.ParentSubModule:BorrowTempTable()
  for i = 1, self.ConstellationDataSystem:GetMaxConstellationLevel() do
    if i <= constellation_level then
      constellation_info.points[i] = i
    else
      break
    end
  end
  self.ConstellationDataSystem:UpdateTempConstellationData(constellation_info)
  self.ParentSubModule:RecursiveReturnTempTable(constellation_info)
  local equip_info_map = self.ParentSubModule:BorrowTempTable()
  for i = 1, 4 do
    local key = "SubEquipmentID" .. tostring(i)
    local sub_equipment_data_id = training_group_cfg[key]
    if nil ~= sub_equipment_data_id and sub_equipment_data_id > 0 then
      local sub_equipment_data_cfg = self:GetTmpSubEquipmentConfig(sub_equipment_data_id, true)
      if nil == sub_equipment_data_cfg then
        _SP.Logger.LogCfgError("P_TmpSubEquipmentTable", sub_equipment_data_id, key, "s_CSM_PDD_CharacterTempData:_UpdateTempCharacterAttribute: P_TmpSubEquipmentTable row not found by ID = %s, TrainingGroupID = %s", tostring(sub_equipment_data_id), tostring(training_group_cfg.ID))
      elseif nil == sub_equipment_data_cfg.EquipmentID or sub_equipment_data_cfg.EquipmentID <= 0 then
        _SP.Logger.LogCfgError("P_TmpSubEquipmentTable", sub_equipment_data_id, "EquipmentID", "s_CSM_PDD_CharacterTempData:_UpdateTempCharacterAttribute: invalid EquipmentID = %s", tostring(sub_equipment_data_cfg.EquipmentID))
      else
        local equip_info = self.ParentSubModule:BorrowTempTable()
        equip_info.tid = sub_equipment_data_cfg.EquipmentID
        equip_info.owner_uid = protocol_data.inst_id
        equip_info.is_lock = false
        equip_info.refine_level_array = nil ~= sub_equipment_data_cfg.RefineLevel and _SP.CopyTable(sub_equipment_data_cfg.RefineLevel, self.ParentSubModule:BorrowTempTable()) or nil
        equip_info_map[i] = equip_info
      end
    end
  end
  local out_skill_extra_level_map = self.ParentSubModule:BorrowTempTable()
  if nil ~= training_group_cfg.MainEquipmentDataID and training_group_cfg.MainEquipmentDataID > 0 then
    local main_equip_data_cfg = self:GetTmpMainEquipmentConfig(training_group_cfg.MainEquipmentDataID)
    if nil ~= main_equip_data_cfg and nil ~= main_equip_data_cfg.EquipmentID and main_equip_data_cfg.EquipmentID > 0 then
      local equip_info = self.ParentSubModule:BorrowTempTable()
      equip_info.tid = main_equip_data_cfg.EquipmentID
      equip_info.owner_uid = protocol_data.inst_id
      equip_info.is_lock = false
      equip_info.refine_level_array = nil ~= main_equip_data_cfg.RefineLevel and _SP.CopyTable(main_equip_data_cfg.RefineLevel, self.ParentSubModule:BorrowTempTable()) or nil
      equip_info.enchant_data = self.ParentSubModule:BorrowTempTable()
      equip_info.enchant_data.slots = self.ParentSubModule:BorrowTempTable()
      local enchant_id_list = main_equip_data_cfg.EnchantID
      local enchant_level_list = main_equip_data_cfg.EnchantLevel
      local enchant_id_count = nil ~= enchant_id_list and #enchant_id_list or 0
      local enchant_level_count = nil ~= enchant_level_list and #enchant_level_list or 0
      if enchant_id_count ~= enchant_level_count then
        _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantLevel", "s_CSM_PDD_CharacterTempData:_UpdateTempCharacterAttribute: EnchantID count = %s does not match EnchantLevel count = %s, missing levels use 0", tostring(enchant_id_count), tostring(enchant_level_count))
      end
      if enchant_id_count > 4 then
        _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantID", "s_CSM_PDD_CharacterTempData:_UpdateTempCharacterAttribute: EnchantID count = %s exceeds four slots, extra entries ignored", tostring(enchant_id_count))
      end
      local used_enchant_id_map = self.ParentSubModule:BorrowTempTable()
      for slot_index = 1, 4 do
        local enchant_id = nil ~= enchant_id_list and enchant_id_list[slot_index] or 0
        local enchant_level = nil ~= enchant_level_list and enchant_level_list[slot_index] or 0
        if 0 == enchant_id and 0 ~= enchant_level then
          _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantLevel", "s_CSM_PDD_CharacterTempData:_UpdateTempCharacterAttribute: slot %s has EnchantLevel = %s without EnchantID", tostring(slot_index), tostring(enchant_level))
          enchant_level = 0
        elseif 0 ~= enchant_id and used_enchant_id_map[enchant_id] then
          _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", main_equip_data_cfg.ID, "EnchantID", "s_CSM_PDD_CharacterTempData:_UpdateTempCharacterAttribute: duplicate EnchantID = %s at slot %s, slot skipped", tostring(enchant_id), tostring(slot_index))
          enchant_id = 0
          enchant_level = 0
        elseif 0 ~= enchant_id then
          used_enchant_id_map[enchant_id] = true
        end
        local slot_info = self.ParentSubModule:BorrowTempTable()
        slot_info.id = enchant_id
        slot_info.level = enchant_level
        equip_info.enchant_data.slots[slot_index] = slot_info
        if 0 ~= enchant_id then
          local enchant_cfg = self.EquipmentDataSystem:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
          if nil ~= enchant_cfg and nil ~= enchant_cfg.SkillType then
            local factor = 10000
            if nil ~= enchant_cfg.UpgradeID then
              factor = self.EquipmentDataSystem:GetMainEquipmentEnchantLevelFactor(enchant_cfg.UpgradeID, enchant_level)
            end
            local skill_level_cfg = enchant_cfg.SkillLevel
            for index, skill_type in ipairs(enchant_cfg.SkillType) do
              local skill_level = math.floor((nil ~= skill_level_cfg and skill_level_cfg[index] or 0) * factor * 1.0E-4)
              out_skill_extra_level_map[skill_type] = (out_skill_extra_level_map[skill_type] or 0) + skill_level
            end
          end
        end
      end
      self.ParentSubModule:ReturnTempTable(used_enchant_id_map)
      equip_info_map[5] = equip_info
    end
  end
  self.EquipmentDataSystem:UpdateTempCharacterEquipmentData(protocol_data.inst_id, equip_info_map)
  self.ParentSubModule:RecursiveReturnTempTable(equip_info_map)
  local motive_data_cfg = nil ~= training_group_cfg.MotiveDataID and training_group_cfg.MotiveDataID > 0 and self:GetTmpMotiveConfig(training_group_cfg.MotiveDataID) or nil
  if nil ~= motive_data_cfg and nil ~= motive_data_cfg.MotiveID and motive_data_cfg.MotiveID > 0 then
    local motive_info = self.ParentSubModule:BorrowTempTable()
    motive_info.motive_id = motive_data_cfg.MotiveID
    motive_info.level = motive_data_cfg.Level or 1
    motive_info.refine = motive_data_cfg.Refine or 1
    if character_data.motive_uniq_id > 0 then
      self.MotiveDataSystem:UpdateTempMotiveData(character_data.motive_uniq_id, motive_info)
    else
      character_data.motive_uniq_id = self.MotiveDataSystem:AddTempMotiveData(motive_info)
    end
    self.ParentSubModule:ReturnTempTable(motive_info)
  elseif character_data.motive_uniq_id > 0 then
    self.MotiveDataSystem:RemoveTempMotiveData(character_data.motive_uniq_id)
    character_data.motive_uniq_id = 0
  end
  local character_talent_template_data = self.TalentDataSystem:GetCharacterTalentTemplateData(character_data.character_id)
  if nil ~= character_talent_template_data then
    local talent_info = self.ParentSubModule:BorrowTempTable()
    talent_info.inst_id = protocol_data.inst_id
    talent_info.nodes = self.ParentSubModule:BorrowTempTable()
    local skill_node_map = self.ParentSubModule:BorrowTempTable()
    local talent_row_list = self:_GetTalentRowsByDataID(training_group_cfg.TalentDataID)
    if nil ~= talent_row_list then
      for _, row in ipairs(talent_row_list) do
        if nil ~= row.NodeID and nil ~= row.Level and row.Level > 0 then
          local skill_node_template_data = character_talent_template_data.SkillNodeTemplateMap[row.NodeID]
          if nil ~= skill_node_template_data then
            local node_info = self.ParentSubModule:BorrowTempTable()
            node_info.node_id = row.NodeID
            node_info.level = row.Level
            node_info.extra_level = 0
            talent_info.nodes[#talent_info.nodes + 1] = node_info
            skill_node_map[skill_node_template_data.SkillType] = node_info
          else
            local attr_node_template_data = character_talent_template_data.AttributeNodeTemplateMap[row.NodeID]
            if nil ~= attr_node_template_data then
              local node_info = self.ParentSubModule:BorrowTempTable()
              node_info.node_id = row.NodeID
              node_info.level = row.Level
              node_info.extra_level = 0
              talent_info.nodes[#talent_info.nodes + 1] = node_info
            end
          end
        end
      end
    end
    self.ConstellationDataSystem:GetSkillExtraLevelFromConstellation(protocol_data.inst_id, out_skill_extra_level_map)
    for node_id, skill_node_template_data in pairs(character_talent_template_data.SkillNodeTemplateMap) do
      local extra_level = out_skill_extra_level_map[skill_node_template_data.SkillType]
      if nil ~= extra_level and extra_level > 0 then
        local skill_node_info = skill_node_map[skill_node_template_data.SkillType]
        if nil == skill_node_info then
          skill_node_info = self.ParentSubModule:BorrowTempTable()
          skill_node_info.node_id = node_id
          skill_node_info.level = 0
          skill_node_info.extra_level = extra_level
          talent_info.nodes[#talent_info.nodes + 1] = skill_node_info
        else
          skill_node_info.extra_level = extra_level
        end
      end
    end
    self.TalentDataSystem:UpdateTempTalentData(talent_info)
    self.ParentSubModule:ReturnTempTable(skill_node_map)
    self.ParentSubModule:RecursiveReturnTempTable(talent_info)
  end
  self.ParentSubModule:ReturnTempTable(out_skill_extra_level_map)
  self.OutsideAttributeSystem:FillFixedAttributeData(protocol_data.inst_id, character_data.Fixed_Attribute_Id, true)
  local attribute_data_map = self.OutsideAttributeSystem:GetAttributeDataMap(protocol_data.inst_id)
  if nil ~= attribute_data_map then
    character_data:SetAttributeDataMap(attribute_data_map)
  end
  return character_data
end

function s_CSM_PDD_CharacterTempData:_OnAttributeChanged(inst_id, attribute_data_map)
  local Attr_Enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local character_data = self._character_data_map[inst_id]
  local hp = attribute_data_map[Attr_Enum.HP]
  if nil ~= hp then
    if nil ~= character_data then
      character_data.current_hp = hp.Value
    end
    local max_hp = attribute_data_map[Attr_Enum.MAXHP]
    self.CharacterDataSystem.OnHPChangeDelegate:Broadcast(inst_id, hp.Value, nil ~= max_hp and max_hp.Value or hp.Value)
  end
  local permanent_liquid = attribute_data_map[Attr_Enum.PERMANENT_LIQUID]
  if nil ~= permanent_liquid then
    if nil ~= character_data then
      character_data.permanent_liquid = permanent_liquid.Value
    end
    self.CharacterDataSystem.OnPermanentLiquidChangeDelegate:Broadcast(inst_id, permanent_liquid.Value)
  end
  if nil ~= character_data then
    character_data:SetAttributeDataMap(attribute_data_map)
  end
end

function s_CSM_PDD_CharacterTempData:IsValidTempCharacterID(tmp_character_id)
  return type(tmp_character_id) == "number" and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpCharacterTable, tmp_character_id) ~= nil
end

function s_CSM_PDD_CharacterTempData:GetTmpCharacterConfig(tmp_character_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpCharacterTable, tmp_character_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_TmpCharacterTable", tmp_character_id, nil, "s_CSM_PDD_CharacterTempData:GetTmpCharacterConfig: P_TmpCharacterTable row not found by ID = %s", tostring(tmp_character_id))
  end
  return config
end

function s_CSM_PDD_CharacterTempData:GetTmpTrainingGroupConfig(tmp_training_group_id, try)
  local training_group_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TmpTrainingGroupTable)
  if nil == training_group_table then
    _SP.Logger.LogCfgError("P_TmpTrainingGroupTable", nil, nil, "s_CSM_PDD_CharacterTempData:GetTmpTrainingGroupConfig: P_TmpTrainingGroupTable not found")
    return nil
  end
  local level_map = self:_GetTrainingGroupIndex(training_group_table)[tmp_training_group_id]
  local current_world_level = math.max(_SP.NetWork:GetWorldLevelCur(), 1)
  local config = nil ~= level_map and level_map[current_world_level] or nil
  if nil == config and nil ~= level_map then
    local matched_world_level
    for world_level, row in pairs(level_map) do
      if world_level < current_world_level and (nil == matched_world_level or world_level > matched_world_level) then
        matched_world_level = world_level
        config = row
      end
    end
  end
  if nil == config and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterTempData:GetTmpTrainingGroupConfig: P_TmpTrainingGroupTable row not found by GroupID = %s and WorldLevel = %s", tostring(tmp_training_group_id), tostring(current_world_level))
  end
  return config
end

function s_CSM_PDD_CharacterTempData:GetTmpTalentTable(try)
  local P_TmpTalentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TmpTalentTable)
  if nil == P_TmpTalentTable and not try then
    _SP.Logger.LogCfgError("P_TmpTalentTable", nil, nil, "s_CSM_PDD_CharacterTempData:GetTmpTalentTable: P_TmpTalentTable not found")
  end
  return P_TmpTalentTable
end

function s_CSM_PDD_CharacterTempData:GetTmpMotiveConfig(tmp_motive_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpMotiveTable, tmp_motive_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_TmpMotiveTable", tmp_motive_id, nil, "s_CSM_PDD_CharacterTempData:GetTmpMotiveConfig: P_TmpMotiveTable row not found by ID = %s", tostring(tmp_motive_id))
  end
  return config
end

function s_CSM_PDD_CharacterTempData:GetTmpMainEquipmentConfig(tmp_equipment_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpMainEquipmentTable, tmp_equipment_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_TmpMainEquipmentTable", tmp_equipment_id, nil, "s_CSM_PDD_CharacterTempData:GetTmpMainEquipmentConfig: P_TmpMainEquipmentTable row not found by ID = %s", tostring(tmp_equipment_id))
  end
  return config
end

function s_CSM_PDD_CharacterTempData:GetTmpSubEquipmentConfig(tmp_sub_equipment_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpSubEquipmentTable, tmp_sub_equipment_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_TmpSubEquipmentTable", tmp_sub_equipment_id, nil, "s_CSM_PDD_CharacterTempData:GetTmpSubEquipmentConfig: P_TmpSubEquipmentTable row not found by ID = %s", tostring(tmp_sub_equipment_id))
  end
  return config
end

function s_CSM_PDD_CharacterTempData:GetCharacterData(inst_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterTempData:GetCharacterData: Invalid character_id = %s", tostring(inst_id))
    return nil
  end
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    return nil
  end
  return character_data:Const()
end

function s_CSM_PDD_CharacterTempData:GetCharacterDataByTID(character_id, try)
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

function s_CSM_PDD_CharacterTempData:GetCharacterIDByInstID(inst_id, try)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterTempData:GetCharacterIDByInstID: Character data not found by inst id = %s", tostring(inst_id))
  end
  return nil ~= character_data and self._character_data_map[inst_id].character_id or 0
end

function s_CSM_PDD_CharacterTempData:GetInstIDByCharacterID(character_id, try)
  for _, character_data in pairs(self._character_data_map) do
    if character_data.character_id == character_id then
      return character_data.inst_id
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterTempData:GetInstIDByCharacterID: Character data not found by character id = %s", tostring(character_id))
  end
  return 0
end

function s_CSM_PDD_CharacterTempData:GetCharacterDataMap()
  local character_data_map = {}
  for _, character_data in pairs(self._character_data_map) do
    character_data_map[character_data.inst_id] = character_data:Const()
  end
  return character_data_map
end

function s_CSM_PDD_CharacterTempData:GetSortedCharacterList(entry_type, team_index)
  local character_list = {}
  for _, character_data in pairs(self._character_data_map) do
    character_list[#character_list + 1] = character_data:Const()
  end
  if type(entry_type) ~= "number" then
    entry_type = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character
  end
  local CharacterData = self:GetSubModuleOtherSystem("CharacterData")
  local sorter = nil ~= CharacterData and CharacterData:MakeSorter(entry_type, team_index) or function(left, right)
    return left.character_id < right.character_id
  end
  table.sort(character_list, sorter)
  return character_list
end

function s_CSM_PDD_CharacterTempData:HasCharacterData(inst_id)
  return self._character_data_map[inst_id] ~= nil
end

function s_CSM_PDD_CharacterTempData:CollectTempCharacterAffixIDList(inst_id, out_affix_id_list)
  local character_data = self:_RawGetCharacterData(inst_id, true)
  if nil == character_data then
    return out_affix_id_list
  end
  local tmp_character_cfg = self:GetTmpCharacterConfig(character_data.tmp_character_id)
  if nil == tmp_character_cfg then
    return out_affix_id_list
  end
  if nil == tmp_character_cfg.Affixes then
    return out_affix_id_list
  end
  if type(out_affix_id_list) ~= "table" then
    out_affix_id_list = {}
  end
  for _, affix_id in ipairs(tmp_character_cfg.Affixes) do
    if nil == _SP.FindValueKeyInTbl(out_affix_id_list, affix_id) then
      out_affix_id_list[#out_affix_id_list + 1] = affix_id
    end
  end
  return out_affix_id_list
end

function s_CSM_PDD_CharacterTempData:GetCharacterShowAttributes(inst_id)
  return self.ParentSubModule.OutsideAttribute:GetTempCharacterAttributeDisplayDataFullList(inst_id)
end

function s_CSM_PDD_CharacterTempData:RegisterTempCharacterAddDelegate(lua_object, callback, ...)
  return self._data_add_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_CharacterTempData:UnRegisterTempCharacterAddDelegate(bind_id)
  self._data_add_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_CharacterTempData:RegisterTempCharacterRemoveDelegate(lua_object, callback, ...)
  return self._data_remove_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_CharacterTempData:UnRegisterTempCharacterRemoveDelegate(bind_id)
  self._data_remove_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_CharacterTempData:RegisterTempCharacterAttributeChangedDelegate(lua_object, callback, ...)
  return self._attribute_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_CharacterTempData:UnRegisterTempCharacterAttributeChangedDelegate(bind_id)
  self._attribute_changed_delegate:UnRegister(bind_id)
end

return s_CSM_PDD_CharacterTempData
