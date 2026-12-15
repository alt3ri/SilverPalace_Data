local lt_CSM_WRT_TalentNode = {}
local SubModuleConfig = require("Module/CommonSubModule/SubModule_WantedPosterTalent/SMC_Common_WantedPosterTalent")

function lt_CSM_WRT_TalentNode:OnConstruct(nodeID, talentID, parentSystem)
  self.NodeID = nodeID
  self.TalentID = talentID
  self.TalentSystem = parentSystem
  local nodeCfg = self.TalentSystem:GetTalentNodeConfig(self.TalentID, self.NodeID)
  self.TalentNodeName = nodeCfg.Name
  self.TalentNodeDesc = nodeCfg.Desc
  self.TierID = nodeCfg.TierID
  self.SortID = nodeCfg.SortID
  self.BlessIDs = nodeCfg.BlessID
  self.RelicIDs = nodeCfg.RelicID
  self.GemIDs = nodeCfg.GemID
  self.IconPath = nodeCfg.Icon
  self.IconType = nodeCfg.IconType
  self.CoordX = nodeCfg.PositionX
  self.CoordY = nodeCfg.PositionY
  self.DescValue = nodeCfg.DescValue
  self.UnlockType = nodeCfg.PreType or SubModuleConfig.TalentNodeUnlockType.NodeUnlock_Or
  self.DependencyNodeID = nodeCfg.PreID or {}
  self.NextNodeID = {}
  if self.TalentSystem:GetTalentConfig(self.TalentID) ~= nil then
    self.ConsumeItemID = self.TalentSystem:GetTalentConfig(self.TalentID).ItemID
  end
  self.ConsumeItemNum = nodeCfg.NodeConsume
  if 0 == #self.DependencyNodeID then
    self.TalentSystem:SetTalentRootNode(self.TalentID, self.NodeID)
  end
  self.NodeState = self:CalcNodeState()
end

function lt_CSM_WRT_TalentNode:BuildNodeChain()
  for _, preNodeID in ipairs(self.DependencyNodeID) do
    local preNodeObj = self.TalentSystem:GetTalentNodeInstance(self.TalentID, preNodeID)
    if nil ~= preNodeObj then
      preNodeObj:AddNextNode(self.NodeID)
    end
  end
end

function lt_CSM_WRT_TalentNode:AddNextNode(nodeID)
  self.NextNodeID[nodeID] = true
end

function lt_CSM_WRT_TalentNode:GetNodeState()
  return self.NodeState
end

function lt_CSM_WRT_TalentNode:ActivateNode()
  self.NodeState = self.TalentSystem.SubModuleConfig.TalentNodeState.Activated
end

function lt_CSM_WRT_TalentNode:ResetNodeState()
  if 0 == #self.DependencyNodeID then
    self.NodeState = self.TalentSystem.SubModuleConfig.TalentNodeState.UnLock
  else
    self.NodeState = self.TalentSystem.SubModuleConfig.TalentNodeState.Lock
  end
end

function lt_CSM_WRT_TalentNode:CalcNodeState()
  local State = self.TalentSystem.SubModuleConfig.TalentNodeState
  if self.NodeState == State.Activated then
    return State.Activated
  end
  if 0 == #self.DependencyNodeID then
    return State.UnLock
  end
  local activeCount = 0
  for _, depNodeID in ipairs(self.DependencyNodeID) do
    local depNodeObj = self.TalentSystem:GetTalentNodeInstance(self.TalentID, depNodeID)
    if depNodeObj and depNodeObj:GetNodeState() == State.Activated then
      activeCount = activeCount + 1
    end
  end
  if self.UnlockType == self.TalentSystem.SubModuleConfig.TalentNodeUnlockType.NodeUnlock_Or then
    if activeCount > 0 then
      return State.UnLock
    end
  elseif self.UnlockType == self.TalentSystem.SubModuleConfig.TalentNodeUnlockType.NodeUnlock_And and activeCount == #self.DependencyNodeID then
    return State.UnLock
  end
  return State.Lock
end

function lt_CSM_WRT_TalentNode:IsRootNode()
  return 0 == #self.DependencyNodeID
end

function lt_CSM_WRT_TalentNode:OnUnInitialize()
end

return lt_CSM_WRT_TalentNode
