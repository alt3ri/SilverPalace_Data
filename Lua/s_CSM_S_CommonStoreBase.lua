local s_CSM_S_CommonStoreBase = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreV2/ModuleSystem/s_CSM_S_StoreBaseCore")
local StoreGoodsDataClass = require("Module/CommonSubModule/SubModule_StoreV2/ModuleSystem/Utils/StoreGoodsDataClass")

local function _SortGoodsByStateThenWeight(a, b)
  if a._State ~= b._State then
    return a._State < b._State
  end
  return a._SortWeight < b._SortWeight
end

function s_CSM_S_CommonStoreBase:_GetLogTag()
  return "s_CSM_S_CommonStoreBase"
end

function s_CSM_S_CommonStoreBase:_GetChargeType()
  _SP.Logger.LogError("s_CSM_S_CommonStoreBase:_GetChargeType NOT overridden by subclass")
  return nil
end

function s_CSM_S_CommonStoreBase:_GetStoreTableType()
  _SP.Logger.LogError("s_CSM_S_CommonStoreBase:_GetStoreTableType NOT overridden by subclass")
  return nil
end

function s_CSM_S_CommonStoreBase:_OnPostConstruct()
  self._GoodsList = {}
  self._GoodsCount = 0
  _SP.Logger.LogFormat("%s:_OnPostConstruct storage inited", self._LogTag)
end

function s_CSM_S_CommonStoreBase:_RebuildGoods(rawList)
  self:_ClearGoods()
  if nil == rawList then
    _SP.Logger.LogWarn("%s:_RebuildGoods rawList is nil, cleared to empty", self._LogTag)
    return
  end
  for k, v in pairs(rawList) do
    local goodsInfo = self:_ParseOne(v)
    if nil ~= goodsInfo then
      self._GoodsList[goodsInfo.GoodsId] = goodsInfo
      self._GoodsCount = self._GoodsCount + 1
    end
  end
  _SP.Logger.LogFormat("%s:_RebuildGoods done count[%s]", self._LogTag, tostring(self._GoodsCount))
  _SP.Logger.LogTable(self._LogTag .. ":_RebuildGoods GoodsList", self._GoodsList)
end

function s_CSM_S_CommonStoreBase:_ClearGoods()
  self._GoodsList = {}
  self._GoodsCount = 0
  _SP.Logger.LogFormat("%s:_ClearGoods done", self._LogTag)
end

function s_CSM_S_CommonStoreBase:_GetGoodsForBuy(goodsID)
  local goodsInfo = self._GoodsList[goodsID]
  if nil == goodsInfo then
    _SP.Logger.LogError("%s:_GetGoodsForBuy goods not found id[%s]", self._LogTag, tostring(goodsID))
  end
  return goodsInfo
end

function s_CSM_S_CommonStoreBase:GetGoodsList()
  _SP.Logger.LogFormat("%s:GetGoodsList count[%s]", self._LogTag, tostring(self._GoodsCount))
  return _SP.SPUtil.MakeDeepConst(self._GoodsList)
end

function s_CSM_S_CommonStoreBase:GetGoodsByID(goodsID)
  local one = self._GoodsList[goodsID]
  if nil == one then
    _SP.Logger.LogWarn("%s:GetGoodsByID not found id[%s]", self._LogTag, tostring(goodsID))
    return nil
  end
  _SP.Logger.LogFormat("%s:GetGoodsByID hit id[%s]", self._LogTag, tostring(goodsID))
  return _SP.SPUtil.MakeDeepConst(one)
end

function s_CSM_S_CommonStoreBase:_OnPostInitialize()
  self.StoreTableType = self:_GetStoreTableType()
  _SP.Logger.LogFormat("%s:_OnPostInitialize StoreTableType[%s]", self._LogTag, tostring(self.StoreTableType))
end

function s_CSM_S_CommonStoreBase:_GetBagData()
  local PDD = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PDD then
    _SP.Logger.LogWarn("%s:_GetBagData PlayerDetailDataModule is nil", self._LogTag)
    return nil
  end
  local BagData = PDD:GetSubModuleSystem("BagData")
  if not BagData then
    _SP.Logger.LogWarn("%s:_GetBagData BagData system is nil", self._LogTag)
  end
  return BagData
end

function s_CSM_S_CommonStoreBase:_ParseOne(raw)
  local goodsInfo = StoreGoodsDataClass.New(raw)
  goodsInfo.ChargeType = self.ChargeType
  if self:_IsGoodsSoldOut(goodsInfo) then
    local SoldOutEnum = _SP.DataManager.DataEnumTypeConfig.SoldOutDisplayType
    local cfg = _SP.DataManager:GetTableRowByID(self.StoreTableType, goodsInfo.GoodsId)
    local soldOutDisplay = cfg and cfg.Sold_Out_Display or SoldOutEnum.Disappear
    if soldOutDisplay == SoldOutEnum.Disappear then
      _SP.Logger.LogFormat("%s:_ParseOne sold out & Disappear, filter id[%s]", self._LogTag, tostring(goodsInfo.GoodsId))
      return nil
    end
  end
  local FiatType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency
  if raw.currency_type == FiatType then
    local Payment = self:_GetPayment()
    if Payment then
      local payID = goodsInfo.IsDiscount and goodsInfo.DiscountPrice or goodsInfo.CurrencyItemID
      local payGoodsInfo = Payment:GetGoodsInfo(payID)
      if payGoodsInfo then
        goodsInfo.CurrencyRealPrice = Payment:GetGoodsPrice(payID) or 0
      else
        _SP.Logger.LogWarn("%s:_ParseOne fiat goods id[%s] payID[%s] GetGoodsInfo nil, real price fallback 0", self._LogTag, tostring(goodsInfo.GoodsId), tostring(payID))
        goodsInfo.CurrencyRealPrice = 0
      end
      goodsInfo.CurrencyShowType = Payment:GetCurrencySymbol().ShowSymbol
      local fakePrice = tonumber(goodsInfo.FakeOriginalPrice) or 0
      if fakePrice > 0 then
        local formattedPrice = Payment:GetFormattedPrice(fakePrice)
        if formattedPrice then
          goodsInfo.FakeOriginalPrice = formattedPrice
        end
      end
      goodsInfo.OriginalPrice = goodsInfo.price or 0
    end
  end
  return goodsInfo
end

function s_CSM_S_CommonStoreBase:_GetPayID(goodsID)
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return nil
  end
  if goodsInfo.IsDiscount then
    local discountPayID = goodsInfo.DiscountPrice
    if discountPayID and discountPayID > 0 then
      return discountPayID
    end
    _SP.Logger.LogWarn("%s:_GetPayID discount pay id invalid id[%s] raw[%s], block pay", self._LogTag, tostring(goodsInfo.GoodsId), tostring(goodsInfo.DiscountPrice))
    return nil
  end
  return goodsInfo.CurrencyItemID
end

function s_CSM_S_CommonStoreBase:_IsGoodsValidForBuy(goodsID)
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return false
  end
  local FiatType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency
  if goodsInfo.CurrencyType ~= FiatType then
    _SP.Logger.LogError("%s:_IsGoodsValidForBuy currency_type mismatch id[%s] type[%s] not fiat, use BuyItemGoods", self._LogTag, tostring(goodsInfo.GoodsId), tostring(goodsInfo.CurrencyType))
    return false
  end
  if goodsInfo.SystemDisable then
    _SP.Logger.LogWarn("%s:_IsGoodsValidForBuy goods system disabled id[%s]", self._LogTag, tostring(goodsInfo.GoodsId))
    self:ShowErrorMsg(_SP.MsgEnum.EnmTextCode.ENM_TEXT_SYSTEM_DISABLED_BY_ADMIN)
    return false
  end
  return true
end

function s_CSM_S_CommonStoreBase:_ReqGoodsList()
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("%s:_ReqGoodsList skip, not net mode", self._LogTag)
    return false
  end
  local MsgBody = {}
  MsgBody.charge_type = self.ChargeType
  _SP.Logger.LogFormat("%s:_ReqGoodsList send LIST_REQ charge_type[%s]", self._LogTag, tostring(self.ChargeType))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_STORE_GOODS_LIST_REQ, MsgBody, true)
  return true
end

function s_CSM_S_CommonStoreBase:_RegisterNetHandlers()
  self._NetHandlerListRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_STORE_GOODS_LIST_RSP.cmd, self, self.OnRecvGoodsList)
  self._NetHandlerListNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_STORE_GOODS_LIST_NTF.cmd, self, self.OnRecvGoodsListNtf)
  self._NetHandlerConfReload = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_STORE_CONF_RELOAD_NTF.cmd, self, self.OnRecvConfReload)
  self._NetHandlerBuyRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_STORE_GOODS_BUY_RSP.cmd, self, self.OnRecvGoodsBuy)
  _SP.Logger.LogFormat("%s:_RegisterNetHandlers register 4 net handlers done", self._LogTag)
end

function s_CSM_S_CommonStoreBase:_UnRegisterNetHandlers()
  if self._NetHandlerListRsp then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerListRsp)
    self._NetHandlerListRsp = nil
  end
  if self._NetHandlerListNtf then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerListNtf)
    self._NetHandlerListNtf = nil
  end
  if self._NetHandlerConfReload then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerConfReload)
    self._NetHandlerConfReload = nil
  end
  if self._NetHandlerBuyRsp then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerBuyRsp)
    self._NetHandlerBuyRsp = nil
  end
  _SP.Logger.LogFormat("%s:_UnRegisterNetHandlers done", self._LogTag)
end

function s_CSM_S_CommonStoreBase:OnRecvGoodsList(Msg)
  if Msg.charge_type ~= self.ChargeType then
    _SP.Logger.LogFormat("%s:OnRecvGoodsList ignore, charge_type[%s] ~= self.ChargeType[%s]", self._LogTag, tostring(Msg.charge_type), tostring(self.ChargeType))
    return
  end
  if 0 ~= Msg.result then
    _SP.Logger.LogError("%s:OnRecvGoodsList result = %q", self._LogTag, _SP.NetWork:GetErrorMessage(Msg.result))
    return
  end
  _SP.Logger.LogFormat("%s:OnRecvGoodsList ok charge_type[%s] goodsCount[%s]", self._LogTag, tostring(Msg.charge_type), tostring(Msg.goods and #Msg.goods or 0))
  self:_RebuildGoods(Msg.goods)
  self:_NotifyGoodsRefreshed()
end

function s_CSM_S_CommonStoreBase:OnRecvGoodsListNtf(Msg)
  if Msg.charge_type ~= self.ChargeType then
    _SP.Logger.LogFormat("%s:OnRecvGoodsListNtf ignore, charge_type[%s] ~= self.ChargeType[%s]", self._LogTag, tostring(Msg.charge_type), tostring(self.ChargeType))
    return
  end
  if not self.bActive then
    return
  end
  _SP.Logger.LogFormat("%s:OnRecvGoodsListNtf charge_type[%s] goodsCount[%s]", self._LogTag, tostring(Msg.charge_type), tostring(Msg.goods and #Msg.goods or 0))
  self:_RebuildGoods(Msg.goods)
  self:_NotifyGoodsChanged()
end

function s_CSM_S_CommonStoreBase:OnRecvConfReload()
  local Payment = self:_GetPayment()
  if nil == Payment then
    return
  end
  Payment:QueryPayProductInfo()
  _SP.Logger.LogFormat("%s:OnRecvConfReload active, re-request goods list", self._LogTag)
end

function s_CSM_S_CommonStoreBase:OnRecvGoodsBuy(Msg)
  if Msg.charge_type ~= self.ChargeType then
    _SP.Logger.LogFormat("%s:OnRecvGoodsBuy ignore, charge_type[%s] ~= self.ChargeType[%s]", self._LogTag, tostring(Msg.charge_type), tostring(self.ChargeType))
    return
  end
  if 0 ~= Msg.result then
    self:ShowErrorMsg(Msg.result)
    _SP.Logger.LogError("%s:OnRecvGoodsBuy failed result = %q", self._LogTag, _SP.NetWork:GetErrorMessage(Msg.result))
  end
  _SP.Logger.LogFormat("%s:OnRecvGoodsBuy ok id[%s] num[%s]", self._LogTag, tostring(Msg.id), tostring(Msg.num))
  self:_NotifyShipped(Msg.result, Msg.id, Msg.num)
end

function s_CSM_S_CommonStoreBase:_IsGoodsSoldOut(goods)
  local Unlimited = _SP.DataManager.DataEnumTypeConfig.StoreLimitType.Unlimited
  return goods.LimitType ~= Unlimited and (goods.RemainingCount or 0) <= 0
end

function s_CSM_S_CommonStoreBase:_CalcGoodsSortState(goods)
  if self:_IsGoodsSoldOut(goods) then
    return 2
  end
  if goods.RequirementMet == false then
    return 1
  end
  return 0
end

function s_CSM_S_CommonStoreBase:GetGoodsGroupedByTab()
  _SP.Logger.LogFormat("%s:GetGoodsGroupedByTab enter count[%s]", self._LogTag, tostring(self._GoodsCount))
  local buckets = {}
  local missCount = 0
  for id, goods in pairs(self._GoodsList) do
    local cfg = _SP.DataManager:GetTableRowByID(self.StoreTableType, id)
    if nil == cfg then
      missCount = missCount + 1
      _SP.Logger.LogWarn("%s:GetGoodsGroupedByTab config miss id[%s], skip", self._LogTag, tostring(id))
    else
      local tab = cfg.Secondary_Tab
      local weight = cfg.Sort_Weight or 0
      local bucket = buckets[tab]
      if nil == bucket then
        bucket = {}
        buckets[tab] = bucket
      end
      local state = self:_CalcGoodsSortState(goods)
      bucket[#bucket + 1] = {
        _State = state,
        _SortWeight = weight,
        Goods = goods
      }
      _SP.Logger.LogFormat("%s:GetGoodsGroupedByTab id[%s] tab[%s] state[%s] weight[%s]", self._LogTag, tostring(id), tostring(tab), tostring(state), tostring(weight))
    end
  end
  local result = {}
  for tab, bucket in pairs(buckets) do
    table.sort(bucket, _SortGoodsByStateThenWeight)
    local sorted = {}
    for i = 1, #bucket do
      sorted[i] = bucket[i].Goods
    end
    result[tab] = sorted
    _SP.Logger.LogFormat("%s:GetGoodsGroupedByTab tab[%s] size[%s]", self._LogTag, tostring(tab), tostring(#sorted))
  end
  _SP.Logger.LogFormat("%s:GetGoodsGroupedByTab done miss[%s]", self._LogTag, tostring(missCount))
  return _SP.SPUtil.MakeDeepConst(result)
end

function s_CSM_S_CommonStoreBase:GetGoodsBySubTab(subStoreID)
  _SP.Logger.LogFormat("%s:GetGoodsBySubTab enter subStoreID[%s]", self._LogTag, tostring(subStoreID))
  local bucket = {}
  for id, goods in pairs(self._GoodsList) do
    local cfg = _SP.DataManager:GetTableRowByID(self.StoreTableType, id)
    if nil ~= cfg and cfg.Secondary_Tab == subStoreID then
      bucket[#bucket + 1] = {
        _State = self:_CalcGoodsSortState(goods),
        _SortWeight = cfg.Sort_Weight or 0,
        Goods = goods
      }
    end
  end
  table.sort(bucket, _SortGoodsByStateThenWeight)
  local sorted = {}
  for i = 1, #bucket do
    sorted[i] = bucket[i].Goods
  end
  _SP.Logger.LogFormat("%s:GetGoodsBySubTab subStoreID[%s] size[%s]", self._LogTag, tostring(subStoreID), tostring(#sorted))
  return _SP.SPUtil.MakeDeepConst(sorted)
end

function s_CSM_S_CommonStoreBase:BuyItemGoods(goodsID, num)
  _SP.Logger.LogFormat("%s:BuyItemGoods enter goodsID[%s] num[%s]", self._LogTag, tostring(goodsID), tostring(num))
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return false
  end
  local FiatType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency
  if goodsInfo.CurrencyType == FiatType then
    _SP.Logger.LogError("%s:BuyItemGoods currency_type mismatch id[%s] is fiat, use BuyChargeGoods", self._LogTag, tostring(goodsID))
    return false
  end
  local bOk, errCode = self:CheckBuyGoods(goodsInfo, num)
  if not bOk then
    _SP.Logger.LogFormat("%s:BuyItemGoods check failed id[%s] errCode[%s]", self._LogTag, tostring(goodsID), tostring(errCode))
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("%s:BuyItemGoods skip, not net mode goodsID[%s]", self._LogTag, tostring(goodsID))
    return false
  end
  local MsgBody = {}
  MsgBody.charge_type = self.ChargeType
  MsgBody.id = goodsID
  MsgBody.num = num
  _SP.Logger.LogFormat("%s:BuyItemGoods send BUY_REQ goodsID[%s] num[%s]", self._LogTag, tostring(goodsID), tostring(num))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_STORE_GOODS_BUY_REQ, MsgBody, true)
  return true
end

function s_CSM_S_CommonStoreBase:CheckBuyGoods(goodsInfo, num)
  local EnmTextCode = _SP.MsgEnum.EnmTextCode
  local bOk = true
  local errCode
  if goodsInfo.SystemDisable then
    _SP.Logger.LogFormat("%s:CheckBuyGoods goods system disabled id[%s]", self._LogTag, tostring(goodsInfo.GoodsId))
    errCode = EnmTextCode.ENM_TEXT_SYSTEM_DISABLED_BY_ADMIN
    self:ShowErrorMsg(errCode)
    return false, errCode
  end
  if goodsInfo.RequirementMet == false then
    _SP.Logger.LogFormat("%s:CheckBuyGoods requirement not met id[%s] reqType[%s]", self._LogTag, tostring(goodsInfo.GoodsId), tostring(goodsInfo.RequirementType))
    bOk = false
    errCode = EnmTextCode.ENM_TEXT_STORE_NOT_PURCHASABLE
  end
  if not self:_CheckStockAndLimit(goodsInfo, num) then
    bOk = false
    errCode = EnmTextCode.ENM_TEXT_GIFT_GOODS_NOT_ENOUGH
  end
  if not self:_CheckGameCurrencyEnough(goodsInfo, num) then
    bOk = false
    errCode = EnmTextCode.ENM_TEXT_MONEY_NOT_ENOUGH
  end
  if false == bOk then
    self:ShowErrorMsg(errCode)
  end
  return bOk, errCode
end

function s_CSM_S_CommonStoreBase:ShowErrorMsg(result)
  _SP.Logger.LogError("s_CSM_S_CommonStoreBase:ShowErrorMsg result = %q", _SP.NetWork:GetErrorMessage(result))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(result)
  end
end

function s_CSM_S_CommonStoreBase:_GetEffectiveUnitPrice(goodsInfo)
  local originalPrice = goodsInfo.OriginalPrice or 0
  if goodsInfo.IsDiscount then
    local discountPrice = tonumber(goodsInfo.DiscountPrice) or 0
    if discountPrice >= 0 then
      return discountPrice
    end
    _SP.Logger.LogWarn("%s:_GetEffectiveUnitPrice discount invalid id[%s] raw[%s], fallback original", self._LogTag, tostring(goodsInfo.GoodsId), tostring(goodsInfo.DiscountPrice))
  end
  return originalPrice
end

function s_CSM_S_CommonStoreBase:CalcMaxBuyCount(goodsID)
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return 0
  end
  local maxPerPurchase = goodsInfo.MaxItemsPerPurchase
  if nil == maxPerPurchase or maxPerPurchase <= 0 then
    maxPerPurchase = 1
  end
  local FiatType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency
  if goodsInfo.CurrencyType == FiatType then
    return maxPerPurchase
  end
  local unitPrice = self:_GetEffectiveUnitPrice(goodsInfo)
  if unitPrice <= 0 then
    _SP.Logger.LogWarn("%s:CalcMaxBuyCount invalid unitPrice id[%s] price[%s]", self._LogTag, tostring(goodsID), tostring(unitPrice))
    return maxPerPurchase
  end
  local BagData = self:_GetBagData()
  if not BagData then
    return maxPerPurchase
  end
  local ownCount = BagData:GetItemNumByID(goodsInfo.CurrencyItemID) or 0
  local affordable = math.floor(ownCount / unitPrice)
  local result = math.min(maxPerPurchase, affordable)
  _SP.Logger.LogFormat("%s:CalcMaxBuyCount id[%s] maxPer[%s] own[%s] unit[%s] afford[%s] result[%s]", self._LogTag, tostring(goodsID), tostring(maxPerPurchase), tostring(ownCount), tostring(unitPrice), tostring(affordable), tostring(result))
  return result
end

function s_CSM_S_CommonStoreBase:CheckCanBuy(goodsID, num)
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return false, 0, 0
  end
  local FiatType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency
  if goodsInfo.CurrencyType == FiatType then
    return true, 0, 0
  end
  local unitPrice = self:_GetEffectiveUnitPrice(goodsInfo)
  local needCount = unitPrice * num
  local BagData = self:_GetBagData()
  if not BagData then
    _SP.Logger.LogWarn("%s:CheckCanBuy BagData nil, skip id[%s]", self._LogTag, tostring(goodsID))
    return true, needCount, 0
  end
  local ownCount = BagData:GetItemNumByID(goodsInfo.CurrencyItemID) or 0
  _SP.Logger.LogFormat("%s:CheckCanBuy id[%s] num[%s] need[%s] own[%s]", self._LogTag, tostring(goodsID), tostring(num), tostring(needCount), tostring(ownCount))
  return needCount <= ownCount, needCount, ownCount
end

function s_CSM_S_CommonStoreBase:_CheckStockAndLimit(goodsInfo, num)
  local Unlimited = _SP.DataManager.DataEnumTypeConfig.StoreLimitType.Unlimited
  if goodsInfo.LimitType == Unlimited then
    return true
  end
  local remaining = goodsInfo.RemainingCount or 0
  if remaining <= 0 then
    _SP.Logger.LogError("%s:_CheckStockAndLimit sold out id[%s] limitType[%s] remaining[%s]", self._LogTag, tostring(goodsInfo.GoodsId), tostring(goodsInfo.LimitType), tostring(remaining))
    return false
  end
  if num > remaining then
    _SP.Logger.LogError("%s:_CheckStockAndLimit over limit id[%s] num[%s] remaining[%s]", self._LogTag, tostring(goodsInfo.GoodsId), tostring(num), tostring(remaining))
    return false
  end
  return true
end

function s_CSM_S_CommonStoreBase:_CheckGameCurrencyEnough(goodsInfo, num)
  local unitPrice = self:_GetEffectiveUnitPrice(goodsInfo)
  local needCount = unitPrice * num
  local BagData = self:_GetBagData()
  if not BagData then
    _SP.Logger.LogWarn("%s:_CheckGameCurrencyEnough BagData nil, skip id[%s]", self._LogTag, tostring(goodsInfo.GoodsId))
    return true
  end
  local currencyItemID = goodsInfo.CurrencyItemID
  local ownCount = BagData:GetItemNumByID(currencyItemID) or 0
  _SP.Logger.LogFormat("%s:_CheckGameCurrencyEnough id[%s] currencyItem[%s] own[%s] need[%s]", self._LogTag, tostring(goodsInfo.GoodsId), tostring(goodsInfo.CurrencyItemID), tostring(ownCount), tostring(needCount))
  if needCount > ownCount then
    _SP.Logger.LogError("%s:_CheckGameCurrencyEnough not enough id[%s] own[%s] need[%s]", self._LogTag, tostring(goodsInfo.GoodsId), tostring(ownCount), tostring(needCount))
    return false
  end
  return true
end

return s_CSM_S_CommonStoreBase
