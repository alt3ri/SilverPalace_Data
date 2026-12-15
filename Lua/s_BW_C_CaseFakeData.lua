local s_BW_C_CaseFakeData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ReminderNotifiedMap = {}

function s_BW_C_CaseFakeData.GetClueNodeID(CaseId, ClueID, StageID)
  local PlacementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageCluePlacement)
  if PlacementTable then
    local BestRow
    for _, PlacementCfg in pairs(PlacementTable) do
      if PlacementCfg and PlacementCfg.CaseID == CaseId and PlacementCfg.ClueID == ClueID and (nil == StageID or 0 == StageID or PlacementCfg.StageID == StageID) and (not BestRow or (PlacementCfg.Order or 0) < (BestRow.Order or 0)) then
        BestRow = PlacementCfg
      end
    end
    if BestRow and BestRow.NodeID then
      return BestRow.NodeID
    end
  end
  local ClueUICfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, ClueID)
  if ClueUICfg and ClueUICfg.NodeID then
    return ClueUICfg.NodeID[1] or 0
  end
  return 0
end

function s_BW_C_CaseFakeData.GetCaseClueNodeIDMap(CaseId, StopStage)
  local NodeIDMap = {}
  if StopStage and 0 ~= StopStage then
    local PCaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseId)
    local StageCfg = PCaseCfg and PCaseCfg.StartStage and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, PCaseCfg.StartStage)
    local Protector = 0
    while StageCfg do
      Protector = Protector + 1
      if Protector > 100 then
        break
      end
      for _, ClueID in ipairs(StageCfg.ClueIDList or {}) do
        NodeIDMap[ClueID] = s_BW_C_CaseFakeData.GetClueNodeID(CaseId, ClueID, StageCfg.ID)
      end
      if not (StageCfg.ID ~= StopStage and StageCfg.NextStageList) or 0 == #StageCfg.NextStageList then
        break
      end
      StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, StageCfg.NextStageList[1])
    end
  end
  local ClueUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  if ClueUITable then
    for ClueID, ClueUICfg in pairs(ClueUITable) do
      if nil == NodeIDMap[ClueID] and ClueUICfg and ClueUICfg.NodeID then
        NodeIDMap[ClueID] = ClueUICfg.NodeID[1] or 0
      end
    end
  end
  return NodeIDMap
end

function s_BW_C_CaseFakeData.ResolveOnBoardStageID(CaseId, ClueID)
  local CaseSys = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
  local CaseObj = CaseSys and CaseSys:GetCaseData(CaseId)
  if not CaseObj then
    return nil
  end
  local curNode = CaseObj:GetStageNode_P(CaseObj.FinishStage)
  for _, nextNode in ipairs(curNode and curNode.NextStages or {}) do
    local PCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, nextNode.StageID)
    for _, requireClue in ipairs(PCfg and PCfg.ClueIDList or {}) do
      if requireClue == ClueID then
        return nextNode.StageID
      end
    end
  end
  return nil
end

function s_BW_C_CaseFakeData.ResolveAdvancedStageAfterDeduce(CaseObj)
  local CaseSys = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
  local FinishedStageID = CaseObj.FinishStage or 0
  local StageNode = CaseObj:GetStageNode_P(FinishedStageID)
  local Protector = 0
  while StageNode do
    Protector = Protector + 1
    if Protector > 100 then
      break
    end
    local IsStageFinished = CaseSys:_IsCaseStageFinishedFakeDataOnly(CaseObj, StageNode.StageID)
    if not IsStageFinished and CaseObj.FinishStage ~= StageNode.StageID then
      break
    end
    FinishedStageID = StageNode.StageID
    if not StageNode.NextStages then
      break
    end
    local stage_matched = false
    for _, NextStage in ipairs(StageNode.NextStages) do
      if CaseSys:_IsCaseStageFinishedFakeDataOnly(CaseObj, NextStage.StageID) then
        StageNode = NextStage
        stage_matched = true
        break
      end
    end
    if not stage_matched then
      break
    end
  end
  return FinishedStageID
end

function s_BW_C_CaseFakeData._BuildClueStatus(ClueCfg, bOnSlot, GainTime, NodeID, Deduced)
  local deduced = Deduced
  if nil == deduced then
    deduced = true
  end
  return {
    clue_id = ClueCfg.ID,
    on_slot = bOnSlot or false,
    node_id = NodeID or s_BW_C_CaseFakeData.GetClueNodeID(ClueCfg.CaseID, ClueCfg.ID),
    gain_time = GainTime or 0,
    deduced = deduced
  }
end

function s_BW_C_CaseFakeData._HasReachedSaveStage(CaseId, FinishedStage)
  if not FinishedStage or 0 == FinishedStage then
    return false
  end
  local CaseSys = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
  local CaseObj = CaseSys and CaseSys:GetCaseData(CaseId)
  if not CaseObj then
    return false
  end
  local PCaseTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseId)
  for _, saveStageId in ipairs(PCaseTable and PCaseTable.SaveStage or {}) do
    if CaseObj:IsStageFinished(saveStageId) then
      return true
    end
  end
  return false
end

function s_BW_C_CaseFakeData._GetDeducedDefault(CaseId, FinishedStage)
  local CaseSys = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
  if not CaseSys or not CaseSys:IsCaseMultiEnding(CaseId) then
    return true
  end
  if s_BW_C_CaseFakeData._HasReachedSaveStage(CaseId, FinishedStage) then
    _SP.Logger.LogFormat("[CBN_Deduce] FakeData _GetDeducedDefault CaseId=%d FinishedStage=%s (\229\164\154\231\187\147\229\177\128\229\173\152\230\161\163\231\130\185\229\144\142) -> deduced=false", CaseId, tostring(FinishedStage))
    return false
  end
  return true
end

function s_BW_C_CaseFakeData.ApplyDeducedDefaultOnPut(CaseObj, ClueID)
  if not CaseObj or not ClueID then
    return true
  end
  if s_BW_C_CaseFakeData._GetDeducedDefault(CaseObj.CaseID, CaseObj.FinishStage) then
    return true
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton) or {}
  for _, row in pairs(AddButtonTable) do
    local list = row.ClueIDList
    if type(list) ~= "table" then
      list = {list}
    end
    local bGroupHit = false
    for _, cid in ipairs(list) do
      if tonumber(cid) == ClueID then
        bGroupHit = true
        break
      end
    end
    if bGroupHit then
      for _, cid in ipairs(list) do
        local ClueObj = CaseObj.Clues[tonumber(cid)]
        if ClueObj then
          ClueObj.Deduced = false
        end
      end
    end
  end
  _SP.Logger.LogFormat("[CBN_Deduce] FakeData ApplyDeducedDefaultOnPut CaseID=%d ClueID=%d FinishStage=%s (\229\173\152\230\161\163\231\130\185\229\144\142) -> \231\187\132\229\134\133 deduced=false", CaseObj.CaseID, ClueID, tostring(CaseObj.FinishStage))
  return false
end

function s_BW_C_CaseFakeData.FakeClues(CaseId, FinishedStage)
  local result = {}
  local CaseTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CaseClueTable)
  if not CaseTable then
    return result
  end
  local finished = FinishedStage or s_BW_C_CaseFakeData.FirstFinishedStage(CaseId)
  local OnSlotSet = s_BW_C_CaseFakeData.GetOnSlotClueSet(CaseId, finished)
  local NodeIDMap = s_BW_C_CaseFakeData.GetCaseClueNodeIDMap(CaseId, finished)
  local TimeNow = os.time()
  local DeducedDefault = s_BW_C_CaseFakeData._GetDeducedDefault(CaseId, finished)
  for _, ClueCfg in pairs(CaseTable) do
    if ClueCfg.CaseID == CaseId then
      local bOnSlot = OnSlotSet[ClueCfg.ID] ~= nil
      result[#result + 1] = s_BW_C_CaseFakeData._BuildClueStatus(ClueCfg, bOnSlot, TimeNow, NodeIDMap[ClueCfg.ID], bOnSlot or DeducedDefault)
    end
  end
  return result
end

function s_BW_C_CaseFakeData.GetOnSlotClueSet(CaseId, StopStage)
  local OnSlotSet = {}
  if not StopStage or 0 == StopStage then
    return OnSlotSet
  end
  local PCaseTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseId)
  if not PCaseTable or not PCaseTable.StartStage then
    return OnSlotSet
  end
  local StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, PCaseTable.StartStage)
  while StageCfg do
    for _, ClueID in ipairs(StageCfg.ClueIDList or {}) do
      OnSlotSet[ClueID] = true
    end
    if not (StageCfg.ID ~= StopStage and StageCfg.NextStageList) or 0 == #StageCfg.NextStageList then
      break
    end
    StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, StageCfg.NextStageList[1])
  end
  return OnSlotSet
end

function s_BW_C_CaseFakeData.GetStageClues(CaseId, Stage)
  local result = {}
  local CaseTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CaseClueTable)
  if not CaseTable then
    return result
  end
  local OnSlotSet = s_BW_C_CaseFakeData.GetOnSlotClueSet(CaseId, Stage)
  local NodeIDMap = s_BW_C_CaseFakeData.GetCaseClueNodeIDMap(CaseId, Stage)
  local TimeNow = os.time()
  for _, ClueCfg in pairs(CaseTable) do
    if ClueCfg.CaseID == CaseId then
      result[#result + 1] = s_BW_C_CaseFakeData._BuildClueStatus(ClueCfg, OnSlotSet[ClueCfg.ID] ~= nil, TimeNow, NodeIDMap[ClueCfg.ID], false)
    end
  end
  return result
end

function s_BW_C_CaseFakeData.FirstFinishedStage(CaseID)
  local PCaseTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseID)
  if not PCaseTable then
    return 0
  end
  if not PCaseTable.StartStage then
    return 0
  end
  local FinishedStage = 0
  local StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, PCaseTable.StartStage)
  while StageCfg do
    local IsEmptyStage = not StageCfg.ClueIDList or 0 == #StageCfg.ClueIDList
    if not IsEmptyStage or StageCfg.StageAdvanceType ~= _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType.Auto then
      break
    end
    FinishedStage = StageCfg.ID
    if not StageCfg.NextStageList or 0 == #StageCfg.NextStageList then
      break
    end
    StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, StageCfg.NextStageList[1])
  end
  return FinishedStage
end

function s_BW_C_CaseFakeData.GetStageStateLists(CaseID, FinishedStage)
  local PublishedPhases = {}
  local EndingPhases = {}
  if not FinishedStage or 0 == FinishedStage then
    return PublishedPhases, EndingPhases
  end
  local PCaseTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseID)
  if not PCaseTable or not PCaseTable.StartStage then
    return PublishedPhases, EndingPhases
  end
  local StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, PCaseTable.StartStage)
  while StageCfg do
    if StageCfg.StageAdvanceType == _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType.Publish then
      PublishedPhases[#PublishedPhases + 1] = StageCfg.ID
    end
    local EndingType = StageCfg.EndingType or 0
    if 0 ~= EndingType then
      EndingPhases[#EndingPhases + 1] = StageCfg.ID
    end
    if not ((0 == FinishedStage or StageCfg.ID ~= FinishedStage) and StageCfg.NextStageList) or 0 == #StageCfg.NextStageList then
      break
    end
    StageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, StageCfg.NextStageList[1])
  end
  return PublishedPhases, EndingPhases
end

function s_BW_C_CaseFakeData.BuildReminderInfo(CaseID, ServerStageID)
  local PStageCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, ServerStageID)
  if not PStageCfg or PStageCfg.CaseID ~= CaseID or not PStageCfg.Reminder then
    return nil
  end
  return {is_reminder = true, reminder_phase = ServerStageID}
end

function s_BW_C_CaseFakeData.SimulateCaseReminderIfNeeded(CaseID, StageIDList)
  if not StageIDList then
    return
  end
  local Notified = ReminderNotifiedMap[CaseID] or {}
  local bChanged = false
  for _, StageID in pairs(StageIDList) do
    if not Notified[StageID] then
      local ReminderInfo = s_BW_C_CaseFakeData.BuildReminderInfo(CaseID, StageID)
      if ReminderInfo then
        Notified[StageID] = true
        bChanged = true
        _SP.Logger.LogFormat("[CBN_REMINDER] SimulateCaseReminder broadcast CaseID=%d serverStage=%d", CaseID, StageID)
        local CaseModule = _SP.ModuleManager:GetSubModule("CaseModule")
        CaseModule.Delegate_CaseReminder:Broadcast(CaseID, StageID)
      end
    end
  end
  if bChanged then
    ReminderNotifiedMap[CaseID] = Notified
  end
end

function s_BW_C_CaseFakeData.MergeClueStatus(CaseId, FinishedStage, RealCaseObj)
  local statusList = s_BW_C_CaseFakeData.FakeClues(CaseId, FinishedStage)
  if not (RealCaseObj and RealCaseObj.Clues) or not next(RealCaseObj.Clues) then
    return statusList
  end
  local CaseSys = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
  local ClueStateEnum = CaseSys and CaseSys.SubModuleConfig and CaseSys.SubModuleConfig.ClueState or {OnBoard = 2}
  local byId = {}
  for _, st in ipairs(statusList) do
    byId[st.clue_id] = st
  end
  for ClueID, ClueObj in pairs(RealCaseObj.Clues) do
    local derived = byId[ClueID]
    local bRealOnSlot = ClueObj.ClueState == ClueStateEnum.OnBoard
    if (not derived or not derived.on_slot) and bRealOnSlot then
      byId[ClueID] = {
        clue_id = ClueID,
        on_slot = true,
        node_id = ClueObj.NodeID or 0,
        gain_time = ClueObj.GainTime or 0,
        deduced = ClueObj.Deduced or false
      }
    end
  end
  local merged = {}
  for _, st in pairs(byId) do
    merged[#merged + 1] = st
  end
  return merged
end

function s_BW_C_CaseFakeData.FakeCaseData(CaseIdList)
  local DummyResponse = {}
  DummyResponse.processing_case = {}
  local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
  for i, v in ipairs(CaseIdList) do
    local PCaseTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, v)
    local FinishedPhase = s_BW_C_CaseFakeData.FirstFinishedStage(v)
    local PublishedPhases, EndingPhases = s_BW_C_CaseFakeData.GetStageStateLists(v, FinishedPhase)
    local ClueStatus = s_BW_C_CaseFakeData.MergeClueStatus(v, FinishedPhase, CaseSubsystem and CaseSubsystem:GetCaseData(v))
    if PCaseTable then
      DummyResponse.processing_case[#DummyResponse.processing_case + 1] = {
        case_id = v,
        finished_phase = FinishedPhase,
        clue_status = ClueStatus,
        evidence_status = {},
        published_phases = PublishedPhases,
        ending_phases = EndingPhases,
        reward_claimed = false
      }
    else
      DummyResponse.processing_case[#DummyResponse.processing_case + 1] = {
        case_id = v,
        finished_phase = FinishedPhase,
        clue_status = ClueStatus,
        evidence_status = {},
        published_phases = PublishedPhases,
        ending_phases = EndingPhases,
        reward_claimed = false
      }
    end
  end
  DummyResponse.finished_case = {}
  return DummyResponse
end

function s_BW_C_CaseFakeData.FakeInitialize(CaseIdList)
  local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
  local CaseUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("CaseUIModule")
  CaseSubsystem:OnCaseDataResp(s_BW_C_CaseFakeData.FakeCaseData(CaseIdList))
end

return s_BW_C_CaseFakeData
