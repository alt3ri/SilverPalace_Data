local s_CSM_WPT_TalentData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPT_TalentData:OnConstruct()
  self.Handler_TalentActive = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_TALENT_ACTIVE_RSP.cmd, self, self.recv_WP_TalentActive)
  self.Handler_TalentInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_TALENT_RSP.cmd, self, self.recv_WP_TalentInfo)
  self.Handler_TalentReset = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_TALENT_RESET_RSP.cmd, self, self.recv_WP_ResetTalent)
  self.Handler_TalentPointChangeNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_TALENT_POINT_NTF.cmd, self, self.recv_WP_TalentPointChangeNtf)
  self.TalentDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPTalentTable)
  self.TalentNodeDataTable = {}
  self.TalentNodeDataRawTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPTalentNodeTable)
  for _, nodeCfg in pairs(self.TalentNodeDataRawTable) do
    if self.TalentNodeDataTable[nodeCfg.TreeID] == nil then
      self.TalentNodeDataTable[nodeCfg.TreeID] = {}
    end
    self.TalentNodeDataTable[nodeCfg.TreeID][nodeCfg.ID] = nodeCfg
  end
  self.TalentInfo = {}
  self.TalentNodeInstance = {}
  self.WP_EnterModule = self:GetOtherSubModule("WantedPosterEnter")
end

function s_CSM_WPT_TalentData:OnInitialize()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_TALENT_REQ, {}, false)
end

function s_CSM_WPT_TalentData:OnUnInitialize()
  if self.Handler_TalentActive then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_TalentActive)
    self.Handler_TalentActive = nil
  end
  if self.Handler_TalentInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_TalentInfo)
    self.Handler_TalentInfo = nil
  end
  if self.Handler_TalentReset then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_TalentReset)
    self.Handler_TalentReset = nil
  end
  if self.Handler_TalentPointChangeNtf then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_TalentPointChangeNtf)
    self.Handler_TalentPointChangeNtf = nil
  end
  self.TalentInfo = {}
  self.TalentNodeInstance = {}
end

function s_CSM_WPT_TalentData:Req_ActiveTalentNode(nodeID)
  if self.TalentNodeDataRawTable[nodeID] ~= nil then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_TALENT_ACTIVE_REQ, {node_id = nodeID}, true)
    return true
  end
  return false
end

function s_CSM_WPT_TalentData:Req_ResetTalent(talentID)
  if self.TalentDataTable[talentID] then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_TALENT_RESET_REQ, {talent_id = talentID}, true)
  end
end

function s_CSM_WPT_TalentData:recv_WP_TalentInfo(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("s_CSM_WPT_TalentData:recv_WP_TalentInfo %d", msg.result)
    return
  end
  for _, nodeInfo in pairs(msg.talent_list) do
    if self.TalentNodeInstance[nodeInfo.id] == nil then
      self.TalentInfo[nodeInfo.id] = {
        TalentID = nodeInfo.id,
        Points = nodeInfo.points,
        Points_used = nodeInfo.points_used,
        PreviousAddPoints = 0,
        MaxPoints = 0
      }
      self:CreateTalentTree(nodeInfo.id, self.TalentInfo[nodeInfo.id])
    end
    for _, nodeActivated in pairs(nodeInfo.node_actived) do
      self:ActivateTalentNode(nodeInfo.id, nodeActivated)
    end
  end
end

function s_CSM_WPT_TalentData:recv_WP_TalentActive(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_CSM_WPT_TalentData:recv_WP_TalentActive result Error = %d", msg.result)
    return
  end
  local nodeRawCfg = self.TalentNodeDataRawTable[msg.node_id]
  if nil ~= nodeRawCfg then
    if self:ActivateTalentNode(nodeRawCfg.TreeID, nodeRawCfg.ID) then
      self.ParentSubModule.Delegate_OnTalentNodeStateChanged:Broadcast(nodeRawCfg.TreeID, nodeRawCfg.ID)
    end
    _SP.Logger.Log("s_CSM_WPT_TalentData:recv_WP_TalentActive node  = %s", tostring(msg.node_id))
  else
    _SP.Logger.LogError("s_CSM_WPT_TalentData:recv_WP_TalentActive Not Find %s", tostring(msg.node_id))
  end
end

function s_CSM_WPT_TalentData:recv_WP_ResetTalent(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_CSM_WPT_TalentData:recv_WP_ResetTalent result Error = %d", msg.result)
    return
  end
  if self.TalentNodeInstance[msg.talent.id] then
    self.TalentInfo[msg.talent.id].Points = msg.talent.points
    for _, nodeObj in pairs(self.TalentNodeInstance[msg.talent.id]) do
      nodeObj:ResetNodeState()
    end
    self.ParentSubModule.Delegate_OnTalentResetChanged:Broadcast(msg.talent.id)
  end
end

function s_CSM_WPT_TalentData:recv_WP_TalentPointChangeNtf(msg)
  local talentInfo = self.TalentInfo[msg.talent_id]
  if nil ~= talentInfo then
    if talentInfo.Points < msg.points then
      talentInfo.PreviousAddPoints = msg.points - talentInfo.Points
    else
      talentInfo.PreviousAddPoints = 0
    end
    talentInfo.Points = msg.points
    talentInfo.Points_used = msg.points_used
  else
    self.TalentInfo[msg.talent_id] = {
      TalentID = msg.talent_id,
      Points = msg.points,
      Points_used = msg.points_used,
      PreviousAddPoints = msg.points,
      MaxPoints = 0
    }
    self:CreateTalentTree(msg.talent_id, self.TalentInfo[msg.talent_id])
  end
  self.ParentSubModule.Delegate_OnTalentNodePointChanged:Broadcast(msg.talent_id, msg.points)
end

function s_CSM_WPT_TalentData:ActivateTalentNode(talentID, nodeID)
  local talentNodeObj = self:GetTalentNodeInstance(talentID, nodeID)
  if nil ~= talentNodeObj then
    talentNodeObj:ActivateNode()
    for nextNodeID, _ in pairs(talentNodeObj.NextNodeID) do
      local nextNodeObj = self:GetTalentNodeInstance(talentID, nextNodeID)
      if nil ~= nextNodeObj then
        local targetState = nextNodeObj:CalcNodeState()
        if nextNodeObj.NodeState ~= targetState then
          nextNodeObj.NodeState = targetState
        end
      end
    end
    return true
  end
  return false
end

function s_CSM_WPT_TalentData:CreateTalentTree(talentID, talentInfo)
  local maxTalentPoint = 0
  for nodeID, nodeCfg in pairs(self.TalentNodeDataTable[talentID]) do
    if self.TalentNodeInstance[talentID] == nil then
      self.TalentNodeInstance[talentID] = {}
    end
    self.TalentNodeInstance[talentID][nodeID] = _SP.MakeClass(self.SubModuleConfig.TalentNodeClassPath).New(nodeID, talentID, self)
    maxTalentPoint = maxTalentPoint + nodeCfg.NodeConsume
  end
  talentInfo.MaxPoints = maxTalentPoint
  for _, nodeObj in pairs(self.TalentNodeInstance[talentID]) do
    nodeObj:BuildNodeChain()
  end
  return self.TalentNodeInstance[talentID]
end

function s_CSM_WPT_TalentData:GetTalentAllNode(talentID)
  return self.TalentNodeInstance[talentID]
end

function s_CSM_WPT_TalentData:GetTalentNodeNum(talentID)
  if self.TalentNodeInstance[talentID] == nil then
    return 0, 0
  end
  local activeNodeNum = 0
  local nodeNum = 0
  for _, nodeObj in pairs(self.TalentNodeInstance[talentID]) do
    if nodeObj:GetNodeState() == self.SubModuleConfig.TalentNodeState.Activated then
      activeNodeNum = activeNodeNum + 1
    end
    nodeNum = nodeNum + 1
  end
  return nodeNum, activeNodeNum
end

function s_CSM_WPT_TalentData:SetTalentRootNode(talentID, NodeID)
  if self.TalentInfo[talentID] ~= nil then
    self.TalentInfo[talentID].RootNode = NodeID
  end
end

function s_CSM_WPT_TalentData:GetTalentNodeInstance(talentID, talentNodeID)
  if self.TalentNodeInstance[talentID] then
    return self.TalentNodeInstance[talentID][talentNodeID]
  end
  return nil
end

function s_CSM_WPT_TalentData:GetTalentInfo(talentID)
  if self.TalentInfo[talentID] ~= nil then
    return self.TalentInfo[talentID]
  end
  return nil
end

function s_CSM_WPT_TalentData:IsTalentUnlock(talentID)
  local talentCfg = self:GetTalentConfig(talentID)
  if nil == talentCfg then
    return false
  end
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.BigWorld then
    local WPEnterModule = self:GetOtherSubModule("WantedPosterEnter")
    if nil == WPEnterModule then
      return false
    end
    return WPEnterModule:GetEntryFinishCount(talentCfg.NeedEntryID) > 0
  else
    local wpGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
    if wpGameplayModule then
      local EntryID = wpGameplayModule:GetWantedPosterID() or 0
      local currentData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, EntryID)
      local unlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, talentCfg.NeedEntryID)
      if nil == unlockData or nil == currentData then
        return false
      end
      return currentData.Difficulty > unlockData.Difficulty
    end
  end
  return false
end

function s_CSM_WPT_TalentData:GetTalentConfig(talentID)
  return self.TalentDataTable[talentID]
end

function s_CSM_WPT_TalentData:GetTalentNodeConfig(talentID, talentNodeID)
  if self.TalentNodeDataTable[talentID] then
    return self.TalentNodeDataTable[talentID][talentNodeID]
  end
  return nil
end

function s_CSM_WPT_TalentData:Debug_PrintTalentInfo(talentID)
  if self.TalentNodeInstance[talentID] then
    _SP.Logger.Log("s_CSM_WPT_TalentData:talent = %d print Node Info Begin.", talentID)
    for id, nodeObj in pairs(self.TalentNodeInstance[talentID]) do
      _SP.Logger.Log("s_CSM_WPT_TalentData: Node = %d, State = %d", id, nodeObj:GetNodeState())
    end
    _SP.Logger.Log("s_CSM_WPT_TalentData:talent info print End.")
  end
end

return s_CSM_WPT_TalentData
