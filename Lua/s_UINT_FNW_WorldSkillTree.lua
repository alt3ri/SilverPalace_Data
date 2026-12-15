local s_UINT_FNW_WorldSkillTree = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local INITIAL_SKILL_POINTS = 10

local function sort_node_info(left, right)
  return left.node_id < right.node_id
end

function s_UINT_FNW_WorldSkillTree:OnConstruct()
  self._HorseTreeType = _SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType.HorseMountSkill
  self._NodeConfigByID = {}
  self._NodeLevelConfigByID = {}
  self._HorseTreeInfo = nil
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_DATA_RSP.cmd, self, self.FakeResponse_Data)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_UPGRADE_NODE_RSP.cmd, self, self.FakeResponse_UpgradeNode)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_WORLD_SKILL_TREE_DATA_REQ.cmd, _SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_DATA_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_WORLD_SKILL_TREE_UPGRADE_NODE_REQ.cmd, _SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_UPGRADE_NODE_RSP.cmd)
end

function s_UINT_FNW_WorldSkillTree:OnInitializeNetworkData()
  self:_BuildConfigIndex()
  self:BuildHorseMountSkillFakeData()
end

function s_UINT_FNW_WorldSkillTree:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_DATA_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_UPGRADE_NODE_RSP.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_WORLD_SKILL_TREE_DATA_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_WORLD_SKILL_TREE_UPGRADE_NODE_REQ.cmd)
  self._NodeConfigByID = nil
  self._NodeLevelConfigByID = nil
  self._HorseTreeInfo = nil
end

function s_UINT_FNW_WorldSkillTree:_BuildConfigIndex()
  self._NodeConfigByID = {}
  self._NodeLevelConfigByID = {}
  local table_types = _SP.DataManager.DBConfig.TableType
  local node_table_type = table_types.P_WorldSkillTreeNodeTable
  local node_table = node_table_type and _SP.DataManager:GetTable(node_table_type) or nil
  for key, row in pairs(node_table or {}) do
    local node_id = type(row) == "table" and tonumber(row.ID or key) or nil
    if nil ~= node_id and tonumber(row.TreeType) == self._HorseTreeType then
      self._NodeConfigByID[node_id] = row
    end
  end
  local level_table_type = table_types.P_WorldSkillTreeNodeLevelTable
  local level_table = level_table_type and _SP.DataManager:GetTable(level_table_type) or nil
  for _, row in pairs(level_table or {}) do
    local node_id = type(row) == "table" and tonumber(row.NodeID) or nil
    local level = type(row) == "table" and tonumber(row.Level) or nil
    if nil ~= node_id and nil ~= level and self._NodeConfigByID[node_id] ~= nil then
      local level_map = self._NodeLevelConfigByID[node_id]
      if nil == level_map then
        level_map = {}
        self._NodeLevelConfigByID[node_id] = level_map
      end
      level_map[level] = row
    end
  end
end

function s_UINT_FNW_WorldSkillTree:_GetSortedNodeIDs()
  local node_ids = {}
  for node_id in pairs(self._NodeConfigByID or {}) do
    node_ids[#node_ids + 1] = node_id
  end
  table.sort(node_ids)
  return node_ids
end

function s_UINT_FNW_WorldSkillTree:_GetMaxLevel(node_id)
  local max_level = 0
  for level in pairs(self._NodeLevelConfigByID[node_id] or {}) do
    max_level = math.max(max_level, level)
  end
  return max_level
end

function s_UINT_FNW_WorldSkillTree:_ArePrerequisitesSatisfied(nodes_by_id, node_id)
  local config = self._NodeConfigByID[node_id]
  if nil == config then
    return false
  end
  local prerequisite_ids = type(config.PrerequisiteIDs) == "table" and config.PrerequisiteIDs or {}
  local prerequisite_levels = "table" == type(config.PrerequisiteLevels) and config.PrerequisiteLevels or {}
  if 0 == #prerequisite_ids then
    return true
  end
  local require_all = 1 == tonumber(config.PrerequisiteRelation)
  for index, prerequisite_id in ipairs(prerequisite_ids) do
    local node_info = nodes_by_id[tonumber(prerequisite_id)]
    local required_level = tonumber(prerequisite_levels[index]) or 1
    local satisfied = nil ~= node_info and required_level <= node_info.level
    if require_all and not satisfied then
      return false
    end
    if not require_all and satisfied then
      return true
    end
  end
  return require_all
end

function s_UINT_FNW_WorldSkillTree:_BuildNodesByID(tree_info)
  local nodes_by_id = {}
  for _, node_info in ipairs(tree_info.nodes or {}) do
    nodes_by_id[node_info.node_id] = node_info
  end
  return nodes_by_id
end

function s_UINT_FNW_WorldSkillTree:BuildHorseMountSkillFakeData()
  if next(self._NodeConfigByID) == nil then
    self:_BuildConfigIndex()
  end
  local node_ids = self:_GetSortedNodeIDs()
  local selected_by_id = {}
  local selected_nodes = {}
  local target_count = #node_ids > 1 and math.random(0, #node_ids - 1) or 0
  while target_count > #selected_nodes do
    local candidates = {}
    for _, node_id in ipairs(node_ids) do
      if nil == selected_by_id[node_id] and self:_ArePrerequisitesSatisfied(selected_by_id, node_id) and self:_GetMaxLevel(node_id) > 0 then
        candidates[#candidates + 1] = node_id
      end
    end
    if 0 == #candidates then
      break
    end
    local node_id = candidates[math.random(1, #candidates)]
    local node_info = {
      node_id = node_id,
      level = math.random(1, self:_GetMaxLevel(node_id))
    }
    selected_by_id[node_id] = node_info
    selected_nodes[#selected_nodes + 1] = node_info
  end
  table.sort(selected_nodes, sort_node_info)
  local spent_points = 0
  for _, node_info in ipairs(selected_nodes) do
    for level = 1, node_info.level do
      local level_config = self._NodeLevelConfigByID[node_info.node_id][level]
      spent_points = spent_points + (tonumber(level_config and level_config.CostPoints) or 0)
    end
  end
  self._HorseTreeInfo = {
    tree_type = self._HorseTreeType,
    skill_points = math.max(INITIAL_SKILL_POINTS - spent_points, 0),
    nodes = selected_nodes
  }
  _SP.Logger.Log(string.format("UINavigationTest horse skill fake data rebuilt: nodes=%s, skill_points=%s", #selected_nodes, self._HorseTreeInfo.skill_points))
  return _SP.DeepCopyTable(self._HorseTreeInfo, {})
end

function s_UINT_FNW_WorldSkillTree:GetHorseMountSkillFakeData()
  return self._HorseTreeInfo ~= nil and _SP.DeepCopyTable(self._HorseTreeInfo, {}) or nil
end

function s_UINT_FNW_WorldSkillTree:_BuildDataResponse()
  if self._HorseTreeInfo == nil then
    self:BuildHorseMountSkillFakeData()
  end
  return {
    result = 0,
    trees = {
      _SP.DeepCopyTable(self._HorseTreeInfo, {})
    }
  }
end

function s_UINT_FNW_WorldSkillTree:_BuildUpgradeResponse(node_id, tree_type)
  if self._HorseTreeInfo == nil then
    self:BuildHorseMountSkillFakeData()
  end
  if tree_type ~= self._HorseTreeType then
    return nil
  end
  local nodes_by_id = self:_BuildNodesByID(self._HorseTreeInfo)
  if nil == node_id or node_id <= 0 then
    local candidates = {}
    for _, candidate_id in ipairs(self:_GetSortedNodeIDs()) do
      local candidate_info = nodes_by_id[candidate_id]
      local candidate_level = nil ~= candidate_info and candidate_info.level + 1 or 1
      local candidate_config = (self._NodeLevelConfigByID[candidate_id] or {})[candidate_level]
      local candidate_cost = tonumber(candidate_config and candidate_config.CostPoints) or 0
      if nil ~= candidate_config and self:_ArePrerequisitesSatisfied(nodes_by_id, candidate_id) and candidate_cost <= self._HorseTreeInfo.skill_points then
        candidates[#candidates + 1] = candidate_id
      end
    end
    node_id = #candidates > 0 and candidates[math.random(1, #candidates)] or nil
  end
  if nil == node_id or nil == self._NodeConfigByID[node_id] then
    return nil
  end
  local node_info = nodes_by_id[node_id]
  local next_level = nil ~= node_info and node_info.level + 1 or 1
  local level_config = (self._NodeLevelConfigByID[node_id] or {})[next_level]
  if nil == level_config or not self:_ArePrerequisitesSatisfied(nodes_by_id, node_id) then
    return nil
  end
  local cost_points = tonumber(level_config.CostPoints) or 0
  if cost_points > self._HorseTreeInfo.skill_points then
    return nil
  end
  if nil == node_info then
    node_info = {node_id = node_id, level = 0}
    self._HorseTreeInfo.nodes[#self._HorseTreeInfo.nodes + 1] = node_info
    table.sort(self._HorseTreeInfo.nodes, sort_node_info)
  end
  node_info.level = next_level
  self._HorseTreeInfo.skill_points = self._HorseTreeInfo.skill_points - cost_points
  return {
    result = 0,
    tree_info = _SP.DeepCopyTable(self._HorseTreeInfo, {})
  }
end

function s_UINT_FNW_WorldSkillTree:FakeResponse_Data(lua_obj, callback)
  self.ParentSubModule:Call(lua_obj, callback, self:_BuildDataResponse())
end

function s_UINT_FNW_WorldSkillTree:FakeResponse_UpgradeNode(lua_obj, callback, body)
  local response = self:_BuildUpgradeResponse(body and tonumber(body.node_id) or nil, body and tonumber(body.tree_type) or nil)
  if nil ~= response then
    self.ParentSubModule:Call(lua_obj, callback, response)
    return
  end
  self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
end

function s_UINT_FNW_WorldSkillTree:ResetHorseMountSkillFakeData()
  self._HorseTreeInfo = {
    tree_type = self._HorseTreeType,
    skill_points = INITIAL_SKILL_POINTS,
    nodes = {}
  }
end

return s_UINT_FNW_WorldSkillTree
