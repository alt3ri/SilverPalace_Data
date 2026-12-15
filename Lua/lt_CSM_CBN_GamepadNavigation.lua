local M = {}
local BOARD_NODE_ID = 0
local BoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType

function M.New(dynamicCtrl)
  local self = setmetatable({}, {__index = M})
  self._DynamicCtrl = dynamicCtrl
  self._Graph = {}
  self._NodeIdToWidgetBP = {}
  self._NodeIdToNodeState = {}
  self._NodeIdToClueID = {}
  self._CurrentFocusNodeID = nil
  self._LastKnownFocusNodeID = nil
  self._PendingFocusNodeID = nil
  self._bGamepadFocusOnHandList = false
  return self
end

function M:_ParseNodeID(nodeName)
  if "MainStage" == nodeName then
    return BOARD_NODE_ID
  end
  local prefix, numStr = nodeName:match("^(%a+)_(%d+)$")
  if prefix and numStr then
    return tonumber(numStr)
  end
  local pureNum = tonumber(nodeName)
  if pureNum then
    return pureNum
  end
  return nil
end

function M:_FormatNodeName(nodeID)
  if nodeID == BOARD_NODE_ID then
    return "MainStage"
  elseif nodeID < 0 then
    return "Node_" .. tostring(-nodeID)
  else
    return "Node_" .. tostring(nodeID)
  end
end

function M:RebuildNavigationGraph()
  if self._CurrentFocusNodeID ~= nil then
    self._LastKnownFocusNodeID = self._CurrentFocusNodeID
  end
  self._Graph = {}
  self._NodeIdToWidgetBP = {}
  self._NodeIdToNodeState = {}
  self._NodeIdToClueID = {}
  self._PendingFocusNodeID = nil
  local dynamic = self._DynamicCtrl
  if not dynamic or not dynamic.LayoutMgr then
    return
  end
  local cache = dynamic.LayoutMgr.ClueBoardWidgetCache
  if not cache then
    return
  end
  local lt_CSM_CBN_BoardSnapshotApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/ClueBoardDynamic/lt_CSM_CBN_BoardSnapshotApply")
  local clueMap, conMap
  if lt_CSM_CBN_BoardSnapshotApply and lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps then
    clueMap, conMap = lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps(dynamic, dynamic.CaseID)
  end
  local dragNavNodeIds
  if dynamic.IsInDragClue and dynamic:IsInDragClue() then
    local shell = dynamic:_GetClueBoardShellLua()
    local activeID = shell and shell.GetActiveDragAddBtnID and shell:GetActiveDragAddBtnID() or nil
    local dynamicCtrl = dynamic
    if not activeID and dynamicCtrl.GetSelectedAddBtn then
      activeID = dynamicCtrl:GetSelectedAddBtn()
    end
    local dragSys = shell and shell.ParentSubModule and shell.ParentSubModule.GetSubModuleSystem and shell.ParentSubModule:GetSubModuleSystem("ClueDrag") or nil
    local placedClueIds = dragSys and dragSys.GetPlacedClueIdListByAddBtnID and dragSys:GetPlacedClueIdListByAddBtnID(activeID) or {}
    local allowedClueIds = {}
    for _, cid in ipairs(placedClueIds) do
      allowedClueIds[cid] = true
    end
    dragNavNodeIds = {}
    for nodeId, clueData in pairs(clueMap or {}) do
      if clueData and clueData.ClueID and allowedClueIds[clueData.ClueID] then
        dragNavNodeIds[nodeId] = true
      end
    end
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] RebuildNavigationGraph \230\139\150\230\139\189\230\128\129\230\148\182\231\170\132 activeID=%s \229\183\178\230\148\190\231\189\174\231\186\191\231\180\162\230\149\176=%d", tostring(activeID), #placedClueIds)
  end
  local navNodes = {}
  for _, nodeState in pairs(cache) do
    if nodeState then
      local nodeID = self:_ParseNodeID(nodeState.NodeName or "")
      if nil == nodeID or dragNavNodeIds and not dragNavNodeIds[nodeID] then
      else
        local clueData = clueMap and clueMap[nodeID]
        if clueData and clueData.ClueID then
          self._NodeIdToClueID[nodeID] = clueData.ClueID
        end
        if self:_IsNodeNavigable(nodeState, clueData) then
          navNodes[nodeID] = {
            NodeID = nodeID,
            NodeType = nodeState.WidgetType,
            Row = nodeState.Row or 0,
            Column = nodeState.Column or 0,
            PosX = nodeState.PositionX or 0,
            PosY = nodeState.PositionY or 0,
            DirectionMap = {}
          }
          self._NodeIdToWidgetBP[nodeID] = nodeState.WidgetBP
          self._NodeIdToNodeState[nodeID] = nodeState
        end
      end
    end
  end
  for nodeID, info in pairs(navNodes) do
    local curX, curY, curCol = info.PosX, info.PosY, info.Column
    local leftID, rightID, upID, downID
    for otherID, otherInfo in pairs(navNodes) do
      if otherID ~= nodeID then
        local oX, oY, oCol = otherInfo.PosX, otherInfo.PosY, otherInfo.Column
        if curX > oX and (nil == leftID or oX > navNodes[leftID].PosX or math.abs(oX - navNodes[leftID].PosX) < 0.5 and math.abs(oY - curY) < math.abs(navNodes[leftID].PosY - curY)) then
          leftID = otherID
        end
        if curX < oX and (nil == rightID or oX < navNodes[rightID].PosX or math.abs(oX - navNodes[rightID].PosX) < 0.5 and math.abs(oY - curY) < math.abs(navNodes[rightID].PosY - curY)) then
          rightID = otherID
        end
        if curY > oY then
          if oCol == curCol then
            if nil == upID or navNodes[upID].Column ~= curCol or oY > navNodes[upID].PosY then
              upID = otherID
            end
          elseif nil == upID or navNodes[upID].Column ~= curCol then
            local curDist = math.abs(oX - curX)
            local bestDist = upID and math.abs(navNodes[upID].PosX - curX) or math.huge
            if nil == upID or curDist < bestDist or math.abs(curDist - bestDist) < 0.5 and oY > navNodes[upID].PosY then
              upID = otherID
            end
          end
        end
        if curY < oY then
          if oCol == curCol then
            if nil == downID or navNodes[downID].Column ~= curCol or oY < navNodes[downID].PosY then
              downID = otherID
            end
          elseif nil == downID or navNodes[downID].Column ~= curCol then
            local curDist = math.abs(oX - curX)
            local bestDist = downID and math.abs(navNodes[downID].PosX - curX) or math.huge
            if nil == downID or curDist < bestDist or math.abs(curDist - bestDist) < 0.5 and oY < navNodes[downID].PosY then
              downID = otherID
            end
          end
        end
      end
    end
    info.DirectionMap.Left = leftID
    info.DirectionMap.Right = rightID
    info.DirectionMap.Up = upID
    info.DirectionMap.Down = downID
  end
  self._Graph = navNodes
  if self._CurrentFocusNodeID and not navNodes[self._CurrentFocusNodeID] then
    self._CurrentFocusNodeID = nil
  end
  if not self._CurrentFocusNodeID and self._LastKnownFocusNodeID and navNodes[self._LastKnownFocusNodeID] then
    self._CurrentFocusNodeID = self._LastKnownFocusNodeID
  end
end

function M:_IsNodeNavigable(nodeState, clueData)
  if nodeState.WidgetType == BoardNodeType.SavePoint then
    return false
  end
  if nodeState.WidgetType == BoardNodeType.Clue and (not clueData or not clueData.bOnBoard) then
    return false
  end
  return true
end

function M:OnNavigationInput(Direction)
  if not self._CurrentFocusNodeID then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnNavigationInput \229\189\147\229\137\141\231\132\166\231\130\185\228\184\186\231\169\186\239\188\140\232\129\154\231\132\166\229\136\176\231\172\172\228\184\128\228\184\170\229\143\175\229\175\188\232\136\170\232\138\130\231\130\185")
    self:FocusFirstNavigable()
    return
  end
  local info = self._Graph[self._CurrentFocusNodeID]
  if not info then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnNavigationInput \229\189\147\229\137\141\232\138\130\231\130\185ID=%d \230\151\160\229\175\188\232\136\170\229\155\190\230\149\176\230\141\174\239\188\140\229\191\189\231\149\165", self._CurrentFocusNodeID)
    return
  end
  local targetID = info.DirectionMap[Direction]
  if not targetID then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] \229\175\188\232\136\170\230\150\185\229\144\145=%s \229\189\147\229\137\141\232\138\130\231\130\185ID=%d Row=%d Col=%d Pos=(%.1f,%.1f) \230\151\160\231\155\174\230\160\135\232\138\130\231\130\185\239\188\136\232\190\185\231\149\140\239\188\137", Direction, self._CurrentFocusNodeID, info.Row, info.Column, info.PosX, info.PosY)
    return
  end
  local targetInfo = self._Graph[targetID]
  local targetRow = targetInfo and targetInfo.Row or "?"
  local targetCol = targetInfo and targetInfo.Column or "?"
  local targetX = targetInfo and targetInfo.PosX or "?"
  local targetY = targetInfo and targetInfo.PosY or "?"
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] \229\175\188\232\136\170\230\150\185\229\144\145=%s NodeID=%d(Row=%d,Col=%d,Pos=(%.1f,%.1f)) -> %d(Row=%s,Col=%s,Pos=(%s,%s))", Direction, self._CurrentFocusNodeID, info.Row, info.Column, info.PosX, info.PosY, targetID, targetRow, targetCol, targetX, targetY)
  self:_FocusToWidget(nil, targetID)
end

function M:FocusFirstNavigable()
  local bestID, bestY, bestX
  for nodeID, info in pairs(self._Graph) do
    if nil == bestY or bestY > info.PosY or math.abs(info.PosY - bestY) < 1 and bestX > info.PosX then
      bestID = nodeID
      bestY = info.PosY
      bestX = info.PosX
    end
  end
  if bestID then
    local info = self._Graph[bestID]
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] FocusFirstNavigable - NodeID=%d Row=%d Col=%d Pos=(%.1f,%.1f)", bestID, info and info.Row or "?", info and info.Column or "?", info and info.PosX or 0, info and info.PosY or 0)
    self:_FocusToWidget(nil, bestID)
  end
end

function M:SetFocusToNode(nodeID, bSkipCameraPan)
  local info = self._Graph[nodeID]
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] SetFocusToNode - NodeID=%d Row=%s Col=%s Pos=(%s,%s)", nodeID, info and info.Row or "?", info and info.Column or "?", info and info.PosX or "?", info and info.PosY or "?")
  self:_FocusToWidget(nil, nodeID, bSkipCameraPan)
end

function M:SetFocusToWidget(targetWidget)
  if not targetWidget then
    return
  end
  local foundID
  for nodeID, wbp in pairs(self._NodeIdToWidgetBP) do
    if wbp == targetWidget then
      foundID = nodeID
      break
    end
  end
  self:_FocusToWidget(targetWidget, foundID)
end

function M:GetCurrentFocusNodeID()
  return self._CurrentFocusNodeID
end

function M:GetGamepadFocusOnHandList()
  return self._bGamepadFocusOnHandList == true
end

function M:SetGamepadFocusOnHandList(b)
  self._bGamepadFocusOnHandList = true == b
end

function M:ClearCurrentFocus()
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] ClearCurrentFocus -> \230\184\133\231\169\186\229\189\147\229\137\141\231\132\166\231\130\185(\228\191\157\231\149\153 _LastKnownFocusNodeID=%s)", tostring(self._LastKnownFocusNodeID))
  self._CurrentFocusNodeID = nil
  self._PendingFocusNodeID = nil
end

function M:GetLastKnownFocusNodeID()
  return self._LastKnownFocusNodeID
end

function M:HasGraphNodes()
  for _ in pairs(self._Graph or {}) do
    return true
  end
  return false
end

function M:HasNode(nodeID)
  if nil == nodeID then
    return false
  end
  return nil ~= self._Graph[nodeID]
end

function M:GetCurrentFocusWidget()
  if self._CurrentFocusNodeID then
    return self._NodeIdToWidgetBP[self._CurrentFocusNodeID]
  end
  return nil
end

function M:_TryGetWidgetBP(nodeID)
  local wbp = self._NodeIdToWidgetBP[nodeID]
  if wbp and wbp:IsValid() then
    return wbp
  end
  local nodeName = self:_FormatNodeName(nodeID)
  if self._DynamicCtrl and self._DynamicCtrl.GetWidget then
    wbp = self._DynamicCtrl:GetWidget(nodeName)
    if wbp then
      self._NodeIdToWidgetBP[nodeID] = wbp
      return wbp
    end
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] _TryGetWidgetBP - NodeID=%d NodeName=%s \232\142\183\229\143\150\229\164\177\232\180\165\239\188\140\230\160\135\232\174\176\228\184\186\230\140\130\232\181\183\232\129\154\231\132\166", nodeID, nodeName)
  self._PendingFocusNodeID = nodeID
  return nil
end

function M:_FocusToWidget(targetWidget, targetNodeID, bSkipCameraPan)
  if not targetWidget and nil ~= targetNodeID then
    targetWidget = self:_TryGetWidgetBP(targetNodeID)
  end
  if not targetWidget then
    return
  end
  self._CurrentFocusNodeID = targetNodeID
  if nil ~= targetNodeID then
    self._LastKnownFocusNodeID = targetNodeID
  end
  self._bGamepadFocusOnHandList = false
  local nodeState = nil ~= targetNodeID and self._NodeIdToNodeState[targetNodeID] or nil
  local graphInfo = nil ~= targetNodeID and self._Graph[targetNodeID] or nil
  local row = graphInfo and graphInfo.Row or "?"
  local col = graphInfo and graphInfo.Column or "?"
  local px = graphInfo and graphInfo.PosX or "?"
  local py = graphInfo and graphInfo.PosY or "?"
  if nodeState then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] FocusToWidget - NodeID=%d Row=%s Col=%s Pos=(%s,%s) NodeType=%d NodeName=%s Widget=%s", targetNodeID, row, col, px, py, nodeState.WidgetType or -1, nodeState.NodeName or "?", tostring(targetWidget:GetName()))
  else
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] FocusToWidget - NodeID=%s Row=%s Col=%s Pos=(%s,%s) Widget=%s", tostring(targetNodeID), row, col, px, py, tostring(targetWidget:GetName()))
  end
  local panel = self._DynamicCtrl and self._DynamicCtrl:_GetClueBoardShellLua()
  local bIsDragClue = panel and panel.FSM and panel.StateType and panel.FSM.CurrentStateType == panel.StateType.DragClue
  local bIsUIOp = panel and panel.FSM and panel.StateType and not bIsDragClue and panel.FSM.CurrentStateType == panel.StateType.UIOp
  if bIsDragClue or bIsUIOp then
    _SP.UIManager:SwitchFocus(targetWidget)
  end
  if bIsDragClue and nodeState and nodeState.WidgetType == BoardNodeType.Clue then
    local clueID = self._NodeIdToClueID[targetNodeID]
    local dynamicCtrl = self._DynamicCtrl
    local clueBase = dynamicCtrl and dynamicCtrl.ViewModel and dynamicCtrl.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_ClueBase") or nil
    if clueID and clueBase and clueBase.OpenDragClueDetailOnFocus then
      _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] \230\139\150\230\139\189\230\128\129\232\129\154\231\132\166\231\186\191\231\180\162\232\138\130\231\130\185 -> \228\190\167\232\190\185\230\160\143\232\183\159\233\154\143\229\136\183\230\150\176 ClueID=%d NodeID=%s", clueID, tostring(targetNodeID))
      clueBase:OpenDragClueDetailOnFocus(clueID)
    end
  end
  local dynamic = self._DynamicCtrl
  if not bIsDragClue and not bSkipCameraPan then
    local focusX = nodeState and nodeState.GetFocusCenterX and nodeState:GetFocusCenterX() or px
    if type(focusX) == "number" and type(py) == "number" then
      dynamic:FocusOnContentPosition(focusX, py, false)
    else
      dynamic:FocusDragPanelOnWidgetCenter(targetWidget, false)
    end
  end
  if nodeState and nodeState.WidgetType == BoardNodeType.AddButton and nodeState.NodeName then
    local addBtnId = tonumber(nodeState.NodeName)
    if addBtnId and dynamic and dynamic._SetSelectedAddBtn then
      dynamic:_SetSelectedAddBtn(addBtnId)
      if bIsDragClue then
        local oldID = panel:GetActiveDragAddBtnID()
        if oldID ~= addBtnId then
          panel:SetActiveDragAddBtnID(addBtnId)
          if oldID then
            dynamic:PlayAddBtnNormalOutReverse(oldID)
          end
          dynamic:PlayAddBtnNormalOut(addBtnId)
        end
      end
    end
  end
end

function M:OnWidgetBPReady(nodeID, widgetBP)
  if self._PendingFocusNodeID ~= nodeID then
    return
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnWidgetBPReady - NodeID=%d \230\140\130\232\181\183\232\129\154\231\132\166\229\183\178\229\176\177\231\187\170\239\188\140\230\137\167\232\161\140\232\129\154\231\132\166", nodeID)
  self._PendingFocusNodeID = nil
  self._NodeIdToWidgetBP[nodeID] = widgetBP
  self:_FocusToWidget(widgetBP, nodeID)
end

function M:SafeDestroy()
  self._Graph = {}
  self._NodeIdToWidgetBP = {}
  self._NodeIdToNodeState = {}
  self._NodeIdToClueID = {}
  self._CurrentFocusNodeID = nil
  self._LastKnownFocusNodeID = nil
  self._PendingFocusNodeID = nil
  self._bGamepadFocusOnHandList = false
end

function M:ClearPersistentState()
  self._CurrentFocusNodeID = nil
  self._LastKnownFocusNodeID = nil
  self._PendingFocusNodeID = nil
  self._bGamepadFocusOnHandList = false
end

return M
