local CameraMoveAction = {}

function CameraMoveAction.New(dragPanel, targetCenter, targetScale, duration)
  _SP.Logger.LogFormat("[CBN_CAM] CameraMoveAction.New target=(%s,%s) scale=%s dur=%s dragPanel=%s", tostring(targetCenter and targetCenter.X), tostring(targetCenter and targetCenter.Y), tostring(targetScale), tostring(duration), tostring(nil ~= dragPanel))
  return setmetatable({
    _dragPanel = dragPanel,
    _target = targetCenter,
    _targetScale = targetScale,
    _duration = duration or 0.5,
    _elapsed = 0,
    _bStarted = false
  }, {__index = CameraMoveAction})
end

function CameraMoveAction:UpdateStep(dt)
  if not self._bStarted then
    if self._dragPanel then
      _SP.Logger.LogFormat("[CBN_CAM] CameraMoveAction.UpdateStep \233\166\150\230\172\161\230\137\167\232\161\140 target=(%s,%s) scale=%s dur=%s", tostring(self._target and self._target.X), tostring(self._target and self._target.Y), tostring(self._targetScale), tostring(self._duration))
      self._dragPanel:QueueProgressPanZoomFromCurrent(self._target, self._targetScale, self._duration, -1)
    end
    self._bStarted = true
  end
  self._elapsed = self._elapsed + dt
  return math.min(self._elapsed / self._duration, 1.0)
end

function CameraMoveAction:UnInitialize()
end

local NodeFadeInAction = {}

function NodeFadeInAction.New(nodeWidgets, duration, applyPresentation)
  return setmetatable({
    _nodeWidgets = nodeWidgets,
    _duration = duration or 0.5,
    _applyPresentation = applyPresentation,
    _elapsed = 0,
    _bStarted = false
  }, {__index = NodeFadeInAction})
end

function NodeFadeInAction:UpdateStep(dt)
  if not self._bStarted then
    local n = 0
    for _, nodeState in pairs(self._nodeWidgets) do
      local bp = nodeState.WidgetBP
      if bp then
        local bApplied = self._applyPresentation and self._applyPresentation(nodeState) or false
        bp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if not bApplied and bp.Common_In then
          _SP.Logger.LogFormat("[CBN_COMMONIN] NodeFadeInAction node=%s play Common_In (tail step, \230\151\160\229\191\171\231\133\167\230\149\176\230\141\174)", tostring(nodeState.NodeName or "?"))
          bp:PlayAnimation(bp.Common_In, 0, 1, 0, 1, false)
        end
        n = n + 1
      end
    end
    self._bStarted = true
  end
  self._elapsed = self._elapsed + dt
  return math.min(self._elapsed / self._duration, 1.0)
end

function NodeFadeInAction:UnInitialize()
end

local CaseRouteSegmentGroup = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_BoardDataAssembler").CaseRouteSegmentGroup
local LineDrawAction = {}
local LINE_STEP_WAIT_TIMEOUT = 2.0

function LineDrawAction.New(logicalConn, lineList, edgeType)
  return setmetatable({
    _logicalConn = logicalConn,
    _lineList = lineList,
    _edgeType = edgeType,
    _segDuration = 0.5,
    _elapsed = 0,
    _bStarted = false,
    _newLineIndices = nil,
    _bCompleted = false,
    _waitLineElapsed = 0,
    _phases = nil,
    _curPhase = 0,
    _curPhaseStep = 0,
    _totalSteps = 0
  }, {__index = LineDrawAction})
end

function LineDrawAction:_buildPhases()
  local phases = {
    {},
    {},
    {}
  }
  local edgeType = self._edgeType
  for _, ld in ipairs(self._lineList or {}) do
    if (ld.EdgeType or 1) == edgeType then
      local segGroup = ld.SegmentGroup
      local segCount = ld.SegmentCount or 1
      if segGroup then
        local phaseIdx
        if segGroup == CaseRouteSegmentGroup.T1 then
          phaseIdx = 1
        elseif segGroup == CaseRouteSegmentGroup.T2 then
          phaseIdx = 2
        elseif segGroup == CaseRouteSegmentGroup.T3 then
          phaseIdx = 3
        else
          phaseIdx = 1
        end
        for i = 1, segCount do
          self:_addToPhase(phases[phaseIdx], ld, i)
        end
      end
    end
  end
  local nonEmpty = {}
  for _, p in ipairs(phases) do
    if next(p) then
      p.maxSteps = self:_computeMaxSteps(p)
      nonEmpty[#nonEmpty + 1] = p
    end
  end
  self._phases = nonEmpty
  self._totalSteps = 0
  for _, p in ipairs(nonEmpty) do
    self._totalSteps = self._totalSteps + p.maxSteps
  end
end

function LineDrawAction:_addToPhase(phase, ld, segIdx)
  local key = (ld.StartNodeID or 0) .. "_" .. (ld.EndNodeID or 0)
  local arr = phase[key]
  if not arr then
    arr = {}
    phase[key] = arr
  end
  arr[#arr + 1] = segIdx
end

function LineDrawAction:_computeMaxSteps(phase)
  local m = 0
  for _, segs in pairs(phase) do
    if type(segs) == "table" and m < #segs then
      m = #segs
    end
  end
  return m
end

function LineDrawAction:_revealPhaseEndpointDots()
  local phase = self._phases[self._curPhase]
  if not phase then
    return
  end
  local board = self._logicalConn and self._logicalConn._board
  if not board or not board.ShowUIAnimLineDotForNode then
    return
  end
  local seen = {}
  for _, ld in ipairs(self._lineList or {}) do
    if (ld.EdgeType or 1) == self._edgeType then
      local segs = phase[(ld.StartNodeID or 0) .. "_" .. (ld.EndNodeID or 0)]
      if segs and segs[#segs] == (ld.SegmentCount or 1) and not ld.EndBendRole then
        local ewName = 0 == ld.EndNodeID and "MainStage" or "Node_" .. ld.EndNodeID
        if not seen[ewName] then
          seen[ewName] = true
          board:ShowUIAnimLineDotForNode(ewName, "pre")
          _SP.Logger.LogFormat("[CBN_DOT] LineDraw \231\155\184\228\189\141%d \230\156\171\231\171\175 reddot %s pre", self._curPhase, ewName)
        end
      end
    end
  end
end

function LineDrawAction:_revealPhaseBendDots()
  local phase = self._phases[self._curPhase]
  if not phase then
    return
  end
  local board = self._logicalConn and self._logicalConn._board
  local lg = board and board.LayoutMgr
  if not lg or not lg.RevealBendDotAtCoord then
    return
  end
  for _, ld in ipairs(self._lineList or {}) do
    if (ld.EdgeType or 1) == self._edgeType then
      local segs = phase[(ld.StartNodeID or 0) .. "_" .. (ld.EndNodeID or 0)]
      local poly = ld.Polyline
      if segs then
        local maxSegIdx = segs[#segs]
        if poly then
          for k = 2, math.min(#poly - 1, maxSegIdx + 1) do
            lg:RevealBendDotAtCoord(poly[k].x, poly[k].y)
          end
        end
        if segs[#segs] == (ld.SegmentCount or 1) and ld.EndBendRole then
          local p = lg:GetBendPointPosition(ld.EndNodeID, ld.EndBendRole)
          if p then
            lg:RevealBendDotAtCoord(p.X, p.Y)
            _SP.Logger.LogFormat("[CBN_DOT] LineDraw \231\155\184\228\189\141%d \230\156\171\231\171\175 bend %s \230\143\173\231\164\186 (%.1f,%.1f)", self._curPhase, tostring(ld.EndNodeID), p.X, p.Y)
          end
        end
        if 1 == segs[1] and ld.StartBendRole then
          local p = lg:GetBendPointPosition(ld.StartNodeID, ld.StartBendRole)
          if p then
            lg:RevealBendDotAtCoord(p.X, p.Y)
            _SP.Logger.LogFormat("[CBN_DOT] LineDraw \231\155\184\228\189\141%d \232\181\183\231\130\185 bend %s \230\143\173\231\164\186 (%.1f,%.1f)", self._curPhase, tostring(ld.StartNodeID), p.X, p.Y)
          end
        end
      end
    end
  end
end

function LineDrawAction:_drawCurrentPhaseStep()
  local phase = self._phases[self._curPhase]
  local step = self._curPhaseStep
  local segFilter = {}
  for nodeKey, segs in pairs(phase) do
    if type(segs) == "table" and step <= #segs then
      segFilter[nodeKey] = segs[step]
    end
  end
  self._newLineIndices = self._logicalConn:RefreshLogicalConnectionsByEdgeType(self._lineList, self._edgeType, segFilter)
  self._logicalConn:TryPlayUIAnimLineAnims(self._newLineIndices)
end

function LineDrawAction:_currentStepLinesPending()
  local board = self._logicalConn and self._logicalConn._board
  local pending = board and board._UIAnimPendingLineAnimIndices
  if not pending or not self._newLineIndices then
    return false
  end
  for _, widx in ipairs(self._newLineIndices) do
    if pending[widx] then
      return true
    end
  end
  return false
end

function LineDrawAction:UpdateStep(dt)
  if not self._bStarted then
    local board = self._logicalConn._board
    if board and board._StageAdvanceUIAnimPending and board.bInUIAnimState then
      board._UIAnimPendingLineAnimIndices = board._UIAnimPendingLineAnimIndices or {}
    end
    self._logicalConn:RefreshLogicalConnectionsByEdgeType(self._lineList, self._edgeType, {})
    self:_buildPhases()
    if 0 == #self._phases then
      self._bStarted = true
      self._bCompleted = true
      return 1.0
    end
    self._curPhase = 1
    self._curPhaseStep = 1
    self:_drawCurrentPhaseStep()
    self._bStarted = true
    self._elapsed = 0
  end
  self._elapsed = self._elapsed + dt
  if self._elapsed >= self._segDuration then
    if self:_currentStepLinesPending() and self._waitLineElapsed < LINE_STEP_WAIT_TIMEOUT then
      self._elapsed = self._segDuration
      self._waitLineElapsed = self._waitLineElapsed + dt
      self._logicalConn:TryPlayUIAnimLineAnims(self._newLineIndices)
    elseif not self:_currentStepLinesPending() and self._waitLineElapsed > 0 and self._waitLineElapsed < LINE_STEP_WAIT_TIMEOUT then
      self._elapsed = 0
      self._waitLineElapsed = 0
    else
      self._waitLineElapsed = 0
      local phase = self._phases[self._curPhase]
      if self._curPhaseStep < phase.maxSteps then
        self._curPhaseStep = self._curPhaseStep + 1
        self._elapsed = 0
        self:_drawCurrentPhaseStep()
      elseif self._curPhase < #self._phases then
        self:_revealPhaseEndpointDots()
        self:_revealPhaseBendDots()
        self._curPhase = self._curPhase + 1
        self._curPhaseStep = 1
        self._elapsed = 0
        self:_drawCurrentPhaseStep()
      else
        self:_revealPhaseEndpointDots()
        self:_revealPhaseBendDots()
      end
    end
  end
  local completedSteps = 0
  for i = 1, self._curPhase - 1 do
    completedSteps = completedSteps + self._phases[i].maxSteps
  end
  completedSteps = completedSteps + (self._curPhaseStep - 1)
  local total = self._segDuration * self._totalSteps
  if total <= 0 then
    self._bCompleted = true
    return 1.0
  end
  local progress = completedSteps * self._segDuration + self._elapsed
  local alpha = math.min(progress / total, 1.0)
  if not self._bCompleted and alpha >= 1.0 then
    self._logicalConn:TryPlayUIAnimLineAnims()
    if self._logicalConn:HasPendingUIAnimLineAnims() then
      return math.min(alpha, 0.99)
    end
    self._bCompleted = true
  end
  return alpha
end

function LineDrawAction:UnInitialize()
  local board = self._logicalConn._board
  if board and board.OnUIAnimLineDrawStepCompleted then
    board:OnUIAnimLineDrawStepCompleted(self._edgeType)
  end
  for _, ld in ipairs(self._lineList or {}) do
    local swName = 0 == ld.StartNodeID and "MainStage" or "Node_" .. ld.StartNodeID
    if board.ShowUIAnimLineDotForNode then
      board:ShowUIAnimLineDotForNode(swName, "post")
    else
      local startDot = board:GetWidgetPostDot(swName)
      if startDot then
        startDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    local ewName = 0 == ld.EndNodeID and "MainStage" or "Node_" .. ld.EndNodeID
    local endDot = board:GetWidgetPreDot(ewName)
    if board.ShowUIAnimLineDotForNode then
      board:ShowUIAnimLineDotForNode(ewName, "pre")
    elseif endDot then
      endDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if board and board.RevealUIAnimEndNodeOnLineReach and board._StageAdvanceUIAnimPending then
      board:RevealUIAnimEndNodeOnLineReach(ld.EndNodeID)
    end
  end
end

local StandbyAction = {}

function StandbyAction.New(duration)
  return setmetatable({
    _duration = duration or 0.5,
    _elapsed = 0
  }, {__index = StandbyAction})
end

function StandbyAction:UpdateStep(dt)
  self._elapsed = self._elapsed + dt
  return math.min(self._elapsed / self._duration, 1.0)
end

function StandbyAction:UnInitialize()
end

local ScenarioWaitAction = {}
local SCENARIO_WAIT_MAX_DURATION = 60

function ScenarioWaitAction.New(panel, scenarioID, bLazyEnqueue)
  return setmetatable({
    _bScenarioWaitAction = true,
    _panel = panel,
    _scenarioID = scenarioID,
    _bLazyEnqueue = bLazyEnqueue or false,
    _elapsed = 0,
    _bStarted = false,
    _bScenarioStarted = false,
    _bComplete = false,
    _bMaskCollapsed = false,
    _playOverHandle = nil
  }, {__index = ScenarioWaitAction})
end

function ScenarioWaitAction:_MarkComplete()
  if self._bComplete then
    return
  end
  self._bComplete = true
  local panel = self._panel
  if not (panel and panel.ViewModel) or not panel.ViewModel.SavedBindingTextSources then
    return
  end
  if panel.SetWidgetLuaBindingValue and self._bMaskCollapsed then
    panel:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Visible)
    self._bMaskCollapsed = false
  end
  if panel.FlushStageScenarioPendingAfterClue then
    panel:FlushStageScenarioPendingAfterClue()
  end
end

function ScenarioWaitAction:_OnScenarioPlayOver(ScenarioInstanceID)
  if self._bComplete then
    return
  end
  if self._scenarioID ~= nil then
    if tonumber(ScenarioInstanceID) == tonumber(self._scenarioID) then
      self:_MarkComplete()
    end
    return
  end
  self._bScenarioStarted = true
end

function ScenarioWaitAction:_RegisterPlayOverCallback()
  local panel = self._panel
  local sys = panel and panel.ScenarioSys
  if not sys or not sys.MultiCastDelegate_OnScenarioPlayOver then
    return
  end
  self._playOverHandle = sys.MultiCastDelegate_OnScenarioPlayOver:Register(self, self._OnScenarioPlayOver)
end

function ScenarioWaitAction:_UnregisterPlayOverCallback()
  if not self._playOverHandle then
    return
  end
  local panel = self._panel
  local sys = panel and panel.ScenarioSys
  if sys and sys.MultiCastDelegate_OnScenarioPlayOver then
    sys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self._playOverHandle)
  end
  self._playOverHandle = nil
end

function ScenarioWaitAction:UpdateStep(dt)
  if not self._bStarted then
    self._bStarted = true
    local panel = self._panel
    if self._bLazyEnqueue and panel and panel.EnqueueStageScenarioGateImmediately then
      panel:EnqueueStageScenarioGateImmediately(self._scenarioID)
    end
    local bHadPendingBeforeFlush = panel and panel.HasPendingScenarioPlayList and panel:HasPendingScenarioPlayList()
    if bHadPendingBeforeFlush then
      panel:FlushPendingScenarioPlayListImmediately()
    end
    if panel and panel.SetWidgetLuaBindingValue and (self._scenarioID ~= nil or bHadPendingBeforeFlush) then
      panel:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Collapsed)
      self._bMaskCollapsed = true
    end
    if not bHadPendingBeforeFlush and (not (panel and panel.IsScenarioPlaying) or not panel:IsScenarioPlaying()) then
      self:_MarkComplete()
    end
    self:_RegisterPlayOverCallback()
  end
  self._elapsed = self._elapsed + dt
  local panel = self._panel
  if panel and panel.IsScenarioPlaying and panel:IsScenarioPlaying() then
    self._bScenarioStarted = true
  end
  if self._bComplete then
    return 1.0
  end
  if self._bScenarioStarted and panel and panel.IsScenarioPlaying and not panel:IsScenarioPlaying() then
    self:_MarkComplete()
    return 1.0
  end
  if self._elapsed >= SCENARIO_WAIT_MAX_DURATION then
    _SP.Logger.LogWarn("[CBN_SCENARIO] ScenarioWaitAction \231\173\137\229\190\133\229\137\167\230\131\133\232\182\133\230\151\182\229\188\186\229\136\182\230\148\190\232\161\140 %.0fs scenarioID=%s", SCENARIO_WAIT_MAX_DURATION, tostring(self._scenarioID))
    self:_MarkComplete()
    return 1.0
  end
  return 0.95
end

function ScenarioWaitAction:UnInitialize()
  self:_UnregisterPlayOverCallback()
end

return {
  CameraMoveAction = CameraMoveAction,
  NodeFadeInAction = NodeFadeInAction,
  LineDrawAction = LineDrawAction,
  StandbyAction = StandbyAction,
  ScenarioWaitAction = ScenarioWaitAction
}
