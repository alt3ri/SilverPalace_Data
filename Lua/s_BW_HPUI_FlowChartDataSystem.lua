local s_BW_HPUI_FlowChartDataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HuntStageUtil = require("Module/CommonSubModule/SubModule_Hunt/Data/lt_H_D_HuntStageUtil")
local SMC_BW_HuntProcessBoardUI = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/SMC_BW_HuntProcessBoardUI")
local NotebookSnapshot = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_HuntSnapshotAssembler")

function s_BW_HPUI_FlowChartDataSystem:ComputeNotebookEventUnlockDisplayStage(_FormalFlowData, Column)
  local L = self:GetDetectiveNotebookLayoutConstants()
  if Column < 1 or Column > L.MaxColumnCount then
    return 1
  end
  return L.DisplayShowColumnMinStage[Column] or Column
end

function s_BW_HPUI_FlowChartDataSystem:BuildDetectiveNotebookColumnVisibility(hasHunt, displayStage, L)
  L = L or self:GetDetectiveNotebookLayoutConstants()
  local stages = L.DisplayShowColumnMinStage
  local n = L.MaxColumnCount
  local out = {}
  for col = 1, n do
    local minSt = stages and stages[col]
    minSt = minSt or col
    out[col] = hasHunt and displayStage >= minSt
  end
  return out
end

function s_BW_HPUI_FlowChartDataSystem:BuildNotebookPipelineDisplaySegments(stageIdList)
  local mergeTail = self:GetDetectiveNotebookLayoutConstants().PipelineMergeTailStageCount
  return HuntStageUtil.BuildNotebookPipelineDisplaySegments(stageIdList, mergeTail)
end

function s_BW_HPUI_FlowChartDataSystem:TrimNotebookDisplaySegmentsToColumnCount(segments, columnCount, huntId)
  if columnCount >= #segments then
    return segments
  end
  _SP.Logger.LogWarn(string.format("[DetectiveNotebook] HuntID=%s segments=%d > MaxColumnCount=%d; using tail-aligned trim. Extend UIBP columns or shorten pipeline.", tostring(huntId or ""), #segments, columnCount))
  return HuntStageUtil.TrimNotebookDisplaySegmentsToColumnCount(segments, columnCount)
end

function s_BW_HPUI_FlowChartDataSystem:GetNotebookTrimmedDisplaySegments(HuntConfig, huntId)
  if not HuntConfig then
    return {}
  end
  local pipelineStageIds = HuntConfig.StageIDList or {}
  local segments = self:BuildNotebookPipelineDisplaySegments(pipelineStageIds)
  return self:TrimNotebookDisplaySegmentsToColumnCount(segments, self:GetDetectiveNotebookLayoutConstants().MaxColumnCount, huntId)
end

function s_BW_HPUI_FlowChartDataSystem:GetNotebookDisplaySegmentSourceNodeIdList(HuntConfig, HuntUIConfig, segment)
  local ids = segment.pStageIds
  if not ids or 0 == #ids then
    return nil
  end
  if 1 == #ids then
    local cfg = self:GetStageConfig(ids[1])
    return cfg and cfg.NodeIDList or nil
  end
  local bBossSplit = self:IsBossFlowSplit(HuntConfig, HuntUIConfig)
  if bBossSplit then
    local invSid = self:GetBossInvestigateStageID(HuntConfig, HuntUIConfig)
    local invCfg = self:GetStageConfig(invSid)
    return invCfg and invCfg.NodeIDList or nil
  end
  local bossCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, self:GetBossNodeStageID(HuntConfig))
  return bossCfg and bossCfg.NodeIDList or nil
end

function s_BW_HPUI_FlowChartDataSystem:RebuildDetectiveNotebookFlowChartLayout(HuntObject, HuntConfig, HuntUIConfig)
  local Layout = self:GetDetectiveNotebookLayoutConstants()
  local NotebookFlowChartEventConfig = {}
  local FlowChartState = {
    EventMap = {}
  }
  local EventSlotNodeMap = {}
  if not (HuntObject and HuntConfig) or not HuntUIConfig then
    return {}, NotebookFlowChartEventConfig, FlowChartState, EventSlotNodeMap
  end
  local HuntID = HuntObject:GetHuntID()
  local segments = self:GetNotebookTrimmedDisplaySegments(HuntConfig, HuntID)
  local eventId = 0
  for col = 1, Layout.MaxColumnCount do
    local unlock = self:ComputeNotebookEventUnlockDisplayStage(nil, col)
    local segment = segments[col]
    local rawNodeList = segment and self:GetNotebookDisplaySegmentSourceNodeIdList(HuntConfig, HuntUIConfig, segment) or nil
    local nodes = rawNodeList or {}
    if #nodes > Layout.MaxEventSlotsPerColumn then
      local HuntID = HuntObject:GetHuntID()
      _SP.Logger.LogWarn(string.format("[DetectiveNotebook] HuntID=%s column=%d displayNodeCount=%d > MaxEventSlotsPerColumn=%d; truncating. Fix table.", tostring(HuntID), col, #nodes, Layout.MaxEventSlotsPerColumn))
    end
    local n = math.min(#nodes, Layout.MaxEventSlotsPerColumn)
    local Vis = NotebookSnapshot.ClueFiveSlotVisibility(n)
    local visibleSlots = {}
    for i = 1, Layout.MaxEventSlotsPerColumn do
      if Vis[i] then
        visibleSlots[#visibleSlots + 1] = i
      end
    end
    for row = 1, n do
      eventId = eventId + 1
      local nodeId = nodes[row]
      local clueTypeVal
      if nodeId and 0 ~= nodeId then
        local clueRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, nodeId)
        if clueRow then
          clueTypeVal = clueRow.Type
        end
      end
      local visualSlot = visibleSlots[row] or row
      NotebookFlowChartEventConfig[eventId] = {
        Stage = unlock,
        Column = col,
        SlotInColumn = visualSlot,
        Type = clueTypeVal
      }
      if nodeId and 0 ~= nodeId then
        EventSlotNodeMap[eventId] = nodeId
      else
        EventSlotNodeMap[eventId] = 0
      end
      local completed = nodeId and 0 ~= nodeId and (HuntObject:IsNodeCompleted(nodeId) or HuntObject:IsNodeAbandoned(nodeId)) or false
      FlowChartState.EventMap[eventId] = {Completed = completed}
    end
  end
  return segments, NotebookFlowChartEventConfig, FlowChartState, EventSlotNodeMap
end

function s_BW_HPUI_FlowChartDataSystem:OnConstruct(waitingList)
end

function s_BW_HPUI_FlowChartDataSystem:OnInitialize(waitingList)
end

function s_BW_HPUI_FlowChartDataSystem:GetHuntModule()
  local HuntModule = self:GetOtherSubModule("MonsterHunt")
  return HuntModule
end

function s_BW_HPUI_FlowChartDataSystem:IsHuntBossNode(NodeID)
  if not NodeID or 0 == NodeID then
    return false
  end
  local nodeRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  if not nodeRow then
    return false
  end
  return 3 == nodeRow.Type
end

function s_BW_HPUI_FlowChartDataSystem:GetBossNodeID(HuntConfig)
  if not HuntConfig then
    return 0
  end
  local sid = self:GetBossNodeStageID(HuntConfig)
  local cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, sid)
  local list = cfg and cfg.NodeIDList or {}
  for _, nid in ipairs(list) do
    local IntegerNodeID = nid
    if self:IsHuntBossNode(IntegerNodeID) then
      return IntegerNodeID
    end
  end
  return 0
end

function s_BW_HPUI_FlowChartDataSystem:GetStageConfig(StageID)
  if not StageID or 0 == StageID then
    return nil
  end
  local CStageConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntStageTable, StageID)
  return CStageConfig
end

function s_BW_HPUI_FlowChartDataSystem:GetStageOrderIndex(HuntConfig, StageID)
  return HuntStageUtil.GetStageOrderIndex(HuntConfig, StageID)
end

function s_BW_HPUI_FlowChartDataSystem:GetPStageIDForDisplayOrder(HuntConfig, displayOrderIndex)
  local segments = self:GetNotebookTrimmedDisplaySegments(HuntConfig, nil)
  local seg = segments[displayOrderIndex]
  local ids = seg and seg.pStageIds
  local stageId = ids and ids[1] or 0
  return stageId
end

function s_BW_HPUI_FlowChartDataSystem:GetBossInvestigateStageID(HuntConfig, HuntUIConfig)
  return HuntStageUtil.GetBossInvestigateStageID(HuntConfig, HuntUIConfig)
end

function s_BW_HPUI_FlowChartDataSystem:FindPStageIDContainingBossInvestigateNodes(HuntConfig, NodeIDList)
  return HuntStageUtil.FindPStageIDContainingBossInvestigateNodes(HuntConfig, NodeIDList)
end

function s_BW_HPUI_FlowChartDataSystem:GetBossNodeStageID(HuntConfig)
  return HuntStageUtil.GetBossNodeStageID(HuntConfig)
end

function s_BW_HPUI_FlowChartDataSystem:IsBossFlowSplit(HuntConfig, HuntUIConfig)
  return HuntStageUtil.IsBossFlowSplit(HuntConfig, HuntUIConfig)
end

function s_BW_HPUI_FlowChartDataSystem:BuildDetectiveNotebookFormalFlowData()
  local Data = {
    CurrentHuntObject = nil,
    CurrentHuntUIConfig = nil,
    CurrentHuntConfig = nil,
    EventSlotNodeMap = {},
    NotebookFlowChartEventConfig = {},
    FlowChartState = {
      EventMap = {}
    },
    RuntimeCurrentStage = 1
  }
  local HuntModule = self:GetHuntModule()
  if not HuntModule then
    return Data
  end
  local HuntObject = HuntModule:GetCurrentHuntObject()
  if not HuntObject then
    return Data
  end
  Data.CurrentHuntObject = HuntObject
  local HuntID = HuntObject:GetHuntID()
  local IntegerHuntID = HuntID
  Data.CurrentHuntUIConfig = HuntObject.GetHuntUICfg and HuntObject:GetHuntUICfg() or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, IntegerHuntID)
  Data.CurrentHuntConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, IntegerHuntID)
  if not Data.CurrentHuntUIConfig or not Data.CurrentHuntConfig then
    return Data
  end
  local segments, EventConfig, FlowChartState, EventSlotNodeMap = self:RebuildDetectiveNotebookFlowChartLayout(HuntObject, Data.CurrentHuntConfig, Data.CurrentHuntUIConfig)
  Data.NotebookFlowChartEventConfig = EventConfig
  Data.FlowChartState = FlowChartState
  Data.EventSlotNodeMap = EventSlotNodeMap
  local displayStage = HuntObject:GetDisplayStageIndex()
  if displayStage < 1 then
    displayStage = 1
  end
  Data.RuntimeCurrentStage = displayStage
  return Data
end

function s_BW_HPUI_FlowChartDataSystem:BuildHuntNotebookSnapshotContext(FormalData)
  local L = self:GetDetectiveNotebookLayoutConstants()
  local hasHunt = FormalData.CurrentHuntObject ~= nil
  local displayStage = FormalData.RuntimeCurrentStage or 1
  local maxCol = L.MaxColumnCount
  local segCount = maxCol
  if FormalData.CurrentHuntObject and FormalData.CurrentHuntObject.GetNotebookDisplaySegmentCount then
    local s = FormalData.CurrentHuntObject:GetNotebookDisplaySegmentCount()
    if s > 0 then
      segCount = s
    end
  end
  local columnCount = math.min(segCount, maxCol)
  local columnVisible = self:BuildDetectiveNotebookColumnVisibility(hasHunt, displayStage, L)
  local PS = self:GetHuntNotebookPhaseState()
  local PhaseStates = {}
  for col = 1, columnCount do
    if not hasHunt then
      PhaseStates[col] = PS.NotReached
    elseif col < displayStage then
      PhaseStates[col] = PS.Completed
    elseif col == displayStage then
      PhaseStates[col] = PS.Completable
    else
      PhaseStates[col] = PS.NotReached
    end
  end
  local HuntIsCompleted = hasHunt and FormalData.CurrentHuntObject:IsCompleted() == true
  local EventIdListByPanelColumn = {}
  for col = 1, columnCount do
    EventIdListByPanelColumn[col] = self:GetDetectiveNotebookEventIdsForPanelColumn(FormalData.NotebookFlowChartEventConfig or {}, col)
  end
  return {
    PageState = self:GetHuntNotebookPageState(),
    NodeDisplayState = self:GetDetectiveNotebookNodeDisplayState(),
    ColumnCount = columnCount,
    ColumnVisible = columnVisible,
    PhaseState = PS,
    PhaseStates = PhaseStates,
    HuntIsCompleted = HuntIsCompleted,
    EventIdListByPanelColumn = EventIdListByPanelColumn
  }
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookFlowChartEventConfig(FormalHost)
  return FormalHost.NotebookFlowChartEventConfig or {}
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookEventIdsForPanelColumn(EventConfig, PanelColumn)
  local cfg = EventConfig or {}
  local t = {}
  for eid, item in pairs(cfg) do
    if item.Column == PanelColumn then
      t[#t + 1] = eid
    end
  end
  table.sort(t, function(a, b)
    local sa, sb = cfg[a].SlotInColumn, cfg[b].SlotInColumn
    if sa ~= sb then
      return sa < sb
    end
    return a < b
  end)
  return t
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookUiConstants()
  local SMC = self.SubModuleConfig
  if SMC and SMC.DetectiveNotebookUiConstants then
    return SMC.DetectiveNotebookUiConstants
  end
  return SMC_BW_HuntProcessBoardUI.DetectiveNotebookUiConstants
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookLayoutConstants()
  local SMC = self.SubModuleConfig
  if SMC and SMC.DetectiveNotebookLayoutConstants then
    return SMC.DetectiveNotebookLayoutConstants
  end
  return SMC_BW_HuntProcessBoardUI.DetectiveNotebookLayoutConstants
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookNodeDisplayState()
  local SMC = self.SubModuleConfig
  if SMC and SMC.DetectiveNotebookNodeDisplayState then
    return SMC.DetectiveNotebookNodeDisplayState
  end
  return SMC_BW_HuntProcessBoardUI.DetectiveNotebookNodeDisplayState
end

function s_BW_HPUI_FlowChartDataSystem:GetHuntNotebookPageState()
  local SMC = self.SubModuleConfig
  if SMC and SMC.HuntNotebookPageState then
    return SMC.HuntNotebookPageState
  end
  return SMC_BW_HuntProcessBoardUI.HuntNotebookPageState
end

function s_BW_HPUI_FlowChartDataSystem:GetHuntNotebookPhaseState()
  local SMC = self.SubModuleConfig
  if SMC and SMC.HuntNotebookPhaseState then
    return SMC.HuntNotebookPhaseState
  end
  return SMC_BW_HuntProcessBoardUI.HuntNotebookPhaseState
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookColumnCount()
  return self:GetDetectiveNotebookLayoutConstants().MaxColumnCount
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookBossAvatarPrefix(Column)
  return string.format("DetectiveNotebook%02d_BossAvatar", Column)
end

function s_BW_HPUI_FlowChartDataSystem:EnumerateDetectiveNotebookBossAvatarPrefixes()
  local Out = {}
  for Col = 1, self:GetDetectiveNotebookLayoutConstants().MaxColumnCount do
    Out[#Out + 1] = self:GetDetectiveNotebookBossAvatarPrefix(Col)
  end
  return Out
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookEventWidgetPrefix(FormalHost, EventID)
  local Cfg = FormalHost and FormalHost.NotebookFlowChartEventConfig and FormalHost.NotebookFlowChartEventConfig[EventID]
  if not Cfg then
    return ""
  end
  local maxCol = SMC_BW_HuntProcessBoardUI.DetectiveNotebookLayoutConstants.MaxColumnCount
  local actualCol = maxCol
  if FormalHost and FormalHost.CurrentHuntObject and FormalHost.CurrentHuntObject.GetNotebookDisplaySegmentCount then
    local segCount = FormalHost.CurrentHuntObject:GetNotebookDisplaySegmentCount()
    if segCount > 0 then
      actualCol = math.min(segCount, maxCol)
    end
  end
  local uiColumn = actualCol - Cfg.Column + 1
  return string.format("DetectiveNotebook%02d_Event%02d", uiColumn, Cfg.SlotInColumn)
end

function s_BW_HPUI_FlowChartDataSystem.DetectiveNotebook_BuildStaticEventPrefixMap(FormalHost)
  local maxCol = SMC_BW_HuntProcessBoardUI.DetectiveNotebookLayoutConstants.MaxColumnCount
  local actualCol = maxCol
  if FormalHost and FormalHost.CurrentHuntObject and FormalHost.CurrentHuntObject.GetNotebookDisplaySegmentCount then
    local segCount = FormalHost.CurrentHuntObject:GetNotebookDisplaySegmentCount()
    if segCount > 0 then
      actualCol = math.min(segCount, maxCol)
    end
  end
  local Out = {}
  for eid, Cfg in pairs(FormalHost and FormalHost.NotebookFlowChartEventConfig or {}) do
    local uiColumn = actualCol - Cfg.Column + 1
    Out[eid] = string.format("DetectiveNotebook%02d_Event%02d", uiColumn, Cfg.SlotInColumn)
  end
  return Out
end

function s_BW_HPUI_FlowChartDataSystem.DetectiveNotebook_BuildStaticBossAvatarPrefixList()
  local Out = {}
  local maxCol = SMC_BW_HuntProcessBoardUI.DetectiveNotebookLayoutConstants.MaxColumnCount
  for Col = 1, maxCol do
    Out[#Out + 1] = string.format("DetectiveNotebook%02d_BossAvatar", Col)
  end
  return Out
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookOccupiedEventSlotsKeySet(FormalHost)
  local Set = {}
  local Stride = self:GetDetectiveNotebookLayoutConstants().OccupiedSlotKeyStride
  for _, Cfg in pairs(FormalHost and FormalHost.NotebookFlowChartEventConfig or {}) do
    Set[Cfg.Column * Stride + Cfg.SlotInColumn] = true
  end
  return Set
end

function s_BW_HPUI_FlowChartDataSystem:GetDetectiveNotebookFlowChartEventStage(FormalHost, EventID)
  local EventConfig = FormalHost and FormalHost.NotebookFlowChartEventConfig and FormalHost.NotebookFlowChartEventConfig[EventID]
  if not EventConfig then
    return 0
  end
  return EventConfig.Stage
end

function s_BW_HPUI_FlowChartDataSystem:IsDetectiveNotebookFlowEventCompleted(FormalData, EventID)
  if not FormalData.NotebookFlowChartEventConfig or not FormalData.NotebookFlowChartEventConfig[EventID] then
    return false
  end
  local NodeID = FormalData.EventSlotNodeMap[EventID]
  if nil == NodeID or 0 == NodeID then
    return false
  end
  local HuntObject = FormalData.CurrentHuntObject
  if not HuntObject then
    return false
  end
  return HuntObject:IsNodeCompleted(NodeID) or HuntObject:IsNodeAbandoned(NodeID)
end

function s_BW_HPUI_FlowChartDataSystem:BuildSyncedDetectiveNotebookFormalFlowData()
  local FormalData = self:BuildDetectiveNotebookFormalFlowData()
  for EventID, EventInfo in pairs(FormalData.FlowChartState.EventMap or {}) do
    EventInfo.Completed = self:IsDetectiveNotebookFlowEventCompleted(FormalData, EventID)
  end
  return FormalData
end

function s_BW_HPUI_FlowChartDataSystem:BuildHuntNotebookSnapshotFromFormal(Host)
  local NotebookSnapshot = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_HuntSnapshotAssembler")
  Host = Host or {}
  local hasAccepted = Host.CurrentHuntObject ~= nil
  local Context = self:BuildHuntNotebookSnapshotContext(Host)
  local Snap = NotebookSnapshot.AssembleFromFormalHost(Context, Host, hasAccepted)
  local Ok, Code, Detail = NotebookSnapshot.ValidateSnapshotShape(Snap, Context)
  if not Ok then
    return false, nil, Code, Detail
  end
  Ok, Code, Detail = NotebookSnapshot.ValidatePhaseBusinessRules(Snap)
  if not Ok then
    return false, nil, Code, Detail
  end
  return true, Snap, nil, nil
end

function s_BW_HPUI_FlowChartDataSystem:BuildHuntNotebookSnapshot()
  return self:BuildHuntNotebookSnapshotFromFormal(self:BuildSyncedDetectiveNotebookFormalFlowData())
end

function s_BW_HPUI_FlowChartDataSystem.DetectiveNotebook_GetMaxColumnCount_Static()
  return SMC_BW_HuntProcessBoardUI.DetectiveNotebookLayoutConstants.MaxColumnCount
end

function s_BW_HPUI_FlowChartDataSystem:TrackDataReport_Hunt_OpenDetectiveManual(into_type)
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("HuntProcess")
  event_data.into_type = tonumber(into_type)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Hunt, config.SubCategoryType.Open_Detective_Manual, event_data)
end

function s_BW_HPUI_FlowChartDataSystem:TrackDataReport_Hunt_HuntLeave(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("HuntProcess") or -1
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Hunt, config.SubCategoryType.Hunt_Leave, event_data)
end

return s_BW_HPUI_FlowChartDataSystem
