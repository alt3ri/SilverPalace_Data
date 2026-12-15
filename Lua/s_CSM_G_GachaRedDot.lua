local s_CSM_G_GachaRedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
local REBATE_TIER_DYNAMIC_ID_MULTIPLIER = 1000
local REBATE_TIER_MAX_COUNT_TRIGGER = REBATE_TIER_DYNAMIC_ID_MULTIPLIER - 1

function s_CSM_G_GachaRedDot:OnConstruct()
  self.GachaSystem = nil
  self.RedDotUIModule = nil
  self._PoolRebateTierRedDotIdMap = {}
  self._BindIDPoolList = nil
  self._BindIDPoolDataUpdate = nil
end

function s_CSM_G_GachaRedDot:OnInitialize()
  self.GachaSystem = self.ParentSubModule and self.ParentSubModule.GachaSystem or nil
  if self.GachaSystem then
    self._BindIDPoolList = self.GachaSystem:RegisterOnRecvPoolListDelegate(self, self.OnRecvPoolList)
    self._BindIDPoolDataUpdate = self.GachaSystem:RegisterOnPoolDataUpdateDelegate(self, self.OnPoolDataUpdate)
  else
    _SP.Logger.LogError("[GachaRedDot] OnInitialize GachaSystem is nil")
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogError("[GachaRedDot] OnInitialize RedDotUI is nil")
  end
  self:BuildAndRefreshAll()
end

function s_CSM_G_GachaRedDot:OnUnInitialize()
  if self.GachaSystem then
    if self._BindIDPoolList then
      self.GachaSystem:UnRegisterOnRecvPoolListDelegate(self._BindIDPoolList)
    end
    if self._BindIDPoolDataUpdate then
      self.GachaSystem:UnRegisterOnPoolDataUpdateDelegate(self._BindIDPoolDataUpdate)
    end
  end
  self._BindIDPoolList = nil
  self._BindIDPoolDataUpdate = nil
  self:_DeactivateAllRebateTierRedDots()
  self._PoolRebateTierRedDotIdMap = {}
  self.RedDotUIModule = nil
  self.GachaSystem = nil
end

function s_CSM_G_GachaRedDot:OnRecvPoolList()
  self:BuildAndRefreshAll()
end

function s_CSM_G_GachaRedDot:OnPoolDataUpdate(PoolID)
  self:BuildAndRefreshPool(PoolID)
end

function s_CSM_G_GachaRedDot:BuildAndRefreshAll()
  self:_DeactivateAllRebateTierRedDots()
  if not self.GachaSystem then
    return
  end
  for _, GachaPoolData in ipairs(self.GachaSystem.PoolList or {}) do
    self:BuildPoolHierarchy(GachaPoolData)
    self:RefreshRebateTierRedDots(GachaPoolData.PoolID, GachaPoolData)
  end
end

function s_CSM_G_GachaRedDot:BuildAndRefreshPool(PoolID)
  PoolID = tonumber(PoolID) or 0
  self:_DeactivatePoolRebateTierRedDots(PoolID)
  local GachaPoolData = self:_GetGachaPoolDataRef(PoolID)
  if not GachaPoolData then
    return
  end
  self:BuildPoolHierarchy(GachaPoolData)
  self:RefreshRebateTierRedDots(PoolID, GachaPoolData)
end

function s_CSM_G_GachaRedDot:BuildPoolHierarchy(GachaPoolData)
  if not self.RedDotUIModule or not GachaPoolData then
    return
  end
  local PoolID = tonumber(GachaPoolData.PoolID) or 0
  if PoolID <= 0 or PoolID ~= math.floor(PoolID) then
    _SP.Logger.LogError("[GachaRedDot] BuildPoolHierarchy invalid PoolID:%s", tostring(GachaPoolData.PoolID))
    return
  end
  self:_BuildLink(RedDotClientConfigType.Gacha_Tab, PoolID, RedDotClientConfigType.Gacha_Rebate, PoolID)
  self:_BuildLink(RedDotClientConfigType.Gacha_Tab, PoolID, RedDotClientConfigType.Gacha_SelfSelect, PoolID)
  local PoolTierIdMap = self._PoolRebateTierRedDotIdMap[PoolID]
  if not PoolTierIdMap then
    PoolTierIdMap = {}
    self._PoolRebateTierRedDotIdMap[PoolID] = PoolTierIdMap
  end
  for _, Tier in ipairs(GachaPoolData.RebateTierList or {}) do
    local RedDotDynamicId = self:_CalculateRebateTierRedDotDynamicId(PoolID, Tier.CountTrigger)
    Tier.RedDotDynamicId = RedDotDynamicId > 0 and RedDotDynamicId or nil
    if RedDotDynamicId > 0 then
      PoolTierIdMap[RedDotDynamicId] = true
    end
  end
end

function s_CSM_G_GachaRedDot:RefreshRebateTierRedDots(PoolID, GachaPoolData)
  if not self.RedDotUIModule then
    return
  end
  GachaPoolData = GachaPoolData or self:_GetGachaPoolDataRef(PoolID)
  if not GachaPoolData then
    return
  end
  local AccumulateDrawCount = tonumber(GachaPoolData.AccumulateDrawCount) or 0
  local TakeRebateMaxDraws = tonumber(GachaPoolData.TakeRebateMaxDraws) or 0
  for _, Tier in ipairs(GachaPoolData.RebateTierList or {}) do
    local CountTrigger = tonumber(Tier.CountTrigger) or 0
    local RedDotDynamicId = tonumber(Tier.RedDotDynamicId) or 0
    if RedDotDynamicId > 0 then
      local bClaimable = TakeRebateMaxDraws < CountTrigger and AccumulateDrawCount >= CountTrigger
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Gacha_Rebate_Item, RedDotDynamicId, bClaimable, "GachaRedDot:RebateTierRefresh")
    end
  end
end

function s_CSM_G_GachaRedDot:_GetGachaPoolDataRef(PoolID)
  return self.GachaSystem and self.GachaSystem.PoolMap and self.GachaSystem.PoolMap[PoolID] or nil
end

function s_CSM_G_GachaRedDot:_CalculateRebateTierRedDotDynamicId(PoolID, CountTrigger)
  PoolID = tonumber(PoolID) or 0
  CountTrigger = tonumber(CountTrigger) or 0
  local bValidPoolID = PoolID > 0 and PoolID == math.floor(PoolID)
  local bValidCountTrigger = CountTrigger > 0 and CountTrigger <= REBATE_TIER_MAX_COUNT_TRIGGER and CountTrigger == math.floor(CountTrigger)
  if not bValidPoolID or not bValidCountTrigger then
    _SP.Logger.LogError("[GachaRedDot] _CalculateRebateTierRedDotDynamicId invalid PoolID:%s, CountTrigger:%s, valid CountTrigger range:1-%d", tostring(PoolID), tostring(CountTrigger), REBATE_TIER_MAX_COUNT_TRIGGER)
    return 0
  end
  return PoolID * REBATE_TIER_DYNAMIC_ID_MULTIPLIER + CountTrigger
end

function s_CSM_G_GachaRedDot:_BuildLink(ParentConfig, ParentDynamicId, ChildConfig, ChildDynamicId)
  self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
    {RedDotConfigType = ParentConfig, DynamicId = ParentDynamicId},
    {RedDotConfigType = ChildConfig, DynamicId = ChildDynamicId}
  })
end

function s_CSM_G_GachaRedDot:_DeactivatePoolRebateTierRedDots(PoolID)
  local PoolTierIdMap = self._PoolRebateTierRedDotIdMap[PoolID]
  if self.RedDotUIModule and PoolTierIdMap then
    for RedDotDynamicId, _ in pairs(PoolTierIdMap) do
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Gacha_Rebate_Item, RedDotDynamicId, false, "GachaRedDot:DeactivatePool")
    end
  end
  self._PoolRebateTierRedDotIdMap[PoolID] = nil
end

function s_CSM_G_GachaRedDot:_DeactivateAllRebateTierRedDots()
  if self.RedDotUIModule then
    for _, PoolTierIdMap in pairs(self._PoolRebateTierRedDotIdMap) do
      for RedDotDynamicId, _ in pairs(PoolTierIdMap) do
        self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Gacha_Rebate_Item, RedDotDynamicId, false, "GachaRedDot:DeactivateAll")
      end
    end
  end
  self._PoolRebateTierRedDotIdMap = {}
end

function s_CSM_G_GachaRedDot:GM_PrintRebateRedDotData(Params)
  if not self.RedDotUIModule or not self.GachaSystem then
    _SP.Logger.LogError("[GachaGM] GM_PrintRebateRedDotData dependency is nil")
    return
  end
  local PoolIDParam = type(Params) == "table" and Params[1] or Params
  if nil ~= PoolIDParam then
    local PoolID = tonumber(PoolIDParam) or 0
    if PoolID <= 0 then
      _SP.Logger.LogError("[GachaGM] GM_PrintRebateRedDotData invalid PoolID:%s", tostring(PoolIDParam))
      return
    end
    local GachaPoolData = self:_GetGachaPoolDataRef(PoolID)
    if not GachaPoolData then
      _SP.Logger.LogError("[GachaGM] GM_PrintRebateRedDotData PoolData is nil PoolID:%d", PoolID)
      return
    end
    self:_GMPrintPoolData(GachaPoolData)
    return
  end
  _SP.Logger.LogFormat("[GachaGM] GM_PrintRebateRedDotData print all pools PoolCount:%d", #self.GachaSystem.PoolList)
  for _, GachaPoolData in ipairs(self.GachaSystem.PoolList) do
    self:_GMPrintPoolData(GachaPoolData)
  end
end

function s_CSM_G_GachaRedDot:_GMPrintPoolData(GachaPoolData)
  local PoolID = tonumber(GachaPoolData.PoolID) or 0
  local AccumulateDrawCount = tonumber(GachaPoolData.AccumulateDrawCount) or 0
  local TakeRebateMaxDraws = tonumber(GachaPoolData.TakeRebateMaxDraws) or 0
  local bTabActive = self.RedDotUIModule:IsRedDotActive(RedDotClientConfigType.Gacha_Tab, PoolID)
  local bRebateActive = self.RedDotUIModule:IsRedDotActive(RedDotClientConfigType.Gacha_Rebate, PoolID)
  local RebateTierList = GachaPoolData.RebateTierList or {}
  _SP.Logger.LogFormat("[GachaGM] RebateRedDot PoolID:%d, AccumulateDrawCount:%d, TakeRebateMaxDraws:%d, GachaTabActive:%s, GachaRebateActive:%s, TierCount:%d", PoolID, AccumulateDrawCount, TakeRebateMaxDraws, tostring(bTabActive), tostring(bRebateActive), #RebateTierList)
  self:_GMPrintRedDotNodeState("Gacha_Tab", RedDotClientConfigType.Gacha_Tab, PoolID)
  self:_GMPrintRedDotNodeState("Gacha_Rebate", RedDotClientConfigType.Gacha_Rebate, PoolID)
  self:_GMPrintRedDotNodeState("Gacha_SelfSelect", RedDotClientConfigType.Gacha_SelfSelect, PoolID)
  self:_GMPrintGachaTabChildConfig()
  local TakeSelfSelectDraws = tonumber(GachaPoolData.TakeSelfSelectDraws) or 0
  local bIsTakeSelfSelectReward = GachaPoolData:IsSelfSelectClaimed()
  local bDataClaimable = GachaPoolData:IsSelfSelectClaimable()
  local bSelfSelectActive = self.RedDotUIModule:IsRedDotActive(RedDotClientConfigType.Gacha_SelfSelect, PoolID)
  local SelfSelectItemCount = #(GachaPoolData.SelfSelectItemList or {})
  _SP.Logger.LogFormat("[GachaGM] SelfSelectRedDot PoolID:%d, TakeSelfSelectDraws:%d, IsTakeSelfSelectReward:%s, SelfSelectItemCount:%d, DataClaimable:%s, ActualActive:%s", PoolID, TakeSelfSelectDraws, tostring(bIsTakeSelfSelectReward), SelfSelectItemCount, tostring(bDataClaimable), tostring(bSelfSelectActive))
  for _, Tier in ipairs(RebateTierList) do
    local CountTrigger = tonumber(Tier.CountTrigger) or 0
    local RedDotDynamicId = tonumber(Tier.RedDotDynamicId) or 0
    local bCalculatedActive = TakeRebateMaxDraws < CountTrigger and AccumulateDrawCount >= CountTrigger
    local bActualActive = RedDotDynamicId > 0 and self.RedDotUIModule:IsRedDotActive(RedDotClientConfigType.Gacha_Rebate_Item, RedDotDynamicId) or false
    _SP.Logger.LogFormat("[GachaGM] RebateRedDotTier PoolID:%d, CountTrigger:%d, RedDotDynamicId:%d, CalculatedActive:%s, ActualActive:%s", PoolID, CountTrigger, RedDotDynamicId, tostring(bCalculatedActive), tostring(bActualActive))
    self:_GMPrintRedDotNodeState("Gacha_Rebate_Item", RedDotClientConfigType.Gacha_Rebate_Item, RedDotDynamicId)
  end
end

function s_CSM_G_GachaRedDot:_GMPrintRedDotNodeState(Label, RedDotConfigType, DynamicId)
  local RedDotManager = _SP.UIManager.UIRedDotManager
  local Node = RedDotManager and RedDotManager:GetRedDotNodeByRedDotEnum(RedDotConfigType)
  local DynamicInfo = Node and Node.DynamicIdInContainer and Node.DynamicIdInContainer[DynamicId]
  local ParentNode = Node and Node.ParentNodeId and RedDotManager.NodeMap[Node.ParentNodeId]
  local NodeTypeDynamic = _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic
  local ImmediateRawCount = 0
  local ImmediateEffectiveCount = 0
  if Node and Node.NodeType == NodeTypeDynamic and DynamicInfo then
    local QueryContext = {}
    local DynamicState = RedDotManager:_BuildImmediateDynamicState(Node, QueryContext)
    ImmediateRawCount = DynamicState.RawCountMap[DynamicId] or 0
    ImmediateEffectiveCount = DynamicState.EffectiveCountMap[DynamicId] or 0
  end
  local ActualActive = self.RedDotUIModule:IsRedDotActive(RedDotConfigType, DynamicId)
  _SP.Logger.LogFormat("[GachaGM] RedDotNode Label:%s, ConfigType:%s, DynamicId:%s, NodeFound:%s, NodeEnum:%s, NodeType:%s, DataSource:%s, ParentNodeEnum:%s, NodeOwnCount:%s, NodeChildCount:%s, NodeEffectiveCount:%s, NodeSetCount:%s, NodeDirty:%s, NodeDisable:%s, DynamicFound:%s, ParentDynamicId:%s, OwnCount:%s, ChildCount:%s, EffectiveCount:%s, SetCount:%s, DynamicDirty:%s, DynamicDisable:%s, ImmediateRaw:%s, ImmediateEffective:%s, ActualActive:%s", tostring(Label), tostring(RedDotConfigType), tostring(DynamicId), tostring(nil ~= Node), tostring(Node and Node.NodeEnum), tostring(Node and Node.NodeType), tostring(Node and Node.DataSource), tostring(ParentNode and ParentNode.NodeEnum), tostring(Node and Node.OwnCount), tostring(Node and Node.ChildCount), tostring(Node and Node.EffectiveCount), tostring(Node and Node.SetCount), tostring(Node and Node.bIsDirty), tostring(Node and Node.bDisableNodeUpdate), tostring(nil ~= DynamicInfo), tostring(DynamicInfo and DynamicInfo.ParentDynamicId), tostring(DynamicInfo and DynamicInfo.OwnCount), tostring(DynamicInfo and DynamicInfo.ChildCount), tostring(DynamicInfo and DynamicInfo.EffectiveCount), tostring(DynamicInfo and DynamicInfo.SetCount), tostring(DynamicInfo and DynamicInfo.bIsDirty), tostring(DynamicInfo and DynamicInfo.bDisableNodeUpdate), tostring(ImmediateRawCount), tostring(ImmediateEffectiveCount), tostring(ActualActive))
end

function s_CSM_G_GachaRedDot:_GMPrintGachaTabChildConfig()
  local RedDotManager = _SP.UIManager.UIRedDotManager
  local TabNode = RedDotManager and RedDotManager:GetRedDotNodeByRedDotEnum(RedDotClientConfigType.Gacha_Tab)
  local ChildNodeIdMap = TabNode and TabNode.ChildNodeIdMap or {}
  
  local function HasChild(ConfigType)
    local ChildNode = RedDotManager and RedDotManager:GetRedDotNodeByRedDotEnum(ConfigType)
    return ChildNode and ChildNode.NodeId and ChildNodeIdMap[ChildNode.NodeId] == true or false
  end
  
  _SP.Logger.LogFormat("[GachaGM] GachaTabChildConfig TabNodeFound:%s, Rebate:%s, RebateItem:%s, SelfSelect:%s, ChildNodeCount:%d", tostring(nil ~= TabNode), tostring(HasChild(RedDotClientConfigType.Gacha_Rebate)), tostring(HasChild(RedDotClientConfigType.Gacha_Rebate_Item)), tostring(HasChild(RedDotClientConfigType.Gacha_SelfSelect)), TabNode and self:_GMCountMapEntries(ChildNodeIdMap) or 0)
end

function s_CSM_G_GachaRedDot:_GMCountMapEntries(Map)
  local Count = 0
  for _ in pairs(Map or {}) do
    Count = Count + 1
  end
  return Count
end

return s_CSM_G_GachaRedDot
