local lt_CSM_G_GachaPoolData = {}

local function CompareRebateTier(a, b)
  return a.CountTrigger < b.CountTrigger
end

local function NormalizeRewardArray(Value)
  if nil == Value then
    return {}
  end
  if type(Value) == "table" then
    return Value
  end
  return {Value}
end

function lt_CSM_G_GachaPoolData:OnConstruct()
  self.PoolID = 0
  self.bValid = false
  self.bUnlocked = true
  self.CurrencyIDs = {}
  self.CurrencyID = 0
  self.MoneyType = 0
  self.SingleCost = 0
  self.MultiCost = 0
  self.StartTime = 0
  self.EndTime = 0
  self.DailyDrawLimit = 0
  self.SSRDrawLeft = 0
  self.SSRGuaranteedDrawLeft = 0
  self.DisplaySSRDrawLeft = 0
  self.MaxDrawCount = 0
  self.AccumulateDrawCount = 0
  self.TakeRebateMaxDraws = 0
  self.TakeSelfSelectDraws = 0
  self.IsTakeSelfSelectReward = false
  self.SelfSelectItemList = {}
  self.RebateGroupId = 0
  self.RebateTierList = {}
end

function lt_CSM_G_GachaPoolData:UpdateByProto(MsgGachaPoolInfo, ItemTableReader)
  if not MsgGachaPoolInfo or type(MsgGachaPoolInfo) ~= "table" then
    _SP.Logger.LogError("[Gacha] lt_CSM_G_GachaPoolData:UpdateByProto MsgGachaPoolInfo is nil or not a table")
    return
  end
  self.PoolID = MsgGachaPoolInfo.pool_id or 0
  self.bValid = 0 == MsgGachaPoolInfo.ret or 1 == MsgGachaPoolInfo.ret
  self.bUnlocked = 1 ~= MsgGachaPoolInfo.ret
  self.CurrencyIDs = {}
  if MsgGachaPoolInfo.currency_id then
    for _, CurrencyID in ipairs(MsgGachaPoolInfo.currency_id) do
      CurrencyID = tonumber(CurrencyID) or 0
      if CurrencyID > 0 then
        self.CurrencyIDs[#self.CurrencyIDs + 1] = CurrencyID
      end
    end
  end
  self.CurrencyID = self.CurrencyIDs[1] or 0
  self.MoneyType = 0
  if self.CurrencyID > 0 and ItemTableReader then
    self.MoneyType = ItemTableReader:GetItemMoneyType(self.CurrencyID) or 0
  end
  self.SingleCost = MsgGachaPoolInfo.single_cost or 0
  self.MultiCost = MsgGachaPoolInfo.mult_cost or 0
  self.StartTime = MsgGachaPoolInfo.start_time or 0
  self.EndTime = MsgGachaPoolInfo.end_time or 0
  self.DailyDrawLimit = MsgGachaPoolInfo.daily_draw_limit or 0
  self.SSRDrawLeft = MsgGachaPoolInfo.ssr_trigger_left_draw or 0
  self.SSRGuaranteedDrawLeft = MsgGachaPoolInfo.ssrup_trigger_left_draw or 0
  if self.SSRGuaranteedDrawLeft > 0 then
    self.DisplaySSRDrawLeft = self.SSRGuaranteedDrawLeft
  else
    self.DisplaySSRDrawLeft = self.SSRDrawLeft
  end
  self.MaxDrawCount = MsgGachaPoolInfo.max_draw_count or 0
  self.AccumulateDrawCount = MsgGachaPoolInfo.accumulate_draw_count or 0
  self.TakeRebateMaxDraws = MsgGachaPoolInfo.take_rebate_max_draws or 0
  self.TakeSelfSelectDraws = MsgGachaPoolInfo.take_self_select_draws or 0
  self.IsTakeSelfSelectReward = MsgGachaPoolInfo.is_take_self_select_reward == true or 1 == MsgGachaPoolInfo.is_take_self_select_reward
  self.SelfSelectItemList = {}
  if MsgGachaPoolInfo.self_select_item_list then
    for _, ItemID in ipairs(MsgGachaPoolInfo.self_select_item_list) do
      ItemID = tonumber(ItemID) or 0
      if ItemID > 0 then
        self.SelfSelectItemList[#self.SelfSelectItemList + 1] = ItemID
      end
    end
  end
end

function lt_CSM_G_GachaPoolData:UpdateRebateConfigByConfig(C_GachaTableRow)
  self.RebateGroupId = 0
  self.RebateTierList = {}
  if C_GachaTableRow then
    self.RebateGroupId = C_GachaTableRow.RebateGroupId or 0
  end
  if self.RebateGroupId <= 0 then
    return
  end
  local RebateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaRebateTable)
  if not RebateTable then
    _SP.Logger.LogCfgError("C_GachaRebateTable", self.RebateGroupId, nil, "[Gacha] lt_CSM_G_GachaPoolData:UpdateRebateConfigByConfig RebateTable is nil GroupId:%d", self.RebateGroupId)
    return
  end
  for _, RebateRow in pairs(RebateTable) do
    local GroupId = tonumber(RebateRow.GroupId) or 0
    if GroupId == self.RebateGroupId then
      local Tier = {
        CountTrigger = tonumber(RebateRow.CountTrigger) or 0,
        Rewards = {}
      }
      local ItemIDs = NormalizeRewardArray(RebateRow.TriggerRewardItemid)
      local ItemCounts = NormalizeRewardArray(RebateRow.TriggerRewardItemCount)
      local RewardCount = math.min(#ItemIDs, #ItemCounts)
      for i = 1, RewardCount do
        local ItemID = tonumber(ItemIDs[i]) or 0
        local ItemCount = tonumber(ItemCounts[i]) or 0
        if ItemID > 0 and ItemCount > 0 then
          Tier.Rewards[#Tier.Rewards + 1] = {ItemID = ItemID, ItemCount = ItemCount}
        else
          _SP.Logger.LogWarn("[Gacha] lt_CSM_G_GachaPoolData:UpdateRebateConfigByConfig invalid reward GroupId:%d, CountTrigger:%d, index:%d", self.RebateGroupId, Tier.CountTrigger, i)
        end
      end
      if Tier.CountTrigger > 0 and #Tier.Rewards > 0 then
        self.RebateTierList[#self.RebateTierList + 1] = Tier
      end
    end
  end
  table.sort(self.RebateTierList, CompareRebateTier)
end

function lt_CSM_G_GachaPoolData:Clone()
  local CloneData = _SP.DeepCopyTable(self, {})
  setmetatable(CloneData, getmetatable(self))
  return CloneData
end

function lt_CSM_G_GachaPoolData:HasMaxDrawCount()
  return self.MaxDrawCount and self.MaxDrawCount > 0
end

function lt_CSM_G_GachaPoolData:IsUnlocked()
  return self.bUnlocked ~= false
end

function lt_CSM_G_GachaPoolData:GetRemainingDrawCount()
  if not self:HasMaxDrawCount() then
    return -1
  end
  local Remain = self.MaxDrawCount - self.AccumulateDrawCount
  if Remain < 0 then
    Remain = 0
  end
  return Remain
end

function lt_CSM_G_GachaPoolData:GetCostByDrawCount(DrawCount)
  if DrawCount > 1 then
    return self.MultiCost
  end
  return self.SingleCost
end

function lt_CSM_G_GachaPoolData:GetRebateTierList()
  return _SP.DeepCopyTable(self.RebateTierList, {})
end

function lt_CSM_G_GachaPoolData:IsRebateTierReached(CountTrigger)
  return CountTrigger > 0 and CountTrigger <= self.AccumulateDrawCount
end

function lt_CSM_G_GachaPoolData:IsRebateTierClaimed(CountTrigger)
  return CountTrigger > 0 and CountTrigger <= self.TakeRebateMaxDraws
end

function lt_CSM_G_GachaPoolData:GetMaxClaimableRebateCount()
  local MaxClaimable = 0
  for _, Tier in ipairs(self.RebateTierList) do
    if self:IsRebateTierReached(Tier.CountTrigger) and not self:IsRebateTierClaimed(Tier.CountTrigger) then
      MaxClaimable = Tier.CountTrigger
    end
  end
  return MaxClaimable
end

function lt_CSM_G_GachaPoolData:GetMaxRebateCountTrigger()
  local MaxCountTrigger = 0
  if #self.RebateTierList > 0 then
    MaxCountTrigger = self.RebateTierList[#self.RebateTierList].CountTrigger
  end
  return MaxCountTrigger
end

function lt_CSM_G_GachaPoolData:HasSelfSelect()
  return self.TakeSelfSelectDraws > 0 and #self.SelfSelectItemList > 0
end

function lt_CSM_G_GachaPoolData:HasRebate()
  return #self.RebateTierList > 0
end

function lt_CSM_G_GachaPoolData:IsSelfSelectClaimed()
  return self.IsTakeSelfSelectReward or false
end

function lt_CSM_G_GachaPoolData:IsSelfSelectClaimable()
  return self:HasSelfSelect() and not self:IsSelfSelectClaimed() and self.AccumulateDrawCount >= self.TakeSelfSelectDraws
end

function lt_CSM_G_GachaPoolData:GetSelfSelectItemList()
  return _SP.DeepCopyTable(self.SelfSelectItemList, {})
end

return lt_CSM_G_GachaPoolData
