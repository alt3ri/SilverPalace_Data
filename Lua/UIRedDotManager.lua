local UIRedDotManager = {}

function UIRedDotManager:OnConstruct()
  self.bEnableLog = false
  self.bTableConfigInit = false
  self.DEFAULT_DYNAMIC_ID = -1
  self.DirtyRedDotIdSet = {}
  self.DirtyRedDotIdList = {}
  self.NextStyleChangeId = 0
  self.StyleChangeIdToNodeStyleMap = {}
  self.StyleChangeIdToNumberCountMap = {}
  self.PendingRemovedStyleList = {}
  self.PendingStyleEventMap = {}
  self.PendingStyleEventIdList = {}
  self.PendingNumberCountEventMap = {}
  self.PendingNumberCountEventIdList = {}
  self.PendingShadowActiveChangeNodeIdSet = {}
  self.PendingShadowActiveChangeNodeIdList = {}
  self.NodeIdIncrement = 0
  self.PendingShadowNodeUpdateMap = {}
  self.ShadowNodeActiveMap = {}
  self.NodeMap = {}
  self.ConfigIdToNodeIdMap = {}
  self.NodeEnumsBySystemFunctionType = {}
  self.UnlockFeatureNodeEnums = {}
  self.TitleTextLanguageIDByNodeStyleEnumMap = {}
  self.bHasRedDotUpdate = false
  self.RedDotNodeActiveChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RedDotNodeUpdateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RedDotNodeWidgetStyleUpdateCallBack = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RedDotNodeWidgetStyleClearCallBack = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RedDotNodeWidgetNumberCountChangeCallBack = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function UIRedDotManager:OnInitialize()
end

function UIRedDotManager:OnCoreTick()
  local FlushPass = 0
  local MaxFlushPass = self.NodeIdIncrement
  while (next(self.PendingShadowNodeUpdateMap) or next(self.DirtyRedDotIdList)) and FlushPass < MaxFlushPass do
    FlushPass = FlushPass + 1
    if next(self.PendingShadowNodeUpdateMap) then
      self.bHasRedDotUpdate = true
      local PendingShadowNodeUpdateMap = self.PendingShadowNodeUpdateMap
      self.PendingShadowNodeUpdateMap = {}
      for RedDotNodeId, _ in pairs(PendingShadowNodeUpdateMap) do
        self:_ApplyShadowNodeState(RedDotNodeId)
      end
    end
    if next(self.DirtyRedDotIdList) then
      self.bHasRedDotUpdate = true
      local DirtyRedDotIdList = self.DirtyRedDotIdList
      self.DirtyRedDotIdSet = {}
      self.DirtyRedDotIdList = {}
      for Index = 1, #DirtyRedDotIdList do
        self:_CalculateDirtyRedNodeTotalCount(DirtyRedDotIdList[Index])
      end
    end
  end
  if next(self.DirtyRedDotIdList) then
    self:RedDotLogError("UIRedDotManager:OnCoreTick propagation did not converge after %d passes", MaxFlushPass)
  end
  local PendingRemovedStyleList = self.PendingRemovedStyleList
  self.PendingRemovedStyleList = {}
  self:_DispatchPendingShadowActiveChange()
  self:_DispatchPendingNumberCountEvent()
  self:_DispatchPendingStyleEvent()
  if next(PendingRemovedStyleList) then
    local NoneStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
    for Index = 1, #PendingRemovedStyleList do
      local PendingStyle = PendingRemovedStyleList[Index]
      if PendingStyle.OldNodeStyle ~= NoneStyle then
        self:_OnRedDotNodeStyleClear(PendingStyle.StyleChangeId, PendingStyle.OldNodeStyle)
      end
      self.StyleChangeIdToNodeStyleMap[PendingStyle.StyleChangeId] = nil
      self.StyleChangeIdToNumberCountMap[PendingStyle.StyleChangeId] = nil
    end
  end
  if self.bHasRedDotUpdate then
    self.bHasRedDotUpdate = false
    self.RedDotNodeUpdateChangeDelegate:Broadcast()
  end
end

function UIRedDotManager:_QueueShadowActiveChange(RedDotNodeId)
  if self.PendingShadowActiveChangeNodeIdSet[RedDotNodeId] then
    return
  end
  self.PendingShadowActiveChangeNodeIdSet[RedDotNodeId] = true
  self.PendingShadowActiveChangeNodeIdList[#self.PendingShadowActiveChangeNodeIdList + 1] = RedDotNodeId
end

function UIRedDotManager:_DispatchPendingShadowActiveChange()
  local PendingNodeIdList = self.PendingShadowActiveChangeNodeIdList
  self.PendingShadowActiveChangeNodeIdSet = {}
  self.PendingShadowActiveChangeNodeIdList = {}
  for Index = 1, #PendingNodeIdList do
    local RedDotNode = self.NodeMap[PendingNodeIdList[Index]]
    if RedDotNode then
      if RedDotNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
        for DynamicId, DynamicInfo in pairs(RedDotNode.DynamicIdInContainer) do
          local bActive = self:_IsDynamicInfoRawActive(RedDotNode, DynamicInfo)
          self.RedDotNodeActiveChangeDelegate:Broadcast(RedDotNode.NodeEnum, DynamicId, bActive)
        end
      else
        self.RedDotNodeActiveChangeDelegate:Broadcast(RedDotNode.NodeEnum, nil, RedDotNode.bActive)
      end
    end
  end
end

function UIRedDotManager:_DispatchPendingNumberCountEvent()
  local PendingNumberCountEventMap = self.PendingNumberCountEventMap
  local PendingNumberCountEventIdList = self.PendingNumberCountEventIdList
  self.PendingNumberCountEventMap = {}
  self.PendingNumberCountEventIdList = {}
  for Index = 1, #PendingNumberCountEventIdList do
    local StyleChangeId = PendingNumberCountEventIdList[Index]
    local PendingEvent = PendingNumberCountEventMap[StyleChangeId]
    if PendingEvent and PendingEvent.OldNumberCount ~= PendingEvent.NumberCount then
      self.RedDotNodeWidgetNumberCountChangeCallBack:Broadcast(StyleChangeId, PendingEvent.OldNumberCount, PendingEvent.NumberCount)
    end
  end
end

function UIRedDotManager:_DispatchPendingStyleEvent()
  local PendingStyleEventMap = self.PendingStyleEventMap
  local PendingStyleEventIdList = self.PendingStyleEventIdList
  self.PendingStyleEventMap = {}
  self.PendingStyleEventIdList = {}
  local NoneStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
  for Index = 1, #PendingStyleEventIdList do
    local StyleChangeId = PendingStyleEventIdList[Index]
    local PendingEvent = PendingStyleEventMap[StyleChangeId]
    if PendingEvent and PendingEvent.OldNodeStyle ~= PendingEvent.NodeStyle then
      if PendingEvent.NodeStyle == NoneStyle then
        self:_OnRedDotNodeStyleClear(StyleChangeId, PendingEvent.OldNodeStyle)
      else
        self:_OnRedDotNodeStyleUpdate(StyleChangeId, PendingEvent.OldNodeStyle, PendingEvent.NodeStyle)
      end
    end
  end
end

function UIRedDotManager:_ApplyShadowNodeState(RedDotNodeId)
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if not RedDotNode then
    return
  end
  local ProjectionCount = 0
  local ProjectionStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
  for SourceNodeId, _ in pairs(self.ShadowNodeActiveMap[RedDotNodeId] or {}) do
    local SourceNode = self.NodeMap[SourceNodeId]
    if SourceNode and SourceNode.bActive then
      ProjectionCount = ProjectionCount + 1
      ProjectionStyle = ProjectionStyle | SourceNode.CurrentNodeStyle
    end
  end
  ProjectionStyle = ProjectionStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None and ProjectionStyle or ProjectionStyle & -ProjectionStyle
  if RedDotNode.ProjectionCount == ProjectionCount and RedDotNode.ProjectionStyle == ProjectionStyle then
    return
  end
  RedDotNode.ProjectionCount = ProjectionCount
  RedDotNode.ProjectionStyle = ProjectionStyle
  RedDotNode.bShadowNode = true
  self:_MarkRedDotNodeAndAncestorsDirty(RedDotNodeId)
  self:_QueueShadowActiveChange(RedDotNodeId)
end

function UIRedDotManager:InitRedDotFromTableConfig()
  if self.bTableConfigInit == true then
    return
  end
  local RedDotTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RedDotTable)
  if nil == RedDotTable then
    _SP.Logger.LogWarn("UIRedDotManager:InitRedDotFromTableConfig red dot table is nil")
    return
  end
  local RedDotNodeChildrenConfigIdMap = {}
  for _, ConfigInfo in pairs(RedDotTable) do
    if ConfigInfo.ParentNode then
      if nil == RedDotNodeChildrenConfigIdMap[ConfigInfo.ParentNode] then
        RedDotNodeChildrenConfigIdMap[ConfigInfo.ParentNode] = {}
      end
      local NextIndex = #RedDotNodeChildrenConfigIdMap[ConfigInfo.ParentNode] + 1
      RedDotNodeChildrenConfigIdMap[ConfigInfo.ParentNode][NextIndex] = ConfigInfo.NodeEnum
    end
    self.NodeIdIncrement = self.NodeIdIncrement + 1
    local NodeId = self.NodeIdIncrement
    local Node = self:_CreateRedDotNodeStructFromTableConfig(NodeId, ConfigInfo)
    self.ConfigIdToNodeIdMap[ConfigInfo.NodeEnum] = NodeId
    self.NodeMap[NodeId] = Node
    if ConfigInfo.SystemFunctionType then
      if nil == self.NodeEnumsBySystemFunctionType[ConfigInfo.SystemFunctionType] then
        self.NodeEnumsBySystemFunctionType[ConfigInfo.SystemFunctionType] = {}
      end
      local NextIndex = #self.NodeEnumsBySystemFunctionType[ConfigInfo.SystemFunctionType] + 1
      self.NodeEnumsBySystemFunctionType[ConfigInfo.SystemFunctionType][NextIndex] = ConfigInfo.NodeEnum
    end
    if ConfigInfo.NeedUnlockFeature and Node.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
      self.UnlockFeatureNodeEnums[#self.UnlockFeatureNodeEnums + 1] = ConfigInfo.NodeEnum
    end
  end
  for ParentNodeConfigId, ChildrenNodeConfigIdList in pairs(RedDotNodeChildrenConfigIdMap) do
    local ParentNodeId = self.ConfigIdToNodeIdMap[ParentNodeConfigId]
    local ParentNode = self.NodeMap[ParentNodeId]
    if ParentNode then
      for _, ChildNodeConfigId in pairs(ChildrenNodeConfigIdList) do
        local NodeId = self.ConfigIdToNodeIdMap[ChildNodeConfigId]
        local Node = self.NodeMap[NodeId]
        if Node then
          ParentNode.ChildNodeIdMap[Node.NodeId] = true
          ParentNode.bIsLeafNode = false
          Node.ParentNodeId = ParentNodeId
        end
      end
    end
  end
  for _, ConfigInfo in pairs(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RedDotTitleText)) do
    if ConfigInfo.LanguageID then
      self.TitleTextLanguageIDByNodeStyleEnumMap[ConfigInfo.NodeStyle] = ConfigInfo.LanguageID
    end
  end
  self.bTableConfigInit = true
  self:RedDotLog("UIRedDotManager:InitRedDotFromTableConfig Finished")
end

function UIRedDotManager:_ValidateRedDotTableConfig(RedDotTable)
  if type(RedDotTable) ~= "table" then
    self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig red dot table is invalid")
    return false
  end
  local ConfigByNodeEnum = {}
  local DependencyMap = {}
  local ParentNodeEnumSet = {}
  local bValid = true
  for _, ConfigInfo in pairs(RedDotTable) do
    local NodeEnum = ConfigInfo.NodeEnum
    if nil == NodeEnum then
      self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig found config without NodeEnum")
      bValid = false
    elseif ConfigByNodeEnum[NodeEnum] then
      self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig duplicated NodeEnum: %s", NodeEnum)
      bValid = false
    else
      ConfigByNodeEnum[NodeEnum] = ConfigInfo
      DependencyMap[NodeEnum] = {}
    end
    if ConfigInfo.ParentNode then
      ParentNodeEnumSet[ConfigInfo.ParentNode] = true
    end
  end
  local NumberStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Number
  for NodeEnum, ConfigInfo in pairs(ConfigByNodeEnum) do
    local bIsLeafNode = not ParentNodeEnumSet[NodeEnum]
    local bHasShadowNode = nil ~= next(ConfigInfo.ShadowNode or {})
    if bHasShadowNode and not bIsLeafNode then
      self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig only leaf node can configure ShadowNode. NodeEnum: %s", NodeEnum)
      bValid = false
    end
    if ConfigInfo.NodeStyle == NumberStyle then
      if not bIsLeafNode then
        self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig Number style only supports leaf node. NodeEnum: %s", NodeEnum)
        bValid = false
      end
      if bHasShadowNode then
        self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig Number leaf cannot configure ShadowNode. NodeEnum: %s", NodeEnum)
        bValid = false
      end
    end
    if ConfigInfo.ParentNode then
      if ConfigByNodeEnum[ConfigInfo.ParentNode] then
        DependencyMap[NodeEnum][ConfigInfo.ParentNode] = true
      else
        self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig missing parent. NodeEnum: %s ParentNode: %s", NodeEnum, ConfigInfo.ParentNode)
        bValid = false
      end
    end
    for _, ShadowNodeEnum in pairs(ConfigInfo.ShadowNode or {}) do
      if ConfigByNodeEnum[ShadowNodeEnum] then
        DependencyMap[NodeEnum][ShadowNodeEnum] = true
      else
        self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig missing shadow target. NodeEnum: %s ShadowNode: %s", NodeEnum, ShadowNodeEnum)
        bValid = false
      end
    end
  end
  local VisitState = {}
  for NodeEnum, _ in pairs(ConfigByNodeEnum) do
    if self:_HasRedDotDependencyCycle(NodeEnum, DependencyMap, VisitState) then
      self:RedDotLogError("UIRedDotManager:_ValidateRedDotTableConfig dependency cycle contains NodeEnum: %s", NodeEnum)
      bValid = false
      break
    end
  end
  return bValid
end

function UIRedDotManager:_HasRedDotDependencyCycle(NodeEnum, DependencyMap, VisitState)
  if 1 == VisitState[NodeEnum] then
    return true
  end
  if 2 == VisitState[NodeEnum] then
    return false
  end
  VisitState[NodeEnum] = 1
  for DependencyNodeEnum, _ in pairs(DependencyMap[NodeEnum] or {}) do
    if self:_HasRedDotDependencyCycle(DependencyNodeEnum, DependencyMap, VisitState) then
      return true
    end
  end
  VisitState[NodeEnum] = 2
  return false
end

function UIRedDotManager:_CreateRedDotNodeStructFromTableConfig(NodeId, ConfigInfo)
  local RedDotNode = self:_CreateRedDotNodeStruct()
  RedDotNode.NodeId = NodeId
  RedDotNode.NodeEnum = ConfigInfo.NodeEnum
  RedDotNode.NodeType = ConfigInfo.NodeType
  RedDotNode.ConfigNodeStyle = ConfigInfo.NodeStyle or RedDotNode.ConfigNodeStyle
  RedDotNode.bIsLeafNode = true
  RedDotNode.DataSource = ConfigInfo.DataSource and ConfigInfo.DataSource or RedDotNode.DataSource
  if ConfigInfo.ShadowNode then
    for _, ShadowNodeConfigId in pairs(ConfigInfo.ShadowNode) do
      RedDotNode.ShadowNodeConfigIds[#RedDotNode.ShadowNodeConfigIds + 1] = ShadowNodeConfigId
    end
  end
  return RedDotNode
end

function UIRedDotManager:GetNextStyleChangeId()
  self.NextStyleChangeId = self.NextStyleChangeId + 1
  return self.NextStyleChangeId
end

function UIRedDotManager:_CreateRedDotNodeStruct()
  local StyleChangeId = self:GetNextStyleChangeId()
  local RedDotNodeStruct = {
    NodeId = 0,
    bIsDirty = false,
    bIsLeafNode = false,
    TotalCount = 0,
    SetCount = 0,
    OwnCount = 0,
    ChildCount = 0,
    EffectiveCount = 0,
    NumberCount = 0,
    ProjectionCount = 0,
    ProjectionStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None,
    bVisited = false,
    bActive = false,
    bActiveFromServer = false,
    DynamicId = nil,
    DynamicIdInContainer = {},
    ChildNodeIdMap = {},
    NodeEnum = 0,
    ParentNodeId = 0,
    ShadowNodeConfigIds = {},
    DataSource = _SP.DataManager.DataEnumTypeConfig.RedDotDataSource.Client,
    NodeType = _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.None,
    ConfigNodeStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None,
    CurrentNodeStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None,
    StyleChangeId = StyleChangeId
  }
  return RedDotNodeStruct
end

function UIRedDotManager:_MarkRedDotNodeDirty(RedDotNodeId)
  if self.NodeMap[RedDotNodeId] then
    self.NodeMap[RedDotNodeId].bIsDirty = true
    self.NodeMap[RedDotNodeId].bVisited = false
  end
end

function UIRedDotManager:_MarkRedDotNodeAndAncestorsDirty(RedDotNodeId)
  local CurrentNode = self.NodeMap[RedDotNodeId]
  while CurrentNode do
    self:_MarkRedDotNodeDirty(CurrentNode.NodeId)
    local ParentNode = self.NodeMap[CurrentNode.ParentNodeId]
    if not ParentNode then
      self:_AddRedDotNodeToDirtySet(CurrentNode.NodeId)
      return
    end
    CurrentNode = ParentNode
  end
end

function UIRedDotManager:_AddRedDotNodeToDirtySet(RedDotNodeId)
  if self.DirtyRedDotIdSet[RedDotNodeId] then
    return
  end
  self.DirtyRedDotIdSet[RedDotNodeId] = true
  self.DirtyRedDotIdList[#self.DirtyRedDotIdList + 1] = RedDotNodeId
end

function UIRedDotManager:_CalculateDirtyRedNodeTotalCount(RedDotNodeId)
  local Node = self.NodeMap[RedDotNodeId]
  if nil == Node then
    return false
  end
  if Node.bIsDirty == false then
    return Node.bActive
  end
  if Node.bVisited then
    self:RedDotLogWarning("UIRedDotManager:_CalculateDirtyRedNodeTotalCount NodeConfigId: %d Has Been Visited! May Cause Incorrect Calculation Result!", Node.NodeEnum)
    return Node.bActive
  end
  Node.bVisited = true
  local NoneStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
  local NumberStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Number
  local ChildCount = 0
  local ChildNumberCount = 0
  local ChildStyleMask = NoneStyle
  local bIsDynamicNode = Node.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic
  local DynamicIdChildCountMap, DynamicIdChildNumberCountMap, DynamicIdChildStyleMap
  for ChildNodeId, _ in pairs(Node.ChildNodeIdMap) do
    local ChildNode = self.NodeMap[ChildNodeId]
    self:_CalculateDirtyRedNodeTotalCount(ChildNodeId)
    if ChildNode and ChildNode.EffectiveCount > 0 then
      ChildCount = ChildCount + ChildNode.EffectiveCount
      ChildStyleMask = ChildStyleMask | ChildNode.CurrentNodeStyle
    end
    if ChildNode then
      ChildNumberCount = ChildNumberCount + (ChildNode.NumberCount or 0)
    end
    if bIsDynamicNode and ChildNode and ChildNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
      for _, ChildDynamicInfo in pairs(ChildNode.DynamicIdInContainer) do
        if ChildDynamicInfo.ParentDynamicId and ChildDynamicInfo.EffectiveCount > 0 then
          DynamicIdChildCountMap = DynamicIdChildCountMap or {}
          DynamicIdChildStyleMap = DynamicIdChildStyleMap or {}
          local ParentDynamicId = ChildDynamicInfo.ParentDynamicId
          DynamicIdChildCountMap[ParentDynamicId] = (DynamicIdChildCountMap[ParentDynamicId] or 0) + ChildDynamicInfo.EffectiveCount
          DynamicIdChildStyleMap[ParentDynamicId] = (DynamicIdChildStyleMap[ParentDynamicId] or NoneStyle) | ChildDynamicInfo.CurrentStyle
        end
        local ChildDynamicNumberCount = ChildDynamicInfo.NumberCount or 0
        if ChildDynamicInfo.ParentDynamicId and ChildDynamicNumberCount > 0 then
          DynamicIdChildNumberCountMap = DynamicIdChildNumberCountMap or {}
          local ParentDynamicId = ChildDynamicInfo.ParentDynamicId
          DynamicIdChildNumberCountMap[ParentDynamicId] = (DynamicIdChildNumberCountMap[ParentDynamicId] or 0) + ChildDynamicNumberCount
        end
      end
    end
  end
  local DynamicDirectCount = 0
  local DynamicDirectNumberCount = 0
  local DynamicStyleMask = NoneStyle
  if bIsDynamicNode then
    for DynamicId, DynamicInfo in pairs(Node.DynamicIdInContainer) do
      DynamicInfo.ChildCount = DynamicIdChildCountMap and DynamicIdChildCountMap[DynamicId] or 0
      local OldNumberCount = DynamicInfo.NumberCount or 0
      local NumberOwnContribution = Node.ConfigNodeStyle == NumberStyle and DynamicInfo.OwnCount or 0
      local ProjectionCount = Node.ProjectionCount > 0 and 1 or 0
      if Node.bDisableNodeUpdate or DynamicInfo.bDisableNodeUpdate then
        DynamicInfo.EffectiveCount = 0
        DynamicInfo.NumberCount = 0
      else
        DynamicInfo.EffectiveCount = DynamicInfo.OwnCount + DynamicInfo.ChildCount + ProjectionCount
        DynamicDirectCount = DynamicDirectCount + DynamicInfo.OwnCount + ProjectionCount
        DynamicInfo.NumberCount = NumberOwnContribution + (DynamicIdChildNumberCountMap and DynamicIdChildNumberCountMap[DynamicId] or 0)
        DynamicDirectNumberCount = DynamicDirectNumberCount + NumberOwnContribution
      end
      DynamicInfo.SetCount = DynamicInfo.EffectiveCount
      if OldNumberCount ~= DynamicInfo.NumberCount then
        self:_UpdateRedDotNodeNumberCount(DynamicInfo.StyleChangeId, OldNumberCount, DynamicInfo.NumberCount)
      end
      local DynamicStyle = NoneStyle
      if DynamicInfo.EffectiveCount > 0 then
        DynamicStyle = DynamicIdChildStyleMap and DynamicIdChildStyleMap[DynamicId] or NoneStyle
        if DynamicInfo.OwnCount > 0 then
          DynamicStyle = DynamicStyle | Node.ConfigNodeStyle
        end
        if ProjectionCount > 0 then
          DynamicStyle = DynamicStyle | Node.ProjectionStyle
        end
        DynamicStyle = DynamicStyle == NoneStyle and Node.ConfigNodeStyle or DynamicStyle & -DynamicStyle
      end
      if DynamicInfo.CurrentStyle ~= DynamicStyle then
        local OldNodeStyle = DynamicInfo.CurrentStyle
        DynamicInfo.CurrentStyle = DynamicStyle
        self:RedDotLog("UIRedDotManager:_UpdateRedDotNodeStyle RedDotNodeType Dynamic RedDotNodeId: %d DynamicId: %d OldNodeStyle: %d NewNodeStyle: %d", RedDotNodeId, DynamicId, OldNodeStyle, DynamicStyle)
        self:_UpdateRedDotNodeStyle(DynamicInfo.StyleChangeId, OldNodeStyle, DynamicStyle)
      end
      DynamicInfo.bIsDirty = false
      DynamicStyleMask = DynamicStyleMask | DynamicStyle
    end
  end
  local OldActive = Node.bActive
  local OldNumberCount = Node.NumberCount or 0
  Node.ChildCount = ChildCount
  if Node.bDisableNodeUpdate then
    Node.EffectiveCount = 0
    Node.NumberCount = 0
  else
    local StaticProjectionCount = bIsDynamicNode and 0 or Node.ProjectionCount
    Node.EffectiveCount = Node.OwnCount + DynamicDirectCount + ChildCount + StaticProjectionCount
    local NumberOwnContribution = Node.ConfigNodeStyle == NumberStyle and Node.OwnCount or 0
    Node.NumberCount = NumberOwnContribution + DynamicDirectNumberCount + ChildNumberCount
  end
  Node.TotalCount = Node.EffectiveCount
  Node.bActive = Node.EffectiveCount > 0
  Node.bActiveFromServer = false
  Node.bIsDirty = false
  if OldNumberCount ~= Node.NumberCount then
    self:_UpdateRedDotNodeNumberCount(Node.StyleChangeId, OldNumberCount, Node.NumberCount)
  end
  local NodeStyleFinalResult = NoneStyle
  if Node.bActive then
    NodeStyleFinalResult = ChildStyleMask | DynamicStyleMask
    if Node.OwnCount > 0 then
      NodeStyleFinalResult = NodeStyleFinalResult | Node.ConfigNodeStyle
    end
    if not bIsDynamicNode and Node.ProjectionCount > 0 then
      NodeStyleFinalResult = NodeStyleFinalResult | Node.ProjectionStyle
    end
    NodeStyleFinalResult = NodeStyleFinalResult == NoneStyle and Node.ConfigNodeStyle or NodeStyleFinalResult & -NodeStyleFinalResult
  end
  local bNodeStyleChanged = Node.CurrentNodeStyle ~= NodeStyleFinalResult
  if bNodeStyleChanged then
    local OldNodeStyle = Node.CurrentNodeStyle
    Node.CurrentNodeStyle = NodeStyleFinalResult
    if Node.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Static then
      self:RedDotLog("UIRedDotManager:_UpdateRedDotNodeStyle RedDotNodeType Static RedDotNodeId: %d OldNodeStyle: %d NewNodeStyle: %d", Node.NodeId, OldNodeStyle, NodeStyleFinalResult)
      self:_UpdateRedDotNodeStyle(Node.StyleChangeId, OldNodeStyle, NodeStyleFinalResult)
    end
  end
  if OldActive ~= Node.bActive or bNodeStyleChanged then
    for _, ShadowNodeConfigId in pairs(Node.ShadowNodeConfigIds) do
      local ShadowNode = self.NodeMap[self.ConfigIdToNodeIdMap[ShadowNodeConfigId]]
      if ShadowNode then
        self.ShadowNodeActiveMap[ShadowNode.NodeId] = self.ShadowNodeActiveMap[ShadowNode.NodeId] or {}
        self.ShadowNodeActiveMap[ShadowNode.NodeId][Node.NodeId] = true
        self.PendingShadowNodeUpdateMap[ShadowNode.NodeId] = true
      end
    end
  end
  return Node.bActive
end

function UIRedDotManager:_UpdateRedDotNodeNumberCount(StyleChangeId, OldNumberCount, NumberCount)
  local PendingEvent = self.PendingNumberCountEventMap[StyleChangeId]
  if PendingEvent then
    PendingEvent.NumberCount = NumberCount
  else
    self.PendingNumberCountEventMap[StyleChangeId] = {OldNumberCount = OldNumberCount, NumberCount = NumberCount}
    self.PendingNumberCountEventIdList[#self.PendingNumberCountEventIdList + 1] = StyleChangeId
  end
  self.StyleChangeIdToNumberCountMap[StyleChangeId] = NumberCount
end

function UIRedDotManager:_UpdateRedDotNodeStyle(StyleChangeId, OldNodeStyle, NodeStyle)
  local PendingEvent = self.PendingStyleEventMap[StyleChangeId]
  if PendingEvent then
    PendingEvent.NodeStyle = NodeStyle
  else
    self.PendingStyleEventMap[StyleChangeId] = {OldNodeStyle = OldNodeStyle, NodeStyle = NodeStyle}
    self.PendingStyleEventIdList[#self.PendingStyleEventIdList + 1] = StyleChangeId
  end
  self.StyleChangeIdToNodeStyleMap[StyleChangeId] = NodeStyle
end

function UIRedDotManager:_OnRedDotNodeStyleUpdate(StyleChangeId, OldNodeStyle, NodeStyle)
  self.RedDotNodeWidgetStyleUpdateCallBack:Broadcast(StyleChangeId, OldNodeStyle, NodeStyle)
end

function UIRedDotManager:_OnRedDotNodeStyleClear(StyleChangeId, OldNodeStyle)
  self.RedDotNodeWidgetStyleClearCallBack:Broadcast(StyleChangeId, OldNodeStyle)
end

function UIRedDotManager:RegisterRedDotNodeWidgetStyleUpdateCallBack(LuaObject, CallBack)
  return self.RedDotNodeWidgetStyleUpdateCallBack:Register(LuaObject, CallBack)
end

function UIRedDotManager:UnRegisterAllRedDotNodeWidgetStyleUpdateCallBack()
  self.RedDotNodeWidgetStyleUpdateCallBack:RemoveAll()
end

function UIRedDotManager:UnRegisterRedDotNodeWidgetStyleUpdateCallBack(RegisterId)
  self.RedDotNodeWidgetStyleUpdateCallBack:UnRegister(RegisterId)
end

function UIRedDotManager:RegisterRedDotNodeWidgetStyleClearCallBack(LuaObject, CallBack)
  return self.RedDotNodeWidgetStyleClearCallBack:Register(LuaObject, CallBack)
end

function UIRedDotManager:UnRegisterAllRedDotNodeWidgetStyleClearCallBack()
  self.RedDotNodeWidgetStyleClearCallBack:RemoveAll()
end

function UIRedDotManager:UnRegisterRedDotNodeWidgetStyleClearEventCallBack(RegisterId)
  self.RedDotNodeWidgetStyleClearCallBack:UnRegister(RegisterId)
end

function UIRedDotManager:RegisterRedDotNodeWidgetNumberCountChangeCallBack(LuaObject, CallBack)
  return self.RedDotNodeWidgetNumberCountChangeCallBack:Register(LuaObject, CallBack)
end

function UIRedDotManager:UnRegisterAllRedDotNodeWidgetNumberCountChangeCallBack()
  self.RedDotNodeWidgetNumberCountChangeCallBack:RemoveAll()
end

function UIRedDotManager:UnRegisterRedDotNodeWidgetNumberCountChangeCallBack(RegisterId)
  self.RedDotNodeWidgetNumberCountChangeCallBack:UnRegister(RegisterId)
end

function UIRedDotManager:RegisterRedDotNodeActiveChange(LuaObject, CallBack)
  return self.RedDotNodeActiveChangeDelegate:Register(LuaObject, CallBack)
end

function UIRedDotManager:UnBindRedDotNodeActiveChange()
  self.RedDotNodeActiveChangeDelegate:RemoveAll()
end

function UIRedDotManager:UnRegisterRedDotNodeActiveChange(RegisterId)
  self.RedDotNodeActiveChangeDelegate:UnRegister(RegisterId)
end

function UIRedDotManager:RegisterRedDotNodeUpdateChange(LuaObject, CallBack)
  return self.RedDotNodeUpdateChangeDelegate:Register(LuaObject, CallBack)
end

function UIRedDotManager:UnRegisterRedDotNodeUpdateChange(RegisterId)
  self.RedDotNodeUpdateChangeDelegate:UnRegister(RegisterId)
end

function UIRedDotManager:AddDynamicRedDotNode(RedDotConfigId, DynamicId, ParentDynamicId)
  if nil == RedDotConfigId then
    self:RedDotLogWarning("UIRedDotManager:AddDynamicRedDotNode No Valid Red Dot Config Id!")
    return
  end
  if nil == DynamicId then
    self:RedDotLogWarning("UIRedDotManager:AddDynamicRedDotNode No Valid Dynamic Id!")
    return
  end
  local DynamicContainerRedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local DynamicContainerRedDotNode = self.NodeMap[DynamicContainerRedDotNodeId]
  if DynamicContainerRedDotNode then
    if nil == DynamicContainerRedDotNode.DynamicIdInContainer[DynamicId] then
      DynamicContainerRedDotNode.DynamicIdInContainer[DynamicId] = {
        bIsDirty = false,
        SetCount = 0,
        OwnCount = 0,
        ChildCount = 0,
        EffectiveCount = 0,
        NumberCount = 0,
        DynamicId = DynamicId,
        StyleChangeId = self:GetNextStyleChangeId(),
        CurrentStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None,
        ParentDynamicId = ParentDynamicId
      }
      self:_MarkRedDotNodeAndAncestorsDirty(DynamicContainerRedDotNodeId)
    end
  elseif nil ~= RedDotConfigId and nil ~= DynamicId then
    self:RedDotLogWarning("UIRedDotManager:AddDynamicRedDotNode failed! RedDotConfigId: %s DynamicId: %s", RedDotConfigId, DynamicId)
  elseif nil == RedDotConfigId then
    self:RedDotLogWarning("UIRedDotManager:AddDynamicRedDotNode failed! RedDotConfigId is nil!")
  elseif nil == DynamicId then
    self:RedDotLogWarning("UIRedDotManager:AddDynamicRedDotNode failed! DynamicId is nil!")
  else
    self:RedDotLogWarning("UIRedDotManager:AddDynamicRedDotNode failed! RedDotConfigId and DynamicId are nil!")
  end
end

function UIRedDotManager:AddMultiLayerDynamicRedDotNode(DynamicIdMap)
  local LastDynamicId
  for Index = 1, #DynamicIdMap do
    local DynamicInfo = DynamicIdMap[Index]
    local RedDotConfigId = DynamicInfo.RedDotConfigType
    if nil == RedDotConfigId then
      self:RedDotLogWarning("UIRedDotManager:AddMultiLayerDynamicRedDotNode No Valid Red Dot Config Id!")
      return
    end
    local DynamicId = DynamicInfo.DynamicId
    local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
    local RedDotNode = self.NodeMap[RedDotNodeId]
    DynamicId = DynamicId or self.DEFAULT_DYNAMIC_ID
    if RedDotNode then
      self:AddDynamicRedDotNode(RedDotConfigId, DynamicId, LastDynamicId)
      if LastDynamicId and RedDotNode.DynamicIdInContainer[DynamicId].ParentDynamicId ~= LastDynamicId then
        RedDotNode.DynamicIdInContainer[DynamicId].ParentDynamicId = LastDynamicId
        self:_MarkRedDotNodeAndAncestorsDirty(RedDotNodeId)
      end
    end
    LastDynamicId = DynamicId
  end
end

function UIRedDotManager:SetRedDotCount(RedDotConfigId, DynamicId, Count)
  if nil == RedDotConfigId then
    self:RedDotLogWarning("UIRedDotManager:SetRedDotCount No Valid Red Dot Config Id!")
    return
  end
  if nil == Count then
    self:RedDotLogWarning("UIRedDotManager:SetRedDotCount Count Value Is Not Valid! RedDotConfigId: %s Count: nil", RedDotConfigId)
    return
  end
  if Count < 0 then
    self:RedDotLogWarning("UIRedDotManager:SetRedDotCount Count Value Is Not Valid! RedDotConfigId: %s Count: %s", RedDotConfigId, Count)
    return
  end
  local NodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local Node = self.NodeMap[NodeId]
  if nil == Node then
    self:RedDotLogWarning("UIRedDotManager:SetRedDotCount No Valid Red Dot Node! RedDotConfigId: %s", RedDotConfigId)
    return
  end
  if DynamicId then
    local DynamicInfo = Node.DynamicIdInContainer[DynamicId]
    if nil == DynamicInfo then
      self:RedDotLogWarning("UIRedDotManager:SetRedDotCount RedDotNode Has No Valid DynamicId! RedDotConfigId: %s DynamicId: %s", RedDotConfigId, DynamicId)
      return
    end
    if DynamicInfo.OwnCount == Count then
      self:RedDotLog("UIRedDotManager:SetRedDotCount Early Return. RedDotConfigId: %d DynamicId: %d Count: %d", RedDotConfigId, DynamicId, Count)
      return
    end
    DynamicInfo.OwnCount = Count
    DynamicInfo.bIsDirty = true
    if Node.bDisableNodeUpdate or DynamicInfo.bDisableNodeUpdate then
      DynamicInfo.EffectiveCount = 0
    else
      local ProjectionCount = Node.ProjectionCount > 0 and 1 or 0
      DynamicInfo.EffectiveCount = DynamicInfo.OwnCount + DynamicInfo.ChildCount + ProjectionCount
    end
    DynamicInfo.SetCount = DynamicInfo.EffectiveCount
    self:RedDotLog("UIRedDotManager:SetRedDotCount RedDotConfigId: %d DynamicId: %d Count: %d", RedDotConfigId, DynamicId, Count)
  elseif Node.OwnCount ~= Count then
    Node.OwnCount = Count
    Node.SetCount = Count
    self:RedDotLog("UIRedDotManager:SetRedDotCount RedDotConfigId: %d Count: %d", RedDotConfigId, Count)
  else
    self:RedDotLog("UIRedDotManager:SetRedDotCount Early Return. RedDotConfigId: %d Count: %d", RedDotConfigId, Count)
    return
  end
  self.RedDotNodeActiveChangeDelegate:Broadcast(RedDotConfigId, DynamicId, Count > 0)
  self:_MarkRedDotNodeAndAncestorsDirty(NodeId)
end

function UIRedDotManager:SetRedDotActiveFromServer(RedDotConfigId, bActive)
  local NodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local Node = self.NodeMap[NodeId]
  if nil == Node then
    self:RedDotLogWarning("UIRedDotManager:SetRedDotActiveFromServer No Valid Red Dot Node! RedDotConfigId: %s", RedDotConfigId)
    return
  end
  Node.bActiveFromServer = bActive
  Node.OwnCount = bActive and 1 or 0
  Node.SetCount = Node.OwnCount
  self:_MarkRedDotNodeAndAncestorsDirty(NodeId)
end

function UIRedDotManager:SetRedDotActive(RedDotConfigId, DynamicId, bActive, LogReason)
  if nil == RedDotConfigId then
    self:RedDotLogWarning("UIRedDotManager:SetRedDotActive No Valid Red Dot Config Id!")
    return
  end
  self:RedDotLog("UIRedDotManager:SetRedDotActive RedDotConfigId: %s DynamicId: %s bActive: %s LogReason: %s", RedDotConfigId, DynamicId, bActive, LogReason or "")
  if DynamicId then
    self:AddDynamicRedDotNode(RedDotConfigId, DynamicId)
  end
  if bActive then
    self:SetRedDotCount(RedDotConfigId, DynamicId, 1)
  else
    self:SetRedDotCount(RedDotConfigId, DynamicId, 0)
  end
end

function UIRedDotManager:AddRedDot(RedDotConfigId, DynamicId)
  self:SetRedDotCount(RedDotConfigId, DynamicId, 1)
end

function UIRedDotManager:RemoveRedDot(RedDotConfigId, DynamicId)
  self:SetRedDotCount(RedDotConfigId, DynamicId, 0)
end

function UIRedDotManager:RemoveAllDynamicRedDot(RedDotConfigId)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if nil == RedDotNode then
    return
  end
  for DynamicId, NodeDynamicInfo in pairs(RedDotNode.DynamicIdInContainer) do
    self:SetRedDotActive(RedDotConfigId, DynamicId, false)
  end
end

function UIRedDotManager:RemoveAllDynamicRedDotIDData(RedDotConfigId)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if nil == RedDotNode then
    return
  end
  local DynamicIdList = {}
  for DynamicId, _ in pairs(RedDotNode.DynamicIdInContainer) do
    DynamicIdList[#DynamicIdList + 1] = DynamicId
  end
  local NoneStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
  for Index = 1, #DynamicIdList do
    local DynamicId = DynamicIdList[Index]
    local DynamicInfo = RedDotNode.DynamicIdInContainer[DynamicId]
    if DynamicInfo then
      self:SetRedDotCount(RedDotConfigId, DynamicId, 0)
      local OldNumberCount = DynamicInfo.NumberCount or 0
      if 0 ~= OldNumberCount then
        self:_UpdateRedDotNodeNumberCount(DynamicInfo.StyleChangeId, OldNumberCount, 0)
      end
      self.PendingRemovedStyleList[#self.PendingRemovedStyleList + 1] = {
        StyleChangeId = DynamicInfo.StyleChangeId,
        OldNodeStyle = DynamicInfo.CurrentStyle or NoneStyle
      }
      RedDotNode.DynamicIdInContainer[DynamicId] = nil
    end
  end
  self:_MarkRedDotNodeAndAncestorsDirty(RedDotNodeId)
end

function UIRedDotManager:GetRedDotNodeStyleChangeId(RedDotConfigId, DynamicId)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if RedDotNode then
    if DynamicId then
      local NodeDynamicInfo = RedDotNode.DynamicIdInContainer[DynamicId]
      if NodeDynamicInfo then
        if NodeDynamicInfo.bDisableNodeUpdate then
          return NodeDynamicInfo.StyleChangeId, _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
        else
          return NodeDynamicInfo.StyleChangeId, NodeDynamicInfo.CurrentStyle
        end
      end
    else
      return RedDotNode.StyleChangeId, RedDotNode.CurrentNodeStyle
    end
  end
  return nil, _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
end

function UIRedDotManager:GetRedDotNodeStyleByStyleChangeId(StyleChangeId)
  if self.StyleChangeIdToNodeStyleMap[StyleChangeId] then
    return self.StyleChangeIdToNodeStyleMap[StyleChangeId]
  end
  return _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
end

function UIRedDotManager:GetRedDotNumberCountByStyleChangeId(StyleChangeId)
  return self.StyleChangeIdToNumberCountMap[StyleChangeId] or 0
end

function UIRedDotManager:GetRedDotNode(RedDotNodeId)
  return self.NodeMap[RedDotNodeId]
end

function UIRedDotManager:GetRedDotStateSnapshot()
  local Snapshot = {}
  for _, Node in pairs(self.NodeMap) do
    local NodeSnapshot = {
      NodeEnum = Node.NodeEnum,
      ParentNodeEnum = nil,
      OwnCount = Node.OwnCount,
      ChildCount = Node.ChildCount,
      EffectiveCount = Node.EffectiveCount,
      NumberCount = Node.NumberCount,
      SetCount = Node.SetCount,
      TotalCount = Node.TotalCount,
      bActive = Node.bActive,
      bDisabled = Node.bDisableNodeUpdate == true,
      CurrentStyle = Node.CurrentNodeStyle,
      DynamicInstances = {}
    }
    local ParentNode = self.NodeMap[Node.ParentNodeId]
    if ParentNode then
      NodeSnapshot.ParentNodeEnum = ParentNode.NodeEnum
    end
    for DynamicId, DynamicInfo in pairs(Node.DynamicIdInContainer) do
      NodeSnapshot.DynamicInstances[DynamicId] = {
        ParentDynamicId = DynamicInfo.ParentDynamicId,
        OwnCount = DynamicInfo.OwnCount,
        ChildCount = DynamicInfo.ChildCount,
        EffectiveCount = DynamicInfo.EffectiveCount,
        NumberCount = DynamicInfo.NumberCount,
        SetCount = DynamicInfo.SetCount,
        bActive = self:_IsDynamicInfoRawActive(Node, DynamicInfo),
        bDisabled = DynamicInfo.bDisableNodeUpdate == true,
        CurrentStyle = DynamicInfo.CurrentStyle,
        StyleChangeId = DynamicInfo.StyleChangeId
      }
    end
    Snapshot[Node.NodeEnum] = NodeSnapshot
  end
  return Snapshot
end

function UIRedDotManager:GetDynamicIdListInRedDotConfigId(RedDotConfigId, ParentDynamicId)
  local DynamicIdList = {}
  local ContainerNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[ContainerNodeId]
  if RedDotNode then
    if RedDotNode.NodeType ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
      return DynamicIdList
    end
    local QueryContext = RedDotNode.bIsDirty and {} or nil
    for DynamicId, DynamicInfo in pairs(RedDotNode.DynamicIdInContainer) do
      if self:_IsDynamicInfoRawActive(RedDotNode, DynamicInfo, QueryContext) and (nil == ParentDynamicId or DynamicInfo.ParentDynamicId == ParentDynamicId) then
        DynamicIdList[#DynamicIdList + 1] = DynamicId
      end
    end
  end
  return DynamicIdList
end

function UIRedDotManager:DisableRedDot(RedDotConfigId, DynamicId)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if not RedDotNode then
    return
  end
  if DynamicId then
    self:AddDynamicRedDotNode(RedDotConfigId, DynamicId)
    local NodeDynamicInfo = RedDotNode.DynamicIdInContainer[DynamicId]
    if not NodeDynamicInfo or NodeDynamicInfo.bDisableNodeUpdate then
      return
    end
    NodeDynamicInfo.bDisableNodeUpdate = true
    NodeDynamicInfo.bIsDirty = true
    NodeDynamicInfo.EffectiveCount = 0
    NodeDynamicInfo.SetCount = 0
    self:RedDotLog("UIRedDotManager:DisableRedDot RedDotConfigId: %d DynamicId: %d StyleChangeId: %d", RedDotConfigId, DynamicId, NodeDynamicInfo.StyleChangeId)
  else
    if RedDotNode.bDisableNodeUpdate then
      return
    end
    RedDotNode.bDisableNodeUpdate = true
    self:RedDotLog("UIRedDotManager:DisableRedDot RedDotConfigId: %d StyleChangeId: %d", RedDotConfigId, RedDotNode.StyleChangeId)
  end
  self:_MarkRedDotNodeAndAncestorsDirty(RedDotNodeId)
end

function UIRedDotManager:RestoreDisabledRedDot(RedDotConfigId, DynamicId)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if not RedDotNode then
    return
  end
  if DynamicId then
    local NodeDynamicInfo = RedDotNode.DynamicIdInContainer[DynamicId]
    if not NodeDynamicInfo or not NodeDynamicInfo.bDisableNodeUpdate then
      return
    end
    NodeDynamicInfo.bDisableNodeUpdate = false
    NodeDynamicInfo.bIsDirty = true
    self:RedDotLog("UIRedDotManager:RestoreDisabledRedDot RedDotConfigId: %d DynamicId: %d StyleChangeId: %d", RedDotConfigId, DynamicId, NodeDynamicInfo.StyleChangeId)
  else
    if not RedDotNode.bDisableNodeUpdate then
      return
    end
    RedDotNode.bDisableNodeUpdate = false
    self:RedDotLog("UIRedDotManager:RestoreDisabledRedDot RedDotConfigId: %d StyleChangeId: %d", RedDotConfigId, RedDotNode.StyleChangeId)
  end
  self:_MarkRedDotNodeAndAncestorsDirty(RedDotNodeId)
end

function UIRedDotManager:UpdateDynamicRedDotFromServerData(RedDotConfigId, DynamicId, bActive)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  if self.NodeMap[RedDotNodeId] then
    self:AddDynamicRedDotNode(RedDotConfigId, DynamicId)
    if self.NodeMap[RedDotNodeId].NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Static and self.NodeMap[RedDotNodeId].DataSource == _SP.DataManager.DataEnumTypeConfig.RedDotDataSource.ServerData then
      self:SetRedDotActiveFromServer(RedDotConfigId, bActive)
    else
      self:SetRedDotActive(RedDotConfigId, DynamicId, bActive, "UIRedDotManager:UpdateDynamicRedDotFromServerData")
    end
  end
end

function UIRedDotManager:IsRedDotActive(RedDotConfigId, DynamicId)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if RedDotNode then
    if RedDotNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
      if DynamicId then
        local DynamicInfo = RedDotNode.DynamicIdInContainer[DynamicId]
        local QueryContext = RedDotNode.bIsDirty and {} or nil
        return nil ~= DynamicInfo and self:_IsDynamicInfoRawActive(RedDotNode, DynamicInfo, QueryContext)
      else
        for DynamicId, DynamicInfo in pairs(RedDotNode.DynamicIdInContainer) do
          local QueryContext = RedDotNode.bIsDirty and {} or nil
          if self:_IsDynamicInfoRawActive(RedDotNode, DynamicInfo, QueryContext) then
            return true
          end
        end
      end
    elseif RedDotNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Static then
      return RedDotNode.bActive
    end
  end
  return false
end

function UIRedDotManager:_IsDynamicInfoRawActive(Node, DynamicInfo, QueryContext)
  if QueryContext then
    local DynamicState = self:_BuildImmediateDynamicState(Node, QueryContext)
    return (DynamicState.RawCountMap[DynamicInfo.DynamicId] or 0) > 0
  end
  local ProjectionCount = Node.ProjectionCount > 0 and 1 or 0
  return DynamicInfo.OwnCount + DynamicInfo.ChildCount + ProjectionCount > 0
end

function UIRedDotManager:_BuildImmediateDynamicState(Node, QueryContext)
  local CachedState = QueryContext[Node.NodeId]
  if CachedState then
    return CachedState
  end
  local DynamicState = {
    RawCountMap = {},
    EffectiveCountMap = {}
  }
  QueryContext[Node.NodeId] = DynamicState
  local ProjectionCount = Node.ProjectionCount > 0 and 1 or 0
  if not Node.bIsDirty then
    for DynamicId, DynamicInfo in pairs(Node.DynamicIdInContainer) do
      local RawCount = DynamicInfo.OwnCount + DynamicInfo.ChildCount + ProjectionCount
      local EffectiveCount = RawCount
      if Node.bDisableNodeUpdate or DynamicInfo.bDisableNodeUpdate then
        EffectiveCount = 0
      end
      DynamicState.RawCountMap[DynamicId] = RawCount
      DynamicState.EffectiveCountMap[DynamicId] = EffectiveCount
    end
    return DynamicState
  end
  local DynamicIdChildCountMap = {}
  for ChildNodeId, _ in pairs(Node.ChildNodeIdMap) do
    local ChildNode = self.NodeMap[ChildNodeId]
    if ChildNode and ChildNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
      local ChildDynamicState = self:_BuildImmediateDynamicState(ChildNode, QueryContext)
      for ChildDynamicId, ChildDynamicInfo in pairs(ChildNode.DynamicIdInContainer) do
        local ParentDynamicId = ChildDynamicInfo.ParentDynamicId
        local ChildEffectiveCount = ChildDynamicState.EffectiveCountMap[ChildDynamicId] or 0
        if ParentDynamicId and ChildEffectiveCount > 0 then
          DynamicIdChildCountMap[ParentDynamicId] = (DynamicIdChildCountMap[ParentDynamicId] or 0) + ChildEffectiveCount
        end
      end
    end
  end
  for DynamicId, DynamicInfo in pairs(Node.DynamicIdInContainer) do
    local RawCount = DynamicInfo.OwnCount + (DynamicIdChildCountMap[DynamicId] or 0) + ProjectionCount
    local EffectiveCount = RawCount
    if Node.bDisableNodeUpdate or DynamicInfo.bDisableNodeUpdate then
      EffectiveCount = 0
    end
    DynamicState.RawCountMap[DynamicId] = RawCount
    DynamicState.EffectiveCountMap[DynamicId] = EffectiveCount
  end
  return DynamicState
end

function UIRedDotManager:GetRedDotActiveDynamicIdList(RedDotConfigId)
  local DynamicIdList = {}
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotConfigId]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if RedDotNode and RedDotNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
    local QueryContext = RedDotNode.bIsDirty and {} or nil
    for DynamicId, DynamicInfo in pairs(RedDotNode.DynamicIdInContainer) do
      if self:_IsDynamicInfoRawActive(RedDotNode, DynamicInfo, QueryContext) then
        DynamicIdList[#DynamicIdList + 1] = DynamicId
      end
    end
  end
  return DynamicIdList
end

function UIRedDotManager:GetTitleTextMultiLanguageId(RedDotNodeStyle)
  return self.TitleTextLanguageIDByNodeStyleEnumMap[RedDotNodeStyle]
end

function UIRedDotManager:GetAllNodeEnumsInSystemFunctionType()
  return self.NodeEnumsBySystemFunctionType
end

function UIRedDotManager:GetNodeEnumsControlledBySystemFunctionType(SystemFunctionType)
  return self.NodeEnumsBySystemFunctionType[SystemFunctionType] or {}
end

function UIRedDotManager:IsAnyRedDotActiveBySystemFunctionType(SystemFunctionType)
  if not SystemFunctionType then
    return false
  end
  if self.NodeEnumsBySystemFunctionType[SystemFunctionType] == nil then
    return false
  end
  for _, RedDotClientConfigType in pairs(self.NodeEnumsBySystemFunctionType[SystemFunctionType]) do
    if self:IsRedDotActive(RedDotClientConfigType) then
      return true
    end
  end
  return false
end

function UIRedDotManager:UpdateUnlockFeatureRedDot(SystemFunctionType, bActive)
  if not SystemFunctionType then
    return
  end
  for _, RedDotClientConfigType in pairs(self.UnlockFeatureNodeEnums) do
    local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotClientConfigType]
    local RedDotNode = self.NodeMap[RedDotNodeId]
    if RedDotNode then
      self:SetRedDotActive(RedDotClientConfigType, SystemFunctionType, bActive)
    end
  end
end

function UIRedDotManager:ClearServerRedDot(RedDotClientConfigEnum)
  local RedDotNodeId = self.ConfigIdToNodeIdMap[RedDotClientConfigEnum]
  local RedDotNode = self.NodeMap[RedDotNodeId]
  if not RedDotNode then
    return
  end
  if RedDotNode.DataSource ~= _SP.DataManager.DataEnumTypeConfig.RedDotDataSource.ServerData then
    return
  end
  if RedDotNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Static then
    if self:IsRedDotActive(RedDotClientConfigEnum) then
      self:SetRedDotActive(RedDotClientConfigEnum, nil, false)
    end
  elseif RedDotNode.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
    for DynamicId, DynamicInfo in pairs(RedDotNode.DynamicIdInContainer) do
      if self:IsRedDotActive(RedDotClientConfigEnum, DynamicId) then
        self:SetRedDotActive(RedDotClientConfigEnum, DynamicId, false)
      end
    end
  end
end

function UIRedDotManager:GetRedDotNodeByRedDotEnum(RedDotClientConfigEnum)
  local NodeId = self.ConfigIdToNodeIdMap[RedDotClientConfigEnum]
  if NodeId then
    return self.NodeMap[NodeId]
  end
end

function UIRedDotManager:GetRedDotNodeCurrentStyleByRedDotEnum(RedDotClientConfigEnum)
  local NodeId = self.ConfigIdToNodeIdMap[RedDotClientConfigEnum]
  if NodeId and self.NodeMap[NodeId] then
    return self.NodeMap[NodeId].CurrentNodeStyle
  end
  return _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None
end

function UIRedDotManager:UpdateEnumDebugMap()
  self.EnumKeyNameMap = self.EnumKeyNameMap or {}
  if next(self.EnumKeyNameMap) == nil then
    self.EnumKeyNameMap = {}
    for EnumKey, EnumValue in pairs(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType) do
      self.EnumKeyNameMap[EnumValue] = EnumKey
    end
  end
end

function UIRedDotManager:GetGMDebugInfo()
  local RedDotDebugInfos = {}
  return RedDotDebugInfos
end

function UIRedDotManager:GetGMServerDataDebugInfo()
  local ServerDataDebugInfos = {}
  return ServerDataDebugInfos
end

function UIRedDotManager:UpdateServerDataDebugInfo(RedDotConfigId, DynamicId, bActive, bMarkRead)
end

function UIRedDotManager:RedDotLog(...)
  if self.bEnableLog == true then
    _SP.Logger.LogWithGFrameNumber(...)
  end
end

function UIRedDotManager:RedDotLogWarning(...)
  if self.bEnableLog == true then
    _SP.Logger.LogWarn(...)
  end
end

function UIRedDotManager:RedDotLogError(...)
  _SP.Logger.LogError(...)
end

return UIRedDotManager
