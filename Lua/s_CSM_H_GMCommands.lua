local HuntStageUtil = require("Module/CommonSubModule/SubModule_Hunt/Data/lt_H_D_HuntStageUtil")
local s_CSM_H_GMCommands = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_H_GMCommands:OnConstruct()
end

function s_CSM_H_GMCommands:OnInitialize()
end

function s_CSM_H_GMCommands:OnUnInitialize()
end

function s_CSM_H_GMCommands:GetNetWorkSystem()
  return self:GetSubModuleOtherSystem("Network")
end

function s_CSM_H_GMCommands:GM_Hunt_QueryBoard(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_QueryBoard - \230\159\165\232\175\162\229\145\138\231\164\186\230\157\191\230\149\176\230\141\174")
  local board_id = tonumber(Param1[1])
  if not board_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_QueryBoard - board_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local network = self:GetNetWorkSystem()
  if network then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_QueryBoard - \229\143\145\233\128\129\232\175\183\230\177\130, board_id:", board_id)
    network:ReqHuntBoardData(board_id, nil)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_QueryBoard - Network\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_QueryBook()
  _SP.Logger.Log("[Hunt GM] GM_Hunt_QueryBook - \230\159\165\232\175\162\228\190\166\230\142\162\230\137\139\229\134\140\230\149\176\230\141\174")
  local network = self:GetNetWorkSystem()
  if network then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_QueryBook - \229\143\145\233\128\129\232\175\183\230\177\130")
    network:ReqHuntBookData(nil)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_QueryBook - Network\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_Accept(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_Accept - \230\142\165\229\143\150\233\128\154\231\188\137\228\187\164")
  local hunt_id = tonumber(Param1[1])
  if not hunt_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_Accept - hunt_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local accept_type = tonumber(Param1[2]) or ProtoCommMacroEnum.EnmHuntAcceptType.ENM_HUNT_ACCEPT_TYPE_BOARD
  local board_id = tonumber(Param1[3]) or 1
  local is_record = "1" == Param1[4] or false
  local network = self:GetNetWorkSystem()
  if network then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_Accept - \229\143\145\233\128\129\232\175\183\230\177\130, hunt_id:", hunt_id, "accept_type:", accept_type, "board_id:", board_id, "is_record:", is_record)
    network:ReqAcceptHunt(hunt_id, accept_type, board_id, is_record, nil)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_Accept - Network\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_Activate(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_Activate - \230\191\128\230\180\187\233\128\154\231\188\137\228\187\164")
  local hunt_id = tonumber(Param1[1])
  if not hunt_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_Activate - hunt_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local network = self:GetNetWorkSystem()
  if network then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_Activate - \229\143\145\233\128\129\232\175\183\230\177\130, hunt_id:", hunt_id)
    network:ReqActivateHunt(hunt_id, nil)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_Activate - Network\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_GiveUp(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_GiveUp - \230\148\190\229\188\131\233\128\154\231\188\137\228\187\164")
  local hunt_id = tonumber(Param1[1])
  if not hunt_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_GiveUp - hunt_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local network = self:GetNetWorkSystem()
  if network then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_GiveUp - \229\143\145\233\128\129\232\175\183\230\177\130, hunt_id:", hunt_id)
    network:ReqGiveUpHunt(hunt_id, nil)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_GiveUp - Network\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_SlotSpeedUp(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_SlotSpeedUp - \229\138\160\233\128\159\229\136\183\230\150\176\230\160\143\228\189\141")
  local board_id = tonumber(Param1[1])
  local column_index = tonumber(Param1[2])
  if not board_id or not column_index then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_SlotSpeedUp - board_id \229\146\140 column_index \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local network = self:GetNetWorkSystem()
  if network then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_SlotSpeedUp - \229\143\145\233\128\129\232\175\183\230\177\130, board_id:", board_id, "column_index:", column_index)
    network:ReqSlotSpeedUp(board_id, column_index, nil)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_SlotSpeedUp - Network\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_UnlockStage(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_UnlockStage - \232\167\163\233\148\129\233\152\182\230\174\181")
  local hunt_id = tonumber(Param1[1])
  local stage_id = tonumber(Param1[2])
  if not hunt_id or not stage_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_UnlockStage - hunt_id \229\146\140 stage_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local network = self:GetNetWorkSystem()
  if network then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_UnlockStage - \229\143\145\233\128\129\232\175\183\230\177\130, hunt_id:", hunt_id, "stage_id:", stage_id)
    network:ReqUnlockNode(hunt_id, stage_id, nil)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_UnlockStage - Network\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_CompleteNode(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_CompleteNode - \229\174\140\230\136\144\232\138\130\231\130\185\239\188\136\230\168\161\230\139\159\233\128\154\231\159\165\239\188\137")
  local hunt_id = tonumber(Param1[1])
  local node_id = tonumber(Param1[2])
  if not hunt_id or not node_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_CompleteNode - hunt_id \229\146\140 node_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local s_CSM_H_FakeData = require("Module/CommonSubModule/SubModule_Hunt/ModuleSystem/s_CSM_H_FakeData")
  local msg = s_CSM_H_FakeData.HuntNodeUpdateNtf_Complete(hunt_id, node_id)
  if msg then
    _SP.Logger.Log("[Hunt GM] GM_Hunt_CompleteNode - \230\168\161\230\139\159\232\138\130\231\130\185\229\174\140\230\136\144\233\128\154\231\159\165, hunt_id:", hunt_id, "node_id:", node_id)
    local HunterSys = self:GetSubModuleOtherSystem("MonsterHunter")
    msg.hunt_id = hunt_id
    HunterSys:OnHuntNodeUpdateNtf(msg)
  else
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_CompleteNode - \231\148\159\230\136\144\233\128\154\231\159\165\230\149\176\230\141\174\229\164\177\232\180\165")
  end
end

function s_CSM_H_GMCommands:GM_Hunt_QuickComplete(Param1)
  _SP.Logger.Log("[Hunt GM] GM_Hunt_QuickComplete - \229\191\171\233\128\159\229\174\140\230\136\144\233\128\154\231\188\137\228\187\164")
  local hunt_id = tonumber(Param1[1])
  if not hunt_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_QuickComplete - hunt_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  local p_hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, hunt_id)
  if not p_hunt_cfg then
    _SP.Logger.LogCfgError("P_HuntTable", hunt_id, nil, "[Hunt GM] GM_Hunt_QuickComplete - \230\156\170\230\137\190\229\136\176 hunt_id=%s \231\154\132\233\133\141\231\189\174", tostring(hunt_id))
    return
  end
  _SP.Logger.Log("[Hunt GM] GM_Hunt_QuickComplete - \229\188\128\229\167\139\229\174\140\230\136\144\233\128\154\231\188\137\228\187\164, hunt_id:", hunt_id)
  for _, stage_id in ipairs(p_hunt_cfg.StageIDList) do
    local p_hunt_stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, stage_id)
    if p_hunt_stage_cfg and p_hunt_stage_cfg.NodeIDList then
      _SP.Logger.Log("[Hunt GM] GM_Hunt_QuickComplete - \229\164\132\231\144\134\233\152\182\230\174\181, stage_id:", stage_id, "\232\138\130\231\130\185\230\149\176\233\135\143:", #p_hunt_stage_cfg.NodeIDList)
      for _, node_id in ipairs(p_hunt_stage_cfg.NodeIDList) do
        local network = self:GetNetWorkSystem()
        if network then
          _SP.Logger.Log("[Hunt GM] GM_Hunt_QuickComplete - \232\167\163\233\148\129\229\185\182\229\174\140\230\136\144\232\138\130\231\130\185, node_id:", node_id)
          network:ReqUnlockNode(hunt_id, node_id, nil)
        end
      end
    end
  end
  _SP.Logger.Log("[Hunt GM] GM_Hunt_QuickComplete - \229\191\171\233\128\159\229\174\140\230\136\144\230\181\129\231\168\139\231\187\147\230\157\159")
end

function s_CSM_H_GMCommands:GM_Hunt_PrintConfig(Param1)
  local hunt_id = tonumber(Param1[1])
  if not hunt_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintConfig - hunt_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  _SP.Logger.Log("[Hunt GM] ========== \233\128\154\231\188\137\228\187\164\233\133\141\231\189\174\228\191\161\230\129\175 ==========")
  local p_hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, hunt_id)
  if p_hunt_cfg then
    _SP.Logger.Log("[Hunt GM] HuntID:", hunt_id)
    _SP.Logger.Log("[Hunt GM] Type:", p_hunt_cfg.Type)
    _SP.Logger.Log("[Hunt GM] BossNodeStageID(StageIDList\233\147\190\229\176\190):", HuntStageUtil.GetBossNodeStageID(p_hunt_cfg))
    _SP.Logger.Log("[Hunt GM] StageIDList:", table.concat(p_hunt_cfg.StageIDList or {}, ", "))
    for idx, stage_id in ipairs(p_hunt_cfg.StageIDList or {}) do
      _SP.Logger.Log("[Hunt GM] --- Stage", idx, "ID:", stage_id)
      local p_stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, stage_id)
      if p_stage_cfg then
        _SP.Logger.Log("[Hunt GM]     NodeIDList:", table.concat(p_stage_cfg.NodeIDList or {}, ", "))
      end
    end
  else
    _SP.Logger.LogCfgError("P_HuntTable", hunt_id, nil, "[Hunt GM] GM_Hunt_PrintConfig - \230\156\170\230\137\190\229\136\176\233\133\141\231\189\174")
  end
  local c_hunt_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, hunt_id)
  if c_hunt_ui_cfg then
    _SP.Logger.Log("[Hunt GM] UI\233\133\141\231\189\174 - StageList:", table.concat(c_hunt_ui_cfg.StageList or {}, ", "))
    _SP.Logger.Log("[Hunt GM] UI\233\133\141\231\189\174 - BosMonsterInstanceID:", c_hunt_ui_cfg.BosMonsterInstanceID or 0)
    _SP.Logger.Log("[Hunt GM] UI\233\133\141\231\189\174 - FollowGroupID:", c_hunt_ui_cfg.FollowGroupID)
    _SP.Logger.Log("[Hunt GM] UI\233\133\141\231\189\174 - EffectGroupID:", c_hunt_ui_cfg.EffectGroupID)
  end
  _SP.Logger.Log("[Hunt GM] ========================================")
end

function s_CSM_H_GMCommands:GM_Hunt_PrintCurrentHunt(Param1)
  _SP.Logger.Log("[Hunt GM] ========== \229\189\147\229\137\141\233\128\154\231\188\137\228\187\164\232\175\166\231\187\134\228\191\161\230\129\175 ==========")
  local HunterSys = self:GetSubModuleOtherSystem("MonsterHunter")
  if not HunterSys then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintCurrentHunt - MonsterHunter\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
    return
  end
  local hunt_id = Param1 and tonumber(Param1[1])
  if hunt_id then
    local hunt_obj = HunterSys:_GetHuntObject(hunt_id)
    if hunt_obj then
      _SP.Logger.Log("[Hunt GM] ---------- \233\128\154\231\188\137\228\187\164 ID:", hunt_id, "----------")
      _SP.Logger.Log("[Hunt GM] \231\138\182\230\128\129:", hunt_obj:GetStatus())
      _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\233\152\182\230\174\181ID:", hunt_obj:GetStageID())
      _SP.Logger.Log("[Hunt GM] \230\152\175\229\144\166\229\183\178\229\174\140\230\136\144:", hunt_obj:IsCompleted())
      _SP.Logger.Log("[Hunt GM] \230\152\175\229\144\166\230\173\163\229\156\168\232\191\155\232\161\140:", hunt_obj:IsAccepted())
      _SP.Logger.Log("[Hunt GM] \230\152\175\229\144\166\229\190\133\230\142\165\229\143\150:", hunt_obj:IsPending())
      _SP.Logger.Log("[Hunt GM] \229\145\138\231\164\186\230\157\191ID:", hunt_obj:GetBoardID())
      local nodes = hunt_obj:GetAllNodes()
      _SP.Logger.Log("[Hunt GM] \232\138\130\231\130\185\230\128\187\230\149\176:", hunt_obj:GetNodeCount())
      for node_id, node in pairs(nodes) do
        _SP.Logger.Log("[Hunt GM]   \232\138\130\231\130\185 ID:", node_id, "\231\138\182\230\128\129:", node.status, "(0=\230\151\160\230\149\136, 1=\229\183\178\233\148\129\229\174\154, 2=\229\183\178\232\167\163\233\148\129, 3=\229\183\178\229\174\140\230\136\144)")
      end
      local completed = hunt_obj:GetAllCompletedNodes()
      _SP.Logger.Log("[Hunt GM] \229\183\178\229\174\140\230\136\144\232\138\130\231\130\185\230\149\176:", #completed)
      for i, node_id in ipairs(completed) do
        _SP.Logger.Log("[Hunt GM]   \229\183\178\229\174\140\230\136\144\232\138\130\231\130\185[" .. i .. "]:", node_id)
      end
    else
      _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintCurrentHunt - \230\156\170\230\137\190\229\136\176\233\128\154\231\188\137\228\187\164:", hunt_id)
    end
  else
    local all_hunts = HunterSys._hunt_target_list
    local count = 0
    for id, hunt_obj in pairs(all_hunts) do
      count = count + 1
      _SP.Logger.Log("[Hunt GM] ---------- \233\128\154\231\188\137\228\187\164 #" .. count .. " ID:", id, "----------")
      _SP.Logger.Log("[Hunt GM] \231\138\182\230\128\129:", hunt_obj:GetStatus(), "(0=\230\151\160\230\149\136, 1=\229\183\178\230\142\165\229\143\150, 2=\229\190\133\230\142\165\229\143\150, 3=\229\183\178\229\174\140\230\136\144)")
      _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\233\152\182\230\174\181ID:", hunt_obj:GetStageID())
      _SP.Logger.Log("[Hunt GM] \232\138\130\231\130\185\230\128\187\230\149\176:", hunt_obj:GetNodeCount())
      _SP.Logger.Log("[Hunt GM] \229\183\178\229\174\140\230\136\144\232\138\130\231\130\185\230\149\176:", #hunt_obj:GetAllCompletedNodes())
      _SP.Logger.Log("[Hunt GM] \229\145\138\231\164\186\230\157\191ID:", hunt_obj:GetBoardID())
    end
    if 0 == count then
      _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\230\178\161\230\156\137\228\187\187\228\189\149\233\128\154\231\188\137\228\187\164")
    end
    _SP.Logger.Log("[Hunt GM] ---------- \229\189\147\229\137\141\230\191\128\230\180\187 ----------")
    _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\230\191\128\230\180\187\233\128\154\231\188\137\228\187\164ID:", HunterSys._current_hunt_id or 0)
  end
  _SP.Logger.Log("[Hunt GM] ========================================")
end

function s_CSM_H_GMCommands:GM_Hunt_PrintCurrentBoard(Param1)
  _SP.Logger.Log("[Hunt GM] ========== \229\189\147\229\137\141\229\145\138\231\164\186\230\157\191\232\175\166\231\187\134\228\191\161\230\129\175 ==========")
  local HunterSys = self:GetSubModuleOtherSystem("MonsterHunter")
  if not HunterSys then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintCurrentBoard - MonsterHunter\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
    return
  end
  local board_id = Param1 and tonumber(Param1[1])
  if board_id then
    local board_obj = HunterSys._hunt_target_on_board[board_id]
    if board_obj then
      _SP.Logger.Log("[Hunt GM] ---------- \229\145\138\231\164\186\230\157\191 ID:", board_id, "----------")
      _SP.Logger.Log("[Hunt GM] \229\145\138\231\164\186\230\157\191ID:", board_obj:GetBoardID())
      _SP.Logger.Log("[Hunt GM] \228\187\138\230\151\165\229\183\178\228\189\191\231\148\168\229\138\160\233\128\159\230\172\161\230\149\176:", board_obj:GetSpeedUpCount())
      _SP.Logger.Log("[Hunt GM] \230\128\187\230\160\143\228\189\141\230\149\176:", board_obj:GetSlotCount())
      _SP.Logger.Log("[Hunt GM] \229\143\175\230\142\165\229\143\150\230\160\143\228\189\141\230\149\176:", board_obj:GetAvailableSlotCount())
      local slots = board_obj:GetSlotList()
      _SP.Logger.Log("[Hunt GM] \230\160\143\228\189\141\232\175\166\230\131\133:")
      for i, slot in ipairs(slots) do
        _SP.Logger.Log("[Hunt GM]   \230\160\143\228\189\141[" .. i .. "]:")
        _SP.Logger.Log("[Hunt GM]     \230\160\143\228\189\141\231\180\162\229\188\149:", slot.column_index)
        _SP.Logger.Log("[Hunt GM]     \233\128\154\231\188\137\228\187\164ID:", slot.hunt_id)
        _SP.Logger.Log("[Hunt GM]     \231\138\182\230\128\129:", slot.status, "(0=\230\151\160\230\149\136, 1=\229\143\175\230\142\165\229\143\150, 2=\229\183\178\230\142\165\229\143\150, 3=\231\173\137\229\190\133\229\136\183\230\150\176, 4=\231\169\186)")
        _SP.Logger.Log("[Hunt GM]     \229\136\183\230\150\176\230\151\182\233\151\180\230\136\179:", slot.refresh_time)
        local remaining = board_obj:GetSlotRemainingTime(slot.column_index, os.time())
        if remaining > 0 then
          _SP.Logger.Log("[Hunt GM]     \229\137\169\228\189\153\229\136\183\230\150\176\230\151\182\233\151\180:", remaining, "\231\167\146")
        end
      end
    else
      _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintCurrentBoard - \230\156\170\230\137\190\229\136\176\229\145\138\231\164\186\230\157\191:", board_id)
    end
  else
    local all_boards = HunterSys._hunt_target_on_board
    local count = 0
    for id, board_obj in pairs(all_boards) do
      count = count + 1
      _SP.Logger.Log("[Hunt GM] ---------- \229\145\138\231\164\186\230\157\191 #" .. count .. " ID:", id, "----------")
      _SP.Logger.Log("[Hunt GM] \228\187\138\230\151\165\229\183\178\228\189\191\231\148\168\229\138\160\233\128\159\230\172\161\230\149\176:", board_obj:GetSpeedUpCount())
      _SP.Logger.Log("[Hunt GM] \230\128\187\230\160\143\228\189\141\230\149\176:", board_obj:GetSlotCount())
      _SP.Logger.Log("[Hunt GM] \229\143\175\230\142\165\229\143\150\230\160\143\228\189\141\230\149\176:", board_obj:GetAvailableSlotCount())
      local slots = board_obj:GetSlotList()
      for i, slot in ipairs(slots) do
        _SP.Logger.Log("[Hunt GM]   \230\160\143\228\189\141[" .. slot.column_index .. "]: hunt_id=" .. slot.hunt_id .. ", status=" .. slot.status)
      end
    end
    if 0 == count then
      _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\230\178\161\230\156\137\228\187\187\228\189\149\229\145\138\231\164\186\230\157\191\230\149\176\230\141\174")
    end
  end
  _SP.Logger.Log("[Hunt GM] ========================================")
end

function s_CSM_H_GMCommands:GM_Hunt_PrintNodeInfo(Param1)
  local node_id = tonumber(Param1[1])
  if not node_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintNodeInfo - node_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  _SP.Logger.Log("[Hunt GM] ========== \232\138\130\231\130\185\232\175\166\231\187\134\228\191\161\230\129\175 ==========")
  local node_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable, node_id)
  if node_cfg then
    _SP.Logger.Log("[Hunt GM] NodeID:", node_id)
    _SP.Logger.Log("[Hunt GM] \230\137\128\229\177\158HuntID:", node_cfg.HuntID)
    _SP.Logger.Log("[Hunt GM] \230\143\144\228\190\155\232\191\155\229\186\166\231\153\190\229\136\134\230\175\148:", node_cfg.Percent)
    _SP.Logger.Log("[Hunt GM] \229\133\179\232\129\148POI\228\187\187\229\138\161ID:", node_cfg.POITaskID or "\230\151\160")
    _SP.Logger.Log("[Hunt GM] \228\187\187\229\138\161\231\177\187\229\158\139:", node_cfg.TaskType or "\230\151\160")
    _SP.Logger.Log("[Hunt GM] \228\187\187\229\138\161ID:", node_cfg.TaskID or "\230\151\160")
    local clue_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, node_id)
    if clue_ui_cfg then
      _SP.Logger.Log("[Hunt GM] --- \231\186\191\231\180\162UI\233\133\141\231\189\174 ---")
      _SP.Logger.Log("[Hunt GM] \231\186\191\231\180\162\229\144\141\231\167\176ID:", clue_ui_cfg.CardNameID or "\230\151\160")
      _SP.Logger.Log("[Hunt GM] \229\174\140\230\136\144\229\144\142\231\167\187\233\153\164\230\149\136\230\158\156ID:", clue_ui_cfg.DisableEffectID or "\230\151\160")
      _SP.Logger.Log("[Hunt GM] \229\174\140\230\136\144\229\144\142\231\167\187\233\153\164\232\183\159\233\154\143\230\128\170ID:", clue_ui_cfg.DisableFollow or "\230\151\160")
    end
  else
    _SP.Logger.LogCfgError("P_HuntNodeTable", node_id, nil, "[Hunt GM] GM_Hunt_PrintNodeInfo - \230\156\170\230\137\190\229\136\176\232\138\130\231\130\185\233\133\141\231\189\174")
  end
  _SP.Logger.Log("[Hunt GM] ========================================")
end

function s_CSM_H_GMCommands:GM_Hunt_PrintStageProgress(Param1)
  local hunt_id = tonumber(Param1[1])
  if not hunt_id then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintStageProgress - hunt_id \229\191\133\233\161\187\230\152\175\230\149\176\229\173\151")
    return
  end
  _SP.Logger.Log("[Hunt GM] ========== \233\152\182\230\174\181\232\191\155\229\186\166\232\175\166\230\131\133 ==========")
  local HunterSys = self:GetSubModuleOtherSystem("MonsterHunter")
  if not HunterSys then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintStageProgress - MonsterHunter\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
    return
  end
  local hunt_obj = HunterSys:_GetHuntObject(hunt_id)
  if not hunt_obj then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintStageProgress - \230\156\170\230\137\190\229\136\176\233\128\154\231\188\137\228\187\164:", hunt_id)
    return
  end
  local current_index, total_stages, stage_percent, stage_id = hunt_obj:GetStageProgress()
  _SP.Logger.Log("[Hunt GM] HuntID:", hunt_id)
  _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\233\152\182\230\174\181:", current_index, "/", total_stages)
  _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\233\152\182\230\174\181ID:", stage_id)
  _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\233\152\182\230\174\181\229\174\140\230\136\144\229\186\166:", stage_percent, "%")
  local stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, stage_id)
  if stage_cfg then
    _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\233\152\182\230\174\181\230\137\128\233\156\128\232\191\155\229\186\166:", stage_cfg.Percent, "%")
    _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\233\152\182\230\174\181\232\138\130\231\130\185\229\136\151\232\161\168:")
    for idx, node_id in ipairs(stage_cfg.NodeIDList or {}) do
      local node = hunt_obj:GetNode(node_id)
      local status_text = "\230\156\170\231\159\165"
      if node then
        if 1 == node.status then
          status_text = "\229\183\178\233\148\129\229\174\154"
        elseif 2 == node.status then
          status_text = "\229\183\178\232\167\163\233\148\129"
        elseif 3 == node.status then
          status_text = "\229\183\178\229\174\140\230\136\144"
        end
      end
      local node_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable, node_id)
      local percent_text = node_cfg and node_cfg.Percent or "?"
      _SP.Logger.Log(string.format("[Hunt GM]   [%d] NodeID=%d, \231\138\182\230\128\129=%s, \232\191\155\229\186\166\232\180\161\231\140\174=%s%%", idx, node_id, status_text, percent_text))
    end
  end
  _SP.Logger.Log("[Hunt GM] ========================================")
end

function s_CSM_H_GMCommands:GM_Hunt_PrintBattlefieldStatus(Param1)
  _SP.Logger.Log("[Hunt GM] ========== \230\136\152\229\156\186\232\163\133\233\165\176\229\153\168\231\138\182\230\128\129 ==========")
  local BFDecorator = self:GetSubModuleOtherSystem("BattleFieldDecorator")
  if not BFDecorator then
    _SP.Logger.LogError("[Hunt GM] GM_Hunt_PrintBattlefieldStatus - BattleFieldDecorator\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
    return
  end
  local battlefield_id = Param1 and tonumber(Param1[1])
  if battlefield_id then
    _SP.Logger.Log("[Hunt GM] BattlefieldID:", battlefield_id)
    local affixes = BFDecorator:GetAffixesForBattleField(battlefield_id)
    local affix_count = 0
    for effect_id, affix_list in pairs(affixes) do
      affix_count = affix_count + 1
      _SP.Logger.Log(string.format("[Hunt GM]   \232\175\141\231\188\128\231\187\132[%d] EffectID=%d, \232\175\141\231\188\128\229\136\151\232\161\168=[%s]", affix_count, effect_id, table.concat(affix_list or {}, ",")))
    end
    if 0 == affix_count then
      _SP.Logger.Log("[Hunt GM]   \229\189\147\229\137\141\230\151\160\232\175\141\231\188\128")
    end
    local followers = BFDecorator:GetFollowersForBattleField(battlefield_id)
    local follower_count = 0
    for follower_id, position_tags in pairs(followers) do
      follower_count = follower_count + 1
      _SP.Logger.Log("[Hunt GM]   \232\183\159\233\154\143\230\128\170[" .. follower_count .. "] FollowerID=" .. follower_id)
      for idx, pos_tag in ipairs(position_tags or {}) do
        if pos_tag and 2 == #pos_tag then
          _SP.Logger.Log(string.format("[Hunt GM]     \228\189\141\231\189\174[%d]: PositionTag=%s, MonsterID=%s", idx, pos_tag[1], pos_tag[2]))
        end
      end
    end
    if 0 == follower_count then
      _SP.Logger.Log("[Hunt GM]   \229\189\147\229\137\141\230\151\160\232\183\159\233\154\143\230\128\170")
    end
  else
    local affix_cache = BFDecorator._hunt_target_affix_cache
    local bf_count = 0
    for bf_id, affixes in pairs(affix_cache) do
      bf_count = bf_count + 1
      _SP.Logger.Log("[Hunt GM] ---------- BattlefieldID:", bf_id, "----------")
      local affix_count = 0
      for effect_id, affix_list in pairs(affixes) do
        affix_count = affix_count + 1
      end
      _SP.Logger.Log("[Hunt GM]   \232\175\141\231\188\128\231\187\132\230\149\176\233\135\143:", affix_count)
      local followers = BFDecorator:GetFollowersForBattleField(bf_id)
      local follower_count = 0
      for _ in pairs(followers) do
        follower_count = follower_count + 1
      end
      _SP.Logger.Log("[Hunt GM]   \232\183\159\233\154\143\230\128\170\230\149\176\233\135\143:", follower_count)
    end
    if 0 == bf_count then
      _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\230\178\161\230\156\137\228\187\187\228\189\149\230\136\152\229\156\186\232\163\133\233\165\176\230\149\176\230\141\174")
    end
  end
  _SP.Logger.Log("[Hunt GM] ========================================")
end

function s_CSM_H_GMCommands:GM_Hunt_PrintSystemSnapshot()
  _SP.Logger.Log("[Hunt GM] ========================================")
  _SP.Logger.Log("[Hunt GM]       \233\128\154\231\188\137\228\187\164\231\179\187\231\187\159\231\138\182\230\128\129\229\191\171\231\133\167")
  _SP.Logger.Log("[Hunt GM] ========================================")
  local HunterSys = self:GetSubModuleOtherSystem("MonsterHunter")
  if not HunterSys then
    _SP.Logger.LogError("[Hunt GM] MonsterHunter\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
    return
  end
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] ===== \231\179\187\231\187\159\230\166\130\232\167\136 =====")
  _SP.Logger.Log("[Hunt GM] \229\189\147\229\137\141\230\191\128\230\180\187\233\128\154\231\188\137\228\187\164ID:", HunterSys._current_hunt_id or 0)
  local hunt_count = 0
  for _ in pairs(HunterSys._hunt_target_list) do
    hunt_count = hunt_count + 1
  end
  _SP.Logger.Log("[Hunt GM] \229\183\178\230\142\165\229\143\150\233\128\154\231\188\137\228\187\164\230\149\176\233\135\143:", hunt_count)
  local board_count = 0
  for _ in pairs(HunterSys._hunt_target_on_board) do
    board_count = board_count + 1
  end
  _SP.Logger.Log("[Hunt GM] \229\183\178\229\138\160\232\189\189\229\145\138\231\164\186\230\157\191\230\149\176\233\135\143:", board_count)
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] ===== \233\128\154\231\188\137\228\187\164\229\136\151\232\161\168 =====")
  local idx = 0
  for hunt_id, hunt_obj in pairs(HunterSys._hunt_target_list) do
    idx = idx + 1
    local status_text = "\230\156\170\231\159\165"
    local status = hunt_obj:GetStatus()
    if 1 == status then
      status_text = "\229\183\178\230\142\165\229\143\150"
    elseif 2 == status then
      status_text = "\229\190\133\230\142\165\229\143\150"
    elseif 3 == status then
      status_text = "\229\183\178\229\174\140\230\136\144"
    end
    local is_active = hunt_id == HunterSys._current_hunt_id and "\226\152\133\230\191\128\230\180\187" or ""
    local progress = string.format("%d/%d", hunt_obj:GetCompletedNodeCount(), hunt_obj:GetNodeCount())
    _SP.Logger.Log(string.format("[Hunt GM]   [%d] ID=%d, \231\138\182\230\128\129=%s%s, \232\191\155\229\186\166=%s, \233\152\182\230\174\181=%d", idx, hunt_id, status_text, is_active, progress, hunt_obj:GetStageID()))
  end
  if 0 == hunt_count then
    _SP.Logger.Log("[Hunt GM]   \239\188\136\230\151\160\239\188\137")
  end
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] ===== \229\145\138\231\164\186\230\157\191\229\136\151\232\161\168 =====")
  idx = 0
  for board_id, board_obj in pairs(HunterSys._hunt_target_on_board) do
    idx = idx + 1
    _SP.Logger.Log(string.format("[Hunt GM]   [%d] ID=%d, \230\128\187\230\160\143\228\189\141=%d, \229\143\175\230\142\165\229\143\150=%d, \229\138\160\233\128\159\230\172\161\230\149\176=%d", idx, board_id, board_obj:GetSlotCount(), board_obj:GetAvailableSlotCount(), board_obj:GetSpeedUpCount()))
  end
  if 0 == board_count then
    _SP.Logger.Log("[Hunt GM]   \239\188\136\230\151\160\239\188\137")
  end
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] ===== \230\136\152\229\156\186\232\163\133\233\165\176\229\153\168 =====")
  local BFDecorator = self:GetSubModuleOtherSystem("BattleFieldDecorator")
  if BFDecorator then
    local bf_count = 0
    for bf_id, _ in pairs(BFDecorator._hunt_target_affix_cache) do
      bf_count = bf_count + 1
      local affix_cnt = 0
      for _ in pairs(BFDecorator:GetAffixesForBattleField(bf_id)) do
        affix_cnt = affix_cnt + 1
      end
      local follower_cnt = 0
      for _ in pairs(BFDecorator:GetFollowersForBattleField(bf_id)) do
        follower_cnt = follower_cnt + 1
      end
      _SP.Logger.Log(string.format("[Hunt GM]   [%d] BattlefieldID=%d, \232\175\141\231\188\128\231\187\132=%d, \232\183\159\233\154\143\230\128\170=%d", bf_count, bf_id, affix_cnt, follower_cnt))
    end
    if 0 == bf_count then
      _SP.Logger.Log("[Hunt GM]   \239\188\136\230\151\160\230\180\187\229\138\168\230\136\152\229\156\186\239\188\137")
    end
  else
    _SP.Logger.Log("[Hunt GM]   BattleFieldDecorator\231\179\187\231\187\159\230\156\170\230\137\190\229\136\176")
  end
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] ========================================")
end

function s_CSM_H_GMCommands:GM_Hunt_Help()
  _SP.Logger.Log("[Hunt GM] ========================================")
  _SP.Logger.Log("[Hunt GM]      \233\128\154\231\188\137\228\187\164\231\179\187\231\187\159GM\229\145\189\228\187\164\229\184\174\229\138\169")
  _SP.Logger.Log("[Hunt GM] ========================================")
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] === \229\159\186\231\161\128\230\147\141\228\189\156\229\145\189\228\187\164 ===")
  _SP.Logger.Log("[Hunt GM] 1. GM_Hunt_QueryBoard - \230\159\165\232\175\162\229\145\138\231\164\186\230\157\191")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: board_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 2. GM_Hunt_QueryBook - \230\159\165\232\175\162\228\190\166\230\142\162\230\137\139\229\134\140")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: \230\151\160")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 3. GM_Hunt_Accept - \230\142\165\229\143\150\233\128\154\231\188\137\228\187\164")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: hunt_id [accept_type] [board_id]")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 4. GM_Hunt_Activate - \230\191\128\230\180\187\233\128\154\231\188\137\228\187\164")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: hunt_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 5. GM_Hunt_GiveUp - \230\148\190\229\188\131\233\128\154\231\188\137\228\187\164")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: hunt_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 6. GM_Hunt_UnlockStage - \232\167\163\233\148\129\233\152\182\230\174\181")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: hunt_id stage_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 7. GM_Hunt_CompleteNode - \229\174\140\230\136\144\232\138\130\231\130\185")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: hunt_id node_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 8. GM_Hunt_QuickComplete - \229\191\171\233\128\159\229\174\140\230\136\144\233\128\154\231\188\137\228\187\164")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: hunt_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 9. GM_Hunt_SlotSpeedUp - \229\138\160\233\128\159\229\136\183\230\150\176\230\160\143\228\189\141")
  _SP.Logger.Log("[Hunt GM]    \229\143\130\230\149\176: board_id column_index")
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] === \231\138\182\230\128\129\230\159\165\232\175\162\229\145\189\228\187\164 ===")
  _SP.Logger.Log("[Hunt GM] 10. GM_Hunt_PrintConfig - \230\137\147\229\141\176\233\133\141\231\189\174\228\191\161\230\129\175")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: hunt_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 11. GM_Hunt_PrintCurrentHunt - \230\137\147\229\141\176\233\128\154\231\188\137\228\187\164\232\175\166\230\131\133")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: [hunt_id] (\229\143\175\233\128\137)")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 12. GM_Hunt_PrintCurrentBoard - \230\137\147\229\141\176\229\145\138\231\164\186\230\157\191\232\175\166\230\131\133")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: [board_id] (\229\143\175\233\128\137)")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 13. GM_Hunt_PrintNodeInfo - \230\137\147\229\141\176\232\138\130\231\130\185\228\191\161\230\129\175")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: node_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 14. GM_Hunt_PrintStageProgress - \230\137\147\229\141\176\233\152\182\230\174\181\232\191\155\229\186\166")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: hunt_id")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 15. GM_Hunt_PrintBattlefieldStatus - \230\137\147\229\141\176\230\136\152\229\156\186\231\138\182\230\128\129")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: [battlefield_id] (\229\143\175\233\128\137)")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 16. GM_Hunt_PrintSystemSnapshot - \230\137\147\229\141\176\231\179\187\231\187\159\229\191\171\231\133\167")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: \230\151\160")
  _SP.Logger.Log("[Hunt GM]")
  _SP.Logger.Log("[Hunt GM] 17. GM_Hunt_Help - \230\152\190\231\164\186\230\173\164\229\184\174\229\138\169")
  _SP.Logger.Log("[Hunt GM]     \229\143\130\230\149\176: \230\151\160")
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] === \228\189\191\231\148\168\231\164\186\228\190\139 ===")
  _SP.Logger.Log("[Hunt GM] lua.do _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt.SubSystems.GMCommands:GM_Hunt_Help()")
  _SP.Logger.Log("[Hunt GM] lua.do _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt.SubSystems.GMCommands:GM_Hunt_PrintSystemSnapshot()")
  _SP.Logger.Log("[Hunt GM] lua.do _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt.SubSystems.GMCommands:GM_Hunt_Accept({\\\"1001\\\", \\\"1\\\", \\\"1\\\"})")
  _SP.Logger.Log("")
  _SP.Logger.Log("[Hunt GM] ========================================")
end

return s_CSM_H_GMCommands
