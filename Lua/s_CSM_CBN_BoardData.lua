local CaseBoardBoardDataAsm = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_BoardDataAssembler")
local BoardSnapshotReason = {
  CluePut = "clue_put",
  StageAdvance = "stage_advance",
  CaseUpdate = "case_update",
  ClueUnlock = "clue_unlock"
}
local s_CSM_CBN_BoardData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CBN_BoardData:OnConstruct()
  self.CaseSys = nil
  self.ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable) or {}
  self.ConclusionCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable) or {}
  self.SnapshotCache = {}
  self.SnapshotVersion = 0
  self.Bind_CluePut = nil
  self.Bind_CaseUpdate = nil
  self.Bind_ClueUnlock = nil
  self.Bind_StageAdvance = nil
end

function s_CSM_CBN_BoardData:OnInitialize()
  local CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = CaseModule:GetSubModuleSystem("Case")
  self.Bind_CluePut = CaseModule.Delegate_CluePutOnBoard:Register(self, self._OnCluePutOnBoard)
  self.Bind_CaseUpdate = CaseModule.Delegate_CaseUpdate:Register(self, self._OnCaseUpdate)
  self.Bind_ClueUnlock = CaseModule.Delegate_ClueUnlock:Register(self, self._OnClueUnlock)
  self.Bind_StageAdvance = CaseModule.Delegate_StageAdvance:Register(self, self._OnStageAdvance)
end

function s_CSM_CBN_BoardData:OnUnInitialize()
  local CaseModule = self:GetOtherSubModule("CaseModule")
  if self.Bind_CluePut then
    CaseModule.Delegate_CluePutOnBoard:UnRegister(self.Bind_CluePut)
    self.Bind_CluePut = nil
  end
  if self.Bind_CaseUpdate then
    CaseModule.Delegate_CaseUpdate:UnRegister(self.Bind_CaseUpdate)
    self.Bind_CaseUpdate = nil
  end
  if self.Bind_ClueUnlock then
    CaseModule.Delegate_ClueUnlock:UnRegister(self.Bind_ClueUnlock)
    self.Bind_ClueUnlock = nil
  end
  if self.Bind_StageAdvance then
    CaseModule.Delegate_StageAdvance:UnRegister(self.Bind_StageAdvance)
    self.Bind_StageAdvance = nil
  end
  self.CaseSys = nil
end

function s_CSM_CBN_BoardData:Invalidate(CaseID)
  if CaseID then
    self.SnapshotCache[CaseID] = nil
  else
    self.SnapshotCache = {}
  end
end

function s_CSM_CBN_BoardData:_OnCluePutOnBoard(CaseID, ClueID)
  self:Invalidate(CaseID)
  self:_BroadcastIfSM(CaseID, ClueID, BoardSnapshotReason.CluePut)
  self:_SyncClueDragAddBtn(CaseID)
end

function s_CSM_CBN_BoardData:_OnCaseUpdate(CaseID)
  self:Invalidate(CaseID)
  self:_BroadcastIfSM(CaseID, nil, BoardSnapshotReason.CaseUpdate)
  self:_SyncClueDragAddBtn(CaseID)
end

function s_CSM_CBN_BoardData:_OnClueUnlock(CaseID)
  self:Invalidate(CaseID)
  self:_BroadcastIfSM(CaseID, nil, BoardSnapshotReason.ClueUnlock)
  self:_SyncClueDragAddBtn(CaseID)
end

function s_CSM_CBN_BoardData:_OnStageAdvance(CaseID, StageID)
  self:Invalidate(CaseID)
  self:_BroadcastIfSM(CaseID, StageID, BoardSnapshotReason.StageAdvance)
  self:_SyncClueDragAddBtn(CaseID)
end

function s_CSM_CBN_BoardData:_BroadcastIfSM(CaseID, PutClueID, reason)
  self.ParentSubModule.Delegate_BoardSnapshotUpdated:Broadcast(CaseID, PutClueID, reason)
end

function s_CSM_CBN_BoardData:_SyncClueDragAddBtn(CaseID)
  self.ParentSubModule:GetSubModuleSystem("ClueDrag"):RefreshSystemAddBtnData(CaseID)
end

function s_CSM_CBN_BoardData:BuildBoardSnapshot(CaseID)
  local CaseObj = self.CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    return nil
  end
  local c1, c2, c3, c4 = CaseBoardBoardDataAsm.BuildCaseUIData(CaseObj, self.CaseSys, self.ParentSubModule:GetSubModuleSystem("CaseRouteData"))
  self.SnapshotVersion = self.SnapshotVersion + 1
  local snap = {
    CaseID = CaseID,
    Version = self.SnapshotVersion,
    ClueDataMap = c1,
    ConclusionDataMap = c2,
    LineList = c3,
    AddBtnNodeMap = c4
  }
  self.SnapshotCache[CaseID] = snap
  return snap
end

function s_CSM_CBN_BoardData:GetSnapshot(CaseID, bForceRebuild)
  if bForceRebuild then
    return self:BuildBoardSnapshot(CaseID)
  end
  local cached = self.SnapshotCache[CaseID]
  if cached then
    return cached
  end
  return self:BuildBoardSnapshot(CaseID)
end

function s_CSM_CBN_BoardData:GetNodeByClueID(ClueID)
  local caseID = self.ParentSubModule:GetCurrentCaseID() or 0
  local cached = 0 ~= caseID and self.SnapshotCache[caseID]
  if cached and cached.ClueDataMap then
    for nodeId, clueData in pairs(cached.ClueDataMap) do
      if clueData and clueData.ClueID == ClueID then
        return nodeId
      end
    end
  end
  local ClueObj
  if 0 ~= caseID then
    local CaseObj = self.CaseSys:GetCaseData(caseID)
    ClueObj = CaseObj and CaseObj.Clues[ClueID] or nil
  end
  if ClueObj and ClueObj.NodeID and ClueObj.NodeID > 0 then
    return ClueObj.NodeID
  end
  return CaseBoardBoardDataAsm.GetNodeByClueID(ClueID, self.ClueCfgMap)
end

function s_CSM_CBN_BoardData:GetNodeByConclusionID(ConclusionID)
  return CaseBoardBoardDataAsm.GetNodeByConclusionID(ConclusionID, self.ConclusionCfgMap)
end

return s_CSM_CBN_BoardData
