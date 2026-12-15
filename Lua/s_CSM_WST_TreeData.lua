local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local s_CSM_WST_TreeData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WST_TreeData:OnConstruct(waitingList)
  self._TreeInfoByType = {}
  self._bDataReady = false
  self._bDataRequestPending = false
  self._DataWaitingHandle = nil
  self._TreeDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._UpgradeResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._DataResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_DATA_RSP.cmd, self, self.OnRecv_WorldSkillTreeData)
  self._UpgradeResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WORLD_SKILL_TREE_UPGRADE_NODE_RSP.cmd, self, self.OnRecv_WorldSkillTreeUpgradeNode)
  self._DisconnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisconnected)
  self._EstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablish)
end

function s_CSM_WST_TreeData:OnInitialize(waitingList)
end

function s_CSM_WST_TreeData:OnInitializeNetworkData(waitingList)
  if not self.ParentSubModule:IsNetworkRequestEnabled() then
    return
  end
  if nil ~= waitingList and _SP.NetWork:IsNetMode() then
    self._DataWaitingHandle = waitingList:RegisterWaitingList("WorldSkillTree_TreeData")
  end
  self:Request_WorldSkillTreeData()
end

function s_CSM_WST_TreeData:OnActive()
end

function s_CSM_WST_TreeData:OnClear(waitingList)
end

function s_CSM_WST_TreeData:OnUnInitialize()
  local event_ids = {
    self._EstablishEventID,
    self._DisconnectedEventID,
    self._UpgradeResponseEventID,
    self._DataResponseEventID
  }
  for _, event_id in ipairs(event_ids) do
    if nil ~= event_id then
      _SP.NetWork:UnRegisterNetHandler(event_id)
    end
  end
  self._EstablishEventID = nil
  self._DisconnectedEventID = nil
  self._UpgradeResponseEventID = nil
  self._DataResponseEventID = nil
  self:_FinishWaiting()
  if nil ~= self._TreeDataChangedDelegate then
    self._TreeDataChangedDelegate:RemoveAll()
  end
  if nil ~= self._UpgradeResultDelegate then
    self._UpgradeResultDelegate:RemoveAll()
  end
  self._TreeDataChangedDelegate = nil
  self._UpgradeResultDelegate = nil
  self._TreeInfoByType = {}
  self._bDataReady = false
  self._bDataRequestPending = false
end

function s_CSM_WST_TreeData:_FinishWaiting()
  if self._DataWaitingHandle ~= nil then
    self._DataWaitingHandle:OnWaitingOver()
    self._DataWaitingHandle = nil
  end
end

function s_CSM_WST_TreeData:_SetDataInvalid()
  if self._bDataReady then
    self._bDataReady = false
    if self._TreeDataChangedDelegate ~= nil then
      self._TreeDataChangedDelegate:Broadcast(nil, "DataInvalidated")
    end
  end
end

function s_CSM_WST_TreeData:_OnDisconnected()
  self._bDataRequestPending = false
  self:_SetDataInvalid()
end

function s_CSM_WST_TreeData:_OnEstablish()
  self:Request_WorldSkillTreeData()
end

function s_CSM_WST_TreeData:Request_WorldSkillTreeData()
  if not self.ParentSubModule:IsNetworkRequestEnabled() or self._bDataRequestPending then
    return false
  end
  self._bDataRequestPending = true
  self:_SetDataInvalid()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WORLD_SKILL_TREE_DATA_REQ, {}, false)
  return true
end

function s_CSM_WST_TreeData:Request_WorldSkillTreeUpgradeNode(node_id, tree_type)
  if not self.ParentSubModule:IsNetworkRequestEnabled() or type(node_id) ~= "number" or type(tree_type) ~= "number" then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WORLD_SKILL_TREE_UPGRADE_NODE_REQ, {node_id = node_id, tree_type = tree_type}, true)
  return true
end

function s_CSM_WST_TreeData:OnRecv_WorldSkillTreeData(msg)
  self._bDataRequestPending = false
  self:_FinishWaiting()
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  local tree_info_by_type = {}
  for _, tree_info in ipairs(type(msg.trees) == "table" and msg.trees or {}) do
    if type(tree_info) == "table" and type(tree_info.tree_type) == "number" then
      tree_info_by_type[tree_info.tree_type] = tree_info
    end
  end
  self._TreeInfoByType = tree_info_by_type
  self._bDataReady = true
  self._TreeDataChangedDelegate:Broadcast(nil, "FullData")
end

function s_CSM_WST_TreeData:OnRecv_WorldSkillTreeUpgradeNode(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    self._UpgradeResultDelegate:Broadcast(msg.result, nil)
    return
  end
  local tree_info = msg.tree_info
  if type(tree_info) ~= "table" or type(tree_info.tree_type) ~= "number" then
    return
  end
  self._TreeInfoByType[tree_info.tree_type] = tree_info
  self._bDataReady = true
  self._TreeDataChangedDelegate:Broadcast(tree_info.tree_type, "Upgrade")
  self._UpgradeResultDelegate:Broadcast(0, tree_info.tree_type)
end

function s_CSM_WST_TreeData:GetTreeInfo(tree_type)
  if not self._bDataReady then
    return nil
  end
  local tree_info = self._TreeInfoByType[tree_type]
  return nil ~= tree_info and _SP.DeepCopyTable(tree_info, {}) or nil
end

function s_CSM_WST_TreeData:IsTreeDataReady()
  return self._bDataReady == true
end

function s_CSM_WST_TreeData:GetTreeSkillPoints(tree_type)
  if not self._bDataReady or type(tree_type) ~= "number" then
    return 0
  end
  local tree_info = self._TreeInfoByType[tree_type]
  return nil ~= tree_info and (tonumber(tree_info.skill_points) or 0) or 0
end

function s_CSM_WST_TreeData:GetTreeNodeCount(tree_type)
  if not self._bDataReady or type(tree_type) ~= "number" then
    return 0, 0
  end
  local tree_info = self._TreeInfoByType[tree_type]
  if type(tree_info) ~= "table" then
    return 0, 0
  end
  local activated_node_ids = {}
  local activated_count = 0
  for _, node_info in ipairs("table" == type(tree_info.nodes) and tree_info.nodes or {}) do
    if type(node_info) == "table" and "number" == type(node_info.node_id) and (tonumber(node_info.level) or 0) > 0 and not activated_node_ids[node_info.node_id] then
      activated_node_ids[node_info.node_id] = true
      activated_count = activated_count + 1
    end
  end
  local node_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldSkillTreeNodeTable)
  if type(node_table) ~= "table" then
    return 0, 0
  end
  local configured_node_ids = {}
  local total_count = 0
  for _, row in pairs(node_table) do
    if type(row) == "table" and row.TreeType == tree_type and "number" == type(row.ID) and not configured_node_ids[row.ID] then
      configured_node_ids[row.ID] = true
      total_count = total_count + 1
    end
  end
  return activated_count, total_count
end

function s_CSM_WST_TreeData:RegisterTreeDataChangedDelegate(object, callback, ...)
  return self._TreeDataChangedDelegate:Register(object, callback, ...)
end

function s_CSM_WST_TreeData:UnRegisterTreeDataChangedDelegate(bind_id)
  if self._TreeDataChangedDelegate ~= nil then
    self._TreeDataChangedDelegate:UnRegister(bind_id)
  end
end

function s_CSM_WST_TreeData:RegisterUpgradeResultDelegate(object, callback, ...)
  return self._UpgradeResultDelegate:Register(object, callback, ...)
end

function s_CSM_WST_TreeData:UnRegisterUpgradeResultDelegate(bind_id)
  if self._UpgradeResultDelegate ~= nil then
    self._UpgradeResultDelegate:UnRegister(bind_id)
  end
end

return s_CSM_WST_TreeData
