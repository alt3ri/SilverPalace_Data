local s_CSM_PDD_GuideBookData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_GuideBookData:OnConstruct(waitingList)
  self._character_data_system = self:GetSubModuleOtherSystem("CharacterData")
  self._talent_data_system = self:GetSubModuleOtherSystem("TalentData")
  self._server_state = {character_id = 0, material_switch_state = false}
  self._data_response_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_GUIDE_BOOK_RSP.cmd, self, self._Response_Data)
  self._guiding_character_response_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHANGE_GUIDING_CHARACTER_RSP.cmd, self, self._Response_ChangeGuidingCharacter)
  self._material_switch_response_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHANGE_MATERIAL_SWITCH_RSP.cmd, self, self._Response_ChangeMaterialSwitchState)
  self._guiding_character_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._material_switch_state_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_InitGuideConfigData()
end

function s_CSM_PDD_GuideBookData:OnInitialize(waitingList)
end

function s_CSM_PDD_GuideBookData:OnInitializeNetworkData(waitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_Data()
  self._data_waiting_handle = waitingList:RegisterWaitingList("PlayerDetailData_GuideBookData")
end

function s_CSM_PDD_GuideBookData:OnActive()
end

function s_CSM_PDD_GuideBookData:OnClear(waitingList)
  self:_SetGuidingCharacterID(0)
  self:_SetMaterialSwitchState(false)
end

function s_CSM_PDD_GuideBookData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._material_switch_response_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._guiding_character_response_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._data_response_event_id)
  self._material_switch_response_event_id = nil
  self._guiding_character_response_event_id = nil
  self._data_response_event_id = nil
  if nil ~= self._data_waiting_handle then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
end

function s_CSM_PDD_GuideBookData:Request_Data(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_GuideBookData:Request_Data")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_GUIDE_BOOK_REQ, {}, false, nil ~= local_resp, local_resp)
end

function s_CSM_PDD_GuideBookData:_Response_Data(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_GuideBookData:_Response_Data: result = %s, character_id = %s, material_switch_state = %s", tostring(msg.result), tostring(msg.character_id), tostring(msg.material_switch_state))
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_GuideBookData:_Response_Data", msg.result)
    return
  end
  self:_SetGuidingCharacterID(msg.character_id or 0)
  self:_SetMaterialSwitchState(msg.material_switch_state == true)
end

function s_CSM_PDD_GuideBookData:Request_ChangeGuidingCharacter(character_id, local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_GuideBookData:Request_ChangeGuidingCharacter: character_id = %s", tostring(character_id))
  if type(character_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_GuideBookData:Request_ChangeGuidingCharacter: Invalid character_id = %s", tostring(character_id))
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHANGE_GUIDING_CHARACTER_REQ, {character_id = character_id}, true, nil ~= local_resp, local_resp)
end

function s_CSM_PDD_GuideBookData:_Response_ChangeGuidingCharacter(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_GuideBookData:_Response_ChangeGuidingCharacter: result = %s, character_id = %s", tostring(msg.result), tostring(msg.character_id))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_GuideBookData:_Response_ChangeGuidingCharacter", msg.result)
    return
  end
  self:_SetGuidingCharacterID(msg.character_id or 0)
end

function s_CSM_PDD_GuideBookData:Request_ChangeMaterialSwitchState(state, local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_GuideBookData:Request_ChangeMaterialSwitchState: material_switch_state = %s", tostring(state))
  if type(state) ~= "boolean" then
    _SP.Logger.LogWarn("s_CSM_PDD_GuideBookData:Request_ChangeMaterialSwitchState: Invalid state = %s", tostring(state))
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHANGE_MATERIAL_SWITCH_REQ, {material_switch_state = state}, true, nil ~= local_resp, local_resp)
end

function s_CSM_PDD_GuideBookData:_Response_ChangeMaterialSwitchState(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_GuideBookData:_Response_ChangeMaterialSwitchState: result = %s, material_switch_state = %s", tostring(msg.result), tostring(msg.material_switch_state))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_GuideBookData:_Response_ChangeMaterialSwitchState", msg.result)
    return
  end
  self:_SetMaterialSwitchState(msg.material_switch_state == true)
end

function s_CSM_PDD_GuideBookData:_OnEstablish()
  self:_SetGuidingCharacterID(0)
  self:_SetMaterialSwitchState(false)
  self:Request_Data()
end

function s_CSM_PDD_GuideBookData:_SetGuidingCharacterID(character_id)
  local old_character_id = self._server_state.character_id
  if old_character_id == character_id then
    return
  end
  self._server_state.character_id = character_id
  self._guiding_character_changed_delegate:Broadcast(character_id, old_character_id)
end

function s_CSM_PDD_GuideBookData:_SetMaterialSwitchState(state)
  local old_state = self._server_state.material_switch_state
  if old_state == state then
    return
  end
  self._server_state.material_switch_state = state
  self._material_switch_state_changed_delegate:Broadcast(state, old_state)
end

function s_CSM_PDD_GuideBookData:_InitGuideConfigData()
  local source_by_config_id = {}
  local sources_by_item_id = {}
  local material_group_by_item_id = {}
  local money_item_id_by_money_type = {}
  local team_plan_list_by_main_character = {}
  local material_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterMaterialGuideTable)
  local dungeon_group_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  local system_jump_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemJumpTable)
  if nil == material_table then
    _SP.Logger.LogCfgError("C_CharacterMaterialGuideTable", nil, nil, "s_CSM_PDD_GuideBookData:_InitGuideConfigData: table not found")
  else
    for _, row in pairs(material_table) do
      local material_group = row.MaterialGroup
      if type(row.ItemList) == "table" then
        for _, item_id in ipairs(row.ItemList) do
          local configured_group = material_group_by_item_id[item_id]
          if nil == configured_group then
            material_group_by_item_id[item_id] = material_group
          elseif configured_group ~= material_group and false ~= configured_group then
            material_group_by_item_id[item_id] = false
            _SP.Logger.LogCfgError("C_CharacterMaterialGuideTable", row.ID, "MaterialGroup", "s_CSM_PDD_GuideBookData:_InitGuideConfigData: conflicting MaterialGroup, ItemID = %s", tostring(item_id))
          end
        end
      end
      local source_data = self:_BuildMaterialSourceData(row, dungeon_group_table, system_jump_table)
      if nil ~= source_data then
        if nil ~= source_by_config_id[source_data.ConfigID] then
          _SP.Logger.LogCfgError("C_CharacterMaterialGuideTable", source_data.ConfigID, "ID", "s_CSM_PDD_GuideBookData:_InitGuideConfigData: duplicated ID")
        else
          source_by_config_id[source_data.ConfigID] = source_data
          for _, item_id in ipairs(source_data.ItemIDList) do
            local source_list = sources_by_item_id[item_id]
            if nil == source_list then
              source_list = {}
              sources_by_item_id[item_id] = source_list
            end
            source_list[#source_list + 1] = source_data
          end
        end
      end
    end
  end
  for _, source_list in pairs(sources_by_item_id) do
    _SP.SPUtil.SortByField(source_list, "ConfigID", true)
  end
  local money_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MoneyTable)
  if nil == money_table then
    _SP.Logger.LogCfgError("P_MoneyTable", nil, nil, "s_CSM_PDD_GuideBookData:_InitGuideConfigData: table not found")
  else
    for _, row in pairs(money_table) do
      if type(row.MoneyType) == "number" and "number" == type(row.ItemID) then
        local configured_item_id = money_item_id_by_money_type[row.MoneyType]
        if nil == configured_item_id then
          money_item_id_by_money_type[row.MoneyType] = row.ItemID
        elseif configured_item_id ~= row.ItemID and false ~= configured_item_id then
          money_item_id_by_money_type[row.MoneyType] = false
          _SP.Logger.LogCfgError("P_MoneyTable", row.ID, "MoneyType", "s_CSM_PDD_GuideBookData:_InitGuideConfigData: duplicated MoneyType = %s", tostring(row.MoneyType))
        end
      end
    end
  end
  local team_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTeamGuideTable)
  if nil == team_table then
    _SP.Logger.LogCfgError("C_CharacterTeamGuideTable", nil, nil, "s_CSM_PDD_GuideBookData:_InitGuideConfigData: table not found")
  else
    for _, row in pairs(team_table) do
      local plan_list = team_plan_list_by_main_character[row.MainCharacter]
      if nil == plan_list then
        plan_list = {}
        team_plan_list_by_main_character[row.MainCharacter] = plan_list
      end
      plan_list[#plan_list + 1] = row
    end
    for _, plan_list in pairs(team_plan_list_by_main_character) do
      _SP.SPUtil.SortByField(plan_list, "ID", true)
    end
  end
  local const_data = _SP.SPUtil.MakeDeepConst({
    SourceByConfigID = source_by_config_id,
    SourcesByItemID = sources_by_item_id,
    MaterialGroupByItemID = material_group_by_item_id,
    MoneyItemIDByMoneyType = money_item_id_by_money_type,
    TeamPlanListByMainCharacter = team_plan_list_by_main_character
  })
  self._source_by_config_id = const_data.SourceByConfigID
  self._sources_by_item_id = const_data.SourcesByItemID
  self._material_group_by_item_id = const_data.MaterialGroupByItemID
  self._money_item_id_by_money_type = const_data.MoneyItemIDByMoneyType
  self._team_plan_list_by_main_character = const_data.TeamPlanListByMainCharacter
end

function s_CSM_PDD_GuideBookData:_BuildMaterialSourceData(row, dungeon_group_table, system_jump_table)
  local item_id_list = {}
  if type(row.ItemList) == "table" then
    for _, item_id in ipairs(row.ItemList) do
      item_id_list[#item_id_list + 1] = item_id
    end
  end
  local dungeon_group_id, system_jump_id, title_trans_id
  if row.IsDungeonGroupID then
    dungeon_group_id = row.EntryID
  else
    system_jump_id = row.EntryID
  end
  if nil == dungeon_group_id and nil == system_jump_id then
    _SP.Logger.LogCfgError("C_CharacterMaterialGuideTable", row.ID, "EntryID", "s_CSM_PDD_GuideBookData:_BuildMaterialSourceData: DungeonGroupID and SystemJumpID are both nil")
    return nil
  end
  if nil ~= dungeon_group_id then
    local dungeon_group_cfg = nil ~= dungeon_group_table and dungeon_group_table[dungeon_group_id] or nil
    if nil ~= dungeon_group_cfg then
      title_trans_id = dungeon_group_cfg.DungeonGroupName
      if nil == system_jump_id and nil ~= dungeon_group_cfg.SystemJumpID and 0 ~= dungeon_group_cfg.SystemJumpID then
        system_jump_id = dungeon_group_cfg.SystemJumpID
      end
    end
  else
    local system_jump_cfg = nil ~= system_jump_table and system_jump_table[row.EntryID] or nil
    if nil ~= system_jump_cfg then
      title_trans_id = system_jump_cfg.Desc
    end
  end
  if nil == title_trans_id then
    _SP.Logger.LogCfgError("C_CharacterMaterialGuideTable", row.ID, "EntryID", "s_CSM_PDD_GuideBookData:_BuildMaterialSourceData: TitleTransID not found, EntryID = %s", tostring(row.EntryID))
    return nil
  end
  return {
    ConfigID = row.ID,
    ItemIDList = item_id_list,
    SystemJumpID = system_jump_id,
    DungeonGroupID = dungeon_group_id,
    TitleTransID = title_trans_id
  }
end

function s_CSM_PDD_GuideBookData:_AddMaterialCost(cost_map, item_id, count)
  if type(item_id) ~= "number" or type(count) ~= "number" or count <= 0 then
    return cost_map
  end
  cost_map[item_id] = (cost_map[item_id] or 0) + count
  return cost_map
end

function s_CSM_PDD_GuideBookData:_AddMoneyCost(cost_map, money_type, count)
  if type(money_type) ~= "number" or type(count) ~= "number" or count <= 0 then
    return cost_map
  end
  local item_id = self._money_item_id_by_money_type[money_type]
  if type(item_id) ~= "number" then
    _SP.Logger.LogCfgError("P_MoneyTable", money_type, "MoneyType", "s_CSM_PDD_GuideBookData:_AddMoneyCost: ItemID not found, MoneyType = %s", tostring(money_type))
    return cost_map
  end
  return self:_AddMaterialCost(cost_map, item_id, count)
end

function s_CSM_PDD_GuideBookData:_GroupMaterialCostMap(material_cost_map, out_material_data_by_group)
  if nil == material_cost_map then
    return out_material_data_by_group
  end
  local material_data_by_group = type(out_material_data_by_group) == "table" and out_material_data_by_group or nil
  for item_id, count in pairs(material_cost_map) do
    local material_group = self._material_group_by_item_id[item_id]
    if nil == material_group then
    elseif false ~= material_group then
      material_data_by_group = material_data_by_group or {}
      local material_data_list = material_data_by_group[material_group]
      if nil == material_data_list then
        material_data_list = {}
        material_data_by_group[material_group] = material_data_list
      end
      material_data_list[#material_data_list + 1] = {ItemID = item_id, Count = count}
    end
  end
  if nil ~= material_data_by_group then
    for _, material_data_list in pairs(material_data_by_group) do
      if #material_data_list > 1 then
        _SP.SPUtil.SortByField(material_data_list, "ItemID", true)
      end
    end
  end
  return material_data_by_group
end

function s_CSM_PDD_GuideBookData:_BuildSortedMaterialCostList(cost_map)
  if nil == cost_map then
    return nil
  end
  local cost_list
  for item_id, count in pairs(cost_map) do
    cost_list = cost_list or {}
    cost_list[#cost_list + 1] = {ItemID = item_id, Count = count}
  end
  if nil ~= cost_list and #cost_list > 1 then
    _SP.SPUtil.SortByField(cost_list, "ItemID", true)
  end
  return cost_list
end

function s_CSM_PDD_GuideBookData:_FillDungeonMaterialSourceRuntimeData(source_data, dungeon_source_data, repeatable_dungeon_system)
  if source_data.DungeonGroupID == nil or nil == repeatable_dungeon_system then
    return
  end
  local type_inst_data = repeatable_dungeon_system:GetDungeonTypeInstDataByGroupID(source_data.DungeonGroupID)
  if nil == type_inst_data then
    return
  end
  local type_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, type_inst_data.ID)
  if nil ~= type_cfg and nil ~= type_cfg.VitalityCost and type_cfg.VitalityCost > 0 then
    dungeon_source_data.StaminaCost = type_cfg.VitalityCost
  end
  dungeon_source_data.SystemJumpID = source_data.SystemJumpID
  dungeon_source_data.DungeonGroupID = source_data.DungeonGroupID
  if nil == type_inst_data.LimitParam or type_inst_data.LimitParam <= 0 then
    return
  end
  local limit_type = _SP.DataManager.DataEnumTypeConfig.DungeonLimitType
  local remaining_count
  if type_inst_data.LimitType == limit_type.Day then
    remaining_count = type_inst_data.CountDay
    dungeon_source_data.IsWeekLimit = false
  elseif type_inst_data.LimitType == limit_type.Week then
    remaining_count = type_inst_data.CountWeek
    dungeon_source_data.IsWeekLimit = true
  end
  if nil ~= remaining_count then
    dungeon_source_data.LimitParam = type_inst_data.LimitParam
    dungeon_source_data.PassRemainCount = remaining_count
  end
end

function s_CSM_PDD_GuideBookData:_BuildDungeonMaterialSourceList(cost_list)
  if nil == cost_list then
    return nil
  end
  local source_data_map, item_cost_map_by_source_id
  local repeatable_dungeon_system = self:GetOtherSubModule("RepeatableDungeonSystem")
  for _, cost_data in ipairs(cost_list) do
    local source_list = self._sources_by_item_id[cost_data.ItemID]
    if nil ~= source_list then
      for _, source_data in ipairs(source_list) do
        if nil == source_data_map then
          source_data_map = self.ParentSubModule:BorrowTempTable()
        end
        local dungeon_source_data = source_data_map[source_data.ConfigID]
        if nil == dungeon_source_data then
          dungeon_source_data = {
            SourceID = source_data.ConfigID,
            TitleTransID = source_data.TitleTransID
          }
          source_data_map[source_data.ConfigID] = dungeon_source_data
          self:_FillDungeonMaterialSourceRuntimeData(source_data, dungeon_source_data, repeatable_dungeon_system)
        end
        if nil == item_cost_map_by_source_id then
          item_cost_map_by_source_id = self.ParentSubModule:BorrowTempTable()
        end
        local item_cost_map = item_cost_map_by_source_id[source_data.ConfigID]
        if nil == item_cost_map then
          item_cost_map = self.ParentSubModule:BorrowTempTable()
          item_cost_map_by_source_id[source_data.ConfigID] = item_cost_map
        end
        item_cost_map[cost_data.ItemID] = cost_data.Count
      end
    end
  end
  local source_data_list
  if nil ~= source_data_map then
    for source_id, source_data in pairs(source_data_map) do
      if nil ~= item_cost_map_by_source_id then
        local item_cost_map = item_cost_map_by_source_id[source_id]
        source_data.ItemList = self:_BuildSortedMaterialCostList(item_cost_map)
        self.ParentSubModule:ReturnTempTable(item_cost_map)
      end
      source_data_list = source_data_list or {}
      source_data_list[#source_data_list + 1] = source_data
    end
    if nil ~= item_cost_map_by_source_id then
      self.ParentSubModule:ReturnTempTable(item_cost_map_by_source_id)
    end
    self.ParentSubModule:ReturnTempTable(source_data_map)
  end
  if nil ~= source_data_list and #source_data_list > 1 then
    _SP.SPUtil.SortByField(source_data_list, "SourceID", true)
  end
  return source_data_list
end

function s_CSM_PDD_GuideBookData:_ResolveCharacterTarget(character_id, world_level)
  local target_break_level = self.ParentSubModule.CharacterDataClass.MIN_BREAK_LEVEL
  local max_break_level = self._character_data_system:GetMaxBreakLevelFromTable(character_id)
  for break_level = target_break_level, max_break_level - 1 do
    if world_level < self._character_data_system:GetBreakNeedWorldLevelFromTable(character_id, break_level) then
      break
    end
    target_break_level = break_level + 1
  end
  local target_level = self.ParentSubModule.CharacterDataClass.GetMaxLevelByBreakLevel(target_break_level)
  return target_break_level, target_level
end

function s_CSM_PDD_GuideBookData:_AccumulateCharacterLevelCost(character_id, current_exp, current_level, target_level, material_cost_map, insufficient_only)
  local required_exp = -current_exp
  for level = current_level, target_level - 1 do
    required_exp = required_exp + self._character_data_system:GetMaxExpFromTable(character_id, level)
  end
  if required_exp <= 0 then
    return 0, 0, material_cost_map
  end
  local money_cost = self._character_data_system:GetLevelUpMoneyCostFromTable(character_id, current_level, target_level)
  material_cost_map = self:_AddMoneyCost(material_cost_map, self._character_data_system:GetMoneyType(), money_cost)
  local purple_exp_item_id = self.ParentSubModule.CharacterDataClass.LEVEL_UP_COST_ITEM_ID_3
  local purple_exp
  local exp_item_list = self._character_data_system:GetExpItemList()
  if nil ~= exp_item_list then
    for _, exp_item in ipairs(exp_item_list) do
      if exp_item.item_id == purple_exp_item_id then
        purple_exp = exp_item.exp
        if not insufficient_only then
          break
        end
      elseif insufficient_only then
        required_exp = required_exp - exp_item.exp * self.ParentSubModule:GetItemCount(exp_item.item_id)
        if required_exp <= 0 then
          return 0, 0, material_cost_map
        end
      end
    end
  end
  if type(purple_exp) ~= "number" or purple_exp <= 0 then
    _SP.Logger.LogWarn("s_CSM_PDD_GuideBookData:_AccumulateCharacterLevelCost: Purple exp item has invalid config, item_id = %s, exp = %s", tostring(purple_exp_item_id), tostring(purple_exp))
    return required_exp, 0, material_cost_map
  end
  local count = math.ceil(required_exp / purple_exp)
  material_cost_map = self:_AddMaterialCost(material_cost_map, purple_exp_item_id, count)
  local exp_spill = count * purple_exp - required_exp
  return required_exp, exp_spill, material_cost_map
end

function s_CSM_PDD_GuideBookData:_AccumulateCharacterBreakCost(character_id, current_break_level, target_break_level, material_cost_map)
  for break_level = current_break_level, target_break_level - 1 do
    local cost_item_list, cost_currency = self._character_data_system:GetBreakUpCostFromTable(character_id, break_level)
    if nil ~= cost_item_list then
      for _, cost_item in ipairs(cost_item_list) do
        material_cost_map = self:_AddMaterialCost(material_cost_map, cost_item.item_id, cost_item.cost_count)
      end
    end
    if nil ~= cost_currency then
      material_cost_map = self:_AddMoneyCost(material_cost_map, cost_currency.item_id, cost_currency.cost_count)
    end
  end
  return material_cost_map
end

function s_CSM_PDD_GuideBookData:_AccumulateTalentCost(character_id, character_inst_id, target_level, target_break_level, material_cost_map)
  local talent_template_data = self._talent_data_system:GetCharacterTalentTemplateData(character_id, true)
  if nil == talent_template_data then
    return material_cost_map
  end
  local talent_material_data_list = self.ParentSubModule:BorrowTempTable()
  for node_id in pairs(talent_template_data.SkillNodeTemplateMap) do
    if target_level >= self._talent_data_system:GetNodeUnlockLevelFromTable(character_id, node_id) then
      local current_node_level = nil ~= character_inst_id and self._talent_data_system:GetNodeLevelDetails(character_inst_id, node_id) or 0
      local max_node_level = self._talent_data_system:GetNodeMaxLevelFromTable(character_id, node_id)
      local _, money_cost = self._talent_data_system:GetNodeLevelUpCostFromTable(character_id, node_id, current_node_level, max_node_level, target_break_level, talent_material_data_list)
      material_cost_map = self:_AddMoneyCost(material_cost_map, _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins, money_cost)
    end
  end
  for node_id in pairs(talent_template_data.AttributeNodeTemplateMap) do
    local current_node_level = nil ~= character_inst_id and self._talent_data_system:GetNodeLevelDetails(character_inst_id, node_id) or 0
    if current_node_level < 1 and target_level >= self._talent_data_system:GetNodeUnlockLevelFromTable(character_id, node_id) then
      local _, money_cost = self._talent_data_system:GetNodeLevelUpCostFromTable(character_id, node_id, current_node_level, 1, target_break_level, talent_material_data_list)
      material_cost_map = self:_AddMoneyCost(material_cost_map, _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins, money_cost)
    end
  end
  for _, cost_item in ipairs(talent_material_data_list) do
    material_cost_map = self:_AddMaterialCost(material_cost_map, cost_item.id, cost_item.cost_count)
  end
  self.ParentSubModule:ReturnTempTable(talent_material_data_list)
  return material_cost_map
end

function s_CSM_PDD_GuideBookData:_GetWorldLevelMax()
  local P_WorldLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldLevelTable)
  if nil == P_WorldLevelTable then
    _SP.Logger.LogCfgError("P_WorldLevelTable", nil, nil, "P_WorldLevelTable not found !")
    return 1
  end
  local world_level_max = 1
  for world_level, _ in pairs(P_WorldLevelTable) do
    if world_level > world_level_max then
      world_level_max = world_level
    end
  end
  return world_level_max
end

function s_CSM_PDD_GuideBookData:_CalculateCharacterGuideBookMaterialCost(character_id, insufficient_only, use_max_world_level, out_material_data_by_group)
  if type(character_id) ~= "number" or character_id <= 0 then
    _SP.Logger.LogWarn([[
s_CSM_PDD_GuideBookData:GetCharacterGuideBookMaterialRequirement: Invalid character_id = %s 
%s]], tostring(character_id), debug.traceback())
    return out_material_data_by_group
  end
  local character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id)
  if nil == character_cfg then
    _SP.Logger.LogCfgError("P_CharacterTable", character_id, "ID", "s_CSM_PDD_GuideBookData:GetCharacterGuideBookMaterialRequirement: character not found")
    return out_material_data_by_group
  end
  if nil == use_max_world_level then
    use_max_world_level = self._server_state.material_switch_state
  end
  local world_level = use_max_world_level and self:_GetWorldLevelMax() or _SP.NetWork:GetWorldLevelCur()
  local target_break_level, target_level = self:_ResolveCharacterTarget(character_id, world_level)
  local character_data = self._character_data_system:GetCharacterDataByTID(character_id, true)
  local current_level = nil ~= character_data and character_data.level or self.ParentSubModule.CharacterDataClass.MIN_LEVEL
  local current_exp = nil ~= character_data and character_data.exp or self.ParentSubModule.CharacterDataClass.MIN_EXP
  local current_break_level = nil ~= character_data and character_data.break_level or self.ParentSubModule.CharacterDataClass.MIN_BREAK_LEVEL
  local character_inst_id = nil ~= character_data and character_data.inst_id or nil
  target_level = math.max(target_level, current_level)
  target_break_level = math.max(target_break_level, current_break_level)
  local material_cost_map = self.ParentSubModule:BorrowTempTable()
  local _, _, accumulated_material_cost_map = self:_AccumulateCharacterLevelCost(character_id, current_exp, current_level, target_level, material_cost_map, insufficient_only)
  material_cost_map = accumulated_material_cost_map
  material_cost_map = self:_AccumulateCharacterBreakCost(character_id, current_break_level, target_break_level, material_cost_map)
  material_cost_map = self:_AccumulateTalentCost(character_id, character_inst_id, target_level, target_break_level, material_cost_map)
  if insufficient_only then
    for item_id, count in pairs(material_cost_map) do
      local insufficient_count = count - self.ParentSubModule:GetItemCount(item_id)
      material_cost_map[item_id] = insufficient_count > 0 and insufficient_count or nil
    end
  end
  local material_data_by_group = self:_GroupMaterialCostMap(material_cost_map, out_material_data_by_group)
  self.ParentSubModule:ReturnTempTable(material_cost_map)
  return material_data_by_group
end

function s_CSM_PDD_GuideBookData:GetGuidingCharacterID()
  return self._server_state.character_id
end

function s_CSM_PDD_GuideBookData:GetMaterialSwitchState()
  return self._server_state.material_switch_state
end

function s_CSM_PDD_GuideBookData:GetGuideBookMaterialSourceData(source_id)
  return self._source_by_config_id[source_id]
end

function s_CSM_PDD_GuideBookData:IsGuideBookMaterialSourceReachable(source_id, out_reachable_data)
  local reachable_data = type(out_reachable_data) == "table" and out_reachable_data or {}
  local is_valid = false
  local is_enable = false
  local is_unlock = false
  local source_data = self._source_by_config_id[source_id]
  if nil ~= source_data then
    if nil ~= source_data.DungeonGroupID then
      local dungeon_system_function_type = _SP.SystemFunctionController.Config.SystemFunctionType.DungeonsLvSelectUI
      local repeatable_dungeon_system = self:GetOtherSubModule("RepeatableDungeonSystem")
      is_valid = _SP.SystemFunctionController:IsSystemFunctionValid(dungeon_system_function_type)
      is_enable = _SP.SystemFunctionController:IsSystemFunctionEnable(dungeon_system_function_type)
      is_unlock = nil ~= repeatable_dungeon_system and repeatable_dungeon_system:IsDungeonGroupUnlock(source_data.DungeonGroupID) or false
    elseif nil ~= source_data.SystemJumpID then
      local is_jump_valid = _SP.SystemFunctionController:IsSystemJumpValid(source_data.SystemJumpID)
      local is_jump_param_valid = _SP.SystemFunctionController:IsSystemJumpParamValid(source_data.SystemJumpID)
      is_valid = is_jump_valid and is_jump_param_valid
      is_enable = _SP.SystemFunctionController:IsSystemJumpEnable(source_data.SystemJumpID)
      is_unlock = _SP.SystemFunctionController:IsSystemJumpUnlock(source_data.SystemJumpID)
    end
  end
  reachable_data.IsValid = is_valid
  reachable_data.IsEnable = is_enable
  reachable_data.IsUnlock = is_unlock
  reachable_data.IsReachable = is_valid and is_enable and is_unlock
  return reachable_data
end

function s_CSM_PDD_GuideBookData:GotoGuideBookMaterialSource(source_id)
  local source_data = self._source_by_config_id[source_id]
  if nil == source_data then
    _SP.Logger.LogWarn("s_CSM_PDD_GuideBookData:GotoGuideBookMaterialSource: source not found, source_id = %s", tostring(source_id))
    return nil
  end
  if nil ~= source_data.SystemJumpID and source_data.SystemJumpID > 0 then
    return _SP.SystemFunctionController:ExecuteSystemJump(source_data.SystemJumpID)
  end
  if nil ~= source_data.DungeonGroupID then
    return _SP.SystemFunctionController:SwitchGroupByUserOperation("DungeonsLvSelectUI", {
      source_data.DungeonGroupID
    }, "active_reason")
  end
  _SP.Logger.LogWarn("s_CSM_PDD_GuideBookData:GotoGuideBookMaterialSource: jump target not found, source_id = %s", tostring(source_id))
  return nil
end

function s_CSM_PDD_GuideBookData:GetCharacterMotiveGuideData(character_id)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterMotiveGuideTable, character_id)
end

function s_CSM_PDD_GuideBookData:GetCharacterEquipmentGuideData(character_id)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterEquipmentGuideTable, character_id)
end

function s_CSM_PDD_GuideBookData:GetCharacterTeamGuidePlanList(main_character_id)
  return self._team_plan_list_by_main_character[main_character_id]
end

function s_CSM_PDD_GuideBookData:GetCharacterGuideBookMaterialRequirement(character_id, insufficient_only, use_max_world_level, out_material_data_by_group)
  return self:_CalculateCharacterGuideBookMaterialCost(character_id, insufficient_only, use_max_world_level, out_material_data_by_group) or {}
end

function s_CSM_PDD_GuideBookData:GetCharacterGuideBookMaterialSource(character_id, insufficient_only, use_max_world_level, out_source_data_by_group)
  local material_data = self.ParentSubModule:BorrowTempTable()
  self:_CalculateCharacterGuideBookMaterialCost(character_id, insufficient_only, use_max_world_level, material_data)
  if type(out_source_data_by_group) ~= "table" then
    out_source_data_by_group = {}
  end
  for material_group, cost_list in pairs(material_data) do
    local source_data_list = self:_BuildDungeonMaterialSourceList(cost_list)
    if nil ~= source_data_list then
      out_source_data_by_group[material_group] = source_data_list
    end
  end
  self.ParentSubModule:ReturnTempTable(material_data)
  return out_source_data_by_group
end

function s_CSM_PDD_GuideBookData:RegisterGuidingCharacterChangedDelegate(lua_object, callback, ...)
  return self._guiding_character_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_GuideBookData:UnRegisterGuidingCharacterChangedDelegate(bind_id)
  self._guiding_character_changed_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_GuideBookData:RegisterMaterialSwitchStateChangedDelegate(lua_object, callback, ...)
  return self._material_switch_state_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_GuideBookData:UnRegisterMaterialSwitchStateChangedDelegate(bind_id)
  self._material_switch_state_changed_delegate:UnRegister(bind_id)
end

return s_CSM_PDD_GuideBookData
