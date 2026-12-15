local OrthogonalRouter = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_OrthogonalRouter")

local function showLineAnchorDot(board, nodeWidgetName, dotKind)
  if board.ShowUIAnimLineDotForNode then
    board:ShowUIAnimLineDotForNode(nodeWidgetName, dotKind)
    return
  end
  local dot = "pre" == dotKind and board:GetWidgetPreDot(nodeWidgetName) or board:GetWidgetPostDot(nodeWidgetName)
  if dot then
    dot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

local function createBendEndpointDots(layoutMgr, e, pendingDots)
  if not layoutMgr or not layoutMgr.CreateBendDotAt then
    return
  end
  local ld = e.ld
  if ld.StartBendRole and e.ax ~= nil then
    layoutMgr:CreateBendDotAt(e.ax, e.ay, pendingDots)
  end
  if ld.EndBendRole and nil ~= e.bx then
    layoutMgr:CreateBendDotAt(e.bx, e.by, pendingDots)
  end
end

local lc_NodeState_LogicalConnection = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_LogicalConnection.CreateForBoard(board)
  return setmetatable({_board = board}, {__index = lc_NodeState_LogicalConnection})
end

function lc_NodeState_LogicalConnection:ClearLogicalConnections()
  local board = self._board
  local panel = board.WidgetBP and board.WidgetBP.Board_ItemCreator_Panel
  if not panel or not panel.RemoveLogicalItem then
    board._LogicalConnectionIndices = {}
    board._DisplayedLogicalLinePairKeys = nil
    return
  end
  for _, idx in ipairs(board._LogicalConnectionIndices or {}) do
    panel:RemoveLogicalItem(idx)
  end
  local layoutMgr = board.LayoutMgr
  if layoutMgr and layoutMgr.ClearLineWidget then
    for _, idx in ipairs(board._LogicalConnectionIndices or {}) do
      layoutMgr:ClearLineWidget(idx)
    end
  end
  board._LogicalConnectionIndices = {}
  board._EstablishedLineWidgetIndices = nil
  board._DisplayedLogicalLinePairKeys = nil
end

local COLUMN_GAP_FOR_PREDOT = 56.0

local function slotPosFromDot(dotW)
  if not dotW then
    return nil
  end
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(dotW)
  return slot and slot:GetPosition() or nil
end

local function logNodePos(board, NodeID, role, bendRole)
  local nid = NodeID or 0
  local name = 0 == nid and "MainStage" or "Node_" .. tostring(nid)
  local state = board and board.GetWidgetObj and board:GetWidgetObj(name)
  if state then
    _SP.Logger.LogFormat("[CBN_LINE] node %s id=%s pos=(%.1f,%.1f) size=(%.1f,%.1f)", role, tostring(nid), state.PositionX or 0, state.PositionY or 0, state.Size and state.Size.X or 0, state.Size and state.Size.Y or 0)
    return
  end
  local layoutMgr = board and board.LayoutMgr
  if layoutMgr and layoutMgr.GetBendPointPosition then
    local p = layoutMgr:GetBendPointPosition(nid, bendRole)
    if p then
      _SP.Logger.LogFormat("[CBN_LINE] node %s id=%s bend-pos=(%.1f,%.1f)", role, tostring(nid), p.X, p.Y)
      return
    end
  end
  _SP.Logger.LogFormat("[CBN_LINE] node %s id=%s <no-pos>", role, tostring(nid))
end

local function logLineEndpoint(LineData, startPos, endPos)
  _SP.Logger.LogFormat("[CBN_LINE] line stage=%s edge=%s sg=%s %s->_%s start=(%s,%s) end=(%s,%s)", tostring(LineData and LineData.StageID or 0), tostring(LineData and LineData.EdgeType or 0), tostring(LineData and LineData.SegmentGroup or 0), tostring(LineData and LineData.StartNodeID or 0), tostring(LineData and LineData.EndNodeID or 0), startPos and string.format("%.1f", startPos.X) or "-", startPos and string.format("%.1f", startPos.Y) or "-", endPos and string.format("%.1f", endPos.X) or "-", endPos and string.format("%.1f", endPos.Y) or "-")
end

local function logLineRoute(LineData, points)
  if not LineData or not points then
    return
  end
  local sb = {}
  for i = 1, #points do
    sb[#sb + 1] = string.format("(%.1f,%.1f)", points[i].x, points[i].y)
  end
  _SP.Logger.LogFormat("[CBN_LINE] route stage=%s edge=%s %s->_%s [%s]", tostring(LineData.StageID or 0), tostring(LineData.EdgeType or 0), tostring(LineData.StartNodeID or 0), tostring(LineData.EndNodeID or 0), table.concat(sb, " "))
end

function lc_NodeState_LogicalConnection:GetConnectionEndpointPositions(LineData)
  local board = self._board
  local StartNodeID = LineData.StartNodeID
  local EndNodeID = LineData.EndNodeID
  if nil == StartNodeID or nil == EndNodeID then
    return nil, nil
  end
  local layoutMgr = board and board.LayoutMgr
  local startWidgetName = 0 == StartNodeID and "MainStage" or "Node_" .. StartNodeID
  local endWidgetName = 0 == EndNodeID and "MainStage" or "Node_" .. EndNodeID
  local startNodeState = board:GetWidgetObj(startWidgetName)
  local endNodeState = board:GetWidgetObj(endWidgetName)
  local startPos, endPos
  if startNodeState then
    local startDotWidget = board:GetWidgetPostDot(startWidgetName)
    startPos = slotPosFromDot(startDotWidget)
    if not startPos then
      local rx, ry = startNodeState:GetRightCenter()
      startPos = UE.FVector2D(rx + COLUMN_GAP_FOR_PREDOT, ry)
    end
  elseif layoutMgr and layoutMgr.GetBendPointPosition then
    startPos = layoutMgr:GetBendPointPosition(StartNodeID, LineData.StartBendRole)
  end
  if endNodeState then
    local endDotWidget = board:GetWidgetPreDot(endWidgetName)
    endPos = slotPosFromDot(endDotWidget)
    if not endPos then
      local lx, ly = endNodeState:GetLeftCenter()
      endPos = UE.FVector2D(lx - COLUMN_GAP_FOR_PREDOT, ly)
    end
  elseif layoutMgr and layoutMgr.GetBendPointPosition then
    endPos = layoutMgr:GetBendPointPosition(EndNodeID, LineData.EndBendRole)
  end
  if not startPos or not endPos then
    return nil, nil
  end
  return startPos, endPos
end

local SEG_EPS = OrthogonalRouter.SEG_EPS

local function computeYTrunkByGroup(entries)
  local yTrunkForLine = {}
  local groups = {}
  for _, e in ipairs(entries) do
    if not e.ld.SegmentGroup then
      local et = e.ld.EdgeType or 1
      local sid = e.ld.StageID or 0
      local k = tostring(et) .. "_" .. tostring(sid)
      local g = groups[k]
      if not g then
        g = {}
        groups[k] = g
      end
      g[#g + 1] = e
    end
  end
  for _, group in pairs(groups) do
    local startSet, endSet = {}, {}
    local nStarts, nEnds = 0, 0
    for _, e in ipairs(group) do
      if not startSet[e.ld.StartNodeID] then
        startSet[e.ld.StartNodeID] = true
        nStarts = nStarts + 1
      end
      if not endSet[e.ld.EndNodeID] then
        endSet[e.ld.EndNodeID] = true
        nEnds = nEnds + 1
      end
    end
    if nStarts >= 2 and nEnds >= 2 then
      local startYByNode, endYByNode = {}, {}
      for _, e in ipairs(group) do
        startYByNode[e.ld.StartNodeID] = e.ay
        endYByNode[e.ld.EndNodeID] = e.by
      end
      local sumS, cntS = 0, 0
      for _, y in pairs(startYByNode) do
        sumS = sumS + y
        cntS = cntS + 1
      end
      local sumE, cntE = 0, 0
      for _, y in pairs(endYByNode) do
        sumE = sumE + y
        cntE = cntE + 1
      end
      local yTrunk = (sumS / cntS + sumE / cntE) * 0.5
      for _, e in ipairs(group) do
        yTrunkForLine[e.ld] = yTrunk
      end
    elseif nStarts >= 2 and 1 == nEnds then
      local yTrunk = group[1].by
      for _, e in ipairs(group) do
        yTrunkForLine[e.ld] = yTrunk
      end
    elseif 1 == nStarts and nEnds >= 2 then
      local yTrunk = group[1].ay
      for _, e in ipairs(group) do
        yTrunkForLine[e.ld] = yTrunk
      end
    end
  end
  return yTrunkForLine
end

local function segmentKey(ax, ay, bx, by)
  local dx = math.abs(bx - ax)
  local dy = math.abs(by - ay)
  if dy <= SEG_EPS then
    local xlo, xhi = math.min(ax, bx), math.max(ax, bx)
    return string.format("H:%.0f_%.0f_%.0f", xlo, xhi, ay)
  end
  if dx <= SEG_EPS then
    local ylo, yhi = math.min(ay, by), math.max(ay, by)
    return string.format("V:%.0f_%.0f_%.0f", ax, ylo, yhi)
  end
  return string.format("D:%.0f_%.0f_%.0f_%.0f", ax, ay, bx, by)
end

local function logicalLineKey(lineData)
  if not lineData then
    return ""
  end
  return tostring(lineData.EdgeType or 1) .. ":" .. tostring(lineData.StartNodeID or 0) .. ">" .. tostring(lineData.EndNodeID or 0)
end

local function ensureStageAdvanceLineAnimPending(board)
  if board._StageAdvanceUIAnimPending and board.bInUIAnimState then
    board._UIAnimPendingLineAnimIndices = board._UIAnimPendingLineAnimIndices or {}
  end
end

local function isUIAnimLineDrawPending(board)
  return board._UIAnimPendingLineAnimIndices ~= nil
end

local function requestLineAnimIn(board, widx)
  board._UIAnimPendingLineAnimIndices = board._UIAnimPendingLineAnimIndices or {}
  local wbp = board.LayoutMgr and board.LayoutMgr:GetLineWidget(widx)
  local panel = board.WidgetBP and board.WidgetBP.Board_ItemCreator_Panel
  if not wbp and panel and panel.GetWidgetByItemID then
    wbp = panel:GetWidgetByItemID(widx)
  end
  if wbp and wbp.Anim_Line_In then
    _SP.Logger.LogFormat("[CBN_LINEANIM] requestLineAnimIn widx=%d syncPlayAnimLineIn", widx)
    if wbp.StopAnimation then
      if wbp.Common_In then
        wbp:StopAnimation(wbp.Common_In)
      end
      if wbp.Anim_Line_In then
        wbp:StopAnimation(wbp.Anim_Line_In)
      end
    end
    wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if wbp.SetRenderOpacity then
      wbp:SetRenderOpacity(1)
    end
    local img = wbp.Image_Line
    if img and img.SetRenderScale then
      img:SetRenderScale(UE.FVector2D(0, 1))
    end
    wbp:PlayAnimation(wbp.Anim_Line_In)
    board._UIAnimPendingLineAnimIndices[widx] = nil
    board:_MarkLineWidgetEstablished(widx)
    return true
  end
  _SP.Logger.LogFormat("[CBN_LINEANIM] requestLineAnimIn widx=%d pending(WidgetBP\230\156\170\229\176\177\231\187\170) hasLineWidget=%s", widx, tostring(nil ~= wbp and wbp.Anim_Line_In ~= nil))
  board._UIAnimPendingLineAnimIndices[widx] = true
  return false
end

function lc_NodeState_LogicalConnection:SnapshotDisplayedSegmentKeysFromLineList(LineList)
  local keys = {}
  if not LineList then
    return keys
  end
  local entries = {}
  for _, LineData in pairs(LineList) do
    local startPos, endPos = self:GetConnectionEndpointPositions(LineData)
    if startPos and endPos then
      entries[#entries + 1] = {
        ld = LineData,
        ax = startPos.X,
        ay = startPos.Y,
        bx = endPos.X,
        by = endPos.Y
      }
    end
  end
  local yTrunkForLine = computeYTrunkByGroup(entries)
  for _, e in ipairs(entries) do
    local ax, ay, bx, by = e.ax, e.ay, e.bx, e.by
    local yTrunk = yTrunkForLine[e.ld]
    local points, segCount
    if nil ~= yTrunk then
      points, segCount = OrthogonalRouter.RouteFanInToSameEnd(ax, ay, bx, by, yTrunk)
    else
      points = OrthogonalRouter.RouteOrthogonalXY(ax, ay, bx, by, OrthogonalRouter.DefaultHorizontalFirst)
      segCount = #points - 1
    end
    if not segCount or segCount < 1 then
      segCount = #points - 1
    end
    for i = 1, segCount do
      local p1, p2 = points[i], points[i + 1]
      keys[segmentKey(p1.x, p1.y, p2.x, p2.y)] = true
    end
  end
  return keys
end

function lc_NodeState_LogicalConnection:SnapshotSegmentKeysForLineData(LineData)
  local keys = {}
  local startPos, endPos = self:GetConnectionEndpointPositions(LineData)
  if not startPos or not endPos then
    return keys
  end
  local ax, ay, bx, by = startPos.X, startPos.Y, endPos.X, endPos.Y
  local points = OrthogonalRouter.RouteOrthogonalXY(ax, ay, bx, by, OrthogonalRouter.DefaultHorizontalFirst)
  local segCount = #points - 1
  for i = 1, segCount do
    local p1, p2 = points[i], points[i + 1]
    keys[segmentKey(p1.x, p1.y, p2.x, p2.y)] = true
  end
  return keys
end

function lc_NodeState_LogicalConnection:AllUnmergedSnapshotSegmentsDisplayed(LineList)
  local board = self._board
  if not LineList then
    return true
  end
  local snap = self:SnapshotDisplayedSegmentKeysFromLineList(LineList)
  local displayed = board._DisplayedLineSegmentKeys or {}
  for k, _ in pairs(snap) do
    if not displayed[k] then
      return false
    end
  end
  return true
end

function lc_NodeState_LogicalConnection:LineDataHasUndrawnSegments(LineData, displayed)
  displayed = displayed or {}
  local keys = self:SnapshotSegmentKeysForLineData(LineData)
  if not next(keys) then
    return true
  end
  for k, _ in pairs(keys) do
    if not displayed[k] then
      return true
    end
  end
  return false
end

local function pushLogicalConnection(panel, cfgIdx, board, newIndices, segA, segB, lineData)
  local dx = math.abs(segB.X - segA.X)
  local dy = math.abs(segB.Y - segA.Y)
  if dx + dy <= SEG_EPS then
    return
  end
  local skey = segmentKey(segA.X, segA.Y, segB.X, segB.Y)
  board._DisplayedLineSegmentKeys = board._DisplayedLineSegmentKeys or {}
  if board._StageAdvanceStaticLineDraw and board._DisplayedLineSegmentKeys[skey] then
    return
  end
  local widx = panel:AddLogicalConnection(cfgIdx, segB, segA)
  if widx then
    board._LogicalConnectionIndices[#board._LogicalConnectionIndices + 1] = widx
    if newIndices then
      newIndices[#newIndices + 1] = widx
    end
    if lineData then
      board._DisplayedLogicalLinePairKeys = board._DisplayedLogicalLinePairKeys or {}
      board._DisplayedLogicalLinePairKeys[logicalLineKey(lineData)] = true
    end
    if board._StageAdvanceStaticLineDraw then
      board._DisplayedLineSegmentKeys[skey] = true
      local wbp = board.LayoutMgr and board.LayoutMgr:GetLineWidget(widx)
      if not wbp and panel.GetWidgetByItemID then
        wbp = panel:GetWidgetByItemID(widx)
      end
      if wbp then
        if wbp.SetRenderOpacity then
          wbp:SetRenderOpacity(1)
        end
        wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      board:_MarkLineWidgetEstablished(widx)
      return
    end
    ensureStageAdvanceLineAnimPending(board)
    if isUIAnimLineDrawPending(board) then
      local animWbp = board.LayoutMgr and board.LayoutMgr:GetLineWidget(widx)
      if not animWbp and panel.GetWidgetByItemID then
        animWbp = panel:GetWidgetByItemID(widx)
      end
      if animWbp and board._ResetLineToPreAnimState then
        board:_ResetLineToPreAnimState(animWbp)
      elseif animWbp and animWbp.SetRenderOpacity then
        animWbp:SetRenderOpacity(0)
      end
      board._DisplayedLineSegmentKeys = board._DisplayedLineSegmentKeys or {}
      board._DisplayedLineSegmentKeys[skey] = true
      requestLineAnimIn(board, widx)
    else
      if board._DisplayedLineSegmentKeys then
        board._DisplayedLineSegmentKeys[skey] = true
      end
      local skipAnim = board._LineAnimOnlyNewSegments and board._PrevDisplayedSegmentKeys and board._PrevDisplayedSegmentKeys[skey]
      if not skipAnim then
        board._NonStagePendingLineCommonIn = board._NonStagePendingLineCommonIn or {}
        board._NonStagePendingLineCommonIn[widx] = true
        local wbp = board.LayoutMgr and board.LayoutMgr:GetLineWidget(widx)
        if wbp and wbp.Common_In then
          wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          wbp:PlayAnimation(wbp.Common_In)
          board._NonStagePendingLineCommonIn[widx] = nil
          board:_MarkLineWidgetEstablished(widx)
        end
      else
        local wbp = board.LayoutMgr and board.LayoutMgr:GetLineWidget(widx)
        if wbp then
          wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          board:_MarkLineWidgetEstablished(widx)
        end
      end
    end
  end
end

function lc_NodeState_LogicalConnection:EnsureMissingSnapshotLinesDrawn(LineList)
  local board = self._board
  if not (LineList and board.WidgetBP) or not board.WidgetBP.Board_ItemCreator_Panel then
    return 0
  end
  local panel = board.WidgetBP.Board_ItemCreator_Panel
  if not panel.AddLogicalConnection then
    return 0
  end
  board._DisplayedLineSegmentKeys = board._DisplayedLineSegmentKeys or {}
  local cfgIdx = board.ParentSubModule.SubModuleConfig.ClueBoardConnectionConfigIndex
  local entries = {}
  for _, LineData in pairs(LineList) do
    local startPos, endPos = self:GetConnectionEndpointPositions(LineData)
    if startPos and endPos then
      entries[#entries + 1] = {
        ld = LineData,
        ax = startPos.X,
        ay = startPos.Y,
        bx = endPos.X,
        by = endPos.Y
      }
    end
  end
  local yTrunkForLine = computeYTrunkByGroup(entries)
  board._StageAdvanceStaticLineDraw = true
  local added = 0
  local beforeCount = #(board._LogicalConnectionIndices or {})
  for _, e in ipairs(entries) do
    local pairKey = logicalLineKey(e.ld)
    local alreadyDisplayedPair = board._DisplayedLogicalLinePairKeys and board._DisplayedLogicalLinePairKeys[pairKey]
    if not alreadyDisplayedPair then
      _SP.Logger.LogFormat("[CBN_POSTLINE] EnsureMissingSnapshotLinesDrawn \232\161\165\231\148\187 edge=%s stage=%s %s->%s (\233\157\153\230\128\129,\230\151\160Anim_Line_In)", tostring(e.ld.EdgeType or 1), tostring(e.ld.StageID or 0), tostring(e.ld.StartNodeID or 0), tostring(e.ld.EndNodeID or 0))
      local ax, ay, bx, by = e.ax, e.ay, e.bx, e.by
      local yTrunk = yTrunkForLine[e.ld]
      local points, segCount
      if nil ~= yTrunk then
        points, segCount = OrthogonalRouter.RouteFanInToSameEnd(ax, ay, bx, by, yTrunk)
      else
        points = OrthogonalRouter.RouteOrthogonalXY(ax, ay, bx, by, OrthogonalRouter.DefaultHorizontalFirst)
        segCount = #points - 1
      end
      if not segCount or segCount < 1 then
        segCount = #points - 1
      end
      local lastNewWidx
      for i = 1, segCount do
        local p1, p2 = points[i], points[i + 1]
        local skey = segmentKey(p1.x, p1.y, p2.x, p2.y)
        if not board._DisplayedLineSegmentKeys[skey] then
          pushLogicalConnection(panel, cfgIdx, board, nil, UE.FVector2D(p1.x, p1.y), UE.FVector2D(p2.x, p2.y), e.ld)
          local indices = board._LogicalConnectionIndices
          lastNewWidx = indices and indices[#indices]
        end
      end
      createBendEndpointDots(board and board.LayoutMgr, e, nil)
    end
  end
  board._StageAdvanceStaticLineDraw = nil
  added = #(board._LogicalConnectionIndices or {}) - beforeCount
  return added
end

function lc_NodeState_LogicalConnection:SyncLogicalConnectionsFromLineList(LineList)
  local board = self._board
  if not (LineList and board.WidgetBP) or not board.WidgetBP.Board_ItemCreator_Panel then
    return
  end
  local layoutMgr = board and board.LayoutMgr
  if layoutMgr and layoutMgr.RefreshLineAnchorDotsFromLineList then
    layoutMgr:RefreshLineAnchorDotsFromLineList(LineList)
  end
  for _, LineData in pairs(LineList) do
    if LineData.StartDotName then
      local swName = 0 == LineData.StartNodeID and "MainStage" or "Node_" .. LineData.StartNodeID
      local startDot = board:GetWidgetPostDot(swName)
      if startDot then
        startDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    if LineData.EndDotName then
      local ewName = 0 == LineData.EndNodeID and "MainStage" or "Node_" .. LineData.EndNodeID
      local endDot = board:GetWidgetPreDot(ewName)
      if endDot then
        endDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
end

function lc_NodeState_LogicalConnection:RefreshLogicalConnectionsFromLineList(LineList)
  local board = self._board
  if board._StageAdvanceUIAnimPending then
    board._CachedLineListForConnections = LineList
    return
  end
  local existingConn = #(board._LogicalConnectionIndices or {})
  local allUnmerged = self:AllUnmergedSnapshotSegmentsDisplayed(LineList)
  if existingConn > 0 and allUnmerged then
    self:SyncLogicalConnectionsFromLineList(LineList)
    return
  end
  local prevSegKeys = board._DisplayedLineSegmentKeys or {}
  board._PrevDisplayedSegmentKeys = prevSegKeys
  board._LineAnimOnlyNewSegments = true
  board._DisplayedLineSegmentKeys = {}
  self:ClearLogicalConnections()
  if board._NonStageLineCommonInHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(board._NonStageLineCommonInHandle)
    board._NonStageLineCommonInHandle = nil
  end
  board._NonStagePendingLineCommonIn = nil
  local layoutMgr = board and board.LayoutMgr
  if layoutMgr and layoutMgr.RefreshLineAnchorDotsFromLineList then
    layoutMgr:RefreshLineAnchorDotsFromLineList(LineList)
  end
  if not (LineList and board.WidgetBP) or not board.WidgetBP.Board_ItemCreator_Panel then
    return
  end
  local panel = board.WidgetBP.Board_ItemCreator_Panel
  if not panel.AddLogicalConnection then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] Board_ItemCreator_Panel.AddLogicalConnection \228\184\141\229\143\175\231\148\168\239\188\140\232\175\183\230\163\128\230\159\165\232\147\157\229\155\190 ItemConfigs \230\152\175\229\144\166\229\144\171 Connection")
    return
  end
  local cfgIdx = board.ParentSubModule.SubModuleConfig.ClueBoardConnectionConfigIndex
  local entries = {}
  for _, LineData in pairs(LineList) do
    local startPos, endPos = self:GetConnectionEndpointPositions(LineData)
    if startPos and endPos then
      logNodePos(board, LineData.StartNodeID, "start", LineData.StartBendRole)
      logNodePos(board, LineData.EndNodeID, "end", LineData.EndBendRole)
      logLineEndpoint(LineData, startPos, endPos)
      entries[#entries + 1] = {
        ld = LineData,
        ax = startPos.X,
        ay = startPos.Y,
        bx = endPos.X,
        by = endPos.Y
      }
    else
      logLineEndpoint(LineData, nil, nil)
    end
  end
  board._DisplayedLogicalLinePairKeys = board._DisplayedLogicalLinePairKeys or {}
  for _, e in ipairs(entries) do
    board._DisplayedLogicalLinePairKeys[logicalLineKey(e.ld)] = true
  end
  local yTrunkForLine = computeYTrunkByGroup(entries)
  local horizontalRaw = {}
  local verticalRaw = {}
  for _, e in ipairs(entries) do
    local LineData = e.ld
    if LineData.StartDotName then
      local swName = 0 == LineData.StartNodeID and "MainStage" or "Node_" .. LineData.StartNodeID
      local startDot = board:GetWidgetPostDot(swName)
      if startDot then
        startDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    if LineData.EndDotName then
      local ewName = 0 == LineData.EndNodeID and "MainStage" or "Node_" .. LineData.EndNodeID
      local endDot = board:GetWidgetPreDot(ewName)
      if endDot then
        endDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    local ax, ay, bx, by = e.ax, e.ay, e.bx, e.by
    local yTrunk = yTrunkForLine[LineData]
    local points, segCount
    if nil ~= yTrunk then
      points, segCount = OrthogonalRouter.RouteFanInToSameEnd(ax, ay, bx, by, yTrunk)
    else
      points = OrthogonalRouter.RouteOrthogonalXY(ax, ay, bx, by, OrthogonalRouter.DefaultHorizontalFirst)
      segCount = #points - 1
    end
    LineData.SegmentCount = segCount
    local poly = {}
    for i = 1, #points do
      local p = points[i]
      poly[i] = {
        x = p.x,
        y = p.y
      }
    end
    LineData.Polyline = poly
    logLineRoute(LineData, points)
    OrthogonalRouter.AppendSegmentsFromPolyline(points, horizontalRaw, verticalRaw)
    if layoutMgr and layoutMgr.CreateBendDotAt and #points >= 3 then
      for bi = 2, #points - 1 do
        layoutMgr:CreateBendDotAt(points[bi].x, points[bi].y, nil)
      end
    end
    createBendEndpointDots(layoutMgr, e, nil)
  end
  local horizontalMerged = OrthogonalRouter.MergeHorizontalSegments(horizontalRaw)
  local verticalMerged = OrthogonalRouter.MergeVerticalSegments(verticalRaw)
  for _, h in ipairs(horizontalMerged) do
    pushLogicalConnection(panel, cfgIdx, board, nil, UE.FVector2D(h.xlo, h.y), UE.FVector2D(h.xhi, h.y))
  end
  for _, v in ipairs(verticalMerged) do
    pushLogicalConnection(panel, cfgIdx, board, nil, UE.FVector2D(v.x, v.ylo), UE.FVector2D(v.x, v.yhi))
  end
  if board._NonStagePendingLineCommonIn then
    local pendingCount = 0
    for widx, _ in pairs(board._NonStagePendingLineCommonIn) do
      local wbp = layoutMgr and layoutMgr:GetLineWidget(widx)
      if wbp then
        board._NonStagePendingLineCommonIn[widx] = nil
        if wbp.Common_In then
          wbp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          wbp:PlayAnimation(wbp.Common_In)
          board:_MarkLineWidgetEstablished(widx)
        end
      else
        pendingCount = pendingCount + 1
      end
    end
    if pendingCount > 0 then
      board._NonStageLineCommonInHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(panel.OnItemShown, board, board.OnNonStageLineCommonInItemShown)
    else
      board._NonStagePendingLineCommonIn = nil
    end
  end
  board._LineAnimOnlyNewSegments = nil
  board._PrevDisplayedSegmentKeys = nil
end

function lc_NodeState_LogicalConnection:TryPlayUIAnimLineAnims(widxList)
  local board = self._board
  local pending = board._UIAnimPendingLineAnimIndices
  if not pending then
    return 0
  end
  local played = 0
  if widxList then
    for _, widx in ipairs(widxList) do
      if pending[widx] and requestLineAnimIn(board, widx) then
        played = played + 1
      end
    end
  else
    for widx, _ in pairs(pending) do
      if requestLineAnimIn(board, widx) then
        played = played + 1
      end
    end
  end
  if pending and not next(pending) then
    board._UIAnimPendingLineAnimIndices = nil
  end
  if board.MaybeCompleteDeferredStageAdvanceFlush then
    board:MaybeCompleteDeferredStageAdvanceFlush()
  end
  return played
end

function lc_NodeState_LogicalConnection:HasPendingUIAnimLineAnims()
  local board = self._board
  local pending = board._UIAnimPendingLineAnimIndices
  return nil ~= pending and nil ~= next(pending)
end

function lc_NodeState_LogicalConnection:RefreshLogicalConnectionsByEdgeType(LineList, edgeType, segmentFilter)
  local board = self._board
  local panel = board.WidgetBP and board.WidgetBP.Board_ItemCreator_Panel
  if not panel or not panel.AddLogicalConnection then
    return {}
  end
  ensureStageAdvanceLineAnimPending(board)
  local newIndices = {}
  local filtered = {}
  for _, ld in pairs(LineList or {}) do
    if (ld.EdgeType or 1) == edgeType then
      filtered[#filtered + 1] = ld
    end
  end
  if 0 == #filtered then
    return newIndices
  end
  local cfgIdx = board.ParentSubModule.SubModuleConfig.ClueBoardConnectionConfigIndex
  local entries = {}
  for _, LineData in ipairs(filtered) do
    local startPos, endPos = self:GetConnectionEndpointPositions(LineData)
    if startPos and endPos then
      logNodePos(board, LineData.StartNodeID, "start", LineData.StartBendRole)
      logNodePos(board, LineData.EndNodeID, "end", LineData.EndBendRole)
      logLineEndpoint(LineData, startPos, endPos)
      entries[#entries + 1] = {
        ld = LineData,
        ax = startPos.X,
        ay = startPos.Y,
        bx = endPos.X,
        by = endPos.Y
      }
    end
  end
  local yTrunkForLine = computeYTrunkByGroup(entries)
  for _, e in ipairs(entries) do
    local LineData = e.ld
    local nodeKey = (LineData.StartNodeID or 0) .. "_" .. (LineData.EndNodeID or 0)
    if type(segmentFilter) == "table" then
      if 1 == segmentFilter[nodeKey] then
        local swName = 0 == LineData.StartNodeID and "MainStage" or "Node_" .. LineData.StartNodeID
        showLineAnchorDot(board, swName, "post")
      end
    elseif not segmentFilter or 1 == segmentFilter then
      local swName = 0 == LineData.StartNodeID and "MainStage" or "Node_" .. LineData.StartNodeID
      showLineAnchorDot(board, swName, "post")
    end
    local ax, ay, bx, by = e.ax, e.ay, e.bx, e.by
    local yTrunk = yTrunkForLine[LineData]
    local points
    if nil ~= yTrunk then
      points, _ = OrthogonalRouter.RouteFanInToSameEnd(ax, ay, bx, by, yTrunk)
    else
      points = OrthogonalRouter.RouteOrthogonalXY(ax, ay, bx, by, OrthogonalRouter.DefaultHorizontalFirst)
    end
    local segCount = #points - 1
    LineData.SegmentCount = segCount
    local poly = {}
    for i = 1, #points do
      local p = points[i]
      poly[i] = {
        x = p.x,
        y = p.y
      }
    end
    LineData.Polyline = poly
    logLineRoute(LineData, points)
    local layoutMgr = board and board.LayoutMgr
    if layoutMgr and layoutMgr.CreateBendDotAt and #points >= 3 then
      local pendingDots = board._UIAnimPendingDotIndices
      for bi = 2, #points - 1 do
        layoutMgr:CreateBendDotAt(points[bi].x, points[bi].y, pendingDots)
      end
    end
    createBendEndpointDots(layoutMgr, e, board._UIAnimPendingDotIndices)
    if type(segmentFilter) == "table" then
      local segIdx = segmentFilter[nodeKey]
      if segIdx and segCount >= segIdx then
        pushLogicalConnection(panel, cfgIdx, board, newIndices, UE.FVector2D(points[segIdx].x, points[segIdx].y), UE.FVector2D(points[segIdx + 1].x, points[segIdx + 1].y), LineData)
      end
    elseif segmentFilter then
      if segmentFilter <= segCount then
        pushLogicalConnection(panel, cfgIdx, board, newIndices, UE.FVector2D(points[segmentFilter].x, points[segmentFilter].y), UE.FVector2D(points[segmentFilter + 1].x, points[segmentFilter + 1].y), LineData)
      end
    else
      for i = 1, segCount do
        pushLogicalConnection(panel, cfgIdx, board, newIndices, UE.FVector2D(points[i].x, points[i].y), UE.FVector2D(points[i + 1].x, points[i + 1].y), LineData)
      end
    end
  end
  return newIndices
end

function lc_NodeState_LogicalConnection:ScheduleRefreshLogicalConnections(LineList)
  self:RefreshLogicalConnectionsFromLineList(LineList)
end

return lc_NodeState_LogicalConnection
