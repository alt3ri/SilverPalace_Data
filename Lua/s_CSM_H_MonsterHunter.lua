local s_CSM_H_MonsterHunter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_H_MonsterHunter:OnConstruct()
  self._hunt_target_list = {}
  self._current_hunt_id = 0
  self._hunt_target_on_board = {}
  self:_RegistNetHandlers()
  self._event_handle_hunt_accepted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._event_handle_onboard_refreshed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._event_handle_clue_status_updated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._event_handle_hunt_target_status_changed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NetWork = self:GetSubModuleOtherSystem("Network")
  self.SubmoduleConfig = self.ParentSubModule.SubModuleConfig
  self.CurSettlementInfo = nil
  self.EnemyInfoGroupMap = {}
  self:InitHuntEnemyInfo()
end

function s_CSM_H_MonsterHunter:OnInitializeNetworkData(WaitingList)
  if not self.NetWork then
    return
  end
  self._battlefield_decorator = self:GetSubModuleOtherSystem("BattleFieldDecorator")
  self.NetDataWaitingHandle = self.NetWork:ReqHuntBookData(WaitingList)
end

function s_CSM_H_MonsterHunter:OnInitialize()
  self.BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
end

function s_CSM_H_MonsterHunter:EndWaitingHandle()
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
    self.NetDataWaitingHandle = nil
  end
end

function s_CSM_H_MonsterHunter:OnUnInitialize()
  self:_UnRegistNetHandlers()
  self._event_handle_hunt_accepted:RemoveAll()
  self._event_handle_onboard_refreshed:RemoveAll()
  self._event_handle_clue_status_updated:RemoveAll()
  self._event_handle_hunt_target_status_changed:RemoveAll()
end

function s_CSM_H_MonsterHunter:_RegistOnHuntTargetAcceptedEvent(luaobject, callback, ...)
  return self._event_handle_hunt_accepted:Register(luaobject, callback, ...)
end

function s_CSM_H_MonsterHunter:_UnRegistOnHuntTargetAcceptedEvent(bindid)
  self._event_handle_hunt_accepted:UnRegister(bindid)
end

function s_CSM_H_MonsterHunter:_RegistOnBoardRefreshedEvent(luaobject, callback, ...)
  return self._event_handle_onboard_refreshed:Register(luaobject, callback, ...)
end

function s_CSM_H_MonsterHunter:_UnRegistOnBoardRefreshedEvent(bindid)
  self._event_handle_onboard_refreshed:UnRegister(bindid)
end

function s_CSM_H_MonsterHunter:_RegistClueStatusUpdatedEvent(luaobject, callback, ...)
  return self._event_handle_clue_status_updated:Register(luaobject, callback, ...)
end

function s_CSM_H_MonsterHunter:_UnRegistClueStatusUpdatedEvent(bindid)
  self._event_handle_clue_status_updated:UnRegister(bindid)
end

function s_CSM_H_MonsterHunter:_RegistHuntTargetStatusChangedEvent(luaobject, callback, ...)
  return self._event_handle_hunt_target_status_changed:Register(luaobject, callback, ...)
end

function s_CSM_H_MonsterHunter:_UnRegistHuntTargetStatusChangedEvent(bindid)
  self._event_handle_hunt_target_status_changed:UnRegister(bindid)
end

function s_CSM_H_MonsterHunter:_RegistNetHandlers()
  self.NetHuntBoardQueryRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_BOARD_QUERY_RSP.cmd, self, self.OnHuntBoardQueryRsp)
  self.NetHuntBookQueryRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_BOOK_QUERY_RSP.cmd, self, self.OnHuntBookQueryRsp)
  self.NetHuntAcceptRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_ACCEPT_RSP.cmd, self, self.OnHuntAcceptRsp)
  self.NetHuntActivateRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_ACTIVATE_RSP.cmd, self, self.OnHuntActivateRsp)
  self.NetHuntGiveUpRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_GIVEUP_RSP.cmd, self, self.OnHuntGiveUpRsp)
  self.NetHuntSlotSpeedUpRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_BOARD_COLUMN_SPEEDUP_RSP.cmd, self, self.OnHuntSlotSpeedUpRsp)
  self.NetHuntUnlockStageRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_UNLOCK_STAGE_RSP.cmd, self, self.OnHuntUnlockStageRsp)
  self.NetHuntBoardColumnUpdateNtfEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_BOARD_COLUMN_UPDATE_NTF.cmd, self, self.OnHuntBoardColumnUpdateNtf)
  self.NetHuntEntryUpdateNtfEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_ENTRY_UPDATE_NTF.cmd, self, self.OnHuntEntryUpdateNtf)
  self.NetHuntNodeUpdateNtfEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_NODE_UPDATE_NTF.cmd, self, self.OnHuntNodeUpdateNtf)
  self.NetHuntAcceptNtfEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HUNT_ACCEPT_NTF.cmd, self, self.OnHuntAcceptNtf)
end

function s_CSM_H_MonsterHunter:_UnRegistNetHandlers()
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntBoardQueryRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntBookQueryRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntAcceptRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntActivateRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntGiveUpRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntSlotSpeedUpRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntUnlockStageRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntBoardColumnUpdateNtfEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntEntryUpdateNtfEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntNodeUpdateNtfEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetHuntAcceptNtfEventID)
end

function s_CSM_H_MonsterHunter:_GetHuntObject(hunt_id)
  return self._hunt_target_list[hunt_id]
end

function s_CSM_H_MonsterHunter:_GetCurrentHuntID()
  return self._current_hunt_id
end

function s_CSM_H_MonsterHunter:_GetCurrentHuntObject()
  if 0 == self._current_hunt_id then
    return nil
  end
  return self._hunt_target_list[self._current_hunt_id]
end

function s_CSM_H_MonsterHunter:_GetAllHuntObjects()
  return self._hunt_target_list
end

function s_CSM_H_MonsterHunter:_GetBoardObject(board_id)
  return self._hunt_target_on_board[board_id]
end

function s_CSM_H_MonsterHunter:_GetAllBoardObjects()
  return self._hunt_target_on_board
end

function s_CSM_H_MonsterHunter:_OnAcceptNewHunt(pak)
  if not self._hunt_target_list[pak.hunt_id] then
    local hunt_target = self.SubmoduleConfig.HuntTarget.New(pak.entry)
    self._hunt_target_list[pak.hunt_id] = hunt_target
  end
  self:OnHuntCurrentIdChanged(pak.cur_hunt_id)
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule then
    local BottomPopupSystem = BottomPopupModule:GetSubModuleSystem("BottomPopup")
    local Info = {
      TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.GetHuntTask,
      Data = {
        HuntID = pak.hunt_id
      }
    }
    BottomPopupSystem:PushNewTip(Info)
  end
end

function s_CSM_H_MonsterHunter:IsAcceptedHunt(hunt_id)
  return self._hunt_target_list[hunt_id] ~= nil
end

function s_CSM_H_MonsterHunter:OnHuntBoardQueryRsp(pak)
  if 0 ~= pak.result then
    _SP.Logger.LogError("[Hunt] OnHuntBoardQueryRsp - \232\175\183\230\177\130\229\164\177\232\180\165, result: %s", pak.result)
    return
  end
  if pak.board then
    self._hunt_target_on_board[pak.board.board_id] = self.SubmoduleConfig.HuntTargetOnBoard.New(pak.board)
    self._event_handle_onboard_refreshed:Broadcast(pak.board.board_id, self._hunt_target_on_board[pak.board.board_id])
  end
end

function s_CSM_H_MonsterHunter:OnHuntBookQueryRsp(pak)
  self:EndWaitingHandle()
  if 0 ~= pak.result then
    _SP.Logger.LogError("[Hunt] OnHuntBookQueryRsp - \232\175\183\230\177\130\229\164\177\232\180\165, result: %s", pak.result)
    return
  end
  if pak.book then
    if pak.book.hunt_entries then
      for i, entry in ipairs(pak.book.hunt_entries) do
        if not self._hunt_target_list[entry.hunt_id] then
          self._hunt_target_list[entry.hunt_id] = self.SubmoduleConfig.HuntTarget.New(entry)
        end
      end
    end
    self:OnHuntCurrentIdChanged(pak.book.cur_hunt_id)
  end
end

function s_CSM_H_MonsterHunter:OnHuntAcceptRsp(pak)
  if 0 ~= pak.result then
    _SP.Logger.LogError("[Hunt] OnHuntAcceptRsp - \230\142\165\229\143\150\229\164\177\232\180\165, result: %s, hunt_id: %s", pak.result, pak.hunt_id)
    return
  end
  if pak.entry then
    _SP.Logger.LogFormat("[Hunt] OnHuntAcceptRsp - \230\142\165\229\143\150\230\136\144\229\138\159, hunt_id: %s", pak.hunt_id)
    self:_OnAcceptNewHunt(pak)
    self._event_handle_hunt_accepted:Broadcast(pak.hunt_id, pak.entry)
  end
end

function s_CSM_H_MonsterHunter:OnHuntActivateRsp(pak)
  if 0 ~= pak.result then
    _SP.Logger.LogError("[Hunt] OnHuntActivateRsp - \230\191\128\230\180\187\229\164\177\232\180\165, result: %s, hunt_id: %s", pak.result, pak.hunt_id)
    return
  end
  _SP.Logger.LogFormat("[Hunt] OnHuntActivateRsp - \230\191\128\230\180\187\230\136\144\229\138\159, hunt_id: %s", pak.hunt_id)
  self:OnHuntCurrentIdChanged(pak.hunt_id)
  local hunt_obj = self:_GetHuntObject(pak.hunt_id)
  self._event_handle_hunt_target_status_changed:Broadcast(pak.hunt_id, hunt_obj)
end

function s_CSM_H_MonsterHunter:OnHuntGiveUpRsp(pak)
  if 0 ~= pak.result then
    _SP.Logger.LogError("[Hunt] OnHuntGiveUpRsp - \230\148\190\229\188\131\229\164\177\232\180\165, result: %s, hunt_id: %s", pak.result, pak.hunt_id)
    return
  end
  _SP.Logger.LogFormat("[Hunt] OnHuntGiveUpRsp - \230\148\190\229\188\131\230\136\144\229\138\159, hunt_id: %s", pak.hunt_id)
  local hunt_obj = self:_GetHuntObject(pak.hunt_id)
  if hunt_obj then
    hunt_obj:SetStatus(ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_PENDING)
  else
    _SP.Logger.LogWarn("[Hunt] OnHuntGiveUpRsp - \230\156\170\230\137\190\229\136\176\233\128\154\231\188\137\228\187\164\229\175\185\232\177\161: %s", pak.hunt_id)
  end
  if self._current_hunt_id == pak.hunt_id then
    self:OnHuntCurrentIdChanged(0)
  end
  self._event_handle_hunt_target_status_changed:Broadcast(pak.hunt_id, nil)
end

function s_CSM_H_MonsterHunter:OnHuntSlotSpeedUpRsp(pak)
  if 0 ~= pak.result then
    _SP.Logger.LogError("[Hunt] OnHuntSlotSpeedUpRsp - \229\138\160\233\128\159\229\164\177\232\180\165, result: %s, board_id: %s", pak.result, pak.board_id)
    return
  end
  if pak.column and self._hunt_target_on_board[pak.board_id] then
    local board = self._hunt_target_on_board[pak.board_id]
    board:UpdateSlot(pak.column)
    board:OnHuntSlotSpeedUp()
    self._event_handle_onboard_refreshed:Broadcast(pak.board_id, board)
  else
    if not pak.column then
      _SP.Logger.LogWarn("[Hunt] OnHuntSlotSpeedUpRsp - \230\160\143\228\189\141\230\149\176\230\141\174\228\184\186\231\169\186")
    end
    if not self._hunt_target_on_board[pak.board_id] then
      _SP.Logger.LogWarn("[Hunt] OnHuntSlotSpeedUpRsp - \230\156\170\230\137\190\229\136\176\229\145\138\231\164\186\230\157\191\229\175\185\232\177\161, board_id: %s", pak.board_id)
    end
  end
end

function s_CSM_H_MonsterHunter:OnHuntUnlockStageRsp(pak)
  if 0 ~= pak.result then
    _SP.Logger.LogError("[Hunt] OnHuntUnlockStageRsp - \232\167\163\233\148\129\229\164\177\232\180\165, result: %s", pak.result)
    return
  end
  if pak.entry then
    _SP.Logger.LogFormat("[Hunt] OnHuntUnlockStageRsp - \232\167\163\233\148\129\230\136\144\229\138\159, hunt_id: %s, stage_id: %s", pak.entry.hunt_id, pak.entry.stage_id)
    local hunt_obj = self:_GetHuntObject(pak.entry.hunt_id)
    if hunt_obj then
      hunt_obj:SetStageID(pak.entry.stage_id)
      hunt_obj:SetStatus(pak.entry.status)
      hunt_obj:UpdateNodes(pak.entry.nodes)
      self._event_handle_hunt_target_status_changed:Broadcast(pak.entry.hunt_id, pak.entry)
    else
      _SP.Logger.LogWarn("[Hunt] OnHuntUnlockStageRsp - \230\156\170\230\137\190\229\136\176\233\128\154\231\188\137\228\187\164\229\175\185\232\177\161: %s", pak.entry.hunt_id)
    end
  end
end

function s_CSM_H_MonsterHunter:OnHuntBoardColumnUpdateNtf(pak)
  if pak.columns and self._hunt_target_on_board[pak.board_id] then
    local board = self._hunt_target_on_board[pak.board_id]
    for i, new_column in ipairs(pak.columns) do
      if pak.update_type == ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_ADD then
        board:UpdateSlot(new_column)
      elseif pak.update_type == ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_DELETE then
        board:RemoveSlot(new_column.column_index)
      elseif pak.update_type == ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_UPDATE then
        board:UpdateSlot(new_column)
      end
    end
    self._event_handle_onboard_refreshed:Broadcast(pak.board_id, board)
  else
    if not pak.columns then
      _SP.Logger.LogWarn("[Hunt] OnHuntBoardColumnUpdateNtf - \230\160\143\228\189\141\230\149\176\230\141\174\228\184\186\231\169\186")
    end
    if not self._hunt_target_on_board[pak.board_id] then
      _SP.Logger.LogWarn("[Hunt] OnHuntBoardColumnUpdateNtf - \230\156\170\230\137\190\229\136\176\229\145\138\231\164\186\230\157\191\229\175\185\232\177\161, board_id: %s", pak.board_id)
    end
  end
end

function s_CSM_H_MonsterHunter:OnHuntEntryUpdateNtf(pak)
  if pak.hunt_entries then
    for i, entry in ipairs(pak.hunt_entries) do
      if pak.update_type == ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_ADD then
        self._hunt_target_list[entry.hunt_id] = self.SubmoduleConfig.HuntTarget:New(entry)
        self._event_handle_hunt_target_status_changed:Broadcast(entry.hunt_id, entry)
      elseif pak.update_type == ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_DELETE then
        if self._hunt_target_list[entry.hunt_id] then
          self._hunt_target_list[entry.hunt_id]:Clear()
          self._hunt_target_list[entry.hunt_id] = nil
        end
        self._event_handle_hunt_target_status_changed:Broadcast(entry.hunt_id, nil)
      elseif pak.update_type == ProtoCommMacroEnum.EnmHuntUpdateType.ENM_HUNT_UPDATE_TYPE_UPDATE then
        if self._hunt_target_list[entry.hunt_id] then
          local hunt_target = self._hunt_target_list[entry.hunt_id]
          hunt_target:SetStatus(entry.status)
          hunt_target:SetStageID(entry.stage_id)
          if entry.nodes then
            hunt_target:UpdateNodes(entry.nodes)
          end
        else
          self._hunt_target_list[entry.hunt_id] = self.SubmoduleConfig.HuntTarget:New(entry)
        end
        self._event_handle_hunt_target_status_changed:Broadcast(entry.hunt_id, entry)
      end
    end
  else
    _SP.Logger.LogWarn("[Hunt] OnHuntEntryUpdateNtf - \233\128\154\231\188\137\228\187\164\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end

function s_CSM_H_MonsterHunter:OnHuntNodeUpdateNtf(pak)
  if pak.nodes and self._hunt_target_list[pak.hunt_id] then
    local hunt_target = self._hunt_target_list[pak.hunt_id]
    local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, pak.hunt_id)
    local battlefield_id = hunt_cfg and hunt_cfg.BossBattleFieldID or 0
    local is_cur_stage_completed = hunt_target:IsCurStageCompleted()
    local bHasOpenSettlement = false
    for _, node in ipairs(pak.nodes) do
      hunt_target:UpdateNode(node)
      if node.status == ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED then
        self:_RemoveNodeEffectsForCompletedNode(pak.hunt_id, node.node_id, battlefield_id)
        local HuntID = pak.hunt_id or 0
        local NodeID = node.node_id or 0
        if not bHasOpenSettlement then
          bHasOpenSettlement = true
          self:TryOpenHuntSettlement(pak.hunt_id, node.node_id, node.status)
        end
      end
      self._event_handle_clue_status_updated:Broadcast(pak.hunt_id, node)
    end
  else
    if not pak.nodes then
      _SP.Logger.LogWarn("[Hunt] OnHuntNodeUpdateNtf - \232\138\130\231\130\185\230\149\176\230\141\174\228\184\186\231\169\186")
    end
    if not self._hunt_target_list[pak.hunt_id] then
      _SP.Logger.LogWarn("[Hunt] OnHuntNodeUpdateNtf - \230\156\170\230\137\190\229\136\176\233\128\154\231\188\137\228\187\164\229\175\185\232\177\161, hunt_id: %s", pak.hunt_id)
    end
  end
end

function s_CSM_H_MonsterHunter:OnHuntAcceptNtf(pak)
  if pak.entry then
    _SP.Logger.LogFormat("[Hunt] OnHuntAcceptNtf - \230\142\165\229\143\150\230\136\144\229\138\159, hunt_id: %s", pak.hunt_id)
    self:_OnAcceptNewHunt(pak)
    self._event_handle_hunt_target_status_changed:Broadcast(pak.hunt_id, pak.entry)
  end
  self:OnHuntCurrentIdChanged(pak.cur_hunt_id)
end

function s_CSM_H_MonsterHunter:_RemoveNodeEffectsForCompletedNode(hunt_id, node_id, battlefield_id)
  if not (self._battlefield_decorator and battlefield_id) or 0 == battlefield_id then
    return
  end
  local clue_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, node_id)
  if not clue_cfg then
    return
  end
  if clue_cfg.DisableEffectID and 0 ~= clue_cfg.DisableEffectID then
    self._battlefield_decorator:RemoveAffix(battlefield_id, clue_cfg.DisableEffectID)
  end
  if clue_cfg.DisableFollow and 0 ~= clue_cfg.DisableFollow then
    self._battlefield_decorator:RemoveFollower(battlefield_id, clue_cfg.DisableFollow)
  end
end

function s_CSM_H_MonsterHunter:OnHuntCurrentIdChanged(pak_hunt_id)
  if pak_hunt_id == self._current_hunt_id then
    return
  end
  if 0 ~= self._current_hunt_id and self._hunt_target_list[self._current_hunt_id] then
    _SP.Logger.LogFormat("[Hunt] OnHuntCurrentIdChanged - \229\143\141\230\191\128\230\180\187\233\128\154\231\188\137\228\187\164: %s", self._current_hunt_id)
    self._hunt_target_list[self._current_hunt_id]:Deactivate(self._battlefield_decorator)
  end
  self._current_hunt_id = pak_hunt_id
  local hunt_target = self._hunt_target_list[pak_hunt_id]
  if self._current_hunt_id == pak_hunt_id and hunt_target then
    hunt_target:Activate(self._battlefield_decorator)
    hunt_target:SetStatus(ProtoCommMacroEnum.EnmHuntStatus.ENM_HUNT_STATUS_ACCEPTED)
    _SP.Logger.LogFormat("[Hunt] OnHuntCurrentIdChanged - \230\191\128\230\180\187\233\128\154\231\188\137\228\187\164: %s", self._current_hunt_id)
    local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, pak_hunt_id)
    local battlefield_id = hunt_cfg and hunt_cfg.BossBattleFieldID or 0
    if 0 ~= battlefield_id then
      for node_id, node in pairs(hunt_target:GetAllNodes()) do
        if node.status == ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED then
          self:_RemoveNodeEffectsForCompletedNode(pak_hunt_id, node_id, battlefield_id)
        end
      end
    end
  end
end

function s_CSM_H_MonsterHunter:TryOpenHuntSettlement(HuntID, NodeID, NodeStatus)
  if not (HuntID and NodeID) or NodeStatus ~= ProtoCommMacroEnum.EnmHuntNodeStatus.ENM_HUNT_NODE_STATUS_COMPLETED then
    return
  end
  local HuntObject = self._hunt_target_list[HuntID]
  if not HuntObject then
    return
  end
  local NodeUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  if not NodeUIConfig then
    return
  end
  local HuntSettlementType = self.SubModuleConfig.EHuntSettlementType.InactiveConclusion
  local RemainingNodeCount = 0
  local RewardInfoList = {}
  local StageID = 0
  local StageCfgList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntStageTable) or {}
  for TempStageID, StageCfg in pairs(StageCfgList) do
    for _, InvestigationID in ipairs(StageCfg.NodeIDList or {}) do
      if InvestigationID == NodeID then
        StageID = TempStageID
        break
      end
    end
  end
  local bIsCurStageFinished = HuntObject:IsStageCompleted(StageID)
  if 3 == NodeUIConfig.Type then
    HuntSettlementType = self.SubModuleConfig.EHuntSettlementType.KilledBoss
    RewardInfoList = HuntObject:GetRewardInfoList()
    self.ParentSubModule:RequestCurKilledBossReward()
  elseif 2 == NodeUIConfig.Type then
    if bIsCurStageFinished then
      HuntSettlementType = self.SubModuleConfig.EHuntSettlementType.FoundTarget
    else
      HuntSettlementType = self.SubModuleConfig.EHuntSettlementType.UnFoundTarget
      local CompletedCount, TotalCount = HuntObject:GetStageCompletedNodeCount(StageID)
      RemainingNodeCount = TotalCount - CompletedCount
    end
  elseif 1 == NodeUIConfig.Type then
    if bIsCurStageFinished then
      HuntSettlementType = self.SubModuleConfig.EHuntSettlementType.ActivateConclusion
    else
      HuntSettlementType = self.SubModuleConfig.EHuntSettlementType.InactiveConclusion
      local CompletedCount, TotalCount = HuntObject:GetStageCompletedNodeCount(StageID)
      RemainingNodeCount = TotalCount - CompletedCount
    end
  end
  local HuntSettlementInfo = {
    HuntSettlementType = HuntSettlementType,
    HuntID = HuntID,
    NodeID = NodeID,
    BossNodeID = HuntObject:GetBossNodeID(),
    RemainingNodeCount = RemainingNodeCount,
    RewardInfoList = RewardInfoList
  }
  _SP.Logger.LogFormat("s_CSM_H_MonsterHunter:TryOpenHuntSettlement HuntID is %s,NodeID is %s,HuntSettlementType is %s", tostring(HuntID), tostring(NodeID), tostring(HuntSettlementType))
  _SP.SystemFunctionController:SwitchMutexGroup("HuntSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", HuntSettlementInfo)
end

function s_CSM_H_MonsterHunter:GetNodeMonsterInfoList(NodeID)
  if not self.BattleMonsterModule then
    return {}
  end
  local NodeUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  if not NodeUIConfig then
    _SP.Logger.LogWarn("s_CSM_H_MonsterHunter:GetNodeMonsterInfoList Could not find NodeID %s in C_HuntNodeUITable", tostring(NodeID))
    return {}
  end
  local EnemyInfoGroupID = NodeUIConfig.EnemyInfoGroupID
  if not EnemyInfoGroupID then
    _SP.Logger.Log("s_CSM_H_MonsterHunter:GetNodeMonsterInfoList Could not find EnemyInfoGroupID in C_HuntNodeUITable for NodeID %s", tostring(NodeID))
    return {}
  end
  local EnemyInfoIDList = self.EnemyInfoGroupMap[EnemyInfoGroupID]
  if not EnemyInfoIDList then
    return {}
  end
  local MonsterInfoList = {}
  for _, EnemyInfoID in pairs(EnemyInfoIDList) do
    local EnemyInfoConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntEnemyInfoTable, EnemyInfoID)
    if EnemyInfoConfig and EnemyInfoConfig.MonsterInstanceID then
      local MonsterInfo = {}
      local MonsterInstanceID = EnemyInfoConfig.MonsterInstanceID
      MonsterInfo.Level = self.BattleMonsterModule:GetBattleMonsterFinalLevel(MonsterInstanceID)
      MonsterInfo.MonsterInfo = self.BattleMonsterModule:GetMonsterInfoIDByInstanceID(MonsterInstanceID)
      MonsterInfo.ShowLevel = EnemyInfoConfig.ShowLevel
      MonsterInfoList[#MonsterInfoList + 1] = MonsterInfo
    end
  end
  return MonsterInfoList
end

function s_CSM_H_MonsterHunter:InitHuntEnemyInfo()
  local C_HuntEnemyInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntEnemyInfoTable)
  if not C_HuntEnemyInfoTable then
    _SP.Logger.Log("s_CSM_H_MonsterHunter:InitHuntEnemyInfo Could not find C_HuntEnemyInfoTable")
    return
  end
  self.EnemyInfoGroupMap = {}
  for ID, Config in pairs(C_HuntEnemyInfoTable) do
    if Config.EnemyInfoGroupID then
      if not self.EnemyInfoGroupMap[Config.EnemyInfoGroupID] then
        self.EnemyInfoGroupMap[Config.EnemyInfoGroupID] = {}
      end
      table.insert(self.EnemyInfoGroupMap[Config.EnemyInfoGroupID], ID)
    end
  end
end

return s_CSM_H_MonsterHunter
