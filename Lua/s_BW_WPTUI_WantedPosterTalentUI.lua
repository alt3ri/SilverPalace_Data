local s_BW_WPTUI_WantedPosterTalentUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TalentNavDir = {
  Left = 1,
  Right = 2,
  Up = 3,
  Down = 4
}

function s_BW_WPTUI_WantedPosterTalentUI:OnConstruct(waitingList)
end

function s_BW_WPTUI_WantedPosterTalentUI:OnInitialize(waitingList)
  self.WPTalentModule = self.ParentSubModule:GetOtherSubModule("WantedPosterTalent")
  if not self.WPTalentModule then
    _SP.Logger.LogWarn("s_BW_WPTUI_WantedPosterTalentUI : WPTalentModule is nil")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_BW_WPTUI_WantedPosterTalentUI:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.TalentID = nil
  self.NodeID = nil
  self.ScaleValue = nil
  self.TalentNodeState = self.WPTalentModule.SubModuleConfig.TalentNodeState
  self.ActivatedState = self.TalentNodeState.Activated
  self.TalentNodeUnlockType = self.WPTalentModule.SubModuleConfig.TalentNodeUnlockType
  self.TalentNodeIconType = {
    Small = 1,
    Big = 2,
    Start = 3
  }
  self.TalentNodeIconWidgetName = {
    [self.TalentNodeIconType.Small] = "NodeSmall",
    [self.TalentNodeIconType.Big] = "NodeMiddle",
    [self.TalentNodeIconType.Start] = "NodeStart"
  }
  self.ScaleStep = 0.01
  self.NodeNeighborMap = {}
  self.CenterNodeID = nil
  self.TalentNavDir = TalentNavDir
  self.PanelValueX = 3200
  self.PanelValueY = 1800
  self.NodeStartValueX = 540
  self.MaxSizeIntervalCount = 4
  self.NodeValueIntervalX = self.PanelValueY / self.MaxSizeIntervalCount
  self.NodeValueIntervalY = self.PanelValueY / self.MaxSizeIntervalCount
  self.MinScaleValue = 0.625
  self.MaxScaleValue = 1
  self.TalentDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPTalentTable)
end

function s_BW_WPTUI_WantedPosterTalentUI:OnInitializeNetworkData(waitingList)
end

function s_BW_WPTUI_WantedPosterTalentUI:OnActive()
end

function s_BW_WPTUI_WantedPosterTalentUI:OnClear(waitingList)
end

function s_BW_WPTUI_WantedPosterTalentUI:OnUnInitialize()
end

function s_BW_WPTUI_WantedPosterTalentUI:SetTalentID(TalentID)
  self.TalentID = TalentID
end

function s_BW_WPTUI_WantedPosterTalentUI:GetTalentID()
  return self.TalentID
end

function s_BW_WPTUI_WantedPosterTalentUI:SetSelectNodeID(NodeID)
  self.NodeID = NodeID
  if self.NodeID then
    local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WP_TalentTree_Info")
    if LuaObject then
      LuaObject:ClickSelectNodeInfo()
    end
  end
end

function s_BW_WPTUI_WantedPosterTalentUI:GetSelectNodeID()
  return self.NodeID
end

function s_BW_WPTUI_WantedPosterTalentUI:GetScaleValue()
  return self.ScaleValue
end

function s_BW_WPTUI_WantedPosterTalentUI:SetScaleValue(ScaleValue)
  self.ScaleValue = ScaleValue
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WP_TalentTree_Main")
  LuaObject:UpdateScaleInfo(ScaleValue)
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WP_TalentTree_Info")
  LuaObject:UpdateScaleInfo(ScaleValue)
end

function s_BW_WPTUI_WantedPosterTalentUI:GetActiveNodeItemID()
  return self.TalentDataTable[self.TalentID] and self.TalentDataTable[self.TalentID].ItemID or 0
end

function s_BW_WPTUI_WantedPosterTalentUI:GetTalentTreeName()
  return self.TalentDataTable[self.TalentID] and self.TalentDataTable[self.TalentID].Name or nil
end

function s_BW_WPTUI_WantedPosterTalentUI:GetTalentDefaultScale()
  local DefaultScale = 1
  if self.TalentDataTable[self.TalentID] and self.TalentDataTable[self.TalentID].DisplayRatio then
    local NormalizedValue = self.TalentDataTable[self.TalentID].DisplayRatio / 10000
    DefaultScale = self:NormalizedToActualScale(NormalizedValue)
  end
  return DefaultScale
end

function s_BW_WPTUI_WantedPosterTalentUI:CheckUnlockNodeNeedPointState(NodeID)
  local TalentNodeInfo = self.WPTalentModule:GetTalentAllNode(self.TalentID)[NodeID]
  if not TalentNodeInfo then
    return false
  end
  local _, OwnedItemCount = self.WPTalentModule:GetTalentPointsNum(self.TalentID)
  return OwnedItemCount >= TalentNodeInfo.ConsumeItemNum
end

function s_BW_WPTUI_WantedPosterTalentUI:CalculateCoreNodePos()
  local ValueX = 0
  local ValueY = 0
  return UE.FVector2D(ValueX, ValueY)
end

function s_BW_WPTUI_WantedPosterTalentUI:CalculateCommonNodePos(PositionX, PositionY)
  local ValueX = self.NodeValueIntervalX * PositionX
  if PositionX >= 0 then
    ValueX = ValueX + self.NodeStartValueX
  else
    ValueX = ValueX - self.NodeStartValueX
  end
  local ValueY = self.NodeValueIntervalY * PositionY
  return UE.FVector2D(ValueX, ValueY)
end

function s_BW_WPTUI_WantedPosterTalentUI:ActualScaleToNormalized(ScaleValue)
  return (ScaleValue - self.MinScaleValue) / (self.MaxScaleValue - self.MinScaleValue)
end

function s_BW_WPTUI_WantedPosterTalentUI:NormalizedToActualScale(NormalizedValue)
  local ActualScale = self.MinScaleValue + (self.MaxScaleValue - self.MinScaleValue) * NormalizedValue
  return math.max(self.MinScaleValue, math.min(self.MaxScaleValue, ActualScale))
end

function s_BW_WPTUI_WantedPosterTalentUI:StepUpScale(CurrentScale)
  return math.min(CurrentScale + self.ScaleStep, self.MaxScaleValue)
end

function s_BW_WPTUI_WantedPosterTalentUI:StepDownScale(CurrentScale)
  return math.max(CurrentScale - self.ScaleStep, self.MinScaleValue)
end

function s_BW_WPTUI_WantedPosterTalentUI:CountTalentNodeStates()
  local TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  local TotalCount = 0
  local ActivatedCount = 0
  for _, NodeConfig in pairs(TalentNodeList) do
    TotalCount = TotalCount + 1
    if NodeConfig.NodeState == self.ActivatedState then
      ActivatedCount = ActivatedCount + 1
    end
  end
  return ActivatedCount, TotalCount
end

function s_BW_WPTUI_WantedPosterTalentUI:CalcNodeUnlockPreCount(TalentNodeList, NodeInfo)
  local UnlockPreCount = 0
  if NodeInfo.UnlockType == self.TalentNodeUnlockType.NodeUnlock_And then
    local DependencyNodeIDs = NodeInfo.DependencyNodeID or {}
    for _, PreNodeID in ipairs(DependencyNodeIDs) do
      local PreNodeInfo = TalentNodeList[PreNodeID]
      if PreNodeInfo and PreNodeInfo.NodeState == self.ActivatedState then
        UnlockPreCount = UnlockPreCount + 1
      end
    end
  end
  return UnlockPreCount
end

function s_BW_WPTUI_WantedPosterTalentUI:CalcLineUnlockState(FromNodeState, ToNodeState)
  local ActivatedState = self.ActivatedState
  if FromNodeState == ActivatedState and ToNodeState == ActivatedState then
    return 2
  elseif FromNodeState == ActivatedState or ToNodeState == ActivatedState then
    return 1
  end
  return 0
end

function s_BW_WPTUI_WantedPosterTalentUI:GetDefaultSelectNodeID()
  local TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  local _, OwnedItemCount = self.WPTalentModule:GetTalentPointsNum(self.TalentID)
  local Unlockable_CanAfford = {}
  local Unlockable_CannotAfford = {}
  local LockedNodes = {}
  local ActivatedNodes = {}
  local TalentNodeState = self.TalentNodeState
  for _, NodeInfo in pairs(TalentNodeList) do
    local State = NodeInfo.NodeState
    if State == TalentNodeState.UnLock then
      if OwnedItemCount >= NodeInfo.ConsumeItemNum then
        table.insert(Unlockable_CanAfford, NodeInfo)
      else
        table.insert(Unlockable_CannotAfford, NodeInfo)
      end
    elseif State == TalentNodeState.Lock then
      table.insert(LockedNodes, NodeInfo)
    elseif State == TalentNodeState.Activated then
      table.insert(ActivatedNodes, NodeInfo)
    end
  end
  local CandidateList
  if #Unlockable_CanAfford > 0 then
    CandidateList = Unlockable_CanAfford
  elseif #Unlockable_CannotAfford > 0 then
    CandidateList = Unlockable_CannotAfford
  elseif #LockedNodes > 0 then
    CandidateList = LockedNodes
  else
    CandidateList = ActivatedNodes
  end
  table.sort(CandidateList, function(A, B)
    if A.TierID ~= B.TierID then
      return A.TierID < B.TierID
    end
    if A.SortID ~= B.SortID then
      return A.SortID < B.SortID
    end
    return A.NodeID < B.NodeID
  end)
  return CandidateList[1] and CandidateList[1].NodeID or nil
end

function s_BW_WPTUI_WantedPosterTalentUI:RebuildNodeNeighborMap()
  self.NodeNeighborMap = {}
  self.CenterNodeID = nil
  local TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  local AllNodeCache = self:BuildNodeCoordCache(TalentNodeList)
  self:CalcAllNodePairRelation(AllNodeCache, TalentNodeList)
end

function s_BW_WPTUI_WantedPosterTalentUI:BuildNodeCoordCache(TalentNodeList)
  local CacheList = {}
  for NodeID, NodeInfo in pairs(TalentNodeList) do
    table.insert(CacheList, {
      ID = NodeID,
      X = NodeInfo.CoordX,
      Y = NodeInfo.CoordY
    })
    self.NodeNeighborMap[NodeID] = {
      Left = nil,
      Right = nil,
      Up = nil,
      Down = nil
    }
    if 0 == NodeInfo.CoordX and 0 == NodeInfo.CoordY then
      self.CenterNodeID = NodeID
    end
  end
  return CacheList
end

function s_BW_WPTUI_WantedPosterTalentUI:CalcAllNodePairRelation(AllNodeCache, TalentNodeList)
  local TotalCount = #AllNodeCache
  for IndexA = 1, TotalCount do
    local NodeA = AllNodeCache[IndexA]
    local NeighborA = self.NodeNeighborMap[NodeA.ID]
    for IndexB = IndexA + 1, TotalCount do
      local NodeB = AllNodeCache[IndexB]
      local NeighborB = self.NodeNeighborMap[NodeB.ID]
      if NodeA.Y == NodeB.Y then
        self:UpdateHorizontalNeighbor(TalentNodeList, NodeA, NodeB, NeighborA, NeighborB)
      end
      if NodeA.X == NodeB.X then
        self:UpdateVerticalNeighbor(TalentNodeList, NodeA, NodeB, NeighborA, NeighborB)
      end
    end
  end
end

function s_BW_WPTUI_WantedPosterTalentUI:UpdateHorizontalNeighbor(TalentNodeList, NodeA, NodeB, NeighborA, NeighborB)
  local Dist = math.abs(NodeA.X - NodeB.X)
  local AID, BID = NodeA.ID, NodeB.ID
  if NodeA.X < NodeB.X then
    if NeighborA.Right == nil or Dist < math.abs(NodeA.X - TalentNodeList[NeighborA.Right].CoordX) then
      NeighborA.Right = BID
      NeighborB.Left = AID
    end
  elseif nil == NeighborA.Left or Dist < math.abs(NodeA.X - TalentNodeList[NeighborA.Left].CoordX) then
    NeighborA.Left = BID
    NeighborB.Right = AID
  end
end

function s_BW_WPTUI_WantedPosterTalentUI:UpdateVerticalNeighbor(TalentNodeList, NodeA, NodeB, NeighborA, NeighborB)
  local Dist = math.abs(NodeA.Y - NodeB.Y)
  local AID, BID = NodeA.ID, NodeB.ID
  if NodeA.Y < NodeB.Y then
    if NeighborA.Down == nil or Dist < math.abs(NodeA.Y - TalentNodeList[NeighborA.Down].CoordY) then
      NeighborA.Down = BID
      NeighborB.Up = AID
    end
  elseif nil == NeighborA.Up or Dist < math.abs(NodeA.Y - TalentNodeList[NeighborA.Up].CoordY) then
    NeighborA.Up = BID
    NeighborB.Down = AID
  end
end

function s_BW_WPTUI_WantedPosterTalentUI:GetNavTargetNodeID(CurNodeID, NavDir)
  local TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  local CurNodeData = TalentNodeList[CurNodeID]
  if not CurNodeData then
    return nil
  end
  local CurX = CurNodeData.CoordX
  if -1 == CurX and NavDir == TalentNavDir.Right then
    return self.CenterNodeID
  elseif 1 == CurX and NavDir == TalentNavDir.Left then
    return self.CenterNodeID
  end
  if NavDir == TalentNavDir.Right then
    return self:GetHorizontalNavTargetNodeID(TalentNodeList, CurNodeData, 1)
  elseif NavDir == TalentNavDir.Left then
    return self:GetHorizontalNavTargetNodeID(TalentNodeList, CurNodeData, -1)
  end
  local NeighborInfo = self.NodeNeighborMap[CurNodeID]
  if not NeighborInfo then
    return nil
  end
  if NavDir == TalentNavDir.Up then
    return NeighborInfo.Up
  elseif NavDir == TalentNavDir.Down then
    return NeighborInfo.Down
  end
  return nil
end

function s_BW_WPTUI_WantedPosterTalentUI:GetHorizontalNavTargetNodeID(TalentNodeList, CurNodeData, DirSign)
  local BestNodeID
  local BestDeltaX = 0
  local BestDeltaY = 0
  local BestDistSq
  for NodeID, NodeInfo in pairs(TalentNodeList) do
    local DeltaX = (NodeInfo.CoordX - CurNodeData.CoordX) * DirSign
    if DeltaX > 0 then
      local DeltaY = NodeInfo.CoordY - CurNodeData.CoordY
      local DistSq = DeltaX * DeltaX + DeltaY * DeltaY
      local bBetter = false
      if nil == BestDistSq or BestDistSq > DistSq then
        bBetter = true
      elseif DistSq == BestDistSq then
        local bIsUp = DeltaY < 0
        local bBestIsUp = BestDeltaY < 0
        if bIsUp ~= bBestIsUp then
          bBetter = bIsUp
        elseif DeltaX ~= BestDeltaX then
          bBetter = BestDeltaX < DeltaX
        else
          bBetter = NodeID < BestNodeID
        end
      end
      if bBetter then
        BestNodeID = NodeID
        BestDeltaX = DeltaX
        BestDeltaY = DeltaY
        BestDistSq = DistSq
      end
    end
  end
  return BestNodeID
end

return s_BW_WPTUI_WantedPosterTalentUI
