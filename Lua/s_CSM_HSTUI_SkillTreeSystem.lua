local s_CSM_HSTUI_SkillTreeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local NodeStateEnum = {
  Inactive = 1,
  ToBeActivated = 2,
  Activatable = 3,
  CanUp = 4
}
local TalentNavDir = {
  Left = 1,
  Right = 2,
  Up = 3,
  Down = 4
}

local function ToNumber(Value, DefaultValue)
  local NumberValue = tonumber(Value)
  return nil ~= NumberValue and NumberValue or DefaultValue
end

local function SplitString(Value, Separator)
  local Result = {}
  if type(Value) ~= "string" then
    return Result
  end
  local Pattern = "([^" .. Separator .. "]+)"
  for Part in string.gmatch(Value, Pattern) do
    table.insert(Result, Part)
  end
  return Result
end

function s_CSM_HSTUI_SkillTreeSystem:OnConstruct()
  self.TalentNavDir = TalentNavDir
  self.TreeType = _SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType.HorseMountSkill
  self.NodeTable = nil
  self.NodeTableByID = {}
  self.NodeLevelTable = nil
  self.NodeLevelRowIndex = {}
  self:_BuildStaticTableIndex()
  self.TreeInfo = nil
  self.NodeList = {}
  self.NodeNeighborMap = {}
  self.NodeDirectionalCandidates = {}
  self.SelectNodeID = nil
  self.HasRedDot = nil
end

function s_CSM_HSTUI_SkillTreeSystem:OnInitialize()
  self:_BuildStaticTableIndex()
  self.PanelValueX = 3200
  self.PanelValueY = 1800
  self.NodeStartValueX = 0
  self.MaxSizeIntervalCount = 5
  self.NodeValueIntervalX = self.PanelValueY / self.MaxSizeIntervalCount
  self.NodeValueIntervalY = self.PanelValueY / self.MaxSizeIntervalCount
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.WorldSkillTreeModule = self:GetOtherSubModule("WorldSkillTree")
  self:_RefreshTreeData()
  self:SetTabRedDot()
end

function s_CSM_HSTUI_SkillTreeSystem:OnUnInitialize()
  self.TreeInfo = nil
  self.NodeList = {}
  self.NodeNeighborMap = {}
  self.NodeDirectionalCandidates = {}
  self.SelectNodeID = nil
  self.NodeTable = nil
  self.NodeTableByID = {}
  self.NodeLevelTable = nil
  self.NodeLevelRowIndex = {}
  self.RedDotUIModule = nil
  self.HasRedDot = nil
end

function s_CSM_HSTUI_SkillTreeSystem:_RefreshTreeData()
  local WorldSkillTreeModule = self.WorldSkillTreeModule
  if nil == WorldSkillTreeModule then
    return
  end
  local TreeInfo = WorldSkillTreeModule:GetTreeInfo(self.TreeType)
  if nil == TreeInfo then
    if nil ~= self.TreeInfo then
      return self.NodeList
    end
    TreeInfo = {
      tree_type = self.TreeType,
      nodes = {}
    }
  end
  self.HasRedDot = nil
  return self:BuildTreeData(TreeInfo)
end

function s_CSM_HSTUI_SkillTreeSystem:SetTabRedDot()
  if self.RedDotUIModule then
    self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_SkillTreeTab_Normal, self:GetTabIndex(), self.HasRedDot, "s_CSM_HSTUI_SkillTreeSystem:SetTabRedDot SkillTreeStateChange")
  end
end

function s_CSM_HSTUI_SkillTreeSystem:_BuildStaticTableIndex()
  local NodeTableType = _SP.DataManager.DBConfig.TableType.P_WorldSkillTreeNodeTable
  local NodeLevelTableType = _SP.DataManager.DBConfig.TableType.P_WorldSkillTreeNodeLevelTable
  if nil ~= NodeTableType then
    self.NodeTable = _SP.DataManager:GetTable(NodeTableType)
  end
  if nil ~= NodeLevelTableType then
    self.NodeLevelTable = _SP.DataManager:GetTable(NodeLevelTableType)
  end
  self.NodeTableByID = {}
  if type(self.NodeTable) == "table" then
    for _, Row in pairs(self.NodeTable) do
      local NodeID = ToNumber(Row.ID, nil)
      if type(Row) == "table" and nil ~= NodeID then
        self.NodeTableByID[NodeID] = Row
      end
    end
  end
  self.NodeLevelRowIndex = {}
  if type(self.NodeLevelTable) == "table" then
    for _, Row in pairs(self.NodeLevelTable) do
      local NodeID = ToNumber(Row.NodeID, nil)
      local Level = ToNumber(Row.Level, nil)
      if type(Row) == "table" and nil ~= NodeID and nil ~= Level then
        self.NodeLevelRowIndex[NodeID] = self.NodeLevelRowIndex[NodeID] or {}
        self.NodeLevelRowIndex[NodeID][Level] = Row
      end
    end
  end
end

function s_CSM_HSTUI_SkillTreeSystem:GetTreeType()
  return self.TreeType
end

function s_CSM_HSTUI_SkillTreeSystem:SetTreeType(TreeType)
  if type(TreeType) == "number" then
    self.TreeType = TreeType
  end
end

function s_CSM_HSTUI_SkillTreeSystem:NormalizeIDList(Value)
  Value = Value or {}
  local Result = {}
  for _, RawID in ipairs(Value) do
    local ID = ToNumber(RawID, nil)
    if nil ~= ID then
      table.insert(Result, ID)
    end
  end
  return Result
end

function s_CSM_HSTUI_SkillTreeSystem:ParseCostItems(Value)
  Value = Value or {}
  local ItemResult = {}
  for _, RawItem in ipairs(Value) do
    local ItemID, Count
    if type(RawItem) == "table" then
      ItemID = RawItem[1] or nil
      Count = RawItem[2] or nil
    else
      local Parts = SplitString(tostring(RawItem), ":")
      ItemID = ToNumber(Parts[1], nil)
      Count = ToNumber(Parts[2], 0)
    end
    if nil ~= ItemID and nil ~= Count and Count > 0 then
      local Cost = {
        ItemID = ItemID,
        Count = Count,
        NeedCount = Count
      }
      table.insert(ItemResult, Cost)
    end
  end
  return ItemResult
end

function s_CSM_HSTUI_SkillTreeSystem:ParseCurrencyCost(Value)
  Value = Value or {}
  local CurrencyResult
  for _, RawItem in ipairs(Value) do
    local MoneyType, Count
    if type(RawItem) == "table" then
      MoneyType = RawItem[1] or nil
      Count = RawItem[2] or nil
    else
      local Parts = SplitString(tostring(RawItem), ":")
      MoneyType = ToNumber(Parts[1], nil)
      Count = ToNumber(Parts[2], 0)
    end
    if nil ~= MoneyType and nil ~= Count and Count > 0 then
      CurrencyResult = {
        MoneyType = MoneyType,
        Count = Count,
        NeedCount = Count
      }
    end
  end
  return CurrencyResult
end

function s_CSM_HSTUI_SkillTreeSystem:_GetItemCount(ItemID)
  local PlayerDetailDataModule = self.PlayerDetailDataModule
  if nil ~= PlayerDetailDataModule and type(PlayerDetailDataModule.GetItemCount) == "function" then
    local Success, Value = pcall(PlayerDetailDataModule.GetItemCount, PlayerDetailDataModule, ItemID)
    if Success then
      return ToNumber(Value, 0)
    end
  end
  return 0
end

function s_CSM_HSTUI_SkillTreeSystem:_FillCostItemCounts(Cost)
  if nil == Cost then
    return nil
  end
  Cost.NeedCount = ToNumber(Cost.Count, 0)
  Cost.OwnCount = self:_GetItemCount(Cost.ItemID)
  return Cost
end

function s_CSM_HSTUI_SkillTreeSystem:_FillCostCurrencyCounts(Cost)
  if nil == Cost then
    return nil
  end
  Cost.NeedCount = ToNumber(Cost.Count, 0)
  Cost.OwnCount = _SP.NetWork:GetMoneyAmount(Cost.MoneyType)
  if nil ~= self.ItemTableReader and type(self.ItemTableReader.GetMoneyItemID) == "function" then
    Cost.ItemID = self.ItemTableReader:GetMoneyItemID(Cost.MoneyType)
  end
  return Cost
end

function s_CSM_HSTUI_SkillTreeSystem:ParseNodeLocation(Value)
  local X, Y = 0, 0
  if type(Value) == "table" then
    X = ToNumber(Value[1], 0)
    Y = ToNumber(Value[2], 0)
  end
  return X, Y
end

function s_CSM_HSTUI_SkillTreeSystem:NormalizeRuntimeTreeInfo(TreeInfo)
  if type(TreeInfo) ~= "table" then
    return nil
  end
  local Result = {
    tree_type = ToNumber(TreeInfo.tree_type, self.TreeType),
    nodes = {}
  }
  local Seen = {}
  for _, RawNode in ipairs("table" == type(TreeInfo.nodes) and TreeInfo.nodes or {}) do
    if type(RawNode) == "table" then
      local NodeID = ToNumber(RawNode.node_id, nil)
      local Level = math.max(0, ToNumber(RawNode.level, 0))
      if nil ~= NodeID and not Seen[NodeID] then
        Seen[NodeID] = true
        table.insert(Result.nodes, {node_id = NodeID, level = Level})
      end
    end
  end
  return Result
end

function s_CSM_HSTUI_SkillTreeSystem:_GetMaxLevel(NodeID)
  local LevelMap = self.NodeLevelRowIndex[NodeID]
  local MaxLevel = 0
  if type(LevelMap) == "table" then
    for Level, _ in pairs(LevelMap) do
      Level = tonumber(Level)
      if nil ~= Level and MaxLevel < Level then
        MaxLevel = Level
      end
    end
  end
  return MaxLevel
end

function s_CSM_HSTUI_SkillTreeSystem:_GetNextLevelRow(NodeID, CurrentLevel)
  local LevelMap = self.NodeLevelRowIndex[NodeID]
  if type(LevelMap) ~= "table" then
    return nil, nil
  end
  local NextLevel = CurrentLevel + 1
  if nil ~= LevelMap[NextLevel] then
    return LevelMap[NextLevel], NextLevel
  end
  local BestLevel
  for Level, _ in pairs(LevelMap) do
    Level = tonumber(Level)
    if nil ~= Level and CurrentLevel < Level and (nil == BestLevel or BestLevel > Level) then
      BestLevel = Level
    end
  end
  return nil ~= BestLevel and LevelMap[BestLevel] or nil, BestLevel
end

function s_CSM_HSTUI_SkillTreeSystem:_GetCurrentLevel(RuntimeLevelMap, NodeID)
  return math.max(0, ToNumber(RuntimeLevelMap[NodeID], 0))
end

function s_CSM_HSTUI_SkillTreeSystem:_GetUnlockConditionState(Row)
  local ConditionID = ToNumber(Row.NodeUnlockCondition, 0)
  if nil == ConditionID or 0 == ConditionID then
    return true
  end
  local GlobalEventModule = self.GlobalEventModule
  if nil ~= GlobalEventModule and type(GlobalEventModule.IsUnlockConditionReached) == "function" then
    local Success, Reached = pcall(GlobalEventModule.IsUnlockConditionReached, GlobalEventModule, ConditionID)
    return Success and true == Reached
  end
  return false
end

function s_CSM_HSTUI_SkillTreeSystem:_GetUnlockConditionDescription(ConditionID)
  if nil == ConditionID or 0 == ConditionID then
    return nil, nil
  end
  local global_event_module = self.GlobalEventModule
  if nil ~= global_event_module then
    return global_event_module:GetUnlockConditionUnFinishDesc(ConditionID, true)
  end
  local table_type = _SP.DataManager.DBConfig.TableType.P_UnlockConditionTable
  if nil == table_type then
    return nil, nil
  end
  local row = _SP.DataManager:GetTableRowByID(table_type, ConditionID)
  return nil ~= row and row.UnFinishDesc or nil, nil
end

function s_CSM_HSTUI_SkillTreeSystem:_IsItemsSufficient(CostItems)
  if nil == CostItems or #CostItems <= 0 then
    return true
  end
  for _, CostItem in ipairs(CostItems) do
    if self:_GetItemCount(CostItem.ItemID) < (CostItem.NeedCount or 0) then
      return false
    end
  end
  return true
end

function s_CSM_HSTUI_SkillTreeSystem:_IsCurrencySufficient(CurrencyCost)
  if nil == CurrencyCost then
    return true
  end
  return self:_GetItemCount(CurrencyCost.ItemID) >= (CurrencyCost.NeedCount or 0)
end

function s_CSM_HSTUI_SkillTreeSystem:_BuildPrerequisiteInfo(Row, NodeMap)
  local PrerequisiteIDs = self:NormalizeIDList(Row.PrerequisiteIDs)
  local PrerequisiteLevels = self:NormalizeIDList(Row.PrerequisiteLevels)
  local Relation = ToNumber(Row.PrerequisiteRelation, 0)
  local NeedCount = #PrerequisiteIDs
  local UnlockCount = 0
  for Index, PrerequisiteID in ipairs(PrerequisiteIDs) do
    local RequiredLevel = math.max(1, ToNumber(PrerequisiteLevels[Index], 1))
    local PrerequisiteNode = NodeMap[PrerequisiteID]
    local CurrentLevel = nil ~= PrerequisiteNode and PrerequisiteNode.CurrentLevel or 0
    local Satisfied = RequiredLevel <= CurrentLevel
    if Satisfied then
      UnlockCount = UnlockCount + 1
    end
  end
  local IsSatisfied = false
  if 0 == NeedCount then
    IsSatisfied = true
  elseif 1 == Relation then
    IsSatisfied = UnlockCount == NeedCount
  else
    IsSatisfied = UnlockCount > 0
  end
  return {
    IDs = PrerequisiteIDs,
    Levels = PrerequisiteLevels,
    Relation = Relation,
    NeedCount = NeedCount,
    UnlockCount = UnlockCount,
    IsSatisfied = IsSatisfied
  }
end

function s_CSM_HSTUI_SkillTreeSystem:BuildTreeData(TreeInfo)
  local RuntimeInfo = self:NormalizeRuntimeTreeInfo(TreeInfo)
  if nil == RuntimeInfo then
    self.TreeInfo = nil
    self.NodeList = {}
    self.NodeNeighborMap = {}
    self.NodeDirectionalCandidates = {}
    return nil
  end
  local RuntimeLevelMap = {}
  for _, RuntimeNode in ipairs(RuntimeInfo.nodes) do
    RuntimeLevelMap[RuntimeNode.node_id] = RuntimeNode.level
  end
  local RuntimeTreeType = RuntimeInfo.tree_type
  local NodeMap = {}
  for NodeID, Row in pairs(self.NodeTableByID) do
    local RowTreeType = Row.TreeType or RuntimeTreeType
    if nil == RuntimeTreeType or RowTreeType == RuntimeTreeType then
      local CurrentLevel = self:_GetCurrentLevel(RuntimeLevelMap, NodeID)
      local MaxLevel = self:_GetMaxLevel(NodeID)
      local CurrentLevelRow = self.NodeLevelRowIndex[NodeID] and self.NodeLevelRowIndex[NodeID][0 == CurrentLevel and 1 or CurrentLevel]
      local NextRow, NextLevel = self:_GetNextLevelRow(NodeID, CurrentLevel)
      local CostItems = self:ParseCostItems(nil ~= NextRow and NextRow.CostItems or nil)
      local CurrencyCost = self:ParseCurrencyCost(nil ~= NextRow and NextRow.CostCoin or nil)
      for _, CostItem in ipairs(CostItems) do
        self:_FillCostItemCounts(CostItem)
      end
      self:_FillCostCurrencyCounts(CurrencyCost)
      local PositionX, PositionY = self:ParseNodeLocation(Row.NodeLocation)
      local DisplayType = ToNumber(Row.NodeDisplayType, 3)
      NodeMap[NodeID] = {
        NodeID = NodeID,
        CurrentLevel = CurrentLevel,
        MaxLevel = MaxLevel,
        NextLevel = NextLevel,
        IsMaxLevel = nil == NextRow or MaxLevel > 0 and CurrentLevel >= MaxLevel,
        CostItems = CostItems,
        CurrencyCost = CurrencyCost,
        TreeType = RowTreeType,
        PrerequisiteLevels = self:NormalizeIDList(Row.PrerequisiteLevels),
        PrerequisiteRelation = ToNumber(Row.PrerequisiteRelation, 0),
        NodeUnlockCondition = ToNumber(Row.NodeUnlockCondition, 0),
        NodeName = Row.NodeName,
        NodeTypeName = Row.NodeTypeName,
        WorldDescription = Row.WorldDescription,
        EffectDescription = nil ~= CurrentLevelRow and CurrentLevelRow.EffectDescription or nil,
        EffectDescriptionParams = nil ~= CurrentLevelRow and CurrentLevelRow.DescParams or nil,
        NodeIcon_Active = Row.NodeIcon,
        NodeIcon_Inactive = Row.NodeIcon_Inactive,
        NodeIcon_Pending = Row.NodeIcon_Pending,
        IconPath = Row.GuidePic,
        VideoPath = Row.GuideVideo,
        NodeDisplayType = DisplayType,
        CoordX = PositionX,
        CoordY = PositionY,
        Row = Row,
        NextLevelRow = NextRow
      }
    end
  end
  for _, NodeInfo in pairs(NodeMap) do
    local PrerequisiteInfo = self:_BuildPrerequisiteInfo(NodeInfo.Row, NodeMap)
    local UnlockConditionReached = self:_GetUnlockConditionState(NodeInfo.Row)
    local HasNextLevel = NodeInfo.MaxLevel > NodeInfo.CurrentLevel
    local IsPrerequisiteSatisfied = PrerequisiteInfo.IsSatisfied
    local IsItemSufficient = self:_IsItemsSufficient(NodeInfo.CostItems)
    local IsCurrencySufficient = self:_IsCurrencySufficient(NodeInfo.CurrencyCost)
    NodeInfo.NeedPreCount = PrerequisiteInfo.NeedCount
    NodeInfo.UnlockPreCount = PrerequisiteInfo.UnlockCount
    NodeInfo.DependencyNodeIDs = PrerequisiteInfo.IDs
    NodeInfo.UnlockType = PrerequisiteInfo.Relation
    NodeInfo.UnlockConditionReached = UnlockConditionReached
    NodeInfo.UnlockConditionDesc, NodeInfo.UnlockConditionDescParams = self:_GetUnlockConditionDescription(NodeInfo.NodeUnlockCondition)
    NodeInfo.PrerequisiteSatisfied = IsPrerequisiteSatisfied
    NodeInfo.HasPrerequisite = PrerequisiteInfo.NeedCount > 0
    NodeInfo.ItemsSufficient = IsItemSufficient
    NodeInfo.CurrencySufficient = IsCurrencySufficient
    NodeInfo.IsActivated = NodeInfo.CurrentLevel > 0
    if NodeInfo.HasPrerequisite and not NodeInfo.PrerequisiteSatisfied then
      NodeInfo.NodeState = NodeStateEnum.Inactive
    elseif not NodeInfo.UnlockConditionReached then
      NodeInfo.NodeState = NodeStateEnum.ToBeActivated
    elseif NodeInfo.ItemsSufficient and NodeInfo.CurrencySufficient then
      if HasNextLevel and NodeInfo.IsActivated then
        NodeInfo.NodeState = NodeStateEnum.CanUp
        self.HasRedDot = true
      else
        NodeInfo.NodeState = NodeStateEnum.Activatable
        if not self.HasRedDot and not NodeInfo.IsActivated then
          self.HasRedDot = true
        end
      end
    else
      NodeInfo.NodeState = NodeStateEnum.ToBeActivated
    end
  end
  self.TreeInfo = RuntimeInfo
  self.NodeList = NodeMap
  self:RebuildNodeNeighborMap(NodeMap)
  return NodeMap
end

function s_CSM_HSTUI_SkillTreeSystem:GetTreeInfo()
  return self.TreeInfo
end

function s_CSM_HSTUI_SkillTreeSystem:GetTalentAllNode()
  return self.NodeList
end

function s_CSM_HSTUI_SkillTreeSystem:GetNodeInfo(NodeID)
  return self.NodeList ~= nil and self.NodeList[NodeID] or nil
end

function s_CSM_HSTUI_SkillTreeSystem:GetNodeConfig(NodeID)
  return self.NodeTableByID[NodeID]
end

function s_CSM_HSTUI_SkillTreeSystem:GetNodeLevelConfig(NodeID, Level)
  local LevelMap = self.NodeLevelRowIndex[NodeID]
  return nil ~= LevelMap and LevelMap[Level] or nil
end

function s_CSM_HSTUI_SkillTreeSystem:CanUpgradeNode(NodeID)
  local NodeInfo = self:GetNodeInfo(NodeID)
  if NodeInfo.IsMaxLevel then
    return false
  end
  return nil ~= NodeInfo and (NodeInfo.NodeState == NodeStateEnum.Activatable or NodeInfo.NodeState == NodeStateEnum.CanUp)
end

function s_CSM_HSTUI_SkillTreeSystem:CalcLineUnlockState(FromNodeState, ToNodeState)
  if FromNodeState and ToNodeState then
    return true
  end
  return false
end

function s_CSM_HSTUI_SkillTreeSystem:GetLineUnlockState(FromNodeID, ToNodeID)
  local FromNode = self:GetNodeInfo(FromNodeID)
  local ToNode = self:GetNodeInfo(ToNodeID)
  return self:CalcLineUnlockState(nil ~= FromNode and FromNode.IsActivated, nil ~= ToNode and ToNode.IsActivated)
end

function s_CSM_HSTUI_SkillTreeSystem:GetNodePosition(NodeInfo)
  if type(NodeInfo) ~= "table" then
    return UE.FVector2D(0, 0)
  end
  return self:CalculateCommonNodePos(NodeInfo.CoordX, NodeInfo.CoordY)
end

function s_CSM_HSTUI_SkillTreeSystem:GetNodeScrollRange()
  local MinX, MaxX
  if type(self.NodeList) == "table" then
    for _, NodeInfo in pairs(self.NodeList) do
      if type(NodeInfo) == "table" then
        local Position = self:GetNodePosition(NodeInfo)
        local X = nil ~= Position and Position.X or nil
        if nil ~= X then
          if nil == MinX or MinX > X then
            MinX = X
          end
          if nil == MaxX or MaxX < X then
            MaxX = X
          end
        end
      end
    end
  end
  if nil == MinX or nil == MaxX then
    return 0
  end
  return MaxX - MinX
end

function s_CSM_HSTUI_SkillTreeSystem:CalculateCoreNodePos()
  return UE.FVector2D(0, 0)
end

function s_CSM_HSTUI_SkillTreeSystem:CalculateCommonNodePos(PositionX, PositionY)
  PositionX = ToNumber(PositionX, 0)
  PositionY = ToNumber(PositionY, 0)
  local ValueX = self.NodeValueIntervalX * PositionX
  if PositionX >= 0 then
    ValueX = ValueX + self.NodeStartValueX
  else
    ValueX = ValueX - self.NodeStartValueX
  end
  local ValueY = self.NodeValueIntervalY * PositionY
  return UE.FVector2D(ValueX, ValueY)
end

function s_CSM_HSTUI_SkillTreeSystem:SetSelectNodeID(NodeID)
  self.SelectNodeID = NodeID
end

function s_CSM_HSTUI_SkillTreeSystem:GetSelectNodeID()
  return self.SelectNodeID
end

function s_CSM_HSTUI_SkillTreeSystem:RebuildNodeNeighborMap(NodeMap)
  NodeMap = NodeMap or {}
  self.NodeNeighborMap = {}
  self.NodeDirectionalCandidates = {}
  local CacheList = {}
  for NodeID, NodeInfo in pairs(NodeMap) do
    if type(NodeInfo) == "table" then
      local CoordX = ToNumber(NodeInfo.CoordX, 0)
      local CoordY = ToNumber(NodeInfo.CoordY, 0)
      self.NodeNeighborMap[NodeID] = {
        Left = nil,
        Right = nil,
        Up = nil,
        Down = nil
      }
      self.NodeDirectionalCandidates[NodeID] = {
        Left = {},
        Right = {},
        Up = {},
        Down = {}
      }
      table.insert(CacheList, {
        ID = NodeID,
        X = CoordX,
        Y = CoordY
      })
    end
  end
  
  local function AddDirectionalCandidate(SourceID, Direction, TargetID, Distance, bSameLine, DeltaX, DeltaY)
    local CandidateMap = self.NodeDirectionalCandidates[SourceID]
    if nil ~= CandidateMap then
      table.insert(CandidateMap[Direction], {
        ID = TargetID,
        Distance = Distance,
        SameLine = bSameLine,
        DeltaX = DeltaX,
        DeltaY = DeltaY
      })
    end
  end
  
  local function SetNearest(SourceID, Direction, TargetID, Distance, bSameLine, DeltaX, DeltaY)
    AddDirectionalCandidate(SourceID, Direction, TargetID, Distance, bSameLine, DeltaX, DeltaY)
    local NeighborInfo = self.NodeNeighborMap[SourceID]
    if nil == NeighborInfo then
      return
    end
    local OldTargetID = NeighborInfo[Direction]
    local OldDistance = NeighborInfo[Direction .. "Distance"]
    local OldSameLine = NeighborInfo[Direction .. "SameLine"]
    if not (nil ~= OldTargetID and (not bSameLine or OldSameLine)) or bSameLine == OldSameLine and (nil == OldDistance or Distance < OldDistance) or bSameLine == OldSameLine and Distance == OldDistance and tostring(TargetID) < tostring(OldTargetID) then
      NeighborInfo[Direction] = TargetID
      NeighborInfo[Direction .. "Distance"] = Distance
      NeighborInfo[Direction .. "SameLine"] = bSameLine
    end
  end
  
  for IndexA = 1, #CacheList do
    local A = CacheList[IndexA]
    for IndexB = IndexA + 1, #CacheList do
      local B = CacheList[IndexB]
      local DeltaX = B.X - A.X
      local DeltaY = B.Y - A.Y
      local AbsDeltaX = math.abs(DeltaX)
      local AbsDeltaY = math.abs(DeltaY)
      if DeltaX > 0 then
        SetNearest(A.ID, "Right", B.ID, AbsDeltaX + AbsDeltaY * 2, 0 == DeltaY, DeltaX, DeltaY)
        SetNearest(B.ID, "Left", A.ID, AbsDeltaX + AbsDeltaY * 2, 0 == DeltaY, -DeltaX, -DeltaY)
      elseif DeltaX < 0 then
        SetNearest(A.ID, "Left", B.ID, AbsDeltaX + AbsDeltaY * 2, 0 == DeltaY, DeltaX, DeltaY)
        SetNearest(B.ID, "Right", A.ID, AbsDeltaX + AbsDeltaY * 2, 0 == DeltaY, -DeltaX, -DeltaY)
      end
      if DeltaY > 0 then
        SetNearest(A.ID, "Down", B.ID, AbsDeltaY + AbsDeltaX * 2, 0 == DeltaX, DeltaX, DeltaY)
        SetNearest(B.ID, "Up", A.ID, AbsDeltaY + AbsDeltaX * 2, 0 == DeltaX, -DeltaX, -DeltaY)
      elseif DeltaY < 0 then
        SetNearest(A.ID, "Up", B.ID, AbsDeltaY + AbsDeltaX * 2, 0 == DeltaX, DeltaX, DeltaY)
        SetNearest(B.ID, "Down", A.ID, AbsDeltaY + AbsDeltaX * 2, 0 == DeltaX, -DeltaX, -DeltaY)
      end
    end
  end
  for _, NeighborInfo in pairs(self.NodeNeighborMap) do
    NeighborInfo.LeftDistance = nil
    NeighborInfo.RightDistance = nil
    NeighborInfo.UpDistance = nil
    NeighborInfo.DownDistance = nil
    NeighborInfo.LeftSameLine = nil
    NeighborInfo.RightSameLine = nil
    NeighborInfo.UpSameLine = nil
    NeighborInfo.DownSameLine = nil
  end
  return self.NodeNeighborMap
end

function s_CSM_HSTUI_SkillTreeSystem:GetNavTargetNodeID(NodeID, NavDir, bDirectionalKeyRule)
  local NeighborInfo = self.NodeNeighborMap ~= nil and self.NodeNeighborMap[NodeID] or nil
  if nil == NeighborInfo then
    return nil
  end
  if not bDirectionalKeyRule then
    if NavDir == TalentNavDir.Left then
      return NeighborInfo.Left
    end
    if NavDir == TalentNavDir.Right then
      return NeighborInfo.Right
    end
    if NavDir == TalentNavDir.Up then
      return NeighborInfo.Up
    end
    if NavDir == TalentNavDir.Down then
      return NeighborInfo.Down
    end
    return nil
  end
  local DirectionName
  if NavDir == TalentNavDir.Left then
    DirectionName = "Left"
  end
  if NavDir == TalentNavDir.Right then
    DirectionName = "Right"
  end
  if NavDir == TalentNavDir.Up then
    DirectionName = "Up"
  end
  if NavDir == TalentNavDir.Down then
    DirectionName = "Down"
  end
  local CandidateMap = nil ~= self.NodeDirectionalCandidates and self.NodeDirectionalCandidates[NodeID] or nil
  local Candidates = nil ~= DirectionName and nil ~= CandidateMap and CandidateMap[DirectionName] or nil
  if nil == DirectionName or type(Candidates) ~= "table" or 0 == #Candidates then
    return nil ~= DirectionName and NeighborInfo[DirectionName] or nil
  end
  local BestSameLine
  for _, Candidate in ipairs(Candidates) do
    if Candidate.SameLine and (nil == BestSameLine or Candidate.Distance < BestSameLine.Distance or Candidate.Distance == BestSameLine.Distance and tostring(Candidate.ID) < tostring(BestSameLine.ID)) then
      BestSameLine = Candidate
    end
  end
  if nil ~= BestSameLine then
    return BestSameLine.ID
  end
  local BestCandidate
  
  local function GetTiePreference(Candidate)
    if "Right" == DirectionName or "Left" == DirectionName then
      return Candidate.DeltaY > 0 and 1 or 0
    end
    return Candidate.DeltaX > 0 and 1 or 0
  end
  
  for _, Candidate in ipairs(Candidates) do
    if nil == BestCandidate or Candidate.Distance < BestCandidate.Distance or Candidate.Distance == BestCandidate.Distance and GetTiePreference(Candidate) > GetTiePreference(BestCandidate) or Candidate.Distance == BestCandidate.Distance and GetTiePreference(Candidate) == GetTiePreference(BestCandidate) and tostring(Candidate.ID) < tostring(BestCandidate.ID) then
      BestCandidate = Candidate
    end
  end
  return nil ~= BestCandidate and BestCandidate.ID or nil
end

function s_CSM_HSTUI_SkillTreeSystem:GetTabIndex()
  local index
  local targettable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_VehicleUITable)
  if nil == targettable then
    return index
  end
  for _, v in pairs(targettable) do
    if v.TabName == "HorseSkillTreeUI" then
      return v.SortWeight
    end
  end
  return index
end

return s_CSM_HSTUI_SkillTreeSystem
