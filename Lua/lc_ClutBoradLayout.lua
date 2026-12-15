local lc_ClutBoradLayout = {}
local WidgetNodeObj = _SP.MakeClass("/Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/lc_NodeState")
local CaseBoardStyle = {
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Board] = {Width = 1048},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Clue] = {Width = 352},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Conclusion] = {Width = 428},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton] = {Width = 0},
  [_SP.DataManager.DataEnumTypeConfig.BoardNodeType.SavePoint] = {Width = 0}
}
local RowPadding = 36
local ColumnGapWidth = 112
local ColumnGapNum = 3
local RowHeight = 344

function lc_ClutBoradLayout:OnConstruct(Board_ItemCreator_Panel)
  self.Board_ItemCreator_Panel = Board_ItemCreator_Panel
end

function lc_ClutBoradLayout:OnItemWidgetShown(_, WidgetIndex, WidgetBP)
  if self.ClueBoardWidgetCache[WidgetIndex] then
    self.ClueBoardWidgetCache[WidgetIndex]:OnShown(WidgetBP, WidgetIndex)
  elseif self.DotToWidgetObjCache[WidgetIndex] then
    self.DotToWidgetObjCache[WidgetIndex]:OnDotShown(WidgetBP, WidgetIndex)
  else
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] OnItemWidgetShown \230\156\170\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132NodeState\229\175\185\232\177\161 - WidgetIndex: %d", WidgetIndex)
  end
end

function lc_ClutBoradLayout:OnItemWidgetHidden(_, WidgetIndex)
  if self.ClueBoardWidgetCache[WidgetIndex] then
    self.ClueBoardWidgetCache[WidgetIndex]:OnHidden(WidgetIndex)
  elseif self.DotToWidgetObjCache[WidgetIndex] then
    self.DotToWidgetObjCache[WidgetIndex]:OnDotHidden(WidgetIndex)
  else
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] OnItemWidgetHidden \230\156\170\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132NodeState\229\175\185\232\177\161 - WidgetIndex: %d", WidgetIndex)
  end
end

function lc_ClutBoradLayout:OnUnInitialize()
end

function lc_ClutBoradLayout:OnHidden()
  if self.OnItemShownHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnItemShownHandle)
    self.OnItemShownHandle = nil
  end
  if self.OnItemHiddenHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnItemHiddenHandle)
    self.OnItemHiddenHandle = nil
  end
end

function lc_ClutBoradLayout:InitCaseLayout(CaseID)
  local CaseLayoutCfg, MainStageBoard, ClueNodes, ConclusionNodes, AddButtons, SavePointNodes, MaxRow, MaxColumn = self:LoadAndClassifyLayoutConfig(CaseID)
  if not CaseLayoutCfg then
    return
  end
  self.CaseID = CaseID
  self.OnItemShownHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Board_ItemCreator_Panel.OnItemShown, self, self.OnItemWidgetShown)
  self.OnItemHiddenHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Board_ItemCreator_Panel.OnItemHidden, self, self.OnItemWidgetHidden)
  self.ClueBoardWidgetCache = {}
  self.ClueBoardNodeNameToIndex = {}
  self.DotToWidgetObjCache = {}
  local ColumnStartX, ColumnNodeType = self:CalculateColumnStartPositions(CaseLayoutCfg, MaxColumn)
  self:PrintLayoutInfo(CaseID, MaxColumn, ColumnStartX, ColumnNodeType)
  self:CreateBoardNodes(MainStageBoard, ColumnStartX, MaxRow)
  self:CreateClueNodes(ClueNodes, ColumnStartX, MaxRow)
  self:CreateConclusionNodes(ConclusionNodes, ColumnStartX, MaxRow)
  self:CreateAddButtonNodes(AddButtons, ColumnStartX, MaxRow)
  self:CreateSavePointNodes(SavePointNodes, MainStageBoard, ColumnStartX, ColumnNodeType, MaxRow, MaxColumn)
  _SP.Logger.LogFormat("[ClueBoardLayout] ========== \229\184\131\229\177\128\228\191\161\230\129\175\232\190\147\229\135\186\229\174\140\230\136\144 ==========")
end

function lc_ClutBoradLayout:GetWidgetObj(WidgetName)
  if self.ClueBoardNodeNameToIndex[WidgetName] then
    return self.ClueBoardWidgetCache[self.ClueBoardNodeNameToIndex[WidgetName]]
  end
  return nil
end

function lc_ClutBoradLayout:CreateLinePreDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if not WidgetObj then
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local LeftCenterX, LeftCenterY = WidgetObj:GetLeftCenter()
  local Position = UE.FVector2D(LeftCenterX - ColumnGapWidth, LeftCenterY)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] [PreDot] \232\138\130\231\130\185: %d | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f)", WidgetObj.WidgetType or "MainStage", WidgetObj.Row, WidgetObj.Column, Position.X, Position.Y)
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.RedDot - 1, Position)
  WidgetObj:SyncCreatePreDot(WidgetIndex)
  self.DotToWidgetObjCache[WidgetIndex] = WidgetObj
end

function lc_ClutBoradLayout:CreateLinePostDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if not WidgetObj then
    return
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local RightCenterX, RightCenterY = WidgetObj:GetRightCenter()
  local Position = UE.FVector2D(RightCenterX, RightCenterY)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] [PostDot] \232\138\130\231\130\185: %d | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f)", WidgetObj.WidgetType or "MainStage", WidgetObj.Row, WidgetObj.Column, Position.X, Position.Y)
  local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.RedDot - 1, Position)
  WidgetObj:SyncCreatePostDot(WidgetIndex)
  self.DotToWidgetObjCache[WidgetIndex] = WidgetObj
end

function lc_ClutBoradLayout:LoadAndClassifyLayoutConfig(CaseID)
  local TableName = _SP.DataManager.DBConfig.TableType["Case_" .. CaseID]
  local CaseLayoutCfg = _SP.DataManager:GetTable(TableName)
  if not CaseLayoutCfg then
    return nil, {}, {}, {}, {}, {}, 0, 0
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local MainStageBoard = {}
  local ClueNodes = {}
  local ConclusionNodes = {}
  local AddButtons = {}
  local SavePointNodes = {}
  local MaxRow = 0
  local MaxColumn = 0
  for _, cfg in pairs(CaseLayoutCfg) do
    if cfg.NodeType == eBoardNodeType.Board then
      MainStageBoard[#MainStageBoard + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.Clue then
      ClueNodes[#ClueNodes + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.Conclusion then
      ConclusionNodes[#ConclusionNodes + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.AddButton then
      AddButtons[#AddButtons + 1] = cfg
    elseif cfg.NodeType == eBoardNodeType.SavePoint then
      SavePointNodes[#SavePointNodes + 1] = cfg
    end
    MaxRow = math.max(MaxRow, cfg.Row)
    MaxColumn = math.max(MaxColumn, cfg.Column)
  end
  return CaseLayoutCfg, MainStageBoard, ClueNodes, ConclusionNodes, AddButtons, SavePointNodes, MaxRow, MaxColumn
end

function lc_ClutBoradLayout:CalculateColumnStartPositions(CaseLayoutCfg, MaxColumn)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local ColumnNodeType = {}
  for _, cfg in pairs(CaseLayoutCfg) do
    if not ColumnNodeType[cfg.Column] then
      ColumnNodeType[cfg.Column] = cfg.NodeType
    end
  end
  local isAddBtnCol = {}
  for col, nodeType in pairs(ColumnNodeType) do
    if nodeType == eBoardNodeType.AddButton then
      isAddBtnCol[col] = true
    end
  end
  local ColumnStartX = {}
  local displaySlotToConfigCol = {}
  local currentX = 0
  local slot = 0
  for col = 0, MaxColumn do
    if not isAddBtnCol[col] then
      ColumnStartX[col] = currentX
      local nodeType = ColumnNodeType[col]
      if nodeType and nodeType ~= eBoardNodeType.SavePoint then
        displaySlotToConfigCol[slot] = col
        slot = slot + 1
        currentX = currentX + CaseBoardStyle[nodeType].Width + ColumnGapNum * ColumnGapWidth
      end
    end
  end
  local sortedAddBtnCols = {}
  for col, _ in pairs(isAddBtnCol) do
    sortedAddBtnCols[#sortedAddBtnCols + 1] = col
  end
  table.sort(sortedAddBtnCols)
  for i, col in ipairs(sortedAddBtnCols) do
    local effectiveSlot = col - (i - 1)
    local targetConfigCol = displaySlotToConfigCol[effectiveSlot]
    ColumnStartX[col] = nil ~= targetConfigCol and ColumnStartX[targetConfigCol] or currentX
  end
  return ColumnStartX, ColumnNodeType
end

function lc_ClutBoradLayout:PrintLayoutInfo(CaseID, MaxColumn, ColumnStartX, ColumnNodeType)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local _RowHeight = RowHeight + RowPadding
  _SP.Logger.LogFormat("[ClueBoardLayout] ========== \230\161\136\228\187\182\230\157\191\229\184\131\229\177\128\228\191\161\230\129\175 CaseID: %d ==========", CaseID)
  _SP.Logger.LogFormat("[ClueBoardLayout] \233\133\141\231\189\174\229\143\130\230\149\176: RowPadding=%d, ColumnGapWidth=%d, ColumnGapNum=%d", RowPadding, ColumnGapWidth, ColumnGapNum)
  _SP.Logger.LogFormat("[ClueBoardLayout] \232\161\140\233\171\152\232\174\161\231\174\151: %d (\232\138\130\231\130\185\233\171\152\229\186\166) + %d (\232\161\140\233\151\180\232\183\157) = %d", RowHeight, RowPadding, _RowHeight)
  _SP.Logger.LogFormat("[ClueBoardLayout] \229\136\151\233\133\141\231\189\174:")
  local typeNames = {
    [eBoardNodeType.Board] = "Board",
    [eBoardNodeType.Clue] = "Clue",
    [eBoardNodeType.Conclusion] = "Conclusion",
    [eBoardNodeType.AddButton] = "AddButton",
    [eBoardNodeType.SavePoint] = "SavePoint"
  }
  for col = 0, MaxColumn do
    if ColumnNodeType[col] then
      _SP.Logger.LogFormat("[ClueBoardLayout]   Col %d: Type=%-12s StartX=%7.1f Width=%4d", col, typeNames[ColumnNodeType[col]], ColumnStartX[col], CaseBoardStyle[ColumnNodeType[col]].Width)
    end
  end
  _SP.Logger.LogFormat("[ClueBoardLayout] ")
end

function lc_ClutBoradLayout:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
  local _RowHeight = RowHeight + RowPadding
  local VerticalAlignmentFixY = 0
  if NodeCfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Top then
    VerticalAlignmentFixY = _RowHeight * -0.5
  elseif NodeCfg.Alignment == _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment.Bottom then
    VerticalAlignmentFixY = _RowHeight * 0.5
  end
  local baseX = ColumnStartX[NodeCfg.Column]
  if NodeCfg.NodeType == _SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton then
    baseX = baseX - ColumnGapNum * ColumnGapWidth * 0.5
  end
  return UE.FVector2D(baseX, _RowHeight * (NodeCfg.Row - MaxRow / 2) + VerticalAlignmentFixY)
end

function lc_ClutBoradLayout:CreateBoardNodes(MainStageBoard, ColumnStartX, MaxRow)
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local BoardStyle = CaseBoardStyle[eBoardNodeType.Board]
  for _, NodeCfg in pairs(MainStageBoard) do
    local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
    _SP.Logger.LogFormat("[ClueBoardLayout] [Board] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName or "MainStage", NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, BoardStyle.Width, RowHeight)
    local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.Board - 1, Position)
    self.ClueBoardWidgetCache[WidgetIndex] = WidgetNodeObj.New(WidgetIndex, NodeCfg, Position.X, Position.Y, BoardStyle.Width, RowHeight)
    self.ClueBoardNodeNameToIndex.MainStage = WidgetIndex
    self:CreateLinePostDot("MainStage")
    break
  end
end

function lc_ClutBoradLayout:CreateClueNodes(ClueNodes, ColumnStartX, MaxRow)
  if #ClueNodes > 0 then
    _SP.Logger.LogFormat("[ClueBoardLayout] ")
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local ClueStyle = CaseBoardStyle[eBoardNodeType.Clue]
  for _, NodeCfg in pairs(ClueNodes) do
    local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
    _SP.Logger.LogFormat("[ClueBoardLayout] [Clue] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, ClueStyle.Width, RowHeight)
    local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.Clue - 1, Position)
    self.ClueBoardWidgetCache[WidgetIndex] = WidgetNodeObj.New(WidgetIndex, NodeCfg, Position.X, Position.Y, ClueStyle.Width, RowHeight)
    self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
    self:CreateLinePostDot("Node_" .. NodeCfg.NodeName)
    self:CreateLinePreDot("Node_" .. NodeCfg.NodeName)
  end
end

function lc_ClutBoradLayout:CreateConclusionNodes(ConclusionNodes, ColumnStartX, MaxRow)
  if #ConclusionNodes > 0 then
    _SP.Logger.LogFormat("[ClueBoardLayout] ")
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local ConclusionStyle = CaseBoardStyle[eBoardNodeType.Conclusion]
  for _, NodeCfg in pairs(ConclusionNodes) do
    local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
    _SP.Logger.LogFormat("[ClueBoardLayout] [Conclusion] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, ConclusionStyle.Width, RowHeight)
    local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.Conclusion - 1, Position)
    self.ClueBoardWidgetCache[WidgetIndex] = WidgetNodeObj.New(WidgetIndex, NodeCfg, Position.X, Position.Y, ConclusionStyle.Width, RowHeight)
    self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
    self:CreateLinePostDot("Node_" .. NodeCfg.NodeName)
    self:CreateLinePreDot("Node_" .. NodeCfg.NodeName)
  end
end

function lc_ClutBoradLayout:CreateAddButtonNodes(AddButtons, ColumnStartX, MaxRow)
  if #AddButtons > 0 then
    _SP.Logger.LogFormat("[ClueBoardLayout] ")
  end
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local AddButtonStyle = CaseBoardStyle[eBoardNodeType.AddButton]
  for _, NodeCfg in pairs(AddButtons) do
    local Position = self:CalculateNodePosition(NodeCfg, ColumnStartX, MaxRow)
    _SP.Logger.LogFormat("[ClueBoardLayout] [AddButton] \232\138\130\231\130\185: %-20s | Row: %2d, Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Row, NodeCfg.Column, Position.X, Position.Y, AddButtonStyle.Width, RowHeight)
    local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.AddButton - 1, Position)
    self.ClueBoardWidgetCache[WidgetIndex] = WidgetNodeObj.New(WidgetIndex, NodeCfg, Position.X, Position.Y, AddButtonStyle.Width, RowHeight)
    self.ClueBoardNodeNameToIndex["Node_" .. NodeCfg.NodeName] = WidgetIndex
  end
end

function lc_ClutBoradLayout:CalculateSavePointTransform(SavePointCfg, MainStageCfg, ColumnStartX, ColumnNodeType, MaxRow, MaxColumn)
  local _RowHeight = RowHeight + RowPadding
  local posX = ColumnStartX[SavePointCfg.Column]
  local posY = _RowHeight * (MainStageCfg.Row - MaxRow / 2)
  local lastColumnType = ColumnNodeType[MaxColumn]
  local lastColumnWidth = CaseBoardStyle[lastColumnType] and CaseBoardStyle[lastColumnType].Width or 0
  local width = ColumnStartX[MaxColumn] + lastColumnWidth - ColumnStartX[SavePointCfg.Column]
  local height = (MaxRow + 1) * _RowHeight
  return posX, posY, width, height
end

function lc_ClutBoradLayout:CreateSavePointNodes(SavePointNodes, MainStageBoard, ColumnStartX, ColumnNodeType, MaxRow, MaxColumn)
  if 0 == #SavePointNodes then
    return
  end
  _SP.Logger.LogFormat("[ClueBoardLayout] ")
  local eBoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local MainStageCfg = MainStageBoard[1]
  if not MainStageCfg then
    _SP.Logger.LogWarn("[ClueBoardLayout] CreateSavePointNodes - MainStage\233\133\141\231\189\174\228\184\141\229\173\152\229\156\168\239\188\140\230\151\160\230\179\149\229\136\155\229\187\186SavePoint")
    return
  end
  for _, NodeCfg in pairs(SavePointNodes) do
    local posX, posY, width, height = self:CalculateSavePointTransform(NodeCfg, MainStageCfg, ColumnStartX, ColumnNodeType, MaxRow, MaxColumn)
    local Position = UE.FVector2D(posX, posY)
    _SP.Logger.LogFormat("[ClueBoardLayout] [SavePoint] \232\138\130\231\130\185: %-20s | Col: %2d | \229\157\144\230\160\135: (X: %7.1f, Y: %7.1f) | \229\176\186\229\175\184: %4dx%-4d", NodeCfg.NodeName, NodeCfg.Column, Position.X, Position.Y, width, height)
    local WidgetIndex = self.Board_ItemCreator_Panel:AddLogicalItem(eBoardNodeType.SavePoint - 1, Position)
    self.ClueBoardWidgetCache[WidgetIndex] = WidgetNodeObj.New(WidgetIndex, NodeCfg, posX, posY, width, height)
    self.ClueBoardNodeNameToIndex["SavePoint_" .. NodeCfg.NodeName] = WidgetIndex
  end
end

function lc_ClutBoradLayout:ShowClueNode(ClueID, NodeID, bOnBoard, c_clueBoardDynamic, OnClueNodeShown)
  if not NodeID then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ShowClueNode - \230\156\170\230\137\190\229\136\176ClueID\229\175\185\229\186\148\231\154\132NodeID,ClueID: %d", ClueID)
    return
  end
  local WidgetObject = self:GetWidgetObj("Node_" .. NodeID)
  if not WidgetObject then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ShowClueNode - \230\156\170\230\137\190\229\136\176WidgetObject,NodeID: %d", NodeID)
    return
  end
  local WidgetBP = WidgetObject.WidgetBP
  if not WidgetBP then
    WidgetObject:BindOnWidgetShowDelegate(c_clueBoardDynamic, OnClueNodeShown, ClueID, bOnBoard, NodeID)
    return
  end
  OnClueNodeShown(c_clueBoardDynamic, WidgetBP, ClueID, bOnBoard, NodeID)
end

function lc_ClutBoradLayout:ShowConclusionNode(ConclusionID, NodeID, c_clueBoardDynamic, OnConclusionNodeShown)
  if not NodeID then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ShowConclusionNode - \230\156\170\230\137\190\229\136\176ConclusionID\229\175\185\229\186\148\231\154\132NodeID,ConclusionID: %d", ConclusionID)
    return
  end
  local WidgetObject = self:GetWidgetObj("Node_" .. NodeID)
  if not WidgetObject then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ShowConclusionNode - \230\156\170\230\137\190\229\136\176WidgetObject,NodeID: %d", NodeID)
    return
  end
  local WidgetBP = WidgetObject.WidgetBP
  if not WidgetBP then
    WidgetObject:BindOnWidgetShowDelegate(c_clueBoardDynamic, OnConclusionNodeShown, ConclusionID, NodeID)
    return
  end
  OnConclusionNodeShown(c_clueBoardDynamic, WidgetBP, ConclusionID, NodeID)
end

function lc_ClutBoradLayout:InitSingleAddBtn(AddBtnID, c_clueBoardDynamic, OnInitSingleAddBtnDelegate)
  local WidgetObject = self:GetWidgetObj("Node_" .. AddBtnID)
  if not WidgetObject then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] InitSingleAddBtn - \230\156\170\230\137\190\229\136\176WidgetObject,NodeID: %d", AddBtnID)
    return
  end
  local WidgetBP = WidgetObject.WidgetBP
  if not WidgetBP then
    WidgetObject:BindOnWidgetShowDelegate(c_clueBoardDynamic, OnInitSingleAddBtnDelegate, AddBtnID)
    return
  end
  OnInitSingleAddBtnDelegate(c_clueBoardDynamic, WidgetBP, AddBtnID)
end

function lc_ClutBoradLayout:ShowSavePointNode(NodeName, c_clueBoardDynamic, OnShowSavePointNodeDelegate)
  local WidgetObject = self:GetWidgetObj("SavePoint_" .. NodeName)
  if not WidgetObject then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] ShowSavePointNode - \230\156\170\230\137\190\229\136\176WidgetObject, NodeName: %s", NodeName)
    return
  end
  local WidgetBP = WidgetObject.WidgetBP
  if not WidgetBP then
    WidgetObject:BindOnWidgetShowDelegate(c_clueBoardDynamic, OnShowSavePointNodeDelegate, NodeName)
    return
  end
  OnShowSavePointNodeDelegate(c_clueBoardDynamic, WidgetBP, NodeName)
end

function lc_ClutBoradLayout:LoadCaseMainStageWidget(CaseID, c_clueBoardDynamic, OnLoadCaseMainStageWidgetDelegate)
  local WidgetObject = self:GetWidgetObj("MainStage")
  if not WidgetObject then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] LoadCaseMainStageWidget - \230\156\170\230\137\190\229\136\176WidgetObject, NodeID: MainStage")
    return
  end
  local WidgetBP = WidgetObject.WidgetBP
  if not WidgetBP then
    WidgetObject:BindOnWidgetShowDelegate(c_clueBoardDynamic, OnLoadCaseMainStageWidgetDelegate, CaseID)
    return
  end
  OnLoadCaseMainStageWidgetDelegate(c_clueBoardDynamic, WidgetBP, CaseID)
end

return lc_ClutBoradLayout
