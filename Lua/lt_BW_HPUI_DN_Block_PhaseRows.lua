local Binder = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_PhaseSlotBinder")
local NotebookSnapshot = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_HuntSnapshotAssembler")
local Block_PhaseRows = {}

local function applySwitcher(host, phase, visualCol)
  if not host.WidgetBinding or not phase then
    return
  end
  local Key = string.format("DetectiveNotebook%02d_WidgetSwitcher_Node_ActiveWidgetIndex", visualCol)
  host:SetBindingProperty(Key, phase.isLastPhase and 0 or 1)
end

local function getPhasePStageID(Fds, HuntConfig, displayOrderIndex)
  local segments = Fds:GetNotebookTrimmedDisplaySegments(HuntConfig, nil)
  local seg = segments[displayOrderIndex]
  local ids = seg and seg.pStageIds
  local stageId = ids and ids[1] or 0
  return stageId
end

local function applyPanels(host, visualCol, dataCol, displayStage, maxSlotsPerColumn, huntObject, huntConfig, fds)
  local showUp = false
  if huntObject and huntConfig then
    local stageId = getPhasePStageID(fds, huntConfig, dataCol)
    if 0 ~= stageId then
      showUp = huntObject:IsStageCompleted(stageId)
    end
  end
  for i = 1, maxSlotsPerColumn do
    host:SetBindingVisibility(string.format("DetectiveNotebook%02d_Panel_Up%02d_Visibility", visualCol, i), showUp)
  end
end

local function applyFiveSlots(host, visualCol, phase, maxSlotsPerColumn)
  local clueCount = phase and #(phase.clueUnits or {}) or 0
  host:ApplyColumnSlotBoxes(visualCol, math.min(clueCount, maxSlotsPerColumn))
end

local function applyImgLines(host, visualCol, phase, maxSlotsPerColumn, showLines)
  local clueCount = phase and #(phase.clueUnits or {}) or 0
  local nodeCount = math.min(clueCount, maxSlotsPerColumn)
  host:ApplyColumnImgLines(visualCol, nodeCount, showLines)
end

local function computeVisualSlots(clueUnits, maxSlotsPerColumn)
  local clueCount = math.min(#clueUnits, maxSlotsPerColumn)
  local Vis = NotebookSnapshot.ClueFiveSlotVisibility(clueCount)
  local visibleSlots = {}
  for i = 1, maxSlotsPerColumn do
    if Vis[i] then
      visibleSlots[#visibleSlots + 1] = i
    end
  end
  local SlotByEventId = {}
  for idx, clue in ipairs(clueUnits) do
    if idx <= #visibleSlots and clue.eventId then
      SlotByEventId[clue.eventId] = visibleSlots[idx]
    end
  end
  return SlotByEventId
end

function Block_PhaseRows.Apply(host, snap)
  local P = host:GetFlowChartDataSystem():GetHuntNotebookPageState()
  if snap.pageState ~= P.Claimed then
    return
  end
  local Fds = host:GetFlowChartDataSystem()
  local maxEventSlots = Fds:GetDetectiveNotebookLayoutConstants().MaxEventSlotsPerColumn
  local displayStage = host.CurrentHuntObject and host.CurrentHuntObject.GetDisplayStageIndex and host.CurrentHuntObject:GetDisplayStageIndex() or 1
  local colCap = snap.notebookColumnCount or Fds:GetDetectiveNotebookColumnCount()
  local Bound = Binder.ResolveFixedColumnSlots(snap.phases, colCap)
  local VisualSlotByEvent = {}
  for VisualCol = 1, colCap do
    local Entry = Bound[VisualCol]
    if Entry and Entry.phase and not Entry.collapsed then
      local SlotMap = computeVisualSlots(Entry.phase.clueUnits or {}, maxEventSlots)
      for Eid, VisSlot in pairs(SlotMap) do
        VisualSlotByEvent[Eid] = VisSlot
      end
    end
  end
  local ClickRouteByPrefix = {}
  host.EventUiPrefixClickRouteByPrefix = ClickRouteByPrefix
  for VisualCol = 1, colCap do
    local Entry = Bound[VisualCol]
    local Phase = Entry.phase
    local BinderCollapsed = Entry.collapsed == true
    local RowHidden = BinderCollapsed or not Phase or true ~= Phase.playerReached
    if Phase and true == Phase.isLastPhase and not BinderCollapsed and host.CurrentHuntObject ~= nil then
      RowHidden = false
    end
    host:SetBindingVisibility(string.format("DetectiveNotebook%02d_Visibility", VisualCol), not RowHidden)
    if RowHidden or not Phase then
      applyFiveSlots(host, VisualCol, nil, maxEventSlots)
      applyImgLines(host, VisualCol, nil, maxEventSlots, false)
      host:ApplyColumnNavigationContext(VisualCol, 1)
    else
      local dataCol = colCap - VisualCol + 1
      applySwitcher(host, Phase, VisualCol)
      applyPanels(host, VisualCol, dataCol, displayStage, maxEventSlots, host.CurrentHuntObject, host.CurrentHuntConfig, Fds)
      applyFiveSlots(host, VisualCol, Phase, maxEventSlots)
      applyImgLines(host, VisualCol, Phase, maxEventSlots, dataCol > 1 and displayStage >= dataCol)
      local clueCount = #(Phase.clueUnits or {})
      host:ApplyColumnNavigationContext(VisualCol, math.min(clueCount, maxEventSlots))
    end
  end
  for VisualCol = 1, colCap do
    local Entry = Bound[VisualCol]
    local Phase = Entry.phase
    if Phase and not Entry.collapsed then
      for _, Clue in ipairs(Phase.clueUnits or {}) do
        local Eid = Clue.eventId
        local VisSlot = VisualSlotByEvent[Eid]
        if Eid and VisSlot then
          local DesiredPrefix = string.format("DetectiveNotebook%02d_Event%02d", VisualCol, VisSlot)
          if host.RefreshEventItem then
            host:RefreshEventItem(Eid, DesiredPrefix)
            ClickRouteByPrefix[DesiredPrefix] = Eid
          end
        end
      end
    end
  end
end

function Block_PhaseRows.RefreshAllColumnPanels(host)
  local Fds = host:GetFlowChartDataSystem()
  if not (host.WidgetBinding and host.CurrentHuntObject) or not host.CurrentHuntConfig then
    return
  end
  local Layout = Fds:GetDetectiveNotebookLayoutConstants()
  local maxSlots = Layout.MaxEventSlotsPerColumn
  local displayStage = host.CurrentHuntObject.GetDisplayStageIndex and host.CurrentHuntObject:GetDisplayStageIndex() or 1
  local colCap = Layout.MaxColumnCount
  if host.CurrentHuntObject and host.CurrentHuntObject.GetNotebookDisplaySegmentCount then
    local segCount = host.CurrentHuntObject:GetNotebookDisplaySegmentCount()
    if segCount > 0 then
      colCap = math.min(segCount, colCap)
    end
  end
  for visualCol = 1, colCap do
    local dataCol = colCap - visualCol + 1
    applyPanels(host, visualCol, dataCol, displayStage, maxSlots, host.CurrentHuntObject, host.CurrentHuntConfig, Fds)
  end
end

return Block_PhaseRows
