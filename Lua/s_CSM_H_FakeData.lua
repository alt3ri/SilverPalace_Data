local s_CSM_H_FakeData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_H_FakeData.QueryBoard(board_id)
  _SP.Logger.Log("[Hunt FakeData] QueryBoard - \229\188\128\229\167\139\230\159\165\232\175\162\229\145\138\231\164\186\230\157\191\230\149\176\230\141\174, board_id:", board_id)
  local HuntRefreshBoardCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntRefreshBoardTable, board_id)
  if not HuntRefreshBoardCfg then
    _SP.Logger.LogCfgError("P_HuntRefreshBoardTable", board_id, nil, "[Hunt FakeData] QueryBoard - \232\142\183\229\143\150 P_HuntRefreshBoardTable \229\164\177\232\180\165, board_id=%s", tostring(board_id))
    return nil
  end
  local response = {}
  response.result = 0
  response.board = {}
  response.board.board_id = board_id or 1
  response.board.columns = {}
  response.board.speed_up_count = 0
  for index, _hunt_id in ipairs(HuntRefreshBoardCfg.FirstRefreshHuntID or {}) do
    local column_index = index
    local hunt_id = _hunt_id
    local status = ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_AVAILABLE
    local refresh_time = os.time() + 3600
    table.insert(response.board.columns, {
      column_index = column_index,
      hunt_id = hunt_id,
      status = status,
      refresh_time = refresh_time
    })
    _SP.Logger.Log("[Hunt FakeData] QueryBoard - \230\183\187\229\138\160\230\160\143\228\189\141\230\149\176\230\141\174, column_index:", column_index, "hunt_id:", hunt_id)
  end
  _SP.Logger.Log("[Hunt FakeData] QueryBoard - \230\159\165\232\175\162\229\174\140\230\136\144, \230\160\143\228\189\141\230\149\176\233\135\143:", #response.board.columns)
  return response
end

function s_CSM_H_FakeData.GetStageNodes(hunt_id, stageID)
  local p_hunt_stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, stageID)
  if not p_hunt_stage_cfg then
    return nil
  end
  return p_hunt_stage_cfg.NodeIDList
end

function s_CSM_H_FakeData.AcceptHunt(hunt_id, accept_type, board_id)
  _SP.Logger.Log("[Hunt FakeData] AcceptHunt - \229\188\128\229\167\139\230\142\165\229\143\150\233\128\154\231\188\137\228\187\164, hunt_id:", hunt_id, "accept_type:", accept_type, "board_id:", board_id)
  local p_hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, hunt_id)
  if not p_hunt_cfg then
    _SP.Logger.LogCfgError("P_HuntTable", hunt_id, nil, "[Hunt FakeData] AcceptHunt - \232\142\183\229\143\150 P_HuntTable \233\133\141\231\189\174\229\164\177\232\180\165, hunt_id=%s", tostring(hunt_id))
    return nil
  end
  local response = {}
  response.result = 0
  response.hunt_id = hunt_id
  response.accept_type = accept_type or ProtoCommMacroEnum.EnmHuntAcceptType.ENM_HUNT_ACCEPT_TYPE_BOARD
  response.board_id = board_id or 1
  response.cur_hunt_id = hunt_id
  response.entry = {
    hunt_id = hunt_id,
    status = ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_ACCEPTED,
    stage_id = p_hunt_cfg.StageIDList[1],
    nodes = {}
  }
  _SP.Logger.Log("[Hunt FakeData] AcceptHunt - \232\142\183\229\143\150\233\152\182\230\174\181\232\138\130\231\130\185, stage_id:", p_hunt_cfg.StageIDList[1])
  local stage_nodes = s_CSM_H_FakeData.GetStageNodes(hunt_id, p_hunt_cfg.StageIDList[1])
  for _, node_id in pairs(stage_nodes or {}) do
    table.insert(response.entry.nodes, {
      node_id = node_id,
      status = ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_ACTIVE
    })
    _SP.Logger.Log("[Hunt FakeData] AcceptHunt - \230\183\187\229\138\160\232\138\130\231\130\185, node_id:", node_id)
  end
  _SP.Logger.Log("[Hunt FakeData] AcceptHunt - \230\142\165\229\143\150\229\174\140\230\136\144, \232\138\130\231\130\185\230\149\176\233\135\143:", #response.entry.nodes)
  return response
end

function s_CSM_H_FakeData.QueryHuntBook(s_CSM_H_MonsterHunter)
  _SP.Logger.Log("[Hunt FakeData] QueryHuntBook - \229\188\128\229\167\139\230\159\165\232\175\162\228\190\166\230\142\162\230\137\139\229\134\140\230\149\176\230\141\174")
  local response = {}
  response.result = 0
  response.book = {}
  response.book.cur_hunt_id = s_CSM_H_MonsterHunter._current_hunt_id
  response.book.hunt_entries = {}
  for hunt_id, hunt_obj in pairs(s_CSM_H_MonsterHunter._hunt_target_list) do
    local entry = {
      hunt_id = hunt_obj:GetHuntID(),
      status = hunt_obj:GetStatus(),
      stage_id = hunt_obj:GetStageID(),
      nodes = {}
    }
    local all_nodes = hunt_obj:GetAllNodes()
    for node_id, node_data in pairs(all_nodes) do
      table.insert(entry.nodes, {
        node_id = node_id,
        status = node_data.status
      })
    end
    table.insert(response.book.hunt_entries, entry)
  end
  _SP.Logger.LogFormat("[Hunt FakeData] QueryHuntBook - \230\159\165\232\175\162\229\174\140\230\136\144, cur_hunt_id=%s, \233\128\154\231\188\137\228\187\164\230\128\187\230\149\176=%s", response.book.cur_hunt_id, #response.book.hunt_entries)
  return response
end

function s_CSM_H_FakeData.ActivateHunt(hunt_id)
  _SP.Logger.Log("[Hunt FakeData] ActivateHunt - \229\188\128\229\167\139\230\191\128\230\180\187\233\128\154\231\188\137\228\187\164, hunt_id:", hunt_id)
  local response = {}
  response.result = 0
  response.hunt_id = hunt_id
  _SP.Logger.Log("[Hunt FakeData] ActivateHunt - \230\191\128\230\180\187\229\174\140\230\136\144")
  return response
end

function s_CSM_H_FakeData.GiveUpHunt(hunt_id)
  _SP.Logger.Log("[Hunt FakeData] GiveUpHunt - \229\188\128\229\167\139\230\148\190\229\188\131\233\128\154\231\188\137\228\187\164, hunt_id:", hunt_id)
  local response = {}
  response.result = 0
  response.hunt_id = hunt_id
  _SP.Logger.Log("[Hunt FakeData] GiveUpHunt - \230\148\190\229\188\131\229\174\140\230\136\144")
  return response
end

function s_CSM_H_FakeData.SlotSpeedUp(board_id, column_index)
  _SP.Logger.Log("[Hunt FakeData] SlotSpeedUp - \229\188\128\229\167\139\229\138\160\233\128\159\229\136\183\230\150\176\230\160\143\228\189\141, board_id:", board_id, "column_index:", column_index)
  local HuntUICfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntTable)
  if not HuntUICfg then
    _SP.Logger.LogCfgError("P_HuntTable", nil, nil, "[Hunt FakeData] SlotSpeedUp - \232\142\183\229\143\150 P_HuntTable \229\164\177\232\180\165")
    return nil
  end
  local hunt_id = 1
  for _, cfg in pairs(HuntUICfg) do
    hunt_id = cfg.ID
    break
  end
  local response = {}
  response.result = 0
  response.board_id = board_id
  response.column = {
    column_index = column_index,
    hunt_id = hunt_id,
    status = 1,
    refresh_time = os.time() + 3600
  }
  _SP.Logger.Log("[Hunt FakeData] SlotSpeedUp - \229\138\160\233\128\159\229\174\140\230\136\144, \230\150\176\231\154\132hunt_id:", hunt_id)
  return response
end

function s_CSM_H_FakeData.GetNextStageID(hunt_id, stage_id)
  local HuntUICfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, hunt_id)
  if not HuntUICfg then
    _SP.Logger.LogCfgError("P_HuntTable", hunt_id, nil, "[Hunt FakeData] QueryBoard - \232\142\183\229\143\150 P_HuntTable \229\164\177\232\180\165")
    return false, 0
  end
  local matched = false
  for _, _stage_id in pairs(HuntUICfg.StageIDList or {}) do
    if matched then
      return true, _stage_id
    end
    if _stage_id == stage_id then
      matched = true
    end
  end
  return matched, 0
end

function s_CSM_H_FakeData.UnlocStage(hunt_id, stage_id, hunt_object)
  if not hunt_object then
    _SP.Logger.LogError("[Hunt FakeData] UnlocStage - \231\188\186\229\176\145 hunt_object \229\143\130\230\149\176, \230\151\160\230\179\149\230\155\180\230\150\176\233\152\182\230\174\181\230\149\176\230\141\174")
    return {}
  end
  if not hunt_object:IsCurStageCompleted() then
    _SP.Logger.LogWarn("[Hunt FakeData] UnlocStage - \229\189\147\229\137\141\233\152\182\230\174\181\230\156\170\229\174\140\230\136\144, \230\151\160\230\179\149\232\167\163\233\148\129\228\184\139\228\184\128\233\152\182\230\174\181, hunt_id: %d, stage_id: %d", hunt_id, stage_id)
    return {}
  end
  _SP.Logger.Log("[Hunt FakeData] UnlocStage - \229\188\128\229\167\139\232\167\163\233\148\129\231\187\147\232\174\186\232\138\130\231\130\185, hunt_id:", hunt_id, "stage_id:", stage_id)
  local next_stage_exists, next_stage_id = s_CSM_H_FakeData.GetNextStageID(hunt_id, stage_id)
  local response = {}
  response.result = 0
  response.entry = {
    hunt_id = hunt_id,
    status = ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_ACCEPTED,
    stage_id = next_stage_id,
    nodes = hunt_object:GetAllNodes()
  }
  if next_stage_exists then
    if 0 == next_stage_id then
      response.entry.status = ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_COMPLETED
    end
    for i, node in pairs(response.entry.nodes) do
      if node.status ~= ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED then
        node.status = ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_ABANDONED
        _SP.Logger.LogFormat("[Hunt FakeData] UnlocStage - \233\148\129\229\174\154\230\156\170\229\174\140\230\136\144\232\138\130\231\130\185, node_id: %s", node.node_id)
      end
    end
    local stage_nodes = s_CSM_H_FakeData.GetStageNodes(hunt_id, next_stage_id)
    for _, node_id in pairs(stage_nodes or {}) do
      table.insert(response.entry.nodes, {
        node_id = node_id,
        status = ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_ACTIVE
      })
      _SP.Logger.Log("[Hunt FakeData] UnlocStage - \230\183\187\229\138\160\232\138\130\231\130\185, node_id:", node_id)
    end
  else
    _SP.Logger.LogError("[Hunt FakeData] UnlocStage - \228\184\141\229\177\158\228\186\142\228\187\187\228\189\149\228\184\128\228\184\170\233\152\182\230\174\181, \230\151\160\230\179\149\232\167\163\233\148\129, hunt_id:", hunt_id, "stage_id:", stage_id)
    return response
  end
  _SP.Logger.Log("[Hunt FakeData] UnlocStage - \232\167\163\233\148\129\229\174\140\230\136\144")
  return response
end

function s_CSM_H_FakeData.HuntNodeUpdateNtf_Complete(hunt_id, node_id)
  local response = {}
  response.hunt_id = hunt_id
  response.update_type = ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_UPDATE
  response.nodes = {
    {
      node_id = node_id,
      status = ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED
    }
  }
  return response
end

function s_CSM_H_FakeData.HuntNodeUpdateNtf_Unlock(hunt_id, node_id)
  local response = {}
  response.hunt_id = hunt_id
  response.update_type = ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_UPDATE
  response.nodes = {
    {
      node_id = node_id,
      status = ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_ACTIVE
    }
  }
  return response
end

function s_CSM_H_FakeData.HuntNodeUpdateNtf_Locked(hunt_id, node_id)
  local response = {}
  response.hunt_id = hunt_id
  response.update_type = ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_UPDATE
  response.nodes = {
    {
      node_id = node_id,
      status = ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_LOCKED
    }
  }
  return response
end

return s_CSM_H_FakeData
