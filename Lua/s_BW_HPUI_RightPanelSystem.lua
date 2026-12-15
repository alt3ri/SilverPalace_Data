local s_BW_HPUI_RightPanelSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_HPUI_RightPanelSystem:OnConstruct(waitingList)
end

function s_BW_HPUI_RightPanelSystem:OnInitialize(waitingList)
  self.HuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.HuntModule then
    _SP.Logger.LogError("[s_BW_HPUI_RightPanelSystem] OnInitialize - \232\142\183\229\143\150 HuntModule \229\164\177\232\180\165")
    return
  end
  self.CacheNodeCfgMap = {}
  self.CacheStageCfgMap = {}
end

function s_BW_HPUI_RightPanelSystem:OnInitializeNetworkData(waitingList)
end

function s_BW_HPUI_RightPanelSystem:OnActive()
end

function s_BW_HPUI_RightPanelSystem:OnClear(waitingList)
end

function s_BW_HPUI_RightPanelSystem:OnUnInitialize()
  self.CacheNodeCfgMap = nil
  self.CacheStageCfgMap = nil
  self.HuntModule = nil
end

function s_BW_HPUI_RightPanelSystem:OpenRightPanelByNodeID(NodeID)
  local RightPanel = self.ViewModel:GetWidgetLuaObject("UMG_HuntFlowUI_Right_Panel")
  if RightPanel and RightPanel.OnLoadData then
    RightPanel:OnLoadData(NodeID)
  end
  self.ViewModel:OpenWidget("UMG_HuntFlowUI_Right_Panel")
end

function s_BW_HPUI_RightPanelSystem:CloseRightPanel()
  self.ViewModel:CloseWidget("UMG_HuntFlowUI_Right_Panel")
end

function s_BW_HPUI_RightPanelSystem:BuildDisplayDataByNodeID(NodeID)
  local NodeCfg = self:GetNodeCfgByID(NodeID)
  local DisplayData = {}
  DisplayData.NodeID = NodeID
  DisplayData.NodeNameID = NodeCfg and NodeCfg.CardNameID or 0
  DisplayData.IsBossNode = NodeCfg and 3 == NodeCfg.Type
  DisplayData.CurHuntTrackNodeID = self:GetCurHuntTrackNodeID()
  return DisplayData
end

function s_BW_HPUI_RightPanelSystem:JudgeNodeIDType(NodeID)
  local NodeCfg = self:GetNodeCfgByID(NodeID)
  if NodeCfg then
    return NodeCfg, 1
  end
  local StageCfg = self:GetStageCfgByID(NodeID)
  if StageCfg then
    return StageCfg, 2
  end
  _SP.Logger.LogWarn("[s_BW_HPUI_RightPanelSystem] JudgeNodeIDType - \232\142\183\229\143\150Cfg\229\164\177\232\180\165\239\188\140NodeID: %q", NodeID)
  return nil, 0
end

function s_BW_HPUI_RightPanelSystem:GetNodeCfgByID(NodeID)
  if self.CacheNodeCfgMap[NodeID] then
    return self.CacheNodeCfgMap[NodeID]
  end
  local NodeCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  if not NodeCfg then
    _SP.Logger.LogCfgError("C_HuntNodeUITable", NodeID, nil, "[s_BW_HPUI_RightPanelSystem] GetNodeCfgByID - \232\142\183\229\143\150NodeCfg\229\164\177\232\180\165\239\188\140NodeID: %q", NodeID)
    return nil
  end
  self.CacheNodeCfgMap[NodeID] = NodeCfg
  return NodeCfg
end

function s_BW_HPUI_RightPanelSystem:GetStageCfgByID(StageID)
  if self.CacheStageCfgMap[StageID] then
    return self.CacheStageCfgMap[StageID]
  end
  local StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntStageTable, StageID)
  if not StageCfg then
    _SP.Logger.LogCfgError("C_HuntStageTable", StageID, nil, "[s_BW_HPUI_RightPanelSystem] GetStageCfgByID - \232\142\183\229\143\150StageCfg\229\164\177\232\180\165\239\188\140StageID: %q", StageID)
    return nil
  end
  self.CacheStageCfgMap[StageID] = StageCfg
  return StageCfg
end

function s_BW_HPUI_RightPanelSystem:GetCurHuntTrackNodeID()
  local HuntObject = self.HuntModule:GetCurrentHuntObject()
  if not HuntObject then
    _SP.Logger.LogWarn("[s_BW_HPUI_RightPanelSystem] GetCurHuntTrackNodeID - \232\142\183\229\143\150 HuntObject \229\164\177\232\180\165")
    return 0
  end
  for NodeID, _ in pairs(HuntObject:GetAllNodes() or {}) do
    if self.HuntModule:IsHuntNodeTrack(NodeID) then
      return NodeID
    end
  end
  return 0
end

function s_BW_HPUI_RightPanelSystem:GetBossStageState()
  local HuntObject = self.HuntModule:GetCurrentHuntObject()
  if not HuntObject then
    _SP.Logger.LogWarn("[s_BW_HPUI_RightPanelSystem] GetBossStageState - \232\142\183\229\143\150 HuntObject \229\164\177\232\180\165")
    return false, false
  end
  local CurrentIndex, Count, CompletedPercent, StageID = HuntObject:GetStageProgress()
  if CurrentIndex ~= Count then
    return false, false
  end
  local TargetPercent = self:GetTargetPrecent(StageID)
  return true, CompletedPercent >= TargetPercent
end

function s_BW_HPUI_RightPanelSystem:ChangeTrackNode(DeleteNodeID, AddNodeID)
  if DeleteNodeID and 0 ~= DeleteNodeID then
    self.HuntModule:RemoveHuntNodeTrack(DeleteNodeID)
  end
  if AddNodeID and 0 ~= AddNodeID then
    self.HuntModule:SetHuntNodeTrack(AddNodeID)
  end
end

function s_BW_HPUI_RightPanelSystem:IsDisplayTrackBtn(NodeID)
  local HuntObject = self.HuntModule:GetCurrentHuntObject()
  if not HuntObject then
    _SP.Logger.LogWarn("[s_BW_HPUI_RightPanelSystem] IsDisplayTrackBtn - \232\142\183\229\143\150 HuntObject \229\164\177\232\180\165")
    return false
  end
  local StageID = self:GetStageIDByNodeID(NodeID) or 0
  local CurStageID = HuntObject:GetStageID() or 0
  if 0 == CurStageID or 0 == StageID then
    return false
  end
  if HuntObject:IsNodeCompleted(NodeID) then
    return false
  end
  local IsBossUnlock, IsBossCompleted = self:GetBossStageState()
  if IsBossUnlock and not IsBossCompleted then
    local PreviousStageID = self.HuntModule:GetPreviousStageID(CurStageID)
    if PreviousStageID > 0 and StageID == PreviousStageID then
      return true
    end
  end
  return CurStageID == StageID
end

function s_BW_HPUI_RightPanelSystem:GetStageIDByNodeID(CurNodeID)
  local HuntObject = self.HuntModule:GetCurrentHuntObject()
  if not HuntObject then
    _SP.Logger.LogWarn("[s_BW_HPUI_RightPanelSystem] GetStageIDByNodeID - \232\142\183\229\143\150 HuntObject \229\164\177\232\180\165")
    return 0
  end
  local HuntID = HuntObject:GetHuntID() or 0
  local PStageConfigList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntStageTable)
  if not PStageConfigList then
    _SP.Logger.LogCfgError("P_HuntStageTable", nil, nil, "[s_BW_HPUI_RightPanelSystem] GetStageIDByNodeID - \232\142\183\229\143\150 PStageConfigList \229\164\177\232\180\165")
    return 0
  end
  for _, PStageConfig in pairs(PStageConfigList) do
    if PStageConfig.NodeIDList and HuntID == PStageConfig.HuntID then
      for _, NodeID in pairs(PStageConfig.NodeIDList) do
        if CurNodeID == NodeID then
          return PStageConfig.ID
        end
      end
    end
  end
  return 0
end

function s_BW_HPUI_RightPanelSystem:GetTargetPrecent(stage_id)
  local stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, stage_id)
  if not stage_cfg then
    _SP.Logger.LogCfgError("P_HuntStageTable", stage_id, nil, "[HuntTarget] IsStageCompleted - \232\142\183\229\143\150\233\152\182\230\174\181\233\133\141\231\189\174\229\164\177\232\180\165, stage_id=%s", tostring(stage_id))
    return 100
  end
  return stage_cfg.Percent
end

return s_BW_HPUI_RightPanelSystem
