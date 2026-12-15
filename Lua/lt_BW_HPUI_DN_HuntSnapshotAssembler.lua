local M = {}

local function buildMilestoneRecordsFromPhases(Context, phases)
  local N = Context.NodeDisplayState
  local colCount = Context.ColumnCount
  local Out = {}
  for _, ph in ipairs(phases or {}) do
    local slot = ph.orderIndex
    if slot >= 1 and colCount >= slot then
      local cid = ph.orderIndex
      local uiState = N.Lock
      if ph.phaseState == Context.PhaseState.Completed or ph.isLastPhase and Context.HuntIsCompleted then
        uiState = N.Collected
      elseif ph.playerReached then
        uiState = N.Get
      end
      Out[#Out + 1] = {
        slotIndex = slot,
        boundConfigId = cid,
        uiState = uiState
      }
    end
  end
  return Out
end

local function clueUnitsFromEvents(Host, eventList)
  local Units = {}
  for _, eventId in ipairs(eventList or {}) do
    local eid = eventId
    local nodeId = Host.EventSlotNodeMap and Host.EventSlotNodeMap[eid] or 0
    local completed = false
    local ev = Host.FlowChartState and Host.FlowChartState.EventMap and Host.FlowChartState.EventMap[eid]
    if ev and ev.Completed then
      completed = true
    end
    Units[#Units + 1] = {
      eventId = eid,
      configId = nodeId,
      completed = completed
    }
  end
  return Units
end

function M.AssembleFromFormalHost(Context, Host, hasAcceptedHunt)
  local columnVisible = Context.ColumnVisible
  local P = Context.PageState
  local isHuntCompleted = hasAcceptedHunt and Host.CurrentHuntObject and Host.CurrentHuntObject:IsCompleted() or false
  local Snap = {
    pageState = not (not hasAcceptedHunt or isHuntCompleted) and P.Claimed or P.Unclaimed,
    pipelineProgress = Host.RuntimeCurrentStage or 1,
    phases = {},
    milestoneRecords = {}
  }
  if Snap.pageState ~= P.Claimed then
    return Snap
  end
  local colCount = Context.ColumnCount
  local Phases = {}
  local colReached = columnVisible
  for col = 1, colCount do
    local eventList = Context.EventIdListByPanelColumn and Context.EventIdListByPanelColumn[col] or {}
    local clues = clueUnitsFromEvents(Host, eventList)
    local isLast = col == colCount
    local phaseState = Context.PhaseStates and Context.PhaseStates[col] or 0
    Phases[#Phases + 1] = {
      orderIndex = col,
      playerReached = colReached and true == colReached[col],
      phaseState = phaseState,
      isLastPhase = isLast,
      clueUnits = clues
    }
  end
  Snap.notebookColumnCount = colCount
  Snap.phases = Phases
  Snap.milestoneRecords = buildMilestoneRecordsFromPhases(Context, Phases)
  return Snap
end

function M.ClueFiveSlotVisibility(clueCount)
  local c = clueCount or 0
  if c >= 5 then
    c = 5
  end
  local T = {
    [0] = {
      false,
      false,
      false,
      false,
      false
    },
    [1] = {
      false,
      false,
      true,
      false,
      false
    },
    [2] = {
      false,
      true,
      false,
      true,
      false
    },
    [3] = {
      true,
      false,
      true,
      false,
      true
    },
    [4] = {
      true,
      true,
      false,
      true,
      true
    },
    [5] = {
      true,
      true,
      true,
      true,
      true
    }
  }
  return T[c] or T[0]
end

function M.ValidateSnapshotShape(snap, Context)
  if not snap then
    return false, "SHAPE_INVALID", "snap_nil"
  end
  local P = Context.PageState
  if type(snap.pageState) ~= "number" or snap.pageState ~= P.Unclaimed and snap.pageState ~= P.Claimed then
    return false, "SHAPE_INVALID", "pageState"
  end
  local phases = snap.phases or {}
  local maxColDefault = Context.ColumnCount
  local maxCol = snap.notebookColumnCount
  if nil == maxCol then
    maxCol = maxColDefault
  end
  if maxCol < #phases then
    return false, "SHAPE_INVALID", "phases_gt_column_cap"
  end
  local milestones = snap.milestoneRecords or {}
  if maxCol < #milestones then
    return false, "SHAPE_INVALID", "milestones_gt_column_cap"
  end
  local MilestoneSlotSeen = {}
  local colCap = snap.notebookColumnCount or Context.ColumnCount
  for _, rec in ipairs(milestones) do
    local si = rec.slotIndex
    if type(si) ~= "number" or si < 1 or colCap < si then
      return false, "SHAPE_INVALID", "milestone_slotIndex_range"
    end
    if MilestoneSlotSeen[si] then
      return false, "SHAPE_INVALID", "milestone_slot_dup"
    end
    MilestoneSlotSeen[si] = true
    if "number" ~= type(rec.uiState) then
      return false, "SHAPE_INVALID", "milestone_uiState_type"
    end
    if rec.uiState < 1 or rec.uiState > 3 then
      return false, "SHAPE_INVALID", "milestone_uiState_range"
    end
    if "number" ~= type(rec.boundConfigId) then
      return false, "SHAPE_INVALID", "milestone_configId_type"
    end
  end
  if nil ~= snap.pipelineProgress and "number" ~= type(snap.pipelineProgress) then
    return false, "SHAPE_INVALID", "pipelineProgress_type"
  end
  return true, nil, nil
end

function M.ValidatePhaseBusinessRules(snap)
  if not snap then
    return false, "SHAPE_INVALID", "snap_nil"
  end
  return true, nil, nil
end

return M
