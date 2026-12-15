local s_UINT_FNW_Gacha = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_Gacha:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_Get_Pool_Info_Ack.cmd, self, self.FakeResponse_GetPoolInfo)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_Gacha_Result.cmd, self, self.FakeResponse_DoGacha)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_GACHA_REBATE_CLAIM_RSP.cmd, self, self.FakeResponse_RebateClaim)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_GACHA_SELF_SELECT_CLAIM_RSP.cmd, self, self.FakeResponse_SelfSelectClaim)
end

function s_UINT_FNW_Gacha:OnInitialize()
  self.PreciousAwardFNW = self.ParentSubModule:GetSubModuleSystem("PreciousAward")
  if self.PreciousAwardFNW == nil then
    _SP.Logger.LogError("s_UINT_FNW_Gacha:OnInitialize PreciousAward FNW not found")
  end
  self._PoolList = {}
  self._PoolItemPools = {}
  self._PoolPityInit = {}
  self._DrawCounters = {}
  self._ObtainedItemIDs = {}
  local C_GachaTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaTable)
  if nil == C_GachaTable then
    _SP.Logger.LogCfgError("C_GachaTable", nil, nil, "s_UINT_FNW_Gacha:OnInitialize C_GachaTable not found")
    return
  end
  for _, row in pairs(C_GachaTable) do
    local bIsPermanent = self:_IsPermanentGachaType(row.GachaTypeShare)
    local CurrencyIDs
    local MultiCost = 10
    local MaxDrawCount = 0
    if row.ID == 4001 then
      CurrencyIDs = {21100001}
      MultiCost = 8
      MaxDrawCount = 50
    elseif bIsPermanent then
      CurrencyIDs = {21100001, 21100004}
    else
      CurrencyIDs = {21100002}
    end
    local SSRDrawLeft = 80
    local SSRUpDrawLeft = 0
    if not bIsPermanent then
      if 1 == row.PoolType then
        SSRUpDrawLeft = 100
      else
        SSRUpDrawLeft = 80
      end
    end
    local InitialDrawCount = row.ID == 1001 and 90 or 0
    self._PoolList[#self._PoolList + 1] = {
      ret = 0,
      pool_id = row.ID,
      activity_id = 0,
      currency_id = CurrencyIDs,
      single_cost = 1,
      mult_cost = MultiCost,
      start_time = 0,
      end_time = 0,
      daily_draw_limit = 0,
      ssr_trigger_left_draw = SSRDrawLeft,
      ssrup_trigger_left_draw = SSRUpDrawLeft,
      max_draw_count = MaxDrawCount,
      take_rebate_max_draws = 0,
      take_self_select_draws = 10,
      is_take_self_select_reward = false,
      self_select_item_list = self:_CollectPoolDetailItems(row.DetailSSRItems),
      accumulate_draw_count = InitialDrawCount
    }
    local SSRItems = self:_CollectPoolDetailItems(row.DetailSSRItems)
    local SRItems = self:_CollectPoolDetailItems(row.DetailSRItems)
    local RItems = self:_CollectPoolDetailItems(row.DetailRItems)
    self._PoolItemPools[row.ID] = {
      SSR = SSRItems,
      SR = SRItems,
      R = RItems
    }
    self._PoolPityInit[row.ID] = {SSRDrawLeft = SSRDrawLeft, SSRUpDrawLeft = SSRUpDrawLeft}
    self._DrawCounters[row.ID] = InitialDrawCount
  end
end

function s_UINT_FNW_Gacha:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_Get_Pool_Info_Ack.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_Gacha_Result.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_GACHA_REBATE_CLAIM_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_GACHA_SELF_SELECT_CLAIM_RSP.cmd)
  self._ObtainedItemIDs = nil
end

function s_UINT_FNW_Gacha:FakeResponse_GetPoolInfo(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Gacha:FakeResponse_GetPoolInfo")
  local msg = {
    result = 0,
    pool_info = self._PoolList,
    is_first_gacha = true,
    is_first_mult = true
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_Gacha:FakeResponse_DoGacha(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Gacha:FakeResponse_DoGacha")
  if nil == body or type(body.pool_id) ~= "number" or body.pool_id <= 0 then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:FakeResponse_DoGacha invalid body / pool_id")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local PoolData = self:_FindPoolDataRef(body.pool_id)
  if nil == PoolData then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:FakeResponse_DoGacha pool not found pool_id=%d", body.pool_id)
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local DrawCount = body.is_mult and 10 or 1
  local Cost = body.is_mult and PoolData.mult_cost or PoolData.single_cost
  local Items = {}
  if nil ~= self.PreciousAwardFNW then
    Items = self:_BuildMockGachaItems(body.pool_id, DrawCount)
    if #Items > 0 then
      self.PreciousAwardFNW:NotifyPreciousAward(Items, _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD)
    end
  end
  self._DrawCounters[body.pool_id] = (self._DrawCounters[body.pool_id] or 0) + DrawCount
  PoolData.accumulate_draw_count = (PoolData.accumulate_draw_count or 0) + DrawCount
  PoolData.ssr_trigger_left_draw = math.max(0, PoolData.ssr_trigger_left_draw - DrawCount)
  PoolData.ssrup_trigger_left_draw = math.max(0, PoolData.ssrup_trigger_left_draw - DrawCount)
  if self:_IsGotSSR(body.pool_id, Items) then
    local PityInit = self._PoolPityInit[body.pool_id]
    if PityInit then
      PoolData.ssr_trigger_left_draw = PityInit.SSRDrawLeft
      PoolData.ssrup_trigger_left_draw = PityInit.SSRUpDrawLeft
      _SP.Logger.LogFormat("s_UINT_FNW_Gacha:FakeResponse_DoGacha got SSR, reset pity pool_id=%d ssr=%d ssrup=%d", body.pool_id, PityInit.SSRDrawLeft, PityInit.SSRUpDrawLeft)
    end
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    cost = {
      item_id = PoolData.currency_id[1] or 0,
      count = Cost
    },
    pool_info = {PoolData}
  })
end

function s_UINT_FNW_Gacha:FakeResponse_RebateClaim(lua_obj, callback, body)
  if nil == body or type(body.pool_id) ~= "number" or body.pool_id <= 0 then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:FakeResponse_RebateClaim invalid body / pool_id")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local PoolData = self:_FindPoolDataRef(body.pool_id)
  if nil == PoolData then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:FakeResponse_RebateClaim pool not found pool_id=%d", body.pool_id)
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local CountTrigger = tonumber(body.count_trigger) or 0
  if CountTrigger > 0 then
    PoolData.take_rebate_max_draws = CountTrigger
  end
  _SP.Logger.LogFormat("s_UINT_FNW_Gacha:FakeResponse_RebateClaim pool_id=%d count_trigger=%d", body.pool_id, CountTrigger)
  self.ParentSubModule:Call(lua_obj, callback, {result = 0})
end

function s_UINT_FNW_Gacha:FakeResponse_SelfSelectClaim(lua_obj, callback, body)
  if nil == body or type(body.pool_id) ~= "number" or body.pool_id <= 0 then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:FakeResponse_SelfSelectClaim invalid body / pool_id")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local PoolData = self:_FindPoolDataRef(body.pool_id)
  if nil == PoolData then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:FakeResponse_SelfSelectClaim pool not found pool_id=%d", body.pool_id)
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  PoolData.is_take_self_select_reward = true
  _SP.Logger.LogFormat("s_UINT_FNW_Gacha:FakeResponse_SelfSelectClaim pool_id=%d selected_item_id=%d", body.pool_id, body.selected_item_id or 0)
  self.ParentSubModule:Call(lua_obj, callback, {result = 0})
end

function s_UINT_FNW_Gacha:_IsPermanentGachaType(GachaType)
  local GachaTypeConfig = _SP.DataManager.DataEnumTypeConfig.GachaType
  GachaType = tonumber(GachaType) or 0
  return GachaType == GachaTypeConfig.Character or GachaType == GachaTypeConfig.Motive or GachaType == GachaTypeConfig.Newbie
end

function s_UINT_FNW_Gacha:SetPoolCostItem(pool_id, cost_item_id)
  if nil == cost_item_id or tonumber(cost_item_id) <= 0 then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:SetPoolCostItem invalid pool_id=%d cost_item_id=%s", pool_id, tostring(cost_item_id))
    return false
  end
  return self:SetPoolCostItems(pool_id, {
    tonumber(cost_item_id)
  })
end

function s_UINT_FNW_Gacha:SetPoolCostItems(pool_id, cost_item_ids, single_cost, mult_cost)
  local PoolData = self:_FindPoolDataRef(pool_id)
  if nil == PoolData or type(cost_item_ids) ~= "table" then
    _SP.Logger.LogWarn("s_UINT_FNW_Gacha:SetPoolCostItems invalid pool_id=%d cost_item_ids_type=%s", pool_id, type(cost_item_ids))
    return false
  end
  local CostItemIDs = {}
  for _, CostItemID in ipairs(cost_item_ids) do
    CostItemIDs[#CostItemIDs + 1] = tonumber(CostItemID) or 0
  end
  if nil ~= single_cost then
    single_cost = tonumber(single_cost) or 0
    if single_cost <= 0 then
      _SP.Logger.LogWarn("s_UINT_FNW_Gacha:SetPoolCostItems invalid single_cost=%s", tostring(single_cost))
      return false
    end
    PoolData.single_cost = single_cost
  end
  if nil ~= mult_cost then
    mult_cost = tonumber(mult_cost) or 0
    if mult_cost <= 0 then
      _SP.Logger.LogWarn("s_UINT_FNW_Gacha:SetPoolCostItems invalid mult_cost=%s", tostring(mult_cost))
      return false
    end
    PoolData.mult_cost = mult_cost
  end
  PoolData.currency_id = CostItemIDs
  _SP.Logger.LogFormat("s_UINT_FNW_Gacha:SetPoolCostItems pool_id=%d item_count=%d single_cost=%d mult_cost=%d", pool_id, #CostItemIDs, PoolData.single_cost, PoolData.mult_cost)
  return true
end

function s_UINT_FNW_Gacha:_CollectPoolDetailItems(ItemIDs)
  local Items = {}
  if nil == ItemIDs then
    return Items
  end
  for _, ItemID in pairs(ItemIDs) do
    Items[#Items + 1] = ItemID
  end
  return Items
end

function s_UINT_FNW_Gacha:_FindPoolDataRef(pool_id)
  for _, PoolData in ipairs(self._PoolList) do
    if PoolData.pool_id == pool_id then
      return PoolData
    end
  end
  return nil
end

function s_UINT_FNW_Gacha:_IsGotSSR(pool_id, Items)
  local PoolPools = self._PoolItemPools[pool_id]
  if nil == PoolPools or nil == PoolPools.SSR or nil == Items then
    return false
  end
  for _, Item in ipairs(Items) do
    local ItemID = Item.item_id or 0
    for _, SSRID in ipairs(PoolPools.SSR) do
      if ItemID == SSRID then
        return true
      end
    end
  end
  return false
end

function s_UINT_FNW_Gacha:_BuildMockPreciousAward(ItemID)
  local bIsNew = not self._ObtainedItemIDs[ItemID]
  self._ObtainedItemIDs[ItemID] = true
  return self.PreciousAwardFNW:BuildPreciousAward(ItemID, bIsNew, {}, {})
end

function s_UINT_FNW_Gacha:_BuildMockGachaItems(pool_id, draw_count)
  local PoolPools = self._PoolItemPools[pool_id]
  if nil == PoolPools or nil == self.PreciousAwardFNW then
    return {}
  end
  local Items = {}
  if draw_count <= 1 then
    local ItemID = self:_PickItemRandom(PoolPools.R)
    if ItemID > 0 then
      Items[#Items + 1] = self:_BuildMockPreciousAward(ItemID)
    end
    return Items
  end
  for _ = 1, 3 do
    local ItemID = self:_PickItemRandom(PoolPools.SR)
    if ItemID > 0 then
      Items[#Items + 1] = self:_BuildMockPreciousAward(ItemID)
    end
  end
  for _ = 1, 2 do
    local SSRItemID = self:_PickItemRandom(PoolPools.SSR)
    if SSRItemID > 0 then
      Items[#Items + 1] = self:_BuildMockPreciousAward(SSRItemID)
    end
  end
  for _ = 1, 5 do
    local ItemID = self:_PickItemRandom(PoolPools.R)
    if ItemID > 0 then
      Items[#Items + 1] = self:_BuildMockPreciousAward(ItemID)
    end
  end
  return Items
end

function s_UINT_FNW_Gacha:_PickItemRandom(Pool)
  if nil == Pool or 0 == #Pool then
    return 0
  end
  return Pool[math.random(1, #Pool)]
end

return s_UINT_FNW_Gacha
