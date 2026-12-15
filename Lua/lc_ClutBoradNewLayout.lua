local lc_ClutBoradNewLayout = {}
local NodeStateFactory = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateFactory")
local BoardDataAssembler = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_BoardDataAssembler")

local function dbg(self)
  return self._BoardDynamic ~= nil and self._BoardDynamic:GetEnableDebug() == true
end

local function isEmptyMap(t)
  if not t then
    return true
  end
  for _ in pairs(t) do
    return false
  end
  return true
end

local CaseBoardStyle = {
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Board] = {Width = 1048},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Clue] = {Width = 352},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Conclusion] = {Width = 428},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Ending] = {Width = 428},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton] = {Width = 0},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.SavePoint] = {Width = 0},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.DeduceBtn] = {Width = 0}
}

local function ClueColumnWidth()
  local style = CaseBoardStyle[_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Clue]
  return style and style.Width or 0
end

local function asClueIdList(v)
  if nil == v then
    return {}
  end
  if type(v) == "table" then
    return v
  end
  return {v}
end

local function ResolveAddBtnStageIds(AddBtnID)
  local StageTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable) or {}
  local Ids = {}
  for _, Row in pairs(StageTbl) do
    for _, Aid in ipairs(asClueIdList(Row.AddButtonIDList)) do
      if tonumber(Aid) == AddBtnID then
        Ids[#Ids + 1] = Row.ID
        break
      end
    end
  end
  table.sort(Ids)
  return Ids
end

local RowPadding = 36
local ColumnGapWidth = 112
local ColumnGapNum = 3
local RowHeight = 344

function lc_ClutBoradNewLayout:OnConstruct(Board_ItemCreator_Panel)
  self.Board_ItemCreator_Panel = Board_ItemCreator_Panel
end

function lc_ClutBoradNewLayout:_FlushPendingItemShown(WidgetIndex)
  self._PendingItemShown = self._PendingItemShown or {}
  local pendingBp = self._PendingItemShown[WidgetIndex]
  if not pendingBp then
    return
  end
  local node = self.ClueBoardWidgetCache and self.ClueBoardWidgetCache[WidgetIndex]
  if node then
    self._PendingItemShown[WidgetIndex] = nil
    node:OnShown(pendingBp, WidgetIndex)
    return
  end
  local dotNode = self.DotToWidgetObjCache and self.DotToWidgetObjCache[WidgetIndex]
  if dotNode then
    self._PendingItemShown[WidgetIndex] = nil
    dotNode:OnDotShown(pendingBp, WidgetIndex)
  end
end

function lc_ClutBoradNewLayout:OnItemWidgetShown(_, WidgetIndex, WidgetBP)
  if self.ClueBoardWidgetCache[WidgetIndex] then
    self.ClueBoardWidgetCache[WidgetIndex]:OnShown(WidgetBP, WidgetIndex)
    local nodeState = self.ClueBoardWidgetCache[WidgetIndex]
    local board = self._BoardDynamic
    if board and board.GamepadNavigation and nodeState.NodeName then
      local nodeID
      if nodeState.NodeName == "MainStage" then
        nodeID = 0
      else
        local prefix, numStr = nodeState.NodeName:match("^(%a+)_(%d+)$")
        if prefix and numStr then
          nodeID = tonumber(numStr)
        else
          nodeID = tonumber(nodeState.NodeName)
        end
      end
      if nil ~= nodeID then
        board.GamepadNavigation:OnWidgetBPReady(nodeID, WidgetBP)
      end
    end
  elseif self.DotToWidgetObjCache[WidgetIndex] then
    self.DotToWidgetObjCache[WidgetIndex]:OnDotShown(WidgetBP, WidgetIndex)
    local board = self._BoardDynamic
    local showDot = true
    if board and board._UIAnimPendingDotIndices and board._UIAnimPendingDotIndices[WidgetIndex] then
      showDot = board._UIAnimLineDrawVisibleDotIndices and board._UIAnimLineDrawVisibleDotIndices[WidgetIndex]
    end
    if showDot then
      WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if board then
        if board._UIAnimPendingDotIndices then
          board._UIAnimPendingDotIndices[WidgetIndex] = nil
        end
        if board._UIAnimLineDrawVisibleDotIndices then
          board._UIAnimLineDrawVisibleDotIndices[WidgetIndex] = nil
        end
      end
    else
      WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif self._BendDotIndices and self._BendDotIndices[WidgetIndex] then
    local board = self._BoardDynamic
    local showBendDot = true
    local isPending = false
    local isLineDrawMarked = false
    if board and board._UIAnimPendingDotIndices and board._UIAnimPendingDotIndices[WidgetIndex] then
      isPending = true
      isLineDrawMarked = board._UIAnimLineDrawVisibleDotIndices and board._UIAnimLineDrawVisibleDotIndices[WidgetIndex]
      showBendDot = isLineDrawMarked
    end
    if showBendDot then
      WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if board then
        if board._UIAnimPendingDotIndices then
          board._UIAnimPendingDotIndices[WidgetIndex] = nil
        end
        if board._UIAnimLineDrawVisibleDotIndices then
          board._UIAnimLineDrawVisibleDotIndices[WidgetIndex] = nil
        end
      end
    else
      self._CollapsedBendDotWidgets = self._CollapsedBendDotWidgets or {}
      self._CollapsedBendDotWidgets[WidgetIndex] = WidgetBP
      WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    self._LineWidgetCache = self._LineWidgetCache or {}
    self._LineWidgetCache[WidgetIndex] = WidgetBP
    local board = self._BoardDynamic
    if board and board.OnLogicalLineWidgetShown then
      board:OnLogicalLineWidgetShown(WidgetIndex, WidgetBP)
    end
  end
end

function lc_ClutBoradNewLayout:OnItemWidgetHidden(_, WidgetIndex)
  if self.ClueBoardWidgetCache[WidgetIndex] then
    self.ClueBoardWidgetCache[WidgetIndex]:OnHidden(WidgetIndex)
  elseif self.DotToWidgetObjCache[WidgetIndex] then
    self.DotToWidgetObjCache[WidgetIndex]:OnDotHidden(WidgetIndex)
  else
    self:ClearLineWidget(WidgetIndex)
    local board = self._BoardDynamic
    if board and board.OnLogicalLineWidgetHidden then
      board:OnLogicalLineWidgetHidden(WidgetIndex)
    end
    if self._PendingItemShown and self._PendingItemShown[WidgetIndex] then
      self._PendingItemShown[WidgetIndex] = nil
    end
  end
end

function lc_ClutBoradNewLayout:OnUnInitialize()
end

function lc_ClutBoradNewLayout:GetLineWidget(WidgetIndex)
  local cache = self._LineWidgetCache
  if not cache then
    return nil
  end
  return cache[WidgetIndex]
end

function lc_ClutBoradNewLayout:ClearLineWidget(WidgetIndex)
  local cache = self._LineWidgetCache
  if not cache then
    return
  end
  local wbp = cache[WidgetIndex]
  if wbp then
    local img = wbp.Image_Line
    if img and img.SetRenderScale then
      img:SetRenderScale(UE.FVector2D(0, 1))
    end
  end
  cache[WidgetIndex] = nil
end

function lc_ClutBoradNewLayout:ClearAllLogicalItems()
  if self.OnItemShownHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnItemShownHandle)
    self.OnItemShownHandle = nil
  end
  if self.OnItemHiddenHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnItemHiddenHandle)
    self.OnItemHiddenHandle = nil
  end
  if self.Board_ItemCreator_Panel and self.Board_ItemCreator_Panel.ClearAllLogicalItems then
    self.Board_ItemCreator_Panel:ClearAllLogicalItems()
  end
  self:ClearAllLineAnchorDots()
  self:ClearBendDots()
  self.ClueBoardWidgetCache = {}
  self.ClueBoardNodeNameToIndex = {}
  self.DotToWidgetObjCache = {}
  self._LineWidgetCache = {}
  self._PendingItemShown = {}
  self._CreatedClueNodeIds = {}
  self._CreatedConclusionNodeIds = {}
  self._CreatedEndingNodeIds = {}
  self._CreatedAddBtnIds = {}
end

function lc_ClutBoradNewLayout:OnHidden()
  self:ClearAllLogicalItems()
end

function lc_ClutBoradNewLayout:InitCaseLayout(CaseID, snapshot)
  self:LoadLayoutConfig(CaseID)
  if not self._CaseLayoutCfg then
    return
  end
  self.CaseID = CaseID
  if not self.OnItemShownHandle then
    self.OnItemShownHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Board_ItemCreator_Panel.OnItemShown, self, self.OnItemWidgetShown)
    self.OnItemHiddenHandle = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.Board_ItemCreator_Panel.OnItemHidden, self, self.OnItemWidgetHidden)
  end
  self.ClueBoardWidgetCache = {}
  self.ClueBoardNodeNameToIndex = {}
  self.DotToWidgetObjCache = {}
  self._PendingItemShown = {}
  self._CreatedClueNodeIds = {}
  self._CreatedConclusionNodeIds = {}
  self._CreatedEndingNodeIds = {}
  self._CreatedAddBtnIds = {}
  self:CreateBoardNodes(self._MainStageBoard, self._ColumnStartX, self._MaxRow)
  self:CreateSavePointNodes(self._SavePointNodes, self._MainStageBoard, self._ColumnStartX, self._ColumnNodeType, self._MaxRow, self._MaxColumn)
  self:ApplySnapshotToLayout(snapshot)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] ========== \229\184\131\229\177\128\228\191\161\230\129\175\232\190\147\229\135\186\229\174\140\230\136\144 ==========")
  end
end

function lc_ClutBoradNewLayout:LoadLayoutConfig(CaseID)
  if self._LayoutCacheCaseID == CaseID and self._CaseLayoutCfg then
    return true
  end
  local CaseLayoutCfg, MainStageBoard, ClueNodes, ConclusionNodes, AddButtons, SavePointNodes, EndingNodes, BendPointNodes, MaxRow, MaxColumn = self:LoadAndClassifyLayoutConfig(CaseID)
  if not CaseLayoutCfg then
    self._CaseLayoutCfg = nil
    return false
  end
  self._LayoutCacheCaseID = CaseID
  self._CaseLayoutCfg = CaseLayoutCfg
  self._MainStageBoard = MainStageBoard
  self._ClueNodes = ClueNodes
  self._ConclusionNodes = ConclusionNodes
  self._EndingNodes = EndingNodes
  self._AddButtons = AddButtons
  self._SavePointNodes = SavePointNodes
  self._BendPointNodes = BendPointNodes
  self._MaxRow = MaxRow
  self._MaxColumn = MaxColumn
  self._ColumnStartX, self._ColumnNodeType = self:CalculateColumnStartPositions(CaseLayoutCfg, MaxColumn)
  self:_BuildLayoutNodeCfgLookups()
  self:PrintLayoutInfo(CaseID, MaxColumn, self._ColumnStartX, self._ColumnNodeType)
  return true
end

function lc_ClutBoradNewLayout:_BuildLayoutNodeCfgLookups()
  self._ClueCfgByNodeId = {}
  self._ConclusionCfgByNodeId = {}
  self._EndingCfgByNodeId = {}
  self._AddBtnCfgById = {}
  self._BendCfgByNodeId = {}
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  for _, cfg in pairs(self._ClueNodes or {}) do
    local nid = tonumber(cfg.NodeName)
    if nid then
      self._ClueCfgByNodeId[nid] = cfg
    end
  end
  for _, cfg in pairs(self._ConclusionNodes or {}) do
    local nid = tonumber(cfg.NodeName)
    if nid then
      self._ConclusionCfgByNodeId[nid] = cfg
      self._EndingCfgByNodeId[nid] = self._EndingCfgByNodeId[nid] or cfg
    end
  end
  for _, cfg in pairs(self._EndingNodes or {}) do
    local nid = tonumber(cfg.NodeName)
    if nid then
      self._EndingCfgByNodeId[nid] = cfg
      self._ConclusionCfgByNodeId[nid] = self._ConclusionCfgByNodeId[nid] or cfg
    end
  end
  for _, cfg in pairs(self._AddButtons or {}) do
    local boardNodeId = tonumber(cfg.NodeName)
    if boardNodeId then
      self._AddBtnCfgById[boardNodeId] = cfg
    end
  end
  for _, cfg in pairs(self._BendPointNodes or {}) do
    local nid = tonumber(cfg.NodeName)
    if nid then
      self._BendCfgByNodeId[nid] = cfg
    end
  end
  if self._CaseLayoutCfg then
    local bendType = eBoardNodeType.BendPoint
    local legacyBendType = eBoardNodeType.DeduceBtn
    for _, cfg in pairs(self._CaseLayoutCfg) do
      if cfg.NodeType == bendType or cfg.NodeType == legacyBendType then
        local nid = tonumber(cfg.NodeName)
        if nid and not self._BendCfgByNodeId[nid] then
          self._BendCfgByNodeId[nid] = cfg
        end
      end
    end
  end
end

function lc_ClutBoradNewLayout:_SnapshotHasNoNodes(snapshot)
  return isEmptyMap(snapshot.ClueDataMap) and isEmptyMap(snapshot.ConclusionDataMap) and isEmptyMap(snapshot.AddBtnNodeMap)
end

function lc_ClutBoradNewLayout:IsClueSlotCreated(nodeId)
  self._CreatedClueNodeIds = self._CreatedClueNodeIds or {}
  return self._CreatedClueNodeIds[nodeId] == true
end

function lc_ClutBoradNewLayout:ApplySnapshotToLayout(snapshot)
  if not self._ColumnStartX or not self._MaxRow then
    _SP.Logger.LogWarn("[CBN_ClueBoardLayout] ApplySnapshotToLayout - \232\175\183\229\133\136 LoadLayoutConfig")
    return
  end
  self._CreatedClueNodeIds = self._CreatedClueNodeIds or {}
  self._CreatedConclusionNodeIds = self._CreatedConclusionNodeIds or {}
  self._CreatedEndingNodeIds = self._CreatedEndingNodeIds or {}
  self._CreatedAddBtnIds = self._CreatedAddBtnIds or {}
  if snapshot and snapshot.DeferSlotCreation then
    return
  end
  local fullFallback = self:_SnapshotHasNoNodes(snapshot)
  if fullFallback then
    _SP.Logger.LogWarn("[CBN_ClueBoardLayout] ApplySnapshotToLayout - \229\191\171\231\133\167\228\184\137\232\161\168\231\154\134\231\169\186\230\136\150 nil\239\188\140\230\156\170\229\187\186 Clue/Conclusion/AddBtn \230\167\189\228\189\141\239\188\155" .. "\232\175\183\228\191\157\232\175\129 BoardData \229\183\178\229\176\177\231\187\170\229\185\182\231\148\177 GetSnapMaps \228\188\160\229\133\165\228\184\142\229\189\147\229\137\141\233\152\182\230\174\181\228\184\128\232\135\180\229\191\171\231\133\167\239\188\136\233\133\141\231\189\174\228\187\133\228\189\156 NodeID\226\134\146\229\135\160\228\189\149\230\159\165\230\137\190\239\188\140\228\184\141\229\134\141\229\133\168\233\135\143\229\187\186\230\167\189\239\188\137")
    return
  end
  local ClueDataMap = snapshot.ClueDataMap or {}
  local ConclusionDataMap = snapshot.ConclusionDataMap or {}
  local AddBtnNodeMap = snapshot.AddBtnNodeMap or {}
  local conclusionCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable) or {}
  local AddButtonDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton) or {}
  for nodeId, _ in pairs(ClueDataMap) do
    if not self._CreatedClueNodeIds[nodeId] then
      local cfg = self._ClueCfgByNodeId and self._ClueCfgByNodeId[nodeId]
      if cfg then
        self:CreateSingleClueNode(cfg, self._ColumnStartX, self._MaxRow)
        self._CreatedClueNodeIds[nodeId] = true
      end
    end
  end
  for nodeId, ConclusionData in pairs(ConclusionDataMap) do
    local crow = conclusionCfgMap[ConclusionData.ConclusionID]
    local fin = crow and crow.IsFinalConclusion
    local isFinal = true == fin or 1 == fin
    local bSlotCreated = self._CreatedEndingNodeIds[nodeId] or self._CreatedConclusionNodeIds[nodeId]
    if not bSlotCreated then
      if isFinal then
        local cfg = self._EndingCfgByNodeId and self._EndingCfgByNodeId[nodeId]
        if cfg then
          local _cfg = _SP.DeepCopyTable(cfg, {})
          _cfg.NodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType.Ending
          self:CreateSingleEndingNode(_cfg, self._ColumnStartX, self._MaxRow)
          self._CreatedEndingNodeIds[nodeId] = true
        else
          _SP.Logger.LogWarn("[CBN_ClueBoardLayout] IsFinalConclusion \231\187\147\232\174\186\230\156\170\230\137\190\229\136\176 NodeType=Ending \231\154\132\229\184\131\229\177\128\230\167\189 nodeId=%s ConclusionID=%d", tostring(nodeId), ConclusionData.ConclusionID)
        end
      else
        local cfg = self._ConclusionCfgByNodeId and self._ConclusionCfgByNodeId[nodeId]
        if cfg then
          self:CreateSingleConclusionNode(cfg, self._ColumnStartX, self._MaxRow)
          self._CreatedConclusionNodeIds[nodeId] = true
        else
          _SP.Logger.LogWarn("[CBN_ClueBoardLayout] \231\187\147\232\174\186\230\156\170\230\137\190\229\136\176 NodeType=Conclusion \231\154\132\229\184\131\229\177\128\230\167\189 nodeId=%s ConclusionID=%d\239\188\136\232\183\179\232\191\135\229\187\186\230\167\189\239\188\140\230\157\191\233\157\162\229\176\134\231\188\186\232\175\165\231\187\147\232\174\186\232\138\130\231\130\185\239\188\137", tostring(nodeId), ConclusionData.ConclusionID)
        end
      end
    end
  end
  for addBtnId, shouldShow in pairs(AddBtnNodeMap) do
    if shouldShow then
      local row = AddButtonDataTable[addBtnId]
      local boardNodeId = row and tonumber(row.NodeID)
      if not boardNodeId or boardNodeId <= 0 then
        _SP.Logger.LogError("[CBN_ClueBoardLayout] ApplySnapshotToLayout - C_CaseConclusionAddButton \231\188\186\229\176\145\230\156\137\230\149\136 NodeID, addBtnId=%s", tostring(addBtnId))
      elseif not self._CreatedAddBtnIds[boardNodeId] then
        local cfg = self._AddBtnCfgById and self._AddBtnCfgById[boardNodeId]
        if cfg then
          self:CreateSingleAddButtonNode(cfg, self._ColumnStartX, self._MaxRow)
          self._CreatedAddBtnIds[boardNodeId] = true
        end
      end
    end
  end
end

function lc_ClutBoradNewLayout:GetWidgetObj(WidgetName)
  if self.ClueBoardNodeNameToIndex[WidgetName] then
    return self.ClueBoardWidgetCache[self.ClueBoardNodeNameToIndex[WidgetName]]
  end
  return nil
end

function lc_ClutBoradNewLayout:RemoveBoardNodeByNodeId(nodeId)
  if not nodeId then
    return false
  end
  local wname = "Node_" .. tostring(nodeId)
  local widx = self.ClueBoardNodeNameToIndex and self.ClueBoardNodeNameToIndex[wname]
  if not widx then
    return false
  end
  local nodeObj = self.ClueBoardWidgetCache and self.ClueBoardWidgetCache[widx]
  if nodeObj then
    if nodeObj.UnbindBoardNodePresentationBinds then
      nodeObj:UnbindBoardNodePresentationBinds()
    end
    if nodeObj.ClearBoardPresentationOnWidgetShowBind then
      nodeObj:ClearBoardPresentationOnWidgetShowBind()
    end
  end
  if self.Board_ItemCreator_Panel and self.Board_ItemCreator_Panel.RemoveLogicalItem then
    self.Board_ItemCreator_Panel:RemoveLogicalItem(widx)
  end
  self.ClueBoardNodeNameToIndex[wname] = nil
  if self.ClueBoardWidgetCache then
    self.ClueBoardWidgetCache[widx] = nil
  end
  if self._PendingItemShown then
    self._PendingItemShown[widx] = nil
  end
  if self._CreatedClueNodeIds then
    self._CreatedClueNodeIds[nodeId] = nil
  end
  if self._CreatedConclusionNodeIds then
    self._CreatedConclusionNodeIds[nodeId] = nil
  end
  if self._CreatedEndingNodeIds then
    self._CreatedEndingNodeIds[nodeId] = nil
  end
  return true
end

function lc_ClutBoradNewLayout:CreateLinePreDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if not WidgetObj then
    return
  end
  if WidgetObj.PreDotIndex then
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local LeftCenterX, LeftCenterY = WidgetObj:GetLeftCenter()
  local Position = UE.FVector2D(LeftCenterX - ColumnGapWidth, LeftCenterY)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] [PreDot] \232\138\130\231\130\185: %d | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f)", WidgetObj.WidgetType or "MainStage", WidgetObj.Row, WidgetObj.Column, Position.X, Position.Y)
  end
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.RedDot - 1, Position)
  WidgetObj:SyncCreatePreDot(WidgetIndex)
  self.DotToWidgetObjCache[WidgetIndex] = WidgetObj
  self:_FlushPendingItemShown(WidgetIndex)
end

function lc_ClutBoradNewLayout:CreateLinePostDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if not WidgetObj then
    return
  end
  if WidgetObj.PostDotIndex then
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local RightCenterX, RightCenterY = WidgetObj:GetRightCenter()
  local Position = UE.FVector2D(RightCenterX, RightCenterY)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] [PostDot] \232\138\130\231\130\185: %d | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f)", WidgetObj.WidgetType or "MainStage", WidgetObj.Row, WidgetObj.Column, Position.X, Position.Y)
  end
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.RedDot - 1, Position)
  WidgetObj:SyncCreatePostDot(WidgetIndex)
  self.DotToWidgetObjCache[WidgetIndex] = WidgetObj
  self:_FlushPendingItemShown(WidgetIndex)
end

function lc_ClutBoradNewLayout:ClearAllLineAnchorDots()
  local panel = self.Board_ItemCreator_Panel
  if self.DotToWidgetObjCache then
    for idx, _ in pairs(self.DotToWidgetObjCache) do
      if panel and panel.RemoveLogicalItem then
        panel:RemoveLogicalItem(idx)
      end
    end
  end
  self.DotToWidgetObjCache = {}
end

function lc_ClutBoradNewLayout:ClearBendDots()
  if not self._BendDotIndices then
    return
  end
  local panel = self.Board_ItemCreator_Panel
  for idx, _ in pairs(self._BendDotIndices) do
    if panel and panel.RemoveLogicalItem then
      panel:RemoveLogicalItem(idx)
    end
  end
  self._BendDotIndices = {}
  self._BendDotKeyToIdx = {}
  self._CollapsedBendDotWidgets = nil
end

function lc_ClutBoradNewLayout:CreateBendDotAt(x, y, pendingDotIndices)
  if not self.Board_ItemCreator_Panel then
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  self._BendDotKeyToIdx = self._BendDotKeyToIdx or {}
  local key = string.format("%d_%d", math.floor(x + 0.5), math.floor(y + 0.5))
  if self._BendDotKeyToIdx[key] then
    return
  end
  local widx = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.RedDot - 1, UE.FVector2D(x - ColumnGapWidth * 0.5, y))
  if not widx then
    return
  end
  self._BendDotKeyToIdx[key] = widx
  self._BendDotIndices = self._BendDotIndices or {}
  self._BendDotIndices[widx] = true
  if pendingDotIndices then
    pendingDotIndices[widx] = true
  else
    local pendingBp = self._PendingItemShown and self._PendingItemShown[widx]
    if pendingBp then
      self._PendingItemShown[widx] = nil
      pendingBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function lc_ClutBoradNewLayout:RevealBendDotAtCoord(x, y)
  local board = self._BoardDynamic
  if not board then
    return
  end
  local key = string.format("%d_%d", math.floor(x + 0.5), math.floor(y + 0.5))
  local widx = self._BendDotKeyToIdx and self._BendDotKeyToIdx[key]
  if not widx then
    return
  end
  board._UIAnimLineDrawVisibleDotIndices = board._UIAnimLineDrawVisibleDotIndices or {}
  board._UIAnimLineDrawVisibleDotIndices[widx] = true
  if board._UIAnimPendingDotIndices then
    board._UIAnimPendingDotIndices[widx] = nil
  end
  local pendingShown = self._PendingItemShown
  local pendingBp = pendingShown and pendingShown[widx]
  if pendingBp then
    pendingShown[widx] = nil
    pendingBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local collapsedWidgets = self._CollapsedBendDotWidgets
  local collapsedBp = collapsedWidgets and collapsedWidgets[widx]
  if collapsedBp then
    collapsedWidgets[widx] = nil
    collapsedBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    board._UIAnimLineDrawVisibleDotIndices[widx] = nil
  end
end

function lc_ClutBoradNewLayout:RefreshLineAnchorDotsFromLineList(LineList)
  if not LineList or not self.Board_ItemCreator_Panel then
    return
  end
  local needPre = {}
  local needPost = {}
  for _, LineData in pairs(LineList) do
    local s, e = LineData.StartNodeID, LineData.EndNodeID
    if nil ~= s and nil ~= e then
      local sw = 0 == s and "MainStage" or "Node_" .. s
      local ew = 0 == e and "MainStage" or "Node_" .. e
      if self:GetWidgetObj(sw) then
        needPost[sw] = true
      end
      if self:GetWidgetObj(ew) then
        needPre[ew] = true
      end
    end
  end
  for name, _ in pairs(needPost) do
    self:CreateLinePostDot(name)
  end
  for name, _ in pairs(needPre) do
    self:CreateLinePreDot(name)
  end
end

function lc_ClutBoradNewLayout:LoadAndClassifyLayoutConfig(CaseID)
  local TableName = _SP.DataManager.DBConfig.TableType["Case_" .. CaseID]
  local CaseLayoutCfg = _SP.DataManager:GetTable(TableName)
  if not CaseLayoutCfg then
    return nil, {}, {}, {}, {}, {}, {}, {}, 0, 0
  end
  local C_ConclusionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable)
  local FinalConclusionMap = {}
  for _, v in pairs(C_ConclusionTable or {}) do
    if v.IsFinalConclusion then
      FinalConclusionMap[v.NodeID] = true
    end
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local MainStageBoard = {}
  local ClueNodes = {}
  local ConclusionNodes = {}
  local AddButtons = {}
  local SavePointNodes = {}
  local EndingNodes = {}
  local BendPointNodes = {}
  local MaxRow = 0
  local MaxColumn = 0
  for _, cfg in pairs(CaseLayoutCfg) do
    if cfg.NodeType == eBoardNodeType.Board then
      MainStageBoard[#MainStageBoard + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.Clue then
      ClueNodes[#ClueNodes + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.Conclusion then
      local NodeId = tonumber(cfg.NodeName) or 0
      if FinalConclusionMap[NodeId] then
        EndingNodes[#EndingNodes + 1] = cfg
      else
        ConclusionNodes[#ConclusionNodes + 1] = cfg
      end
    elseif cfg.NodeType == eBoardNodeType.Ending then
    elseif cfg.NodeType == eBoardNodeType.AddButton then
      AddButtons[#AddButtons + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.BendPoint or cfg.NodeType == eBoardNodeType.DeduceBtn then
      BendPointNodes[#BendPointNodes + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.SavePoint then
      SavePointNodes[#SavePointNodes + 1] = cfg
    end
    MaxRow = math.max(MaxRow, cfg.Row)
    MaxColumn = math.max(MaxColumn, cfg.Column)
  end
  return CaseLayoutCfg, MainStageBoard, ClueNodes, ConclusionNodes, AddButtons, SavePointNodes, EndingNodes, BendPointNodes, MaxRow, MaxColumn
end

function lc_ClutBoradNewLayout:CalculateColumnStartPositions(CaseLayoutCfg, MaxColumn)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local ColumnNodeType = {}
  for _, cfg in pairs(CaseLayoutCfg) do
    if not ColumnNodeType[cfg.Column] then
      ColumnNodeType[cfg.Column] = cfg.NodeType
    end
  end
  local ColumnStartX = {}
  local currentX = 0
  for col = 0, MaxColumn do
    ColumnStartX[col] = currentX
    local nodeType = ColumnNodeType[col]
    local style = nodeType and CaseBoardStyle[nodeType]
    local width = style and style.Width or 0
    if nodeType and width > 0 then
      currentX = currentX + width + ColumnGapNum * ColumnGapWidth
    end
  end
  return ColumnStartX, ColumnNodeType
end

function lc_ClutBoradNewLayout:PrintLayoutInfo(CaseID, MaxColumn, ColumnStartX, ColumnNodeType)
  if not dbg(self) then
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local _RowHeight = RowHeight + RowPadding
  _SP.Logger.LogFormat("[CBN_ClueBoardLayout] ========== \230\161\136\228\187\182\230\157\191\229\184\131\229\177\128\228\191\161\230\129\175 CaseID: %d ==========", CaseID)
  _SP.Logger.LogFormat("[CBN_ClueBoardLayout] \233\133\141\231\189\174\229\143\130\230\149\176: RowPadding=%d, ColumnGapWidth=%d, ColumnGapNum=%d", RowPadding, ColumnGapWidth, ColumnGapNum)
  _SP.Logger.LogFormat("[CBN_ClueBoardLayout] \232\161\140\233\171\152\232\174\161\231\174\151: %d (\232\138\130\231\130\185\233\171\152\229\186\166) + %d (\232\161\140\233\151\180\232\183\157) = %d", RowHeight, RowPadding, _RowHeight)
  _SP.Logger.LogFormat("[CBN_ClueBoardLayout] \229\136\151\233\133\141\231\189\174:")
  local typeNames = {
    [eBoardNodeType.Board] = "Board",
    [eBoardNodeType.Clue] = "Clue",
    [eBoardNodeType.Conclusion] = "Conclusion",
    [eBoardNodeType.Ending] = "Ending",
    [eBoardNodeType.AddButton] = "AddButton",
    [eBoardNodeType.SavePoint] = "SavePoint"
  }
  for col = 0, MaxColumn do
    if ColumnNodeType[col] then
      _SP.Logger.LogFormat("[CBN_ClueBoardLayout]   Col %d: Type=%-12s StartX=%7.1f Width=%4d", col, typeNames[ColumnNodeType[col]], ColumnStartX[col], CaseBoardStyle[ColumnNodeType[col]].Width)
    end
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardLayout] ")
end

function lc_ClutBoradNewLayout:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
  local _RowHeight = RowHeight + RowPadding
  local VerticalAlignmentFixY = 0
  if NodeCfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Top then
    VerticalAlignmentFixY = _RowHeight * -0.5
  elseif NodeCfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Bottom then
    VerticalAlignmentFixY = _RowHeight * 0.5
  end
  local baseX = ColumnStartX[NodeCfg.Column]
  if NodeCfg.NodeType == _SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton then
    baseX = baseX - ColumnGapWidth * 2 - 86.0 + ColumnGapWidth * 0.5
  elseif NodeCfg.NodeType == _SP.DataManager.DataEnumTypeConfig.BoardNodeType.DeduceBtn then
    baseX = baseX + ClueColumnWidth() + 86.0
  end
  return UE.FVector2D(baseX, _RowHeight * (NodeCfg.Row - MaxRow / 2) + VerticalAlignmentFixY)
end

function lc_ClutBoradNewLayout:GetBendPointPosition(NodeID, bendRole)
  if nil == NodeID then
    return nil
  end
  local cfg = self._BendCfgByNodeId and self._BendCfgByNodeId[NodeID]
  if not cfg then
    return nil
  end
  if not (self._ColumnStartX and self._ColumnNodeType) or not self._MaxRow then
    return nil
  end
  local colX = self._ColumnStartX[cfg.Column]
  if nil == colX then
    return nil
  end
  local nodeType = self._ColumnNodeType[cfg.Column]
  local style = nodeType and CaseBoardStyle[nodeType]
  local colWidth = style and style.Width or 0
  local _RowHeight = RowHeight + RowPadding
  local x
  if "post" == bendRole then
    x = colX - ColumnGapWidth * 0.5
  elseif "pre" == bendRole then
    x = colX + colWidth + ColumnGapWidth * 0.5
  else
    x = colX + colWidth + ColumnGapNum * ColumnGapWidth * 0.5
  end
  local alignY = 0
  if cfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Top then
    alignY = _RowHeight * -0.5
  elseif cfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Bottom then
    alignY = _RowHeight * 0.5
  end
  return UE.FVector2D(x, _RowHeight * (cfg.Row - self._MaxRow / 2) + alignY)
end

function lc_ClutBoradNewLayout:CreateBoardNodes(MainStageBoard, ColumnStartX, MaxRow)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local BoardStyle = CaseBoardStyle[eBoardNodeType.Board]
  for _, NodeCfg in pairs(MainStageBoard) do
    local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
    if dbg(self) then
      _SP.Logger.LogFormat("[CBN_ClueBoardLayout] [Board] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName or "MainStage", NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, BoardStyle.Width, RowHeight)
    end
    local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.Board - 1, Position)
    self.ClueBoardWidgetCache[WidgetIndex] = NodeStateFactory.NewNodeState(WidgetIndex, NodeCfg, Position.X, Position.Y, BoardStyle.Width, RowHeight)
    self:_FlushPendingItemShown(WidgetIndex)
    self.ClueBoardNodeNameToIndex.MainStage = WidgetIndex
    break
  end
end

function lc_ClutBoradNewLayout:CreateSingleClueNode(NodeCfg, ColumnStartX, MaxRow)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local ClueStyle = CaseBoardStyle[eBoardNodeType.Clue]
  local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] [Clue] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, ClueStyle.Width, RowHeight)
  end
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.Clue - 1, Position)
  self.ClueBoardWidgetCache[WidgetIndex] = NodeStateFactory.NewNodeState(WidgetIndex, NodeCfg, Position.X, Position.Y, ClueStyle.Width, RowHeight)
  self:_FlushPendingItemShown(WidgetIndex)
  self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
end

function lc_ClutBoradNewLayout:CreateClueNodes(ClueNodes, ColumnStartX, MaxRow)
  if #ClueNodes > 0 and dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] ")
  end
  self._CreatedClueNodeIds = self._CreatedClueNodeIds or {}
  for _, NodeCfg in pairs(ClueNodes) do
    self:CreateSingleClueNode(NodeCfg, ColumnStartX, MaxRow)
    local nid = tonumber(NodeCfg.NodeName)
    if nid then
      self._CreatedClueNodeIds[nid] = true
    end
  end
end

function lc_ClutBoradNewLayout:CreateSingleConclusionNode(NodeCfg, ColumnStartX, MaxRow)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local ConclusionStyle = CaseBoardStyle[eBoardNodeType.Conclusion]
  local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] [Conclusion] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, ConclusionStyle.Width, RowHeight)
  end
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.Conclusion - 1, Position)
  self.ClueBoardWidgetCache[WidgetIndex] = NodeStateFactory.NewNodeState(WidgetIndex, NodeCfg, Position.X, Position.Y, ConclusionStyle.Width, RowHeight)
  self:_FlushPendingItemShown(WidgetIndex)
  self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
end

function lc_ClutBoradNewLayout:CreateSingleEndingNode(NodeCfg, ColumnStartX, MaxRow)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local EndingStyle = CaseBoardStyle[eBoardNodeType.Ending]
  local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] [Ending] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, EndingStyle.Width, RowHeight)
  end
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.Ending - 1, Position)
  self.ClueBoardWidgetCache[WidgetIndex] = NodeStateFactory.NewNodeState(WidgetIndex, NodeCfg, Position.X, Position.Y, EndingStyle.Width, RowHeight)
  self:_FlushPendingItemShown(WidgetIndex)
  self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
end

function lc_ClutBoradNewLayout:CreateConclusionNodes(ConclusionNodes, ColumnStartX, MaxRow)
  if #ConclusionNodes > 0 and dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] ")
  end
  self._CreatedConclusionNodeIds = self._CreatedConclusionNodeIds or {}
  for _, NodeCfg in pairs(ConclusionNodes) do
    self:CreateSingleConclusionNode(NodeCfg, ColumnStartX, MaxRow)
    local nid = tonumber(NodeCfg.NodeName)
    if nid then
      self._CreatedConclusionNodeIds[nid] = true
    end
  end
end

function lc_ClutBoradNewLayout:CreateSingleAddButtonNode(NodeCfg, ColumnStartX, MaxRow)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local AddButtonStyle = CaseBoardStyle[eBoardNodeType.AddButton]
  local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] [AddButton] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, AddButtonStyle.Width, RowHeight)
  end
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.AddButton - 1, Position)
  self.ClueBoardWidgetCache[WidgetIndex] = NodeStateFactory.NewNodeState(WidgetIndex, NodeCfg, Position.X, Position.Y, AddButtonStyle.Width, RowHeight)
  self:_FlushPendingItemShown(WidgetIndex)
  self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
end

function lc_ClutBoradNewLayout:CreateAddButtonNodes(AddButtons, ColumnStartX, MaxRow)
  if #AddButtons > 0 and dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] ")
  end
  self._CreatedAddBtnIds = self._CreatedAddBtnIds or {}
  for _, NodeCfg in pairs(AddButtons) do
    self:CreateSingleAddButtonNode(NodeCfg, ColumnStartX, MaxRow)
    local aid = tonumber(NodeCfg.NodeName)
    if aid then
      self._CreatedAddBtnIds[aid] = true
    end
  end
end

function lc_ClutBoradNewLayout:CalculateSavePointTransform(SavePointCfg, MainStageCfg, ColumnStartX, ColumnNodeType, MaxRow, MaxColumn)
  local _RowHeight = RowHeight + RowPadding
  local posX = ColumnStartX[SavePointCfg.Column] - ColumnGapWidth
  local verticalAlignmentFixY = 0
  if MainStageCfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Top then
    verticalAlignmentFixY = _RowHeight * -0.5
  elseif MainStageCfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Bottom then
    verticalAlignmentFixY = _RowHeight * 0.5
  end
  local posY = _RowHeight * (MainStageCfg.Row - MaxRow / 2) + verticalAlignmentFixY
  local lastColumnType = ColumnNodeType[MaxColumn]
  local lastColumnWidth = CaseBoardStyle[lastColumnType] and CaseBoardStyle[lastColumnType].Width or 0
  local width = ColumnStartX[MaxColumn] + lastColumnWidth - ColumnStartX[SavePointCfg.Column] + ColumnGapWidth * 2
  local height = (MaxRow + 1) * _RowHeight
  return posX, posY, width, height
end

function lc_ClutBoradNewLayout:CreateSavePointNodes(SavePointNodes, MainStageBoard, ColumnStartX, ColumnNodeType, MaxRow, MaxColumn)
  if 0 == #SavePointNodes then
    return
  end
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] ")
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local MainStageCfg = MainStageBoard[1]
  if not MainStageCfg then
    _SP.Logger.LogWarn("[CBN_ClueBoardLayout] CreateSavePointNodes - MainStage\233\133\141\231\189\174\228\184\141\229\173\152\229\156\168\239\188\140\230\151\160\230\179\149\229\136\155\229\187\186SavePoint")
    return
  end
  for _, NodeCfg in pairs(SavePointNodes) do
    local posX, posY, width, height = self:CalculateSavePointTransform(NodeCfg, MainStageCfg, ColumnStartX, ColumnNodeType, MaxRow, MaxColumn)
    local Position = UE.FVector2D(posX, posY)
    if dbg(self) then
      _SP.Logger.LogFormat("[CBN_ClueBoardLayout] [SavePoint] \232\138\130\231\130\185: %-20s | Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Column, Position.X, Position.Y, width, height)
    end
    local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.SavePoint - 1, Position)
    self.ClueBoardWidgetCache[WidgetIndex] = NodeStateFactory.NewNodeState(WidgetIndex, NodeCfg, posX, posY, width, height)
    self:_FlushPendingItemShown(WidgetIndex)
    self.ClueBoardNodeNameToIndex["SavePoint_" .. NodeCfg.NodeName] = WidgetIndex
  end
end

function lc_ClutBoradNewLayout:ShowSavePointNode(NodeName, board)
  local WidgetObject = self:GetWidgetObj("SavePoint_" .. NodeName)
  if not WidgetObject then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] ShowSavePointNode - \230\156\170\230\137\190\229\136\176WidgetObject, NodeName: %s", NodeName)
    return
  end
  WidgetObject:ReplaceBoardPresentationOnWidgetShowBind(WidgetObject, WidgetObject.OnSavePointPresentationFromLayout, board, NodeName)
  local WidgetBP = WidgetObject.WidgetBP
  if WidgetBP then
    WidgetObject:OnSavePointPresentationFromLayout(WidgetBP, board, NodeName)
  end
end

function lc_ClutBoradNewLayout:ShowClueNode(ClueID, NodeID, bOnBoard, board)
  if not NodeID then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowClueNode - \230\156\170\230\137\190\229\136\176ClueID\229\175\185\229\186\148\231\154\132NodeID,ClueID: %d", ClueID)
    return
  end
  local WidgetObject = self:GetWidgetObj("Node_" .. NodeID)
  if not WidgetObject then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowClueNode - \230\156\170\230\137\190\229\136\176WidgetObject,NodeID: %d", NodeID)
    return
  end
  WidgetObject:ReplaceBoardPresentationOnWidgetShowBind(WidgetObject, WidgetObject.OnCluePresentationFromLayout, board, ClueID, bOnBoard, NodeID)
  local WidgetBP = WidgetObject.WidgetBP
  if WidgetBP then
    WidgetObject:OnCluePresentationFromLayout(WidgetBP, board, ClueID, bOnBoard, NodeID)
  end
end

function lc_ClutBoradNewLayout:ShowConclusionNode(ConclusionID, NodeID, board)
  if not NodeID then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowConclusionNode - \230\156\170\230\137\190\229\136\176ConclusionID\229\175\185\229\186\148\231\154\132NodeID,ConclusionID: %d", ConclusionID)
    return
  end
  local WidgetObject = self:GetWidgetObj("Node_" .. NodeID)
  if not WidgetObject then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowConclusionNode - \230\156\170\230\137\190\229\136\176WidgetObject,NodeID: %d", NodeID)
    return
  end
  WidgetObject:ReplaceBoardPresentationOnWidgetShowBind(WidgetObject, WidgetObject.OnConclusionPresentationFromLayout, board, ConclusionID, NodeID)
  local WidgetBP = WidgetObject.WidgetBP
  if WidgetBP then
    WidgetObject:OnConclusionPresentationFromLayout(WidgetBP, board, ConclusionID, NodeID)
  end
end

function lc_ClutBoradNewLayout:ShowEndingNode(ConclusionID, NodeID, board)
  if not NodeID then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowEndingNode - \230\156\170\230\137\190\229\136\176ConclusionID\229\175\185\229\186\148\231\154\132NodeID,ConclusionID: %d", ConclusionID)
    return
  end
  local WidgetObject = self:GetWidgetObj("Node_" .. NodeID)
  if not WidgetObject then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowEndingNode - \230\156\170\230\137\190\229\136\176WidgetObject,NodeID: %d", NodeID)
    return
  end
  WidgetObject:ReplaceBoardPresentationOnWidgetShowBind(WidgetObject, WidgetObject.OnEndingPresentationFromLayout, board, ConclusionID, NodeID)
  local WidgetBP = WidgetObject.WidgetBP
  if WidgetBP then
    WidgetObject:OnEndingPresentationFromLayout(WidgetBP, board, ConclusionID, NodeID)
  end
end

function lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId(addBtnId)
  local t = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = t and t[addBtnId]
  local nid = row and tonumber(row.NodeID)
  if nid and nid > 0 then
    return nid
  end
  _SP.Logger.LogError("lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId - C_CaseConclusionAddButton \231\188\186\229\176\145\230\156\137\230\149\136 NodeID, addBtnId=%s", tostring(addBtnId))
  return nil
end

function lc_ClutBoradNewLayout:RemoveAddButtonLogicalItemByAddBtnId(AddBtnID, board)
  local layoutNode = lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId(AddBtnID)
  if not layoutNode then
    if board and board.AddBtnMap then
      board.AddBtnMap[AddBtnID] = nil
    end
    return false
  end
  local key = "Node_" .. tostring(layoutNode)
  local widgetIndex = self.ClueBoardNodeNameToIndex and self.ClueBoardNodeNameToIndex[key]
  if not widgetIndex then
    if board and board.AddBtnMap then
      board.AddBtnMap[AddBtnID] = nil
    end
    return false
  end
  local panel = self.Board_ItemCreator_Panel
  if not panel or not panel.RemoveLogicalItem then
    _SP.Logger.LogWarn("[CBN_ClueBoardLayout] RemoveAddButtonLogicalItem - RemoveLogicalItem \228\184\141\229\143\175\231\148\168 addBtnId=%d", AddBtnID)
    return false
  end
  local eAdd = _SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton
  local node = self.ClueBoardWidgetCache and self.ClueBoardWidgetCache[widgetIndex]
  if not node or node.WidgetType ~= eAdd then
    if board and board.AddBtnMap then
      board.AddBtnMap[AddBtnID] = nil
    end
    return false
  end
  if node.ClearBoardPresentationOnWidgetShowBind then
    node:ClearBoardPresentationOnWidgetShowBind()
  end
  if node.UnbindBoardNodePresentationBinds then
    node:UnbindBoardNodePresentationBinds()
  end
  if node.OnHidden then
    node:OnHidden(widgetIndex)
  end
  self.ClueBoardWidgetCache[widgetIndex] = nil
  self.ClueBoardNodeNameToIndex[key] = nil
  if self._CreatedAddBtnIds then
    self._CreatedAddBtnIds[layoutNode] = nil
  end
  panel:RemoveLogicalItem(widgetIndex)
  if board and board.AddBtnMap then
    board.AddBtnMap[AddBtnID] = nil
  end
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] RemoveAddButtonLogicalItem - AddBtnId=%d layoutNode=%d idx=%s", AddBtnID, layoutNode, tostring(widgetIndex))
  end
  return true
end

function lc_ClutBoradNewLayout:InitSingleAddBtn(AddBtnID, board)
  local layoutNodeName = lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId(AddBtnID)
  if not layoutNodeName then
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] InitSingleAddBtn \230\151\160\230\179\149\232\167\163\230\158\144\229\184\131\229\177\128NodeName AddBtnID=%d", AddBtnID)
    return
  end
  local WidgetObject = self:GetWidgetObj("Node_" .. layoutNodeName)
  if not WidgetObject then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] InitSingleAddBtn - \230\156\170\230\137\190\229\136\176WidgetObject,AddBtnID=%d layoutNode=%d", AddBtnID, layoutNodeName)
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  if WidgetObject.WidgetType == eBoardNodeType.DeduceBtn then
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] InitSingleAddBtn \230\167\189\228\189\141\228\184\186DeduceBtn AddBtnID=%d layoutNode=%d -> \231\167\187\233\153\164DeduceBtn\229\134\141\229\187\186AddBtn", AddBtnID, layoutNodeName)
    self:RemoveDeduceBtnLogicalItemByDeduceBtnId(AddBtnID, board)
    WidgetObject = self:GetWidgetObj("Node_" .. layoutNodeName)
    if not WidgetObject then
      local cfg = self._AddBtnCfgById and self._AddBtnCfgById[layoutNodeName]
      if cfg then
        self:CreateSingleAddButtonNode(cfg, self._ColumnStartX, self._MaxRow)
      end
      WidgetObject = self:GetWidgetObj("Node_" .. layoutNodeName)
    end
    if not WidgetObject then
      _SP.Logger.LogError("[CBN_AddBtn_Diff] InitSingleAddBtn \231\167\187\233\153\164DeduceBtn\229\144\142\228\187\141\230\151\160WidgetObject AddBtnID=%d layoutNode=%d", AddBtnID, layoutNodeName)
      return
    end
  end
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] InitSingleAddBtn AddBtnID=%d layoutNode=%d Node\231\177\187\229\158\139=%s WBP=%s hasMethod=%s", AddBtnID, layoutNodeName, tostring(WidgetObject.WidgetType or "?"), WidgetObject.WidgetBP and "\230\156\137" or "nil", tostring(type(WidgetObject.OnAddBtnPresentationFromLayout) == "function"))
  WidgetObject:ReplaceBoardPresentationOnWidgetShowBind(WidgetObject, WidgetObject.OnAddBtnPresentationFromLayout, board, AddBtnID)
  local WidgetBP = WidgetObject.WidgetBP
  if WidgetBP then
    WidgetObject:OnAddBtnPresentationFromLayout(WidgetBP, board, AddBtnID)
  end
end

function lc_ClutBoradNewLayout:ResolveAddBtnClueNodeId(AddBtnID, ClueID)
  if not (AddBtnID and ClueID) or not self._ClueCfgByNodeId then
    return nil
  end
  local board = self._BoardDynamic
  local caseSys = board and board.CaseSys
  local caseObj = caseSys and self.CaseID and caseSys:GetCaseData(self.CaseID)
  local clueObj = caseObj and caseObj.Clues and caseObj.Clues[ClueID]
  local onBoardState = caseSys and caseSys.SubModuleConfig and caseSys.SubModuleConfig.ClueState.OnBoard
  if clueObj and clueObj.ClueState == onBoardState and clueObj.NodeID and clueObj.NodeID > 0 and self._ClueCfgByNodeId[tonumber(clueObj.NodeID)] then
    return tonumber(clueObj.NodeID)
  end
  local stageIds = ResolveAddBtnStageIds(AddBtnID)
  local nodeId, hitStageID = BoardDataAssembler.ResolveClueNodeIDByStages(self.CaseID, stageIds, ClueID)
  if nodeId and self._ClueCfgByNodeId[tonumber(nodeId)] then
    _SP.Logger.LogFormat("[CBN_AddBtn_ClueNode] AddBtnID=%d ClueID=%d -> NodeID=%d (Placement\229\145\189\228\184\173\233\152\182\230\174\181%s)", AddBtnID, ClueID, nodeId, tostring(hitStageID))
    return nodeId
  end
  local clueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  local clueRow = clueCfgMap and clueCfgMap[ClueID]
  local nodeField = clueRow and clueRow.NodeID
  local fallbackNodeId = type(nodeField) == "table" and nodeField[1] or nodeField
  if not fallbackNodeId then
    return nil
  end
  if type(nodeField) == "table" and #nodeField > 1 then
    _SP.Logger.LogWarn("[CBN_AddBtn_ClueNode] AddBtnID=%d ClueID=%d \229\164\154\232\138\130\231\130\185\231\186\191\231\180\162\231\188\186 C_CaseStageCluePlacement \232\161\140\239\188\140\229\155\158\233\128\128 NodeID[1]=%d\239\188\136\232\175\183\232\161\165\232\161\168\239\188\137", AddBtnID, ClueID, fallbackNodeId)
  end
  return tonumber(fallbackNodeId)
end

function lc_ClutBoradNewLayout:ResolveAddBtnClueColumn(AddBtnID)
  if not self._ClueCfgByNodeId then
    return nil
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = AddButtonTable and AddButtonTable[AddBtnID]
  if not row then
    return nil
  end
  for _, clueId in ipairs(asClueIdList(row.ClueIDList)) do
    clueId = tonumber(clueId)
    if clueId then
      local nodeId = self:ResolveAddBtnClueNodeId(AddBtnID, clueId)
      local cfg = nodeId and self._ClueCfgByNodeId[tonumber(nodeId)]
      if cfg then
        return cfg.Column
      end
    end
  end
  return nil
end

function lc_ClutBoradNewLayout:CalculateDeduceBtnPosition(AddBtnID)
  if not self._ColumnStartX or not self._MaxRow then
    _SP.Logger.LogFormat("[CBN_Deduce] CalculateDeduceBtnPosition \229\184\131\229\177\128\230\156\170\229\176\177\231\187\170 _ColumnStartX=%s _MaxRow=%s AddBtnID=%d", tostring(self._ColumnStartX and "\230\156\137" or "nil"), tostring(self._MaxRow and "\230\156\137" or "nil"), AddBtnID)
    return nil
  end
  local layoutNodeName = lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId(AddBtnID)
  if not layoutNodeName then
    _SP.Logger.LogFormat("[CBN_Deduce] CalculateDeduceBtnPosition \230\151\160\230\179\149\232\167\163\230\158\144\229\184\131\229\177\128NodeName AddBtnID=%d", AddBtnID)
    return nil
  end
  local cfg = self._AddBtnCfgById and self._AddBtnCfgById[layoutNodeName]
  if not cfg then
    _SP.Logger.LogFormat("[CBN_Deduce] CalculateDeduceBtnPosition \230\151\160AddBtn\229\184\131\229\177\128\233\133\141\231\189\174 AddBtnID=%d layoutNode=%d _AddBtnCfgById\233\148\174\230\149\176=%s", AddBtnID, layoutNodeName, tostring(self._AddBtnCfgById and (function()
      local n = 0
      for _ in pairs(self._AddBtnCfgById) do
        n = n + 1
      end
      return n
    end)() or "\230\151\160"))
    return nil
  end
  local AddBtnCfg = _SP.DeepCopyTable(cfg, {})
  AddBtnCfg.NodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType.DeduceBtn
  AddBtnCfg.Column = self:ResolveAddBtnClueColumn(AddBtnID) or (cfg.Column or 0) + 1
  return self:CalculateNodePosition(AddBtnCfg, self._ColumnStartX, self._MaxRow)
end

function lc_ClutBoradNewLayout:CalculateClueColumnCenterPosition(AddBtnID)
  if not self._ColumnStartX or not self._MaxRow then
    return nil
  end
  local layoutNodeName = lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId(AddBtnID)
  if not layoutNodeName then
    return nil
  end
  local cfg = self._AddBtnCfgById and self._AddBtnCfgById[layoutNodeName]
  if not cfg then
    return nil
  end
  local clueCol = self:ResolveAddBtnClueColumn(AddBtnID) or (cfg.Column or 0) + 1
  local colX = self._ColumnStartX[clueCol]
  if not colX then
    return nil
  end
  local colW = ClueColumnWidth()
  local _RowHeight = RowHeight + RowPadding
  local VerticalAlignmentFixY = 0
  if cfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Top then
    VerticalAlignmentFixY = _RowHeight * -0.5
  elseif cfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Bottom then
    VerticalAlignmentFixY = _RowHeight * 0.5
  end
  local y = _RowHeight * (cfg.Row - self._MaxRow / 2) + VerticalAlignmentFixY
  return UE.FVector2D(colX + colW * 0.5, y)
end

function lc_ClutBoradNewLayout:CreateSingleDeduceBtnNode(NodeCfg, ColumnStartX, MaxRow, DeduceBtnID)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local cfg = _SP.DeepCopyTable(NodeCfg, {})
  cfg.NodeType = eBoardNodeType.DeduceBtn
  local clueCol = DeduceBtnID and self:ResolveAddBtnClueColumn(DeduceBtnID)
  cfg.Column = clueCol or (NodeCfg.Column or 0) + 1
  local Position = self:CalculateNodePosition(cfg, ColumnStartX, MaxRow)
  if dbg(self) then
    _SP.Logger.LogFormat("[CBN_ClueBoardLayout] [DeduceBtn] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f)", NodeCfg.NodeName, cfg.Row, cfg.Column, Position.X, Position.Y)
  end
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.DeduceBtn - 1, Position)
  _SP.Logger.LogFormat("[CBN_Deduce] CreateSingleDeduceBtnNode DeduceBtn\231\171\153layoutNode=%s NodeType=%d WidgetIndex=%d pos=(%.1f,%.1f)", tostring(NodeCfg.NodeName), eBoardNodeType.DeduceBtn, WidgetIndex, Position.X, Position.Y)
  if not WidgetIndex or WidgetIndex < 0 then
    _SP.Logger.LogError("[CBN_Deduce] CreateSingleDeduceBtnNode AddLogicalItem \232\191\148\229\155\158\230\151\160\230\149\136\231\180\162\229\188\149 WidgetIndex=%s ConfigIndex=%d (ItemCreator \230\152\175\229\144\166\231\188\186\229\176\145 DeduceBtn \230\167\189\228\189\141\233\133\141\231\189\174?) layoutNode=%s", tostring(WidgetIndex), eBoardNodeType.DeduceBtn - 1, tostring(NodeCfg.NodeName))
  end
  self.ClueBoardWidgetCache[WidgetIndex] = NodeStateFactory.NewNodeState(WidgetIndex, cfg, Position.X, Position.Y, 0, RowHeight)
  self:_FlushPendingItemShown(WidgetIndex)
  self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
end

function lc_ClutBoradNewLayout:InitSingleDeduceBtn(DeduceBtnID, board)
  local layoutNodeName = lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId(DeduceBtnID)
  if not layoutNodeName then
    _SP.Logger.LogFormat("[CBN_Deduce] InitSingleDeduceBtn \230\151\160\230\179\149\232\167\163\230\158\144\229\184\131\229\177\128NodeName DeduceBtnID=%d", DeduceBtnID)
    return
  end
  local cfg = self._AddBtnCfgById and self._AddBtnCfgById[layoutNodeName]
  local existNode = self:GetWidgetObj("Node_" .. layoutNodeName)
  local existType = existNode and tostring(existNode.WidgetType or "?") or "nil"
  if not cfg then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] InitSingleDeduceBtn - \230\156\170\230\137\190\229\136\176AddBtn\229\184\131\229\177\128\233\133\141\231\189\174,DeduceBtnID=%d layoutNode=%d", DeduceBtnID, layoutNodeName)
    return
  end
  _SP.Logger.LogFormat("[CBN_Deduce] InitSingleDeduceBtn DeduceBtnID=%d layoutNode=%d \229\183\178\229\173\152\229\156\168Node\231\177\187\229\158\139=%s", DeduceBtnID, layoutNodeName, existType)
  if not existNode then
    self:CreateSingleDeduceBtnNode(cfg, self._ColumnStartX, self._MaxRow, DeduceBtnID)
  end
  self._CreatedDeduceBtnIds = self._CreatedDeduceBtnIds or {}
  self._CreatedDeduceBtnIds[layoutNodeName] = true
  local WidgetObject = self:GetWidgetObj("Node_" .. layoutNodeName)
  if not WidgetObject then
    _SP.Logger.LogError("[CBN_Deduce] InitSingleDeduceBtn \229\183\178\229\187\186\228\184\148\230\156\170\231\167\187\233\153\164\228\189\134WidgetObject\228\184\162\229\164\177 DeduceBtnID=%d layoutNode=%d", DeduceBtnID, layoutNodeName)
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  if WidgetObject.WidgetType == eBoardNodeType.AddButton then
    _SP.Logger.LogFormat("[CBN_Deduce] InitSingleDeduceBtn \230\167\189\228\189\141\228\184\186AddBtn DeduceBtnID=%d layoutNode=%d -> \231\167\187\233\153\164AddBtn\229\134\141\229\187\186DeduceBtn", DeduceBtnID, layoutNodeName)
    self:RemoveAddButtonLogicalItemByAddBtnId(DeduceBtnID, board)
    WidgetObject = self:GetWidgetObj("Node_" .. layoutNodeName)
    if not WidgetObject then
      self:CreateSingleDeduceBtnNode(cfg, self._ColumnStartX, self._MaxRow, DeduceBtnID)
      WidgetObject = self:GetWidgetObj("Node_" .. layoutNodeName)
    end
    if not WidgetObject then
      _SP.Logger.LogError("[CBN_Deduce] InitSingleDeduceBtn \231\167\187\233\153\164AddBtn\229\144\142\228\187\141\230\151\160WidgetObject DeduceBtnID=%d layoutNode=%d", DeduceBtnID, layoutNodeName)
      return
    end
  end
  local wbp = WidgetObject.WidgetBP
  local hasMethod = type(WidgetObject.OnDeduceBtnPresentationFromLayout) == "function"
  _SP.Logger.LogFormat("[CBN_Deduce] InitSingleDeduceBtn WidgetObject\231\177\187\229\158\139=%s WBP=%s \230\156\137Presentation\230\150\185\230\179\149=%s", tostring(WidgetObject.WidgetType or "?"), wbp and "\230\156\137" or "nil", tostring(hasMethod))
  if not wbp and self.ClueBoardNodeNameToIndex and self.ClueBoardNodeNameToIndex["Node_" .. layoutNodeName] then
    _SP.Logger.LogWarn("[CBN_Deduce] InitSingleDeduceBtn \232\138\130\231\130\185\229\183\178\229\187\186\228\189\134WidgetBP\228\184\186nil DeduceBtnID=%d layoutNode=%d WidgetIndex=%s cache\230\157\161\230\149\176=%s (AddLogicalItem\230\156\137\230\149\136\228\189\134\229\188\130\230\173\165\229\155\158\229\161\171\230\156\170\229\136\176?)", DeduceBtnID, layoutNodeName, tostring(self.ClueBoardNodeNameToIndex["Node_" .. layoutNodeName]), tostring(self.ClueBoardWidgetCache and self.ClueBoardWidgetCache[self.ClueBoardNodeNameToIndex["Node_" .. layoutNodeName]] and self.ClueBoardWidgetCache[self.ClueBoardNodeNameToIndex["Node_" .. layoutNodeName]].WidgetType or "?"))
  end
  if not hasMethod then
    _SP.Logger.LogError("[CBN_Deduce] InitSingleDeduceBtn \229\164\141\231\148\168\232\138\130\231\130\185\230\151\160OnDeduceBtnPresentationFromLayout DeduceBtnID=%d layoutNode=%d \231\177\187\229\158\139=%s (AddBtn\230\167\189\229\141\160\231\148\168\230\151\182\228\184\141\229\190\151\229\164\141\231\148\168,DeduceBtnMap\229\176\134\230\151\160\230\179\149\230\179\168\229\134\140)", DeduceBtnID, layoutNodeName, tostring(WidgetObject.WidgetType or "?"))
    return
  end
  WidgetObject:ReplaceBoardPresentationOnWidgetShowBind(WidgetObject, WidgetObject.OnDeduceBtnPresentationFromLayout, board, DeduceBtnID)
  local WidgetBP = WidgetObject.WidgetBP
  if WidgetBP then
    WidgetObject:OnDeduceBtnPresentationFromLayout(WidgetBP, board, DeduceBtnID)
  end
end

function lc_ClutBoradNewLayout:RemoveDeduceBtnLogicalItemByDeduceBtnId(DeduceBtnID, board)
  local layoutNode = lc_ClutBoradNewLayout.ResolveAddBtnLayoutNodeId(DeduceBtnID)
  if not layoutNode then
    if board and board.DeduceBtnMap then
      board.DeduceBtnMap[DeduceBtnID] = nil
    end
    return false
  end
  local key = "Node_" .. tostring(layoutNode)
  local widgetIndex = self.ClueBoardNodeNameToIndex and self.ClueBoardNodeNameToIndex[key]
  if not widgetIndex then
    if board and board.DeduceBtnMap then
      board.DeduceBtnMap[DeduceBtnID] = nil
    end
    return false
  end
  local panel = self.Board_ItemCreator_Panel
  if not panel or not panel.RemoveLogicalItem then
    _SP.Logger.LogWarn("[CBN_ClueBoardLayout] RemoveDeduceBtnLogicalItem - RemoveLogicalItem \228\184\141\229\143\175\231\148\168 deduceBtnId=%d", DeduceBtnID)
    return false
  end
  local eDeduce = _SP.DataManager.DataEnumTypeConfig.BoardNodeType.DeduceBtn
  local node = self.ClueBoardWidgetCache and self.ClueBoardWidgetCache[widgetIndex]
  if not node or node.WidgetType ~= eDeduce then
    if board and board.DeduceBtnMap then
      board.DeduceBtnMap[DeduceBtnID] = nil
    end
    return false
  end
  if node.ClearBoardPresentationOnWidgetShowBind then
    node:ClearBoardPresentationOnWidgetShowBind()
  end
  if node.UnbindBoardNodePresentationBinds then
    node:UnbindBoardNodePresentationBinds()
  end
  if node.OnHidden then
    node:OnHidden(widgetIndex)
  end
  self.ClueBoardWidgetCache[widgetIndex] = nil
  self.ClueBoardNodeNameToIndex[key] = nil
  if self._CreatedDeduceBtnIds then
    self._CreatedDeduceBtnIds[layoutNode] = nil
  end
  panel:RemoveLogicalItem(widgetIndex)
  if board and board.DeduceBtnMap then
    board.DeduceBtnMap[DeduceBtnID] = nil
  end
  return true
end

function lc_ClutBoradNewLayout:LoadCaseMainStageWidget(CaseID, luaobject, OnLoadCaseMainStageWidgetDelegate)
  local WidgetObject = self:GetWidgetObj("MainStage")
  if not WidgetObject then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] LoadCaseMainStageWidget - \230\156\170\230\137\190\229\136\176WidgetObject, NodeID: MainStage")
    return
  end
  WidgetObject:ReplaceBoardPresentationOnWidgetShowBind(luaobject, OnLoadCaseMainStageWidgetDelegate, CaseID)
  local WidgetBP = WidgetObject.WidgetBP
  if WidgetBP then
    OnLoadCaseMainStageWidgetDelegate(luaobject, WidgetBP, CaseID)
  end
end

return lc_ClutBoradNewLayout
