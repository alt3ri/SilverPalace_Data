local TalentData = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/TalentData")
local s_CSM_PDD_TalentData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_TalentData:OnConstruct()
  self._outside_attribute_system = self:GetSubModuleOtherSystem("CharacterOutsideAttribute")
  self._skill_template_map = {}
  self._node_template_map = {}
  self._character_template_map = {}
  self._character_template_const_map = {}
  self._talent_data = {}
  self._talent_unlock_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._talent_level_up_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._talent_data_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._talent_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TALENT_QUERY.cmd, self, self._Response_TalentData)
  self._talent_level_up_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TALENT_LEVEL_UP.cmd, self, self._Response_TalentLevelUp)
  self._talent_level_changed_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TALENT_LEVEL_CHANGED_NTF.cmd, self, self._Response_TalentLevelChanged)
  self._talent_data_waiting_handle = nil
  self:_InitDataTemplate()
end

function s_CSM_PDD_TalentData:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_TalentData()
  self._talent_data_waiting_handle = waiting_list:RegisterWaitingList("PlayerDetailData_TalentData")
end

function s_CSM_PDD_TalentData:OnInitialize()
end

function s_CSM_PDD_TalentData:OnUnInitialize()
  _SP.SPUtil.ResetTable(self._talent_data)
  _SP.NetWork:UnRegisterNetHandler(self._talent_data_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._talent_level_up_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._talent_level_changed_event_id)
  if self._talent_data_waiting_handle ~= nil then
    self._talent_data_waiting_handle:OnWaitingOver()
    self._talent_data_waiting_handle = nil
  end
end

function s_CSM_PDD_TalentData:Request_TalentData(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TalentData:Request_TalentData")
  _SP.SPUtil.ResetTable(self._talent_data)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TALENT_QUERY, {}, false, nil ~= local_resp, local_resp)
end

function s_CSM_PDD_TalentData:_OnEstablish()
  self:Request_TalentData()
end

function s_CSM_PDD_TalentData:_Response_TalentData(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TalentData:_Response_TalentData")
  if self._talent_data_waiting_handle ~= nil then
    self._talent_data_waiting_handle:OnWaitingOver()
    self._talent_data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_TalentData:_Response_TalentData", msg.result)
    return
  end
  for _, talent_info in pairs(msg.infos) do
    self:_ParseTalentInfo(talent_info)
    self:BroadcastTalentDataChanged(talent_info.inst_id)
  end
end

function s_CSM_PDD_TalentData:Request_TalentLevelUp(inst_id, node_id, local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TalentData:Request_TalentLevelUp: %s, %s", tostring(inst_id), tostring(node_id))
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:Request_TalentLevelUp: Invalid inst_id = %s !", tostring(inst_id))
    return
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:Request_TalentLevelUp: Invalid node_id = %s !", tostring(node_id))
    return
  end
  if not self:IsNodeCanLevelUp(inst_id, node_id, true) then
    return
  end
  if not self:IsNodeLevelUpCostEnough(inst_id, node_id) then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:Request_TalentLevelUp: Character(%s)'s node(%s) cost item or currency does not match !", tostring(inst_id), tostring(node_id))
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TALENT_LEVEL_UP, {inst_id = inst_id, node_id = node_id}, true, nil ~= local_resp, local_resp)
end

function s_CSM_PDD_TalentData:_Response_TalentLevelUp(msg)
  local result, inst_id, node_info = msg.result, msg.inst_id, msg.node_info
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TalentData:_Response_TalentLevelUp: result: %s, inst_id: %s, node_info: %s", tostring(result), tostring(inst_id), _SP.TableToString(node_info, 1))
  if 0 ~= result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_TalentData:_Response_TalentLevelUp", result)
    local level = self:GetNodeLevelDetails(inst_id, node_info.node_id)
    self._talent_level_up_delegate:Broadcast(result, inst_id, node_info.node_id, level, level)
    return
  end
  self:_ParseTalentNodeInfo(inst_id, node_info)
end

function s_CSM_PDD_TalentData:_Response_TalentLevelChanged(msg)
  local inst_id, node_info = msg.inst_id, msg.node_info
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TalentData:_Response_TalentLevelChanged: inst_id: %s, node_info: %s", tostring(inst_id), _SP.TableToString(node_info, 1))
  self:_ParseTalentNodeInfo(inst_id, node_info)
end

function s_CSM_PDD_TalentData:_InitDataTemplate()
  if self._is_init then
    return
  end
  local P_SkillGrowthTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SkillGrowthTable)
  local C_SkillGrowthUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable)
  local C_SkillTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillTypeTable)
  local C_SkillDetailsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillDetailsTable)
  local C_SkillDetailsFormatTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillDetailsFormatTable)
  if nil == P_SkillGrowthTable then
    _SP.Logger.LogCfgError("P_SkillGrowthTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: P_SkillGrowthTable not found !")
  elseif nil == C_SkillGrowthUITable then
    _SP.Logger.LogCfgError("C_SkillGrowthUITable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: C_SkillGrowthUITable not found !")
  elseif nil == C_SkillTypeTable then
    _SP.Logger.LogCfgError("C_SkillTypeTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: C_SkillTypeTable not found !")
  elseif nil == C_SkillDetailsTable then
    _SP.Logger.LogCfgError("C_SkillDetailsTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: C_SkillDetailsTable not found !")
  elseif nil == C_SkillDetailsFormatTable then
    _SP.Logger.LogCfgError("C_SkillDetailsFormatTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: C_SkillDetailsFormatTable not found !")
  else
    for _, row in pairs(P_SkillGrowthTable) do
      local skill_ui_cfg = C_SkillGrowthUITable[row.ID]
      if nil == skill_ui_cfg then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: C_SkillGrowthUITable row not found by ID = %s", tostring(row.ID))
      end
      local skill_type_cfg = C_SkillTypeTable[row.Type]
      if nil == skill_type_cfg then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: C_SkillTypeTable row not found by ID = %s", tostring(row.Type))
      end
      local details_list
      if nil ~= skill_ui_cfg and nil ~= skill_ui_cfg.DetailsID then
        for _, details_id in ipairs(skill_ui_cfg.DetailsID) do
          local details_cfg = C_SkillDetailsTable[details_id]
          local format_cfg = nil ~= details_cfg and C_SkillDetailsFormatTable[details_cfg.FormatID] or nil
          if nil ~= details_cfg and nil ~= format_cfg then
            if nil == details_list then
              details_list = {}
            end
            local level_to_values = {}
            if nil ~= details_cfg.Values then
              for level, values_str in ipairs(details_cfg.Values) do
                local values = {}
                string.gsub(values_str, "[^$]+", function(value)
                  values[#values + 1] = value
                end)
                level_to_values[level] = values
              end
            end
            details_list[#details_list + 1] = {
              Name = format_cfg.Name,
              Format = format_cfg.Format,
              LevelToValues = level_to_values
            }
          end
        end
      end
      local skill_template_data = {
        ID = row.ID,
        Type = row.Type,
        TypeName = nil ~= skill_type_cfg and skill_type_cfg.Name or nil,
        TypeOrder = nil ~= skill_type_cfg and skill_type_cfg.Order or math.huge,
        InitLevel = row.InitLevel,
        DamageIDList = row.DamageIDs,
        BuffIDList = row.BuffIDs,
        AffixIDList = row.AffixIDs,
        Name = nil ~= skill_ui_cfg and skill_ui_cfg.Name or nil,
        Intro = nil ~= skill_ui_cfg and skill_ui_cfg.Intro or nil,
        IntroValues = nil ~= skill_ui_cfg and skill_ui_cfg.IntroValues or nil,
        IconPath = nil ~= skill_ui_cfg and skill_ui_cfg.IconPath or nil,
        DetailsList = details_list
      }
      self._skill_template_map[row.ID] = skill_template_data
    end
  end
  local P_TalentNodeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentNodeTable)
  if nil == P_TalentNodeTable then
    _SP.Logger.LogCfgError("P_TalentNodeTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: P_TalentNodeTable not found !")
  else
    for _, row in pairs(P_TalentNodeTable) do
      if nil == row.TemplateID then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentNodeTable column TemplateID = %s in row with ID = %s", tostring(row.TemplateID), tostring(row.ID))
      elseif nil == row.NodeID then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentNodeTable column NodeID = %s in row with ID = %s", tostring(row.NodeID), tostring(row.ID))
      else
        local template_data_map = self._node_template_map[row.TemplateID]
        if nil == template_data_map then
          template_data_map = {}
          self._node_template_map[row.TemplateID] = template_data_map
        end
        if nil ~= template_data_map[row.NodeID] then
          _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Duplicated P_TalentNodeTable column NodeID = %s in row with ID = %s", tostring(row.NodeID), tostring(row.ID))
        else
          local parent_node_set
          if nil ~= row.ParentIDList then
            parent_node_set = {}
            for _, node_id in pairs(row.ParentIDList) do
              parent_node_set[node_id] = true
            end
          end
          template_data_map[row.NodeID] = {
            ID = row.NodeID,
            UnlockLevel = row.UnlockLevel or 0,
            ParentNodeSet = parent_node_set
          }
        end
      end
    end
    local temp_table = self.ParentSubModule:BorrowTempTable(true)
    for template_id, template_data_map in pairs(self._node_template_map) do
      for _, template_data in pairs(template_data_map) do
        if nil ~= template_data.ParentNodeSet then
          for node_id, _ in pairs(template_data.ParentNodeSet) do
            if nil == template_data_map[node_id] then
              _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Parent NodeID = %s not found in P_TalentNodeTable with TemplateID = %s", tostring(node_id), tostring(template_id))
              temp_table[#temp_table + 1] = node_id
            end
          end
          for _, node_id in ipairs(temp_table) do
            template_data.ParentNodeSet[node_id] = false
          end
          _SP.SPUtil.ResetTable(temp_table)
        end
      end
    end
    self.ParentSubModule:ReturnTempTable(temp_table, true)
  end
  local P_TalentTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentTemplateTable)
  if nil == P_TalentTemplateTable then
    _SP.Logger.LogCfgError("P_TalentTemplateTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: P_TalentTemplateTable not found !")
  else
    for _, row in pairs(P_TalentTemplateTable) do
      if nil == row.CharacterID then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentTemplateTable column CharacterID = %s in row with ID = %s", tostring(row.CharacterID), tostring(row.ID))
      elseif nil == row.TemplateID or nil == self._node_template_map[row.TemplateID] then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentTemplateTable column TemplateID = %s in row with ID = %s", tostring(row.TemplateID), tostring(row.ID))
      elseif nil ~= self._character_template_map[row.CharacterID] then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Duplicated P_TalentTemplateTable column CharacterID = %s in row with ID = %s", tostring(row.CharacterID), tostring(row.ID))
      else
        self._character_template_map[row.CharacterID] = {
          CharacterID = row.CharacterID,
          TemplateID = row.TemplateID,
          SkillNodeTemplateMap = {},
          AttributeNodeTemplateMap = {}
        }
      end
    end
  end
  local P_TalentSkillContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentSkillContentTable)
  if nil == P_TalentSkillContentTable then
    _SP.Logger.LogCfgError("P_TalentSkillContentTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: P_TalentSkillContentTable not found !")
  elseif nil == P_SkillGrowthTable then
    _SP.Logger.LogCfgError("P_TalentSkillContentTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: P_SkillGrowthTable not found !")
  else
    for _, row in pairs(P_TalentSkillContentTable) do
      if nil == row.CharacterID then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentSkillContentTable column CharacterID = %s in row with ID = %s", tostring(row.CharacterID), tostring(row.ID))
      elseif nil == row.NodeID then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentSkillContentTable column NodeID = %s in row with ID = %s", tostring(row.NodeID), tostring(row.ID))
      elseif nil == row.SkillID or nil == P_SkillGrowthTable[row.SkillID] then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentSkillContentTable column SkillID = %s in row with ID = %s", tostring(row.SkillID), tostring(row.ID))
      else
        local character_template_data = self:_GetCharacterTalentTemplateData(row.CharacterID)
        if nil ~= character_template_data then
          local skill_node_template_data = character_template_data.SkillNodeTemplateMap[row.NodeID]
          if nil == skill_node_template_data then
            local node_template_data = self:_GetTalentNodeTemplateData(character_template_data.TemplateID, row.NodeID)
            if nil ~= node_template_data then
              local skill_cfg = P_SkillGrowthTable[row.SkillID]
              character_template_data.SkillNodeTemplateMap[row.NodeID] = {
                BaseData = node_template_data,
                MaxLevel = row.Level,
                SkillID = row.SkillID,
                SkillType = skill_cfg.Type,
                SkillInitLevel = skill_cfg.InitLevel or 0,
                SkillAffixIDList = skill_cfg.AffixIDs,
                BreakLevelLimitMap = {
                  [row.Level] = row.BreakLevel
                }
              }
            end
            local skill_template_data = self:GetSkillGrowthTemplateData(row.SkillID)
            if nil ~= skill_template_data and nil == skill_template_data.OwnerCharacterID then
              skill_template_data.OwnerCharacterID = row.CharacterID
            end
          elseif skill_node_template_data.SkillID ~= row.SkillID then
            _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentSkillContentTable column SkillID = %s (should be %s) in row with ID = %s", tostring(row.SkillID), tostring(skill_node_template_data.SkillID), tostring(row.ID))
          else
            if skill_node_template_data.MaxLevel < row.Level then
              skill_node_template_data.MaxLevel = row.Level
            end
            skill_node_template_data.BreakLevelLimitMap[row.Level] = row.BreakLevel
          end
        end
      end
    end
  end
  local P_TalentAttributeContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentAttributeContentTable)
  if nil == P_TalentAttributeContentTable then
    _SP.Logger.LogCfgError("P_TalentAttributeContentTable", nil, nil, "s_CSM_PDD_TalentData:_InitDataTemplate: P_TalentAttributeContentTable not found !")
  else
    for _, row in pairs(P_TalentAttributeContentTable) do
      if nil == row.CharacterID then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentAttributeContentTable column CharacterID = %s in row with ID = %s", tostring(row.CharacterID), tostring(row.ID))
      elseif nil == row.NodeID then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentAttributeContentTable column NodeID = %s in row with ID = %s", tostring(row.NodeID), tostring(row.ID))
      elseif nil == row.AttributeType then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentAttributeContentTable column AttributeType = %s in row with ID = %s", tostring(row.AttributeType), tostring(row.ID))
      elseif nil == row.AttributeValue then
        _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Invalid P_TalentAttributeContentTable column AttributeValue = %s in row with ID = %s", tostring(row.AttributeValue), tostring(row.ID))
      else
        local character_template_data = self:_GetCharacterTalentTemplateData(row.CharacterID)
        if nil ~= character_template_data then
          if nil == character_template_data.AttributeNodeTemplateMap[row.NodeID] then
            local node_template_data = self:_GetTalentNodeTemplateData(character_template_data.TemplateID, row.NodeID)
            if nil ~= node_template_data then
              character_template_data.AttributeNodeTemplateMap[row.NodeID] = {
                BaseData = node_template_data,
                MaxLevel = 1,
                AttributeType = row.AttributeType,
                AttributeValue = row.AttributeValue
              }
            end
          else
            _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_InitDataTemplate: Duplicated P_TalentAttributeContentTable column NodeID = %s in row with ID = %s", tostring(row.NodeID), tostring(row.ID))
          end
        end
      end
    end
  end
  self._is_init = true
end

function s_CSM_PDD_TalentData:_GetTalentNodeTemplateDataMap(template_id, try)
  local template_data_map = self._node_template_map[template_id]
  if nil == template_data_map and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetTalentNodeTemplateDataMap: TemplateID = %s not found in P_TalentNodeTable", tostring(template_id))
  end
  return template_data_map
end

function s_CSM_PDD_TalentData:_GetTalentNodeTemplateData(template_id, node_id, try)
  local template_data_map = self:_GetTalentNodeTemplateDataMap(template_id, try)
  if nil == template_data_map then
    return nil
  end
  local template_data = template_data_map[node_id]
  if nil == template_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetTalentNodeTemplateData: NodeID = %s not found in P_TalentNodeTable with TemplateID = %s", tostring(node_id), tostring(template_id))
  end
  return template_data
end

function s_CSM_PDD_TalentData:_GetCharacterTalentTemplateData(character_id, try)
  local character_template_data = self._character_template_map[character_id]
  if nil == character_template_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetCharacterTalentTemplateData: Can't find TemplateID in P_TalentTemplateTable with CharacterID = %s", tostring(character_id))
  end
  return character_template_data
end

function s_CSM_PDD_TalentData:_GetCharacterSkillTalentNodeTemplateDataMap(character_id, try)
  local character_template_data = self:_GetCharacterTalentTemplateData(character_id, try)
  return nil ~= character_template_data and character_template_data.SkillNodeTemplateMap or nil
end

function s_CSM_PDD_TalentData:_GetCharacterSkillTalentNodeTemplateData(character_id, node_id, try)
  local skill_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_id, try)
  if nil == skill_template_data_map then
    return nil
  end
  local skill_template_data = skill_template_data_map[node_id]
  if nil == skill_template_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetCharacterSkillTalentNodeTemplateData: Skill node not found by character id = %s and node id = %s", tostring(character_id), tostring(node_id))
  end
  return skill_template_data
end

function s_CSM_PDD_TalentData:_GetCharacterAttributeTalentNodeTemplateDataMap(character_id, try)
  local character_template_data = self:_GetCharacterTalentTemplateData(character_id, try)
  return nil ~= character_template_data and character_template_data.AttributeNodeTemplateMap or nil
end

function s_CSM_PDD_TalentData:_GetCharacterAttributeTalentNodeTemplateData(character_id, node_id, try)
  local attr_template_data_map = self:_GetCharacterAttributeTalentNodeTemplateDataMap(character_id, try)
  if nil == attr_template_data_map then
    return nil
  end
  local attr_template_data = attr_template_data_map[node_id]
  if nil == attr_template_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetCharacterSkillTalentNodeTemplateData: Attribute node not found by character id = %s and node id = %s", tostring(character_id), tostring(node_id))
  end
  return attr_template_data
end

function s_CSM_PDD_TalentData:_BuildCharacterTalentData(inst_id, character_id)
  return TalentData.New(inst_id, character_id)
end

function s_CSM_PDD_TalentData:_GetCharacterTalentData(inst_id, try)
  local character_talent_data = self._talent_data[inst_id]
  if nil == character_talent_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetCharacterTalentData: CharacterTalentData not found by character instance id = %s !", tostring(inst_id))
  end
  return character_talent_data
end

function s_CSM_PDD_TalentData:_GetCharacterTalentNodeData(inst_id, node_id, try)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return
  end
  local node_data = character_talent_data.SkillNodeMap[node_id]
  if nil == node_data then
    node_data = character_talent_data.AttributeNodeMap[node_id]
  end
  if nil == node_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetCharacterTalentNodeData: TalentNodeData not found by character instance id = %s and node id = %s !", tostring(inst_id), tostring(node_id))
  end
  return node_data
end

function s_CSM_PDD_TalentData:_ParseTalentNodeInfo(inst_id, talent_node_info, is_init)
  if nil == talent_node_info then
    return
  end
  local node_id = talent_node_info.node_id
  local node_data = self:_GetCharacterTalentNodeData(inst_id, node_id)
  if nil == node_data then
    return
  end
  local base_level_before = node_data.Level
  local base_level_after = talent_node_info.level
  local level_before = base_level_before + node_data.ExtraLevel
  local level_after = base_level_after + talent_node_info.extra_level
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil ~= character_talent_data then
    character_talent_data:ParseNodeFromProtocol(talent_node_info)
  end
  if not is_init and level_before ~= level_after then
    if self:IsSkillNode(inst_id, node_id) then
      local skill_id = self:GetNodeSkillID(inst_id, node_id)
      local skill_template_data = nil ~= skill_id and self:GetSkillGrowthTemplateData(skill_id) or nil
      if nil ~= skill_template_data then
        level_before = level_before + skill_template_data.InitLevel
        level_after = level_after + skill_template_data.InitLevel
      end
    elseif self:IsAttributeNode(inst_id, node_id) then
      self:_RefreshTalentOutsideAttribute(inst_id)
    end
    if 0 == base_level_before and base_level_after > 0 then
      self._talent_unlock_delegate:Broadcast(inst_id, node_id)
    end
    self._talent_level_up_delegate:Broadcast(0, inst_id, node_id, level_before, level_after)
    self:BroadcastTalentDataChanged(inst_id)
  end
end

function s_CSM_PDD_TalentData:_ParseTalentInfo(talent_info)
  if nil == talent_info then
    return
  end
  local inst_id = talent_info.inst_id
  self:InitCharacterTalentData(inst_id, self.ParentSubModule:GetCharacterIDByInstID(inst_id))
  for _, talent_node_info in ipairs(talent_info.nodes) do
    self:_ParseTalentNodeInfo(inst_id, talent_node_info, true)
  end
  self:_RefreshTalentOutsideAttribute(inst_id)
end

function s_CSM_PDD_TalentData:_GetTalentNodeConfig(template_id, node_id, try)
  local P_TalentNodeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentNodeTable)
  if nil == P_TalentNodeTable then
    _SP.Logger.LogCfgError("P_TalentNodeTable", nil, nil, "s_CSM_PDD_TalentData:_GetTalentNodeConfig: P_TalentNodeTable not found !")
    return nil
  end
  for _, row in pairs(P_TalentNodeTable) do
    if row.TemplateID == template_id and row.NodeID == node_id then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetTalentNodeConfig: P_TalentNodeTable row not found by template id = %s and node id = %s", tostring(template_id), tostring(node_id))
  end
  return nil
end

function s_CSM_PDD_TalentData:_GetSkillTalentContentConfig(character_id, node_id, level, try)
  local P_TalentSkillContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentSkillContentTable)
  if nil == P_TalentSkillContentTable then
    _SP.Logger.LogCfgError("P_TalentSkillContentTable", nil, nil, "s_CSM_PDD_TalentData:_GetSkillTalentContentConfig: P_TalentSkillContentTable not found !")
    return nil
  end
  for _, row in pairs(P_TalentSkillContentTable) do
    if row.CharacterID == character_id and row.NodeID == node_id and row.Level == level then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetSkillTalentContentConfig: P_TalentSkillContentTable row not found by character id = %s and node id = %s and level = %s", tostring(character_id), tostring(node_id), tostring(level))
  end
  return nil
end

function s_CSM_PDD_TalentData:_GetSkillTalentContentConfigBySkillID(character_id, skill_id, level, try)
  local P_TalentSkillContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentSkillContentTable)
  if nil == P_TalentSkillContentTable then
    _SP.Logger.LogCfgError("P_TalentSkillContentTable", nil, nil, "s_CSM_PDD_TalentData:_GetSkillTalentContentConfigBySkillID: P_TalentSkillContentTable not found !")
    return nil
  end
  for _, row in pairs(P_TalentSkillContentTable) do
    if row.CharacterID == character_id and row.SkillID == skill_id and row.Level == level then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetSkillTalentContentConfigBySkillID: P_TalentSkillContentTable row not found by character id = %s and skill id = %s and level = %s", tostring(character_id), tostring(skill_id), tostring(level))
  end
  return nil
end

function s_CSM_PDD_TalentData:_GetAttributeTalentContentConfig(character_id, node_id, try)
  local P_TalentAttributeContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentAttributeContentTable)
  if nil == P_TalentAttributeContentTable then
    _SP.Logger.LogCfgError("P_TalentAttributeContentTable", nil, nil, "s_CSM_PDD_TalentData:_GetAttributeTalentContentConfig: P_TalentAttributeContentTable not found !")
    return nil
  end
  for _, row in pairs(P_TalentAttributeContentTable) do
    if row.CharacterID == character_id and row.NodeID == node_id then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetAttributeTalentContentConfig: P_TalentAttributeContentTable row not found by character id = %s and node id = %s", tostring(character_id), tostring(node_id))
  end
  return nil
end

function s_CSM_PDD_TalentData:_BuildTalentAttributeValueMap(character_talent_data)
  local attr_enum_to_value_map
  for _, node_data in pairs(character_talent_data.AttributeNodeMap) do
    local level = node_data.Level + node_data.ExtraLevel
    if level > 0 then
      local attr_template_data = self:_GetCharacterAttributeTalentNodeTemplateData(character_talent_data.CharacterID, node_data.ID)
      if nil ~= attr_template_data then
        local attr_enum = self.ParentSubModule.OutsideAttribute:GetAttributeEnum(attr_template_data.AttributeType)
        if nil ~= attr_enum then
          if nil == attr_enum_to_value_map then
            attr_enum_to_value_map = {}
          end
          local attr_value = attr_enum_to_value_map[attr_enum] or 0
          attr_value = attr_value + attr_template_data.AttributeValue
          attr_enum_to_value_map[attr_enum] = attr_value
        else
          _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_RefreshTalentOutsideAttribute: Attribute enum not found by %s", tostring(attr_template_data.AttributeType))
        end
      end
    end
  end
  return attr_enum_to_value_map
end

function s_CSM_PDD_TalentData:_RefreshTalentOutsideAttribute(inst_id)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    self._outside_attribute_system:SetAttributeValueMap(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Talent, nil)
    return
  end
  local attr_enum_to_value_map = self:_BuildTalentAttributeValueMap(character_talent_data)
  self._outside_attribute_system:SetAttributeValueMap(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Talent, attr_enum_to_value_map)
end

function s_CSM_PDD_TalentData:_GetSkillButtonIconConfig(character_id, weapon_id)
  if type(character_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_GetSkillButtonIconConfig: Invalid parameter character_id = %s", tostring(character_id))
    return nil
  end
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    _SP.Logger.LogCfgError("C_SkillButtonIconTable", nil, nil, "s_CSM_PDD_TalentData:_GetSkillButtonIconConfig: C_SkillButtonIconTable not found !")
    return nil
  end
  local fallback_config
  for _, config in pairs(SkillButtonIconTable) do
    if config.RoleID == character_id then
      if nil ~= weapon_id then
        if config.WeponID == weapon_id then
          return config
        end
      elseif nil == config.WeponID or 0 == config.WeponID then
        return config
      end
      fallback_config = fallback_config or config
    end
  end
  return fallback_config
end

function s_CSM_PDD_TalentData:_ConcatSkillIconPath(config, icon_slot)
  local icon_id = config.IconID ~= nil and config.IconID[icon_slot] or nil
  local path_name = config.PathName
  local suffix = self.SubModuleConfig.SkillIconSlotSuffix[icon_slot]
  if nil == icon_id or icon_id <= 0 or nil == path_name or "" == path_name or nil == suffix then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:_ConcatSkillIconPath: Invalid config, PathName = %s, icon_slot = %s", tostring(path_name), tostring(icon_slot))
    return nil
  end
  local name_parts = self.ParentSubModule:BorrowTempTable()
  name_parts[1] = "icon_Skill_"
  name_parts[2] = path_name
  name_parts[3] = "_"
  name_parts[4] = suffix
  name_parts[5] = "0"
  name_parts[6] = tostring(icon_id)
  local icon_name = table.concat(name_parts)
  self.ParentSubModule:ReturnTempTable(name_parts)
  local path_parts = self.ParentSubModule:BorrowTempTable()
  path_parts[1] = self.SubModuleConfig.SkillIconRootPath
  path_parts[2] = path_name
  path_parts[3] = "/"
  path_parts[4] = icon_name
  path_parts[5] = "."
  path_parts[6] = icon_name
  local icon_path = table.concat(path_parts)
  self.ParentSubModule:ReturnTempTable(path_parts)
  return icon_path
end

function s_CSM_PDD_TalentData:GetCharacterTalentData(inst_id, try)
  local talent_data = self:_GetCharacterTalentData(inst_id, try)
  return nil ~= talent_data and talent_data:Const() or nil
end

function s_CSM_PDD_TalentData:BuildTalentDataByState(inst_id, character_id, node_level_map, node_extra_level_map)
  local talent_data = TalentData.New(inst_id, character_id)
  for node_id, node_data in pairs(talent_data.SkillNodeMap) do
    node_data.Level = node_level_map[node_id] or 0
    node_data.ExtraLevel = nil ~= node_extra_level_map and node_extra_level_map[node_id] or 0
  end
  for node_id, node_data in pairs(talent_data.AttributeNodeMap) do
    node_data.Level = node_level_map[node_id] or 0
    node_data.ExtraLevel = nil ~= node_extra_level_map and node_extra_level_map[node_id] or 0
  end
  return talent_data, self:_BuildCharacterSkillDataForTalentData(talent_data), self:_BuildTalentAttributeValueMap(talent_data)
end

function s_CSM_PDD_TalentData:InitCharacterTalentData(inst_id, character_id)
  if self._talent_data[inst_id] ~= nil then
    return
  end
  if not self._is_init then
    self:_InitDataTemplate()
  end
  self._talent_data[inst_id] = self:_BuildCharacterTalentData(inst_id, character_id)
end

function s_CSM_PDD_TalentData:GetCharacterTalentTemplateID(inst_id, try)
  local character_talent_data = self:_GetCharacterTalentData(inst_id, try)
  if nil == character_talent_data then
    return nil
  end
  local character_template_data = self:_GetCharacterTalentTemplateData(character_talent_data.CharacterID, try)
  if nil == character_template_data then
    return nil
  end
  return character_template_data.TemplateID
end

function s_CSM_PDD_TalentData:GetCharacterTalentTemplateData(character_id, try)
  local character_template_data = self:_GetCharacterTalentTemplateData(character_id, try)
  if nil == character_template_data then
    return nil
  end
  local const_template_data = self._character_template_const_map[character_id]
  if nil == const_template_data then
    const_template_data = _SP.SPUtil.MakeDeepConst(character_template_data)
    self._character_template_const_map[character_id] = const_template_data
  end
  return const_template_data
end

function s_CSM_PDD_TalentData:IsSkillNode(inst_id, node_id)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  return nil ~= character_talent_data and nil ~= self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_id, true)
end

function s_CSM_PDD_TalentData:IsAttributeNode(inst_id, node_id)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  return nil ~= character_talent_data and nil ~= self:_GetCharacterAttributeTalentNodeTemplateData(character_talent_data.CharacterID, node_id, true)
end

function s_CSM_PDD_TalentData:GetNodeLevel(inst_id, node_id)
  local node_data = self:_GetCharacterTalentNodeData(inst_id, node_id)
  return nil ~= node_data and node_data.Level + node_data.ExtraLevel or 0
end

function s_CSM_PDD_TalentData:GetNodeTotalLevel(inst_id, include_extra_level)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return 0
  end
  local total_level = 0
  for _, node_data in pairs(character_talent_data.SkillNodeMap) do
    total_level = total_level + node_data.Level
    if include_extra_level then
      total_level = total_level + node_data.ExtraLevel
    end
  end
  for _, node_data in pairs(character_talent_data.AttributeNodeMap) do
    total_level = total_level + node_data.Level
    if include_extra_level then
      total_level = total_level + node_data.ExtraLevel
    end
  end
  return total_level
end

function s_CSM_PDD_TalentData:GetNodeLevelDetails(inst_id, node_id)
  local node_data = self:_GetCharacterTalentNodeData(inst_id, node_id)
  if nil == node_data then
    return 0, 0
  end
  return node_data.Level, node_data.ExtraLevel
end

function s_CSM_PDD_TalentData:GetNodeMaxLevel(inst_id, node_id)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return 0
  end
  local node_data = character_talent_data.AttributeNodeMap[node_id]
  if nil ~= node_data then
    return 1
  end
  node_data = character_talent_data.SkillNodeMap[node_id]
  if nil == node_data then
    return 0
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_id, true)
  if nil == skill_template_data then
    return 0
  end
  return skill_template_data.MaxLevel + node_data.ExtraLevel
end

function s_CSM_PDD_TalentData:GetNodeTotalMaxLevel(inst_id, include_extra_level)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return 0
  end
  local total_max_level = 0
  for _, node_data in pairs(character_talent_data.SkillNodeMap) do
    local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_data.ID, true)
    if nil ~= skill_template_data then
      total_max_level = total_max_level + skill_template_data.MaxLevel
      if include_extra_level then
        total_max_level = total_max_level + node_data.ExtraLevel
      end
    end
  end
  for _, node_data in pairs(character_talent_data.AttributeNodeMap) do
    total_max_level = total_max_level + 1
  end
  return total_max_level
end

function s_CSM_PDD_TalentData:IsNodeUnlock(inst_id, node_id)
  local node_base_level = self:GetNodeLevelDetails(inst_id, node_id)
  return node_base_level > 0
end

function s_CSM_PDD_TalentData:IsNodeMaxLevel(inst_id, node_id)
  return self:GetNodeLevel(inst_id, node_id) >= self:GetNodeMaxLevel(inst_id, node_id)
end

function s_CSM_PDD_TalentData:GetNodeParentList(inst_id, node_id)
  local template_id = self:GetCharacterTalentTemplateID(inst_id)
  local node_cfg = nil ~= template_id and self:_GetTalentNodeConfig(template_id, node_id) or nil
  return nil ~= node_cfg and node_cfg.ParentIDList or nil
end

function s_CSM_PDD_TalentData:IsNodeParentUnlock(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeParentUnlock: Invalid parameter inst_id = %s", tostring(inst_id))
    return false
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeParentUnlock: Invalid parameter node_id = %s", tostring(node_id))
    return false
  end
  local template_id = self:GetCharacterTalentTemplateID(inst_id)
  if nil == template_id then
    return false
  end
  local node_cfg = self:_GetTalentNodeConfig(template_id, node_id)
  if nil == node_cfg then
    return false
  end
  if nil == node_cfg.ParentIDList then
    return true
  end
  for _, parent_node_id in pairs(node_cfg.ParentIDList) do
    if not self:IsNodeUnlock(inst_id, parent_node_id) then
      return false
    end
  end
  return true
end

function s_CSM_PDD_TalentData:GetNodeUnlockLevel(inst_id, node_id)
  local template_id = self:GetCharacterTalentTemplateID(inst_id)
  local node_cfg = nil ~= template_id and self:_GetTalentNodeConfig(template_id, node_id) or nil
  return nil ~= node_cfg and node_cfg.UnlockLevel or math.huge
end

function s_CSM_PDD_TalentData:IsNodeUnlockLevelEnough(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeUnlockLevelEnough: Invalid parameter inst_id = %s", tostring(inst_id))
    return false
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeUnlockLevelEnough: Invalid parameter node_id = %s", tostring(node_id))
    return false
  end
  return self.ParentSubModule:GetCharacterLevel(inst_id) >= self:GetNodeUnlockLevel(inst_id, node_id)
end

function s_CSM_PDD_TalentData:GetNodeUpgradeBreakLevelLimit(inst_id, node_id)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return 0
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_id, true)
  if nil == skill_template_data then
    return 0
  end
  local node_data = character_talent_data.SkillNodeMap[node_id]
  if nil == node_data then
    return 0
  end
  return skill_template_data.BreakLevelLimitMap[node_data.Level + 1] or 0
end

function s_CSM_PDD_TalentData:IsNodeUpgradeBreakLevelEnough(inst_id, node_id)
  return self.ParentSubModule:GetCharacterBreakLevel(inst_id) >= self:GetNodeUpgradeBreakLevelLimit(inst_id, node_id)
end

function s_CSM_PDD_TalentData:GetNodeUnlockLevelBySkillGroupID(inst_id, skill_group_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeUnlockLevelBySkillGroupID: Invalid parameter inst_id = %s", tostring(inst_id))
    return math.huge
  end
  if type(skill_group_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeUnlockLevelBySkillGroupID: Invalid parameter skill_group_id = %s", tostring(skill_group_id))
    return math.huge
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return math.huge
  end
  local character_talent_template_data = self:_GetCharacterTalentTemplateData(character_talent_data.CharacterID)
  if nil == character_talent_template_data then
    return math.huge
  end
  for node_id, skill_node_data in pairs(character_talent_template_data.SkillNodeTemplateMap) do
    if skill_node_data.SkillID == skill_group_id then
      return self:GetNodeUnlockLevel(inst_id, node_id)
    end
  end
  _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeUnlockLevelBySkillGroupID: Skill node not found by character id = %s and skill id = %s", tostring(character_talent_data.CharacterID), tostring(skill_group_id))
  return math.huge
end

function s_CSM_PDD_TalentData:GetNodeLevelUpCost(inst_id, node_id, level)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeLevelUpCost: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil, nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeLevelUpCost: Invalid parameter node_id = %s", tostring(node_id))
    return nil, nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil, nil
  end
  local node_data = self:_GetCharacterTalentNodeData(inst_id, node_id)
  if nil == node_data then
    return nil, nil
  end
  local node_content_cfg
  if self:IsSkillNode(inst_id, node_id) then
    node_content_cfg = self:_GetSkillTalentContentConfig(character_talent_data.CharacterID, node_id, level or node_data.Level + 1)
  elseif self:IsAttributeNode(inst_id, node_id) then
    node_content_cfg = self:_GetAttributeTalentContentConfig(character_talent_data.CharacterID, node_id)
  end
  if nil == node_content_cfg then
    return nil, nil
  end
  if nil == node_content_cfg.ItemIDList then
    return nil, nil
  end
  local cost_item_list = {}
  local cost_currency = {
    id = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins,
    current_count = _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins),
    cost_count = node_content_cfg.MoneyCount or 0
  }
  for i, item_id in ipairs(node_content_cfg.ItemIDList) do
    local cost_count = node_content_cfg.ItemCountList[i]
    if type(cost_count) == "number" then
      cost_item_list[#cost_item_list + 1] = {
        id = item_id,
        current_count = self.ParentSubModule:GetItemCount(item_id),
        cost_count = cost_count
      }
    else
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeLevelUpCost: P_TalentSkillContentTable ItemIDList and ItemCountList not match by character id = %s and node id = %s and level = %s !", tostring(character_talent_data.CharacterID), tostring(node_id), tostring(level or node_data.Level + 1))
    end
  end
  return cost_item_list, cost_currency
end

function s_CSM_PDD_TalentData:GetNodeLevelUpCostFromTable(character_id, node_id, from_node_level, to_node_level, max_break_level, out_material_data_list)
  local material_data_list = type(out_material_data_list) == "table" and out_material_data_list or nil
  if type(character_id) ~= "number" or type(node_id) ~= "number" or type(from_node_level) ~= "number" or type(to_node_level) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeLevelUpCostFromTable: Invalid parameter, character_id = %s, node_id = %s, from_node_level = %s, to_node_level = %s", tostring(character_id), tostring(node_id), tostring(from_node_level), tostring(to_node_level))
    return material_data_list, 0
  end
  if nil ~= max_break_level and type(max_break_level) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeLevelUpCostFromTable: Invalid max_break_level = %s", tostring(max_break_level))
    return material_data_list, 0
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_id, node_id, true)
  local is_attribute_node = nil == skill_template_data and self:IsAttributeNodeFromTable(character_id, node_id)
  if nil == skill_template_data and not is_attribute_node then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeLevelUpCostFromTable: Node not found by character_id = %s and node_id = %s", tostring(character_id), tostring(node_id))
    return material_data_list, 0
  end
  local material_data_by_item_id = self.ParentSubModule:BorrowTempTable()
  if nil ~= material_data_list then
    for _, material_data in ipairs(material_data_list) do
      if "number" == type(material_data.id) then
        material_data_by_item_id[material_data.id] = material_data
      end
    end
  end
  local money_cost = 0
  local first_level = math.max(from_node_level + 1, 1)
  local last_level = math.min(to_node_level, nil ~= skill_template_data and skill_template_data.MaxLevel or 1)
  for node_level = first_level, last_level do
    local break_level_limit = nil ~= skill_template_data and nil ~= skill_template_data.BreakLevelLimitMap and skill_template_data.BreakLevelLimitMap[node_level] or 0
    if nil == skill_template_data or nil == max_break_level or max_break_level >= break_level_limit then
      local node_content_cfg = nil ~= skill_template_data and self:_GetSkillTalentContentConfig(character_id, node_id, node_level, true) or self:_GetAttributeTalentContentConfig(character_id, node_id, true)
      if nil ~= node_content_cfg then
        money_cost = money_cost + (node_content_cfg.MoneyCount or 0)
        if nil ~= node_content_cfg.ItemIDList then
          for index, item_id in ipairs(node_content_cfg.ItemIDList) do
            local cost_count = nil ~= node_content_cfg.ItemCountList and node_content_cfg.ItemCountList[index] or nil
            if type(cost_count) == "number" then
              material_data_list = material_data_list or {}
              local material_data = material_data_by_item_id[item_id]
              if nil == material_data then
                material_data = {
                  id = item_id,
                  current_count = self.ParentSubModule:GetItemCount(item_id),
                  cost_count = 0
                }
                material_data_by_item_id[item_id] = material_data
                material_data_list[#material_data_list + 1] = material_data
              end
              material_data.cost_count = material_data.cost_count + cost_count
            else
              _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeLevelUpCostFromTable: ItemIDList and ItemCountList not match by character id = %s and node id = %s and level = %s", tostring(character_id), tostring(node_id), tostring(node_level))
            end
          end
        end
      end
    end
  end
  if nil ~= material_data_list and #material_data_list > 1 then
    _SP.SPUtil.SortByField(material_data_list, "id", true)
  end
  self.ParentSubModule:ReturnTempTable(material_data_by_item_id)
  return material_data_list, money_cost
end

function s_CSM_PDD_TalentData:IsNodeLevelUpCostEnough(inst_id, node_id, level)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeLevelUpCostEnough: Invalid parameter inst_id = %s", tostring(inst_id))
    return false
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeLevelUpCostEnough: Invalid parameter node_id = %s", tostring(node_id))
    return false
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return false
  end
  local node_data = self:_GetCharacterTalentNodeData(inst_id, node_id)
  if nil == node_data then
    return false
  end
  local node_content_cfg
  if self:IsSkillNode(inst_id, node_id) then
    node_content_cfg = self:_GetSkillTalentContentConfig(character_talent_data.CharacterID, node_id, level or node_data.Level + 1)
  elseif self:IsAttributeNode(inst_id, node_id) then
    node_content_cfg = self:_GetAttributeTalentContentConfig(character_talent_data.CharacterID, node_id)
  end
  if nil == node_content_cfg then
    return false
  end
  if nil == node_content_cfg.ItemIDList then
    return false
  end
  if nil == node_content_cfg.MoneyCount or _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins) < node_content_cfg.MoneyCount then
    return false
  end
  for i, item_id in ipairs(node_content_cfg.ItemIDList) do
    local cost_count = node_content_cfg.ItemCountList[i]
    if type(cost_count) == "number" then
      if cost_count > self.ParentSubModule:GetItemCount(item_id) then
        return false
      end
    else
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeLevelUpCostEnough: P_TalentSkillContentTable ItemIDList and ItemCountList not match by character id = %s and node id = %s and level = %s !", tostring(character_talent_data.CharacterID), tostring(node_id), tostring(level))
    end
  end
  return true
end

function s_CSM_PDD_TalentData:GetNodeSkillID(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillID: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillID: Invalid parameter node_id = %s", tostring(node_id))
    return nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_id)
  if nil == skill_template_data then
    return nil
  end
  return skill_template_data.SkillID
end

function s_CSM_PDD_TalentData:GetNodeIDBySkillID(inst_id, skill_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIDBySkillID: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil
  end
  if type(skill_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIDBySkillID: Invalid parameter skill_id = %s", tostring(skill_id))
    return nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_talent_data.CharacterID)
  if nil == skill_node_template_data_map then
    return nil
  end
  for node_id, skill_node_template_data in pairs(skill_node_template_data_map) do
    if skill_node_template_data.SkillID == skill_id then
      return node_id
    end
  end
  return nil
end

function s_CSM_PDD_TalentData:GetNodeSkillType(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillType: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillType: Invalid parameter node_id = %s", tostring(node_id))
    return nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_id)
  if nil == skill_template_data then
    return nil
  end
  return skill_template_data.SkillType
end

function s_CSM_PDD_TalentData:GetNodeSkillLevel(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillLevel: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil, nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillLevel: Invalid parameter node_id = %s", tostring(node_id))
    return nil, nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil, nil
  end
  local skill_node_data = character_talent_data.SkillNodeMap[node_id]
  if nil == skill_node_data then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillLevel: Skill node not found by inst id = %s and character id = %s and node id = %s", tostring(inst_id), tostring(character_talent_data.CharacterID), tostring(node_id))
    return nil, nil
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_id)
  if nil == skill_template_data then
    return nil, nil
  end
  local skill_level = skill_template_data.SkillInitLevel + skill_node_data.Level + skill_node_data.ExtraLevel
  local skill_level_max = skill_template_data.SkillInitLevel + skill_template_data.MaxLevel + skill_node_data.ExtraLevel
  return skill_level, skill_level_max
end

function s_CSM_PDD_TalentData:GetNodeSkillInfo(inst_id, node_id, out_skill_info)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillInfo: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillInfo: Invalid parameter node_id = %s", tostring(node_id))
    return nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_talent_data.CharacterID, node_id)
  if nil == skill_template_data then
    return nil
  end
  local skill_node_data = character_talent_data.SkillNodeMap[node_id]
  if nil == skill_node_data then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeSkillInfo: Skill node not found by inst id = %s and character id = %s and node id = %s", tostring(inst_id), tostring(character_talent_data.CharacterID), tostring(node_id))
    return nil
  end
  if type(out_skill_info) ~= "table" then
    out_skill_info = {}
  end
  out_skill_info.NodeID = node_id
  out_skill_info.SkillID = skill_template_data.SkillID
  out_skill_info.SkillType = skill_template_data.SkillType
  out_skill_info.Level = skill_template_data.SkillInitLevel + skill_node_data.Level + skill_node_data.ExtraLevel
  return out_skill_info
end

function s_CSM_PDD_TalentData:GetSkillGrowthTemplateData(skill_id, try)
  local skill_template_data = self._skill_template_map[skill_id]
  if nil == skill_template_data and not try then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetSkillGrowthTemplateData: Skill template data not found by ID = %s", tostring(skill_id))
  end
  return skill_template_data
end

function s_CSM_PDD_TalentData:GetCharacterSkillIDByType(character_id, skill_type)
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_id)
  if nil == skill_node_template_data_map then
    return nil
  end
  for _, skill_node_template_data in pairs(skill_node_template_data_map) do
    if skill_node_template_data.SkillType == skill_type then
      return skill_node_template_data.SkillID
    end
  end
  return nil
end

function s_CSM_PDD_TalentData:GetCharacterSkillIDList(character_id, out_skill_id_list, need_sort)
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_id)
  if nil == skill_node_template_data_map then
    return nil
  end
  if type(out_skill_id_list) ~= "table" then
    out_skill_id_list = {}
  end
  for _, skill_node_template_data in pairs(skill_node_template_data_map) do
    out_skill_id_list[#out_skill_id_list + 1] = skill_node_template_data.SkillID
  end
  if need_sort then
    table.sort(out_skill_id_list, function(left, right)
      local template_data_left = self:GetSkillGrowthTemplateData(left)
      local template_data_right = self:GetSkillGrowthTemplateData(right)
      if nil ~= template_data_left and nil ~= template_data_right then
        return template_data_left.TypeOrder < template_data_right.TypeOrder
      else
        return nil ~= template_data_left
      end
    end)
  end
  return out_skill_id_list
end

function s_CSM_PDD_TalentData:GetCharacterSkillLevel(inst_id, skill_id)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return 0
  end
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_talent_data.CharacterID)
  if nil == skill_node_template_data_map then
    return 0
  end
  for _, skill_node_template_data in pairs(skill_node_template_data_map) do
    if skill_node_template_data.SkillID == skill_id then
      local skill_node_data = character_talent_data.SkillNodeMap[skill_node_template_data.BaseData.ID]
      if nil ~= skill_node_data then
        return skill_node_template_data.SkillInitLevel + skill_node_data.Level + skill_node_data.ExtraLevel
      else
        return skill_node_template_data.SkillInitLevel
      end
    end
  end
  return 0
end

function s_CSM_PDD_TalentData:GetCharacterSkillLevelByType(inst_id, skill_type)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return 0
  end
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_talent_data.CharacterID)
  if nil == skill_node_template_data_map then
    return 0
  end
  for _, skill_node_template_data in pairs(skill_node_template_data_map) do
    if skill_node_template_data.SkillType == skill_type then
      local skill_node_data = character_talent_data.SkillNodeMap[skill_node_template_data.BaseData.ID]
      if nil ~= skill_node_data then
        return skill_node_template_data.SkillInitLevel + skill_node_data.Level + skill_node_data.ExtraLevel
      else
        return skill_node_template_data.SkillInitLevel
      end
    end
  end
  return 0
end

function s_CSM_PDD_TalentData:GetCharacterSkillDataForBattle(inst_id)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  return self:_BuildCharacterSkillDataForTalentData(character_talent_data)
end

function s_CSM_PDD_TalentData:_BuildCharacterSkillDataForTalentData(character_talent_data)
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_talent_data.CharacterID)
  if nil == skill_node_template_data_map then
    return nil
  end
  local data = {}
  for _, skill_node_template_data in pairs(skill_node_template_data_map) do
    local skill_data = {
      SkillGroupID = skill_node_template_data.SkillID
    }
    local skill_node_data = character_talent_data.SkillNodeMap[skill_node_template_data.BaseData.ID]
    if nil ~= skill_node_data then
      skill_data.level = skill_node_template_data.SkillInitLevel + skill_node_data.Level + skill_node_data.ExtraLevel
    else
      skill_data.level = skill_node_template_data.SkillInitLevel
    end
    if skill_data.level > 0 then
      local skill_template_data = self:GetSkillGrowthTemplateData(skill_node_template_data.SkillID)
      if nil ~= skill_template_data then
        skill_data.damage_id_list = skill_template_data.DamageIDList
        skill_data.buff_id_list = skill_template_data.BuffIDList
        skill_data.affixes = skill_template_data.AffixIDList
        skill_data.GrowthSkillType = skill_template_data.Type
      end
    end
    data[#data + 1] = skill_data
  end
  return data
end

function s_CSM_PDD_TalentData:CollectCharacterSkillAffixIDList(inst_id, out_affix_id_list)
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_talent_data.CharacterID)
  if nil == skill_node_template_data_map then
    return nil
  end
  if type(out_affix_id_list) ~= "table" then
    out_affix_id_list = {}
  end
  for _, skill_node_template_data in pairs(skill_node_template_data_map) do
    if nil ~= skill_node_template_data.SkillAffixIDList then
      local level = skill_node_template_data.SkillInitLevel
      if level < 1 then
        local skill_node_data = character_talent_data.SkillNodeMap[skill_node_template_data.BaseData.ID]
        if nil ~= skill_node_data then
          level = skill_node_data.Level + skill_node_data.ExtraLevel
        end
      end
      if level > 0 then
        for _, affix_id in ipairs(skill_node_template_data.SkillAffixIDList) do
          if nil == _SP.FindValueKeyInTbl(out_affix_id_list, affix_id) then
            out_affix_id_list[#out_affix_id_list + 1] = affix_id
          end
        end
      end
    end
  end
  return out_affix_id_list
end

function s_CSM_PDD_TalentData:GetNodeAttributeType(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeAttributeType: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeAttributeType: Invalid parameter node_id = %s", tostring(node_id))
    return nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  local attr_template_data = self:_GetCharacterAttributeTalentNodeTemplateData(character_talent_data.CharacterID, node_id)
  if nil == attr_template_data then
    return nil
  end
  return attr_template_data.AttributeType
end

function s_CSM_PDD_TalentData:GetNodeAttributeDisplayData(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeAttributeDisplayData: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeAttributeDisplayData: Invalid parameter node_id = %s", tostring(node_id))
    return nil
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return nil
  end
  local attr_template_data = self:_GetCharacterAttributeTalentNodeTemplateData(character_talent_data.CharacterID, node_id)
  if nil == attr_template_data then
    return nil
  end
  local attr_enum = self.ParentSubModule.OutsideAttribute:GetAttributeEnum(attr_template_data.AttributeType)
  if nil == attr_enum then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeAttributeDisplayData: Attr_Enum not found by %s", tostring(attr_template_data.AttributeType))
    return nil
  end
  local attr_value = attr_template_data.AttributeValue
  if self.ParentSubModule.OutsideAttribute.Utility:IsPercentageAttribute(attr_enum) then
    attr_value = attr_value * 1.0E-4
  end
  return self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeDisplayData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTalent, attr_enum, attr_value)
end

function s_CSM_PDD_TalentData:GetSkillLevelUpCost()
  local skill_to_level_map = {}
  local P_TalentSkillContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentSkillContentTable)
  if nil == P_TalentSkillContentTable then
    return skill_to_level_map
  end
  for _, row in pairs(P_TalentSkillContentTable) do
    if nil ~= row.SkillID and nil ~= row.Level then
      local level_to_cost_map = skill_to_level_map[row.SkillID]
      if nil == level_to_cost_map then
        level_to_cost_map = {}
        skill_to_level_map[row.SkillID] = level_to_cost_map
      end
      local cost_info = level_to_cost_map[row.Level]
      if nil == cost_info then
        local item_list = {}
        if nil ~= row.ItemIDList and row.ItemCountList then
          for i, item_id in ipairs(row.ItemIDList) do
            local cost_count = row.ItemCountList[i]
            if type(cost_count) == "number" then
              item_list[#item_list + 1] = {
                id = item_id,
                current_count = self.ParentSubModule:GetItemCount(item_id),
                cost_count = cost_count
              }
            else
              _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetSkillLevelUpCost: P_TalentSkillContentTable ItemIDList and ItemCountList not match by ID = %s, CharacterID = %s, NodeID = %s, Level = %s !", tostring(row.ID), tostring(row.CharacterID), tostring(row.NodeID), tostring(row.Level))
            end
          end
        end
        cost_info = {
          item_list = item_list,
          money_count = row.MoneyCount or 0
        }
        level_to_cost_map[row.Level] = cost_info
      end
    end
  end
  return skill_to_level_map
end

function s_CSM_PDD_TalentData:IsNodeCanLevelUp(inst_id, node_id, print_log)
  if self:IsNodeMaxLevel(inst_id, node_id) then
    if print_log then
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeCanLevelUp: Character(%s)'s node(%s) is max level !", tostring(inst_id), tostring(node_id))
    end
    return false
  end
  if not self:IsNodeParentUnlock(inst_id, node_id) then
    if print_log then
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeCanLevelUp: Character(%s)'s node(%s)'s parent node is not unlocked !", tostring(inst_id), tostring(node_id))
    end
    return false
  end
  if not self:IsNodeUnlockLevelEnough(inst_id, node_id) then
    if print_log then
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeCanLevelUp: Character(%s)'s level does not match node(%s)'s unlock level !", tostring(inst_id), tostring(node_id))
    end
    return false
  end
  if not self:IsNodeUpgradeBreakLevelEnough(inst_id, node_id) then
    if print_log then
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:IsNodeCanLevelUp: Character(%s)'s break level does not match node(%s)'s break level limit !", tostring(inst_id), tostring(node_id))
    end
    return false
  end
  return true
end

function s_CSM_PDD_TalentData:GetNodeUnlockCount(inst_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeUnlockCount: Invalid parameter inst_id = %s", tostring(inst_id))
    return 0
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeUnlockCount: CharacterTalentData not found by character instance id = %s !", tostring(inst_id))
    return 0
  end
  local count = 0
  for _, talent_node_data in pairs(character_talent_data.SkillNodeMap) do
    if self:IsNodeUnlock(inst_id, talent_node_data.ID) then
      count = count + 1
    end
  end
  for _, talent_node_data in pairs(character_talent_data.AttributeNodeMap) do
    if self:IsNodeUnlock(inst_id, talent_node_data.ID) then
      count = count + 1
    end
  end
  return count
end

function s_CSM_PDD_TalentData:ChooseNodeToUnlock(inst_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:ChooseNodeToUnlock: Invalid parameter inst_id = %s", tostring(inst_id))
    return 0
  end
  local character_talent_data = self:_GetCharacterTalentData(inst_id)
  if nil == character_talent_data then
    return 0
  end
  local min_can_unlock_node_id, min_ready_node_id, max_unlocked_node_id
  for node_id, _ in pairs(character_talent_data.SkillNodeMap) do
    if self:IsNodeUnlock(inst_id, node_id) then
      if nil == max_unlocked_node_id or node_id > max_unlocked_node_id then
        max_unlocked_node_id = node_id
      end
    elseif self:IsNodeUnlockLevelEnough(inst_id, node_id) and self:IsNodeParentUnlock(inst_id, node_id) then
      if self:IsNodeLevelUpCostEnough(inst_id, node_id) then
        if nil == min_can_unlock_node_id or node_id < min_can_unlock_node_id then
          min_can_unlock_node_id = node_id
        end
      elseif nil == min_ready_node_id or node_id < min_ready_node_id then
        min_ready_node_id = node_id
      end
    end
  end
  return min_can_unlock_node_id or min_ready_node_id or max_unlocked_node_id or 0
end

function s_CSM_PDD_TalentData:GetNodeTotalCount(template_id)
  local template_data_map = self:_GetTalentNodeTemplateDataMap(template_id)
  return nil ~= template_data_map and _SP.CountOfTableValue(template_data_map) or 0
end

function s_CSM_PDD_TalentData:GetNodeTotalCountByCharacter(inst_id)
  local template_id = self:GetCharacterTalentTemplateID(inst_id)
  return nil ~= template_id and self:GetNodeTotalCount(template_id) or 0
end

function s_CSM_PDD_TalentData:GetNodeName(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeName: Invalid parameter inst_id = %s", tostring(inst_id))
    return ""
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeName: Invalid parameter node_id = %s", tostring(node_id))
    return ""
  end
  if self:IsSkillNode(inst_id, node_id) then
    local skill_id = self:GetNodeSkillID(inst_id, node_id)
    local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
    if nil ~= skill_ui_cfg then
      return _SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.Name)
    else
      _SP.Logger.LogCfgError("C_SkillGrowthUITable", skill_id, nil, "s_CSM_PDD_TalentData:GetNodeName: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
    end
  elseif self:IsAttributeNode(inst_id, node_id) then
    local attr_name = self:GetNodeAttributeType(inst_id, node_id)
    local attr_show_name = nil ~= attr_name and self.ParentSubModule.OutsideAttribute:GetAttributeShowNameByName(attr_name) or nil
    local trans_index = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_TalentConstConfig, "AttributeNameFormat"))
    local format = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
    if nil ~= attr_show_name and nil ~= format then
      return string.format(format, attr_show_name)
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeName: Unknown node by inst_id = %s and node_id = %s", tostring(inst_id), tostring(node_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeTypeName(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeTypeName: Invalid parameter inst_id = %s", tostring(inst_id))
    return ""
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeTypeName: Invalid parameter node_id = %s", tostring(node_id))
    return ""
  end
  if self:IsSkillNode(inst_id, node_id) then
    local skill_type = self:GetNodeSkillType(inst_id, node_id)
    local skill_type_cfg = nil ~= skill_type and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillTypeTable, skill_type) or nil
    if nil ~= skill_type_cfg then
      return _SP.MultiLanguageManager:GetLanguageTransData(skill_type_cfg.Name)
    else
      _SP.Logger.LogCfgError("C_SkillTypeTable", skill_type, nil, "s_CSM_PDD_TalentData:GetNodeTypeName: C_SkillTypeTable row not found by ID = %s !", tostring(skill_type))
    end
  elseif self:IsAttributeNode(inst_id, node_id) then
    return _SP.MultiLanguageManager:GetLanguageTransData(1010900001)
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeTypeName: Unknown node by inst_id = %s and node_id = %s", tostring(inst_id), tostring(node_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeDesc(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeName: Invalid parameter inst_id = %s", tostring(inst_id))
    return ""
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeName: Invalid parameter node_id = %s", tostring(node_id))
    return ""
  end
  if self:IsSkillNode(inst_id, node_id) then
    local skill_id = self:GetNodeSkillID(inst_id, node_id)
    local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
    if nil ~= skill_ui_cfg then
      if nil ~= skill_ui_cfg.IntroValues then
        return _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.Intro), table.unpack(skill_ui_cfg.IntroValues))
      else
        return _SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.Intro)
      end
    else
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeName: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
    end
  elseif self:IsAttributeNode(inst_id, node_id) then
    local trans_index = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_TalentConstConfig, "AttributeDescFormat"))
    local format = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
    local attr_display_data = self:GetNodeAttributeDisplayData(inst_id, node_id)
    if nil ~= attr_display_data and nil ~= format then
      return string.format(format, attr_display_data.ShowName, attr_display_data.Value)
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeName: Unknown node by inst_id = %s and node_id = %s", tostring(inst_id), tostring(node_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeBriefDesc(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeBriefDesc: Invalid parameter inst_id = %s", tostring(inst_id))
    return ""
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeBriefDesc: Invalid parameter node_id = %s", tostring(node_id))
    return ""
  end
  if self:IsAttributeNode(inst_id, node_id) then
    return self:GetNodeDesc(inst_id, node_id)
  end
  if not self:IsSkillNode(inst_id, node_id) then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeBriefDesc: Unknown node by inst_id = %s and node_id = %s", tostring(inst_id), tostring(node_id))
    return ""
  end
  local skill_id = self:GetNodeSkillID(inst_id, node_id)
  local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
  if nil ~= skill_ui_cfg then
    return _SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.BriefIntro)
  else
    _SP.Logger.LogCfgError("C_SkillGrowthUITable", skill_id, nil, "s_CSM_PDD_TalentData:GetNodeBriefDesc: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeIconPath(inst_id, node_id)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIconPath: Invalid parameter inst_id = %s", tostring(inst_id))
    return nil
  end
  if type(node_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIconPath: Invalid parameter node_id = %s", tostring(node_id))
    return nil
  end
  if self:IsSkillNode(inst_id, node_id) then
    local skill_id = self:GetNodeSkillID(inst_id, node_id)
    local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
    if nil ~= skill_ui_cfg then
      return skill_ui_cfg.IconPath
    else
      _SP.Logger.LogCfgError("C_SkillGrowthUITable", skill_id, nil, "s_CSM_PDD_TalentData:GetNodeIconPath: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
    end
  elseif self:IsAttributeNode(inst_id, node_id) then
    local attr_name = self:GetNodeAttributeType(inst_id, node_id)
    if nil ~= attr_name then
      return self.ParentSubModule.OutsideAttribute:GetAttributeIconPathByName(attr_name)
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIconPath: Unknown node by inst_id = %s and node_id = %s", tostring(inst_id), tostring(node_id))
  end
  return nil
end

function s_CSM_PDD_TalentData:GetCharacterTalentTemplateIDFromTable(character_id, try)
  local character_template_data = self:_GetCharacterTalentTemplateData(character_id, try)
  if nil == character_template_data then
    return nil
  end
  return character_template_data.TemplateID
end

function s_CSM_PDD_TalentData:IsSkillNodeFromTable(character_id, node_id)
  return self:_GetCharacterSkillTalentNodeTemplateData(character_id, node_id, true) ~= nil
end

function s_CSM_PDD_TalentData:IsAttributeNodeFromTable(character_id, node_id)
  return self:_GetCharacterAttributeTalentNodeTemplateData(character_id, node_id, true) ~= nil
end

function s_CSM_PDD_TalentData:GetNodeSkillIDFromTable(character_id, node_id)
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_id, node_id)
  if nil == skill_template_data then
    return nil
  end
  return skill_template_data.SkillID
end

function s_CSM_PDD_TalentData:GetNodeSkillTypeFromTable(character_id, node_id)
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_id, node_id)
  if nil == skill_template_data then
    return nil
  end
  return skill_template_data.SkillType
end

function s_CSM_PDD_TalentData:GetNodeMaxLevelFromTable(character_id, node_id)
  if self:IsAttributeNodeFromTable(character_id, node_id) then
    return 1
  end
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_id, node_id, true)
  if nil == skill_template_data then
    return 0
  end
  return skill_template_data.MaxLevel
end

function s_CSM_PDD_TalentData:GetNodeSkillLevelFromTable(character_id, node_id, node_level)
  local skill_template_data = self:_GetCharacterSkillTalentNodeTemplateData(character_id, node_id)
  if nil == skill_template_data then
    return nil, nil
  end
  local skill_level = skill_template_data.SkillInitLevel + node_level
  local skill_level_max = skill_template_data.SkillInitLevel + skill_template_data.MaxLevel
  return skill_level, skill_level_max
end

function s_CSM_PDD_TalentData:GetNodeAttributeTypeFromTable(character_id, node_id)
  local attr_template_data = self:_GetCharacterAttributeTalentNodeTemplateData(character_id, node_id)
  if nil == attr_template_data then
    return nil
  end
  return attr_template_data.AttributeType
end

function s_CSM_PDD_TalentData:GetNodeAttributeDisplayDataFromTable(character_id, node_id)
  local attr_template_data = self:_GetCharacterAttributeTalentNodeTemplateData(character_id, node_id)
  if nil == attr_template_data then
    return nil
  end
  local attr_enum = self.ParentSubModule.OutsideAttribute:GetAttributeEnum(attr_template_data.AttributeType)
  if nil == attr_enum then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeAttributeDisplayDataFromTable: Attr_Enum not found by %s", tostring(attr_template_data.AttributeType))
    return nil
  end
  local attr_value = attr_template_data.AttributeValue
  if self.ParentSubModule.OutsideAttribute.Utility:IsPercentageAttribute(attr_enum) then
    attr_value = attr_value * 1.0E-4
  end
  return self.ParentSubModule.OutsideAttribute.Utility:BuildAttributeDisplayData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTalent, attr_enum, attr_value)
end

function s_CSM_PDD_TalentData:GetNodeNameFromTable(character_id, node_id)
  if self:IsSkillNodeFromTable(character_id, node_id) then
    local skill_id = self:GetNodeSkillIDFromTable(character_id, node_id)
    local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
    if nil ~= skill_ui_cfg then
      return _SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.Name)
    else
      _SP.Logger.LogCfgError("C_SkillGrowthUITable", skill_id, nil, "s_CSM_PDD_TalentData:GetNodeNameFromTable: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
    end
  elseif self:IsAttributeNodeFromTable(character_id, node_id) then
    local attr_name = self:GetNodeAttributeTypeFromTable(character_id, node_id)
    local attr_show_name = nil ~= attr_name and self.ParentSubModule.OutsideAttribute:GetAttributeShowNameByName(attr_name) or nil
    local trans_index = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_TalentConstConfig, "AttributeNameFormat"))
    local format = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
    if nil ~= attr_show_name and nil ~= format then
      return string.format(format, attr_show_name)
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeNameFromTable: Unknown node by character_id = %s and node_id = %s", tostring(character_id), tostring(node_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeTypeNameFromTable(character_id, node_id)
  if self:IsSkillNodeFromTable(character_id, node_id) then
    local skill_type = self:GetNodeSkillTypeFromTable(character_id, node_id)
    local skill_type_cfg = nil ~= skill_type and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillTypeTable, skill_type) or nil
    if nil ~= skill_type_cfg then
      return _SP.MultiLanguageManager:GetLanguageTransData(skill_type_cfg.Name)
    else
      _SP.Logger.LogCfgError("C_SkillTypeTable", skill_type, nil, "s_CSM_PDD_TalentData:GetNodeTypeNameFromTable: C_SkillTypeTable row not found by ID = %s !", tostring(skill_type))
    end
  elseif self:IsAttributeNodeFromTable(character_id, node_id) then
    return _SP.MultiLanguageManager:GetLanguageTransData(1010900001)
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeTypeNameFromTable: Unknown node by character_id = %s and node_id = %s", tostring(character_id), tostring(node_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeDescFromTable(character_id, node_id)
  if self:IsSkillNodeFromTable(character_id, node_id) then
    local skill_id = self:GetNodeSkillIDFromTable(character_id, node_id)
    local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
    if nil ~= skill_ui_cfg then
      if nil ~= skill_ui_cfg.IntroValues then
        return _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.Intro), table.unpack(skill_ui_cfg.IntroValues))
      else
        return _SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.Intro)
      end
    else
      _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeDescFromTable: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
    end
  elseif self:IsAttributeNodeFromTable(character_id, node_id) then
    local trans_index = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_TalentConstConfig, "AttributeDescFormat"))
    local format = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
    local attr_display_data = self:GetNodeAttributeDisplayDataFromTable(character_id, node_id)
    if nil ~= attr_display_data and nil ~= format then
      return string.format(format, attr_display_data.ShowName, attr_display_data.Value)
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeDescFromTable: Unknown node by character_id = %s and node_id = %s", tostring(character_id), tostring(node_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeBriefDescFromTable(character_id, node_id)
  if self:IsAttributeNodeFromTable(character_id, node_id) then
    return self:GetNodeDescFromTable(character_id, node_id)
  end
  if not self:IsSkillNodeFromTable(character_id, node_id) then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeBriefDescFromTable: Unknown node by character_id = %s and node_id = %s", tostring(character_id), tostring(node_id))
    return ""
  end
  local skill_id = self:GetNodeSkillIDFromTable(character_id, node_id)
  local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
  if nil ~= skill_ui_cfg then
    return _SP.MultiLanguageManager:GetLanguageTransData(skill_ui_cfg.BriefIntro)
  else
    _SP.Logger.LogCfgError("C_SkillGrowthUITable", skill_id, nil, "s_CSM_PDD_TalentData:GetNodeBriefDescFromTable: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
  end
  return ""
end

function s_CSM_PDD_TalentData:GetNodeIconPathFromTable(character_id, node_id)
  if self:IsSkillNodeFromTable(character_id, node_id) then
    local skill_id = self:GetNodeSkillIDFromTable(character_id, node_id)
    local skill_ui_cfg = nil ~= skill_id and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillGrowthUITable, skill_id) or nil
    if nil ~= skill_ui_cfg then
      return skill_ui_cfg.IconPath
    else
      _SP.Logger.LogCfgError("C_SkillGrowthUITable", skill_id, nil, "s_CSM_PDD_TalentData:GetNodeIconPathFromTable: C_SkillGrowthUITable row not found by ID = %s !", tostring(skill_id))
    end
  elseif self:IsAttributeNodeFromTable(character_id, node_id) then
    local attr_name = self:GetNodeAttributeTypeFromTable(character_id, node_id)
    if nil ~= attr_name then
      return self.ParentSubModule.OutsideAttribute:GetAttributeIconPathByName(attr_name)
    end
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIconPathFromTable: Unknown node by character_id = %s and node_id = %s", tostring(character_id), tostring(node_id))
  end
  return nil
end

function s_CSM_PDD_TalentData:GetNodeParentListFromTable(character_id, node_id)
  local template_id = self:GetCharacterTalentTemplateIDFromTable(character_id)
  local node_cfg = nil ~= template_id and self:_GetTalentNodeConfig(template_id, node_id) or nil
  return nil ~= node_cfg and node_cfg.ParentIDList or nil
end

function s_CSM_PDD_TalentData:GetNodeUnlockLevelFromTable(character_id, node_id)
  local template_id = self:GetCharacterTalentTemplateIDFromTable(character_id)
  local node_cfg = nil ~= template_id and self:_GetTalentNodeConfig(template_id, node_id) or nil
  return nil ~= node_cfg and node_cfg.UnlockLevel or math.huge
end

function s_CSM_PDD_TalentData:GetNodeTotalCountByCharacterFromTable(character_id)
  local template_id = self:GetCharacterTalentTemplateIDFromTable(character_id)
  return nil ~= template_id and self:GetNodeTotalCount(template_id) or 0
end

function s_CSM_PDD_TalentData:GetNodeIDBySkillIDFromTable(character_id, skill_id)
  if type(character_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIDBySkillIDFromTable: Invalid parameter character_id = %s", tostring(character_id))
    return nil
  end
  if type(skill_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_TalentData:GetNodeIDBySkillIDFromTable: Invalid parameter skill_id = %s", tostring(skill_id))
    return nil
  end
  local skill_node_template_data_map = self:_GetCharacterSkillTalentNodeTemplateDataMap(character_id)
  if nil == skill_node_template_data_map then
    return nil
  end
  for node_id, skill_node_template_data in pairs(skill_node_template_data_map) do
    if skill_node_template_data.SkillID == skill_id then
      return node_id
    end
  end
  return nil
end

function s_CSM_PDD_TalentData:GetCharacterAttackIconPathFromTable(character_id, weapon_id)
  local config = self:_GetSkillButtonIconConfig(character_id, weapon_id)
  return nil ~= config and self:_ConcatSkillIconPath(config, self.SubModuleConfig.SkillIconSlot.Attack) or nil
end

function s_CSM_PDD_TalentData:GetCharacterStrafeIconPathFromTable(character_id, weapon_id)
  local config = self:_GetSkillButtonIconConfig(character_id, weapon_id)
  return nil ~= config and self:_ConcatSkillIconPath(config, self.SubModuleConfig.SkillIconSlot.Strafe) or nil
end

function s_CSM_PDD_TalentData:GetCharacterUltimateIconPathFromTable(character_id, weapon_id)
  local config = self:_GetSkillButtonIconConfig(character_id, weapon_id)
  return nil ~= config and self:_ConcatSkillIconPath(config, self.SubModuleConfig.SkillIconSlot.Ultimate) or nil
end

function s_CSM_PDD_TalentData:GetCharacterSkillIconAvailableListFromTable(character_id, weapon_id)
  local config = self:_GetSkillButtonIconConfig(character_id, weapon_id)
  if nil == config then
    return nil
  end
  local SkillIconSlot = self.SubModuleConfig.SkillIconSlot
  local is_banned = config.IsBanned
  local available_list = {}
  for icon_slot = SkillIconSlot.Attack, SkillIconSlot.Ultimate do
    available_list[icon_slot] = nil == is_banned or nil == is_banned[icon_slot] or 0 == is_banned[icon_slot]
  end
  return available_list
end

function s_CSM_PDD_TalentData:AddTempTalentData(inst_id, character_id, talent_info)
  if self._talent_data[inst_id] ~= nil then
    return
  end
  self._talent_data[inst_id] = self:_BuildCharacterTalentData(inst_id, character_id)
  self:UpdateTempTalentData(talent_info)
end

function s_CSM_PDD_TalentData:UpdateTempTalentData(talent_info)
  self:_ParseTalentInfo(talent_info)
end

function s_CSM_PDD_TalentData:RemoveTempTalentData(inst_id)
  self._talent_data[inst_id] = nil
  self._outside_attribute_system:SetAttributeValueMap(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Talent, nil)
end

function s_CSM_PDD_TalentData:BroadcastTalentDataChanged(inst_id)
  self._talent_data_changed_delegate:Broadcast(inst_id)
end

function s_CSM_PDD_TalentData:RegisterTalentDataChangedDelegate(lua_object, callback, ...)
  return self._talent_data_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_TalentData:UnRegisterTalentDataChangedDelegate(bind_id)
  self._talent_data_changed_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_TalentData:RegisterNodeUnlockDelegate(lua_object, callback, ...)
  return self._talent_unlock_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_TalentData:UnRegisterNodeUnlockDelegate(bind_id)
  self._talent_unlock_delegate:UnRegister(bind_id)
end

function s_CSM_PDD_TalentData:RegisterNodeLevelUpDelegate(lua_object, callback, ...)
  return self._talent_level_up_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_TalentData:UnRegisterNodeLevelUpDelegate(bind_id)
  self._talent_level_up_delegate:UnRegister(bind_id)
end

return s_CSM_PDD_TalentData
