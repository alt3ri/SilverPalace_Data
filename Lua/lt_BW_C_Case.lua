local lt_BW_C_Case = {}

function lt_BW_C_Case:OnConstruct(s_BW_C_Case, CaseID, FinishStage)
  self.CaseSys = s_BW_C_Case
  self.CaseID = CaseID
  self.FinishStage = FinishStage
  self.p_stage_struct = {}
  self.Clues = {}
  self.Evidences = {}
  self.UnlockConclusions = {}
  self.CaseUICfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
  self.ClientStageState = {}
  self.UnlockedStage = {}
  self.IsDirty = true
  self.PublishedStages = {}
  self.EndingStages = {}
  self.RewardClaimed = false
  self.VideoPlayedIDs = {}
  self:_initialize_p_stage_struct()
  self:_MarkFinishedStageStates()
end

function lt_BW_C_Case:_MarkFinishedStageStates()
  if 0 == self.FinishStage then
    return
  end
  local StageIDs = self:GetCurrentStagePath()
  if self.p_stage_struct then
    table.insert(StageIDs, 1, self.p_stage_struct.StageID)
  end
  self:_MarkStageStates(StageIDs)
end

function lt_BW_C_Case:_MarkStageStates(StageIDs)
  if not StageIDs then
    return
  end
  local AdvanceType = _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType
  for _, StageID in ipairs(StageIDs) do
    local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(StageID)
    if StageCfg_P then
      if StageCfg_P.StageAdvanceType == AdvanceType.Publish then
        self.PublishedStages[StageID] = true
      end
      if StageCfg_P.EndingType and 0 ~= StageCfg_P.EndingType then
        self.EndingStages[StageID] = true
      end
    end
  end
end

function lt_BW_C_Case:Clear()
  self.Clues = {}
  self.Evidences = {}
  self.VideoPlayedIDs = {}
end

function lt_BW_C_Case:_buildStageNode(visitedStages, stageId, parentNode)
  if visitedStages[stageId] then
    return nil
  end
  visitedStages[stageId] = true
  local stageCfg = self.CaseSys:GetCaseStageConfig_P(stageId)
  if not stageCfg then
    return nil
  end
  local stageNode = {
    StageID = stageId,
    NextStages = {},
    PrevStage = parentNode
  }
  if stageCfg.NextStageList and #stageCfg.NextStageList > 0 then
    if #stageCfg.NextStageList > 1 then
    end
    for _, nextStageId in ipairs(stageCfg.NextStageList) do
      local nextNode = self:_buildStageNode(visitedStages, nextStageId, stageNode)
      if nextNode then
        table.insert(stageNode.NextStages, nextNode)
      end
    end
  end
  return stageNode
end

function lt_BW_C_Case:_initialize_p_stage_struct()
  local CaseId = self.CaseID
  local PCaseTable = self.CaseSys:GetCaseConfig_P(CaseId)
  if not PCaseTable then
    _SP.Logger.LogWarn("[CBN_StageTree] _initialize_p_stage_struct \230\161\136\228\187\182\233\133\141\231\189\174\231\188\186\229\164\177 CaseID=%d", CaseId)
    return nil
  end
  if not PCaseTable.StartStage then
    _SP.Logger.LogWarn("[CBN_StageTree] _initialize_p_stage_struct \232\181\183\229\167\139\233\152\182\230\174\181\231\188\186\229\164\177 CaseID=%d", CaseId)
    return nil
  end
  local stageTree = self:_buildStageNode({}, PCaseTable.StartStage, nil)
  self.p_stage_struct = stageTree
end

function lt_BW_C_Case:_searchNode(node, targetID)
  if not node then
    return nil
  end
  if node.StageID == targetID then
    return node
  end
  if node.NextStages then
    for _, nextNode in ipairs(node.NextStages) do
      local found = self:_searchNode(nextNode, targetID)
      if found then
        return found
      end
    end
  end
  return nil
end

function lt_BW_C_Case:GetStageNode_P(targetStageID)
  if not self.p_stage_struct then
    return nil
  end
  if 0 == targetStageID then
    return self.p_stage_struct
  end
  return self:_searchNode(self.p_stage_struct, targetStageID)
end

function lt_BW_C_Case:OnStagePublish(msgInfo)
  self.PublishedStages[msgInfo.publish_phase] = true
  local AdvancedStages = {}
  self:PushStage(msgInfo.publish_phase, AdvancedStages)
  return AdvancedStages
end

function lt_BW_C_Case:IsStageFinished(stage_id)
  if not stage_id or 0 == stage_id then
    return false
  end
  if 0 == self.FinishStage then
    return false
  end
  if stage_id == self.FinishStage then
    return true
  end
  local startNode = self.p_stage_struct
  if not startNode then
    return false
  end
  local advancedStages = {}
  self:_findPath_recu(startNode, self.FinishStage, advancedStages)
  table.insert(advancedStages, startNode.StageID)
  for _, id in ipairs(advancedStages) do
    if id == stage_id then
      return true
    end
  end
  return false
end

function lt_BW_C_Case:GetCurrentStagePath()
  local advancedStages = {}
  local startNode = self.p_stage_struct
  self:_findPath_recu(startNode, self.FinishStage, advancedStages)
  return advancedStages
end

function lt_BW_C_Case:GetCurrentStageNodeObj()
  return self:GetStageNode_P(self.FinishStage)
end

function lt_BW_C_Case:IsFinished()
  local currentStageNode = self:GetStageNode_P(self.FinishStage)
  if not currentStageNode then
    return false
  end
  if not currentStageNode.NextStages or 0 == #currentStageNode.NextStages then
    return true
  end
  return false
end

function lt_BW_C_Case:GetStageStates()
  local _, r = self:RefreshCaseInfo()
  return r
end

function lt_BW_C_Case:IsConclusionUnlocked(ConclusionID)
  return self.UnlockConclusions[ConclusionID] ~= nil
end

function lt_BW_C_Case:IsCaseVideoPlayed(PerformID)
  if not PerformID or PerformID <= 0 then
    return false
  end
  return self.VideoPlayedIDs[PerformID] == true
end

function lt_BW_C_Case:MarkCaseVideoPlayed(PerformID)
  if not PerformID or PerformID <= 0 then
    return
  end
  self.VideoPlayedIDs[PerformID] = true
end

function lt_BW_C_Case:HasUnplayedVideo(PerformIDList)
  for _, PerformID in ipairs(PerformIDList or {}) do
    if PerformID and PerformID > 0 and not self:IsCaseVideoPlayed(PerformID) then
      return true
    end
  end
  return false
end

function lt_BW_C_Case:_findPath_recu(node, targetID, path)
  if not node then
    return false
  end
  if node.NextStages then
    for _, nextNode in ipairs(node.NextStages) do
      table.insert(path, nextNode.StageID)
      if nextNode.StageID == targetID then
        return true
      end
      if self:_findPath_recu(nextNode, targetID, path) then
        return true
      end
      table.remove(path)
    end
  end
  return false
end

function lt_BW_C_Case:PushStage(InFinishStage, advancedStages)
  advancedStages = advancedStages or {}
  if InFinishStage == self.FinishStage then
    return advancedStages
  end
  if 0 == self.FinishStage then
    self.FinishStage = InFinishStage
    self.IsDirty = true
    table.insert(advancedStages, InFinishStage)
    self:_MarkStageStates(advancedStages)
    return advancedStages
  end
  local currentNode = self:GetStageNode_P(self.FinishStage)
  if not currentNode then
    _SP.Logger.LogWarn("[CBN_STAGEADV] PushStage \229\189\147\229\137\141\233\152\182\230\174\181\232\138\130\231\130\185\231\188\186\229\164\177 CaseID=%d FinishStage=%d", self.CaseID, self.FinishStage)
    self.FinishStage = InFinishStage
    self.IsDirty = true
    self:_MarkStageStates({InFinishStage})
    return advancedStages
  end
  self:_findPath_recu(currentNode, InFinishStage, advancedStages)
  _SP.Logger.LogFormat("[CBN_STAGEADV] PushStage CaseID=%d finishStage %d -> %d pathLen=%d path=%s", self.CaseID, self.FinishStage, InFinishStage, #advancedStages, #advancedStages > 0 and table.concat(advancedStages, ",") or "<none>")
  self:_MarkStageStates(advancedStages)
  if InFinishStage ~= self.FinishStage then
    self.IsDirty = true
  end
  self.FinishStage = InFinishStage
  return advancedStages
end

function lt_BW_C_Case:PushStageWithDirection(InFinishStage)
  local StageDirection = self.CaseSys.SubModuleConfig.StageDirection
  if InFinishStage == self.FinishStage then
    return {}, StageDirection.None
  end
  local currentNode = self:GetStageNode_P(self.FinishStage)
  local targetNode = self:GetStageNode_P(InFinishStage)
  if not currentNode then
    _SP.Logger.LogWarn("[CBN_STAGEADV] PushStageWithDirection \229\189\147\229\137\141\233\152\182\230\174\181\232\138\130\231\130\185\231\188\186\229\164\177 CaseID=%d FinishStage=%d", self.CaseID, self.FinishStage)
    self.FinishStage = InFinishStage
    self.IsDirty = true
    self:_MarkStageStates({InFinishStage})
    return {}, StageDirection.Forward
  end
  if not targetNode then
    _SP.Logger.LogWarn("[CBN_STAGEADV] PushStageWithDirection \231\155\174\230\160\135\233\152\182\230\174\181\232\138\130\231\130\185\231\188\186\229\164\177 CaseID=%d InFinishStage=%d", self.CaseID, InFinishStage)
    self.FinishStage = InFinishStage
    self.IsDirty = true
    self:_MarkStageStates({InFinishStage})
    return {}, StageDirection.Forward, {}
  end
  local advancedStages = {}
  local direction = StageDirection.Forward
  local foundForward = self:_findPath_recu(currentNode, InFinishStage, advancedStages)
  if foundForward then
    direction = StageDirection.Forward
  else
    advancedStages = {}
    local foundBackward = self:_findPath_recu(targetNode, self.FinishStage, advancedStages)
    if foundBackward then
      direction = StageDirection.Backward
      local reversedStages = {}
      for i = #advancedStages, 1, -1 do
        table.insert(reversedStages, advancedStages[i])
      end
      advancedStages = reversedStages
    else
      _SP.Logger.LogWarn("[CBN_STAGEADV] PushStageWithDirection \233\152\182\230\174\181\228\184\141\229\156\168\229\144\140\228\184\128\232\183\175\229\190\132 CaseID=%d \229\189\147\229\137\141=%d \231\155\174\230\160\135=%d", self.CaseID, self.FinishStage, InFinishStage)
      direction = StageDirection.Forward
      advancedStages = {}
    end
  end
  if InFinishStage ~= self.FinishStage then
    self.IsDirty = true
  end
  self:_MarkStageStates(advancedStages)
  self.FinishStage = InFinishStage
  _SP.Logger.LogFormat("[CBN_STAGEADV] PushStageWithDirection CaseID=%d Direction=%s Stages=%s", self.CaseID, direction, table.concat(advancedStages, ","))
  return advancedStages, direction
end

function lt_BW_C_Case:GetClueObject(ClueID)
  return self.Clues[ClueID]
end

function lt_BW_C_Case:_GetClueStages(ClueID)
  local _target_stage_id = {}
  local Stages = self.CaseUICfg.StageIDList
  for _, StageID in pairs(Stages or {}) do
    local StageCfg = self.CaseSys:GetCaseStageConfig_C(StageID)
    if StageCfg and StageCfg.ClueIDList then
      for _, RequireClue in pairs(StageCfg.ClueIDList) do
        if RequireClue == ClueID then
          table.insert(_target_stage_id, StageID)
          break
        end
      end
    end
  end
  if 0 == #_target_stage_id then
    _SP.Logger.LogFormat("[CBN_STAGEADV] _GetClueStages CaseID=%d ClueID=%d StageIDListN=%d -> empty", self.CaseID, ClueID, #(Stages or {}))
  end
  return _target_stage_id
end

function lt_BW_C_Case:_GetPClueStages(ClueID)
  local _target_stage_id = {}
  if not self.p_stage_struct then
    return _target_stage_id
  end
  self:_findPClueStages_recu(self.p_stage_struct, ClueID, {}, _target_stage_id)
  return _target_stage_id
end

function lt_BW_C_Case:_findPClueStages_recu(node, ClueID, visited, outStages)
  if not node or visited[node.StageID] then
    return
  end
  visited[node.StageID] = true
  local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(node.StageID)
  if StageCfg_P and StageCfg_P.ClueIDList then
    for _, RequireClue in pairs(StageCfg_P.ClueIDList) do
      if RequireClue == ClueID then
        table.insert(outStages, node.StageID)
        break
      end
    end
  end
  if node.NextStages then
    for _, nextNode in ipairs(node.NextStages) do
      self:_findPClueStages_recu(nextNode, ClueID, visited, outStages)
    end
  end
end

function lt_BW_C_Case:SyncServerCaseNtf(msg_info)
  self.published_phases = msg_info.published_phases or {}
  for _, phase in pairs(self.published_phases) do
    if type(phase) == "number" and phase > 0 then
      self.PublishedStages[phase] = true
    end
  end
  self.ending_phases = msg_info.ending_phases or {}
  for _, phase in pairs(self.ending_phases) do
    if type(phase) == "number" and phase > 0 then
      self.EndingStages[phase] = true
    end
  end
  self.FinishStage = msg_info.finished_phase or self.FinishStage
  self:_MarkFinishedStageStates()
  self.IsDirty = true
end

function lt_BW_C_Case:ChangeClueState(ClueID, NewState)
  local ClueObj = self.Clues[ClueID]
  if not ClueObj then
    _SP.Logger.LogWarn("[CBN_ClueState] ChangeClueState \231\186\191\231\180\162\229\175\185\232\177\161\231\188\186\229\164\177 CaseID=%d ClueID=%d", self.CaseID, ClueID)
    return {}
  end
  ClueObj.ClueState = NewState
  local _result = {}
  local _target_stage_id = self:_GetClueStages(ClueID)
  for _, StageID in pairs(_target_stage_id) do
    local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(StageID)
    local StageCfg = self.CaseSys:GetCaseStageConfig_C(StageID)
    if StageCfg and StageCfg.ClueIDList and not StageCfg_P then
      local unlocked = true
      local bIgnoreDeduced = not self.CaseSys or not self.CaseSys.IsCaseMultiEnding or not self.CaseSys:IsCaseMultiEnding(self.CaseID)
      for _, RequireClue in pairs(StageCfg.ClueIDList) do
        local RequireClueObj = self.Clues[RequireClue]
        if not RequireClueObj or RequireClueObj.ClueState ~= self.CaseSys.SubModuleConfig.ClueState.OnBoard or not bIgnoreDeduced and not RequireClueObj.Deduced then
          unlocked = false
          break
        end
      end
      if unlocked then
        _result[#_result + 1] = StageID
        _SP.Logger.LogFormat("[CBN_STAGEADV] ChangeClueState CaseID=%d ClueID=%d -> advance CStageID=%d", self.CaseID, ClueID, StageID)
      end
    end
  end
  if 0 == #_target_stage_id then
    _SP.Logger.LogFormat("[CBN_STAGEADV] ChangeClueState CaseID=%d ClueID=%d -> no mapped CStage (StageIDList miss)", self.CaseID, ClueID)
  end
  self.IsDirty = true
  return _result
end

function lt_BW_C_Case:ResolveAdvancedClientStages(ClueIDs)
  local result = {}
  if not ClueIDs or 0 == #ClueIDs then
    return result
  end
  local clueSet = {}
  for _, cid in ipairs(ClueIDs) do
    clueSet[tonumber(cid)] = true
  end
  local onBoardState = self.CaseSys and self.CaseSys.SubModuleConfig and self.CaseSys.SubModuleConfig.ClueState.OnBoard
  local bIgnoreDeduced = not self.CaseSys or not self.CaseSys.IsCaseMultiEnding or not self.CaseSys:IsCaseMultiEnding(self.CaseID)
  for _, StageID in ipairs(self.CaseUICfg.StageIDList or {}) do
    local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(StageID)
    local StageCfg = self.CaseSys:GetCaseStageConfig_C(StageID)
    if StageCfg and StageCfg.ClueIDList and not StageCfg_P then
      local bAffected = false
      for _, RequireClue in ipairs(StageCfg.ClueIDList) do
        if clueSet[tonumber(RequireClue)] then
          bAffected = true
          break
        end
      end
      if bAffected then
        local bBefore = self:_ClientStageSatisfied(StageID, onBoardState, clueSet, bIgnoreDeduced, true)
        local bAfter = self:_ClientStageSatisfied(StageID, onBoardState, clueSet, bIgnoreDeduced, false)
        if bAfter and not bBefore then
          result[StageID] = true
        end
      end
    end
  end
  return result
end

function lt_BW_C_Case:_ClientStageSatisfied(StageID, onBoardState, clueSet, bIgnoreDeduced, bIsBeforePush)
  local StageCfg = self.CaseSys:GetCaseStageConfig_C(StageID)
  if not StageCfg then
    return false
  end
  if StageCfg.ServerStageID and StageCfg.ServerStageID > 0 and self:IsStageFinished(StageCfg.ServerStageID) then
    return true
  end
  local allOk = true
  for _, RequireClue in ipairs(StageCfg.ClueIDList) do
    local RequireClueObj = self.Clues[RequireClue]
    if not RequireClueObj or RequireClueObj.ClueState ~= onBoardState then
      allOk = false
      break
    end
    if not bIgnoreDeduced then
      local bDeduced = RequireClueObj.Deduced
      if bIsBeforePush and clueSet[tonumber(RequireClue)] then
        bDeduced = false
      end
      if not bDeduced then
        allOk = false
        break
      end
    end
  end
  return allOk
end

function lt_BW_C_Case:GetAutoPutClues()
  local Result = {}
  local currentStageNode = self:GetStageNode_P(self.FinishStage)
  if not currentStageNode then
    _SP.Logger.LogWarn("[CBN_ClueState] GetAutoPutClues \229\189\147\229\137\141\233\152\182\230\174\181\232\138\130\231\130\185\231\188\186\229\164\177 CaseID=%d FinishStage=%d", self.CaseID, self.FinishStage)
    return false, Result
  end
  if not currentStageNode.NextStages or 0 == #currentStageNode.NextStages then
    _SP.Logger.LogWarn("[CBN_ClueState] GetAutoPutClues \229\189\147\229\137\141\233\152\182\230\174\181\230\151\160\228\184\139\228\184\128\233\152\182\230\174\181 CaseID=%d FinishStage=%d", self.CaseID, self.FinishStage)
    return false, Result
  end
  local NextStageClues = {}
  local nextStageNode = currentStageNode.NextStages[1]
  self:_getStageClues(NextStageClues, nextStageNode.StageID)
  for _, ClueID in ipairs(NextStageClues) do
    local ClueObj = self.Clues[ClueID]
    if ClueObj and ClueObj:IsAutoPut() then
      Result[#Result + 1] = ClueID
    end
  end
  return #Result > 0, Result
end

function lt_BW_C_Case:GetConclusionListByStage()
  local result = {}
  local r, _ = self:RefreshCaseInfo()
  for _, StageCfg in ipairs(r) do
    if StageCfg and StageCfg.ConclusionIDList then
      for _, ConclusionID in ipairs(StageCfg.ConclusionIDList) do
        result[#result + 1] = ConclusionID
      end
    end
  end
  return result
end

function lt_BW_C_Case:GetPerforms()
  local r, _ = self:RefreshCaseInfo()
  local result = {}
  for _, StageConfig in ipairs(r) do
    local PerformCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CasePerform, StageConfig.StagePerformID)
    if PerformCfg then
      result[#result + 1] = PerformCfg
    end
  end
  local CaseInitialPerformCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CasePerform, self.CaseUICfg.InitialPerformID)
  if CaseInitialPerformCfg then
    result[#result + 1] = CaseInitialPerformCfg
  end
  return result
end

function lt_BW_C_Case:_getStageClues(Result, TargetStageID)
  local StageConfig = self.CaseSys:GetCaseStageConfig_P(TargetStageID)
  if not StageConfig or not StageConfig.ClueIDList then
    return
  end
  for _, ClueNodeID in ipairs(StageConfig.ClueIDList) do
    Result[#Result + 1] = ClueNodeID
  end
end

function lt_BW_C_Case:_getClueStages()
  local result = {}
  local CurrentStageNode = self:GetStageNode_P(self.FinishStage)
  if not CurrentStageNode then
    return {}
  end
  for _, StageCfg in ipairs(CurrentStageNode.NextStages) do
    local _requires = {}
    self:_getStageClues(_requires, StageCfg.StageID)
    result[StageCfg.StageID] = _requires
  end
  return result
end

function lt_BW_C_Case:IsCluePlaceable(ClueID)
  local ClueCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, ClueID)
  if not ClueCfg then
    _SP.Logger.LogCfgError("C_CaseClueUITable", ClueID, nil, "[CBN_CluePlace] IsCluePlaceable \231\186\191\231\180\162\233\133\141\231\189\174\231\188\186\229\164\177 CaseID=%d ClueID=%d", self.CaseID, ClueID)
    return false, nil, {}
  end
  local CurrentStageNode = self:GetStageNode_P(self.FinishStage)
  if not CurrentStageNode then
    return false, ClueCfg.ConflictScenarioID, {}
  end
  local ClueNode = self:_ResolveClueNodeIDByStage(ClueID)
  if ClueNode and ClueNode > 0 then
    local OccupierClueID = self:_FindBoardNodeOccupier(ClueID, ClueNode)
    if OccupierClueID then
      _SP.Logger.LogFormat("[CBN_CluePlace] IsCluePlaceable \231\186\191\231\180\162\228\184\142\229\183\178\228\184\138\230\157\191\231\186\191\231\180\162\229\133\177\231\148\168\232\138\130\231\130\185 ClueID=%d NodeID=%d \229\141\160\231\148\168\231\186\191\231\180\162=%d -> \230\139\146\231\187\157", ClueID, ClueNode, OccupierClueID)
      return false, ClueCfg.ConflictScenarioID or 0, {OccupierClueID}
    end
  end
  local progressingStages = self:_GetProgressingStageNodes()
  local stageErrorScenarios = self:_CollectStageErrorScenarios(progressingStages)
  if stageErrorScenarios[ClueID] then
    _SP.Logger.LogFormat("[CBN_CluePlace] IsCluePlaceable \231\139\172\230\156\137\231\186\191\231\180\162\228\184\141\229\177\158\233\148\129\229\174\154\233\152\182\230\174\181\239\188\140\228\184\141\229\143\175\230\148\190\231\189\174 ClueID=%d \233\152\182\230\174\181=%d ScenarioID=%d", ClueID, CurrentStageNode.StageID, stageErrorScenarios[ClueID])
    return false, stageErrorScenarios[ClueID], {}
  end
  local Stages = CurrentStageNode.NextStages
  local lockedStages = {}
  local lockedClues = {}
  for _, StageCfg in pairs(Stages or {}) do
    local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(StageCfg.StageID)
    if StageCfg_P and StageCfg_P.ClueIDList then
      for _, RequireClue in pairs(StageCfg_P.ClueIDList) do
        if self.Clues[RequireClue] and self.Clues[RequireClue].ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
          local clueStages = self:_GetPClueStages(RequireClue)
          if 1 == #clueStages then
            table.insert(lockedStages, StageCfg.StageID)
            lockedClues[StageCfg.StageID] = RequireClue
            break
          end
        end
      end
    end
  end
  local _target_stage_id = self:_GetPClueStages(ClueID)
  local nextStageSet = {}
  for _, StageCfg in pairs(Stages or {}) do
    nextStageSet[StageCfg.StageID] = true
  end
  local belongToAnyNextStage = false
  for _, stageID in pairs(_target_stage_id) do
    if nextStageSet[stageID] then
      belongToAnyNextStage = true
      break
    end
  end
  if not belongToAnyNextStage then
    _SP.Logger.LogFormat("[CBN_CluePlace] IsCluePlaceable \228\184\141\229\177\158\228\187\187\228\189\149\228\184\139\228\184\128\233\152\182\230\174\181\239\188\140\230\151\160\229\134\178\231\170\129 ClueID=%d stages=%s", ClueID, table.concat(_target_stage_id, ", "))
    return true, nil, {}
  end
  if #lockedStages > 0 then
    _SP.Logger.LogFormat("[CBN_CluePlace] IsCluePlaceable \229\173\152\229\156\168\233\148\129\229\174\154\233\152\182\230\174\181 ClueID=%d locked=%s", ClueID, table.concat(lockedStages, ", "))
    local belongToAnyLocked = false
    for _, lockedStage in pairs(lockedStages) do
      for _, stageID in pairs(_target_stage_id) do
        if stageID == lockedStage then
          belongToAnyLocked = true
          break
        end
      end
      if belongToAnyLocked then
        break
      end
    end
    if not belongToAnyLocked then
      local conflictClues = {}
      for _, lockedStageID in pairs(lockedStages) do
        if lockedClues[lockedStageID] then
          table.insert(conflictClues, lockedClues[lockedStageID])
        end
      end
      _SP.Logger.LogFormat("[CBN_CluePlace] IsCluePlaceable \228\184\141\229\177\158\228\187\187\228\189\149\233\148\129\229\174\154\233\152\182\230\174\181\239\188\140\229\134\178\231\170\129 ClueID=%d stages=%s locked=%s \229\134\178\231\170\129\231\186\191\231\180\162=%s", ClueID, table.concat(_target_stage_id, ", "), table.concat(lockedStages, ", "), table.concat(conflictClues, ", "))
      return false, ClueCfg.ConflictScenarioID, conflictClues
    end
  end
  _SP.Logger.LogFormat("[CBN_CluePlace] IsCluePlaceable \229\143\175\230\148\190\231\189\174 ClueID=%d stages=%s", ClueID, table.concat(_target_stage_id, ", "))
  return true, nil, {}
end

function lt_BW_C_Case:_ResolveClueNodeIDByStage(ClueID)
  local PlacementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageCluePlacement)
  if PlacementTable then
    for _, StageNode in ipairs(self:_GetProgressingStageNodes()) do
      local BestRow
      for _, PlacementCfg in pairs(PlacementTable) do
        if PlacementCfg and PlacementCfg.CaseID == self.CaseID and PlacementCfg.StageID == StageNode.StageID and PlacementCfg.ClueID == ClueID and PlacementCfg.NodeID and PlacementCfg.NodeID > 0 and (not BestRow or (PlacementCfg.Order or 0) < (BestRow.Order or 0)) then
          BestRow = PlacementCfg
        end
      end
      if BestRow then
        return BestRow.NodeID
      end
    end
  end
  local ClueCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, ClueID)
  return ClueCfg and ClueCfg.NodeID and (ClueCfg.NodeID[1] or 0) or 0
end

function lt_BW_C_Case:_FindBoardNodeOccupier(ClueID, ClueNode)
  for OtherClueID, OtherClueObj in pairs(self.Clues) do
    if OtherClueID ~= ClueID and OtherClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard and self:_ClueOccupiesNode(OtherClueID, ClueNode) then
      return OtherClueID
    end
  end
  return nil
end

function lt_BW_C_Case:_ClueOccupiesNode(ClueID, targetNode)
  local ClueObj = self.Clues[ClueID]
  if ClueObj and ClueObj.NodeID and ClueObj.NodeID > 0 then
    return ClueObj.NodeID == targetNode
  end
  local ClueCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, ClueID)
  for _, NodeID in pairs(ClueCfg and ClueCfg.NodeID or {}) do
    if tonumber(NodeID) == targetNode then
      return true
    end
  end
  return false
end

function lt_BW_C_Case:_ParseErrorScenarioConfig(Raw, outScenarios)
  if type(Raw) == "table" then
    for _, Item in ipairs(Raw) do
      self:_ParseErrorScenarioConfig(Item, outScenarios)
    end
    return
  end
  if type(Raw) ~= "string" then
    return
  end
  for Group in string.gmatch(Raw, "[^#]+") do
    local ClueStr, ScenarioStr = string.match(Group, "^%s*([^=]+)%s*=%s*([^=]+)%s*$")
    local clueID = tonumber(ClueStr) or 0
    if 0 ~= clueID then
      outScenarios[clueID] = tonumber(ScenarioStr) or 0
    end
  end
end

function lt_BW_C_Case:_GetProgressingStageNodes()
  local CurrentStageNode = self:GetStageNode_P(self.FinishStage)
  if not CurrentStageNode then
    return {}
  end
  if self:IsStageFinished(self.FinishStage) then
    return CurrentStageNode.NextStages or {}
  end
  return {CurrentStageNode}
end

function lt_BW_C_Case:_GetClientStageCandsByServerStage(ServerStageID)
  local out = {}
  if not ServerStageID or ServerStageID <= 0 then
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

function lt_BW_C_Case:_CollectErrorScenariosFromClientIds(ClientIds)
  local Scenarios = {}
  for _, cid in ipairs(ClientIds or {}) do
    local clientCfg = self.CaseSys and self.CaseSys:GetCaseStageConfig_C(cid)
    if clientCfg and clientCfg.ErrorScenarioID then
      self:_ParseErrorScenarioConfig(clientCfg.ErrorScenarioID, Scenarios)
    end
  end
  return Scenarios
end

function lt_BW_C_Case:_CollectStageErrorScenarios(StageNodes)
  local clientIds = {}
  local seen = {}
  for _, StageNode in ipairs(StageNodes or {}) do
    local stageId = StageNode and StageNode.StageID
    if stageId and stageId > 0 and not seen[stageId] then
      seen[stageId] = true
      local cands
      if self.CaseSys and self.CaseSys:GetCaseStageConfig_P(stageId) then
        cands = self:_GetClientStageCandsByServerStage(stageId)
      else
        cands = {stageId}
      end
      for _, cid in ipairs(cands) do
        clientIds[#clientIds + 1] = cid
      end
    end
  end
  return self:_CollectErrorScenariosFromClientIds(clientIds)
end

function lt_BW_C_Case:GetStageErrorScenarioMapByAddBtn(AddBtnID)
  local progressingStages = self:_GetProgressingStageNodes()
  if AddBtnID and AddBtnID > 0 then
    local matched = {}
    for _, StageNode in ipairs(progressingStages) do
      local stageId = StageNode and StageNode.StageID
      if stageId and stageId > 0 then
        local cands
        if self.CaseSys and self.CaseSys:GetCaseStageConfig_P(stageId) then
          cands = self:_GetClientStageCandsByServerStage(stageId)
        else
          cands = {stageId}
        end
        for _, cid in ipairs(cands) do
          local clientCfg = self.CaseSys:GetCaseStageConfig_C(cid)
          for _, StageAddBtnID in ipairs(clientCfg and clientCfg.AddButtonIDList or {}) do
            if tonumber(StageAddBtnID) == tonumber(AddBtnID) then
              matched[#matched + 1] = StageNode
              break
            end
          end
        end
      end
    end
    if #matched > 0 then
      return self:_CollectStageErrorScenarios(matched)
    end
  end
  return self:_CollectStageErrorScenarios(progressingStages)
end

function lt_BW_C_Case:GetStageClueNodes()
  local result = {}
  local advancedStages = {}
  local currentStageNode = self:GetStageNode_P(self.FinishStage)
  if not self:IsStageFinished(self.FinishStage) then
    advancedStages = {currentStageNode}
  else
    advancedStages = currentStageNode and currentStageNode.NextStages or {}
  end
  for _, StageNode in ipairs(advancedStages) do
    self:_getStageClues(result, StageNode.StageID)
  end
  return result
end

function lt_BW_C_Case:GetCaseStageStruct_P()
  return self.p_stage_struct
end

function lt_BW_C_Case:IsCaseLocked()
  local currentStageNode = self:GetStageNode_P(self.FinishStage)
  if not currentStageNode then
    return false
  end
  for _, NextNode in ipairs(currentStageNode.NextStages or {}) do
    local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(NextNode.StageID)
    if StageCfg_P and StageCfg_P.EndingType and StageCfg_P.EndingType > 0 then
      return true
    end
  end
  return false
end

function lt_BW_C_Case:_IsRealStage(StageID)
  local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(StageID)
  return StageCfg_P and StageCfg_P.EndingType == _SP.DataManager.DataEnumTypeConfig.CaseEndingType.Real or false
end

function lt_BW_C_Case:IsRealEndingAchieved()
  for StageID, _ in pairs(self.EndingStages) do
    if self:_IsRealStage(StageID) then
      return true
    end
  end
  for StageID, _ in pairs(self.PublishedStages) do
    if self:_IsRealStage(StageID) then
      return true
    end
  end
  return false
end

function lt_BW_C_Case:RefreshCaseInfo()
  if not self.IsDirty then
    return self.UnlockedStage, self.ClientStageState
  end
  local UnlockedClues = {}
  for _, ClueObj in pairs(self.Clues) do
    if ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard and ClueObj.Deduced then
      UnlockedClues[ClueObj.ClueID] = ClueObj
    end
  end
  local Stages = self.CaseUICfg.StageIDList
  local ServerStageLocked = false
  self.UnlockedStage = {}
  for _, StageID in ipairs(Stages or {}) do
    local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(StageID)
    local StageCfg = self.CaseSys:GetCaseStageConfig_C(StageID)
    if StageCfg then
      local unlocked = true
      if StageCfg.ClueIDList then
        for _, RequireClue in pairs(StageCfg.ClueIDList) do
          if not UnlockedClues[RequireClue] then
            unlocked = false
            break
          end
        end
      end
      if not ServerStageLocked and StageCfg_P and not self:IsStageFinished(StageID) then
        unlocked = false
        ServerStageLocked = true
      end
      if self:IsStageFinished(StageID) then
        self.UnlockedStage[#self.UnlockedStage + 1] = StageCfg
        self.ClientStageState[StageID] = true
      else
        if unlocked and not ServerStageLocked then
          self.UnlockedStage[#self.UnlockedStage + 1] = StageCfg
        end
        self.ClientStageState[StageID] = unlocked and not ServerStageLocked
      end
    end
  end
  for _, StageCfg in ipairs(self.UnlockedStage) do
    for _, ConclusionID in ipairs(StageCfg.ConclusionIDList or {}) do
      if not self.UnlockConclusions[ConclusionID] then
        self.UnlockConclusions[ConclusionID] = _SP.MakeClass(self.CaseSys.SubModuleConfig.ConclusionClassPath).New(self.CaseID, ConclusionID)
      end
    end
  end
  self.IsDirty = false
  return self.UnlockedStage, self.ClientStageState
end

function lt_BW_C_Case:ClueToProto_Debug()
  local result = {}
  for ClueID, ClueObj in pairs(self.Clues) do
    table.insert(result, {
      clue_id = ClueID,
      on_slot = ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard,
      deduced = ClueObj.Deduced or false
    })
  end
  return result
end

function lt_BW_C_Case:GetOnBoardCaseProgressText()
  local CaseClueTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CaseClueTable)
  if not CaseClueTable then
    return "0/0"
  end
  local totalClues = 0
  for _, ClueCfg in pairs(CaseClueTable) do
    if ClueCfg.CaseID == self.CaseID then
      totalClues = totalClues + 1
    end
  end
  local onBoardClues = 0
  for _, ClueObj in pairs(self.Clues) do
    if ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
      onBoardClues = onBoardClues + 1
    end
  end
  return string.format("%d/%d", onBoardClues, totalClues)
end

function lt_BW_C_Case:LogClueBoardStageDebug(tag, extra)
  self:RefreshCaseInfo()
  local pub = self.published_phases or {}
  local pubList = {}
  for _, p in pairs(pub) do
    if type(p) == "number" and p > 0 then
      pubList[#pubList + 1] = p
    end
  end
  table.sort(pubList)
  local clientUnlocked = {}
  for _, sc in ipairs(self.UnlockedStage or {}) do
    if sc and sc.ID then
      clientUnlocked[#clientUnlocked + 1] = sc.ID
    end
  end
  table.sort(clientUnlocked)
  local ex = extra and "" ~= extra and " " .. extra or ""
  _SP.Logger.LogFormat("[CBN_StageSync] %s CaseID=%d SrvFinishStage=%d SrvPublishedPhases=[%s] ClientUnlockedStages=[%s]%s", tag or "?", self.CaseID, self.FinishStage or 0, table.concat(pubList, ","), table.concat(clientUnlocked, ","), ex)
end

function lt_BW_C_Case:DumpDebug()
  self:RefreshCaseInfo()
  _SP.Logger.Log("[CBN_Debug] DumpDebug Start ===============================")
  _SP.Logger.LogFormat("[CBN_Debug] CaseID: %d, FinishStage: %d", self.CaseID, self.FinishStage)
  _SP.Logger.Log("[CBN_Debug] Clues:")
  local Locked = {}
  local OnBoard = {}
  for ClueID, ClueObj in pairs(self.Clues) do
    if ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnHand then
      table.insert(Locked, ClueID)
    else
      table.insert(OnBoard, ClueID)
    end
  end
  table.sort(Locked)
  table.sort(OnBoard)
  _SP.Logger.LogFormat("[CBN_Debug] OnBoard Clues: %s", table.concat(OnBoard, ", "))
  _SP.Logger.LogFormat("[CBN_Debug] Locked Clues: %s", table.concat(Locked, ", "))
  local ConclusionIDs = {}
  for ConclusionID, _ in pairs(self.UnlockConclusions) do
    ConclusionIDs[#ConclusionIDs + 1] = ConclusionID
  end
  table.sort(ConclusionIDs)
  _SP.Logger.LogFormat("[CBN_Debug] All Unlocked ConclusionIDs: %s", table.concat(ConclusionIDs, ", "))
  _SP.Logger.Log("[CBN_Debug] ClientStageState:")
  local LockedStages = {}
  local UnlockedStages = {}
  for StageId, bLocked in pairs(self.ClientStageState) do
    if bLocked then
      table.insert(UnlockedStages, StageId)
    else
      table.insert(LockedStages, StageId)
    end
  end
  table.sort(LockedStages)
  table.sort(UnlockedStages)
  _SP.Logger.LogFormat("[CBN_Debug] Unlocked Stages: %s", table.concat(UnlockedStages, ", "))
  _SP.Logger.LogFormat("[CBN_Debug] Locked Stages: %s", table.concat(LockedStages, ", "))
  _SP.Logger.Log("[CBN_Debug] DumpDebug End ===============================")
end

function lt_BW_C_Case:IsAfterStoryFinished()
  local currentStageNode = self:GetStageNode_P(self.FinishStage)
  if not currentStageNode then
    return false
  end
  local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(currentStageNode.StageID)
  local EndingNodeId = 0
  if StageCfg_P and StageCfg_P.StageAdvanceType == _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType.Publish then
    if not StageCfg_P.NextStageList or 0 == #StageCfg_P.NextStageList then
      _SP.Logger.LogWarn("[CBN_CaseEnding] IsAfterStoryFinished \229\133\172\229\184\131\229\158\139\228\189\134\230\151\160\228\184\139\228\184\128\233\152\182\230\174\181 CaseID=%d StageID=%d", self.CaseID, currentStageNode.StageID)
      return false
    end
    if #StageCfg_P.NextStageList > 1 then
      _SP.Logger.LogWarn("[CBN_CaseEnding] IsAfterStoryFinished \229\136\134\230\173\167\231\187\147\231\130\185\232\182\133 1 \228\184\170\228\184\139\228\184\128\233\152\182\230\174\181 CaseID=%d StageID=%d", self.CaseID, currentStageNode.StageID)
      return false
    end
    EndingNodeId = StageCfg_P.NextStageList[1]
  elseif StageCfg_P and StageCfg_P.EndingType and StageCfg_P.EndingType > 0 then
    EndingNodeId = currentStageNode.StageID
  end
  if 0 == EndingNodeId then
    return false
  end
  return self.EndingStages and self.EndingStages[EndingNodeId] == true
end

function lt_BW_C_Case:HasAnyClueOnBoard()
  local ClueState = self.CaseSys.SubModuleConfig.ClueState
  for _, ClueObj in pairs(self.Clues) do
    if ClueObj.ClueState == ClueState.OnBoard then
      return true
    end
  end
  return false
end

function lt_BW_C_Case:GetBackState()
  local pCase = self.CaseSys:GetCaseConfig_P(self.CaseID)
  local reached = false
  for _, saveStageId in ipairs(pCase and pCase.SaveStage or {}) do
    if self:IsStageFinished(saveStageId) then
      reached = true
      break
    end
  end
  if not reached then
    return {
      Reached = false,
      Locked = false,
      AfterDone = false,
      Kind = nil
    }
  end
  local afterDone = self:IsAfterStoryFinished()
  local locked = not afterDone and self:IsCaseLocked() or false
  local kind
  if afterDone then
    kind = _SP.MsgEnum.EnmCaseBackType.ENM_CASE_BACK_TYPE_TRACEBACK
  else
    kind = _SP.MsgEnum.EnmCaseBackType.ENM_CASE_BACK_TYPE_ROLLBACK
  end
  return {
    Reached = reached,
    Locked = locked,
    AfterDone = afterDone,
    Kind = kind
  }
end

return lt_BW_C_Case
