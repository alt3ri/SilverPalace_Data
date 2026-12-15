local M = {}
M.CaseRouteLineEdgeType = {PreLine = 4, PostLine = 5}
M.CaseRouteSegmentGroup = {
  T1 = 1,
  T2 = 2,
  T3 = 3
}
M.CaseBendRole = {Pre = "pre", Post = "post"}

local function asArray(v)
  if nil == v then
    return {}
  end
  if type(v) == "table" then
    return v
  end
  return {v}
end

local function IsCluesAllSatisfied(CaseObj, onBoardState, clueList, bRequireDeduced)
  for _, cid in ipairs(clueList) do
    local co = CaseObj.Clues[tonumber(cid)]
    if not co or co.ClueState ~= onBoardState or bRequireDeduced and not co.Deduced then
      return false
    end
  end
  return true
end

function M.GetNodeByClueID(ClueID, clueCfgMap)
  local row = clueCfgMap[ClueID]
  if not row or not row.NodeID then
    return nil
  end
  return row.NodeID[1]
end

function M.ResolveStageClueNodeMap(CaseObj, stageCfgs, clueIdSet, clueCfgMap, inProgressStageIds)
  local out = {}
  local caseID = CaseObj and CaseObj.CaseID
  local inProgressDump = {}
  if inProgressStageIds then
    for sid, _ in pairs(inProgressStageIds) do
      inProgressDump[#inProgressDump + 1] = sid
    end
    table.sort(inProgressDump)
  end
  _SP.Logger.LogFormat("[CBN_SLnSlot] ResolveStageClueNodeMap CaseID=%d \232\191\155\232\161\140\228\184\173\233\152\182\230\174\181=%s", caseID or 0, #inProgressDump > 0 and table.concat(inProgressDump, ",") or "\230\151\160")
  local PlacementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageCluePlacement)
  if inProgressStageIds then
    local stageCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
    local sortedStageIds = {}
    for stageId in pairs(inProgressStageIds) do
      sortedStageIds[#sortedStageIds + 1] = stageId
    end
    table.sort(sortedStageIds)
    for _, stageId in ipairs(sortedStageIds) do
      M._ResolveStageClueNodeMapOnce(out, PlacementTable, caseID, stageCfgMap and stageCfgMap[stageId], clueIdSet, clueCfgMap)
    end
  end
  for _, StageCfg in ipairs(stageCfgs or {}) do
    M._ResolveStageClueNodeMapOnce(out, PlacementTable, caseID, StageCfg, clueIdSet, clueCfgMap)
  end
  return out
end

function M._FindBestPlacementRow(PlacementTable, caseID, StageID, ClueID)
  local BestRow
  for _, row in pairs(PlacementTable or {}) do
    if row and row.CaseID == caseID and row.StageID == StageID and row.ClueID == ClueID and row.NodeID and row.NodeID > 0 and (not BestRow or (row.Order or 0) < (BestRow.Order or 0)) then
      BestRow = row
    end
  end
  return BestRow
end

function M.ResolveClueNodeIDByStages(caseID, StageIDList, ClueID)
  if not caseID or not ClueID then
    return nil, nil
  end
  local PlacementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageCluePlacement)
  if not PlacementTable then
    return nil, nil
  end
  for _, StageID in ipairs(StageIDList or {}) do
    local BestRow = M._FindBestPlacementRow(PlacementTable, caseID, StageID, ClueID)
    if BestRow then
      return BestRow.NodeID, StageID
    end
  end
  return nil, nil
end

function M._ResolveStageClueNodeMapOnce(out, PlacementTable, caseID, StageCfg, clueIdSet, clueCfgMap)
  local StageID = StageCfg and StageCfg.ID
  if not StageID then
    return
  end
  for _, ClueID in ipairs(StageCfg.ClueIDList or {}) do
    if clueIdSet[ClueID] then
      local BestRow = M._FindBestPlacementRow(PlacementTable, caseID, StageID, ClueID)
      local NodeID = BestRow and BestRow.NodeID
      if not NodeID or 0 == NodeID then
        NodeID = M.GetNodeByClueID(ClueID, clueCfgMap)
      end
      local PrevNodeID = out[ClueID]
      if nil ~= PrevNodeID then
        if PrevNodeID ~= NodeID then
          _SP.Logger.LogFormat("[CBN_SLnSlot] ResolveStageClueNodeMap ClueID=%d \229\183\178\230\140\137\229\137\141\229\186\143\233\152\182\230\174\181\229\174\154\230\167\189 %d\239\188\140\229\191\189\231\149\165\230\156\172\230\172\161 StageID=%d \231\154\132 %d", ClueID, PrevNodeID, StageID, NodeID or -1)
        end
      elseif NodeID then
        out[ClueID] = NodeID
        _SP.Logger.LogFormat("[CBN_SLnSlot] ResolveStageClueNodeMap ClueID=%d StageID=%d -> NodeID=%d (\232\161\168\232\161\140%s)", ClueID, StageID, NodeID, BestRow and "\230\156\137" or "\229\155\158\233\128\128C\232\161\168")
      end
    end
  end
end

function M.GetNodeByConclusionID(ConclusionID, conclusionCfgMap)
  if not ConclusionID or 0 == ConclusionID then
    return 0
  end
  local row = conclusionCfgMap[ConclusionID]
  return row and row.NodeID or nil
end

function M.CreateClueNodeData(ClueDataMap, ClueID, ClueObj, caseSys, clueCfgMap, stageNodeMap)
  local OnBoard = nil ~= ClueObj and ClueObj.ClueState == caseSys.SubModuleConfig.ClueState.OnBoard or false
  local NodeID = OnBoard and ClueObj.NodeID and ClueObj.NodeID > 0 and ClueObj.NodeID or stageNodeMap and stageNodeMap[ClueID] or M.GetNodeByClueID(ClueID, clueCfgMap)
  if not NodeID then
    return
  end
  local NodeData = {
    ClueID = ClueID,
    NodeID = NodeID,
    bOnBoard = OnBoard,
    LinkClues = {}
  }
  ClueDataMap[NodeID] = NodeData
end

function M.CreateConclusionNodeData(ConclusionDataMap, ConclusionID, conclusionCfgMap)
  local NodeID = M.GetNodeByConclusionID(ConclusionID, conclusionCfgMap)
  if not NodeID then
    return
  end
  if ConclusionDataMap[NodeID] then
    local NodeData = ConclusionDataMap[NodeID]
    NodeData.OldConclusionIDList[#NodeData.OldConclusionIDList + 1] = NodeData.ConclusionID
    NodeData.ConclusionID = ConclusionID
    return
  end
  local NodeData = {
    ConclusionID = ConclusionID,
    NodeID = NodeID,
    OldConclusionIDList = {}
  }
  ConclusionDataMap[NodeID] = NodeData
end

function M.BuildBoardClueIdSet(CaseObj, UnlockedStage)
  local set = {}
  for _, ClueID in ipairs(CaseObj:GetStageClueNodes()) do
    set[ClueID] = true
  end
  for _, StageCfg in ipairs(UnlockedStage or {}) do
    for _, ClueID in ipairs(StageCfg.ClueIDList or {}) do
      set[ClueID] = true
    end
  end
  return set
end

function M.GetBoardCfgMaps()
  local T = _SP.DataManager.DBConfig.TableType
  return _SP.DataManager:GetTable(T.C_CaseClueUITable) or {}, _SP.DataManager:GetTable(T.C_CaseConclusionUITable) or {}
end

function M.ClueIdSetToNodesMap(clueIdSet)
  local out = {}
  for ClueID, _ in pairs(clueIdSet) do
    out[ClueID] = ClueID
  end
  return out
end

function M.FillClueMap(ClueDataMap, clueIdSet, CaseObj, caseSys, clueCfgMap, AddBtnUnlockClues, stageNodeMap)
  local onBoardState = caseSys.SubModuleConfig.ClueState.OnBoard
  AddBtnUnlockClues = AddBtnUnlockClues or {}
  for ClueID, _ in pairs(clueIdSet) do
    if false ~= AddBtnUnlockClues[ClueID] then
      local ClueObj = CaseObj.Clues[ClueID]
      if ClueObj and ClueObj.ClueState == onBoardState then
        _SP.Logger.LogFormat("[CBN_SLnSlot] FillClueMap \231\172\172\228\184\128\233\129\141OnBoard\229\141\160\228\189\141 ClueID=%d -> NodeID=%d", ClueID, stageNodeMap and stageNodeMap[ClueID] or M.GetNodeByClueID(ClueID, clueCfgMap) or -1)
        M.CreateClueNodeData(ClueDataMap, ClueID, ClueObj, caseSys, clueCfgMap, stageNodeMap)
      end
    end
  end
  for ClueID, _ in pairs(clueIdSet) do
    local ClueObj = CaseObj.Clues[ClueID]
    local isOnBoard = ClueObj and ClueObj.ClueState == onBoardState
    if false ~= AddBtnUnlockClues[ClueID] and not isOnBoard then
      M._FillUnplacedClueNode(ClueDataMap, ClueID, ClueObj, caseSys, clueCfgMap, stageNodeMap)
    end
  end
end

function M._FillUnplacedClueNode(ClueDataMap, ClueID, ClueObj, caseSys, clueCfgMap, stageNodeMap)
  local NodeID = stageNodeMap and stageNodeMap[ClueID] or M.GetNodeByClueID(ClueID, clueCfgMap)
  if not NodeID then
    return
  end
  if ClueDataMap[NodeID] then
    _SP.Logger.LogWarn("lt_CSM_CBN_BoardDataAssembler:FillClueMap - NodeID=%d \229\183\178\232\162\171 ClueID=%d \229\141\160\230\141\174\239\188\140\232\183\179\232\191\135 ClueID=%d (stageNodeMap\231\155\174\230\160\135NodeID=%d)", NodeID, ClueDataMap[NodeID].ClueID, ClueID, stageNodeMap and stageNodeMap[ClueID] or -1)
    return
  end
  M.CreateClueNodeData(ClueDataMap, ClueID, ClueObj, caseSys, clueCfgMap, stageNodeMap)
  _SP.Logger.LogFormat("[CBN_SLnSlot] FillClueMap \231\169\186\230\167\189\232\144\189\228\189\141 ClueID=%d -> NodeID=%d", ClueID, NodeID)
end

function M.FillConclusionMap(ConclusionDataMap, UnlockedStage, conclusionCfgMap)
  for _, StageCfg in ipairs(UnlockedStage or {}) do
    for _, ConclusionID in ipairs(StageCfg.ConclusionIDList or {}) do
      M.CreateConclusionNodeData(ConclusionDataMap, ConclusionID, conclusionCfgMap)
    end
  end
end

function M._GetClientStageCands(CaseObj, caseSys, routeDataSys, ServerStageID)
  local list
  if routeDataSys and routeDataSys.GetClientStageIDsByServerStageID then
    list = routeDataSys:GetClientStageIDsByServerStageID(CaseObj.CaseID, ServerStageID)
  end
  if not list or 0 == #list then
    list = {}
    local stageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
    if stageTable then
      for stageId, row in pairs(stageTable) do
        if row and row.ServerStageID == ServerStageID then
          list[#list + 1] = stageId
        end
      end
    end
  end
  return list
end

function M._SortedKeys(tbl)
  local out = {}
  if tbl then
    for k, _ in pairs(tbl) do
      out[#out + 1] = k
    end
    table.sort(out)
  end
  return out
end

function M.EvaluateClientStageGroup(CaseObj, caseSys, routeDataSys)
  local Advanced = {}
  local InProgress = {}
  if not CaseObj or not caseSys then
    return Advanced, InProgress
  end
  local onBoardState = caseSys.SubModuleConfig.ClueState.OnBoard
  local FinishStage = CaseObj.FinishStage or 0
  local anchorServerStages = {}
  if 0 == FinishStage then
    local PCaseCfg = caseSys:GetCaseConfig_P(CaseObj.CaseID)
    local StartStage = PCaseCfg and PCaseCfg.StartStage or 0
    if not StartStage or 0 == StartStage then
      return Advanced, InProgress
    end
    anchorServerStages[#anchorServerStages + 1] = StartStage
  else
    local curNode = CaseObj:GetStageNode_P(FinishStage)
    for _, nextNode in ipairs(curNode and curNode.NextStages or {}) do
      anchorServerStages[#anchorServerStages + 1] = nextNode.StageID
    end
    if 0 == #anchorServerStages then
      return Advanced, InProgress
    end
  end
  local seenCid = {}
  for _, anchorStageID in ipairs(anchorServerStages) do
    local cands = M._GetClientStageCands(CaseObj, caseSys, routeDataSys, anchorStageID)
    for _, cid in ipairs(cands) do
      if not seenCid[cid] then
        seenCid[cid] = true
        local stageCfg = caseSys:GetCaseStageConfig_C(cid)
        if stageCfg then
          local clueList = stageCfg.ClueIDList or {}
          if 0 == #clueList then
            InProgress[cid] = true
          elseif IsCluesAllSatisfied(CaseObj, onBoardState, clueList, true) then
            Advanced[cid] = true
          else
            InProgress[cid] = true
          end
        end
      end
    end
  end
  local completedServerStageIds = CaseObj.GetCurrentStagePath and CaseObj:GetCurrentStagePath() or {}
  for _, doneServerStageID in ipairs(completedServerStageIds) do
    local cands = M._GetClientStageCands(CaseObj, caseSys, routeDataSys, doneServerStageID)
    for _, cid in ipairs(cands) do
      if not seenCid[cid] then
        seenCid[cid] = true
        Advanced[cid] = true
      end
    end
  end
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] EvaluateClientStageGroup CaseID=%d \229\183\178\230\142\168\232\191\155=%s \232\191\155\232\161\140\228\184\173=%s FinishStage=%s", CaseObj.CaseID, table.concat(M._SortedKeys(Advanced), ","), table.concat(M._SortedKeys(InProgress), ","), tostring(FinishStage))
  return Advanced, InProgress
end

local function IsStageUnlockClueSatisfied(CaseObj, stageCfg, onBoardState)
  if not stageCfg then
    return false
  end
  local ul = asArray(stageCfg.UnlockClueID)
  for _, uid in ipairs(ul) do
    uid = tonumber(uid)
    if uid and uid > 0 then
      local uo = CaseObj.Clues[uid]
      if not uo or uo.ClueState ~= onBoardState or not uo.Deduced then
        return false
      end
    end
  end
  return true
end

local function IsAddBtnVisible(CaseObj, caseSys, row, stageCfg)
  local onBoardState = caseSys.SubModuleConfig.ClueState.OnBoard
  local clueList = asArray(row.ClueIDList)
  if #clueList > 0 and IsCluesAllSatisfied(CaseObj, onBoardState, clueList) then
    return false
  end
  return IsStageUnlockClueSatisfied(CaseObj, stageCfg, onBoardState)
end

function M._EvalB4AddBtn(AddBtnShowMap, addbuttonClueSet, CaseObj, caseSys, stageCfg, AddButtonTable, AddBtnID)
  AddBtnID = tonumber(AddBtnID)
  if not AddBtnID or AddBtnID <= 0 then
    return false
  end
  local row = AddButtonTable[AddBtnID]
  for _, cid in ipairs(asArray(row and row.ClueIDList)) do
    addbuttonClueSet[cid] = true
  end
  local bShow = not row or IsAddBtnVisible(CaseObj, caseSys, row, stageCfg)
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] RefreshAddBtn B4%s AddBtnID=%d NodeID=%d ClueIDList=%s", bShow and "\230\152\190\231\164\186" or "\233\154\144\232\151\143", AddBtnID, row and row.NodeID or 0, table.concat(asArray(row and row.ClueIDList or {}), ","))
  if bShow then
    AddBtnShowMap[AddBtnID] = true
  end
  return bShow
end

function M._TryLockStage(LockedStageSet, stageCfgMap, CaseObj, onBoardState, stageId)
  if not stageId or LockedStageSet[stageId] then
    return
  end
  local stageCfg = stageCfgMap and stageCfgMap[stageId]
  if stageCfg and not IsStageUnlockClueSatisfied(CaseObj, stageCfg, onBoardState) then
    LockedStageSet[stageId] = true
    _SP.Logger.LogFormat("[CBN_SLnSlot] BuildCaseUIData LockedStageSet += CStageID=%d UnlockClueID\230\156\170\230\187\161\232\182\179(\231\186\191\231\180\162\231\169\186\230\167\189/AddBtn\233\154\144\232\151\143)", stageId)
  end
end

function M.RefreshAddBtn(CaseObj, caseSys, inProgressStageIds)
  if not CaseObj or not caseSys then
    return {}, {}
  end
  local onBoardState = caseSys.SubModuleConfig.ClueState.OnBoard
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  if not AddButtonTable then
    _SP.Logger.LogCfgError("C_CaseConclusionAddButton", nil, nil, "lt_CSM_CBN_BoardDataAssembler:RefreshAddBtn - \230\156\170\230\137\190\229\136\176C_CaseConclusionAddButton\232\161\168")
    return {}, {}
  end
  CaseObj:RefreshCaseInfo()
  if nil ~= inProgressStageIds then
    local stageCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
    local AddBtnShowMap = {}
    local addbuttonClueSet = {}
    for stageId, _ in pairs(inProgressStageIds) do
      local stageCfg = stageCfgMap and stageCfgMap[stageId]
      if stageCfg then
        for _, AddBtnID in ipairs(asArray(stageCfg.AddButtonIDList)) do
          M._EvalB4AddBtn(AddBtnShowMap, addbuttonClueSet, CaseObj, caseSys, stageCfg, AddButtonTable, AddBtnID)
        end
      end
    end
    local satisfiedNodeId = {}
    for _, AddBtnData in pairs(AddButtonTable) do
      local clueList = asArray(AddBtnData.ClueIDList)
      if #clueList > 0 and IsCluesAllSatisfied(CaseObj, onBoardState, clueList) then
        local rawN = AddBtnData.NodeID
        local nid = rawN and tonumber(rawN) or type(rawN) == "string" and tonumber(rawN) or nil
        if nid and nid > 0 then
          satisfiedNodeId[nid] = true
        end
      end
    end
    if next(satisfiedNodeId) then
      for addBtnId, _ in pairs(AddBtnShowMap) do
        local row = AddButtonTable[addBtnId]
        local rawN = row and row.NodeID
        local nid = rawN and tonumber(rawN) or type(rawN) == "string" and tonumber(rawN) or nil
        if nid and satisfiedNodeId[nid] then
          AddBtnShowMap[addBtnId] = nil
          _SP.Logger.LogFormat("[CBN_AddBtn_Diff] RefreshAddBtn B4\229\144\140Node\230\148\182\230\157\159 AddBtnID=%d NodeID=%d", addBtnId, nid)
        end
      end
    end
    return AddBtnShowMap, addbuttonClueSet
  end
end

function M._AppendMergedLineGroup(out, dedupSet, StageID, lineGroup)
  for _, ld in ipairs(lineGroup or {}) do
    local key = string.format("%d:%d:%d:%d", ld.EdgeType or 0, ld.SegmentGroup or 0, ld.StartNodeID or 0, ld.EndNodeID or 0)
    if not dedupSet[key] then
      dedupSet[key] = true
      local copy = {}
      for k, v in pairs(ld) do
        copy[k] = v
      end
      copy.StageID = StageID
      out[#out + 1] = copy
    end
  end
end

function M.CaseRouteToLineList(StageID, PreLineResult, PostLineResult)
  local out = {}
  local dedupSet = {}
  M._AppendMergedLineGroup(out, dedupSet, StageID, PreLineResult)
  M._AppendMergedLineGroup(out, dedupSet, StageID, PostLineResult)
  return out
end

function M.BuildCaseUIData(CaseObj, caseSys, routeDataSys)
  local clueCfgMap, conclusionCfgMap = M.GetBoardCfgMaps()
  local ClueDataMap = {}
  local ConclusionDataMap = {}
  local LineList = {}
  local AddBtnNodeMap = {}
  local AddBtnUnlockClues = {}
  local UnlockedStage = select(1, CaseObj:RefreshCaseInfo())
  local AdvancedStageSet, InProgressStageSet = M.EvaluateClientStageGroup(CaseObj, caseSys, routeDataSys)
  local onBoardState = caseSys.SubModuleConfig.ClueState.OnBoard
  local LockedStageSet = {}
  do
    local stageCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
    for _, stageCfg in ipairs(UnlockedStage or {}) do
      M._TryLockStage(LockedStageSet, stageCfgMap, CaseObj, onBoardState, stageCfg and stageCfg.ID)
    end
    for stageId, _ in pairs(InProgressStageSet or {}) do
      M._TryLockStage(LockedStageSet, stageCfgMap, CaseObj, onBoardState, stageId)
    end
    for stageId, _ in pairs(AdvancedStageSet or {}) do
      M._TryLockStage(LockedStageSet, stageCfgMap, CaseObj, onBoardState, stageId)
    end
  end
  local NodeStageList = {}
  local nodeStageSet = {}
  for _, StageCfg in ipairs(UnlockedStage or {}) do
    local stageId = StageCfg and StageCfg.ID
    if stageId and LockedStageSet[stageId] then
    elseif (not stageId or InProgressStageSet and not InProgressStageSet[stageId]) and not nodeStageSet[stageId] then
      nodeStageSet[stageId] = true
      NodeStageList[#NodeStageList + 1] = StageCfg
    end
  end
  if AdvancedStageSet then
    local stageCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
    for stageId in pairs(AdvancedStageSet) do
      if stageId and LockedStageSet[stageId] then
      elseif not nodeStageSet[stageId] then
        local stageCfg = stageCfgMap and stageCfgMap[stageId]
        if stageCfg then
          nodeStageSet[stageId] = true
          NodeStageList[#NodeStageList + 1] = stageCfg
        end
      end
    end
  end
  local clueIdSet = M.BuildBoardClueIdSet(CaseObj, NodeStageList)
  if next(LockedStageSet) then
    local stageCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
    for stageId in pairs(LockedStageSet) do
      local stageCfg = stageCfgMap and stageCfgMap[stageId]
      for _, cid in ipairs(stageCfg and stageCfg.ClueIDList or {}) do
        local ClueObj = CaseObj.Clues[cid]
        if not ClueObj or ClueObj.ClueState ~= onBoardState then
          clueIdSet[cid] = nil
        end
      end
    end
  end
  local stageNodeMapInProgress = {}
  if InProgressStageSet then
    for stageId, _ in pairs(InProgressStageSet) do
      if not LockedStageSet[stageId] then
        stageNodeMapInProgress[stageId] = true
      end
    end
  end
  local StageNodeMap = M.ResolveStageClueNodeMap(CaseObj, NodeStageList, clueIdSet, clueCfgMap, stageNodeMapInProgress)
  local StageClueNodesMap = M.ClueIdSetToNodesMap(clueIdSet)
  AddBtnNodeMap, AddBtnUnlockClues = M.RefreshAddBtn(CaseObj, caseSys, stageNodeMapInProgress)
  M.FillConclusionMap(ConclusionDataMap, NodeStageList, conclusionCfgMap)
  M.FillClueMap(ClueDataMap, clueIdSet, CaseObj, caseSys, clueCfgMap, AddBtnUnlockClues, StageNodeMap)
  local clueNodeDump = {}
  for nodeId, nodeData in pairs(ClueDataMap) do
    clueNodeDump[#clueNodeDump + 1] = string.format("%d(Clue%d,%s)", nodeId, nodeData.ClueID, nodeData.bOnBoard and "\228\184\138\230\157\191" or "\231\169\186\230\167\189")
  end
  table.sort(clueNodeDump)
  local addBtnDump = {}
  for aid, _ in pairs(AddBtnNodeMap) do
    addBtnDump[#addBtnDump + 1] = aid
  end
  table.sort(addBtnDump)
  _SP.Logger.LogFormat("[CBN_SLnSlot] BuildCaseUIData CaseID=%d \231\186\191\231\180\162\232\138\130\231\130\185\230\149\176=%d [%s] AddBtn=[%s]", CaseObj.CaseID, #clueNodeDump, table.concat(clueNodeDump, ","), table.concat(addBtnDump, ","))
  if routeDataSys and routeDataSys.GetCaseRouteDataFromTableData then
    for _, StageCfg in ipairs(NodeStageList or {}) do
      local stageId = StageCfg.ID
      local hasPre = StageCfg.PreLineIDList and #StageCfg.PreLineIDList > 0
      local hasPost = StageCfg.PostLineIDList and #StageCfg.PostLineIDList > 0
      if stageId and (hasPre or hasPost) then
        local preList, postList = routeDataSys:GetCaseRouteDataFromTableData(CaseObj.CaseID, stageId)
        local newLines = M.CaseRouteToLineList(stageId, preList, postList)
        for _, ln in ipairs(newLines) do
          LineList[#LineList + 1] = ln
        end
      end
    end
  end
  return ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, StageClueNodesMap
end

return M
