local s_CSM_PDD_OverrideData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_OverrideData:OnConstruct()
  self.CharacterDataSystem = self:GetSubModuleOtherSystem("CharacterData")
  self.TalentDataSystem = self:GetSubModuleOtherSystem("TalentData")
  self.MotiveDataSystem = self:GetSubModuleOtherSystem("MotiveData")
  self.EquipmentDataSystem = self:GetSubModuleOtherSystem("EquipmentData")
  self.ConstellationDataSystem = self:GetSubModuleOtherSystem("ConstellationData")
  self.CharacterTempDataSystem = self:GetSubModuleOtherSystem("CharacterTempData")
  self.TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  local outside_attribute = self:GetOtherSubModule("OutsideAttribute")
  if nil ~= outside_attribute then
    self.OutsideAttributeSystem = outside_attribute:GetSubModuleSystem("CharacterOutsideAttribute")
  else
    _SP.Logger.LogError("[CharacterOverride] OutsideAttribute module not found")
  end
  self._override_source_map = {}
  self._override_source_order_map = {}
  self._override_data_map = {}
  self._effective_override_id_map = {}
  self._effective_override_source_map = {}
  self._source_insertion_sequence = 0
  self._source_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._apply_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._data_response_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_OVERRIDE_LIST_RSP.cmd, self, self._Response_Data)
  self._data_add_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_OVERRIDE_ADD_NTF.cmd, self, self._Notify_Add)
  self._data_remove_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_OVERRIDE_DEL_NTF.cmd, self, self._Notify_Remove)
  self._data_waiting_handle = nil
  self._active_team_change_bind_id = nil
  self._active_team_character_change_bind_id = nil
  self._current_team_inst_id_snapshot = {}
  self._current_team_id_snapshot = nil
end

function s_CSM_PDD_OverrideData:OnInitialize()
  if self.TeamDataSystem ~= nil then
    self._active_team_change_bind_id = self.TeamDataSystem:RegisterOnActiveTeamChange(self, self._OnCurrentTeamChanged)
    self._active_team_character_change_bind_id = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self._OnCurrentTeamChanged)
    self:_CaptureCurrentTeamSnapshot()
  end
end

function s_CSM_PDD_OverrideData:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_Data()
  self._data_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_PDD_OverrideData")
end

function s_CSM_PDD_OverrideData:OnUnInitialize()
  if self.TeamDataSystem ~= nil then
    if nil ~= self._active_team_change_bind_id then
      self.TeamDataSystem:UnRegisterOnActiveTeamChange(self._active_team_change_bind_id)
      self._active_team_change_bind_id = nil
    end
    if nil ~= self._active_team_character_change_bind_id then
      self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self._active_team_character_change_bind_id)
      self._active_team_character_change_bind_id = nil
    end
  end
  if nil ~= self._data_waiting_handle then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self._data_remove_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_add_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_response_event_id)
  self._data_remove_event_id = nil
  self._data_add_event_id = nil
  self._data_response_event_id = nil
  self.CharacterDataSystem = nil
  self.TalentDataSystem = nil
  self.MotiveDataSystem = nil
  self.EquipmentDataSystem = nil
  self.ConstellationDataSystem = nil
  self.CharacterTempDataSystem = nil
  self.TeamDataSystem = nil
  self.OutsideAttributeSystem = nil
  _SP.SPUtil.ResetTable(self._override_source_map)
  _SP.SPUtil.ResetTable(self._override_source_order_map)
  _SP.SPUtil.ResetTable(self._override_data_map)
  _SP.SPUtil.ResetTable(self._effective_override_id_map)
  _SP.SPUtil.ResetTable(self._effective_override_source_map)
  self._source_insertion_sequence = 0
  _SP.SPUtil.ResetTable(self._current_team_inst_id_snapshot)
  self._current_team_id_snapshot = nil
end

function s_CSM_PDD_OverrideData:_CaptureCurrentTeamSnapshot()
  _SP.SPUtil.ResetTable(self._current_team_inst_id_snapshot)
  if self.TeamDataSystem == nil then
    self._current_team_id_snapshot = nil
    return
  end
  self._current_team_id_snapshot = self.TeamDataSystem:GetCurrentTeamID()
  local current_team_inst_id_list = self.TeamDataSystem:GetCurrentTeamCharacterIDs()
  if nil ~= current_team_inst_id_list then
    for index, inst_id in ipairs(current_team_inst_id_list) do
      self._current_team_inst_id_snapshot[index] = inst_id
    end
  end
end

function s_CSM_PDD_OverrideData:_RefreshTeamSnapshotForOverriddenCharacter(inst_id)
  if self.TeamDataSystem ~= nil and self.TeamDataSystem:IsCharacterInCurrentTeam(inst_id) then
    self:_CaptureCurrentTeamSnapshot()
  end
end

function s_CSM_PDD_OverrideData:_OnCurrentTeamChanged()
  local old_inst_id_list = self.ParentSubModule:BorrowTempTable()
  for index, inst_id in ipairs(self._current_team_inst_id_snapshot) do
    old_inst_id_list[index] = inst_id
  end
  local old_team_id = self._current_team_id_snapshot
  local new_team_id = self.TeamDataSystem ~= nil and self.TeamDataSystem:GetCurrentTeamID() or nil
  local new_inst_id_list = self.ParentSubModule:BorrowTempTable()
  if self.TeamDataSystem ~= nil then
    local current_team_inst_id_list = self.TeamDataSystem:GetCurrentTeamCharacterIDs()
    if nil ~= current_team_inst_id_list then
      for index, inst_id in ipairs(current_team_inst_id_list) do
        new_inst_id_list[index] = inst_id
      end
    end
  end
  local team_changed = old_team_id ~= new_team_id or #old_inst_id_list ~= #new_inst_id_list
  if not team_changed then
    for index, inst_id in ipairs(old_inst_id_list) do
      if inst_id ~= new_inst_id_list[index] then
        team_changed = true
        break
      end
    end
  end
  if not team_changed then
    self.ParentSubModule:ReturnTempTable(old_inst_id_list)
    self.ParentSubModule:ReturnTempTable(new_inst_id_list)
    return
  end
  local affected_inst_id_list = self.ParentSubModule:BorrowTempTable()
  for _, inst_id in ipairs(old_inst_id_list) do
    if self:IsCharacterOverridden(inst_id) then
      affected_inst_id_list[#affected_inst_id_list + 1] = inst_id
    end
  end
  self:_CaptureCurrentTeamSnapshot()
  if 0 == #affected_inst_id_list then
    self.ParentSubModule:ReturnTempTable(old_inst_id_list)
    self.ParentSubModule:ReturnTempTable(new_inst_id_list)
    self.ParentSubModule:ReturnTempTable(affected_inst_id_list)
    return
  end
  for _, inst_id in ipairs(affected_inst_id_list) do
    self:_StopAllCharacterOverride(inst_id)
  end
  _SP.Logger.LogError("[CharacterOverride] Current team changed while overrides were active, old_team_id = %s, new_team_id = %s, old_team = %s, new_team = %s, affected_characters = %s", tostring(old_team_id), tostring(new_team_id), _SP.TableToString(old_inst_id_list, 1), _SP.TableToString(new_inst_id_list, 1), _SP.TableToString(affected_inst_id_list, 1))
  self.ParentSubModule:ReturnTempTable(old_inst_id_list)
  self.ParentSubModule:ReturnTempTable(new_inst_id_list)
  self.ParentSubModule:ReturnTempTable(affected_inst_id_list)
end

function s_CSM_PDD_OverrideData:Request_Data(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:Request_Data")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_OVERRIDE_LIST_REQ, {}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_PDD_OverrideData:_OnEstablish()
  self:Request_Data()
end

function s_CSM_PDD_OverrideData:_GetComparableAttributeText(attribute_data)
  if nil == attribute_data then
    return "missing"
  end
  return string.format("base=%s,multi=%s,add=%s,value=%s", tostring(attribute_data.BaseValue_NoRatio), tostring(attribute_data.ExtraValue_Multi_NoRatio), tostring(attribute_data.ExtraValue_Add_NoRatio), tostring(attribute_data.Value_NoRatio))
end

function s_CSM_PDD_OverrideData:_IsAttributeCompositionEqual(left, right)
  return nil ~= left and nil ~= right and left.BaseValue_NoRatio == right.BaseValue_NoRatio and left.ExtraValue_Multi_NoRatio == right.ExtraValue_Multi_NoRatio and left.ExtraValue_Add_NoRatio == right.ExtraValue_Add_NoRatio
end

function s_CSM_PDD_OverrideData:_GetCurrentBattleHPRatio(inst_id, fallback_attribute_map)
  if self.TeamDataSystem == nil or not self.TeamDataSystem:IsCharacterInCurrentTeam(inst_id) then
    return nil
  end
  local character_info
  if nil ~= _SP.OwningGameInstance and nil ~= UE.USPGameSystemManager and nil ~= UE.USPCharacterInfoFacade then
    local game_system_manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    if nil ~= game_system_manager then
      character_info = game_system_manager:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    end
  end
  if nil ~= character_info then
    local team_inst_id_list = character_info:GetCurrentTeamCharacterInstIDs()
    if nil ~= team_inst_id_list then
      for role_index = 1, team_inst_id_list:Num() do
        if team_inst_id_list:Get(role_index) == inst_id then
          local b_has, current_hp, current_max_hp = character_info:GetCharacterHealthInfo(role_index - 1)
          if b_has and type(current_hp) == "number" and type(current_max_hp) == "number" and current_max_hp > 0 then
            return math.max(0, math.min(current_hp / current_max_hp, 1))
          end
          break
        end
      end
    end
  end
  local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local current_hp_attribute = nil ~= fallback_attribute_map and fallback_attribute_map[attr_enum.HP] or nil
  local current_max_hp_attribute = nil ~= fallback_attribute_map and fallback_attribute_map[attr_enum.MAXHP] or nil
  if nil ~= current_hp_attribute and nil ~= current_max_hp_attribute and current_max_hp_attribute.Value > 0 then
    return math.max(0, math.min(current_hp_attribute.Value / current_max_hp_attribute.Value, 1))
  end
  return 1
end

function s_CSM_PDD_OverrideData:_ReconcileServerAttributeData(inst_id, source, override_id, protocol_attribute_list, defer_effective_apply)
  local inst_data_map = self._override_data_map[inst_id]
  local aggregate_data = nil ~= inst_data_map and inst_data_map[override_id] or nil
  if nil == aggregate_data then
    return false
  end
  local attr_enum_config = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local server_attribute_map = {}
  local server_hp_protocol_attribute
  for _, protocol_attribute in ipairs(protocol_attribute_list or {}) do
    local attr_enum = protocol_attribute.attrib_type
    if attr_enum == attr_enum_config.HP then
      server_hp_protocol_attribute = protocol_attribute
    elseif not self.ParentSubModule.OutsideAttribute:IsCurrentValueAttribute(attr_enum) then
      local server_attribute = self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeDataFromProtocol(protocol_attribute)
      if nil ~= server_attribute then
        server_attribute_map[attr_enum] = server_attribute
      end
    end
  end
  local fixed_attribute_id = aggregate_data.character_data.Fixed_Attribute_Id
  if nil ~= fixed_attribute_id then
    self.ParentSubModule.OutsideAttribute:FillFixedAttributeToMap(fixed_attribute_id, server_attribute_map)
  end
  local local_attribute_map = aggregate_data.attribute_data_map
  local compared_enum_map = self.ParentSubModule:BorrowTempTable()
  local changed = false
  local max_hp_changed = false
  for attr_enum in pairs(local_attribute_map) do
    if not self.ParentSubModule.OutsideAttribute:IsCurrentValueAttribute(attr_enum) then
      compared_enum_map[attr_enum] = true
    end
  end
  for attr_enum in pairs(server_attribute_map) do
    if not self.ParentSubModule.OutsideAttribute:IsCurrentValueAttribute(attr_enum) then
      compared_enum_map[attr_enum] = true
    end
  end
  for attr_enum in pairs(compared_enum_map) do
    local local_attribute = local_attribute_map[attr_enum]
    local server_attribute = server_attribute_map[attr_enum]
    if not self:_IsAttributeCompositionEqual(local_attribute, server_attribute) then
      changed = true
      if attr_enum == attr_enum_config.MAXHP then
        max_hp_changed = true
      end
      local attr_name = self.ParentSubModule.OutsideAttribute:GetAttributeName(attr_enum)
      _SP.Logger.LogWarn("[CharacterOverride] Server attribute mismatch, inst_id = %s, source = %s, override_id = %s, attribute = %s(%s), local = {%s}, server = {%s}", tostring(inst_id), tostring(source), tostring(override_id), tostring(attr_name), tostring(attr_enum), self:_GetComparableAttributeText(local_attribute), self:_GetComparableAttributeText(server_attribute))
    end
  end
  self.ParentSubModule:ReturnTempTable(compared_enum_map)
  if not changed then
    return false
  end
  local corrected_attribute_map = server_attribute_map
  local corrected_max_hp = max_hp_changed and corrected_attribute_map[attr_enum_config.MAXHP] or nil
  local corrected_hp_attribute
  if nil ~= corrected_max_hp then
    local current_hp_ratio = self:_GetCurrentBattleHPRatio(inst_id, local_attribute_map)
    if nil ~= current_hp_ratio then
      local corrected_hp = corrected_max_hp.Value * current_hp_ratio
      corrected_hp_attribute = self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeData(attr_enum_config.HP)
      if nil ~= corrected_hp_attribute then
        corrected_hp_attribute:SetModValueBase(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init, corrected_hp)
      end
    elseif nil ~= server_hp_protocol_attribute then
      corrected_hp_attribute = self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeDataFromProtocol(server_hp_protocol_attribute)
    end
  end
  for attr_enum, current_attribute in pairs(local_attribute_map) do
    if self.ParentSubModule.OutsideAttribute:IsCurrentValueAttribute(attr_enum) and (nil == corrected_hp_attribute or attr_enum ~= attr_enum_config.HP) then
      corrected_attribute_map[attr_enum] = self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeDataFromInstance(current_attribute)
    end
  end
  if nil ~= corrected_hp_attribute then
    corrected_attribute_map[attr_enum_config.HP] = corrected_hp_attribute
    aggregate_data.character_data.current_hp = corrected_hp_attribute.Value
  end
  aggregate_data.attribute_data_map = corrected_attribute_map
  aggregate_data.character_data:SetAttributeDataMap(_SP.SPUtil.MakeDeepConst(corrected_attribute_map))
  if not defer_effective_apply and self._effective_override_id_map[inst_id] == override_id and nil ~= self.OutsideAttributeSystem then
    self.OutsideAttributeSystem:ApplyOverrideAttributeDataMap(inst_id, corrected_attribute_map)
  end
  return true
end

function s_CSM_PDD_OverrideData:_UpsertServerCharacterOverride(protocol_data)
  if not (type(protocol_data) == "table" and self:IsValidCharacterOverrideSource(protocol_data.source)) or not self.CharacterDataSystem:HasCharacter(protocol_data.inst_id) then
    _SP.Logger.LogError("[CharacterOverride] Invalid server override record, data = %s", _SP.TableToString(protocol_data, 1))
    return false
  end
  local aggregate_data = self:_GetOrCreateAggregateData(protocol_data.inst_id, protocol_data.override_id, nil, true)
  if nil == aggregate_data then
    return false
  end
  local source_map = self._override_source_map[protocol_data.inst_id]
  local old_override_id = nil ~= source_map and source_map[protocol_data.source] or 0
  if old_override_id == protocol_data.override_id then
    self:_ReconcileServerAttributeData(protocol_data.inst_id, protocol_data.source, protocol_data.override_id, protocol_data.attrib_data)
    self:_RefreshTeamSnapshotForOverriddenCharacter(protocol_data.inst_id)
    return true
  end
  local old_effective_override_id = self._effective_override_id_map[protocol_data.inst_id] or 0
  if nil == source_map then
    source_map = {}
    self._override_source_map[protocol_data.inst_id] = source_map
  end
  local source_order_map = self._override_source_order_map[protocol_data.inst_id]
  if nil == source_order_map then
    source_order_map = {}
    self._override_source_order_map[protocol_data.inst_id] = source_order_map
  end
  if 0 == old_override_id then
    source_order_map[protocol_data.source] = self:_NextSourceInsertionSequence()
  end
  source_map[protocol_data.source] = protocol_data.override_id
  local attribute_changed = self:_ReconcileServerAttributeData(protocol_data.inst_id, protocol_data.source, protocol_data.override_id, protocol_data.attrib_data, true)
  self._source_delegate:Broadcast(protocol_data.inst_id, protocol_data.source, protocol_data.override_id, old_override_id)
  self:_RefreshEffectiveOverride(protocol_data.inst_id, protocol_data.source, old_effective_override_id)
  if attribute_changed and old_effective_override_id == self._effective_override_id_map[protocol_data.inst_id] and self._effective_override_id_map[protocol_data.inst_id] == protocol_data.override_id and nil ~= self.OutsideAttributeSystem then
    self.OutsideAttributeSystem:ApplyOverrideAttributeDataMap(protocol_data.inst_id, aggregate_data.attribute_data_map)
  end
  if 0 ~= old_override_id then
    self:_ReleaseAggregateDataIfUnused(protocol_data.inst_id, old_override_id)
  end
  self:_RefreshTeamSnapshotForOverriddenCharacter(protocol_data.inst_id)
  return true
end

function s_CSM_PDD_OverrideData:_ApplyServerFullSnapshot(data_list)
  local target_map = self.ParentSubModule:BorrowTempTable()
  for _, protocol_data in ipairs(data_list or {}) do
    if type(protocol_data) == "table" then
      local inst_target_map = target_map[protocol_data.inst_id]
      if nil == inst_target_map then
        inst_target_map = self.ParentSubModule:BorrowTempTable()
        target_map[protocol_data.inst_id] = inst_target_map
      end
      inst_target_map[protocol_data.source] = true
    end
  end
  local remove_list = self.ParentSubModule:BorrowTempTable()
  for inst_id, source_map in pairs(self._override_source_map) do
    for source in pairs(source_map) do
      if nil == target_map[inst_id] or not target_map[inst_id][source] then
        remove_list[#remove_list + 1] = inst_id
        remove_list[#remove_list + 1] = source
      end
    end
  end
  self.ParentSubModule:RecursiveReturnTempTable(target_map)
  for index = 1, #remove_list, 2 do
    self:StopCharacterOverride(remove_list[index], remove_list[index + 1])
  end
  self.ParentSubModule:ReturnTempTable(remove_list)
  for _, protocol_data in ipairs(data_list or {}) do
    self:_UpsertServerCharacterOverride(protocol_data)
  end
end

function s_CSM_PDD_OverrideData:_Response_Data(msg)
  local data_list = msg.data_list
  local data_count = type(data_list) == "table" and #data_list or 0
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:_Response_Data: result: %s, data_count: %s", tostring(msg.result), tostring(data_count))
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_OverrideData:_Response_Data", msg.result)
    return
  end
  self:_ApplyServerFullSnapshot(data_list)
end

function s_CSM_PDD_OverrideData:_Notify_Add(msg)
  local data_list = msg.data_list
  local data_count = type(data_list) == "table" and #data_list or 0
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:_Notify_Add: data_count: %s", tostring(data_count))
  for _, protocol_data in ipairs(data_list or {}) do
    self:_UpsertServerCharacterOverride(protocol_data)
  end
end

function s_CSM_PDD_OverrideData:_Notify_Remove(msg)
  local inst_id_list = msg.inst_id_list
  local inst_id_count = type(inst_id_list) == "table" and #inst_id_list or 0
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:_Notify_Remove: source: %s, inst_id_count: %s", tostring(msg.source), tostring(inst_id_count))
  if not self:IsValidCharacterOverrideSource(msg.source) then
    _SP.Logger.LogWarn("s_CSM_PDD_OverrideData:_Notify_Remove: Invalid source = %s", tostring(msg.source))
    return
  end
  for _, inst_id in ipairs(inst_id_list or {}) do
    self:StopCharacterOverride(inst_id, msg.source)
  end
end

function s_CSM_PDD_OverrideData:_LogConfigError(table_name, row_id, text, ...)
  _SP.Logger.LogCfgError(table_name, row_id, nil, "[CharacterOverride] " .. text, ...)
end

function s_CSM_PDD_OverrideData:GetCharacterOverrideConfig(override_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterOverrideTable, override_id)
  if nil == config and not try then
    self:_LogConfigError("P_CharacterOverrideTable", override_id, "override config not found by ID = %s", tostring(override_id))
  end
  return config
end

function s_CSM_PDD_OverrideData:_GetCharacterOverrideGroupConfig(override_group_id, character_id, try)
  local config_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterOverrideGroupTable)
  if nil == config_table then
    if not try then
      self:_LogConfigError("P_CharacterOverrideGroupTable", nil, "table not found")
    end
    return nil
  end
  local matched_config
  for _, config in pairs(config_table) do
    if config.OverrideGroupID == override_group_id and config.CharacterID == character_id then
      matched_config = config
      break
    end
  end
  if nil == matched_config and not try then
    self:_LogConfigError("P_CharacterOverrideGroupTable", nil, "character mapping not found, OverrideGroupID = %s, CharacterID = %s", tostring(override_group_id), tostring(character_id))
  end
  return matched_config
end

function s_CSM_PDD_OverrideData:_GetTrainingGroupConfig(training_group_id, try)
  if self.CharacterTempDataSystem == nil then
    if not try then
      self:_LogConfigError("P_TmpTrainingGroupTable", nil, "CharacterTempData system not found")
    end
    return nil
  end
  return self.CharacterTempDataSystem:GetTmpTrainingGroupConfig(training_group_id, try)
end

function s_CSM_PDD_OverrideData:ResolveCharacterOverrideConfig(override_id, character_id, try)
  local override_config = self:GetCharacterOverrideConfig(override_id, try)
  if nil == override_config then
    return nil, nil, nil
  end
  local group_config = self:_GetCharacterOverrideGroupConfig(override_config.OverrideGroupID, character_id, try)
  if nil == group_config then
    return override_config, nil, nil
  end
  local training_config = self:_GetTrainingGroupConfig(group_config.TrainingGroupID, try)
  if nil == training_config and not try then
    self:_LogConfigError("P_TmpTrainingGroupTable", group_config.TrainingGroupID, "training config not found, override ID = %s, CharacterID = %s, WorldLevel = %s", tostring(override_id), tostring(character_id), tostring(math.max(_SP.NetWork:GetWorldLevelCur(), 1)))
  end
  return override_config, group_config, training_config
end

function s_CSM_PDD_OverrideData:_GetTmpTalentNodeLevelMap(data_id, try, out_node_level_map)
  local config_table = self.CharacterTempDataSystem:GetTmpTalentTable(try)
  if nil == config_table then
    return nil
  end
  local node_level_map = out_node_level_map or {}
  for _, config in pairs(config_table) do
    if config.DataID == data_id and type(config.NodeID) == "number" and "number" == type(config.Level) then
      if nil ~= node_level_map[config.NodeID] then
        self:_LogConfigError("P_TmpTalentTable", config.ID, "duplicate node ID = %s in DataID = %s", tostring(config.NodeID), tostring(data_id))
        return nil
      end
      node_level_map[config.NodeID] = config.Level
    end
  end
  if nil == next(node_level_map) and not try then
    self:_LogConfigError("P_TmpTalentTable", data_id, "talent data not found by DataID = %s", tostring(data_id))
  end
  return nil ~= next(node_level_map) and node_level_map or nil
end

function s_CSM_PDD_OverrideData:_IsOverrideHigherPriority(left_override_id, right_override_id)
  if left_override_id == right_override_id then
    return false
  end
  local left_config = self:GetCharacterOverrideConfig(left_override_id, true)
  local right_config = self:GetCharacterOverrideConfig(right_override_id, true)
  if nil == left_config then
    return false
  elseif nil == right_config then
    return true
  end
  local left_priority = left_config.Priority or 0
  local right_priority = right_config.Priority or 0
  if left_priority ~= right_priority then
    return left_priority > right_priority
  end
  return right_override_id < left_override_id
end

function s_CSM_PDD_OverrideData:_NextSourceInsertionSequence()
  self._source_insertion_sequence = self._source_insertion_sequence + 1
  return self._source_insertion_sequence
end

function s_CSM_PDD_OverrideData:_GetEarliestSourceForOverride(inst_id, override_id)
  local source_map = self._override_source_map[inst_id]
  local source_order_map = self._override_source_order_map[inst_id]
  if nil == source_map or nil == source_order_map then
    return nil
  end
  local earliest_source
  local earliest_sequence = math.huge
  for source, source_override_id in pairs(source_map) do
    local sequence = source_order_map[source]
    if source_override_id == override_id and nil ~= sequence and earliest_sequence > sequence then
      earliest_source = source
      earliest_sequence = sequence
    end
  end
  return earliest_source
end

function s_CSM_PDD_OverrideData:_SelectEffectiveOverride(inst_id)
  local source_map = self._override_source_map[inst_id]
  if nil == source_map then
    return 0, nil
  end
  local effective_override_id = 0
  for _, override_id in pairs(source_map) do
    if 0 == effective_override_id or self:_IsOverrideHigherPriority(override_id, effective_override_id) then
      effective_override_id = override_id
    end
  end
  if 0 == effective_override_id then
    return 0, nil
  end
  return effective_override_id, self:_GetEarliestSourceForOverride(inst_id, effective_override_id)
end

local STRATEGY_FIELD_LIST = {
  "LevelOverrideStrategy",
  "MotiveIDOverrideStrategy",
  "MotiveTrainingOverrideStrategy",
  "MainEquipOverrideStrategy",
  "SubEquipOverrideStrategy",
  "TalentOverrideStrategy",
  "ConstellationOverrideStrategy",
  "HPOverrideStrategy"
}

function s_CSM_PDD_OverrideData:_HasAnyOverrideStrategy(override_config)
  local strategy = _SP.DataManager.DataEnumTypeConfig.CharacterOverrideStrategy
  for _, field_name in ipairs(STRATEGY_FIELD_LIST) do
    if nil ~= override_config[field_name] and override_config[field_name] ~= strategy.None then
      return true
    end
  end
  return false
end

function s_CSM_PDD_OverrideData:_BuildBaselineState(formal_character_data, character_id, out_state)
  local state = out_state or {}
  state.level = nil ~= formal_character_data and formal_character_data.level or self.ParentSubModule.CharacterDataClass.MIN_LEVEL
  state.talent_level_map = nil ~= out_state and self.ParentSubModule:BorrowTempTable() or {}
  state.constellation_level = 0
  state.equipment_state_map = nil ~= out_state and self.ParentSubModule:BorrowTempTable() or {}
  if nil == formal_character_data then
    return state
  end
  local talent_template = self.TalentDataSystem:GetCharacterTalentTemplateData(character_id, true)
  if nil ~= talent_template then
    for node_id in pairs(talent_template.SkillNodeTemplateMap) do
      local level = self.TalentDataSystem:GetNodeLevelDetails(formal_character_data.inst_id, node_id)
      state.talent_level_map[node_id] = level
    end
    for node_id in pairs(talent_template.AttributeNodeTemplateMap) do
      local level = self.TalentDataSystem:GetNodeLevelDetails(formal_character_data.inst_id, node_id)
      state.talent_level_map[node_id] = level
    end
  end
  state.constellation_level = self.ConstellationDataSystem:GetCharacterConstellationLevel(formal_character_data.inst_id)
  local motive_data = self.MotiveDataSystem:GetCharacterMotiveData(formal_character_data.inst_id)
  if nil ~= motive_data then
    state.motive = nil ~= out_state and self.ParentSubModule:BorrowTempTable() or {}
    state.motive.motive_id = motive_data.ID
    state.motive.level = motive_data.Level
    state.motive.refine = motive_data.Refine
    state.motive.break_level = motive_data.Break
  end
  local equipment_data = self.EquipmentDataSystem:GetCharacterEquipmentData(formal_character_data.inst_id, true)
  if nil ~= equipment_data then
    for slot, equipped_data in pairs(equipment_data.EquipmentDataMap) do
      local equipment_state = nil ~= out_state and self.ParentSubModule:BorrowTempTable() or {}
      equipment_state.equipment_id = equipped_data.TID
      equipment_state.refine_level_array = nil ~= equipped_data.RefineLevels and _SP.CopyTable(equipped_data.RefineLevels, nil ~= out_state and self.ParentSubModule:BorrowTempTable() or {}) or nil
      equipment_state.enchant_ids = _SP.CopyTable(equipped_data.EnchantIDs, nil ~= out_state and self.ParentSubModule:BorrowTempTable() or {})
      equipment_state.enchant_levels = _SP.CopyTable(equipped_data.EnchantLevels, nil ~= out_state and self.ParentSubModule:BorrowTempTable() or {})
      state.equipment_state_map[slot] = equipment_state
    end
  end
  return state
end

function s_CSM_PDD_OverrideData:_IsAlwaysStrategy(strategy)
  return strategy == _SP.DataManager.DataEnumTypeConfig.CharacterOverrideStrategy.Always
end

function s_CSM_PDD_OverrideData:_IsEnhanceStrategy(strategy)
  return strategy == _SP.DataManager.DataEnumTypeConfig.CharacterOverrideStrategy.Enhance
end

function s_CSM_PDD_OverrideData:_ApplyLevelOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local configured_level = training_config.Level
  if type(configured_level) ~= "number" or configured_level <= 0 then
    self:_LogConfigError("P_TmpTrainingGroupTable", training_config.ID, "invalid Level = %s", tostring(configured_level))
    return false
  end
  if self:_IsAlwaysStrategy(strategy) then
    state.level = configured_level
    return true
  elseif configured_level > state.level then
    state.level = configured_level
    return true
  end
  return false
end

function s_CSM_PDD_OverrideData:_ApplyTalentOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local configured_level_map = self.ParentSubModule:BorrowTempTable()
  if self:_GetTmpTalentNodeLevelMap(training_config.TalentDataID, false, configured_level_map) == nil then
    self.ParentSubModule:ReturnTempTable(configured_level_map)
    return false
  end
  local applied = false
  for node_id, configured_level in pairs(configured_level_map) do
    local current_level = state.talent_level_map[node_id] or 0
    if self:_IsAlwaysStrategy(strategy) then
      state.talent_level_map[node_id] = configured_level
      applied = true
    elseif configured_level > current_level then
      state.talent_level_map[node_id] = configured_level
      applied = true
    end
  end
  self.ParentSubModule:ReturnTempTable(configured_level_map)
  return applied
end

function s_CSM_PDD_OverrideData:_ApplyConstellationOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local configured_level = training_config.Constellation
  if training_config.ConstellationType == _SP.DataManager.DataEnumTypeConfig.TmpCharacterConstellationType.Mapping then
    configured_level = state.constellation_level
  end
  if type(configured_level) ~= "number" or configured_level < 0 then
    self:_LogConfigError("P_TmpTrainingGroupTable", training_config.ID, "invalid Constellation = %s", tostring(configured_level))
    return false
  end
  if self:_IsAlwaysStrategy(strategy) then
    state.constellation_level = configured_level
    return true
  elseif configured_level > state.constellation_level then
    state.constellation_level = configured_level
    return true
  end
  return false
end

function s_CSM_PDD_OverrideData:_ApplyMotiveIDOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local motive_config = self.CharacterTempDataSystem:GetTmpMotiveConfig(training_config.MotiveDataID, true)
  if nil == motive_config or type(motive_config.MotiveID) ~= "number" or motive_config.MotiveID <= 0 then
    return false
  end
  if self:_IsAlwaysStrategy(strategy) or nil == state.motive then
    local level = self.MotiveDataSystem:GetMinLevel()
    state.motive = state.motive or self.ParentSubModule:BorrowTempTable()
    state.motive.motive_id = motive_config.MotiveID
    state.motive.level = level
    state.motive.refine = self.MotiveDataSystem:GetMinRefine()
    state.motive.break_level = self.MotiveDataSystem:GetBreakLevelByMotiveLevel(level)
    return true
  end
  return false
end

function s_CSM_PDD_OverrideData:_ApplyMotiveTrainingOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local motive_config = self.CharacterTempDataSystem:GetTmpMotiveConfig(training_config.MotiveDataID, true)
  if nil == motive_config or nil == state.motive then
    return false
  end
  local configured_level = motive_config.Level or self.MotiveDataSystem:GetMinLevel()
  local configured_refine = motive_config.Refine or self.MotiveDataSystem:GetMinRefine()
  local applied = self:_IsAlwaysStrategy(strategy)
  if self:_IsAlwaysStrategy(strategy) then
    state.motive.level = configured_level
    state.motive.refine = configured_refine
  else
    if configured_level > state.motive.level then
      state.motive.level = configured_level
      applied = true
    end
    if configured_refine > state.motive.refine then
      state.motive.refine = configured_refine
      applied = true
    end
  end
  state.motive.break_level = self.MotiveDataSystem:GetBreakLevelByMotiveLevel(state.motive.level)
  return applied
end

function s_CSM_PDD_OverrideData:_ApplyMainEquipmentOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local equipment_config = self.CharacterTempDataSystem:GetTmpMainEquipmentConfig(training_config.MainEquipmentDataID, true)
  if nil == equipment_config or type(equipment_config.EquipmentID) ~= "number" or equipment_config.EquipmentID <= 0 then
    return false
  end
  local slot = self.EquipmentDataSystem:GetMainEquipmentSlot()
  if self:_IsAlwaysStrategy(strategy) or nil == state.equipment_state_map[slot] then
    local equipment_state = state.equipment_state_map[slot] or self.ParentSubModule:BorrowTempTable()
    if nil ~= equipment_state.refine_level_array then
      self.ParentSubModule:ReturnTempTable(equipment_state.refine_level_array)
    end
    if nil ~= equipment_state.enchant_ids then
      self.ParentSubModule:ReturnTempTable(equipment_state.enchant_ids)
    end
    if nil ~= equipment_state.enchant_levels then
      self.ParentSubModule:ReturnTempTable(equipment_state.enchant_levels)
    end
    equipment_state.equipment_id = equipment_config.EquipmentID
    equipment_state.refine_level_array = nil ~= equipment_config.RefineLevel and _SP.CopyTable(equipment_config.RefineLevel, self.ParentSubModule:BorrowTempTable()) or nil
    equipment_state.enchant_ids = self.ParentSubModule:BorrowTempTable()
    equipment_state.enchant_levels = self.ParentSubModule:BorrowTempTable()
    local enchant_id_list = equipment_config.EnchantID
    local enchant_level_list = equipment_config.EnchantLevel
    local enchant_id_count = nil ~= enchant_id_list and #enchant_id_list or 0
    local enchant_level_count = nil ~= enchant_level_list and #enchant_level_list or 0
    if enchant_id_count ~= enchant_level_count then
      self:_LogConfigError("P_TmpMainEquipmentTable", equipment_config.ID, "EnchantID count = %s does not match EnchantLevel count = %s, missing levels use 0", tostring(enchant_id_count), tostring(enchant_level_count))
    end
    if enchant_id_count > 4 then
      self:_LogConfigError("P_TmpMainEquipmentTable", equipment_config.ID, "EnchantID count = %s exceeds four slots, extra entries ignored", tostring(enchant_id_count))
    end
    local used_enchant_id_map = self.ParentSubModule:BorrowTempTable()
    for index = 1, 4 do
      local enchant_id = nil ~= enchant_id_list and enchant_id_list[index] or 0
      local enchant_level = nil ~= enchant_level_list and enchant_level_list[index] or 0
      if 0 == enchant_id and 0 ~= enchant_level then
        self:_LogConfigError("P_TmpMainEquipmentTable", equipment_config.ID, "slot %s has EnchantLevel = %s without EnchantID", tostring(index), tostring(enchant_level))
        enchant_level = 0
      elseif 0 ~= enchant_id and used_enchant_id_map[enchant_id] then
        self:_LogConfigError("P_TmpMainEquipmentTable", equipment_config.ID, "duplicate EnchantID = %s at slot %s, slot skipped", tostring(enchant_id), tostring(index))
        enchant_id = 0
        enchant_level = 0
      elseif 0 ~= enchant_id then
        used_enchant_id_map[enchant_id] = true
      end
      equipment_state.enchant_ids[index] = enchant_id
      equipment_state.enchant_levels[index] = enchant_level
    end
    self.ParentSubModule:ReturnTempTable(used_enchant_id_map)
    state.equipment_state_map[slot] = equipment_state
    return true
  end
  return false
end

function s_CSM_PDD_OverrideData:_ApplySubEquipmentOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local applied = false
  for index = 1, 4 do
    local key = "SubEquipmentID" .. tostring(index)
    local sub_equipment_data_id = training_config[key]
    if type(sub_equipment_data_id) == "number" and sub_equipment_data_id > 0 then
      local sub_equipment_data_cfg = self.CharacterTempDataSystem:GetTmpSubEquipmentConfig(sub_equipment_data_id, true)
      if nil == sub_equipment_data_cfg then
        self:_LogConfigError("P_TmpSubEquipmentTable", sub_equipment_data_id, "%s row not found, TrainingGroupID = %s", key, tostring(training_config.ID))
      elseif "number" ~= type(sub_equipment_data_cfg.EquipmentID) or sub_equipment_data_cfg.EquipmentID <= 0 then
        self:_LogConfigError("P_TmpSubEquipmentTable", sub_equipment_data_id, "invalid EquipmentID = %s", tostring(sub_equipment_data_cfg.EquipmentID))
      else
        local equipment_id = sub_equipment_data_cfg.EquipmentID
        local slot = self.EquipmentDataSystem:GetEquipmentSlotID(equipment_id)
        if nil ~= slot and (self:_IsAlwaysStrategy(strategy) or nil == state.equipment_state_map[slot]) then
          local equipment_state = state.equipment_state_map[slot] or self.ParentSubModule:BorrowTempTable()
          if nil ~= equipment_state.refine_level_array then
            self.ParentSubModule:ReturnTempTable(equipment_state.refine_level_array)
          end
          if nil ~= equipment_state.enchant_ids then
            self.ParentSubModule:ReturnTempTable(equipment_state.enchant_ids)
          end
          if nil ~= equipment_state.enchant_levels then
            self.ParentSubModule:ReturnTempTable(equipment_state.enchant_levels)
          end
          _SP.SPUtil.ResetTable(equipment_state)
          equipment_state.equipment_id = equipment_id
          equipment_state.refine_level_array = nil ~= sub_equipment_data_cfg.RefineLevel and _SP.CopyTable(sub_equipment_data_cfg.RefineLevel, self.ParentSubModule:BorrowTempTable()) or nil
          state.equipment_state_map[slot] = equipment_state
          applied = true
        end
      end
    end
  end
  return applied
end

function s_CSM_PDD_OverrideData:_GetNormalizedHPRate(training_config)
  local hp_rate = nil ~= training_config and training_config.HPRate or nil
  if nil == hp_rate or 0 == hp_rate then
    return 10000
  end
  if type(hp_rate) ~= "number" or hp_rate < 0 then
    self:_LogConfigError("P_TmpTrainingGroupTable", nil ~= training_config and training_config.ID or nil, "invalid HPRate = %s", tostring(hp_rate))
    return nil
  end
  return hp_rate
end

function s_CSM_PDD_OverrideData:_ApplyHPOverride(state, training_config, strategy)
  if not self:_IsAlwaysStrategy(strategy) and not self:_IsEnhanceStrategy(strategy) then
    return false
  end
  local hp_rate = self:_GetNormalizedHPRate(training_config)
  if nil == hp_rate then
    return false
  end
  state.hp_override_strategy = strategy
  state.hp_rate = hp_rate
  return true
end

function s_CSM_PDD_OverrideData:_ApplyAllOverrideSteps(state, override_config, training_config)
  local applied = false
  applied = self:_ApplyLevelOverride(state, training_config, override_config.LevelOverrideStrategy) or applied
  applied = self:_ApplyTalentOverride(state, training_config, override_config.TalentOverrideStrategy) or applied
  applied = self:_ApplyConstellationOverride(state, training_config, override_config.ConstellationOverrideStrategy) or applied
  applied = self:_ApplyMotiveIDOverride(state, training_config, override_config.MotiveIDOverrideStrategy) or applied
  applied = self:_ApplyMotiveTrainingOverride(state, training_config, override_config.MotiveTrainingOverrideStrategy) or applied
  applied = self:_ApplyMainEquipmentOverride(state, training_config, override_config.MainEquipOverrideStrategy) or applied
  applied = self:_ApplySubEquipmentOverride(state, training_config, override_config.SubEquipOverrideStrategy) or applied
  applied = self:_ApplyHPOverride(state, training_config, override_config.HPOverrideStrategy) or applied
  return applied
end

function s_CSM_PDD_OverrideData:_MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
  for attr_enum, source_data in pairs(source_attribute_map or {}) do
    local target_data = target_attribute_map[attr_enum]
    if nil == target_data then
      target_data = self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeData(attr_enum)
      target_attribute_map[attr_enum] = target_data
    end
    if nil ~= target_data then
      target_data:AddModValueBase(attr_source, source_data.BaseValue, true)
      target_data:AddModValueAdd(attr_source, source_data.ExtraValue_Add, true)
      target_data:AddModValueMulti(attr_source, source_data.ExtraValue_Multi_NoRatio, true)
    end
  end
end

function s_CSM_PDD_OverrideData:_MergeBattleAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
  self.ParentSubModule.OutsideAttribute:MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
end

function s_CSM_PDD_OverrideData:_MergeAttributeValueMap(target_attribute_map, value_map, attr_source)
  for any_attr_enum, value in pairs(value_map or {}) do
    local base_attr_enum = self.ParentSubModule.OutsideAttribute:GetAttributeBaseEnum(any_attr_enum)
    if nil ~= base_attr_enum then
      local target_data = target_attribute_map[base_attr_enum]
      if nil == target_data then
        target_data = self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeData(base_attr_enum)
        target_attribute_map[base_attr_enum] = target_data
      end
      if nil ~= target_data then
        target_data:AddModValue(any_attr_enum, attr_source, value, true)
      end
    end
  end
end

function s_CSM_PDD_OverrideData:_RefreshAttributeDataMap(attribute_data_map)
  for _, attribute_data in pairs(attribute_data_map) do
    attribute_data:RefreshValue()
  end
end

function s_CSM_PDD_OverrideData:_AccumulateEquipmentEnchantSkillLevels(equipment_or_config, out_skill_type_level_map)
  if nil == equipment_or_config then
    return
  end
  local enchant_ids = equipment_or_config.EnchantIDs or equipment_or_config.EnchantID
  local enchant_levels = equipment_or_config.EnchantLevels or equipment_or_config.EnchantLevel
  for slot_index = 1, 4 do
    local enchant_id = nil ~= enchant_ids and enchant_ids[slot_index] or 0
    if type(enchant_id) == "number" and enchant_id > 0 then
      local enchant_config = self.EquipmentDataSystem:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
      if nil ~= enchant_config then
        local level = nil ~= enchant_levels and enchant_levels[slot_index] or 0
        local factor = self.EquipmentDataSystem:GetMainEquipmentEnchantLevelFactor(enchant_config.UpgradeID, level or 0) or 10000
        for index, skill_type in ipairs(enchant_config.SkillType or {}) do
          local skill_level = math.floor(((enchant_config.SkillLevel or {})[index] or 0) * factor * 1.0E-4)
          out_skill_type_level_map[skill_type] = (out_skill_type_level_map[skill_type] or 0) + skill_level
        end
      end
    end
  end
end

function s_CSM_PDD_OverrideData:_GetEquipmentEnchantSkillLevel(equipment_or_config, target_skill_type)
  if nil == equipment_or_config then
    return 0
  end
  local enchant_ids = equipment_or_config.EnchantIDs or equipment_or_config.EnchantID
  local enchant_levels = equipment_or_config.EnchantLevels or equipment_or_config.EnchantLevel
  local total_level = 0
  for slot_index = 1, 4 do
    local enchant_id = nil ~= enchant_ids and enchant_ids[slot_index] or 0
    if type(enchant_id) == "number" and enchant_id > 0 then
      local enchant_config = self.EquipmentDataSystem:GetMainEquipmentEnchantPublicConfig(enchant_id, true)
      if nil ~= enchant_config then
        local level = nil ~= enchant_levels and enchant_levels[slot_index] or 0
        local factor = self.EquipmentDataSystem:GetMainEquipmentEnchantLevelFactor(enchant_config.UpgradeID, level or 0) or 10000
        for index, skill_type in ipairs(enchant_config.SkillType or {}) do
          if skill_type == target_skill_type then
            total_level = total_level + math.floor(((enchant_config.SkillLevel or {})[index] or 0) * factor * 1.0E-4)
          end
        end
      end
    end
  end
  return total_level
end

function s_CSM_PDD_OverrideData:_BuildTalentExtraLevelMap(character_id, state, equipment_data, out_node_extra_level_map)
  local skill_type_extra_map = self.ParentSubModule:BorrowTempTable()
  local constellation_data = self.ConstellationDataSystem:BuildConstellationDataByLevel(character_id, state.constellation_level)
  for skill_type, extra_level in pairs(nil ~= constellation_data and constellation_data.skill_extra_level_map or {}) do
    skill_type_extra_map[skill_type] = extra_level
  end
  local main_slot = self.EquipmentDataSystem:GetMainEquipmentSlot()
  local main_equipment = equipment_data:GetEquipmentInSlot(main_slot)
  self:_AccumulateEquipmentEnchantSkillLevels(main_equipment, skill_type_extra_map)
  local node_extra_level_map = out_node_extra_level_map or {}
  local template = self.TalentDataSystem:GetCharacterTalentTemplateData(character_id, true)
  for node_id, node_template in pairs(nil ~= template and template.SkillNodeTemplateMap or {}) do
    node_extra_level_map[node_id] = skill_type_extra_map[node_template.SkillType] or 0
  end
  self.ParentSubModule:ReturnTempTable(skill_type_extra_map)
  return node_extra_level_map
end

function s_CSM_PDD_OverrideData:_ApplyGeneratedCurrentValues(character_data, attribute_data_map, hp_override_strategy, hp_rate)
  local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local formal_attribute_map = self.OutsideAttributeSystem ~= nil and self.OutsideAttributeSystem:GetFormalAttributeDataMap(character_data.inst_id, true) or nil
  local formal_hp = nil ~= formal_attribute_map and formal_attribute_map[attr_enum.HP] or nil
  local formal_max_hp = nil ~= formal_attribute_map and formal_attribute_map[attr_enum.MAXHP] or nil
  local new_max_hp = attribute_data_map[attr_enum.MAXHP]
  local hp_ratio = 1
  if nil ~= formal_hp and nil ~= formal_max_hp and formal_max_hp.Value > 0 then
    hp_ratio = math.max(0, math.min(formal_hp.Value / formal_max_hp.Value, 1))
  end
  if self:_IsAlwaysStrategy(hp_override_strategy) then
    hp_ratio = hp_rate * 1.0E-4
  elseif self:_IsEnhanceStrategy(hp_override_strategy) then
    hp_ratio = math.max(hp_ratio, hp_rate * 1.0E-4)
  end
  hp_ratio = math.max(0, math.min(hp_ratio, 1))
  character_data.current_hp = nil ~= new_max_hp and new_max_hp.Value * hp_ratio or 0
  local formal_liquid = nil ~= formal_attribute_map and formal_attribute_map[attr_enum.PERMANENT_LIQUID] or nil
  character_data.permanent_liquid = nil ~= formal_liquid and formal_liquid.Value or -1
  self.CharacterDataSystem:FillCharacterCurrentValueAttributeDataMap(attribute_data_map, character_data.current_hp, character_data.permanent_liquid)
end

function s_CSM_PDD_OverrideData:_BuildAggregateData(inst_id, character_id, override_id, formal_character_data, options, server_authoritative)
  local override_config, _, training_config = self:ResolveCharacterOverrideConfig(override_id, character_id, false)
  if nil == override_config or nil == training_config then
    return nil
  end
  if not self:_HasAnyOverrideStrategy(override_config) then
    self:_LogConfigError("P_CharacterOverrideTable", override_id, "all override strategies are None")
    return nil
  end
  local state = self:_BuildBaselineState(formal_character_data, character_id, self.ParentSubModule:BorrowTempTable())
  local applied = self:_ApplyAllOverrideSteps(state, override_config, training_config)
  if not applied and not server_authoritative then
    self.ParentSubModule:RecursiveReturnTempTable(state)
    return nil
  end
  local character_data, level_attribute_data_map = self.CharacterDataSystem:BuildCharacterDataByLevel(character_id, state.level, inst_id)
  if nil == character_data or nil == level_attribute_data_map then
    self.ParentSubModule:RecursiveReturnTempTable(state)
    return nil
  end
  local constellation_data = self.ConstellationDataSystem:BuildConstellationDataByLevel(character_id, state.constellation_level)
  local equipment_data, equipment_attribute_map = self.EquipmentDataSystem:BuildCharacterEquipmentDataByState(inst_id, state.equipment_state_map)
  local node_extra_level_map = self:_BuildTalentExtraLevelMap(character_id, state, equipment_data, self.ParentSubModule:BorrowTempTable())
  local talent_data, skill_data_list, talent_attribute_value_map = self.TalentDataSystem:BuildTalentDataByState(inst_id, character_id, state.talent_level_map, node_extra_level_map)
  self.ParentSubModule:ReturnTempTable(node_extra_level_map)
  local motive_data
  if nil ~= state.motive then
    motive_data = self.MotiveDataSystem:BuildMotiveDataByState(state.motive.motive_id, state.motive.level, state.motive.refine, state.motive.break_level, inst_id)
  end
  character_data.motive_uniq_id = nil ~= motive_data and motive_data.UniqueID or 0
  local outside_attribute_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource
  local talent_attribute_data_map = {}
  self:_MergeAttributeValueMap(talent_attribute_data_map, talent_attribute_value_map, outside_attribute_source.Talent)
  self:_RefreshAttributeDataMap(talent_attribute_data_map)
  local constellation_attribute_data_map = {}
  self:_MergeAttributeValueMap(constellation_attribute_data_map, nil ~= constellation_data and constellation_data.attribute_value_map or nil, outside_attribute_source.Constellation)
  self:_RefreshAttributeDataMap(constellation_attribute_data_map)
  local motive_attribute_data_map = {}
  self:_MergeAttributeDataMap(motive_attribute_data_map, nil ~= motive_data and motive_data.AttributeMap or nil, outside_attribute_source.Motive)
  self:_RefreshAttributeDataMap(motive_attribute_data_map)
  local equipment_attribute_data_map = {}
  self:_MergeAttributeDataMap(equipment_attribute_data_map, equipment_attribute_map, outside_attribute_source.Equipment)
  self:_RefreshAttributeDataMap(equipment_attribute_data_map)
  local attribute_data_map = {}
  self:_MergeBattleAttributeDataMap(attribute_data_map, level_attribute_data_map, outside_attribute_source.Level)
  self:_MergeBattleAttributeDataMap(attribute_data_map, talent_attribute_data_map, outside_attribute_source.Talent)
  self:_MergeBattleAttributeDataMap(attribute_data_map, constellation_attribute_data_map, outside_attribute_source.Constellation)
  self:_MergeBattleAttributeDataMap(attribute_data_map, nil ~= motive_data and motive_data.AttributeMap or nil, outside_attribute_source.Motive)
  self:_MergeBattleAttributeDataMap(attribute_data_map, equipment_attribute_map, outside_attribute_source.Equipment)
  self.CharacterDataSystem:FinalizeCharacterAttributeDataMap(character_id, attribute_data_map)
  self:_ApplyGeneratedCurrentValues(character_data, attribute_data_map, state.hp_override_strategy, state.hp_rate)
  character_data:SetAttributeDataMap(_SP.SPUtil.MakeDeepConst(attribute_data_map))
  local aggregate_data = {
    inst_id = inst_id,
    character_id = character_id,
    override_id = override_id,
    character_data = character_data,
    talent_data = talent_data,
    skill_data_list = skill_data_list,
    motive_data = motive_data,
    equipment_data = equipment_data,
    constellation_data = constellation_data,
    level_attribute_data_map = level_attribute_data_map,
    talent_attribute_data_map = talent_attribute_data_map,
    constellation_attribute_data_map = constellation_attribute_data_map,
    motive_attribute_data_map = motive_attribute_data_map,
    equipment_attribute_data_map = equipment_attribute_data_map,
    attribute_data_map = attribute_data_map
  }
  self.ParentSubModule:RecursiveReturnTempTable(state)
  return aggregate_data
end

function s_CSM_PDD_OverrideData:_GetOrCreateAggregateData(inst_id, override_id, options, server_authoritative)
  local inst_data_map = self._override_data_map[inst_id]
  local aggregate_data = nil ~= inst_data_map and inst_data_map[override_id] or nil
  if nil ~= aggregate_data then
    return aggregate_data
  end
  local formal_character_data = self.CharacterDataSystem:GetCharacterBaseInfo(inst_id)
  if nil == formal_character_data then
    return nil
  end
  aggregate_data = self:_BuildAggregateData(inst_id, formal_character_data.character_id, override_id, formal_character_data, options, server_authoritative)
  if nil ~= aggregate_data then
    if nil == inst_data_map then
      inst_data_map = {}
      self._override_data_map[inst_id] = inst_data_map
    end
    inst_data_map[override_id] = aggregate_data
  end
  return aggregate_data
end

function s_CSM_PDD_OverrideData:_ReleaseAggregateDataIfUnused(inst_id, override_id)
  local source_map = self._override_source_map[inst_id]
  for _, source_override_id in pairs(source_map or {}) do
    if source_override_id == override_id then
      return
    end
  end
  local inst_data_map = self._override_data_map[inst_id]
  if nil ~= inst_data_map then
    inst_data_map[override_id] = nil
    if nil == next(inst_data_map) then
      self._override_data_map[inst_id] = nil
    end
  end
end

function s_CSM_PDD_OverrideData:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  local formal_character_data = self.CharacterDataSystem:GetCharacterBaseInfo(inst_id)
  if nil == formal_character_data then
    return nil, nil, nil
  end
  local override_config, _, training_config = self:ResolveCharacterOverrideConfig(override_id, formal_character_data.character_id, false)
  if nil == override_config or nil == training_config then
    return nil, nil, nil
  end
  if not self:_HasAnyOverrideStrategy(override_config) then
    self:_LogConfigError("P_CharacterOverrideTable", override_id, "all override strategies are None")
    return nil, nil, nil
  end
  return formal_character_data, override_config, training_config
end

local CHARACTER_OVERRIDE_PART = {
  Level = 1,
  Talent = 2,
  Constellation = 3,
  MotiveID = 4,
  MotiveTraining = 5,
  MainEquipment = 6,
  SubEquipment = 7,
  HP = 8
}

function s_CSM_PDD_OverrideData:_IsCharacterOverridePartCanApply(state, override_config, training_config, part)
  if part == CHARACTER_OVERRIDE_PART.Level then
    return self:_ApplyLevelOverride(state, training_config, override_config.LevelOverrideStrategy)
  elseif part == CHARACTER_OVERRIDE_PART.Talent then
    return self:_ApplyTalentOverride(state, training_config, override_config.TalentOverrideStrategy)
  elseif part == CHARACTER_OVERRIDE_PART.Constellation then
    return self:_ApplyConstellationOverride(state, training_config, override_config.ConstellationOverrideStrategy)
  elseif part == CHARACTER_OVERRIDE_PART.MotiveID then
    return self:_ApplyMotiveIDOverride(state, training_config, override_config.MotiveIDOverrideStrategy)
  elseif part == CHARACTER_OVERRIDE_PART.MotiveTraining then
    self:_ApplyMotiveIDOverride(state, training_config, override_config.MotiveIDOverrideStrategy)
    return self:_ApplyMotiveTrainingOverride(state, training_config, override_config.MotiveTrainingOverrideStrategy)
  elseif part == CHARACTER_OVERRIDE_PART.MainEquipment then
    return self:_ApplyMainEquipmentOverride(state, training_config, override_config.MainEquipOverrideStrategy)
  elseif part == CHARACTER_OVERRIDE_PART.SubEquipment then
    return self:_ApplySubEquipmentOverride(state, training_config, override_config.SubEquipOverrideStrategy)
  elseif part == CHARACTER_OVERRIDE_PART.HP then
    return self:_ApplyHPOverride(state, training_config, override_config.HPOverrideStrategy)
  end
  return false
end

function s_CSM_PDD_OverrideData:_BuildCharacterOverridePartBaselineState(formal_character_data, part)
  if part == CHARACTER_OVERRIDE_PART.MainEquipment or part == CHARACTER_OVERRIDE_PART.SubEquipment then
    return self:_BuildCharacterOverridePreviewEquipmentState(formal_character_data)
  end
  local state = self.ParentSubModule:BorrowTempTable()
  if part == CHARACTER_OVERRIDE_PART.Level then
    state.level = formal_character_data.level
  elseif part == CHARACTER_OVERRIDE_PART.Talent then
    state.talent_level_map = self.ParentSubModule:BorrowTempTable()
    local talent_template = self.TalentDataSystem:GetCharacterTalentTemplateData(formal_character_data.character_id, true)
    for node_id in pairs(nil ~= talent_template and talent_template.SkillNodeTemplateMap or {}) do
      state.talent_level_map[node_id] = self.TalentDataSystem:GetNodeLevelDetails(formal_character_data.inst_id, node_id)
    end
    for node_id in pairs(nil ~= talent_template and talent_template.AttributeNodeTemplateMap or {}) do
      state.talent_level_map[node_id] = self.TalentDataSystem:GetNodeLevelDetails(formal_character_data.inst_id, node_id)
    end
  elseif part == CHARACTER_OVERRIDE_PART.Constellation then
    state.constellation_level = self.ConstellationDataSystem:GetCharacterConstellationLevel(formal_character_data.inst_id)
  elseif part == CHARACTER_OVERRIDE_PART.MotiveID or part == CHARACTER_OVERRIDE_PART.MotiveTraining then
    local motive_data = self.MotiveDataSystem:GetCharacterMotiveData(formal_character_data.inst_id)
    if nil ~= motive_data then
      state.motive = self.ParentSubModule:BorrowTempTable()
      state.motive.motive_id = motive_data.ID
      state.motive.level = motive_data.Level
      state.motive.refine = motive_data.Refine
      state.motive.break_level = motive_data.Break
    end
  end
  return state
end

function s_CSM_PDD_OverrideData:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, part)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return false
  end
  local state = self:_BuildCharacterOverridePartBaselineState(formal_character_data, part)
  local can_override = self:_IsCharacterOverridePartCanApply(state, override_config, training_config, part)
  self.ParentSubModule:RecursiveReturnTempTable(state)
  return can_override
end

function s_CSM_PDD_OverrideData:IsCharacterLevelCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.Level)
end

function s_CSM_PDD_OverrideData:IsCharacterTalentCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.Talent)
end

function s_CSM_PDD_OverrideData:IsCharacterConstellationCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.Constellation)
end

function s_CSM_PDD_OverrideData:IsCharacterMotiveIDCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.MotiveID)
end

function s_CSM_PDD_OverrideData:IsCharacterMotiveTrainingCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.MotiveTraining)
end

function s_CSM_PDD_OverrideData:IsCharacterMainEquipmentCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.MainEquipment)
end

function s_CSM_PDD_OverrideData:IsCharacterSubEquipmentCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.SubEquipment)
end

function s_CSM_PDD_OverrideData:IsCharacterHPCanBeOverride(inst_id, override_id)
  return self:_IsCharacterOverridePartCanBeOverride(inst_id, override_id, CHARACTER_OVERRIDE_PART.HP)
end

function s_CSM_PDD_OverrideData:IsCharacterCanBeOverride(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return false
  end
  local state = self:_BuildBaselineState(formal_character_data, formal_character_data.character_id, self.ParentSubModule:BorrowTempTable())
  local can_override = self:_IsCharacterOverridePartCanApply(state, override_config, training_config, CHARACTER_OVERRIDE_PART.Level)
  can_override = can_override or self:_IsCharacterOverridePartCanApply(state, override_config, training_config, CHARACTER_OVERRIDE_PART.Talent)
  can_override = can_override or self:_IsCharacterOverridePartCanApply(state, override_config, training_config, CHARACTER_OVERRIDE_PART.Constellation)
  can_override = can_override or self:_IsCharacterOverridePartCanApply(state, override_config, training_config, CHARACTER_OVERRIDE_PART.MotiveID)
  can_override = can_override or self:_ApplyMotiveTrainingOverride(state, training_config, override_config.MotiveTrainingOverrideStrategy)
  can_override = can_override or self:_IsCharacterOverridePartCanApply(state, override_config, training_config, CHARACTER_OVERRIDE_PART.MainEquipment)
  can_override = can_override or self:_IsCharacterOverridePartCanApply(state, override_config, training_config, CHARACTER_OVERRIDE_PART.SubEquipment)
  can_override = can_override or self:_IsCharacterOverridePartCanApply(state, override_config, training_config, CHARACTER_OVERRIDE_PART.HP)
  self.ParentSubModule:RecursiveReturnTempTable(state)
  return can_override
end

function s_CSM_PDD_OverrideData:GetCharacterOverridePreviewData(character_id, override_id)
  local aggregate_data = self:_BuildAggregateData(0, character_id, override_id, nil, nil, true)
  return nil ~= aggregate_data and _SP.SPUtil.MakeDeepConst(aggregate_data) or nil
end

function s_CSM_PDD_OverrideData:GetCharacterOverridePreviewDataByInstID(inst_id, override_id)
  if not self:IsCharacterCanBeOverride(inst_id, override_id) then
    return nil
  end
  local formal_character_data = self.CharacterDataSystem:GetCharacterBaseInfo(inst_id)
  if nil == formal_character_data then
    return nil
  end
  local aggregate_data = self:_BuildAggregateData(inst_id, formal_character_data.character_id, override_id, formal_character_data, nil, false)
  return nil ~= aggregate_data and _SP.SPUtil.MakeDeepConst(aggregate_data) or nil
end

function s_CSM_PDD_OverrideData:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  local override_config, _, training_config = self:ResolveCharacterOverrideConfig(override_id, character_id, false)
  if nil == override_config or nil == training_config then
    return nil, nil
  end
  if not self:_HasAnyOverrideStrategy(override_config) then
    self:_LogConfigError("P_CharacterOverrideTable", override_id, "all override strategies are None")
    return nil, nil
  end
  return override_config, training_config
end

function s_CSM_PDD_OverrideData:_GetCharacterOverridePreviewLevel(override_config, training_config, current_level)
  local character_data_class = self.ParentSubModule.CharacterDataClass
  local level = current_level or character_data_class.MIN_LEVEL
  local strategy = override_config.LevelOverrideStrategy
  if self:_IsAlwaysStrategy(strategy) or self:_IsEnhanceStrategy(strategy) then
    local configured_level = training_config.Level
    if type(configured_level) ~= "number" or configured_level <= 0 then
      self:_LogConfigError("P_TmpTrainingGroupTable", training_config.ID, "invalid Level = %s", tostring(configured_level))
    elseif self:_IsAlwaysStrategy(strategy) or level < configured_level then
      level = configured_level
    end
  end
  return math.max(character_data_class.MIN_LEVEL, math.min(math.tointeger(level) or level, character_data_class.MAX_LEVEL))
end

function s_CSM_PDD_OverrideData:_GetCharacterOverridePreviewConstellationLevel(override_config, training_config, current_level)
  local level = current_level or 0
  local strategy = override_config.ConstellationOverrideStrategy
  if self:_IsAlwaysStrategy(strategy) or self:_IsEnhanceStrategy(strategy) then
    local configured_level = training_config.Constellation
    if training_config.ConstellationType == _SP.DataManager.DataEnumTypeConfig.TmpCharacterConstellationType.Mapping then
      configured_level = level
    end
    if type(configured_level) ~= "number" or configured_level < 0 then
      self:_LogConfigError("P_TmpTrainingGroupTable", training_config.ID, "invalid Constellation = %s", tostring(configured_level))
    elseif self:_IsAlwaysStrategy(strategy) or level < configured_level then
      level = configured_level
    end
  end
  return math.max(0, math.min(math.tointeger(level) or level, self.ConstellationDataSystem:GetMaxConstellationLevel()))
end

function s_CSM_PDD_OverrideData:_BuildCharacterOverridePreviewTalentResult(character_id, override_config, training_config, formal_character_data)
  local state = self:_BuildBaselineState(formal_character_data, character_id, self.ParentSubModule:BorrowTempTable())
  self:_ApplyTalentOverride(state, training_config, override_config.TalentOverrideStrategy)
  self:_ApplyConstellationOverride(state, training_config, override_config.ConstellationOverrideStrategy)
  self:_ApplyMainEquipmentOverride(state, training_config, override_config.MainEquipOverrideStrategy)
  local equipment_data = self.EquipmentDataSystem:BuildCharacterEquipmentDataByState(0, state.equipment_state_map)
  local node_extra_level_map = self:_BuildTalentExtraLevelMap(character_id, state, equipment_data, self.ParentSubModule:BorrowTempTable())
  local talent_data, _, talent_attribute_value_map = self.TalentDataSystem:BuildTalentDataByState(0, character_id, state.talent_level_map, node_extra_level_map)
  self.ParentSubModule:ReturnTempTable(node_extra_level_map)
  self.ParentSubModule:RecursiveReturnTempTable(state)
  return talent_data, talent_attribute_value_map
end

function s_CSM_PDD_OverrideData:_GetCharacterOverridePreviewTalentNodeLevel(character_id, node_id, override_config, training_config, formal_character_data)
  local level = nil ~= formal_character_data and self.TalentDataSystem:GetNodeLevelDetails(formal_character_data.inst_id, node_id) or 0
  local talent_strategy = override_config.TalentOverrideStrategy
  if self:_IsAlwaysStrategy(talent_strategy) or self:_IsEnhanceStrategy(talent_strategy) then
    local node_level_map = self.ParentSubModule:BorrowTempTable()
    if nil ~= self:_GetTmpTalentNodeLevelMap(training_config.TalentDataID, false, node_level_map) then
      local configured_level = node_level_map[node_id]
      if nil ~= configured_level and (self:_IsAlwaysStrategy(talent_strategy) or level < configured_level) then
        level = configured_level
      end
    end
    self.ParentSubModule:ReturnTempTable(node_level_map)
  end
  local talent_template = self.TalentDataSystem:GetCharacterTalentTemplateData(character_id, true)
  local skill_node_template = nil ~= talent_template and talent_template.SkillNodeTemplateMap[node_id] or nil
  local attribute_node_template = nil ~= talent_template and talent_template.AttributeNodeTemplateMap[node_id] or nil
  if nil == skill_node_template and nil == attribute_node_template then
    return 0
  elseif nil == skill_node_template then
    return level
  end
  local current_constellation_level = nil ~= formal_character_data and self.ConstellationDataSystem:GetCharacterConstellationLevel(formal_character_data.inst_id) or 0
  local constellation_level = self:_GetCharacterOverridePreviewConstellationLevel(override_config, training_config, current_constellation_level)
  level = level + self.ConstellationDataSystem:GetSkillExtraLevelByConstellationLevel(character_id, constellation_level, skill_node_template.SkillType)
  local main_slot = self.EquipmentDataSystem:GetMainEquipmentSlot()
  local formal_equipment_data = nil ~= formal_character_data and self.EquipmentDataSystem:GetCharacterEquipmentData(formal_character_data.inst_id, true) or nil
  local main_equipment = nil ~= formal_equipment_data and formal_equipment_data:GetEquipmentInSlot(main_slot) or nil
  local main_equipment_strategy = override_config.MainEquipOverrideStrategy
  local main_equipment_config = self.CharacterTempDataSystem:GetTmpMainEquipmentConfig(training_config.MainEquipmentDataID, true)
  if nil ~= main_equipment_config and type(main_equipment_config.EquipmentID) == "number" and main_equipment_config.EquipmentID > 0 and (self:_IsAlwaysStrategy(main_equipment_strategy) or self:_IsEnhanceStrategy(main_equipment_strategy) and nil == main_equipment) then
    main_equipment = main_equipment_config
  end
  level = level + self:_GetEquipmentEnchantSkillLevel(main_equipment, skill_node_template.SkillType)
  return level
end

function s_CSM_PDD_OverrideData:_BuildCharacterOverridePreviewMotiveData(override_config, training_config, formal_character_data)
  local formal_motive_data = nil ~= formal_character_data and self.MotiveDataSystem:GetCharacterMotiveData(formal_character_data.inst_id) or nil
  local motive_id = nil ~= formal_motive_data and formal_motive_data.ID or nil
  local level = nil ~= formal_motive_data and formal_motive_data.Level or self.MotiveDataSystem:GetMinLevel()
  local refine = nil ~= formal_motive_data and formal_motive_data.Refine or self.MotiveDataSystem:GetMinRefine()
  local motive_id_strategy = override_config.MotiveIDOverrideStrategy
  local motive_config = self.CharacterTempDataSystem:GetTmpMotiveConfig(training_config.MotiveDataID, true)
  if nil ~= motive_config and type(motive_config.MotiveID) == "number" and motive_config.MotiveID > 0 and (self:_IsAlwaysStrategy(motive_id_strategy) or self:_IsEnhanceStrategy(motive_id_strategy) and nil == motive_id) then
    motive_id = motive_config.MotiveID
    level = self.MotiveDataSystem:GetMinLevel()
    refine = self.MotiveDataSystem:GetMinRefine()
  end
  if nil == motive_id then
    return nil
  end
  local training_strategy = override_config.MotiveTrainingOverrideStrategy
  if nil ~= motive_config and self:_IsAlwaysStrategy(training_strategy) then
    level = motive_config.Level or level
    refine = motive_config.Refine or refine
  elseif nil ~= motive_config and self:_IsEnhanceStrategy(training_strategy) then
    level = math.max(level, motive_config.Level or level)
    refine = math.max(refine, motive_config.Refine or refine)
  end
  local break_level = self.MotiveDataSystem:GetBreakLevelByMotiveLevel(level)
  local owner_inst_id = nil ~= formal_character_data and formal_character_data.inst_id or 0
  return self.MotiveDataSystem:BuildMotiveDataByState(motive_id, level, refine, break_level, owner_inst_id)
end

function s_CSM_PDD_OverrideData:_BuildCharacterOverridePreviewEquipmentState(formal_character_data)
  local state = self.ParentSubModule:BorrowTempTable()
  state.equipment_state_map = self.ParentSubModule:BorrowTempTable()
  if nil == formal_character_data then
    return state
  end
  local equipment_data = self.EquipmentDataSystem:GetCharacterEquipmentData(formal_character_data.inst_id, true)
  for slot, equipped_data in pairs(nil ~= equipment_data and equipment_data.EquipmentDataMap or {}) do
    local equipment_state = self.ParentSubModule:BorrowTempTable()
    equipment_state.equipment_id = equipped_data.TID
    equipment_state.refine_level_array = nil ~= equipped_data.RefineLevels and _SP.CopyTable(equipped_data.RefineLevels, self.ParentSubModule:BorrowTempTable()) or nil
    equipment_state.enchant_ids = _SP.CopyTable(equipped_data.EnchantIDs, self.ParentSubModule:BorrowTempTable())
    equipment_state.enchant_levels = _SP.CopyTable(equipped_data.EnchantLevels, self.ParentSubModule:BorrowTempTable())
    state.equipment_state_map[slot] = equipment_state
  end
  return state
end

function s_CSM_PDD_OverrideData:_BuildCharacterOverridePreviewEquipmentResult(override_config, training_config, formal_character_data)
  local state = self:_BuildCharacterOverridePreviewEquipmentState(formal_character_data)
  self:_ApplyMainEquipmentOverride(state, training_config, override_config.MainEquipOverrideStrategy)
  self:_ApplySubEquipmentOverride(state, training_config, override_config.SubEquipOverrideStrategy)
  local inst_id = nil ~= formal_character_data and formal_character_data.inst_id or 0
  local equipment_data, equipment_attribute_data_map = self.EquipmentDataSystem:BuildCharacterEquipmentDataByState(inst_id, state.equipment_state_map)
  self.ParentSubModule:RecursiveReturnTempTable(state)
  return equipment_data, equipment_attribute_data_map
end

function s_CSM_PDD_OverrideData:_BuildCharacterOverridePreviewEquipmentInSlot(override_config, training_config, slot, formal_character_data)
  local formal_equipment_data = nil ~= formal_character_data and self.EquipmentDataSystem:GetCharacterEquipmentData(formal_character_data.inst_id, true) or nil
  local equipped_data = nil ~= formal_equipment_data and formal_equipment_data:GetEquipmentInSlot(slot) or nil
  local equipment_id = nil ~= equipped_data and equipped_data.TID or nil
  local refine_level_array = nil ~= equipped_data and equipped_data.RefineLevels or nil
  local enchant_ids = nil ~= equipped_data and equipped_data.EnchantIDs or nil
  local enchant_levels = nil ~= equipped_data and equipped_data.EnchantLevels or nil
  local main_slot = self.EquipmentDataSystem:GetMainEquipmentSlot()
  local main_equipment_strategy = override_config.MainEquipOverrideStrategy
  if slot == main_slot and (self:_IsAlwaysStrategy(main_equipment_strategy) or self:_IsEnhanceStrategy(main_equipment_strategy)) then
    local main_equipment_config = self.CharacterTempDataSystem:GetTmpMainEquipmentConfig(training_config.MainEquipmentDataID, true)
    if nil ~= main_equipment_config and type(main_equipment_config.EquipmentID) == "number" and main_equipment_config.EquipmentID > 0 and (self:_IsAlwaysStrategy(main_equipment_strategy) or self:_IsEnhanceStrategy(main_equipment_strategy) and nil == equipped_data) then
      equipment_id = main_equipment_config.EquipmentID
      refine_level_array = main_equipment_config.RefineLevel
      enchant_ids = {
        0,
        0,
        0,
        0
      }
      enchant_levels = {
        0,
        0,
        0,
        0
      }
      local enchant_id_list = main_equipment_config.EnchantID
      local enchant_level_list = main_equipment_config.EnchantLevel
      local enchant_id_count = nil ~= enchant_id_list and #enchant_id_list or 0
      local enchant_level_count = nil ~= enchant_level_list and #enchant_level_list or 0
      if enchant_id_count ~= enchant_level_count then
        self:_LogConfigError("P_TmpMainEquipmentTable", main_equipment_config.ID, "EnchantID count = %s does not match EnchantLevel count = %s, missing levels use 0", tostring(enchant_id_count), tostring(enchant_level_count))
      end
      if enchant_id_count > 4 then
        self:_LogConfigError("P_TmpMainEquipmentTable", main_equipment_config.ID, "EnchantID count = %s exceeds four slots, extra entries ignored", tostring(enchant_id_count))
      end
      local used_enchant_id_map = self.ParentSubModule:BorrowTempTable()
      for index = 1, 4 do
        local enchant_id = nil ~= enchant_id_list and enchant_id_list[index] or 0
        local enchant_level = nil ~= enchant_level_list and enchant_level_list[index] or 0
        if 0 == enchant_id and 0 ~= enchant_level then
          self:_LogConfigError("P_TmpMainEquipmentTable", main_equipment_config.ID, "slot %s has EnchantLevel = %s without EnchantID", tostring(index), tostring(enchant_level))
          enchant_level = 0
        elseif 0 ~= enchant_id and used_enchant_id_map[enchant_id] then
          self:_LogConfigError("P_TmpMainEquipmentTable", main_equipment_config.ID, "duplicate EnchantID = %s at slot %s, slot skipped", tostring(enchant_id), tostring(index))
          enchant_id = 0
          enchant_level = 0
        elseif 0 ~= enchant_id then
          used_enchant_id_map[enchant_id] = true
        end
        enchant_ids[index] = enchant_id
        enchant_levels[index] = enchant_level
      end
      self.ParentSubModule:ReturnTempTable(used_enchant_id_map)
    end
  else
    local sub_equipment_strategy = override_config.SubEquipOverrideStrategy
    if self:_IsAlwaysStrategy(sub_equipment_strategy) or self:_IsEnhanceStrategy(sub_equipment_strategy) then
      for index = 1, 4 do
        local key = "SubEquipmentID" .. tostring(index)
        local sub_equipment_data_id = training_config[key]
        if type(sub_equipment_data_id) == "number" and sub_equipment_data_id > 0 then
          local sub_equipment_data_cfg = self.CharacterTempDataSystem:GetTmpSubEquipmentConfig(sub_equipment_data_id, true)
          if nil == sub_equipment_data_cfg then
            self:_LogConfigError("P_TmpSubEquipmentTable", sub_equipment_data_id, "%s row not found, TrainingGroupID = %s", key, tostring(training_config.ID))
          elseif type(sub_equipment_data_cfg.EquipmentID) ~= "number" or sub_equipment_data_cfg.EquipmentID <= 0 then
            self:_LogConfigError("P_TmpSubEquipmentTable", sub_equipment_data_id, "invalid EquipmentID = %s", tostring(sub_equipment_data_cfg.EquipmentID))
          else
            local configured_equipment_id = sub_equipment_data_cfg.EquipmentID
            if self.EquipmentDataSystem:GetEquipmentSlotID(configured_equipment_id) == slot and (self:_IsAlwaysStrategy(sub_equipment_strategy) or nil == equipment_id) then
              equipment_id = configured_equipment_id
              refine_level_array = sub_equipment_data_cfg.RefineLevel
              enchant_ids = nil
              enchant_levels = nil
              break
            end
          end
        end
      end
    end
  end
  if nil == equipment_id then
    return nil
  end
  local options = self.ParentSubModule:BorrowTempTable()
  options.uid = -math.abs(slot)
  options.owner_uid = nil ~= formal_character_data and formal_character_data.inst_id or 0
  options.refine_level_array = refine_level_array
  options.enchant_ids = enchant_ids
  options.enchant_levels = enchant_levels
  local equipment_data = self.EquipmentDataSystem:CreatePreviewEquipmentData(equipment_id, options)
  self.ParentSubModule:ReturnTempTable(options)
  return equipment_data
end

function s_CSM_PDD_OverrideData:_ApplyCharacterOverridePreviewCurrentValues(formal_character_data, attribute_data_map)
  local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local formal_attribute_map = self.OutsideAttributeSystem ~= nil and self.OutsideAttributeSystem:GetFormalAttributeDataMap(formal_character_data.inst_id, true) or nil
  local formal_hp = nil ~= formal_attribute_map and formal_attribute_map[attr_enum.HP] or nil
  local formal_max_hp = nil ~= formal_attribute_map and formal_attribute_map[attr_enum.MAXHP] or nil
  local new_max_hp = attribute_data_map[attr_enum.MAXHP]
  local hp_ratio = 1
  if nil ~= formal_hp and nil ~= formal_max_hp and formal_max_hp.Value > 0 then
    hp_ratio = math.max(0, math.min(formal_hp.Value / formal_max_hp.Value, 1))
  end
  local current_hp = nil ~= new_max_hp and new_max_hp.Value * hp_ratio or 0
  local formal_liquid = nil ~= formal_attribute_map and formal_attribute_map[attr_enum.PERMANENT_LIQUID] or nil
  local permanent_liquid = nil ~= formal_liquid and formal_liquid.Value or -1
  self.CharacterDataSystem:FillCharacterCurrentValueAttributeDataMap(attribute_data_map, current_hp, permanent_liquid)
end

function s_CSM_PDD_OverrideData:_BuildCharacterOverridePreviewAttributeDataMap(character_id, override_config, training_config, formal_character_data)
  local state = self:_BuildBaselineState(formal_character_data, character_id, self.ParentSubModule:BorrowTempTable())
  self:_ApplyAllOverrideSteps(state, override_config, training_config)
  local level_attribute_data_map = self.CharacterDataSystem:BuildCharacterLevelAttributeDataMap(character_id, state.level)
  if nil == level_attribute_data_map then
    self.ParentSubModule:RecursiveReturnTempTable(state)
    return nil
  end
  local constellation_data = self.ConstellationDataSystem:BuildConstellationDataByLevel(character_id, state.constellation_level)
  local inst_id = nil ~= formal_character_data and formal_character_data.inst_id or 0
  local equipment_data, equipment_attribute_data_map = self.EquipmentDataSystem:BuildCharacterEquipmentDataByState(inst_id, state.equipment_state_map)
  local node_extra_level_map = self:_BuildTalentExtraLevelMap(character_id, state, equipment_data, self.ParentSubModule:BorrowTempTable())
  local _, _, talent_attribute_value_map = self.TalentDataSystem:BuildTalentDataByState(inst_id, character_id, state.talent_level_map, node_extra_level_map)
  self.ParentSubModule:ReturnTempTable(node_extra_level_map)
  local motive_data = nil ~= state.motive and self.MotiveDataSystem:BuildMotiveDataByState(state.motive.motive_id, state.motive.level, state.motive.refine, state.motive.break_level, inst_id) or nil
  local outside_attribute_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource
  local attribute_data_map = {}
  self:_MergeAttributeDataMap(attribute_data_map, level_attribute_data_map, outside_attribute_source.Level)
  self:_MergeAttributeValueMap(attribute_data_map, talent_attribute_value_map, outside_attribute_source.Talent)
  self:_MergeAttributeValueMap(attribute_data_map, nil ~= constellation_data and constellation_data.attribute_value_map or nil, outside_attribute_source.Constellation)
  self:_MergeAttributeDataMap(attribute_data_map, nil ~= motive_data and motive_data.AttributeMap or nil, outside_attribute_source.Motive)
  self:_MergeAttributeDataMap(attribute_data_map, equipment_attribute_data_map, outside_attribute_source.Equipment)
  self.CharacterDataSystem:FinalizeCharacterAttributeDataMap(character_id, attribute_data_map)
  if nil ~= formal_character_data then
    self:_ApplyCharacterOverridePreviewCurrentValues(formal_character_data, attribute_data_map)
  end
  self.ParentSubModule:RecursiveReturnTempTable(state)
  return attribute_data_map
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideLevel(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  return nil ~= override_config and self:_GetCharacterOverridePreviewLevel(override_config, training_config) or 0
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideBreakLevel(character_id, override_id)
  local level = self:PreviewCharacterOverrideLevel(character_id, override_id)
  return level > 0 and self.ParentSubModule.CharacterDataClass.GetBreakLevelByCharacterLevel(level) or 0
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideLevelAttributeDataMap(character_id, override_id)
  local level = self:PreviewCharacterOverrideLevel(character_id, override_id)
  if level <= 0 then
    return nil
  end
  local attribute_data_map = self.CharacterDataSystem:BuildCharacterLevelAttributeDataMap(character_id, level)
  return nil ~= attribute_data_map and _SP.SPUtil.MakeDeepConst(attribute_data_map) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideTalentData(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local talent_data = self:_BuildCharacterOverridePreviewTalentResult(character_id, override_config, training_config)
  return nil ~= talent_data and _SP.SPUtil.MakeDeepConst(talent_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideTalentNodeLevel(character_id, override_id, node_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return 0
  end
  return self:_GetCharacterOverridePreviewTalentNodeLevel(character_id, node_id, override_config, training_config)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideTalentAttributeDataMap(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local _, talent_attribute_value_map = self:_BuildCharacterOverridePreviewTalentResult(character_id, override_config, training_config)
  local talent_attribute_data_map = {}
  self:_MergeAttributeValueMap(talent_attribute_data_map, talent_attribute_value_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Talent)
  self:_RefreshAttributeDataMap(talent_attribute_data_map)
  return _SP.SPUtil.MakeDeepConst(talent_attribute_data_map)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideConstellationData(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local level = self:_GetCharacterOverridePreviewConstellationLevel(override_config, training_config)
  local constellation_data = self.ConstellationDataSystem:BuildConstellationDataByLevel(character_id, level)
  return nil ~= constellation_data and _SP.SPUtil.MakeDeepConst(constellation_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideConstellationLevel(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  return nil ~= override_config and self:_GetCharacterOverridePreviewConstellationLevel(override_config, training_config) or 0
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideConstellationAttributeDataMap(character_id, override_id)
  local constellation_data = self:PreviewCharacterOverrideConstellationData(character_id, override_id)
  if nil == constellation_data then
    return nil
  end
  local constellation_attribute_data_map = {}
  self:_MergeAttributeValueMap(constellation_attribute_data_map, constellation_data.attribute_value_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Constellation)
  self:_RefreshAttributeDataMap(constellation_attribute_data_map)
  return _SP.SPUtil.MakeDeepConst(constellation_attribute_data_map)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideMotiveData(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local motive_data = self:_BuildCharacterOverridePreviewMotiveData(override_config, training_config)
  return nil ~= motive_data and _SP.SPUtil.MakeDeepConst(motive_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideMotiveAttributeDataMap(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local motive_data = self:_BuildCharacterOverridePreviewMotiveData(override_config, training_config)
  if nil == motive_data then
    return nil
  end
  local motive_attribute_data_map = {}
  self:_MergeAttributeDataMap(motive_attribute_data_map, motive_data.AttributeMap, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive)
  self:_RefreshAttributeDataMap(motive_attribute_data_map)
  return _SP.SPUtil.MakeDeepConst(motive_attribute_data_map)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideEquipmentData(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local equipment_data = self:_BuildCharacterOverridePreviewEquipmentResult(override_config, training_config)
  return nil ~= equipment_data and _SP.SPUtil.MakeDeepConst(equipment_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideEquipmentInSlot(character_id, override_id, slot)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local slot_data = self:_BuildCharacterOverridePreviewEquipmentInSlot(override_config, training_config, slot)
  return nil ~= slot_data and _SP.SPUtil.MakeDeepConst(slot_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideEquipmentAttributeDataMap(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local _, equipment_attribute_data_map = self:_BuildCharacterOverridePreviewEquipmentResult(override_config, training_config)
  return nil ~= equipment_attribute_data_map and _SP.SPUtil.MakeDeepConst(equipment_attribute_data_map) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideAttributeDataMap(character_id, override_id)
  local override_config, training_config = self:_ResolveCharacterOverridePreviewConfig(character_id, override_id)
  if nil == override_config then
    return nil
  end
  local attribute_data_map = self:_BuildCharacterOverridePreviewAttributeDataMap(character_id, override_config, training_config)
  return nil ~= attribute_data_map and _SP.SPUtil.MakeDeepConst(attribute_data_map) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideAttributeValue(character_id, override_id, attr_enum)
  local attribute_data_map = self:PreviewCharacterOverrideAttributeDataMap(character_id, override_id)
  local attribute_data = nil ~= attribute_data_map and attribute_data_map[attr_enum] or nil
  return nil ~= attribute_data and attribute_data.Value or 0
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideLevelByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  return nil ~= formal_character_data and self:_GetCharacterOverridePreviewLevel(override_config, training_config, formal_character_data.level) or 0
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideBreakLevelByInstID(inst_id, override_id)
  local level = self:PreviewCharacterOverrideLevelByInstID(inst_id, override_id)
  return level > 0 and self.ParentSubModule.CharacterDataClass.GetBreakLevelByCharacterLevel(level) or 0
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideLevelAttributeDataMapByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local level = self:_GetCharacterOverridePreviewLevel(override_config, training_config, formal_character_data.level)
  local attribute_data_map = self.CharacterDataSystem:BuildCharacterLevelAttributeDataMap(formal_character_data.character_id, level)
  return nil ~= attribute_data_map and _SP.SPUtil.MakeDeepConst(attribute_data_map) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideTalentDataByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local talent_data = self:_BuildCharacterOverridePreviewTalentResult(formal_character_data.character_id, override_config, training_config, formal_character_data)
  return nil ~= talent_data and _SP.SPUtil.MakeDeepConst(talent_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideTalentNodeLevelByInstID(inst_id, override_id, node_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return 0
  end
  return self:_GetCharacterOverridePreviewTalentNodeLevel(formal_character_data.character_id, node_id, override_config, training_config, formal_character_data)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideTalentAttributeDataMapByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local _, talent_attribute_value_map = self:_BuildCharacterOverridePreviewTalentResult(formal_character_data.character_id, override_config, training_config, formal_character_data)
  local talent_attribute_data_map = {}
  self:_MergeAttributeValueMap(talent_attribute_data_map, talent_attribute_value_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Talent)
  self:_RefreshAttributeDataMap(talent_attribute_data_map)
  return _SP.SPUtil.MakeDeepConst(talent_attribute_data_map)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideConstellationDataByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local current_level = self.ConstellationDataSystem:GetCharacterConstellationLevel(inst_id)
  local level = self:_GetCharacterOverridePreviewConstellationLevel(override_config, training_config, current_level)
  local constellation_data = self.ConstellationDataSystem:BuildConstellationDataByLevel(formal_character_data.character_id, level)
  return nil ~= constellation_data and _SP.SPUtil.MakeDeepConst(constellation_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideConstellationLevelByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return 0
  end
  local current_level = self.ConstellationDataSystem:GetCharacterConstellationLevel(inst_id)
  return self:_GetCharacterOverridePreviewConstellationLevel(override_config, training_config, current_level)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideConstellationAttributeDataMapByInstID(inst_id, override_id)
  local constellation_data = self:PreviewCharacterOverrideConstellationDataByInstID(inst_id, override_id)
  if nil == constellation_data then
    return nil
  end
  local constellation_attribute_data_map = {}
  self:_MergeAttributeValueMap(constellation_attribute_data_map, constellation_data.attribute_value_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Constellation)
  self:_RefreshAttributeDataMap(constellation_attribute_data_map)
  return _SP.SPUtil.MakeDeepConst(constellation_attribute_data_map)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideMotiveDataByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local motive_data = self:_BuildCharacterOverridePreviewMotiveData(override_config, training_config, formal_character_data)
  return nil ~= motive_data and _SP.SPUtil.MakeDeepConst(motive_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideMotiveAttributeDataMapByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local motive_data = self:_BuildCharacterOverridePreviewMotiveData(override_config, training_config, formal_character_data)
  if nil == motive_data then
    return nil
  end
  local motive_attribute_data_map = {}
  self:_MergeAttributeDataMap(motive_attribute_data_map, motive_data.AttributeMap, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Motive)
  self:_RefreshAttributeDataMap(motive_attribute_data_map)
  return _SP.SPUtil.MakeDeepConst(motive_attribute_data_map)
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideEquipmentDataByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local equipment_data = self:_BuildCharacterOverridePreviewEquipmentResult(override_config, training_config, formal_character_data)
  return nil ~= equipment_data and _SP.SPUtil.MakeDeepConst(equipment_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideEquipmentInSlotByInstID(inst_id, override_id, slot)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local equipment_data = self:_BuildCharacterOverridePreviewEquipmentInSlot(override_config, training_config, slot, formal_character_data)
  return nil ~= equipment_data and _SP.SPUtil.MakeDeepConst(equipment_data) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideEquipmentAttributeDataMapByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local _, equipment_attribute_data_map = self:_BuildCharacterOverridePreviewEquipmentResult(override_config, training_config, formal_character_data)
  return nil ~= equipment_attribute_data_map and _SP.SPUtil.MakeDeepConst(equipment_attribute_data_map) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideAttributeDataMapByInstID(inst_id, override_id)
  local formal_character_data, override_config, training_config = self:_ResolveCharacterOverrideInstanceConfig(inst_id, override_id)
  if nil == formal_character_data then
    return nil
  end
  local attribute_data_map = self:_BuildCharacterOverridePreviewAttributeDataMap(formal_character_data.character_id, override_config, training_config, formal_character_data)
  return nil ~= attribute_data_map and _SP.SPUtil.MakeDeepConst(attribute_data_map) or nil
end

function s_CSM_PDD_OverrideData:PreviewCharacterOverrideAttributeValueByInstID(inst_id, override_id, attr_enum)
  local attribute_data_map = self:PreviewCharacterOverrideAttributeDataMapByInstID(inst_id, override_id)
  local attribute_data = nil ~= attribute_data_map and attribute_data_map[attr_enum] or nil
  return nil ~= attribute_data and attribute_data.Value or 0
end

function s_CSM_PDD_OverrideData:IsValidCharacterOverrideSource(source)
  if type(source) ~= "number" then
    return false
  end
  local source_enum = _SP.DataManager.DataEnumTypeConfig.CharacterOverrideSource
  if source == source_enum.None then
    return false
  end
  for _, enum_value in pairs(source_enum) do
    if enum_value == source then
      return true
    end
  end
  return false
end

function s_CSM_PDD_OverrideData:_GetProgressionData(inst_id, override_id)
  if 0 ~= override_id then
    local aggregate_data_map = self._override_data_map[inst_id]
    local aggregate_data = nil ~= aggregate_data_map and aggregate_data_map[override_id] or nil
    if nil == aggregate_data then
      _SP.Logger.LogError("[CharacterOverride] Progression aggregate not found, inst_id = %s, override_id = %s", tostring(inst_id), tostring(override_id))
      return nil, nil, 0, nil, nil
    end
    local constellation_level = nil ~= aggregate_data.constellation_data and aggregate_data.constellation_data.level or 0
    return aggregate_data.character_data, aggregate_data.talent_data, constellation_level, aggregate_data.motive_data, aggregate_data.equipment_data
  end
  local character_data = self.CharacterDataSystem:GetCharacterBaseInfo(inst_id)
  local talent_data = self.TalentDataSystem:GetCharacterTalentData(inst_id, true)
  local constellation_level = self.ConstellationDataSystem:GetCharacterConstellationLevel(inst_id)
  local motive_data = self.MotiveDataSystem:GetCharacterMotiveData(inst_id)
  local equipment_data = self.EquipmentDataSystem:GetCharacterEquipmentData(inst_id, true)
  return character_data, talent_data, constellation_level, motive_data, equipment_data
end

function s_CSM_PDD_OverrideData:_IsTalentNodeMapEqual(left, right)
  if nil ~= left then
    for node_id, left_data in pairs(left) do
      local right_data = nil ~= right and right[node_id] or nil
      if nil == right_data or left_data.Level ~= right_data.Level or left_data.ExtraLevel ~= right_data.ExtraLevel then
        return false
      end
    end
  end
  if nil ~= right then
    for node_id in pairs(right) do
      if nil == left or nil == left[node_id] then
        return false
      end
    end
  end
  return true
end

function s_CSM_PDD_OverrideData:_IsTalentDataEqual(left, right)
  if nil == left or nil == right then
    return left == right
  end
  return self:_IsTalentNodeMapEqual(left.SkillNodeMap, right.SkillNodeMap) and self:_IsTalentNodeMapEqual(left.AttributeNodeMap, right.AttributeNodeMap)
end

function s_CSM_PDD_OverrideData:_IsArrayEqual(left, right)
  local left_count = nil ~= left and #left or 0
  local right_count = nil ~= right and #right or 0
  if left_count ~= right_count then
    return false
  end
  for index = 1, left_count do
    if left[index] ~= right[index] then
      return false
    end
  end
  return true
end

function s_CSM_PDD_OverrideData:_IsEquipmentEntryEqual(left, right)
  if nil == left or nil == right then
    return left == right
  end
  if left.TID ~= right.TID or left.Level ~= right.Level then
    return false
  end
  if left.AffixID ~= right.AffixID then
    return false
  end
  for slot_index = 1, 4 do
    if left:GetEnchantID(slot_index) ~= right:GetEnchantID(slot_index) or left:GetEnchantLevel(slot_index) ~= right:GetEnchantLevel(slot_index) then
      return false
    end
  end
  return self:_IsArrayEqual(left.RefineLevels, right.RefineLevels)
end

function s_CSM_PDD_OverrideData:_IsEquipmentDataEqual(left, right)
  if nil == left or nil == right then
    return left == right
  end
  for slot, left_data in pairs(left.EquipmentDataMap) do
    if not self:_IsEquipmentEntryEqual(left_data, right.EquipmentDataMap[slot]) then
      return false
    end
  end
  for slot in pairs(right.EquipmentDataMap) do
    if nil == left.EquipmentDataMap[slot] then
      return false
    end
  end
  return true
end

function s_CSM_PDD_OverrideData:_IsMotiveDataEqual(left, right)
  if nil == left or nil == right then
    return left == right
  end
  return left.ID == right.ID and left.Level == right.Level and left.Break == right.Break and left.Refine == right.Refine
end

function s_CSM_PDD_OverrideData:_BroadcastProgressionDataChanged(inst_id, old_override_id, current_override_id)
  local old_character_data, old_talent_data, old_constellation_level, old_motive_data, old_equipment_data = self:_GetProgressionData(inst_id, old_override_id)
  local current_character_data, current_talent_data, current_constellation_level, current_motive_data, current_equipment_data = self:_GetProgressionData(inst_id, current_override_id)
  if nil == old_character_data or nil == current_character_data then
    return
  end
  if old_character_data.level ~= current_character_data.level or old_character_data.break_level ~= current_character_data.break_level then
    self.CharacterDataSystem:BroadcastCharacterLevelDataChanged(inst_id)
  end
  if not self:_IsTalentDataEqual(old_talent_data, current_talent_data) then
    self.TalentDataSystem:BroadcastTalentDataChanged(inst_id)
  end
  if old_constellation_level ~= current_constellation_level then
    self.ConstellationDataSystem:BroadcastConstellationDataChanged(inst_id)
  end
  if not self:_IsMotiveDataEqual(old_motive_data, current_motive_data) then
    self.MotiveDataSystem:BroadcastMotiveDataChanged(inst_id)
  end
  if not self:_IsEquipmentDataEqual(old_equipment_data, current_equipment_data) then
    self.EquipmentDataSystem:BroadcastEquipmentDataChanged(inst_id)
  end
end

function s_CSM_PDD_OverrideData:_RefreshEffectiveOverride(inst_id, trigger_source, old_effective_override_id)
  local current_override_id, current_source = self:_SelectEffectiveOverride(inst_id)
  if 0 == current_override_id then
    self._effective_override_id_map[inst_id] = nil
    self._effective_override_source_map[inst_id] = nil
  else
    self._effective_override_id_map[inst_id] = current_override_id
    self._effective_override_source_map[inst_id] = current_source
  end
  if current_override_id == old_effective_override_id then
    return
  end
  if 0 == current_override_id then
    if nil ~= self.OutsideAttributeSystem then
      self.OutsideAttributeSystem:RemoveOverrideAttributeData(inst_id)
    end
  else
    local aggregate_data = nil ~= self._override_data_map[inst_id] and self._override_data_map[inst_id][current_override_id] or nil
    if nil == aggregate_data then
      _SP.Logger.LogError("[CharacterOverride] Effective aggregate not found, inst_id = %s, override_id = %s", tostring(inst_id), tostring(current_override_id))
      return
    end
    if nil ~= self.OutsideAttributeSystem then
      self.OutsideAttributeSystem:ApplyOverrideAttributeDataMap(inst_id, aggregate_data.attribute_data_map)
    end
  end
  self._apply_delegate:Broadcast(inst_id, current_source or trigger_source, current_override_id, old_effective_override_id)
  self:_BroadcastProgressionDataChanged(inst_id, old_effective_override_id, current_override_id)
end

function s_CSM_PDD_OverrideData:StartCharacterOverride(inst_id, source, override_id, options)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:StartCharacterOverride: inst_id: %s, source: %s, override_id: %s, options: %s", tostring(inst_id), tostring(source), tostring(override_id), type(options) == "table" and _SP.TableToString(options, 1) or "none")
  if not self:IsValidCharacterOverrideSource(source) or not self.CharacterDataSystem:HasCharacter(inst_id) then
    return false
  end
  local source_map = self._override_source_map[inst_id]
  local old_override_id = nil ~= source_map and source_map[source] or 0
  if old_override_id == override_id then
    return true
  end
  if nil == self:_GetOrCreateAggregateData(inst_id, override_id, options, false) then
    return false
  end
  local old_effective_override_id = self._effective_override_id_map[inst_id] or 0
  if nil == source_map then
    source_map = {}
    self._override_source_map[inst_id] = source_map
  end
  local source_order_map = self._override_source_order_map[inst_id]
  if nil == source_order_map then
    source_order_map = {}
    self._override_source_order_map[inst_id] = source_order_map
  end
  if 0 == old_override_id then
    source_order_map[source] = self:_NextSourceInsertionSequence()
  else
    _SP.Logger.LogWarn("[CharacterOverride] Replace override ID for the same source, inst_id = %s, source = %s, old_override_id = %s, current_override_id = %s", tostring(inst_id), tostring(source), tostring(old_override_id), tostring(override_id))
  end
  source_map[source] = override_id
  self._source_delegate:Broadcast(inst_id, source, override_id, old_override_id)
  self:_RefreshEffectiveOverride(inst_id, source, old_effective_override_id)
  if 0 ~= old_override_id then
    self:_ReleaseAggregateDataIfUnused(inst_id, old_override_id)
  end
  self:_RefreshTeamSnapshotForOverriddenCharacter(inst_id)
  return true
end

function s_CSM_PDD_OverrideData:StopCharacterOverride(inst_id, source)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:StopCharacterOverride: inst_id: %s, source: %s", tostring(inst_id), tostring(source))
  if not self:IsValidCharacterOverrideSource(source) then
    return false
  end
  local source_map = self._override_source_map[inst_id]
  local old_override_id = nil ~= source_map and source_map[source] or nil
  if nil == old_override_id then
    return false
  end
  local old_effective_override_id = self._effective_override_id_map[inst_id] or 0
  source_map[source] = nil
  local source_order_map = self._override_source_order_map[inst_id]
  if nil ~= source_order_map then
    source_order_map[source] = nil
  end
  if nil == next(source_map) then
    self._override_source_map[inst_id] = nil
    self._override_source_order_map[inst_id] = nil
  end
  self._source_delegate:Broadcast(inst_id, source, 0, old_override_id)
  self:_RefreshEffectiveOverride(inst_id, source, old_effective_override_id)
  self:_ReleaseAggregateDataIfUnused(inst_id, old_override_id)
  return true
end

function s_CSM_PDD_OverrideData:_StopAllCharacterOverride(inst_id)
  local source_map = self._override_source_map[inst_id]
  if nil == source_map then
    return false
  end
  local source_list = self.ParentSubModule:BorrowTempTable()
  for source in pairs(source_map) do
    source_list[#source_list + 1] = source
  end
  local stopped = false
  for _, source in ipairs(source_list) do
    stopped = self:StopCharacterOverride(inst_id, source) or stopped
  end
  self.ParentSubModule:ReturnTempTable(source_list)
  return stopped
end

function s_CSM_PDD_OverrideData:StartCurrentTeamOverride(source, override_id, options)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:StartCurrentTeamOverride: source: %s, override_id: %s, options: %s", tostring(source), tostring(override_id), type(options) == "table" and _SP.TableToString(options, 1) or "none")
  local inst_id_list = self.TeamDataSystem:GetCurrentTeamCharacterIDs()
  local started = false
  for _, inst_id in pairs(inst_id_list or {}) do
    started = 0 ~= inst_id and self:StartCharacterOverride(inst_id, source, override_id, options) or started
  end
  return started
end

function s_CSM_PDD_OverrideData:StopCurrentTeamOverride(source)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_OverrideData:StopCurrentTeamOverride: source: %s", tostring(source))
  local inst_id_list = self.TeamDataSystem:GetCurrentTeamCharacterIDs()
  local stopped = false
  for _, inst_id in pairs(inst_id_list or {}) do
    stopped = 0 ~= inst_id and self:StopCharacterOverride(inst_id, source) or stopped
  end
  return stopped
end

function s_CSM_PDD_OverrideData:IsCharacterOverridden(inst_id, source)
  local source_map = self._override_source_map[inst_id]
  if nil == source_map then
    return false
  end
  if self:IsValidCharacterOverrideSource(source) then
    return nil ~= source_map[source]
  end
  return nil ~= next(source_map)
end

function s_CSM_PDD_OverrideData:GetCharacterCurrentOverride(inst_id)
  return self._effective_override_source_map[inst_id] or _SP.DataManager.DataEnumTypeConfig.CharacterOverrideSource.None, self._effective_override_id_map[inst_id] or 0
end

function s_CSM_PDD_OverrideData:GetCharacterOverrideData(inst_id, source)
  local override_id
  if self:IsValidCharacterOverrideSource(source) then
    override_id = self._override_source_map[inst_id] ~= nil and self._override_source_map[inst_id][source] or nil
  else
    override_id = self._effective_override_id_map[inst_id]
  end
  local aggregate_data = nil ~= override_id and nil ~= self._override_data_map[inst_id] and self._override_data_map[inst_id][override_id] or nil
  return nil ~= aggregate_data and _SP.SPUtil.MakeDeepConst(aggregate_data) or nil
end

function s_CSM_PDD_OverrideData:GetOverrideCharacterDataMap(out_character_data_map)
  local character_data_map = out_character_data_map or {}
  for inst_id in pairs(self._effective_override_id_map) do
    local aggregate_data = self:GetCharacterOverrideData(inst_id)
    if nil ~= aggregate_data then
      character_data_map[inst_id] = aggregate_data.character_data
    end
  end
  return character_data_map
end

function s_CSM_PDD_OverrideData:RegisterCharacterOverrideSourceDelegate(lua_object, callback, ...)
  return self._source_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_OverrideData:UnRegisterCharacterOverrideSourceDelegate(bind_id)
  self._source_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_OverrideData:RegisterCharacterOverrideApplyDelegate(lua_object, callback, ...)
  return self._apply_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_OverrideData:UnRegisterCharacterOverrideApplyDelegate(bind_id)
  self._apply_delegate:UnRegister(bind_id)
end

return s_CSM_PDD_OverrideData
