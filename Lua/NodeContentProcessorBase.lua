local NodeContentProcessorBase = _SP.LuaClass()

function NodeContentProcessorBase:Init(ScenarioPlayer)
  self.ScenarioPlayer = ScenarioPlayer
  self.NextNodePlayOrder = 0
end

function NodeContentProcessorBase:PrepareCPPAssets()
end

function NodeContentProcessorBase:Tick(dt)
end

function NodeContentProcessorBase:PostCurrentNodeEnd()
end

function NodeContentProcessorBase:ProcessNode(nodeId)
end

function NodeContentProcessorBase:GetNodeOrder(NodeID, NodeData)
  if NodeData.FrameNumber then
    return NodeData.FrameNumber
  end
  local TraversalOrder = self:GetNodeTraversalOrder()
  return TraversalOrder[NodeID]
end

function NodeContentProcessorBase:MarkNodePlayed(NodeID, NodeData)
  if NodeData and NodeData.FrameNumber then
    return nil
  end
  self.NextNodePlayOrder = (self.NextNodePlayOrder or 0) + 1
  return self.NextNodePlayOrder
end

function NodeContentProcessorBase:GetNodeTraversalOrder()
  local NodeTable = self.ScenarioPlayer and self.ScenarioPlayer.NodeTable
  if self.NodeTraversalOrder and self.NodeTraversalOrderSource == NodeTable then
    return self.NodeTraversalOrder
  end
  local TraversalOrder = {}
  self.NodeTraversalOrder = TraversalOrder
  self.NodeTraversalOrderSource = NodeTable
  if not NodeTable then
    return TraversalOrder
  end
  local PendingNodeIDs = {}
  local NextOrder = 0
  local StartNodeID = self.ScenarioPlayer:GetStartNode()
  if StartNodeID and NodeTable[StartNodeID] then
    NextOrder = NextOrder + 1
    TraversalOrder[StartNodeID] = NextOrder
    PendingNodeIDs[#PendingNodeIDs + 1] = StartNodeID
  end
  local Head = 1
  while Head <= #PendingNodeIDs do
    local NodeID = PendingNodeIDs[Head]
    Head = Head + 1
    local NextNodes = NodeTable[NodeID].NextNodes
    if NextNodes then
      for _, NextNodeID in ipairs(NextNodes) do
        if NodeTable[NextNodeID] and not TraversalOrder[NextNodeID] then
          NextOrder = NextOrder + 1
          TraversalOrder[NextNodeID] = NextOrder
          PendingNodeIDs[#PendingNodeIDs + 1] = NextNodeID
        end
      end
    end
  end
  local RestNodeIDs = {}
  for NodeID, _ in pairs(NodeTable) do
    if not TraversalOrder[NodeID] then
      RestNodeIDs[#RestNodeIDs + 1] = NodeID
    end
  end
  table.sort(RestNodeIDs)
  for _, NodeID in ipairs(RestNodeIDs) do
    NextOrder = NextOrder + 1
    TraversalOrder[NodeID] = NextOrder
  end
  return TraversalOrder
end

function NodeContentProcessorBase:CompareActionOrder(ActionA, ActionB)
  local PlayOrderA = ActionA.PlayOrder
  local PlayOrderB = ActionB.PlayOrder
  if PlayOrderA or PlayOrderB then
    if not PlayOrderB then
      return true
    end
    if not PlayOrderA then
      return false
    end
    if PlayOrderA ~= PlayOrderB then
      return PlayOrderA < PlayOrderB
    end
  elseif ActionA.NodeOrder ~= ActionB.NodeOrder then
    return ActionA.NodeOrder < ActionB.NodeOrder
  end
  return ActionA.DelayTime < ActionB.DelayTime
end

function NodeContentProcessorBase:SortPendingActions(ActionA, ActionB)
  return self:CompareActionOrder(ActionA, ActionB)
end

return NodeContentProcessorBase
