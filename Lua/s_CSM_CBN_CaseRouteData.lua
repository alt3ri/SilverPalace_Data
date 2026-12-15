local s_CSM_CBN_CaseRouteData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local BoardDataAssembler = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_BoardDataAssembler")

function s_CSM_CBN_CaseRouteData:OnConstruct(waitingList)
  self.MAINSTAGE_NODENAME = "MainStage"
  self.MAINSTAGE_NODEID = 0
end

function s_CSM_CBN_CaseRouteData:OnInitialize(waitingList)
end

function s_CSM_CBN_CaseRouteData:OnInitializeNetworkData(waitingList)
end

function s_CSM_CBN_CaseRouteData:OnActive()
end

function s_CSM_CBN_CaseRouteData:OnClear(waitingList)
end

function s_CSM_CBN_CaseRouteData:OnUnInitialize()
end

function s_CSM_CBN_CaseRouteData:IsCaseRouteTableDataExist(CaseID)
  if _SP.DataManager.DBConfig.TableType["Case_" .. tostring(CaseID)] == nil then
    return false
  end
  if nil == _SP.DataManager.DBConfig.TableType["CaseRoute_" .. tostring(CaseID)] then
    return false
  end
  return true
end

function s_CSM_CBN_CaseRouteData:GetClientStageIDsByServerStageID(CaseID, ServerStageID)
  local out = {}
  if nil == ServerStageID or ServerStageID <= 0 then
    return out
  end
  local pRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, ServerStageID)
  if not pRow or pRow.CaseID ~= CaseID then
    return out
  end
  local stageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  if not stageTable then
    return out
  end
  for stageId, row in pairs(stageTable) do
    if row and row.ServerStageID == ServerStageID then
      out[#out + 1] = stageId
    end
  end
  return out
end

local function pushDedupLine(lineList, dedupSet, ld)
  local key = string.format("%d:%d:%d", ld.SegmentGroup or 0, ld.StartNodeID or 0, ld.EndNodeID or 0)
  if dedupSet[key] then
    return false
  end
  dedupSet[key] = true
  lineList[#lineList + 1] = ld
  return true
end

local function pushRouteSegment(lineList, dedupSet, edgeType, StageID, s, e, segmentGroup, startBendRole, endBendRole)
  return pushDedupLine(lineList, dedupSet, {
    StartNodeID = s,
    EndNodeID = e,
    StartDotName = 0 == s and "Post_Dot_MainStage" or "Post_Dot_" .. s,
    EndDotName = "Pre_Dot_" .. e,
    EdgeType = edgeType,
    StageID = StageID,
    SegmentGroup = segmentGroup,
    SegmentCount = nil,
    StartBendRole = startBendRole,
    EndBendRole = endBendRole
  })
end

local function resolveBendNodeId(nodeTableType, pathPointIDList)
  local out
  for _, BendPointID in pairs(pathPointIDList or {}) do
    local NodeTableData = _SP.DataManager:GetTableRowByID(nodeTableType, BendPointID)
    if NodeTableData then
      local bendNodeId = tonumber(NodeTableData.NodeName)
      if bendNodeId then
        out = bendNodeId
      end
    end
  end
  return out
end

local function appendRowSegments(lineList, dedupSet, StageID, edgeType, startNodeId, endNodeId, preBend, postBend)
  local SG = BoardDataAssembler.CaseRouteSegmentGroup
  local bendRole = BoardDataAssembler.CaseBendRole
  if preBend then
    pushRouteSegment(lineList, dedupSet, edgeType, StageID, startNodeId, preBend, SG.T1, nil, bendRole.Pre)
  end
  if postBend then
    if preBend then
      pushRouteSegment(lineList, dedupSet, edgeType, StageID, preBend, postBend, SG.T2, bendRole.Pre, bendRole.Post)
    else
      pushRouteSegment(lineList, dedupSet, edgeType, StageID, startNodeId, postBend, SG.T2, nil, bendRole.Post)
    end
    pushRouteSegment(lineList, dedupSet, edgeType, StageID, postBend, endNodeId, SG.T3, bendRole.Post, nil)
  elseif preBend then
    pushRouteSegment(lineList, dedupSet, edgeType, StageID, preBend, endNodeId, SG.T2, bendRole.Pre, nil)
  else
    pushRouteSegment(lineList, dedupSet, edgeType, StageID, startNodeId, endNodeId, SG.T2)
  end
end

function s_CSM_CBN_CaseRouteData:GetCaseRouteDataFromTableData(CaseID, StageID)
  local PreLineResultList = {}
  local PostLineResultList = {}
  local StageTableData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseStageTable, StageID)
  if self:IsCaseRouteTableDataExist(CaseID) == false or nil == StageTableData then
    _SP.Logger.LogWarn(string.format("s_CSM_CBN_CaseRouteData:GetCaseRouteDataFromTableData case=%s stage=%s has no Route/Segment table", tostring(CaseID), tostring(StageID)))
    return PreLineResultList, PostLineResultList
  end
  local routeTableType = _SP.DataManager.DBConfig.TableType["CaseRoute_" .. tostring(CaseID)]
  local nodeTableType = _SP.DataManager.DBConfig.TableType["Case_" .. tostring(CaseID)]
  local edgeType = BoardDataAssembler.CaseRouteLineEdgeType
  local preDedupSet = {}
  local postDedupSet = {}
  for _, lineID in pairs(StageTableData.PreLineIDList or {}) do
    local RouteRow = _SP.DataManager:GetTableRowByID(routeTableType, lineID)
    if RouteRow then
      local startNodeId = tonumber(RouteRow.StartNodeName)
      local endNodeId = tonumber(RouteRow.EndNodeName)
      if RouteRow.StartNodeName == self.MAINSTAGE_NODENAME then
        startNodeId = self.MAINSTAGE_NODEID
      end
      if RouteRow.EndNodeName == self.MAINSTAGE_NODENAME then
        endNodeId = self.MAINSTAGE_NODEID
      end
      if startNodeId and endNodeId then
        local preBend = resolveBendNodeId(nodeTableType, RouteRow.PrePathPointIDList)
        local postBend = resolveBendNodeId(nodeTableType, RouteRow.PostPathPointIDList)
        appendRowSegments(PreLineResultList, preDedupSet, StageID, edgeType.PreLine, startNodeId, endNodeId, preBend, postBend)
      end
    else
      _SP.Logger.LogWarn(string.format("s_CSM_CBN_CaseRouteData:GetCaseRouteDataFromTableData case=%s stage=%s has no Route/Segment table", tostring(CaseID), tostring(StageID)))
    end
  end
  for _, lineID in pairs(StageTableData.PostLineIDList or {}) do
    local RouteRow = _SP.DataManager:GetTableRowByID(routeTableType, lineID)
    if RouteRow then
      local startNodeId = tonumber(RouteRow.StartNodeName)
      local endNodeId = tonumber(RouteRow.EndNodeName)
      if RouteRow.StartNodeName == self.MAINSTAGE_NODENAME then
        startNodeId = self.MAINSTAGE_NODEID
      end
      if RouteRow.EndNodeName == self.MAINSTAGE_NODENAME then
        endNodeId = self.MAINSTAGE_NODEID
      end
      if startNodeId and endNodeId then
        local preBend = resolveBendNodeId(nodeTableType, RouteRow.PrePathPointIDList)
        local postBend = resolveBendNodeId(nodeTableType, RouteRow.PostPathPointIDList)
        appendRowSegments(PostLineResultList, postDedupSet, StageID, edgeType.PostLine, startNodeId, endNodeId, preBend, postBend)
      end
    else
      _SP.Logger.LogWarn(string.format("s_CSM_CBN_CaseRouteData:GetCaseRouteDataFromTableData case=%s stage=%s has no Route/Segment table", tostring(CaseID), tostring(StageID)))
    end
  end
  return PreLineResultList, PostLineResultList
end

return s_CSM_CBN_CaseRouteData
