local s_BW_CUI_CaseUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_CUI_CaseUI:OnConstruct()
  local CaseModule = self:GetOtherSubModule("CaseModule")
  if CaseModule then
    self.CaseSys = CaseModule:GetSubModuleSystem("Case")
  end
  self.ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  self.ConclusionCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable)
  self.CaseConstTable = {}
  self:InitCaseConst()
  self.AddAlphaDelta = self.CaseConstTable.AddAlphaDelta
  self.SubAlphaDelta = self.CaseConstTable.SubAlphaDelta
  self.SideBarDeltaOffset = self.CaseConstTable.SideBarDeltaOffset
  self.SideBarOffsetTime = self.CaseConstTable.SideBarOffsetTime
  self.DragEdgeOffset = self.CaseConstTable.DragEdgeOffset
  self.LineExtendTime = self.CaseConstTable.LineExtendTime
  self.CurDetailsType = self.ParentSubModule.SubModuleConfig.DetailsType.Clue
  self.CaseList = {}
  self.CaseTable = {}
  self.CurrentCaseID = 1
  self.CaseUnlockBindID = nil
  self.CurrentAddBtnList = {}
  self.SelectedAddBtn = nil
  self.SelectedAddBtnClueIDList = {}
  self.CurrentPerformID = nil
  self.OldStageClueNodes = {}
  self.CurrentFocusedWidget = nil
  self:InitCaseList()
  self.AudioIdTab = {
    14316,
    14322,
    14323,
    14319,
    14321,
    14317,
    14327,
    14324,
    14325,
    14341,
    14335,
    14336,
    14334,
    14320,
    14330,
    14331,
    14318,
    14333,
    14332,
    14337
  }
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.AudioIdTab)
end

function s_BW_CUI_CaseUI:InitCaseConst()
  local CaseConstCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConfig)
  if CaseConstCfgTable then
    for k, v in pairs(CaseConstCfgTable) do
      self.CaseConstTable[k] = tonumber(v)
    end
  end
end

function s_BW_CUI_CaseUI:InitCaseList()
  if not self.CaseSys then
    _SP.Logger.LogError("s_BW_CUI_CaseUI:InitCaseList, CaseSys is nil")
    return
  end
  self.CaseList = self.CaseSys:GetCaseList()
  self.CaseTable = {}
  for _, caseObj in pairs(self.CaseList) do
    local chapterKey = caseObj.CaseUICfg.ChapterID and caseObj.CaseUICfg.ChapterID or "Holmes"
    if not self.CaseTable[chapterKey] then
      self.CaseTable[chapterKey] = {}
    end
    self.CaseTable[chapterKey][#self.CaseTable[chapterKey] + 1] = caseObj
  end
  for chapterKey, caseList in pairs(self.CaseTable) do
    table.sort(caseList, function(a, b)
      return a.CaseID < b.CaseID
    end)
  end
end

function s_BW_CUI_CaseUI:OnInitialize()
  local CaseModule = self:GetOtherSubModule("CaseModule")
  self.ChapterNum = 1
  if CaseModule then
    self.CaseUnlockBindID = CaseModule.Delegate_CaseUnlock:Register(self, self.OnCaseUnlock)
    self.StageAdvanceBindID = CaseModule.Delegate_StageAdvance:Register(self, self.OnStageAdvance)
  end
end

function s_BW_CUI_CaseUI:OnUnInitialize()
  local CaseModule = self:GetOtherSubModule("CaseModule")
  if CaseModule then
    if self.CaseUnlockBindID then
      CaseModule.Delegate_CaseUnlock:UnRegister(self.CaseUnlockBindID)
      self.CaseUnlockBindID = nil
    end
    if self.StageAdvanceBindID then
      CaseModule.Delegate_StageAdvance:UnRegister(self.StageAdvanceBindID)
      self.StageAdvanceBindID = nil
    end
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.AudioIdTab)
end

function s_BW_CUI_CaseUI:OnCoreTick(DeltaTime)
  self.ParentSubModule.CaseUIUpdate:Broadcast(DeltaTime)
end

function s_BW_CUI_CaseUI:OnStageAdvance(CaseID, finished_phase)
  if CaseID ~= self:GetCurrentCaseID() then
    return
  end
  local ClueDataMap = {}
  local ConclusionDataMap = {}
  local ShowNodeMap = {}
  local CaseObj = self.CaseSys:GetCaseData(CaseID)
  local ConclusionList = CaseObj:GetConclusionListByStage()
  for _, ConclusionID in ipairs(ConclusionList) do
    self:CreateConclusionNodeData(ConclusionDataMap, ConclusionID)
  end
  self:FillCurStageShowNodeMap(CaseObj, ShowNodeMap)
end

function s_BW_CUI_CaseUI:GetCaseUIData(CaseID)
  local ClueDataMap = {}
  local ConclusionDataMap = {}
  local LineList = {}
  local AddBtnNodeMap = {}
  if not self.CaseSys then
    _SP.Logger.LogError("s_BW_CUI_CaseUI:InitUIByCase, CaseSys is nil")
    return ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap
  end
  local CaseObj = self.CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_CUI_CaseUI:InitUIByCase, CaseObj is nil, CaseID = %d", CaseID)
    return ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap
  end
  local UnlockedStage = select(1, CaseObj:RefreshCaseInfo())
  local StageClueNodes = CaseObj:GetStageClueNodes()
  local StageClueNodesMap = {}
  for _, ClueID in pairs(StageClueNodes) do
    StageClueNodesMap[ClueID] = ClueID
  end
  for _, ClueID in pairs(StageClueNodes) do
    local ClueObj = CaseObj.Clues[ClueID]
    self:CreateClueNodeData(ClueDataMap, ClueID, ClueObj)
  end
  for _, StageCfg in pairs(UnlockedStage) do
    for _, ConclusionID in ipairs(StageCfg.ConclusionIDList or {}) do
      self:CreateConclusionNodeData(ConclusionDataMap, ConclusionID)
    end
  end
  for _, StageCfg in pairs(UnlockedStage) do
    local PreConclusionIDList = StageCfg.PreConclusionIDList or {}
    local ClueIDList = StageCfg.ClueIDList or {}
    local ConclusionIDList = StageCfg.ConclusionIDList or {}
    for _, PreConclusionID in ipairs(PreConclusionIDList) do
      for _, ClueID in ipairs(ClueIDList) do
        local StartNodeID = self:GetNodeByConclusionID(PreConclusionID)
        local EndNodeID = self:GetNodeByClueID(ClueID)
        if StartNodeID and EndNodeID then
          table.insert(LineList, {
            StartNodeID = StartNodeID,
            EndNodeID = EndNodeID,
            StartDotName = 0 == StartNodeID and "Post_Dot_MainStage" or "Post_Dot_" .. StartNodeID,
            EndDotName = "Pre_Dot_" .. EndNodeID
          })
        end
      end
    end
    for _, ClueID in ipairs(ClueIDList) do
      for _, ConclusionID in ipairs(ConclusionIDList) do
        local StartNodeID = self:GetNodeByClueID(ClueID)
        local EndNodeID = self:GetNodeByConclusionID(ConclusionID)
        if StartNodeID and EndNodeID then
          table.insert(LineList, {
            StartNodeID = StartNodeID,
            EndNodeID = EndNodeID,
            StartDotName = "Post_Dot_" .. StartNodeID,
            EndDotName = "Pre_Dot_" .. EndNodeID
          })
        end
      end
    end
  end
  AddBtnNodeMap = self:RefreshAddBtn(CaseObj)
  if StageClueNodesMap then
    self:SaveOldStageClueNodes(StageClueNodesMap)
  end
  self.CurrentAddBtnList = {}
  for AddBtnID, _ in pairs(AddBtnNodeMap) do
    self.CurrentAddBtnList[#self.CurrentAddBtnList + 1] = AddBtnID
  end
  if #self.CurrentAddBtnList > 0 then
    self:SetSelectedAddBtn(self.CurrentAddBtnList[1])
    _SP.Logger.LogFormat("s_BW_CUI_CaseUI:GetCaseUIData - \232\174\190\231\189\174\231\172\172\228\184\128\228\184\170AddBtn\228\184\186\233\128\137\228\184\173: %d", self.SelectedAddBtn)
  else
    self.SelectedAddBtn = nil
  end
  return ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap
end

function s_BW_CUI_CaseUI:FillCurStageShowNodeMap(CaseObj, ShowNodeMap)
  if nil == CaseObj then
    return
  end
  for _, ClueID in pairs(CaseObj:GetStageClueNodes()) do
    local NodeID = self:GetNodeByClueID(ClueID)
    ShowNodeMap[NodeID] = NodeID
  end
  for _, ConclusionID in ipairs(CaseObj:GetConclusionListByStage()) do
    local NodeID = self:GetNodeByConclusionID(ConclusionID)
    ShowNodeMap[NodeID] = NodeID
  end
end

function s_BW_CUI_CaseUI:CreateClueNodeData(ClueDataMap, ClueID, ClueObj)
  local OnBoard = nil ~= ClueObj and ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard or false
  local NodeID = self:GetNodeByClueID(ClueID)
  if not NodeID then
    return
  end
  local NodeData = {
    ClueID = ClueID,
    NodeID = NodeID,
    bOnBoard = OnBoard,
    LinkClues = {}
  }
  ClueDataMap[NodeID] = NodeData
end

function s_BW_CUI_CaseUI:CreateConclusionNodeData(ConclusionDataMap, ConclusionID)
  local NodeID = self:GetNodeByConclusionID(ConclusionID)
  if not NodeID then
    return
  end
  if ConclusionDataMap[NodeID] then
    local NodeData = ConclusionDataMap[NodeID]
    NodeData.OldConclusionIDList[#NodeData.OldConclusionIDList + 1] = NodeData.ConclusionID
    NodeData.ConclusionID = ConclusionID
    return
  end
  local NodeData = {
    ConclusionID = ConclusionID,
    NodeID = NodeID,
    OldConclusionIDList = {}
  }
  ConclusionDataMap[NodeID] = NodeData
end

function s_BW_CUI_CaseUI:FillTable(Table, IDList)
  if not IDList then
    return
  end
  for _, ID in ipairs(IDList) do
    Table[ID] = ID
  end
end

function s_BW_CUI_CaseUI:GetNodeByClueID(ClueID)
  local row = self.ClueCfgMap[ClueID]
  if not row or not row.NodeID then
    return nil
  end
  return row.NodeID[1]
end

function s_BW_CUI_CaseUI:GetNodeByConclusionID(ConclusionID)
  if not ConclusionID or 0 == ConclusionID then
    return 0
  end
  local row = self.ConclusionCfgMap[ConclusionID]
  return row and row.NodeID or nil
end

function s_BW_CUI_CaseUI:GetChapterConfig(ChapterID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Chapter, ChapterID)
end

function s_BW_CUI_CaseUI:GetCaseUIConfig(CaseID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
end

function s_BW_CUI_CaseUI:SetCurClueDragData(ClueDragData)
  self.CurClueDragData = ClueDragData
end

function s_BW_CUI_CaseUI:GetCurClueDragData()
  return self.CurClueDragData
end

function s_BW_CUI_CaseUI:IsFirstOpen(CaseID)
  local IsFirstOpen = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.CaseBoardEnter, tostring(CaseID))
  if not IsFirstOpen then
    _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.CaseBoardEnter, tostring(CaseID), "1")
    return true
  end
  return false
end

function s_BW_CUI_CaseUI:GetCaseOpenPerform(CaseID)
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
  if not Row or not Row.InitialPerformID then
    return nil
  end
  local PerformCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CasePerform, Row.InitialPerformID)
  if not PerformCfg then
    return nil
  end
  return PerformCfg
end

function s_BW_CUI_CaseUI:GetCaseList()
  return self.CaseList
end

function s_BW_CUI_CaseUI:GetCaseTable()
  return self.CaseTable
end

function s_BW_CUI_CaseUI:GetCaseListByChapter(ChapterNum)
  return self.CaseTable[ChapterNum] or {}
end

function s_BW_CUI_CaseUI:SetCurrentCaseID(CaseID)
  self.CurrentCaseID = CaseID
end

function s_BW_CUI_CaseUI:GetCurrentCaseID()
  return self.CurrentCaseID
end

function s_BW_CUI_CaseUI:RefreshCaseList()
  self:InitCaseList()
end

function s_BW_CUI_CaseUI:SetChapterNum(ChapterNum)
  self.ChapterNum = ChapterNum
end

function s_BW_CUI_CaseUI:GetChapterNum()
  return self.ChapterNum
end

function s_BW_CUI_CaseUI:GetCurrentCaseList()
  return self:GetCaseListByChapter(self.ChapterNum)
end

function s_BW_CUI_CaseUI:OnCaseUnlock(CaseID)
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:OnCaseUnlock, CaseID = %d", CaseID)
  self:RefreshCaseList()
end

function s_BW_CUI_CaseUI:RefreshAddBtn(CaseObj)
  if not CaseObj or not self.CaseSys then
    return {}
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  if not AddButtonTable then
    _SP.Logger.LogCfgError("C_CaseConclusionAddButton", nil, nil, "s_BW_CUI_CaseUI:RefreshAddBtn - \230\156\170\230\137\190\229\136\176C_CaseConclusionAddButton\232\161\168")
    return {}
  end
  local StageClueNodes = CaseObj:GetStageClueNodes()
  local StageClueSet = {}
  local StageValidClueSet = {}
  for _, ClueID in pairs(StageClueNodes) do
    StageClueSet[ClueID] = true
    local ClueObj = CaseObj.Clues[ClueID]
    if ClueObj and ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
      StageValidClueSet[ClueID] = true
    end
  end
  local AddBtnShowMap = {}
  local AddBtnCount = 0
  for AddBtnID, AddBtnData in pairs(AddButtonTable) do
    local ClueIDList = AddBtnData.ClueIDList
    local shouldShow = false
    if ClueIDList and type(ClueIDList) == "table" then
      local bAnyClueInStage = false
      local OnBoardCount = 0
      for _, RequiredClueID in pairs(ClueIDList) do
        if StageClueSet[RequiredClueID] then
          bAnyClueInStage = true
          if StageValidClueSet[RequiredClueID] then
            OnBoardCount = OnBoardCount + 1
          end
        end
      end
      if bAnyClueInStage then
        shouldShow = OnBoardCount < #ClueIDList
      end
    end
    if shouldShow then
      AddBtnShowMap[AddBtnID] = true
    end
    AddBtnCount = AddBtnCount + 1
  end
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:RefreshAddBtn - \229\136\183\230\150\176\228\186\134 %d \228\184\170AddBtn", AddBtnCount)
  return AddBtnShowMap
end

function s_BW_CUI_CaseUI:GetCurrentAddBtnList()
  return self.CurrentAddBtnList
end

function s_BW_CUI_CaseUI:SetCurrentAddBtnList(AddBtnList)
  self.CurrentAddBtnList = AddBtnList
end

function s_BW_CUI_CaseUI:SetSelectedAddBtn(AddBtnID)
  self.SelectedAddBtn = AddBtnID
  self.SelectedAddBtnClueIDList = {}
  if AddBtnID then
    local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
    if AddButtonTable[AddBtnID] then
      local ClueIDList = AddButtonTable[AddBtnID].ClueIDList
      for _, ClueID in pairs(ClueIDList) do
        self.SelectedAddBtnClueIDList[ClueID] = ClueID
      end
    end
  end
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:SetSelectedAddBtn - \233\128\137\228\184\173AddBtn: %d", AddBtnID)
end

function s_BW_CUI_CaseUI:GetSelectedAddBtn()
  return self.SelectedAddBtn
end

function s_BW_CUI_CaseUI:ClearSelectedAddBtn()
  self.SelectedAddBtn = nil
  self.SelectedAddBtnClueIDList = {}
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:ClearSelectedAddBtn - \230\184\133\233\153\164\233\128\137\228\184\173\231\154\132AddBtn")
end

function s_BW_CUI_CaseUI:IsAddBtnShouldShow(AddBtnID)
  for _, CurrentAddBtnID in pairs(self.CurrentAddBtnList) do
    if CurrentAddBtnID == AddBtnID then
      return true
    end
  end
  return false
end

function s_BW_CUI_CaseUI:GetOnHandClueList(CaseID)
  local CaseObj = self.CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_CUI_CaseUI:GetOnHandClueList - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\230\149\176\230\141\174\239\188\140CaseID: %d", CaseID)
    return {}
  end
  local OnHandClueList = {}
  for ClueID, ClueObj in pairs(CaseObj.Clues) do
    if ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnHand then
      OnHandClueList[#OnHandClueList + 1] = ClueObj
    end
  end
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:GetOnHandClueList - \230\137\190\229\136\176 %d \228\184\170\230\156\170\230\148\190\229\136\176\231\186\191\231\180\162\231\137\136\228\184\138\231\154\132\231\186\191\231\180\162", #OnHandClueList)
  return OnHandClueList
end

function s_BW_CUI_CaseUI:IsClueRequired(ClueID)
  if not self.SelectedAddBtn then
    return false
  end
  if not self.SelectedAddBtnClueIDList[ClueID] then
    return false
  end
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    return false
  end
  return CaseObj and CaseObj:IsCluePlaceable(ClueID)
end

function s_BW_CUI_CaseUI:GetAddBtnClueStatus()
  if not self.SelectedAddBtn then
    _SP.Logger.LogWarn("s_BW_CUI_CaseUI:GetAddBtnClueStatus - \230\178\161\230\156\137\233\128\137\228\184\173\231\154\132AddBtn")
    return 0, 0
  end
  local CaseObj = self.CaseSys:GetCaseData(self.CurrentCaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_CUI_CaseUI:GetAddBtnClueStatus - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\230\149\176\230\141\174\239\188\140CaseID: %d", self.CurrentCaseID)
    return 0, 0
  end
  local PlacedCount = 0
  local TotalCount = 0
  for ClueID, _ in pairs(self.SelectedAddBtnClueIDList) do
    TotalCount = TotalCount + 1
    local ClueObj = CaseObj.Clues[ClueID]
    if ClueObj and ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
      PlacedCount = PlacedCount + 1
    end
  end
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:GetAddBtnClueStatus - AddBtn %d: \229\183\178\230\148\190\231\189\174 %d/%d \228\184\170\231\186\191\231\180\162", self.SelectedAddBtn, PlacedCount, TotalCount)
  return PlacedCount, TotalCount
end

function s_BW_CUI_CaseUI:RefreshSystemAddBtnData(CaseID)
  CaseID = CaseID or self.CurrentCaseID
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:RefreshSystemAddBtnData - \229\188\128\229\167\139\229\136\183\230\150\176\230\161\136\228\187\182 %d \231\154\132AddBtn\230\149\176\230\141\174", CaseID)
  local OldAddBtnList = {}
  for i, AddBtnID in ipairs(self.CurrentAddBtnList) do
    OldAddBtnList[i] = AddBtnID
  end
  local CurrentClueList = {}
  local CaseObj = self.CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_CUI_CaseUI:RefreshSystemAddBtnData - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\230\149\176\230\141\174\239\188\140CaseID: %d", CaseID)
    return
  end
  for ClueID, ClueObj in pairs(CaseObj.Clues) do
    if ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnHand then
      CurrentClueList[#CurrentClueList + 1] = ClueID
    end
  end
  local AddBtnNodeMap = self:RefreshAddBtn(CaseObj)
  self.CurrentAddBtnList = {}
  for AddBtnID, _ in pairs(AddBtnNodeMap) do
    self.CurrentAddBtnList[#self.CurrentAddBtnList + 1] = AddBtnID
  end
  local DisappearedAddBtns = {}
  for _, OldAddBtnID in ipairs(OldAddBtnList) do
    local bStillExists = false
    for _, NewAddBtnID in ipairs(self.CurrentAddBtnList) do
      if OldAddBtnID == NewAddBtnID then
        bStillExists = true
        break
      end
    end
    if not bStillExists then
      DisappearedAddBtns[#DisappearedAddBtns + 1] = OldAddBtnID
    end
  end
  for _, DisappearedAddBtnID in ipairs(DisappearedAddBtns) do
    _SP.Logger.LogFormat("s_BW_CUI_CaseUI:RefreshSystemAddBtnData - AddBtn %d \229\183\178\229\164\177\230\149\136", DisappearedAddBtnID)
    self.ParentSubModule.AddBtnDisappearEvent:Broadcast(DisappearedAddBtnID)
  end
  local bCurrentSelectedValid = false
  if self.SelectedAddBtn then
    for _, AddBtnID in pairs(self.CurrentAddBtnList) do
      if AddBtnID == self.SelectedAddBtn then
        bCurrentSelectedValid = true
        break
      end
    end
  end
  if not bCurrentSelectedValid then
    if #self.CurrentAddBtnList > 0 then
      self:SetSelectedAddBtn(self.CurrentAddBtnList[1])
      _SP.Logger.LogFormat("s_BW_CUI_CaseUI:RefreshSystemAddBtnData - \233\135\141\230\150\176\233\128\137\228\184\173AddBtn: %d", self.SelectedAddBtn)
    else
      self:ClearSelectedAddBtn()
      _SP.Logger.LogFormat("s_BW_CUI_CaseUI:RefreshSystemAddBtnData - \230\178\161\230\156\137\229\143\175\230\152\190\231\164\186\231\154\132AddBtn\239\188\140\230\184\133\233\153\164\233\128\137\228\184\173\231\138\182\230\128\129")
    end
  end
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:RefreshSystemAddBtnData - \229\136\183\230\150\176\229\174\140\230\136\144\239\188\140\229\189\147\229\137\141\230\152\190\231\164\186 %d \228\184\170AddBtn", #self.CurrentAddBtnList)
end

function s_BW_CUI_CaseUI:SetCurrentPerformID(PerformID)
  self.CurrentPerformID = PerformID
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:SetCurrentPerformID - \232\174\190\231\189\174\229\189\147\229\137\141\229\137\167\230\131\133ID: %s", tostring(PerformID))
end

function s_BW_CUI_CaseUI:GetCurrentPerformID()
  return self.CurrentPerformID
end

function s_BW_CUI_CaseUI:ClearCurrentPerformID()
  self.CurrentPerformID = nil
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:ClearCurrentPerformID - \230\184\133\231\169\186\229\189\147\229\137\141\229\137\167\230\131\133ID")
end

function s_BW_CUI_CaseUI:SaveOldStageClueNodes(OldStageClueNodes)
  if not OldStageClueNodes then
    return
  end
  if not self.OldStageClueNodes then
    self.OldStageClueNodes = {}
  end
  local AddedCount = 0
  for _, ClueID in pairs(OldStageClueNodes) do
    if not self.OldStageClueNodes[ClueID] then
      self.OldStageClueNodes[ClueID] = ClueID
      AddedCount = AddedCount + 1
    end
  end
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:SaveOldStageClueNodes - \230\150\176\229\162\158 %d \228\184\170\230\151\167\231\154\132\233\152\182\230\174\181\231\186\191\231\180\162\232\138\130\231\130\185\239\188\140\229\189\147\229\137\141\230\128\187\230\149\176: %d", AddedCount, self:GetOldStageClueNodesCount())
end

function s_BW_CUI_CaseUI:GetOldStageClueNodesCount()
  if not self.OldStageClueNodes then
    return 0
  end
  local count = 0
  for _ in pairs(self.OldStageClueNodes) do
    count = count + 1
  end
  return count
end

function s_BW_CUI_CaseUI:GetOldStageClueNodes()
  return self.OldStageClueNodes
end

function s_BW_CUI_CaseUI:GetNewClueNodes(NewStageClueNodes)
  local NewClueNodes = {}
  if not NewStageClueNodes then
    return NewClueNodes
  end
  for _, ClueID in pairs(NewStageClueNodes) do
    if not self.OldStageClueNodes[ClueID] then
      NewClueNodes[#NewClueNodes + 1] = ClueID
    end
  end
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:GetNewClueNodes - \230\150\176\229\162\158\231\186\191\231\180\162\232\138\130\231\130\185\230\149\176\233\135\143: %d", #NewClueNodes)
  return NewClueNodes
end

function s_BW_CUI_CaseUI:GetCaseIndex(CaseID)
  local CaseObj = self.CaseSys:GetCaseData(CaseID)
  if not CaseObj or not CaseObj.CaseUICfg then
    _SP.Logger.LogWarn("s_BW_CUI_CaseUI:GetCaseIndex - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\230\149\176\230\141\174\239\188\140CaseID = %d", CaseID or 0)
    return nil
  end
  local ChapterID = CaseObj.CaseUICfg.ChapterID
  local CaseList = self.CaseTable[ChapterID]
  if not CaseList then
    _SP.Logger.LogWarn("s_BW_CUI_CaseUI:GetCaseIndex - \230\156\170\230\137\190\229\136\176\231\171\160\232\138\130 %d \231\154\132\230\161\136\228\187\182\229\136\151\232\161\168", ChapterID or 0)
    return nil
  end
  for index, caseObj in ipairs(CaseList) do
    if caseObj.CaseID == CaseID then
      return index
    end
  end
  _SP.Logger.LogWarn("s_BW_CUI_CaseUI:GetCaseIndex - \229\156\168\231\171\160\232\138\130 %d \228\184\173\230\156\170\230\137\190\229\136\176\230\161\136\228\187\182 %d", ChapterID or 0, CaseID or 0)
  return nil
end

function s_BW_CUI_CaseUI:SetCurrentFocusedWidget(Widget)
  self.CurrentFocusedWidget = Widget
  _SP.Logger.LogFormat("s_BW_CUI_CaseUI:SetCurrentFocusedWidget - \232\174\190\231\189\174\229\189\147\229\137\141\232\129\154\231\132\166\231\154\132Widget: %s", tostring(Widget))
end

function s_BW_CUI_CaseUI:_PlayAudioCaseVideo()
  local State_Video_CaseVideo = self.ParentSubModule.SubModuleConfig.State_Video_CaseVideo
  if State_Video_CaseVideo and State_Video_CaseVideo > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(State_Video_CaseVideo)
  end
end

function s_BW_CUI_CaseUI:GetCurrentFocusedWidget()
  return self.CurrentFocusedWidget
end

function s_BW_CUI_CaseUI:GetClueCardImagePath(ClueID)
  if self.ClueCfgMap[ClueID].CardImagePath then
    return self.ClueCfgMap[ClueID].CardImagePath
  end
  return string.format(self.SubModuleConfig.ClueCardImagePath, ClueID, ClueID)
end

function s_BW_CUI_CaseUI:GetClueBoardImagePath(ClueID)
  if self.ClueCfgMap[ClueID].BoardImagePath then
    return self.ClueCfgMap[ClueID].BoardImagePath
  end
  return string.format(self.SubModuleConfig.ClueBoardImagePath, ClueID, ClueID)
end

function s_BW_CUI_CaseUI:GetClueDetailImagePath(ClueID)
  if self.ClueCfgMap[ClueID].DetailImagePath then
    return self.ClueCfgMap[ClueID].DetailImagePath
  end
  return string.format(self.SubModuleConfig.ClueDetailImagePath, ClueID, ClueID)
end

function s_BW_CUI_CaseUI:GetConclusionDetailImagePath(ConclusionID)
  if self.ConclusionCfgMap[ConclusionID].DetailImagePath then
    return self.ConclusionCfgMap[ConclusionID].DetailImagePath
  end
  return string.format(self.SubModuleConfig.ConclusionDetailImagePath, ConclusionID, ConclusionID)
end

function s_BW_CUI_CaseUI:GetConclusionBoardImagePath(ConclusionID)
  if self.ConclusionCfgMap[ConclusionID].BoardImagePath then
    return self.ConclusionCfgMap[ConclusionID].BoardImagePath
  end
  return string.format(self.SubModuleConfig.ConclusionBoardImagePath, ConclusionID, ConclusionID)
end

return s_BW_CUI_CaseUI
