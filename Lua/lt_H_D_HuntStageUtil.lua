local M = {}

function M.GetStageOrderIndex(HuntConfig, StageID)
  if not (HuntConfig and StageID) or 0 == StageID then
    return 0
  end
  for Index, ConfigStageID in ipairs(HuntConfig.StageIDList or {}) do
    if ConfigStageID == StageID then
      return Index
    end
  end
  return 0
end

function M.FindPStageIDContainingBossInvestigateNodes(HuntConfig, NodeIDList)
  if not (HuntConfig and NodeIDList) or #NodeIDList <= 0 then
    return 0
  end
  local Want = {}
  for _, Nid in ipairs(NodeIDList) do
    if Nid and 0 ~= Nid then
      Want[Nid] = true
    end
  end
  if not next(Want) then
    return 0
  end
  for _, StageID in ipairs(HuntConfig.StageIDList or {}) do
    if StageID and 0 ~= StageID then
      local IntegerStageID = StageID
      local PStage = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, IntegerStageID)
      if PStage and PStage.NodeIDList then
        for _, Nid in ipairs(PStage.NodeIDList) do
          if Want[Nid] then
            local Sid = StageID
            return Sid
          end
        end
      end
    end
  end
  return 0
end

function M.GetBossInvestigateStageID(HuntConfig, HuntUIConfig)
  local PList = HuntConfig and HuntConfig.StageIDList or {}
  local n = #PList
  if n < 2 then
    return 0
  end
  local UList = HuntUIConfig and HuntUIConfig.StageList
  if UList and #UList >= 2 then
    if #UList == n then
      local SidAlign = PList[n - 1]
      if SidAlign and 0 ~= SidAlign then
        return SidAlign
      end
    else
      local SidClient = UList[#UList]
      if SidClient and 0 ~= SidClient then
        return SidClient
      end
    end
  end
  local Sid = PList[n - 1]
  if Sid and 0 ~= Sid then
    return Sid
  end
  return 0
end

function M.GetBossNodeStageID(HuntConfig)
  if not HuntConfig then
    return 0
  end
  local List = HuntConfig.StageIDList or {}
  local n = #List
  if n <= 0 then
    return 0
  end
  local Sid = List[n]
  if Sid and 0 ~= Sid then
    return Sid
  end
  return 0
end

function M.IsBossFlowSplit(HuntConfig, HuntUIConfig)
  local Inv = M.GetBossInvestigateStageID(HuntConfig, HuntUIConfig)
  local Node = M.GetBossNodeStageID(HuntConfig)
  return 0 ~= Inv and 0 ~= Node and Inv ~= Node
end

function M.GetRewardUnlockStageP_ID(HuntConfig, fallback_stage_id)
  if not HuntConfig then
    return fallback_stage_id or 0
  end
  local StageP_ID = M.GetBossNodeStageID(HuntConfig)
  if 0 ~= StageP_ID then
    return StageP_ID
  end
  return fallback_stage_id or 0
end

function M.BuildNotebookPipelineDisplaySegments(stageIdList, pipelineMergeTailStageCount)
  local list = stageIdList or {}
  local n = #list
  if 0 == n then
    return {}
  end
  if 1 == n then
    return {
      {
        pStageIds = {
          list[1]
        }
      }
    }
  end
  local mergeTail = pipelineMergeTailStageCount or 2
  if mergeTail < 1 then
    mergeTail = 1
  end
  if n <= mergeTail then
    mergeTail = n
  end
  local segments = {}
  local headCount = n - mergeTail
  for i = 1, headCount do
    segments[#segments + 1] = {
      pStageIds = {
        list[i]
      }
    }
  end
  local tail = {}
  for i = headCount + 1, n do
    tail[#tail + 1] = list[i]
  end
  segments[#segments + 1] = {pStageIds = tail}
  return segments
end

function M.TrimNotebookDisplaySegmentsToColumnCount(segments, columnCount)
  if columnCount >= #segments then
    return segments
  end
  local startIndex = #segments - columnCount + 1
  local out = {}
  for i = startIndex, #segments do
    out[#out + 1] = segments[i]
  end
  return out
end

return M
