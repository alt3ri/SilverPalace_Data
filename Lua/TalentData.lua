local TalentData = {}
TalentData.__metatable = false
TalentData.__index = TalentData

function TalentData:__newindex(key, value)
  _SP.Logger.LogWarn("[TalentData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function TalentData:__tostring()
  return string.format("ID: %s, CharacterID: %s", tostring(self.ID), tostring(self.CharacterID))
end

local character_node_template_cache

local function BuildCharacterNodeTemplateCache()
  if nil ~= character_node_template_cache then
    return
  end
  character_node_template_cache = {}
  local character_template_id_map = {}
  local P_TalentTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentTemplateTable)
  local P_TalentNodeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentNodeTable)
  if nil == P_TalentTemplateTable or nil == P_TalentNodeTable then
    return
  end
  for _, row in pairs(P_TalentTemplateTable) do
    character_template_id_map[row.CharacterID] = row.TemplateID
    character_node_template_cache[row.CharacterID] = {
      SkillNodeMap = {},
      AttributeNodeMap = {}
    }
  end
  local attribute_node_set = {}
  local P_TalentAttributeContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentAttributeContentTable)
  if nil ~= P_TalentAttributeContentTable then
    for _, row in pairs(P_TalentAttributeContentTable) do
      local node_set = attribute_node_set[row.CharacterID]
      if nil == node_set then
        node_set = {}
        attribute_node_set[row.CharacterID] = node_set
      end
      node_set[row.NodeID] = true
    end
  end
  for _, row in pairs(P_TalentNodeTable) do
    for character_id, template_id in pairs(character_template_id_map) do
      if row.TemplateID == template_id then
        local cache = character_node_template_cache[character_id]
        local target_map = nil ~= attribute_node_set[character_id] and attribute_node_set[character_id][row.NodeID] and cache.AttributeNodeMap or cache.SkillNodeMap
        target_map[row.NodeID] = true
      end
    end
  end
end

function TalentData.New(inst_id, character_id)
  BuildCharacterNodeTemplateCache()
  local skill_node_map = {}
  local attribute_node_map = {}
  local template = nil ~= character_node_template_cache and character_node_template_cache[character_id] or nil
  if nil ~= template then
    for node_id in pairs(template.SkillNodeMap) do
      skill_node_map[node_id] = {
        ID = node_id,
        Level = 0,
        ExtraLevel = 0
      }
    end
    for node_id in pairs(template.AttributeNodeMap) do
      attribute_node_map[node_id] = {
        ID = node_id,
        Level = 0,
        ExtraLevel = 0
      }
    end
  end
  local instance = setmetatable({
    ID = inst_id,
    CharacterID = character_id,
    SkillNodeMap = skill_node_map,
    AttributeNodeMap = attribute_node_map
  }, TalentData)
  return instance
end

function TalentData.NewFromProtocol(protocol_data, character_id)
  if nil == protocol_data then
    return nil
  end
  local instance = TalentData.New(protocol_data.inst_id, character_id)
  instance:ParseFromProtocol(protocol_data)
  return instance
end

function TalentData.NewFromInstance(instance)
  if nil == instance then
    return nil
  end
  local new_instance = TalentData.New(instance.ID, instance.CharacterID)
  for node_id, node_data in pairs(instance.SkillNodeMap) do
    new_instance.SkillNodeMap[node_id] = {
      ID = node_data.ID,
      Level = node_data.Level,
      ExtraLevel = node_data.ExtraLevel
    }
  end
  for node_id, node_data in pairs(instance.AttributeNodeMap) do
    new_instance.AttributeNodeMap[node_id] = {
      ID = node_data.ID,
      Level = node_data.Level,
      ExtraLevel = node_data.ExtraLevel
    }
  end
  return new_instance
end

function TalentData:Reset(inst_id, character_id)
  if rawget(self, "__const_cast") ~= nil then
    _SP.Logger.LogWarn("TalentData:Reset: Can't reset const instance")
    return false
  end
  BuildCharacterNodeTemplateCache()
  self.ID = inst_id or 0
  self.CharacterID = character_id or 0
  _SP.SPUtil.ResetTable(self.SkillNodeMap)
  _SP.SPUtil.ResetTable(self.AttributeNodeMap)
  local template = nil ~= character_node_template_cache and character_node_template_cache[self.CharacterID] or nil
  if nil ~= template then
    for node_id in pairs(template.SkillNodeMap) do
      self.SkillNodeMap[node_id] = {
        ID = node_id,
        Level = 0,
        ExtraLevel = 0
      }
    end
    for node_id in pairs(template.AttributeNodeMap) do
      self.AttributeNodeMap[node_id] = {
        ID = node_id,
        Level = 0,
        ExtraLevel = 0
      }
    end
  end
  self:_ClearConstSelf()
  return true
end

function TalentData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function TalentData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function TalentData:ParseNodeFromProtocol(node_info)
  if nil == node_info then
    return false
  end
  local node_id = node_info.node_id
  local node_data = self.SkillNodeMap[node_id] or self.AttributeNodeMap[node_id]
  if nil == node_data then
    _SP.Logger.LogWarn("TalentData:ParseNodeFromProtocol: Node not found by character id = %s and node id = %s", tostring(self.CharacterID), tostring(node_id))
    return false
  end
  node_data.Level = node_info.level or 0
  node_data.ExtraLevel = node_info.extra_level or 0
  self:_ClearConstSelf()
  return true
end

function TalentData:ParseFromProtocol(protocol_data)
  if nil == protocol_data or nil == protocol_data.nodes or protocol_data.inst_id ~= self.ID then
    return false
  end
  for _, node_info in ipairs(protocol_data.nodes) do
    self:ParseNodeFromProtocol(node_info)
  end
  self:_ClearConstSelf()
  return true
end

return TalentData
