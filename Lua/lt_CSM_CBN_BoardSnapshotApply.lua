local M = {}
local CaseRouteLineEdgeType = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_BoardDataAssembler").CaseRouteLineEdgeType
local UIAnimActions = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_UIAnimActions")
local ClueBoardLayout = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_ClutBoradNewLayout")
local CBNStates = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/FSM/lt_CSM_CBN_States")

function M.CopyAddBtnSparse(src)
  local o = {}
  if not src then
    return o
  end
  for k, v in pairs(src) do
    if v then
      o[k] = true
    end
  end
  return o
end

local function resolveAddBtnUnlockClueIds(addBtnId)
  local out = {}
  local stageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  if not stageTable then
    return out
  end
  for _, stageCfg in pairs(stageTable) do
    local addBtnList = stageCfg.AddButtonIDList
    if addBtnList then
      local list = type(addBtnList) == "table" and addBtnList or {addBtnList}
      for _, aid in ipairs(list) do
        if tonumber(aid) == addBtnId then
          local ul = stageCfg.UnlockClueID
          local ids = nil ~= ul and {ul} or {}
          for _, x in ipairs(ids) do
            out[tonumber(x)] = true
          end
          break
        end
      end
    end
  end
  return out
end

local function addBtnUnlockListContainsPutClue(addBtnId, putClueID)
  if nil == addBtnId or nil == putClueID then
    return false
  end
  local ul = resolveAddBtnUnlockClueIds(addBtnId)
  return ul[tonumber(putClueID)] == true
end

function M.MaybeFocusAddBtnUnlockedByPutClue(dynamic, putClueID, prevMap, newMap)
  if not (putClueID and dynamic) or not newMap then
    return
  end
  prevMap = prevMap or {}
  local candidates = {}
  for addBtnId, _ in pairs(newMap) do
    if newMap[addBtnId] and not prevMap[addBtnId] and addBtnUnlockListContainsPutClue(addBtnId, putClueID) then
      candidates[#candidates + 1] = addBtnId
    end
  end
  if 0 == #candidates then
    return
  end
  table.sort(candidates)
  local pick = candidates[1]
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] MaybeFocusAddBtnUnlockedByPutClue - PutClueID=%d -> AddBtnID=%d (candidates=%d)", putClueID, pick, #candidates)
  dynamic:FocusOnAddBtn(pick)
end

M.BoardSnapshotReason = {
  CluePut = "clue_put",
  StageAdvance = "stage_advance",
  CaseUpdate = "case_update",
  ClueUnlock = "clue_unlock"
}

local function lineDataEdgeKey(ld)
  return string.format("%d|%d|%d|%d", ld.StartNodeID or -1, ld.EndNodeID or -1, ld.EdgeType or 0, ld.StageID or 0)
end

local function maxSegmentCount(list)
  local m = 1
  for _, ld in ipairs(list) do
    local sc = ld.SegmentCount or 1
    if m < sc then
      m = sc
    end
  end
  return m
end

local function rebuildLineNodeMap(dynamic, LineList)
  dynamic.LineNodeMap = {}
  for _, LineData in pairs(LineList) do
    local s, e = LineData.StartNodeID, LineData.EndNodeID
    if nil ~= s and nil ~= e then
      dynamic.LineNodeMap[s] = dynamic.LineNodeMap[s] or {}
      dynamic.LineNodeMap[s][e] = true
    end
  end
end

local function showExistingNodesForStageDefer(lg, dynamic, ClueDataMap, ConclusionDataMap, existingIds, newSet, useShowNode)
  for nodeId, ClueData in pairs(ClueDataMap) do
    if ClueData then
      local widgetIdx = lg.ClueBoardNodeNameToIndex["Node_" .. tostring(nodeId)]
      if widgetIdx and existingIds[widgetIdx] and not newSet[widgetIdx] then
        if useShowNode then
          dynamic:ShowClueNode(ClueData.ClueID, ClueData.bOnBoard)
        else
          local wbp = dynamic:GetWidget("Node_" .. tostring(nodeId))
          if wbp then
            wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          end
        end
      end
    end
  end
  for nodeId, ConclusionData in pairs(ConclusionDataMap) do
    if ConclusionData then
      local widgetIdx = lg.ClueBoardNodeNameToIndex["Node_" .. tostring(nodeId)]
      if widgetIdx and existingIds[widgetIdx] and not newSet[widgetIdx] then
        if useShowNode then
          dynamic:ShowConclusionOrEndingNode(ConclusionData.ConclusionID)
        else
          local wbp = dynamic:GetWidget("Node_" .. tostring(nodeId))
          if wbp then
            wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          end
        end
      end
    end
  end
end

local function hideNodeNotInSnapshot(lo, nodeId, inData)
  if inData then
    return
  end
  local wname = "Node_" .. tostring(nodeId)
  local nodeObj = lo:GetWidgetObj(wname)
  if not nodeObj or not nodeObj.WidgetBP then
    return
  end
  if nodeObj.UnbindBoardNodePresentationBinds then
    nodeObj:UnbindBoardNodePresentationBinds()
  end
  nodeObj.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

local function resolveNodeState(lg, nodeId)
  if nil == nodeId then
    return nil
  end
  local key = 0 == nodeId and "MainStage" or "Node_" .. tostring(nodeId)
  local widgetIdx = lg.ClueBoardNodeNameToIndex[key]
  if not widgetIdx then
    return nil
  end
  return lg.ClueBoardWidgetCache[widgetIdx]
end

local function syncMarkStageAdvanceNewNodes(lg, dynamic, ClueDataMap, ConclusionDataMap)
  local existingIds = dynamic._UIAnimExistingNodeIds or {}
  local newSet = dynamic._UIAnimNewNodeWidgetIndices
  if not lg.ClueBoardNodeNameToIndex then
    return
  end
  local silent = dynamic._UIAnimSilentEmptyNodeWidgetIndices or {}
  dynamic._UIAnimSilentEmptyNodeWidgetIndices = silent
  for name, widx in pairs(lg.ClueBoardNodeNameToIndex) do
    if not existingIds[widx] then
      local nodeId = tonumber(name:match("^Node_(%d+)$"))
      if nodeId then
        local clueData = ClueDataMap and ClueDataMap[nodeId]
        if clueData then
          if clueData.bOnBoard == false then
            silent[widx] = true
            newSet[widx] = nil
            local nodeState = resolveNodeState(lg, nodeId)
            if nodeState and nodeState.WidgetBP then
              nodeState.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
            end
          else
            newSet[widx] = true
            local nodeState = resolveNodeState(lg, nodeId)
            if nodeState and nodeState.WidgetBP then
              nodeState.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
            end
          end
        elseif ConclusionDataMap and ConclusionDataMap[nodeId] then
          newSet[widx] = true
          local nodeState = resolveNodeState(lg, nodeId)
          if nodeState and nodeState.WidgetBP then
            nodeState.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
          end
        end
      end
    end
  end
end

local function buildTailFadeApplyPresentation(lg, ClueDataMap, ConclusionDataMap)
  if not lg or not lg.ClueBoardNodeNameToIndex then
    return nil
  end
  local dynamic = lg._BoardDynamic
  return function(nodeState)
    local nodeId = nodeState.NodeName and tonumber(nodeState.NodeName)
    if not nodeId then
      return false
    end
    local bp = nodeState.WidgetBP
    local clueData = ClueDataMap and ClueDataMap[nodeId]
    if clueData and clueData.ClueID and nodeState.OnCluePresentationFromLayout then
      nodeState:ReplaceBoardPresentationOnWidgetShowBind(nodeState, nodeState.OnCluePresentationFromLayout, dynamic, clueData.ClueID, clueData.bOnBoard, nodeId)
      nodeState:OnCluePresentationFromLayout(bp, dynamic, clueData.ClueID, clueData.bOnBoard, nodeId)
      return true
    end
    local conData = ConclusionDataMap and ConclusionDataMap[nodeId]
    if not conData or not conData.ConclusionID then
      return false
    end
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable, conData.ConclusionID)
    local fin = row and row.IsFinalConclusion
    local bFinal = true == fin or 1 == fin
    if bFinal and nodeState.OnEndingPresentationFromLayout then
      nodeState:ReplaceBoardPresentationOnWidgetShowBind(nodeState, nodeState.OnEndingPresentationFromLayout, dynamic, conData.ConclusionID, nodeId)
      nodeState:OnEndingPresentationFromLayout(bp, dynamic, conData.ConclusionID, nodeId)
      return true
    end
    if not bFinal and nodeState.OnConclusionPresentationFromLayout then
      nodeState:ReplaceBoardPresentationOnWidgetShowBind(nodeState, nodeState.OnConclusionPresentationFromLayout, dynamic, conData.ConclusionID, nodeId)
      nodeState:OnConclusionPresentationFromLayout(bp, dynamic, conData.ConclusionID, nodeId)
      return true
    end
    return false
  end
end

local function collectRemainingNewNodesForFadeIn(lg, dynamic, fadeinDone)
  local newNodes = {}
  local newSet = dynamic._UIAnimNewNodeWidgetIndices
  if not (newSet and lg) or not lg.ClueBoardNodeNameToIndex then
    return newNodes
  end
  local idxToNodeId = {}
  for name, widx in pairs(lg.ClueBoardNodeNameToIndex) do
    local nodeId = tonumber(name:match("^Node_(%d+)$"))
    if nodeId then
      idxToNodeId[widx] = nodeId
    end
  end
  for widx, _ in pairs(newSet) do
    local nodeId = idxToNodeId[widx]
    if nodeId and not fadeinDone[nodeId] and (not dynamic._UIAnimLineDrawEndNodeIds or not dynamic._UIAnimLineDrawEndNodeIds[nodeId]) then
      local nodeState = lg.ClueBoardWidgetCache and lg.ClueBoardWidgetCache[widx]
      if nodeState then
        newNodes[widx] = nodeState
      end
    end
  end
  return newNodes
end

local function calcCenterFromNodes(nodes)
  local sx, sy, count = 0, 0, 0
  for _, nodeState in pairs(nodes) do
    sx = sx + nodeState.PositionX
    sy = sy + nodeState.PositionY
    count = count + 1
  end
  if count > 0 then
    return UE.FVector2D(sx / count, sy / count)
  end
  return nil
end

local function calcPutClueFocusCenter(lg, dynamic, ClueDataMap)
  local putClueId = dynamic._PendingStageAdvanceID
  if not putClueId or putClueId <= 0 then
    return nil
  end
  for nodeId, clueData in pairs(ClueDataMap or {}) do
    if clueData and clueData.ClueID == putClueId then
      local nodeState = resolveNodeState(lg, nodeId)
      if nodeState then
        return UE.FVector2D(nodeState.PositionX + nodeState:Width() * 0.5, nodeState.PositionY)
      end
    end
  end
  return nil
end

local function calcAddBtnCenter(lg, addBtnIds)
  local sx, sy, count = 0, 0, 0
  local seenNode = {}
  for _, addBtnId in ipairs(addBtnIds) do
    local layoutNode = ClueBoardLayout.ResolveAddBtnLayoutNodeId(addBtnId)
    if layoutNode and not seenNode[layoutNode] then
      seenNode[layoutNode] = true
      local key = "Node_" .. tostring(layoutNode)
      local widgetIdx = lg.ClueBoardNodeNameToIndex[key]
      if widgetIdx then
        local nodeState = lg.ClueBoardWidgetCache[widgetIdx]
        if nodeState then
          sx = sx + nodeState.PositionX + 100
          sy = sy + nodeState.PositionY - 10
          count = count + 1
        end
      end
    end
  end
  if count > 0 then
    return UE.FVector2D(sx / count, sy / count)
  end
  return nil
end

local function calcTailFocusCenter(nodes)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local rankEnding, rankConclusion = eBoardNodeType.Ending, eBoardNodeType.Conclusion
  local bestRank = 0
  local sx, sy, count = 0, 0, 0
  local allSx, allSy, allCount = 0, 0, 0
  for widx, nodeState in pairs(nodes) do
    if nodeState then
      allSx = allSx + nodeState.PositionX
      allSy = allSy + nodeState.PositionY
      allCount = allCount + 1
      local rank = 0
      if nodeState.WidgetType == rankEnding then
        rank = 3
      elseif nodeState.WidgetType == rankConclusion then
        rank = 2
      else
        rank = 1
      end
      if bestRank < rank then
        bestRank = rank
        sx, sy, count = nodeState.PositionX, nodeState.PositionY, 1
      elseif rank == bestRank then
        sx = sx + nodeState.PositionX
        sy = sy + nodeState.PositionY
        count = count + 1
      end
    end
  end
  if bestRank > 0 and count > 0 then
    return UE.FVector2D(sx / count, sy / count)
  end
  if allCount > 0 then
    return UE.FVector2D(allSx / allCount, allSy / allCount)
  end
  return nil
end

local function notifyLineAnimOrchestrator(dynamic, lineList)
  if not lineList then
    return
  end
  local reason = dynamic._PendingSnapshotReason or M.BoardSnapshotReason.CaseUpdate
  local R = M.BoardSnapshotReason
  local cid = dynamic.CaseID
  if dynamic._LineListEdgeSetCaseID ~= cid then
    dynamic._PrevLineListEdgeSet = nil
    dynamic._LineListEdgeSetCaseID = cid
  end
  local currentSet = {}
  for _, ld in pairs(lineList) do
    currentSet[lineDataEdgeKey(ld)] = true
  end
  local newEdgeCount
  if reason == R.StageAdvance and dynamic._PrevLineListEdgeSet then
    newEdgeCount = 0
    for k, _ in pairs(currentSet) do
      if not dynamic._PrevLineListEdgeSet[k] then
        newEdgeCount = newEdgeCount + 1
      end
    end
  end
  dynamic._PrevLineListEdgeSet = currentSet
  local b1, b2 = {}, {}
  for _, ld in pairs(lineList) do
    local et = ld.EdgeType or 1
    if et == CaseRouteLineEdgeType.PreLine then
      b1[#b1 + 1] = ld
    elseif et == CaseRouteLineEdgeType.PostLine then
      b2[#b2 + 1] = ld
    end
  end
  if nil ~= newEdgeCount then
    _SP.Logger.LogFormat("[CBN_LineAnimOrch] reason=%s PreLine=%d PostLine=%d maxSeg=(%d,%d) stageAdvanceNewEdges=%d", tostring(reason), #b1, #b2, maxSegmentCount(b1), maxSegmentCount(b2), newEdgeCount)
  else
    _SP.Logger.LogFormat("[CBN_LineAnimOrch] reason=%s PreLine=%d PostLine=%d maxSeg=(%d,%d)", tostring(reason), #b1, #b2, maxSegmentCount(b1), maxSegmentCount(b2))
  end
end

function M.GetSnapMaps(dynamic, CaseID)
  local ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap
  local bd = dynamic:_GetBoardDataSys()
  if bd and bd.GetSnapshot then
    local snap = bd:GetSnapshot(CaseID)
    if snap then
      ClueDataMap = snap.ClueDataMap
      ConclusionDataMap = snap.ConclusionDataMap
      LineList = snap.LineList
      AddBtnNodeMap = snap.AddBtnNodeMap
    end
  end
  return ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap
end

function M.ClueMapOnlyPut(ClueDataMap, PutClueID)
  local out = {}
  for nodeId, clueData in pairs(ClueDataMap or {}) do
    if clueData and clueData.ClueID == PutClueID then
      out[nodeId] = clueData
      break
    end
  end
  return out
end

function M.FilterClueExisting(dynamic, ClueDataMap)
  local lg = dynamic.LayoutMgr
  if not lg or not lg.IsClueSlotCreated then
    return {}
  end
  local out = {}
  for nodeId, clueData in pairs(ClueDataMap or {}) do
    if clueData and lg:IsClueSlotCreated(nodeId) then
      out[nodeId] = clueData
    end
  end
  return out
end

function M.RebuildOnBoardCache(dynamic, CaseID, ClueDataMap)
  dynamic._BoardClueOnBoardCache = dynamic._BoardClueOnBoardCache or {}
  local t = {}
  for _, ClueData in pairs(ClueDataMap or {}) do
    if ClueData.ClueID ~= nil then
      t[ClueData.ClueID] = ClueData.bOnBoard
    end
  end
  dynamic._BoardClueOnBoardCache[CaseID] = t
end

function M._HideBoardNodeSlotsNotInSnapshot(dynamic, ClueDataMap, ConclusionDataMap)
  ClueDataMap = ClueDataMap or {}
  ConclusionDataMap = ConclusionDataMap or {}
  local lo = dynamic.LayoutMgr
  if not lo then
    return
  end
  for nodeId, _ in pairs(lo._CreatedClueNodeIds or {}) do
    hideNodeNotInSnapshot(lo, nodeId, nil ~= ClueDataMap[nodeId])
  end
  for nodeId, _ in pairs(lo._CreatedConclusionNodeIds or {}) do
    hideNodeNotInSnapshot(lo, nodeId, nil ~= ConclusionDataMap[nodeId])
  end
  for nodeId, _ in pairs(lo._CreatedEndingNodeIds or {}) do
    hideNodeNotInSnapshot(lo, nodeId, nil ~= ConclusionDataMap[nodeId])
  end
end

function M.ApplySnapFull(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, bIncludeMainStage, bAddBtnCloseNoAnim)
  ClueDataMap = ClueDataMap or {}
  ConclusionDataMap = ConclusionDataMap or {}
  LineList = LineList or {}
  AddBtnNodeMap = AddBtnNodeMap or {}
  dynamic._CachedLineListForConnections = nil
  if dynamic.LayoutMgr then
    dynamic.LayoutMgr:ApplySnapshotToLayout({
      ClueDataMap = ClueDataMap,
      ConclusionDataMap = ConclusionDataMap,
      LineList = LineList,
      AddBtnNodeMap = AddBtnNodeMap
    })
  end
  rebuildLineNodeMap(dynamic, LineList)
  local lg = dynamic.LayoutMgr
  for nodeId, ClueData in pairs(ClueDataMap) do
    local ClueID = ClueData.ClueID
    if ClueData.bOnBoard and lg and lg.ClueBoardNodeNameToIndex then
      local widx = lg.ClueBoardNodeNameToIndex["Node_" .. tostring(nodeId)]
      local st = widx and lg.ClueBoardWidgetCache and lg.ClueBoardWidgetCache[widx]
      if st and st.MarkBoardFillingPresented then
        st:MarkBoardFillingPresented(ClueID)
      end
    end
    dynamic:ShowClueNode(ClueID, ClueData.bOnBoard)
  end
  for _, ConclusionData in pairs(ConclusionDataMap) do
    dynamic:ShowConclusionOrEndingNode(ConclusionData.ConclusionID)
  end
  M._HideBoardNodeSlotsNotInSnapshot(dynamic, ClueDataMap, ConclusionDataMap)
  if false ~= bIncludeMainStage then
    dynamic:InitMainStageWidget()
  end
  dynamic:InitAddBtns(AddBtnNodeMap, true == bAddBtnCloseNoAnim)
  dynamic._PrevAddBtnNodeMap = M.CopyAddBtnSparse(AddBtnNodeMap)
  dynamic:ShowAllSavePointNodes()
  dynamic._CachedLineListForConnections = LineList
  if dynamic._StageAdvanceUIAnimPending then
    notifyLineAnimOrchestrator(dynamic, LineList)
  else
    dynamic._DisplayedLineSegmentKeys = nil
    dynamic._DisplayedLogicalLinePairKeys = nil
    dynamic._PrevDisplayedSegmentKeys = nil
    dynamic._LineAnimOnlyNewSegments = nil
    dynamic._LogicalConnectionNodeState:RefreshLogicalConnectionsFromLineList(LineList)
    notifyLineAnimOrchestrator(dynamic, LineList)
  end
  M.RebuildOnBoardCache(dynamic, dynamic.CaseID, ClueDataMap)
end

function M.ApplySnapAfterPut(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID, bDeferConclusionAddBtn)
  ClueDataMap = ClueDataMap or {}
  ConclusionDataMap = ConclusionDataMap or {}
  LineList = LineList or {}
  AddBtnNodeMap = AddBtnNodeMap or {}
  dynamic._CachedLineListForConnections = nil
  local prevAddBtnSnap = M.CopyAddBtnSparse(dynamic._PrevAddBtnNodeMap)
  if dynamic.LayoutMgr then
    if bDeferConclusionAddBtn then
      local clueLayout = M.ClueMapOnlyPut(ClueDataMap, PutClueID)
      dynamic.LayoutMgr:ApplySnapshotToLayout({
        ClueDataMap = clueLayout,
        ConclusionDataMap = {},
        LineList = LineList,
        AddBtnNodeMap = {}
      })
    else
      dynamic.LayoutMgr:ApplySnapshotToLayout({
        ClueDataMap = ClueDataMap,
        ConclusionDataMap = ConclusionDataMap,
        LineList = LineList,
        AddBtnNodeMap = AddBtnNodeMap
      })
    end
  end
  rebuildLineNodeMap(dynamic, LineList)
  local caseId = dynamic.CaseID
  local old = dynamic._BoardClueOnBoardCache and dynamic._BoardClueOnBoardCache[caseId]
  local toRefresh = {}
  for _, ClueData in pairs(ClueDataMap) do
    local cid = ClueData.ClueID
    local b = ClueData.bOnBoard
    if not old or nil == old[cid] or old[cid] ~= b then
      toRefresh[cid] = b
    end
  end
  local putInMap = false
  for _, ClueData in pairs(ClueDataMap) do
    if ClueData.ClueID == PutClueID then
      toRefresh[PutClueID] = ClueData.bOnBoard
      putInMap = true
      break
    end
  end
  if not putInMap then
    toRefresh[PutClueID] = true
  end
  local lg = dynamic.LayoutMgr
  for cid, b in pairs(toRefresh) do
    if bDeferConclusionAddBtn then
      local nodeId = dynamic:_GetNodeByClueID(cid)
      if nodeId and lg and lg.IsClueSlotCreated and lg:IsClueSlotCreated(nodeId) then
        dynamic:ShowClueNode(cid, b)
      end
    else
      dynamic:ShowClueNode(cid, b)
    end
  end
  if not bDeferConclusionAddBtn then
    for _, ConclusionData in pairs(ConclusionDataMap) do
      dynamic:ShowConclusionOrEndingNode(ConclusionData.ConclusionID)
    end
    dynamic:InitAddBtns(AddBtnNodeMap)
    M.MaybeFocusAddBtnUnlockedByPutClue(dynamic, PutClueID, prevAddBtnSnap, AddBtnNodeMap)
    dynamic._PrevAddBtnNodeMap = M.CopyAddBtnSparse(AddBtnNodeMap)
    dynamic._CachedLineListForConnections = LineList
    dynamic._LogicalConnectionNodeState:RefreshLogicalConnectionsFromLineList(LineList)
    notifyLineAnimOrchestrator(dynamic, LineList)
  else
    dynamic._CachedLineListForConnections = LineList
  end
  dynamic:ShowAllSavePointNodes()
  M.RebuildOnBoardCache(dynamic, caseId, ClueDataMap)
end

function M.ApplySnapStageDeferCoalesce(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap)
  ClueDataMap = ClueDataMap or {}
  ConclusionDataMap = ConclusionDataMap or {}
  LineList = LineList or {}
  AddBtnNodeMap = AddBtnNodeMap or {}
  local lg = dynamic.LayoutMgr
  if lg then
    lg:ApplySnapshotToLayout({
      ClueDataMap = ClueDataMap,
      ConclusionDataMap = ConclusionDataMap,
      LineList = LineList,
      AddBtnNodeMap = AddBtnNodeMap
    })
  end
  dynamic._UIAnimPendingDotIndices = dynamic._UIAnimPendingDotIndices or {}
  if lg and lg.RefreshLineAnchorDotsFromLineList then
    lg:RefreshLineAnchorDotsFromLineList(LineList)
  end
  local newLineStartNodeNames = {}
  local newLineEndNodeNames = {}
  do
    local hasPendingStage = dynamic._PendingStageAdvanceID ~= nil or nil ~= dynamic._PendingStageAdvanceIDSet and nil ~= next(dynamic._PendingStageAdvanceIDSet)
    if hasPendingStage then
      for _, ld in pairs(LineList) do
        local isNewLine = M.LineStageBelongsToPendingAdvanceSet(dynamic, ld.StageID)
        if isNewLine then
          if nil ~= ld.StartNodeID and ld.StartNodeID >= 0 then
            newLineStartNodeNames[0 == ld.StartNodeID and "MainStage" or tostring(ld.StartNodeID)] = true
          end
          if nil ~= ld.EndNodeID and ld.EndNodeID >= 0 then
            newLineEndNodeNames[0 == ld.EndNodeID and "MainStage" or tostring(ld.EndNodeID)] = true
          end
        end
      end
    end
  end
  if lg and lg.DotToWidgetObjCache then
    for _, nodeObj in pairs(lg.DotToWidgetObjCache) do
      local nodeName = tostring(nodeObj.NodeName or "")
      local isLineStart = newLineStartNodeNames[nodeName]
      local isLineEnd = newLineEndNodeNames[nodeName]
      if isLineStart then
        local postDot = nodeObj:GetPostDot()
        if postDot then
          postDot:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        if nodeObj.PostDotIndex then
          dynamic._UIAnimPendingDotIndices[nodeObj.PostDotIndex] = true
        end
      end
      if isLineEnd then
        local preDot = nodeObj:GetPreDot()
        if preDot then
          preDot:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        if nodeObj.PreDotIndex then
          dynamic._UIAnimPendingDotIndices[nodeObj.PreDotIndex] = true
        end
      end
      if isLineStart or isLineEnd then
        _SP.Logger.LogFormat("[CBN_DOT] Coalesce \230\138\152\229\143\160 node=%s asStart=%s asEnd=%s", nodeName, tostring(isLineStart and nil ~= nodeObj.PostDotIndex), tostring(isLineEnd and nil ~= nodeObj.PreDotIndex))
      end
    end
  end
  dynamic._CachedLineListForConnections = LineList
  notifyLineAnimOrchestrator(dynamic, LineList)
  dynamic._UIAnimNewNodeWidgetIndices = dynamic._UIAnimNewNodeWidgetIndices or {}
  if lg then
    syncMarkStageAdvanceNewNodes(lg, dynamic, ClueDataMap, ConclusionDataMap)
  end
  local newSet = dynamic._UIAnimNewNodeWidgetIndices
  local existingIds = dynamic._UIAnimExistingNodeIds or {}
  if lg then
    showExistingNodesForStageDefer(lg, dynamic, ClueDataMap, ConclusionDataMap, existingIds, newSet, false)
  end
  M._HideBoardNodeSlotsNotInSnapshot(dynamic, ClueDataMap, ConclusionDataMap)
  local prevAddBtnMap = M.CopyAddBtnSparse(dynamic._PrevAddBtnNodeMap)
  local mergedAddBtnIds = dynamic._UIAnimNewAddBtnIds or {}
  for addBtnId, v in pairs(AddBtnNodeMap) do
    if v and not prevAddBtnMap[addBtnId] then
      mergedAddBtnIds[#mergedAddBtnIds + 1] = addBtnId
    end
  end
  dynamic._UIAnimNewAddBtnIds = mergedAddBtnIds
  rebuildLineNodeMap(dynamic, LineList)
  dynamic:ShowAllSavePointNodes()
  M.RebuildOnBoardCache(dynamic, dynamic.CaseID, ClueDataMap)
  dynamic._StageAdvanceUIAnimPending = true
end

function M.ApplySnapStageDefer(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap)
  if dynamic._StageAdvanceUIAnimPending then
    M.ApplySnapStageDeferCoalesce(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap)
    return
  end
  ClueDataMap = ClueDataMap or {}
  ConclusionDataMap = ConclusionDataMap or {}
  LineList = LineList or {}
  AddBtnNodeMap = AddBtnNodeMap or {}
  local lg = dynamic.LayoutMgr
  local existingIndices = {}
  if lg and lg.ClueBoardNodeNameToIndex then
    for _, idx in pairs(lg.ClueBoardNodeNameToIndex) do
      existingIndices[idx] = true
    end
  end
  dynamic._UIAnimExistingNodeIds = existingIndices
  dynamic._UIAnimNewNodeWidgetIndices = {}
  local existingLineIndices = {}
  if dynamic._LogicalConnectionIndices then
    for _, idx in ipairs(dynamic._LogicalConnectionIndices) do
      existingLineIndices[idx] = true
    end
  end
  dynamic._UIAnimExistingLineIndices = existingLineIndices
  dynamic._EstablishedLineWidgetIndices = {}
  for idx, _ in pairs(existingLineIndices) do
    dynamic._EstablishedLineWidgetIndices[idx] = true
  end
  dynamic._UIAnimPendingLineAnimIndices = {}
  dynamic._UIAnimRevealedEndNodeIds = {}
  dynamic._DeferFlushStageAdvanceUntilLineAnims = false
  dynamic._UIAnimCenterSeenNodeIds = {}
  dynamic._PendingUIAnimLineDrawStepCount = 0
  local lc = dynamic._LogicalConnectionNodeState
  local displayed = {}
  if lc and lg and lg.ClueBoardNodeNameToIndex then
    for _, ld in pairs(LineList) do
      local s, e = ld.StartNodeID, ld.EndNodeID
      local sw = 0 == s and "MainStage" or "Node_" .. tostring(s)
      local ew = 0 == e and "MainStage" or "Node_" .. tostring(e)
      local si = lg.ClueBoardNodeNameToIndex[sw]
      local ei = lg.ClueBoardNodeNameToIndex[ew]
      if si and existingIndices[si] and ei and existingIndices[ei] then
        local keys = lc:SnapshotSegmentKeysForLineData(ld)
        for k, _ in pairs(keys) do
          displayed[k] = true
        end
      end
    end
  end
  dynamic._DisplayedLineSegmentKeys = displayed
  if dynamic.bInUIAnimState then
    dynamic._SuppressStageAdvanceFlushOnUIAnimExit = true
  end
  local panel = dynamic.WidgetBP and dynamic.WidgetBP.Board_ItemCreator_Panel
  if panel then
    dynamic._UIAnimOnItemShownHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(panel.OnItemShown, dynamic, dynamic.OnUIAnimItemShown)
  end
  if lg then
    lg:ApplySnapshotToLayout({
      ClueDataMap = ClueDataMap,
      ConclusionDataMap = ConclusionDataMap,
      LineList = LineList,
      AddBtnNodeMap = AddBtnNodeMap
    })
  end
  dynamic._UIAnimAllNodesCreated = true
  if lg then
    syncMarkStageAdvanceNewNodes(lg, dynamic, ClueDataMap, ConclusionDataMap)
  end
  dynamic._UIAnimPendingDotIndices = {}
  dynamic._UIAnimLineDrawVisibleDotIndices = {}
  if lg and lg.RefreshLineAnchorDotsFromLineList then
    lg:RefreshLineAnchorDotsFromLineList(LineList)
  end
  local newLineStartNodeNames = {}
  local newLineEndNodeNames = {}
  do
    local hasPendingStage = dynamic._PendingStageAdvanceID ~= nil or nil ~= dynamic._PendingStageAdvanceIDSet and nil ~= next(dynamic._PendingStageAdvanceIDSet)
    if hasPendingStage then
      for _, ld in pairs(LineList) do
        local isNewLine = M.LineStageBelongsToPendingAdvanceSet(dynamic, ld.StageID)
        if isNewLine then
          if ld.StartNodeID ~= nil and ld.StartNodeID >= 0 then
            newLineStartNodeNames[0 == ld.StartNodeID and "MainStage" or tostring(ld.StartNodeID)] = true
          end
          if ld.EndNodeID ~= nil and ld.EndNodeID >= 0 then
            newLineEndNodeNames[0 == ld.EndNodeID and "MainStage" or tostring(ld.EndNodeID)] = true
          end
          _SP.Logger.LogFormat("[CBN_DOT] StageDefer \232\174\161\229\133\165\230\150\176\231\186\191\231\171\175\231\130\185 line stage=%s %s->%s edge=%s", tostring(ld.StageID or 0), tostring(ld.StartNodeID or 0), tostring(ld.EndNodeID or 0), tostring(ld.EdgeType or 1))
        end
      end
    end
  end
  if lg and lg.DotToWidgetObjCache then
    for _, nodeObj in pairs(lg.DotToWidgetObjCache) do
      local nodeName = tostring(nodeObj.NodeName or "")
      local isLineStart = newLineStartNodeNames[nodeName]
      local isLineEnd = newLineEndNodeNames[nodeName]
      if isLineStart then
        local postDot = nodeObj:GetPostDot()
        if postDot then
          postDot:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        if nodeObj.PostDotIndex then
          dynamic._UIAnimPendingDotIndices[nodeObj.PostDotIndex] = true
        end
      end
      if isLineEnd then
        local preDot = nodeObj:GetPreDot()
        if preDot then
          preDot:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        if nodeObj.PreDotIndex then
          dynamic._UIAnimPendingDotIndices[nodeObj.PreDotIndex] = true
        end
      end
      if isLineStart or isLineEnd then
        _SP.Logger.LogFormat("[CBN_DOT] StageDefer \230\138\152\229\143\160 node=%s asStart=%s asEnd=%s", nodeName, tostring(isLineStart and nil ~= nodeObj.PostDotIndex), tostring(isLineEnd and nil ~= nodeObj.PreDotIndex))
      end
    end
  end
  dynamic._CachedLineListForConnections = LineList
  notifyLineAnimOrchestrator(dynamic, LineList)
  local newSet = dynamic._UIAnimNewNodeWidgetIndices
  local existingIds = dynamic._UIAnimExistingNodeIds or {}
  if lg then
    showExistingNodesForStageDefer(lg, dynamic, ClueDataMap, ConclusionDataMap, existingIds, newSet, false)
  end
  M._HideBoardNodeSlotsNotInSnapshot(dynamic, ClueDataMap, ConclusionDataMap)
  local prevAddBtnMap = M.CopyAddBtnSparse(dynamic._PrevAddBtnNodeMap)
  local newAddBtnIds = {}
  for addBtnId, v in pairs(AddBtnNodeMap) do
    if v and not prevAddBtnMap[addBtnId] then
      newAddBtnIds[#newAddBtnIds + 1] = addBtnId
    end
  end
  local addBtnHandler = dynamic._BoardHandlers and dynamic._BoardHandlers.AddBtn
  if addBtnHandler then
    for addBtnId, _ in pairs(dynamic.AddBtnMap or {}) do
      if not AddBtnNodeMap[addBtnId] then
        addBtnHandler:CloseAddBtn(addBtnId)
      end
    end
    for addBtnId, v in pairs(dynamic._PrevAddBtnNodeMap or {}) do
      if v and not AddBtnNodeMap[addBtnId] then
        addBtnHandler:CloseAddBtn(addBtnId)
      end
    end
  end
  dynamic._UIAnimNewAddBtnIds = newAddBtnIds
  rebuildLineNodeMap(dynamic, LineList)
  dynamic:ShowAllSavePointNodes()
  M.RebuildOnBoardCache(dynamic, dynamic.CaseID, ClueDataMap)
  dynamic._StageAdvanceUIAnimPending = true
end

function M._CountKeys(t)
  local n = 0
  for _ in pairs(t) do
    n = n + 1
  end
  return n
end

local function linePairKey(ld)
  return tostring(ld.StartNodeID or 0) .. "_" .. tostring(ld.EndNodeID or 0)
end

function M.LineStageBelongsToPendingAdvanceSet(dynamic, ldStageID)
  if not ldStageID or ldStageID <= 0 then
    return false
  end
  local pendingSet = dynamic._PendingStageAdvanceIDSet
  if pendingSet and pendingSet[ldStageID] then
    return true
  end
  local pendingId = dynamic._PendingStageAdvanceID
  if pendingId and pendingId == ldStageID then
    return true
  end
  local stageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  local row = stageTable and stageTable[ldStageID]
  if row and row.ServerStageID and row.ServerStageID > 0 then
    if pendingSet and pendingSet[row.ServerStageID] then
      return true
    end
    if pendingId and pendingId == row.ServerStageID then
      return true
    end
  end
  return false
end

function M.CollectQueuedLineDrawPairsByEdge(dynamic)
  local byEdge = {}
  for _, step in ipairs(dynamic._PendingUIAnimStepList or {}) do
    for _, act in ipairs(step) do
      if act._lineList and act._edgeType then
        local et = act._edgeType
        byEdge[et] = byEdge[et] or {}
        for _, ld in ipairs(act._lineList) do
          byEdge[et][linePairKey(ld)] = true
        end
      end
    end
  end
  return byEdge
end

function M.CollectQueuedLineDrawSegmentKeys(dynamic, lc)
  local keys = {}
  if not lc then
    return keys
  end
  for _, step in ipairs(dynamic._PendingUIAnimStepList or {}) do
    for _, act in ipairs(step) do
      if act._lineList then
        for _, ld in ipairs(act._lineList) do
          local lk = lc:SnapshotSegmentKeysForLineData(ld)
          for k, _ in pairs(lk) do
            keys[k] = true
          end
        end
      end
    end
  end
  return keys
end

function M._RevealLineDot(dynamic, lg, nodeName, dotKind)
  local nodeObj = dynamic:GetWidgetObj(nodeName)
  local dotIdx = nodeObj and ("pre" == dotKind and nodeObj.PreDotIndex or nodeObj.PostDotIndex)
  if dotIdx then
    dynamic._UIAnimLineDrawVisibleDotIndices[dotIdx] = true
    if dynamic._UIAnimPendingDotIndices then
      dynamic._UIAnimPendingDotIndices[dotIdx] = nil
    end
    if lg and lg._FlushPendingItemShown then
      lg:_FlushPendingItemShown(dotIdx)
    end
  end
  if dynamic.ShowUIAnimLineDotForNode then
    dynamic:ShowUIAnimLineDotForNode(nodeName, dotKind)
  end
  local dotW = "pre" == dotKind and dynamic:GetWidgetPreDot(nodeName) or dynamic:GetWidgetPostDot(nodeName)
  if dotW then
    dotW:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

local function showAllLineAnchorDotsForFlush(dynamic, lineList, lg)
  dynamic._UIAnimLineDrawVisibleDotIndices = dynamic._UIAnimLineDrawVisibleDotIndices or {}
  for _, LineData in pairs(lineList or {}) do
    local swName = 0 == LineData.StartNodeID and "MainStage" or "Node_" .. LineData.StartNodeID
    local ewName = 0 == LineData.EndNodeID and "MainStage" or "Node_" .. LineData.EndNodeID
    if LineData.EdgeType == CaseRouteLineEdgeType.PostLine then
      _SP.Logger.LogFormat("[CBN_POSTLINE] showAllLineAnchorDotsForFlush \230\143\173\231\164\186 postline %s->%s dot", tostring(LineData.StartNodeID or 0), tostring(LineData.EndNodeID or 0))
    end
    M._RevealLineDot(dynamic, lg, swName, "post")
    M._RevealLineDot(dynamic, lg, ewName, "pre")
  end
  local bendIndices = lg and lg._BendDotIndices
  if bendIndices then
    dynamic._UIAnimLineDrawVisibleDotIndices = dynamic._UIAnimLineDrawVisibleDotIndices or {}
    for widx, _ in pairs(bendIndices) do
      dynamic._UIAnimLineDrawVisibleDotIndices[widx] = true
      if dynamic._UIAnimPendingDotIndices then
        dynamic._UIAnimPendingDotIndices[widx] = nil
      end
      local pendingShown = lg._PendingItemShown
      local wbp = pendingShown and pendingShown[widx]
      if wbp then
        pendingShown[widx] = nil
        wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
  local collapsedWidgets = lg._CollapsedBendDotWidgets
  if collapsedWidgets then
    for widx, wbp in pairs(collapsedWidgets) do
      if dynamic._UIAnimLineDrawVisibleDotIndices and dynamic._UIAnimLineDrawVisibleDotIndices[widx] then
        wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if dynamic._UIAnimPendingDotIndices then
          dynamic._UIAnimPendingDotIndices[widx] = nil
        end
        dynamic._UIAnimLineDrawVisibleDotIndices[widx] = nil
      end
      collapsedWidgets[widx] = nil
    end
  end
end

function M.FlushDeferStageAdvanceUIAnim(dynamic)
  local lc = dynamic._LogicalConnectionNodeState
  if lc and lc.TryPlayUIAnimLineAnims then
    lc:TryPlayUIAnimLineAnims()
  end
  if lc and lc.HasPendingUIAnimLineAnims and lc:HasPendingUIAnimLineAnims() then
    dynamic._DeferFlushStageAdvanceUntilLineAnims = true
    return
  end
  dynamic._DeferFlushStageAdvanceUntilLineAnims = false
  local clueMap, _, lineList, addMap = M.GetSnapMaps(dynamic, dynamic.CaseID)
  local lg = dynamic.LayoutMgr
  if dynamic.RevealAllPendingUIAnimNewNodes then
    dynamic:RevealAllPendingUIAnimNewNodes()
  end
  if dynamic._UIAnimOnItemShownHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(dynamic._UIAnimOnItemShownHandle)
    dynamic._UIAnimOnItemShownHandle = nil
  end
  if lg and lg.RefreshLineAnchorDotsFromLineList then
    lg:RefreshLineAnchorDotsFromLineList(lineList)
  end
  if lc and lc.EnsureMissingSnapshotLinesDrawn and lineList then
    local added = lc:EnsureMissingSnapshotLinesDrawn(lineList)
    if added > 0 then
      if lc.SnapshotDisplayedSegmentKeysFromLineList then
        dynamic._DisplayedLineSegmentKeys = lc:SnapshotDisplayedSegmentKeysFromLineList(lineList)
      end
      lc:TryPlayUIAnimLineAnims()
      if lc.HasPendingUIAnimLineAnims and lc:HasPendingUIAnimLineAnims() then
        showAllLineAnchorDotsForFlush(dynamic, lineList, lg)
        dynamic._DeferFlushStageAdvanceUntilLineAnims = true
        return
      end
    end
  end
  local addBtnHandler = dynamic._BoardHandlers and dynamic._BoardHandlers.AddBtn
  if addBtnHandler then
    for addBtnId, _ in pairs(dynamic.AddBtnMap or {}) do
      if not addMap[addBtnId] then
        addBtnHandler:CloseAddBtn(addBtnId)
      end
    end
    for addBtnId, v in pairs(dynamic._PrevAddBtnNodeMap or {}) do
      if v and not addMap[addBtnId] then
        addBtnHandler:CloseAddBtn(addBtnId)
      end
    end
  end
  local newAddBtnIds = dynamic._UIAnimNewAddBtnIds or {}
  for _, addBtnId in ipairs(newAddBtnIds) do
    if addMap[addBtnId] then
      addBtnHandler:InitSingleAddBtn(addBtnId)
    end
  end
  dynamic._PrevAddBtnNodeMap = M.CopyAddBtnSparse(addMap or {})
  showAllLineAnchorDotsForFlush(dynamic, lineList, lg)
  notifyLineAnimOrchestrator(dynamic, lineList)
  dynamic._CachedLineListForConnections = lineList
  if dynamic.RevealAllPendingUIAnimNewNodes then
    dynamic:RevealAllPendingUIAnimNewNodes()
  end
  if dynamic.EnsureStageAdvanceLineWidgetsVisible then
    dynamic:EnsureStageAdvanceLineWidgetsVisible()
  end
  if lc and lc.SnapshotDisplayedSegmentKeysFromLineList then
    dynamic._DisplayedLineSegmentKeys = lc:SnapshotDisplayedSegmentKeysFromLineList(lineList)
  end
  dynamic._UIAnimExistingNodeIds = nil
  dynamic._UIAnimNewNodeWidgetIndices = nil
  local silent = dynamic._UIAnimSilentEmptyNodeWidgetIndices
  if silent then
    for name, widx in pairs(lg and lg.ClueBoardNodeNameToIndex or {}) do
      if silent[widx] then
        local nodeId = tonumber(name:match("^Node_(%d+)$"))
        local clueData = nodeId and clueMap and clueMap[nodeId]
        local nodeState = lg and lg.ClueBoardWidgetCache and lg.ClueBoardWidgetCache[widx]
        if clueData and clueData.ClueID and nodeState and nodeState.WidgetBP then
          dynamic:ShowClueNode(clueData.ClueID, false)
        elseif nodeState and nodeState.WidgetBP then
          nodeState.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
      end
    end
    dynamic._UIAnimSilentEmptyNodeWidgetIndices = nil
  end
  dynamic._UIAnimLineDrawEndNodeIds = nil
  dynamic._PendingUIAnimStepList = nil
  dynamic._UIAnimPendingLineAnimIndices = nil
  dynamic._UIAnimNewAddBtnIds = nil
  dynamic._UIAnimRevealedEndNodeIds = nil
  local flushedStageId = dynamic._PendingStageAdvanceID
  local flushedStageIdSet = dynamic._PendingStageAdvanceIDSet
  dynamic._PendingStageAdvanceID = nil
  dynamic._PendingStageAdvanceIDSet = nil
  dynamic._IsServerStageAdvancePending = nil
  if flushedStageIdSet and next(flushedStageIdSet) then
    dynamic._BuiltStageAdvanceIDSet = dynamic._BuiltStageAdvanceIDSet or {}
    for sid, _ in pairs(flushedStageIdSet) do
      dynamic._BuiltStageAdvanceIDSet[sid] = true
    end
  elseif flushedStageId and flushedStageId > 0 then
    dynamic._BuiltStageAdvanceIDSet = dynamic._BuiltStageAdvanceIDSet or {}
    dynamic._BuiltStageAdvanceIDSet[flushedStageId] = true
  end
  dynamic._StageAdvanceUIAnimPending = nil
  dynamic._UIAnimAllNodesCreated = nil
  dynamic._UIAnimExistingLineIndices = nil
  dynamic._UIAnimPendingDotIndices = nil
  dynamic._UIAnimLineDrawVisibleDotIndices = nil
  dynamic._DeferConclusionAddBtnUntilUIAnim = false
  dynamic._UIAnimCenterSeenNodeIds = nil
  dynamic._PendingUIAnimLineDrawStepCount = nil
  dynamic._StageGateBoundaryPos = nil
  local panel = dynamic.ViewModel and dynamic.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if panel and CBNStates.TryFinishUIAnimAfterDeferredStageFlush then
    CBNStates.TryFinishUIAnimAfterDeferredStageFlush(panel)
  end
  local sched = dynamic._AutoPutScheduler
  if sched then
    local caseData = dynamic.CaseSys and dynamic.CaseID and dynamic.CaseSys:GetCaseData(dynamic.CaseID)
    if caseData then
      sched:RefreshQueue(caseData)
    end
    sched:OnUIAnimIdleResumePump()
  end
end

function M.FlushDeferUIAnim(dynamic)
  local clueMap, conMap, lineList, addMap = M.GetSnapMaps(dynamic, dynamic.CaseID)
  if dynamic.LayoutMgr then
    dynamic.LayoutMgr:ApplySnapshotToLayout({
      ClueDataMap = clueMap or {},
      ConclusionDataMap = conMap or {},
      LineList = lineList,
      AddBtnNodeMap = addMap or {}
    })
  end
  local putClue = dynamic._PendingFocusAddBtnAfterPutClueID
  local caseId = dynamic.CaseID
  local old = dynamic._BoardClueOnBoardCache and dynamic._BoardClueOnBoardCache[caseId]
  local toRefresh = {}
  for _, ClueData in pairs(clueMap or {}) do
    local cid = ClueData.ClueID
    local b = ClueData.bOnBoard
    if not old or nil == old[cid] or old[cid] ~= b then
      toRefresh[cid] = b
    end
  end
  if putClue then
    for _, ClueData in pairs(clueMap or {}) do
      if ClueData.ClueID == putClue then
        toRefresh[putClue] = ClueData.bOnBoard
        break
      end
    end
    if nil == toRefresh[putClue] then
      toRefresh[putClue] = true
    end
  end
  for cid, b in pairs(toRefresh) do
    dynamic:ShowClueNode(cid, b)
  end
  for _, ConclusionData in pairs(conMap or {}) do
    dynamic:ShowConclusionOrEndingNode(ConclusionData.ConclusionID)
  end
  M._HideBoardNodeSlotsNotInSnapshot(dynamic, clueMap or {}, conMap or {})
  local prevAdd = M.CopyAddBtnSparse(dynamic._PrevAddBtnNodeMap)
  dynamic._PendingFocusAddBtnAfterPutClueID = nil
  dynamic:InitAddBtns(addMap or {})
  M.MaybeFocusAddBtnUnlockedByPutClue(dynamic, putClue, prevAdd, addMap or {})
  dynamic._PrevAddBtnNodeMap = M.CopyAddBtnSparse(addMap or {})
  dynamic._CachedLineListForConnections = lineList
  if not dynamic._StageAdvanceUIAnimPending then
    local lc = dynamic._LogicalConnectionNodeState
    local existingConn = #(dynamic._LogicalConnectionIndices or {})
    if lc and existingConn > 0 and lc.AllUnmergedSnapshotSegmentsDisplayed and lc:AllUnmergedSnapshotSegmentsDisplayed(lineList) then
      lc:SyncLogicalConnectionsFromLineList(lineList)
    else
      lc:RefreshLogicalConnectionsFromLineList(lineList)
    end
    notifyLineAnimOrchestrator(dynamic, lineList)
  end
  M.RebuildOnBoardCache(dynamic, dynamic.CaseID, clueMap)
  dynamic._DeferConclusionAddBtnUntilUIAnim = false
end

function M.ResolveSnapReason(reason, PutClueID)
  local R = M.BoardSnapshotReason
  return reason or nil ~= PutClueID and R.CluePut or R.CaseUpdate
end

function M.Snap_CaseOrUnlock(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID)
  dynamic._PendingFocusAddBtnAfterPutClueID = nil
  dynamic._DeferConclusionAddBtnUntilUIAnim = false
  if nil ~= PutClueID then
    M.ApplySnapAfterPut(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID, false)
  else
    M.ApplySnapFull(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, false, false)
  end
end

local function headInsertScenarioWaitStep(dynamic, stepList)
  stepList = stepList or {}
  local firstStep = stepList[1]
  if firstStep and not firstStep._bStageScenarioGateStep and firstStep[1] and firstStep[1]._bScenarioWaitAction then
    return stepList
  end
  local panel = dynamic.ViewModel and dynamic.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if not (panel and panel.IsScenarioGatingStageAdvance) or not panel:IsScenarioGatingStageAdvance() then
    return stepList
  end
  if not panel.GetClueScenarioPendingSID or not panel:GetClueScenarioPendingSID() then
    for _, step in ipairs(stepList) do
      if step and step._bStageScenarioGateStep then
        return stepList
      end
    end
  end
  local sid = panel.GetClueScenarioPendingSID and panel:GetClueScenarioPendingSID() or nil
  local waitAction = UIAnimActions.ScenarioWaitAction.New(panel, sid)
  local waitStep = {waitAction}
  table.insert(stepList, 1, waitStep)
  _SP.Logger.LogFormat("[CBN_ScenarioGate] Snap_StageAdv \229\164\180\230\143\146 ScenarioWaitAction step0 CaseID=%s StageID=%s clueScenario=%s stepN=%d", tostring(dynamic.CaseID or 0), tostring(dynamic._PendingStageAdvanceID or 0), tostring(sid), #stepList)
  return stepList
end

local function insertStageScenarioGateWaitStep(dynamic, prevStepsLen)
  if prevStepsLen <= 0 then
    return false
  end
  local stepList = dynamic._PendingUIAnimStepList
  if not stepList then
    return false
  end
  local boundaryPos = dynamic._StageGateBoundaryPos or prevStepsLen
  dynamic._StageGateBoundaryPos = nil
  if #stepList == boundaryPos then
    return false
  end
  local boundaryStep = stepList[boundaryPos + 1]
  if boundaryStep and boundaryStep._bStageScenarioGateStep then
    return false
  end
  local panel = dynamic.ViewModel and dynamic.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if not (panel and panel.PeekNextStageScenarioGate) or not panel.ConsumeNextStageScenarioGate then
    return false
  end
  local curStage = dynamic._PendingStageAdvanceID or 0
  local curServerStage = 0
  if curStage and curStage > 0 and dynamic.CaseSys then
    local cfgP = dynamic.CaseSys:GetCaseStageConfig_P(curStage)
    if cfgP then
      curServerStage = cfgP.ID or 0
    else
      local cfgC = dynamic.CaseSys:GetCaseStageConfig_C(curStage)
      if cfgC then
        curServerStage = cfgC.ServerStageID or 0
      end
    end
  end
  local gate = panel:PeekNextStageScenarioGate()
  if not (gate and gate.sid) or gate.sid <= 0 then
    return false
  end
  local gateServer = gate.serverStageID or 0
  if curServerStage > 0 and gateServer > 0 and gateServer == curServerStage then
    _SP.Logger.LogFormat("[CBN_ScenarioGate] \229\144\140\230\137\185 C+P \230\143\146\229\133\165\230\137\185\233\153\133\231\173\137\229\190\133 sid=%s gateServer=%s == curServer=%s (C\229\138\168\231\148\187\229\144\142P\229\138\168\231\148\187\229\137\141)", tostring(gate.sid), tostring(gateServer), tostring(curServerStage))
  end
  panel:ConsumeNextStageScenarioGate()
  local waitAction = UIAnimActions.ScenarioWaitAction.New(panel, gate.sid, true)
  local waitStep = {waitAction}
  waitStep._bStageScenarioGateStep = true
  table.insert(stepList, boundaryPos + 1, waitStep)
  _SP.Logger.LogFormat("[CBN_ScenarioGate] Snap_StageAdv \228\186\164\231\149\140\230\143\146\229\133\165\233\152\182\230\174\181\229\137\167\230\131\133\231\173\137\229\190\133 boundary=%d sid=%s gateServer=%s curServer=%s stepN=%d", boundaryPos, tostring(gate.sid), tostring(gateServer), tostring(curServerStage), #stepList)
  return true
end

function M.Snap_StageAdv(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap)
  dynamic._PendingFocusAddBtnAfterPutClueID = nil
  dynamic._DeferConclusionAddBtnUntilUIAnim = true
  M.ApplySnapStageDefer(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap)
  local sched = dynamic._AutoPutScheduler
  if sched then
    sched:OnStageAdvanceForAutoPut()
  end
  local dragPanel = dynamic:GetClueBoardDragPanel()
  if dragPanel then
    local prevStepsLen = #(dynamic._PendingUIAnimStepList or {})
    M.BuildUIAnimStepList(dynamic, LineList, dragPanel)
    insertStageScenarioGateWaitStep(dynamic, prevStepsLen)
    headInsertScenarioWaitStep(dynamic, dynamic._PendingUIAnimStepList)
    M.EnsurePanelStageUIAnim(dynamic)
  elseif dynamic.BeginUIAnimLineDrawSync then
    dynamic:BeginUIAnimLineDrawSync(0)
  end
end

function M.EnsurePanelStageUIAnim(dynamic)
  local steps = dynamic._PendingUIAnimStepList
  if not steps or 0 == #steps then
    return
  end
  local panel = dynamic.ViewModel and dynamic.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if not (panel and panel.FSM) or panel.BoardController ~= dynamic then
    return
  end
  local uiAnim = panel.StateType.UIAnim
  local cur = panel.FSM.CurrentStateType
  local curState = panel.FSM.CurrentState
  local defer = curState and curState._deferStageAdvanceResolve
  if cur == panel.StateType.DragClue then
    _SP.Logger.LogFormat("[CBN_DragClose] EnsurePanelStageUIAnim \229\145\189\228\184\173DragClue \228\186\164\231\148\177 _EnterStageAdvanceUIAnim \229\136\135\230\141\162")
    return
  end
  if cur ~= uiAnim or defer then
    panel.FSM:ChangeState(uiAnim, steps)
  elseif cur == uiAnim and curState and curState.StepQueue and steps and #steps > 0 then
    curState._deferStageAdvanceResolve = false
    curState.StepQueue:Clear()
    for _, actionList in ipairs(steps) do
      curState.StepQueue:PushStepActionList(actionList)
    end
  end
end

function M.Snap_CluePut(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID)
  dynamic._DeferConclusionAddBtnUntilUIAnim = true
  dynamic._PendingFocusAddBtnAfterPutClueID = PutClueID
  M.ApplySnapAfterPut(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID, true)
end

function M.Snap_Default(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID)
  dynamic._PendingFocusAddBtnAfterPutClueID = nil
  dynamic._DeferConclusionAddBtnUntilUIAnim = false
  if nil ~= PutClueID then
    M.ApplySnapAfterPut(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID, false)
  else
    M.ApplySnapFull(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, false, false)
  end
end

function M.MarkServerStageAdvancePendingIfAny(dynamic, stageId)
  if dynamic._IsServerStageAdvancePending then
    return
  end
  local caseSys = dynamic.CaseSys
  if not caseSys or not caseSys.GetCaseData then
    return
  end
  local caseObj = caseSys:GetCaseData(dynamic.CaseID)
  if not caseObj or not caseObj.IsStageFinished then
    return
  end
  local stageIdSet = dynamic._PendingStageAdvanceIDSet
  if not stageIdSet or not next(stageIdSet) then
    if not stageId or stageId <= 0 then
      return
    end
    stageIdSet = {
      [stageId] = true
    }
  end
  for sid, _ in pairs(stageIdSet) do
    if caseSys:GetCaseStageConfig_P(sid) then
      dynamic._IsServerStageAdvancePending = true
      _SP.Logger.LogFormat("[CBN_POSTLINE] MarkServerAdvance direct server sid=%s", tostring(sid))
      return
    end
    local cfgC = caseSys:GetCaseStageConfig_C(sid)
    if cfgC and cfgC.ServerStageID and cfgC.ServerStageID > 0 and caseObj:IsStageFinished(cfgC.ServerStageID) then
      dynamic._IsServerStageAdvancePending = true
      _SP.Logger.LogFormat("[CBN_POSTLINE] MarkServerAdvance via C-stage=%s parentServer=%s finished", tostring(sid), tostring(cfgC.ServerStageID))
      return
    end
  end
end

function M.OnBoardSnapshotUpdated(dynamic, CaseID, PutClueID, reason)
  if CaseID ~= dynamic.CaseID then
    _SP.Logger.LogWarn("[CBN_SNAP] OnBoardSnapshotUpdated SKIP caseID=%d != dynamic.CaseID=%s", CaseID, tostring(dynamic.CaseID))
    return
  end
  reason = M.ResolveSnapReason(reason, PutClueID)
  dynamic._PendingSnapshotReason = reason
  local ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap = M.GetSnapMaps(dynamic, CaseID)
  local R = M.BoardSnapshotReason
  if reason == R.CaseUpdate or reason == R.ClueUnlock then
    M.Snap_CaseOrUnlock(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID)
    return
  end
  if reason == R.StageAdvance then
    dynamic._PendingStageAdvanceID = PutClueID
    if PutClueID and PutClueID > 0 then
      dynamic._PendingStageAdvanceIDSet = dynamic._PendingStageAdvanceIDSet or {}
      dynamic._PendingStageAdvanceIDSet[PutClueID] = true
    end
    M.MarkServerStageAdvancePendingIfAny(dynamic, PutClueID)
    M.Snap_StageAdv(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap)
    return
  end
  if reason == R.CluePut or nil ~= PutClueID then
    M.Snap_CluePut(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID)
    return
  end
  M.Snap_Default(dynamic, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, PutClueID)
end

function M._CollectCenterNode(centerNodes, centerSeen, nid, lg)
  if nil == nid or 0 == nid or centerSeen[nid] then
    return
  end
  centerSeen[nid] = true
  local nodeState = resolveNodeState(lg, nid)
  if nodeState then
    centerNodes[nodeState.WidgetIndex] = nodeState
  end
end

local function _IsStageAllCluesOnBoard(caseObj, onBoardState, stageCfg)
  local clueList = stageCfg and stageCfg.ClueIDList
  if not clueList or 0 == #clueList then
    return false
  end
  for _, cclue in ipairs(clueList) do
    local ClueObj = caseObj.Clues[cclue]
    if not ClueObj or ClueObj.ClueState ~= onBoardState then
      return false
    end
  end
  return true
end

function M.BuildUIAnimStepList(dynamic, lineList, dragPanel)
  local lg = dynamic.LayoutMgr
  local stepList = {}
  local stageId = dynamic._PendingStageAdvanceID
  local stageIdSet = dynamic._PendingStageAdvanceIDSet
  local bServerAdvance = dynamic._IsServerStageAdvancePending == true
  local routeDataSys = dynamic.ParentSubModule and dynamic.ParentSubModule.GetSubModuleSystem and dynamic.ParentSubModule:GetSubModuleSystem("CaseRouteData") or nil
  local processedSet = dynamic._BuiltStageAdvanceIDSet or {}
  local pendingStageIdSet, pendingPostStageIdSet
  local buckets = {
    {},
    {},
    {},
    {},
    {}
  }
  local deferredSubStageIds, deferredSubLinesByStage, revealSubStageIds, revealSubLinesByStage
  local caseObj = dynamic.CaseSys and dynamic.CaseSys.GetCaseData and dynamic.CaseSys:GetCaseData(dynamic.CaseID)
  local onBoardState = dynamic.CaseSys and dynamic.CaseSys.SubModuleConfig and dynamic.CaseSys.SubModuleConfig.ClueState.OnBoard
  if stageIdSet and next(stageIdSet) then
    pendingStageIdSet = {}
    local thisRoundClientStage = {}
    local registered = dynamic._DeferredClientStagePreAdvanceSet
    local serverStageIds = {}
    for sid, _ in pairs(stageIdSet) do
      if not processedSet[sid] then
        local isServerStage = dynamic.CaseSys and dynamic.CaseSys:GetCaseStageConfig_P(sid)
        if isServerStage then
          serverStageIds[#serverStageIds + 1] = sid
        else
          pendingStageIdSet[sid] = true
          thisRoundClientStage[sid] = true
        end
      end
    end
    if #serverStageIds > 0 and routeDataSys and routeDataSys.GetClientStageIDsByServerStageID then
      pendingPostStageIdSet = {}
      for _, sid in ipairs(serverStageIds) do
        local cands = routeDataSys:GetClientStageIDsByServerStageID(dynamic.CaseID, sid)
        local matchedCid, matchedSeq, matchedBy = nil, -1
        for _, cid in ipairs(cands) do
          if registered and registered[cid] then
            if not matchedCid or matchedSeq <= registered[cid] then
              matchedCid, matchedSeq = cid, registered[cid]
              matchedBy = "registered"
            end
          elseif thisRoundClientStage[cid] and not matchedCid then
            matchedCid, matchedSeq = cid, 0
            matchedBy = "thisRound"
          end
        end
        if not matchedCid and stageIdSet[sid] and dynamic.CaseSys and dynamic.CaseSys:GetCaseStageConfig_C(sid) then
          matchedCid, matchedSeq, matchedBy = sid, 0, "self"
        end
        for _, cid in ipairs(cands) do
          if cid ~= matchedCid and (not registered or not registered[cid]) and not thisRoundClientStage[cid] then
            deferredSubStageIds = deferredSubStageIds or {}
            deferredSubStageIds[cid] = true
            _SP.Logger.LogFormat("[CBN_POSTLINE] ServerStageAdvance \229\173\144\230\161\163\230\148\182\233\155\134 cid=%s (paired=%s, defer as sub-step)", tostring(cid), tostring(matchedCid))
          end
        end
        if matchedCid then
          if "self" == matchedBy then
            pendingStageIdSet[matchedCid] = true
          end
          pendingPostStageIdSet[matchedCid] = true
          if registered and registered[matchedCid] then
            registered[matchedCid] = nil
          end
          _SP.Logger.LogFormat("[CBN_POSTLINE] ServerStageAdvance matched cid=%s by=%s seq=%s", tostring(matchedCid), tostring(matchedBy), tostring(matchedSeq))
        end
      end
    end
    _SP.Logger.LogFormat("[CBN_POSTLINE] BuildUIAnimStepList bServerAdv=%s serverStageN=%d preSetEmpty=%s postSetEmpty=%s", tostring(bServerAdvance), #serverStageIds, tostring(not next(pendingStageIdSet or {})), tostring(not next(pendingPostStageIdSet or {})))
    if caseObj and onBoardState and routeDataSys and routeDataSys.GetClientStageIDsByServerStageID then
      for _, sid in ipairs(serverStageIds) do
        local cands = routeDataSys:GetClientStageIDsByServerStageID(dynamic.CaseID, sid)
        for _, cid in ipairs(cands) do
          if (not pendingPostStageIdSet or not pendingPostStageIdSet[cid]) and (not pendingStageIdSet or not pendingStageIdSet[cid]) and (not registered or not registered[cid]) and (not thisRoundClientStage or not thisRoundClientStage[cid]) then
            local stageCfg = dynamic.CaseSys:GetCaseStageConfig_C(cid)
            if _IsStageAllCluesOnBoard(caseObj, onBoardState, stageCfg) then
              revealSubStageIds = revealSubStageIds or {}
              revealSubStageIds[cid] = true
              _SP.Logger.LogFormat("[CBN_POSTLINE] ServerStageAdvance \229\183\178\229\174\140\230\136\144\229\133\132\229\188\159\229\173\144\230\161\163\230\148\182\233\155\134 cid=%s (reveal as pre-step, server=%s)", tostring(cid), tostring(sid))
            end
          end
        end
      end
    end
  elseif stageId and stageId > 0 then
    pendingStageIdSet = {
      [stageId] = true
    }
  end
  local lc = dynamic._LogicalConnectionNodeState
  local displayedKeys = dynamic._DisplayedLineSegmentKeys or {}
  local mergingSteps = dynamic._PendingUIAnimStepList and #dynamic._PendingUIAnimStepList > 0
  local queuedPairsByEdge
  if mergingSteps then
    queuedPairsByEdge = M.CollectQueuedLineDrawPairsByEdge(dynamic)
    if lc then
      local queuedSegKeys = M.CollectQueuedLineDrawSegmentKeys(dynamic, lc)
      for k, _ in pairs(queuedSegKeys) do
        displayedKeys[k] = true
      end
    end
  end
  for _, ld in pairs(lineList or {}) do
    local et = ld.EdgeType or 1
    local isPostLine = et == CaseRouteLineEdgeType.PostLine
    if et == CaseRouteLineEdgeType.PreLine and deferredSubStageIds and ld.StageID and deferredSubStageIds[ld.StageID] and (not (mergingSteps and queuedPairsByEdge and queuedPairsByEdge[4]) or not queuedPairsByEdge[4][linePairKey(ld)]) then
      local hasUndrawn = true
      if mergingSteps and lc then
        hasUndrawn = lc:LineDataHasUndrawnSegments(ld, displayedKeys)
      end
      if hasUndrawn then
        deferredSubLinesByStage = deferredSubLinesByStage or {}
        deferredSubLinesByStage[ld.StageID] = deferredSubLinesByStage[ld.StageID] or {}
        local arr = deferredSubLinesByStage[ld.StageID]
        arr[#arr + 1] = ld
      end
    end
    if isPostLine and revealSubStageIds and ld.StageID and revealSubStageIds[ld.StageID] and (not (mergingSteps and queuedPairsByEdge and queuedPairsByEdge[5]) or not queuedPairsByEdge[5][linePairKey(ld)]) then
      local hasUndrawn = true
      if mergingSteps and lc then
        hasUndrawn = lc:LineDataHasUndrawnSegments(ld, displayedKeys)
      end
      if hasUndrawn then
        revealSubLinesByStage = revealSubLinesByStage or {}
        revealSubLinesByStage[ld.StageID] = revealSubLinesByStage[ld.StageID] or {}
        local arr = revealSubLinesByStage[ld.StageID]
        arr[#arr + 1] = ld
      end
    end
    local filterSet = isPostLine and pendingPostStageIdSet or pendingStageIdSet
    local inSet = not filterSet or nil ~= ld.StageID and filterSet[ld.StageID]
    if inSet then
      local bucketIdx
      if et == CaseRouteLineEdgeType.PreLine then
        bucketIdx = 4
      elseif isPostLine then
        bucketIdx = 5
      end
      if bucketIdx and (not (mergingSteps and queuedPairsByEdge and queuedPairsByEdge[bucketIdx]) or not queuedPairsByEdge[bucketIdx][linePairKey(ld)]) then
        local hasUndrawn = true
        if mergingSteps and lc then
          hasUndrawn = lc:LineDataHasUndrawnSegments(ld, displayedKeys)
        end
        if hasUndrawn then
          buckets[bucketIdx][#buckets[bucketIdx] + 1] = ld
        end
      end
    end
  end
  dynamic._UIAnimCenterSeenNodeIds = dynamic._UIAnimCenterSeenNodeIds or {}
  local centerSeen = dynamic._UIAnimCenterSeenNodeIds
  local lineDrawStepCount = 0
  _SP.Logger.LogFormat("[CBN_POSTLINE] BuildUIAnimStepList \229\136\134\230\161\182 b4pre=%d b5post=%d revealSubN=%d", #buckets[4], #buckets[5], revealSubLinesByStage and #revealSubLinesByStage or 0)
  if revealSubLinesByStage and next(revealSubLinesByStage) then
    local subStageIds = {}
    for sid, _ in pairs(revealSubLinesByStage) do
      subStageIds[#subStageIds + 1] = sid
    end
    table.sort(subStageIds)
    for _, sid in ipairs(subStageIds) do
      local subLines = revealSubLinesByStage[sid]
      if #subLines > 0 then
        local centerNodes = {}
        dynamic._UIAnimLineDrawEndNodeIds = dynamic._UIAnimLineDrawEndNodeIds or {}
        for _, ld in ipairs(subLines) do
          if ld.EndNodeID and 0 ~= ld.EndNodeID then
            dynamic._UIAnimLineDrawEndNodeIds[ld.EndNodeID] = true
          end
          M._CollectCenterNode(centerNodes, centerSeen, ld.EndNodeID, lg)
        end
        local subActions = {}
        if next(centerNodes) then
          local center = calcCenterFromNodes(centerNodes)
          if center then
            local curScale = dragPanel:GetCurrentScale()
            _SP.Logger.LogFormat("[CBN_CAM] BuildUIAnimStepList \229\183\178\229\174\140\230\136\144\229\173\144\230\161\163\229\137\141\231\189\174\230\173\165 stage=%s endN=%d center=(%.1f,%.1f) curScale=%.2f stepN=%d", tostring(sid), tostring(subLines[1] and subLines[1].EndNodeID or 0), center.X, center.Y, curScale, #stepList)
            subActions[#subActions + 1] = UIAnimActions.CameraMoveAction.New(dragPanel, center, curScale, 0.5)
          end
        end
        subActions[#subActions + 1] = UIAnimActions.LineDrawAction.New(dynamic._LogicalConnectionNodeState, subLines, CaseRouteLineEdgeType.PostLine)
        stepList[#stepList + 1] = subActions
        lineDrawStepCount = lineDrawStepCount + 1
        _SP.Logger.LogFormat("[CBN_POSTLINE] BuildUIAnimStepList \229\183\178\229\174\140\230\136\144\229\173\144\230\161\163\229\137\141\231\189\174\232\191\158\231\186\191\230\173\165 stage=%s lineN=%d stepN=%d", tostring(sid), #subLines, #stepList)
      end
    end
  end
  for i = 1, 5 do
    local lines = buckets[i]
    if #lines > 0 then
      local centerNodes = {}
      dynamic._UIAnimLineDrawEndNodeIds = dynamic._UIAnimLineDrawEndNodeIds or {}
      for _, ld in ipairs(lines) do
        if ld.EndNodeID and 0 ~= ld.EndNodeID then
          dynamic._UIAnimLineDrawEndNodeIds[ld.EndNodeID] = true
        end
        M._CollectCenterNode(centerNodes, centerSeen, ld.EndNodeID, lg)
      end
      local stepActions = {}
      local newNodes = {}
      if next(centerNodes) then
        local center
        if 4 == i and dynamic._PendingStageAdvanceID then
          local ClueDataMap = M.GetSnapMaps(dynamic, dynamic.CaseID)
          center = calcPutClueFocusCenter(lg, dynamic, ClueDataMap)
        end
        center = center or calcCenterFromNodes(centerNodes)
        if center then
          local curScale = dragPanel:GetCurrentScale()
          _SP.Logger.LogFormat("[CBN_CAM] BuildUIAnimStepList \230\161\182%d \232\129\154\231\132\166 endN=%d center=(%.1f,%.1f) curScale=%.2f stepN=%d", i, tostring(lines[1] and lines[1].EndNodeID or 0), center.X, center.Y, curScale, #stepList)
          stepActions[#stepActions + 1] = UIAnimActions.CameraMoveAction.New(dragPanel, center, curScale, 0.5)
        end
      end
      if next(newNodes) then
        stepActions[#stepActions + 1] = UIAnimActions.NodeFadeInAction.New(newNodes, 0.5)
      end
      stepActions[#stepActions + 1] = UIAnimActions.LineDrawAction.New(dynamic._LogicalConnectionNodeState, lines, i)
      stepList[#stepList + 1] = stepActions
      lineDrawStepCount = lineDrawStepCount + 1
    end
  end
  if deferredSubLinesByStage and next(deferredSubLinesByStage) then
    local subStageIds = {}
    for sid, _ in pairs(deferredSubLinesByStage) do
      subStageIds[#subStageIds + 1] = sid
    end
    table.sort(subStageIds)
    local batches = {}
    local curBatch
    for _, sid in ipairs(subStageIds) do
      local subLines = deferredSubLinesByStage[sid]
      if #subLines > 0 then
        local dependsOnBatch = false
        if curBatch then
          for _, ld in ipairs(subLines) do
            if ld.StartNodeID and 0 ~= ld.StartNodeID and not ld.StartBendRole and curBatch.endNodeIds[ld.StartNodeID] then
              dependsOnBatch = true
              break
            end
          end
        end
        if not curBatch or dependsOnBatch then
          curBatch = {
            lines = {},
            endNodeIds = {},
            stageIds = {},
            dedupSet = {}
          }
          batches[#batches + 1] = curBatch
        end
        for _, ld in ipairs(subLines) do
          local dedupKey = string.format("%d:%d:%d", ld.SegmentGroup or 0, ld.StartNodeID or 0, ld.EndNodeID or 0)
          if not curBatch.dedupSet[dedupKey] then
            curBatch.dedupSet[dedupKey] = true
            curBatch.lines[#curBatch.lines + 1] = ld
            if ld.EndNodeID and 0 ~= ld.EndNodeID and not ld.EndBendRole then
              curBatch.endNodeIds[ld.EndNodeID] = true
            end
          end
        end
        curBatch.stageIds[#curBatch.stageIds + 1] = sid
      end
    end
    for _, batch in ipairs(batches) do
      local batchLines = batch.lines
      local centerNodes = {}
      dynamic._UIAnimLineDrawEndNodeIds = dynamic._UIAnimLineDrawEndNodeIds or {}
      for _, ld in ipairs(batchLines) do
        if ld.EndNodeID and 0 ~= ld.EndNodeID then
          dynamic._UIAnimLineDrawEndNodeIds[ld.EndNodeID] = true
        end
        M._CollectCenterNode(centerNodes, centerSeen, ld.EndNodeID, lg)
      end
      local subActions = {}
      if next(centerNodes) then
        local center = calcCenterFromNodes(centerNodes)
        if center then
          local curScale = dragPanel:GetCurrentScale()
          _SP.Logger.LogFormat("[CBN_CAM] BuildUIAnimStepList \229\173\144\230\161\163\229\144\136\229\185\182\230\173\165\232\129\154\231\132\166 stageN=%d endN=%d center=(%.1f,%.1f) curScale=%.2f stepN=%d", #batch.stageIds, tostring(batchLines[1] and batchLines[1].EndNodeID or 0), center.X, center.Y, curScale, #stepList)
          subActions[#subActions + 1] = UIAnimActions.CameraMoveAction.New(dragPanel, center, curScale, 0.5)
        end
      end
      subActions[#subActions + 1] = UIAnimActions.LineDrawAction.New(dynamic._LogicalConnectionNodeState, batchLines, CaseRouteLineEdgeType.PreLine)
      stepList[#stepList + 1] = subActions
      lineDrawStepCount = lineDrawStepCount + 1
      _SP.Logger.LogFormat("[CBN_POSTLINE] BuildUIAnimStepList \229\173\144\230\161\163\229\144\136\229\185\182\232\191\158\231\186\191\230\173\165 stageN=%d lineN=%d stepN=%d", #batch.stageIds, #batchLines, #stepList)
    end
  end
  local tailFadeInStep
  if bServerAdvance then
    local remainingNewNodes = collectRemainingNewNodesForFadeIn(lg, dynamic, {})
    if next(remainingNewNodes) then
      local stepActions = {}
      local tailAddBtnIds = dynamic._UIAnimNewAddBtnIds
      if not tailAddBtnIds or not (#tailAddBtnIds > 0) then
        local tailCenter = calcTailFocusCenter(remainingNewNodes)
        if tailCenter then
          local curScale = dragPanel:GetCurrentScale()
          _SP.Logger.LogFormat("[CBN_CAM] BuildUIAnimStepList \229\176\190\230\173\165\232\129\154\231\132\166 center=(%.1f,%.1f) curScale=%.2f stepN=%d", tailCenter.X, tailCenter.Y, curScale, #stepList)
          stepActions[#stepActions + 1] = UIAnimActions.CameraMoveAction.New(dragPanel, tailCenter, curScale, 0.5)
        end
      end
      stepActions[#stepActions + 1] = UIAnimActions.NodeFadeInAction.New(remainingNewNodes, 0.5, buildTailFadeApplyPresentation(lg, M.GetSnapMaps(dynamic, dynamic.CaseID)))
      stepActions._bCBNTailFadeInStep = true
      tailFadeInStep = stepActions
    end
  end
  local addBtnStep
  local newAddBtnIds = dynamic._UIAnimNewAddBtnIds
  if newAddBtnIds and #newAddBtnIds > 0 then
    local addBtnCenter = calcAddBtnCenter(lg, newAddBtnIds)
    if addBtnCenter then
      local stepActions = {}
      local curScale = dragPanel:GetCurrentScale()
      _SP.Logger.LogFormat("[CBN_CAM] BuildUIAnimStepList AddBtn\232\129\154\231\132\166 center=(%.1f,%.1f) curScale=%.2f stepN=%d", addBtnCenter.X, addBtnCenter.Y, curScale, #stepList)
      stepActions[#stepActions + 1] = UIAnimActions.CameraMoveAction.New(dragPanel, addBtnCenter, curScale, 0.5)
      stepActions[#stepActions + 1] = UIAnimActions.StandbyAction.New(0.5)
      stepActions._bCBNAddBtnFocusStep = true
      addBtnStep = stepActions
    end
  end
  local prevSteps = dynamic._PendingUIAnimStepList
  local syncLineDrawCount = lineDrawStepCount
  if addBtnStep and prevSteps then
    for k = #prevSteps, 1, -1 do
      if prevSteps[k] and prevSteps[k]._bCBNAddBtnFocusStep then
        table.remove(prevSteps, k)
      end
    end
  end
  if prevSteps then
    for k = #prevSteps, 1, -1 do
      if prevSteps[k] and prevSteps[k]._bCBNTailFadeInStep then
        table.remove(prevSteps, k)
        _SP.Logger.LogFormat("[CBN_TAIL] BuildUIAnimStepList \231\167\187\233\153\164\230\151\167\229\176\190\230\173\165 stepIdx=%d", k)
      end
    end
  end
  if prevSteps and #prevSteps > 0 then
    dynamic._StageGateBoundaryPos = #prevSteps
    if #stepList > 0 then
      for _, step in ipairs(stepList) do
        prevSteps[#prevSteps + 1] = step
      end
    else
      _SP.Logger.LogFormat("[CBN_POSTLINE] BuildUIAnimStepList \230\156\172\230\137\185\231\169\186\230\161\182\228\191\157\231\149\153\229\137\141\230\137\185\230\173\165\232\191\155 stepN=%d", #prevSteps)
    end
    stepList = prevSteps
    syncLineDrawCount = (dynamic._PendingUIAnimLineDrawStepCount or 0) + lineDrawStepCount
  end
  if tailFadeInStep then
    stepList[#stepList + 1] = tailFadeInStep
  end
  if addBtnStep then
    stepList[#stepList + 1] = addBtnStep
  end
  dynamic._PendingUIAnimStepList = stepList
  dynamic._PendingUIAnimLineDrawStepCount = syncLineDrawCount
  local panel = dynamic.ViewModel and dynamic.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if panel and panel.ResolveParallelSubStageScenario then
    panel:ResolveParallelSubStageScenario(deferredSubStageIds)
  end
  if dynamic.BeginUIAnimLineDrawSync then
    dynamic:BeginUIAnimLineDrawSync(syncLineDrawCount)
  end
  return stepList
end

return M
