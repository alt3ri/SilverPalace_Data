local BoardDataAssembler = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_BoardDataAssembler")

local function addBtnDataNodeId(addBtnId)
  local t = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = t and t[addBtnId]
  local nid = row and tonumber(row.NodeID)
  if nid and nid > 0 then
    return nid
  end
  return nil
end

local function asArrayClueList(v)
  if nil == v then
    return {}
  end
  if type(v) == "table" then
    return v
  end
  return {v}
end

local s_CSM_CBN_ClueDrag = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CBN_ClueDrag:OnConstruct()
  self.CaseModule = nil
  self.CaseSys = nil
  self.ScenarioSys = nil
  self.ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable) or {}
  self.CurrentCaseID = 0
  self.CurrentAddBtnList = {}
  self.SelectedNodeId = nil
  self.ActiveBranchByNodeId = {}
  self.CurClueDragData = nil
  self.bClueBaseVisible = false
  self.DragTimerActive = false
  self.DragTimerElapsed = 0
  self.DragTimerTarget = 0.5
  self.DragTimerClueID = nil
  self.DragTimerEntryWidget = nil
  self.BindID_ClueUnlock = nil
  self.BindID_CluePutOnBoard = nil
  self._IgnoreAddBtnCaseWarned = nil
end

function s_CSM_CBN_ClueDrag:OnInitialize()
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule.SubSystems.Case
  local ScenarioModule = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule
  self.ScenarioSys = ScenarioModule.SubSystems.ScenarioSys
  self.BindID_ClueUnlock = self.CaseModule.Delegate_ClueUnlock:Register(self, self._OnClueUnlock)
  self.BindID_CluePutOnBoard = self.CaseModule.Delegate_CluePutOnBoard:Register(self, self._OnCluePutOnBoard)
end

function s_CSM_CBN_ClueDrag:OnUnInitialize()
  if self.BindID_ClueUnlock then
    self.CaseModule.Delegate_ClueUnlock:UnRegister(self.BindID_ClueUnlock)
    self.BindID_ClueUnlock = nil
  end
  if self.BindID_CluePutOnBoard then
    self.CaseModule.Delegate_CluePutOnBoard:UnRegister(self.BindID_CluePutOnBoard)
    self.BindID_CluePutOnBoard = nil
  end
  self.CurClueDragData = nil
  self:ClearDragTimer()
end

function s_CSM_CBN_ClueDrag:OpenClueDragUI()
  self.ParentSubModule:OpenWidget("UMG_ClueBoardNew_ClueBase")
end

function s_CSM_CBN_ClueDrag:CloseClueDragUI(reason)
  _SP.Logger.LogFormat("[CBN_DragClose] CloseClueDragUI reason=%s bClueBaseVisible=%s", tostring(reason), tostring(self.bClueBaseVisible))
  self.ParentSubModule:CloseWidget("UMG_ClueBoardNew_ClueBase")
end

function s_CSM_CBN_ClueDrag:OnCoreTick(delta)
  if not self.bClueBaseVisible or not self.DragTimerActive then
    return
  end
  self.DragTimerElapsed = self.DragTimerElapsed + delta
  if self.DragTimerElapsed >= self.DragTimerTarget then
    if self.DragTimerEntryWidget and self.DragTimerEntryWidget.DragWidget_Clue then
      self.DragTimerEntryWidget.DragWidget_Clue:TriggerCursorMove(-5.1, 0)
    end
    self:ClearDragTimer()
  end
end

function s_CSM_CBN_ClueDrag:ClearDragTimer()
  self.DragTimerActive = false
  self.DragTimerElapsed = 0
  self.DragTimerClueID = nil
  self.DragTimerEntryWidget = nil
end

function s_CSM_CBN_ClueDrag:SetClueBaseVisible(visible)
  self.bClueBaseVisible = visible and true or false
  if not self.bClueBaseVisible then
    self:ClearDragTimer()
  end
end

function s_CSM_CBN_ClueDrag:SetCurrentCaseID(CaseID)
  self.CurrentCaseID = CaseID or 0
  self._IgnoreAddBtnCaseWarned = nil
end

function s_CSM_CBN_ClueDrag:GetCurrentCaseID()
  return self.CurrentCaseID
end

function s_CSM_CBN_ClueDrag:OnClueBaseOpened()
  self.CurrentCaseID = self.ParentSubModule:GetCurrentCaseID() or self.CurrentCaseID
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] OnClueBaseOpened caseID=%d, \230\151\167list\230\149\176=%d, \230\151\167hasSel=%s", self.CurrentCaseID or 0, #self.CurrentAddBtnList, tostring(self:HasAnySelectedAddBtn()))
  self:RefreshSystemAddBtnData(self.CurrentCaseID)
end

function s_CSM_CBN_ClueDrag:OnClueBaseClosed()
  self:SetClueBaseVisible(false)
  self:SetCurClueDragData(nil)
end

function s_CSM_CBN_ClueDrag:SetCurClueDragData(data)
  self.CurClueDragData = data
end

function s_CSM_CBN_ClueDrag:GetCurClueDragData()
  return self.CurClueDragData
end

function s_CSM_CBN_ClueDrag:BeginPressDragTimer(clueID, entryWidget)
  self:ClearDragTimer()
  self.DragTimerActive = true
  self.DragTimerElapsed = 0
  self.DragTimerClueID = clueID
  self.DragTimerEntryWidget = entryWidget
end

function s_CSM_CBN_ClueDrag:CancelPressDragTimer()
  self:ClearDragTimer()
end

function s_CSM_CBN_ClueDrag:_OnClueUnlock(CaseID, ClueID)
  if CaseID ~= self.CurrentCaseID then
    return
  end
  self.ParentSubModule.Delegate_ClueBoardNew_SessionUIRefresh:Broadcast()
end

function s_CSM_CBN_ClueDrag:_OnCluePutOnBoard(CaseID, ClueID)
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] _OnCluePutOnBoard CaseID=%d ClueID=%d curCase=%d", CaseID, ClueID, self.CurrentCaseID)
  self:SetCurClueDragData(nil)
  if CaseID ~= self.CurrentCaseID then
    return
  end
  self:RefreshSystemAddBtnData(CaseID)
  self.ParentSubModule.Delegate_ClueBoardNew_SessionUIRefresh:Broadcast()
end

function s_CSM_CBN_ClueDrag:RefreshAddBtn(caseObj)
  local routeDataSys = self.ParentSubModule:GetSubModuleSystem("CaseRouteData")
  local _, InProgressStageSet = BoardDataAssembler.EvaluateClientStageGroup(caseObj, self.CaseSys, routeDataSys)
  local m = BoardDataAssembler.RefreshAddBtn(caseObj, self.CaseSys, InProgressStageSet)
  return m
end

function s_CSM_CBN_ClueDrag:GetInProgressStageAddBtnSet(caseObj)
  local set = {}
  if not caseObj then
    return set
  end
  local routeDataSys = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("CaseRouteData")
  local _, InProgressStageSet = BoardDataAssembler.EvaluateClientStageGroup(caseObj, self.CaseSys, routeDataSys)
  if not InProgressStageSet then
    return set
  end
  local stageCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  if not stageCfgMap then
    return set
  end
  local onBoardState = self.CaseSys.SubModuleConfig.ClueState.OnBoard
  for stageId, _ in pairs(InProgressStageSet) do
    local stageCfg = stageCfgMap[stageId]
    if stageCfg then
      local bUnlocked = true
      for _, uid in ipairs(asArrayClueList(stageCfg.UnlockClueID)) do
        uid = tonumber(uid)
        if uid and uid > 0 then
          local co = caseObj.Clues and caseObj.Clues[uid]
          if not co or co.ClueState ~= onBoardState or not co.Deduced then
            bUnlocked = false
            break
          end
        end
      end
      if not bUnlocked then
      else
        for _, aid in ipairs(asArrayClueList(stageCfg.AddButtonIDList)) do
          aid = tonumber(aid)
          if aid and aid > 0 then
            set[aid] = true
          end
        end
      end
    end
  end
  return set
end

function s_CSM_CBN_ClueDrag:GetCurrentAddBtnList()
  return self.CurrentAddBtnList
end

function s_CSM_CBN_ClueDrag:GetCurrentAddBtnNodeIdList()
  local seen = {}
  local out = {}
  for _, addBtnId in ipairs(self.CurrentAddBtnList) do
    local nid = addBtnDataNodeId(addBtnId)
    if nid and not seen[nid] then
      seen[nid] = true
      out[#out + 1] = nid
    end
  end
  table.sort(out, function(a, b)
    return a < b
  end)
  return out
end

function s_CSM_CBN_ClueDrag:GetRepresentativeAddBtnIdForNode(nodeId)
  local br = self.ActiveBranchByNodeId[nodeId]
  if br then
    return br
  end
  return self:_getDefaultActiveAddBtnForNode(nodeId)
end

function s_CSM_CBN_ClueDrag:_getDefaultActiveAddBtnForNode(nodeId)
  local minA
  for _, aid in ipairs(self.CurrentAddBtnList) do
    if addBtnDataNodeId(aid) == nodeId and (not minA or aid < minA) then
      minA = aid
    end
  end
  return minA
end

function s_CSM_CBN_ClueDrag:IsNodeIdSelected(nodeId)
  return self.SelectedNodeId == nodeId
end

function s_CSM_CBN_ClueDrag:SetCurrentAddBtnList(list)
  self.CurrentAddBtnList = list or {}
end

function s_CSM_CBN_ClueDrag:SelectNodeAndActiveBranch(seedAddBtnId)
  local nid = addBtnDataNodeId(seedAddBtnId)
  if not nid then
    return
  end
  self.SelectedNodeId = nid
  self.ActiveBranchByNodeId = {}
  self.ActiveBranchByNodeId[nid] = seedAddBtnId
end

function s_CSM_CBN_ClueDrag:ToggleNodeIdSelection(nodeId)
  if self.SelectedNodeId == nodeId then
    self.SelectedNodeId = nil
    self.ActiveBranchByNodeId = {}
  else
    self.SelectedNodeId = nodeId
    self.ActiveBranchByNodeId = {}
    self.ActiveBranchByNodeId[nodeId] = self:_getDefaultActiveAddBtnForNode(nodeId)
  end
end

function s_CSM_CBN_ClueDrag:SetDefaultNodeSelection()
  local nids = self:GetCurrentAddBtnNodeIdList()
  if 0 == #nids then
    self:ClearSelectedAddBtn()
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] SetDefaultNodeSelection nids\228\184\186\231\169\186")
    return
  end
  local firstNid = nids[1]
  self:ClearSelectedAddBtn()
  self.SelectedNodeId = firstNid
  self.ActiveBranchByNodeId[firstNid] = self:_getDefaultActiveAddBtnForNode(firstNid)
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] \230\149\176\230\141\174\233\128\137\228\184\173NodeId=%d, ActiveAddBtnId=%d, nids\230\149\176=%d, list\230\149\176=%d", firstNid, self.ActiveBranchByNodeId[firstNid], #nids, #self.CurrentAddBtnList)
end

function s_CSM_CBN_ClueDrag:SetSelectedAddBtn(AddBtnID)
  if not AddBtnID then
    return
  end
  self:SelectNodeAndActiveBranch(AddBtnID)
end

function s_CSM_CBN_ClueDrag:HasAnySelectedAddBtn()
  return self.SelectedNodeId ~= nil
end

function s_CSM_CBN_ClueDrag:GetSelectedAddBtn()
  return self:GetAddBtnIdForFocusBoard()
end

function s_CSM_CBN_ClueDrag:GetAddBtnIdForFocusBoard()
  if self.SelectedNodeId then
    return self:GetRepresentativeAddBtnIdForNode(self.SelectedNodeId)
  end
  if #self.CurrentAddBtnList > 0 then
    return self.CurrentAddBtnList[1]
  end
  return nil
end

function s_CSM_CBN_ClueDrag:GetMinSelectedPresentationNodeId()
  return self.SelectedNodeId
end

function s_CSM_CBN_ClueDrag:ClearSelectedAddBtn()
  self.SelectedNodeId = nil
  self.ActiveBranchByNodeId = {}
end

function s_CSM_CBN_ClueDrag:GetSelectedNodeId()
  return self.SelectedNodeId
end

function s_CSM_CBN_ClueDrag:_clueInBranchList(clueId, addBtnId)
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = AddButtonTable and AddButtonTable[addBtnId]
  if not row or not row.ClueIDList then
    return false
  end
  for _, c in pairs(asArrayClueList(row.ClueIDList)) do
    if tonumber(c) == clueId then
      return true
    end
  end
  return false
end

function s_CSM_CBN_ClueDrag:_isAddBtnFull(addBtnId)
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = AddButtonTable and AddButtonTable[addBtnId]
  local list = asArrayClueList(row and row.ClueIDList or {})
  if 0 == #list then
    return false
  end
  local CaseObj = self.CaseSys and self.CaseSys:GetCaseData(self.CurrentCaseID)
  local onBoardState = self.CaseSys and self.CaseSys.SubModuleConfig and self.CaseSys.SubModuleConfig.ClueState and self.CaseSys.SubModuleConfig.ClueState.OnBoard or nil
  if not CaseObj or not onBoardState then
    return false
  end
  for _, cid in ipairs(list) do
    local co = CaseObj.Clues and CaseObj.Clues[tonumber(cid)]
    if not co or co.ClueState ~= onBoardState then
      return false
    end
  end
  return true
end

function s_CSM_CBN_ClueDrag:_getBranchCandidatesForNode(nodeId)
  local seen = {}
  local out = {}
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local caseObj = self.CaseSys and self.CaseSys:GetCaseData(self.CurrentCaseID)
  local inProgressSet = self:GetInProgressStageAddBtnSet(caseObj) or {}
  
  local function addCandidate(aid)
    aid = tonumber(aid)
    if aid and not seen[aid] then
      seen[aid] = true
      out[#out + 1] = aid
    end
  end
  
  for _, aid in ipairs(self.CurrentAddBtnList or {}) do
    if addBtnDataNodeId(aid) == nodeId and not self:_isAddBtnFull(aid) then
      addCandidate(aid)
    end
  end
  if AddButtonTable then
    for aid, row in pairs(AddButtonTable) do
      if row and addBtnDataNodeId(aid) == nodeId and inProgressSet[aid] and not self:_isAddBtnFull(aid) then
        addCandidate(aid)
      end
    end
  end
  return out
end

function s_CSM_CBN_ClueDrag:_clueInResolvedBranch(clueId)
  local nodeId = self.SelectedNodeId
  if not nodeId then
    return false
  end
  local lockedAid = self:_getLockedBranchAidForNode(nodeId)
  if lockedAid then
    return self:_clueInBranchList(clueId, lockedAid)
  end
  for _, aid in ipairs(self:_getBranchCandidatesForNode(nodeId)) do
    if self:_clueInBranchList(clueId, aid) then
      return true
    end
  end
  return false
end

function s_CSM_CBN_ClueDrag:_getLockedBranchAidForNode(nodeId)
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  if not AddButtonTable then
    return nil
  end
  local clueBranchCount = {}
  local clueFirstAid = {}
  for _, aid in ipairs(self:_getBranchCandidatesForNode(nodeId)) do
    local row = AddButtonTable[aid]
    for _, cid in ipairs(asArrayClueList(row and row.ClueIDList or nil)) do
      cid = tonumber(cid)
      if cid then
        clueBranchCount[cid] = (clueBranchCount[cid] or 0) + 1
        clueFirstAid[cid] = clueFirstAid[cid] or aid
      end
    end
  end
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  for cid, count in pairs(clueBranchCount) do
    if 1 == count then
      local ClueObj = CaseObj and CaseObj.Clues[cid]
      if ClueObj and ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
        return clueFirstAid[cid]
      end
    end
  end
  return nil
end

function s_CSM_CBN_ClueDrag:GetAddBtnIdForClueOnNode(clueId, nodeId)
  for _, aid in ipairs(self:_getBranchCandidatesForNode(nodeId)) do
    if self:_clueInBranchList(clueId, aid) then
      return aid
    end
  end
  return nil
end

function s_CSM_CBN_ClueDrag:GetFullBranchAfterPutOnNode(nodeId, clueId)
  if not nodeId then
    return nil
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local CaseObj = self.CaseSys and self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not AddButtonTable or not CaseObj then
    return nil
  end
  local onBoardState = self.CaseSys.SubModuleConfig.ClueState.OnBoard
  local fullAid
  for aid, row in pairs(AddButtonTable) do
    if row and addBtnDataNodeId(aid) == nodeId then
      local list = asArrayClueList(row.ClueIDList)
      local bContainsClue = false
      local bAllOnBoardAfter = #list > 0
      for _, cid in ipairs(list) do
        cid = tonumber(cid)
        if cid == clueId then
          bContainsClue = true
        else
          local co = cid and CaseObj.Clues[cid]
          if not co or co.ClueState ~= onBoardState then
            bAllOnBoardAfter = false
          end
        end
      end
      if bContainsClue and bAllOnBoardAfter then
        return aid
      end
      if bAllOnBoardAfter and #list > 0 and not fullAid then
        fullAid = aid
      end
    end
  end
  return fullAid
end

function s_CSM_CBN_ClueDrag:GetVisibleAddBtnIdForClue(clueId)
  for _, aid in ipairs(self.CurrentAddBtnList) do
    if self:_clueInBranchList(clueId, aid) then
      return aid
    end
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  if AddButtonTable then
    local caseObj = self.CaseSys and self.CaseSys.GetCaseData and self.CaseSys:GetCaseData(self.CurrentCaseID) or nil
    local inProgressSet = self:GetInProgressStageAddBtnSet(caseObj) or {}
    for aid, row in pairs(AddButtonTable) do
      if inProgressSet[aid] and row and row.ClueIDList and self:_clueInBranchList(clueId, aid) then
        return aid
      end
    end
  end
  return nil
end

function s_CSM_CBN_ClueDrag:SwitchActiveBranchForClueOnNode(clueId, nodeId)
  if not nodeId then
    return
  end
  local aid = self:GetAddBtnIdForClueOnNode(clueId, nodeId)
  if aid then
    self.ActiveBranchByNodeId[nodeId] = aid
  end
end

function s_CSM_CBN_ClueDrag:IsClueRequired(clueID)
  if not self:HasAnySelectedAddBtn() then
    return false, nil, {}
  end
  local ClueCfg = self.ClueCfgMap and self.ClueCfgMap[clueID] or nil
  local FallbackErrorScenarioID = ClueCfg and ClueCfg.ErrorAddbtnScenarioID or nil
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  local IsValid = false
  local ErrorScenarioID
  local ConflictClues = {}
  if CaseObj then
    IsValid, ErrorScenarioID, ConflictClues = CaseObj:IsCluePlaceable(clueID)
  end
  
  local function resolveErrorScenario()
    local StageErrorScenarioID
    if CaseObj and CaseObj.GetStageErrorScenarioMapByAddBtn then
      local StageErrorScenarios = CaseObj:GetStageErrorScenarioMapByAddBtn(self:GetSelectedAddBtn())
      StageErrorScenarioID = StageErrorScenarios and StageErrorScenarios[clueID] or nil
    end
    if StageErrorScenarioID and 0 ~= StageErrorScenarioID then
      _SP.Logger.LogFormat("[CBN_ErrorScenario] IsClueRequired ClueID=%d \229\145\189\228\184\173\233\152\182\230\174\181\233\148\153\232\175\175\229\137\167\230\131\133 stageScenario=%d (IsCluePlaceable\232\191\148\229\155\158=%s)", clueID, StageErrorScenarioID, tostring(ErrorScenarioID))
      return StageErrorScenarioID
    end
    if ErrorScenarioID and 0 ~= ErrorScenarioID then
      return ErrorScenarioID
    end
    return FallbackErrorScenarioID
  end
  
  if not IsValid then
    return false, resolveErrorScenario(), ConflictClues or {}
  end
  if self:_clueInResolvedBranch(clueID) then
    return true, nil, {}
  end
  return false, resolveErrorScenario(), ConflictClues or {}
end

function s_CSM_CBN_ClueDrag:GetAddBtnClueStatus(nodeID)
  local minN = nodeID or self:GetMinSelectedPresentationNodeId()
  if not minN then
    return 0, 0
  end
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    return 0, 0
  end
  local aid = self.ActiveBranchByNodeId[minN] or self:_getDefaultActiveAddBtnForNode(minN)
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] GetAddBtnClueStatus \230\148\190\231\189\174\230\163\128\230\159\165\231\148\168 NodeId=%d, AddBtnId=%d", minN, aid or 0)
  return self:GetAddBtnPlacedCountByAddBtnID(aid, CaseObj)
end

function s_CSM_CBN_ClueDrag:GetAddBtnClueStatusByAddBtnID(AddBtnID)
  if not AddBtnID then
    return 0, 0
  end
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    return 0, 0
  end
  return self:GetAddBtnPlacedCountByAddBtnID(AddBtnID, CaseObj)
end

function s_CSM_CBN_ClueDrag:GetAddBtnPlacedCountByAddBtnID(aid, CaseObj)
  if not aid then
    return 0, 0
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = AddButtonTable and AddButtonTable[aid]
  local list = row and asArrayClueList(row.ClueIDList) or {}
  local TotalCount = #list
  local PlacedCount = 0
  for _, cid in ipairs(list) do
    cid = tonumber(cid)
    if cid then
      local ClueObj = CaseObj.Clues[cid]
      if ClueObj and ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
        PlacedCount = PlacedCount + 1
      end
    end
  end
  return PlacedCount, TotalCount
end

function s_CSM_CBN_ClueDrag:GetPlacedClueIdListByAddBtnID(aid)
  local out = {}
  if not aid then
    return out
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = AddButtonTable and AddButtonTable[aid]
  local list = row and asArrayClueList(row.ClueIDList) or {}
  local CaseObj = self.CaseSys and self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    return out
  end
  for _, cid in ipairs(list) do
    cid = tonumber(cid)
    if cid then
      local ClueObj = CaseObj.Clues and CaseObj.Clues[cid]
      if ClueObj and ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
        out[#out + 1] = cid
      end
    end
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] GetPlacedClueIdListByAddBtnID AddBtnID=%s \229\183\178\230\148\190\231\189\174\231\186\191\231\180\162\230\149\176=%d list=%s", tostring(aid), #out, table.concat(out, ","))
  return out
end

function s_CSM_CBN_ClueDrag:GetAddBtnAllClueStatus(nodeID)
  local minN = nodeID or self:GetMinSelectedPresentationNodeId()
  if not minN then
    return 0, {}
  end
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    return 0, {}
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local PlacedCount = 0
  local PlacedClue = {}
  for _, r in pairs(AddButtonTable or {}) do
    if tonumber(r.NodeID) == minN then
      local clueList = asArrayClueList(r.ClueIDList)
      for _, cid in ipairs(clueList) do
        cid = tonumber(cid)
        if cid then
          local ClueObj = CaseObj.Clues[cid]
          if ClueObj and ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
            PlacedCount = PlacedCount + 1
            PlacedClue[cid] = true
          end
        end
      end
    end
  end
  return PlacedCount, PlacedClue
end

function s_CSM_CBN_ClueDrag:GetOnHandClueList()
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    return {}
  end
  local OnHandClueList = {}
  for _, ClueObj in pairs(CaseObj.Clues) do
    if ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnHand then
      OnHandClueList[#OnHandClueList + 1] = ClueObj
    end
  end
  return OnHandClueList
end

function s_CSM_CBN_ClueDrag:IsClueRecallable(clueID)
  local CaseObj = self.CaseSys and self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    _SP.Logger.LogFormat("[CBN_ClueUndo] IsClueRecallable ClueID=%d -> false(\230\161\136\228\187\182\229\175\185\232\177\161\231\188\186\229\164\177)", clueID)
    return false
  end
  local ClueObj = CaseObj.Clues and CaseObj.Clues[clueID]
  if not ClueObj then
    return false
  end
  if ClueObj.ClueState ~= self.CaseSys.SubModuleConfig.ClueState.OnBoard then
    return false
  end
  local stageClueSet = {}
  for _, cid in ipairs(CaseObj:GetStageClueNodes()) do
    stageClueSet[cid] = true
  end
  if not stageClueSet[clueID] then
    _SP.Logger.LogFormat("[CBN_ClueUndo] IsClueRecallable ClueID=%d -> false(\233\157\158\229\189\147\229\137\141\232\191\155\232\161\140\228\184\173\233\152\182\230\174\181\231\187\132)", clueID)
    return false
  end
  if ClueObj.Deduced then
    _SP.Logger.LogFormat("[CBN_ClueUndo] IsClueRecallable ClueID=%d -> false(\229\183\178\230\142\168\230\188\148)", clueID)
    return false
  end
  if not self.CaseSys:IsCaseMultiEnding(self.CurrentCaseID) then
    _SP.Logger.LogFormat("[CBN_ClueUndo] IsClueRecallable ClueID=%d -> false(\233\157\158\229\164\154\231\187\147\229\177\128)", clueID)
    return false
  end
  local BackState = CaseObj:GetBackState()
  if not (BackState and BackState.Reached) or BackState.Locked then
    local reason = "BackState nil"
    if BackState then
      reason = string.format("Reached=%s Locked=%s", tostring(BackState.Reached), tostring(BackState.Locked))
    end
    _SP.Logger.LogFormat("[CBN_ClueUndo] IsClueRecallable ClueID=%d -> false(\228\189\156\231\148\168\229\159\159\228\184\141\230\187\161\232\182\179 back=%s)", clueID, reason)
    return false
  end
  return true
end

function s_CSM_CBN_ClueDrag:GetClueCardImagePath(clueID)
  local row = self.ClueCfgMap[clueID]
  if row and row.CardImagePath then
    return row.CardImagePath
  end
  return ""
end

function s_CSM_CBN_ClueDrag:RefreshSystemAddBtnData(caseID)
  caseID = caseID or self.CurrentCaseID
  if caseID ~= self.CurrentCaseID then
    if not self._IgnoreAddBtnCaseWarned or not self._IgnoreAddBtnCaseWarned[caseID] then
      self._IgnoreAddBtnCaseWarned = self._IgnoreAddBtnCaseWarned or {}
      self._IgnoreAddBtnCaseWarned[caseID] = true
      _SP.Logger.LogWarn("[CBN_AddBtn_Diff] RefreshSystemAddBtnData \229\191\189\231\149\165\233\157\158\229\189\147\229\137\141\230\161\136\228\187\182 caseID=%s(cur=%s)", tostring(caseID), tostring(self.CurrentCaseID))
    end
    return
  end
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] RefreshSystemAddBtnData \229\133\165\229\143\163 caseID=%d \230\151\167list=%s hasSel=%s", caseID, #(self.CurrentAddBtnList or {}) > 0 and table.concat(self.CurrentAddBtnList, ",") or "(\231\169\186)", tostring(self:HasAnySelectedAddBtn()))
  local OldAddBtnList = {}
  for i, AddBtnID in ipairs(self.CurrentAddBtnList) do
    OldAddBtnList[i] = AddBtnID
  end
  local CaseObj = self.CaseSys:GetCaseData(caseID)
  if not CaseObj then
    return
  end
  local AddBtnNodeMap = self:RefreshAddBtn(CaseObj)
  local newList = {}
  for AddBtnID, _ in pairs(AddBtnNodeMap) do
    newList[#newList + 1] = AddBtnID
  end
  table.sort(newList, function(a, b)
    return a < b
  end)
  self.CurrentAddBtnList = newList
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] RefreshSystemAddBtnData caseID=%s, list\230\149\176=%d->%d, hasSel=%s", tostring(caseID), #OldAddBtnList, #newList, tostring(self:HasAnySelectedAddBtn()))
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] RefreshSystemAddBtnData \229\135\186\229\143\163 caseID=%d \230\150\176list=%s", caseID, #newList > 0 and table.concat(newList, ",") or "(\231\169\186)")
  for _, OldAddBtnID in ipairs(OldAddBtnList) do
    local bStill = false
    for _, NewID in ipairs(self.CurrentAddBtnList) do
      if OldAddBtnID == NewID then
        bStill = true
        break
      end
    end
    if not bStill then
      self.ParentSubModule.AddBtnDisappearEvent:Broadcast(OldAddBtnID)
    end
  end
  local validNid = {}
  for _, nid in ipairs(self:GetCurrentAddBtnNodeIdList()) do
    validNid[nid] = true
  end
  if self.SelectedNodeId then
    if not validNid[self.SelectedNodeId] then
      self.SelectedNodeId = nil
      self.ActiveBranchByNodeId = {}
    else
      local aid = self.ActiveBranchByNodeId[self.SelectedNodeId]
      if aid then
        local ok = false
        for _, x in ipairs(self.CurrentAddBtnList) do
          if x == aid and addBtnDataNodeId(x) == self.SelectedNodeId then
            ok = true
            break
          end
        end
        if not ok then
          self.ActiveBranchByNodeId[self.SelectedNodeId] = self:_getDefaultActiveAddBtnForNode(self.SelectedNodeId)
        end
      end
    end
  end
end

function s_CSM_CBN_ClueDrag:TrackDataReport_ClueBoardNew_CaseClueFillFail(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CaseBoard")
  event_data.case_id = tostring(Params.case_id)
  event_data.button_id = tostring(Params.button_id)
  event_data.case_clue_id = tostring(Params.case_clue_id)
  event_data.case_clash_id = tostring(Params.case_clash_id)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Case, config.SubCategoryType.Case_Clue_Fill_Fail, event_data)
end

function s_CSM_CBN_ClueDrag:GetAddBtnCountForNode(nodeID)
  if not nodeID then
    return 0
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local count = 0
  for _, r in pairs(AddButtonTable or {}) do
    if tonumber(r.NodeID) == nodeID then
      count = count + 1
    end
  end
  return count
end

return s_CSM_CBN_ClueDrag
