local lt_CSM_CBN_CaseEndingUI = {}

local function pStageTable()
  return _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CaseStageTable) or {}
end

local function isStageMarkedPublished(CaseObj, stageId)
  if not (CaseObj and stageId) or stageId <= 0 then
    return false
  end
  if CaseObj.PublishedStages and CaseObj.PublishedStages[stageId] then
    return true
  end
  local set = lt_CSM_CBN_CaseEndingUI.CollectPublishedStageIdSet(CaseObj)
  return true == set[stageId]
end

local function mergePublishedMap(set, map)
  if type(map) ~= "table" then
    return
  end
  for sid, v in pairs(map) do
    if v and type(sid) == "number" and sid > 0 then
      set[sid] = true
    end
  end
end

function lt_CSM_CBN_CaseEndingUI.CollectPublishedStageIdSet(CaseObj)
  local set = {}
  if not CaseObj then
    return set
  end
  mergePublishedMap(set, CaseObj.EndingStages)
  mergePublishedMap(set, CaseObj.PublishedStages)
  return set
end

function lt_CSM_CBN_CaseEndingUI.CountTotalEndingsForCase(CaseID)
  if not CaseID or 0 == CaseID then
    return 0
  end
  local n = 0
  for _, row in pairs(pStageTable()) do
    if row and row.CaseID == CaseID and row.EndingType and row.EndingType > 0 then
      n = n + 1
    end
  end
  return n
end

function lt_CSM_CBN_CaseEndingUI.CountCollectedEndings(CaseObj, CaseID)
  if not (CaseObj and CaseID) or 0 == CaseID then
    return 0
  end
  local set = lt_CSM_CBN_CaseEndingUI.CollectPublishedStageIdSet(CaseObj)
  local n = 0
  for sid, _ in pairs(set) do
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, sid)
    if row and row.CaseID == CaseID and row.EndingType and row.EndingType > 0 then
      n = n + 1
    end
  end
  return n
end

function lt_CSM_CBN_CaseEndingUI.HasPublishedAnyEndingForCase(CaseObj, CaseID)
  if not (CaseObj and CaseID) or 0 == CaseID then
    return false
  end
  local CurrentStageNode = CaseObj:GetCurrentStageNodeObj()
  if CurrentStageNode then
    local NextStages = CurrentStageNode.NextStages or {}
    if 1 == #NextStages then
      local nextStageId = NextStages[1].StageID
      local stageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, nextStageId)
      if stageCfg and stageCfg.StageAdvanceType and stageCfg.StageAdvanceType == _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType.Publish then
        return isStageMarkedPublished(CaseObj, nextStageId)
      end
    end
  end
  local StagePath = CaseObj:GetCurrentStagePath()
  for _, sid in pairs(StagePath) do
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, sid)
    if row and row.StageAdvanceType and row.StageAdvanceType == _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType.Publish then
      return isStageMarkedPublished(CaseObj, row.ID)
    end
  end
  return false
end

function lt_CSM_CBN_CaseEndingUI.HasPublishedRealEnding(CaseObj, CaseID)
  if not (CaseObj and CaseID) or 0 == CaseID then
    return false
  end
  local real = _SP.DataManager.DataEnumTypeConfig.CaseEndingType.Real
  local set = lt_CSM_CBN_CaseEndingUI.CollectPublishedStageIdSet(CaseObj)
  for sid, _ in pairs(set) do
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, sid)
    if row and row.CaseID == CaseID and row.EndingType == real then
      return true
    end
  end
  return false
end

function lt_CSM_CBN_CaseEndingUI.IsCompleteTagVisible(CaseObj, CaseID, bMultiEnding)
  if not (CaseObj and CaseID) or 0 == CaseID then
    return false
  end
  if bMultiEnding then
    return lt_CSM_CBN_CaseEndingUI.HasPublishedRealEnding(CaseObj, CaseID)
  end
  return CaseObj:IsFinished()
end

return lt_CSM_CBN_CaseEndingUI
