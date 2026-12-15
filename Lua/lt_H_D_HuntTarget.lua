local lt_H_D_HuntTarget = {}
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local HuntStageUtil = require("Module/CommonSubModule/SubModule_Hunt/Data/lt_H_D_HuntStageUtil")

function lt_H_D_HuntTarget:OnConstruct(HuntEntry, BoardID)
  self._hunt_id = HuntEntry.hunt_id or 0
  self._status = HuntEntry.status or ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_INVALID
  self._stage_id = HuntEntry.stage_id or 0
  self._nodes = {}
  if HuntEntry.nodes then
    for i, node in ipairs(HuntEntry.nodes) do
      self._nodes[node.node_id] = {
        node_id = node.node_id,
        status = node.status or ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_INVALID
      }
    end
  end
  self._is_active = false
  self._board_id = BoardID or 0
  self._hunt_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, self._hunt_id)
end

function lt_H_D_HuntTarget:Activate(_battlefield_decorator)
  self._is_active = true
  if _battlefield_decorator then
    _battlefield_decorator:InitBossAffixAndFollowers(self._hunt_id)
  end
end

function lt_H_D_HuntTarget:Deactivate(_battlefield_decorator)
  self._is_active = false
  if _battlefield_decorator then
    _battlefield_decorator:RemoveBossAffixAndFollowers(self._hunt_id)
  end
end

function lt_H_D_HuntTarget:GetHuntID()
  return self._hunt_id
end

function lt_H_D_HuntTarget:GetHuntUICfg()
  return self._hunt_ui_cfg
end

function lt_H_D_HuntTarget:GetStatus()
  return self._status
end

function lt_H_D_HuntTarget:SetStatus(status)
  self._status = status
end

function lt_H_D_HuntTarget:GetStageID()
  return self._stage_id
end

function lt_H_D_HuntTarget:SetStageID(stage_id)
  self._stage_id = stage_id
end

function lt_H_D_HuntTarget:IsActive()
  return self._is_active
end

function lt_H_D_HuntTarget:GetNode(node_id)
  return self._nodes[node_id]
end

function lt_H_D_HuntTarget:GetAllNodes()
  return self._nodes
end

function lt_H_D_HuntTarget:UpdateNodeStatus(node_id, status)
  if self._nodes[node_id] then
    self._nodes[node_id].status = status
  else
    self._nodes[node_id] = {node_id = node_id, status = status}
  end
end

function lt_H_D_HuntTarget:UpdateNode(node)
  if node then
    self._nodes[node.node_id] = {
      node_id = node.node_id,
      status = node.status or ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_INVALID
    }
  end
end

function lt_H_D_HuntTarget:UpdateNodes(_nodes)
  if _nodes then
    for _, node in pairs(_nodes) do
      self:UpdateNode(node)
    end
  end
end

function lt_H_D_HuntTarget:IsNodeCompleted(node_id)
  local node = self._nodes[node_id]
  return node and node.status == ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED
end

function lt_H_D_HuntTarget:IsNodeUnlocked(node_id)
  return self._nodes[node_id] ~= nil
end

function lt_H_D_HuntTarget:IsNodeActive(node_id)
  local node = self._nodes[node_id]
  return node and node.status == ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_ACTIVE
end

function lt_H_D_HuntTarget:IsNodeAbandoned(node_id)
  local node = self._nodes[node_id]
  return node and node.status == ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_ABANDONED
end

function lt_H_D_HuntTarget:IsCurStageCompleted()
  return self:IsStageCompleted(self._stage_id)
end

function lt_H_D_HuntTarget:IsStageCompleted(_stage_id)
  local stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, _stage_id)
  if not stage_cfg then
    _SP.Logger.LogCfgError("P_HuntStageTable", _stage_id, nil, "[HuntTarget] IsStageCompleted - \232\142\183\229\143\150\233\152\182\230\174\181\233\133\141\231\189\174\229\164\177\232\180\165, stage_id=%s", tostring(_stage_id))
    return false, 0
  end
  local completed_percent = 0
  for _, node_id in pairs(stage_cfg.NodeIDList or {}) do
    if self:IsNodeCompleted(node_id) then
      local node_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable, node_id)
      if node_cfg then
        completed_percent = completed_percent + node_cfg.Percent
      end
    end
  end
  return completed_percent >= stage_cfg.Percent, completed_percent
end

function lt_H_D_HuntTarget:GetStageProgress()
  local hunt_table_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self._hunt_id)
  if not hunt_table_cfg then
    _SP.Logger.LogCfgError("P_HuntTable", self._hunt_id, nil, "[HuntTarget] GetStageProgress - \232\142\183\229\143\150\233\152\182\230\174\181\233\133\141\231\189\174\229\164\177\232\180\165, hunt_id=%s", tostring(self._hunt_id))
    return 0, 0, 0, 0
  end
  local _, completed_percent = self:IsStageCompleted(self._stage_id)
  local stage_id = self._stage_id
  local current_index, count = 0, 0
  for index, _stage_id in pairs(hunt_table_cfg.StageIDList or {}) do
    if _stage_id == stage_id then
      current_index = index
    end
    count = count + 1
  end
  return current_index, count, completed_percent, self._stage_id
end

function lt_H_D_HuntTarget:GetCompletedNodeCount()
  local count = 0
  for _, node in pairs(self._nodes) do
    if node.status == ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED then
      count = count + 1
    end
  end
  return count
end

function lt_H_D_HuntTarget:GetNodeCount()
  local count = 0
  for _ in pairs(self._nodes) do
    count = count + 1
  end
  return count
end

function lt_H_D_HuntTarget:GetAllCompletedNodes()
  local completed = {}
  for node_id, node in pairs(self._nodes) do
    if node.status == ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED then
      table.insert(completed, node_id)
    end
  end
  return completed
end

function lt_H_D_HuntTarget:IsCompleted()
  return self._status == ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_COMPLETED
end

function lt_H_D_HuntTarget:IsAccepted()
  return self._status == ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_ACCEPTED
end

function lt_H_D_HuntTarget:IsPending()
  return self._status == ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_PENDING
end

function lt_H_D_HuntTarget:GetDisplayStageIndex()
  local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self._hunt_id)
  local list = hunt_cfg and hunt_cfg.StageIDList or {}
  local n = #list
  if 0 == n then
    return 0
  end
  if 1 == n then
    return 1
  end
  local m = n - 1
  local sid = self:GetStageID()
  local k = 0
  for i, id in ipairs(list) do
    if id == sid then
      k = i
      break
    end
  end
  if 0 == k then
    return 1
  end
  if k <= n - 2 then
    return k
  end
  return m
end

function lt_H_D_HuntTarget:GetDisplayStageId()
  local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self._hunt_id)
  local list = hunt_cfg and hunt_cfg.StageIDList or {}
  local n = #list
  if 0 == n then
    return 0
  end
  local idx = self:GetDisplayStageIndex()
  if n >= 2 and idx == n - 1 then
    return list[n - 1] or 0
  end
  return list[idx] or 0
end

function lt_H_D_HuntTarget:GetNotebookDisplaySegmentCount()
  local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self._hunt_id)
  local list = hunt_cfg and hunt_cfg.StageIDList or {}
  local segs = HuntStageUtil.BuildNotebookPipelineDisplaySegments(list, 2)
  if #segs <= 0 then
    return 0
  end
  return #segs
end

function lt_H_D_HuntTarget:CanClaimReward()
  if not self:IsAccepted() then
    return false
  end
  if self:IsCompleted() then
    return false
  end
  local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self._hunt_id)
  if not hunt_cfg then
    return false
  end
  local segCount = self:GetNotebookDisplaySegmentCount()
  local disp = self:GetDisplayStageIndex()
  if disp < 1 then
    disp = 1
  end
  if segCount > disp then
    return false
  end
  local unlock = HuntStageUtil.GetRewardUnlockStageP_ID(hunt_cfg, nil)
  if 0 == unlock then
    return false
  end
  return self:IsStageCompleted(unlock)
end

function lt_H_D_HuntTarget:GetTruthNodeDisplayState(HuntConfig, HuntUIConfig)
  local truthStageId = HuntStageUtil.GetBossInvestigateStageID(HuntConfig, HuntUIConfig)
  if 0 == truthStageId then
    return 1
  end
  local stageOrder = HuntStageUtil.GetStageOrderIndex(HuntConfig, self._stage_id)
  local truthOrder = HuntStageUtil.GetStageOrderIndex(HuntConfig, truthStageId)
  if 0 == stageOrder or 0 == truthOrder then
    return 1
  end
  if stageOrder < truthOrder then
    return 1
  end
  if stageOrder == truthOrder then
    if self:IsCurStageCompleted() then
      return 0
    end
    return 2
  end
  return 0
end

function lt_H_D_HuntTarget:GetBoardID()
  return self._board_id
end

function lt_H_D_HuntTarget:Clear()
  self._hunt_id = 0
  self._status = ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_INVALID
  self._stage_id = 0
  self._nodes = {}
  self._is_active = false
end

function lt_H_D_HuntTarget:GetStageCompletedNodeCount(_stage_id)
  local stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, _stage_id)
  if not stage_cfg or not stage_cfg.NodeIDList then
    _SP.Logger.LogCfgError("P_HuntStageTable", _stage_id, nil, "[HuntTarget] GetStageCompletedNodeCount - \232\142\183\229\143\150\233\152\182\230\174\181\233\133\141\231\189\174\229\164\177\232\180\165, stage_id=%s", tostring(_stage_id))
    return 0, 0
  end
  local completed_count = 0
  for _, node_id in pairs(stage_cfg.NodeIDList or {}) do
    if self:IsNodeCompleted(node_id) then
      completed_count = completed_count + 1
    end
  end
  return completed_count, #stage_cfg.NodeIDList
end

function lt_H_D_HuntTarget:GetRewardInfoList()
  local RewardShow
  local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self._hunt_id)
  if hunt_cfg and hunt_cfg.DropID then
    local DropRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(hunt_cfg.DropID) or {}
    if DropRewardShow then
      RewardShow = DropRewardShow
    end
  end
  if not RewardShow then
    local hunt_uiCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, self._hunt_id)
    if not hunt_uiCfg or not hunt_uiCfg.RewardShow then
      _SP.Logger.LogCfgError("C_HuntUITable", self._hunt_id, nil, "[HuntTarget] GetHuntRewardInfoList - \232\142\183\229\143\150\229\165\150\229\138\177\233\133\141\231\189\174\229\164\177\232\180\165, hunt_id=%s", tostring(self._hunt_id))
    elseif hunt_uiCfg and hunt_uiCfg.RewardShow then
      RewardShow = hunt_uiCfg.RewardShow
    end
  end
  local RewardInfoList = {}
  if RewardShow then
    for _, Seg in ipairs(RewardShow) do
      local Pair = _SP.SPUtil.split(Seg, "=")
      if #Pair >= 2 then
        local ItemID = tonumber(Pair[1])
        local Count = tonumber(Pair[2])
        if ItemID and Count then
          local RewardInfo = {ItemID = ItemID, ItemNum = Count}
          table.insert(RewardInfoList, RewardInfo)
        end
      end
    end
  end
  return RewardInfoList
end

function lt_H_D_HuntTarget:GetBossNodeID()
  local BossStageID = self:GetBossNodeStageID()
  local StageConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, BossStageID)
  if StageConfig and StageConfig.NodeIDList then
    for _, NodeID in pairs(StageConfig.NodeIDList) do
      local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
      if Config and 3 == Config.Type then
        return NodeID
      end
    end
  end
end

function lt_H_D_HuntTarget:GetBossNodeStageID()
  local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self._hunt_id)
  return HuntStageUtil.GetBossNodeStageID(hunt_cfg)
end

return _SP.LuaClass(lt_H_D_HuntTarget)
