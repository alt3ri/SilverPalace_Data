local SM_Common_StoreV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_StoreV2.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreV2/SMC_Common_StoreV2"):New()
SM_Common_StoreV2.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreV2/SL_Common_StoreV2"):New()

function SM_Common_StoreV2:OnConstruct(MainModuleConfig)
  _SP.Logger.Log("SM_Common_StoreV2:OnConstruct done")
end

function SM_Common_StoreV2:OnInitialize(MainModuleConfig)
  self:_BuildChargeIDMap()
  _SP.Logger.Log("SM_Common_StoreV2:OnInitialize done")
end

function SM_Common_StoreV2:OnUnInitialize()
  self._ChargeIDByCardID = nil
  _SP.Logger.Log("SM_Common_StoreV2:OnUnInitialize done")
end

function SM_Common_StoreV2:_BuildChargeIDMap()
  self._ChargeIDByCardID = {}
  local chargeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ChargeTable)
  if not chargeTable then
    return
  end
  local monthCardType = _SP.DataManager.DataEnumTypeConfig.ChargeType.MonthCard
  for chargeID, chargeInfo in pairs(chargeTable) do
    if chargeInfo.Charge_Type == monthCardType and chargeInfo.Sub_ID then
      self._ChargeIDByCardID[chargeInfo.Sub_ID] = chargeInfo.ID or chargeID
    end
  end
end

function SM_Common_StoreV2:NeedAutoTickSystem()
  return true
end

function SM_Common_StoreV2:OpenStore(storeType)
  _SP.Logger.LogFormat("SM_Common_StoreV2:OpenStore storeType[%s]", tostring(storeType))
  self.SubSystems.StoreDataManager:OpenStore(storeType)
end

function SM_Common_StoreV2:CloseStore()
  _SP.Logger.Log("SM_Common_StoreV2:CloseStore")
  self.SubSystems.StoreDataManager:CloseStore()
end

function SM_Common_StoreV2:_GetStoreByChargeType(chargeType)
  local giftStore = self.SubSystems.Store_Gift
  if giftStore and giftStore.ChargeType == chargeType then
    return giftStore
  end
  local itemStore = self.SubSystems.Store_Item
  if itemStore and itemStore.ChargeType == chargeType then
    return itemStore
  end
  local chargeStore = self.SubSystems.ChargeStore
  if chargeStore and chargeStore.ChargeType == chargeType then
    return chargeStore
  end
  local cumulativeSignGiftStore = self.SubSystems.CumulativeSignGiftStore
  if cumulativeSignGiftStore and cumulativeSignGiftStore.ChargeType == chargeType then
    return cumulativeSignGiftStore
  end
  _SP.Logger.LogError("SM_Common_StoreV2:_GetStoreByChargeType no store for chargeType[%s]", tostring(chargeType))
  return nil
end

function SM_Common_StoreV2:BuyChargeGoods(chargeType, goodsID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:BuyChargeGoods chargeType[%s] goodsID[%s]", tostring(chargeType), tostring(goodsID))
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store then
    return false
  end
  return store:BuyChargeGoods(goodsID)
end

function SM_Common_StoreV2:BuyItemGoods(chargeType, goodsID, num)
  _SP.Logger.LogFormat("SM_Common_StoreV2:BuyItemGoods chargeType[%s] goodsID[%s] num[%s]", tostring(chargeType), tostring(goodsID), tostring(num))
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store then
    return false
  end
  return store:BuyItemGoods(goodsID, num)
end

function SM_Common_StoreV2:CheckBuyGoods(chargeType, goodsInfo, num)
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store or nil == store.CheckBuyGoods then
    _SP.Logger.LogWarn("SM_Common_StoreV2:CheckBuyGoods not support chargeType[%s]", tostring(chargeType))
    return false, nil
  end
  return store:CheckBuyGoods(goodsInfo, num)
end

function SM_Common_StoreV2:CalcMaxBuyCount(chargeType, goodsID)
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store or nil == store.CalcMaxBuyCount then
    _SP.Logger.LogWarn("SM_Common_StoreV2:CalcMaxBuyCount not support chargeType[%s]", tostring(chargeType))
    return 0
  end
  return store:CalcMaxBuyCount(goodsID)
end

function SM_Common_StoreV2:CheckCanBuy(chargeType, goodsID, num)
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store or nil == store.CheckCanBuy then
    _SP.Logger.LogWarn("SM_Common_StoreV2:CheckCanBuy not support chargeType[%s]", tostring(chargeType))
    return false, 0, 0
  end
  return store:CheckCanBuy(goodsID, num)
end

function SM_Common_StoreV2:GetGoodsGroupedByTab(chargeType)
  _SP.Logger.LogFormat("SM_Common_StoreV2:GetGoodsGroupedByTab chargeType[%s]", tostring(chargeType))
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store or nil == store.GetGoodsGroupedByTab then
    _SP.Logger.LogWarn("SM_Common_StoreV2:GetGoodsGroupedByTab not support chargeType[%s]", tostring(chargeType))
    return nil
  end
  return store:GetGoodsGroupedByTab()
end

function SM_Common_StoreV2:GetGoodsBySubTab(chargeType, subStoreID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:GetGoodsBySubTab chargeType[%s] subStoreID[%s]", tostring(chargeType), tostring(subStoreID))
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store or nil == store.GetGoodsBySubTab then
    _SP.Logger.LogWarn("SM_Common_StoreV2:GetGoodsBySubTab not support chargeType[%s]", tostring(chargeType))
    return nil
  end
  return store:GetGoodsBySubTab(subStoreID)
end

function SM_Common_StoreV2:GetGoodsList(chargeType)
  _SP.Logger.LogFormat("SM_Common_StoreV2:GetGoodsList chargeType[%s]", tostring(chargeType))
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store then
    return nil
  end
  if store.GetGoodsList then
    return store:GetGoodsList()
  end
  if store.GetChargeGoodsList then
    return store:GetChargeGoodsList()
  end
  _SP.Logger.LogWarn("SM_Common_StoreV2:GetGoodsList not support chargeType[%s]", tostring(chargeType))
  return nil
end

function SM_Common_StoreV2:GetGoodsByID(chargeType, goodsID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:GetGoodsByID chargeType[%s] goodsID[%s]", tostring(chargeType), tostring(goodsID))
  local store = self:_GetStoreByChargeType(chargeType)
  if nil == store then
    return nil
  end
  if store.GetGoodsByID then
    return store:GetGoodsByID(goodsID)
  end
  if store.GetChargeGoodsByID then
    return store:GetChargeGoodsByID(goodsID)
  end
  _SP.Logger.LogWarn("SM_Common_StoreV2:GetGoodsByID not support chargeType[%s]", tostring(chargeType))
  return nil
end

function SM_Common_StoreV2:GetChargeGoodsList()
  _SP.Logger.Log("SM_Common_StoreV2:GetChargeGoodsList")
  return self.SubSystems.ChargeStore:GetChargeGoodsList()
end

function SM_Common_StoreV2:GetChargeGoodsByID(goodsID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:GetChargeGoodsByID goodsID[%s]", tostring(goodsID))
  return self.SubSystems.ChargeStore:GetChargeGoodsByID(goodsID)
end

function SM_Common_StoreV2:IsCumulativeSignGiftConfigReady()
  return self.SubSystems.CumulativeSignGiftStore:IsConfigReady()
end

function SM_Common_StoreV2:IsCumulativeSignGiftListReady()
  return self.SubSystems.CumulativeSignGiftStore:IsAuthoritativeListReady()
end

function SM_Common_StoreV2:HasVisibleCumulativeSignGift()
  return self.SubSystems.CumulativeSignGiftStore:HasAuthoritativeGift()
end

function SM_Common_StoreV2:GetAllCumulativeSignGifts()
  return self.SubSystems.CumulativeSignGiftStore:GetAllGifts()
end

function SM_Common_StoreV2:GetCumulativeSignGiftByID(giftID)
  return self.SubSystems.CumulativeSignGiftStore:GetGiftByID(giftID)
end

function SM_Common_StoreV2:GetCumulativeSignGiftIDByChargeID(chargeID)
  return self.SubSystems.CumulativeSignGiftStore:GetGiftIDByChargeID(chargeID)
end

function SM_Common_StoreV2:GetCumulativeSignGiftRewards(giftID)
  return self.SubSystems.CumulativeSignGiftStore:GetRewardsByGiftID(giftID)
end

function SM_Common_StoreV2:GetCumulativeSignGiftState(giftID)
  return self.SubSystems.CumulativeSignGiftStore:GetStateSnapshot(giftID)
end

function SM_Common_StoreV2:GetCumulativeSignGiftCurrentTime()
  return self.SubSystems.CumulativeSignGiftStore:GetCurrentTimestamp()
end

function SM_Common_StoreV2:GetCurrentCumulativeSignGift(now)
  return self.SubSystems.CumulativeSignGiftStore:GetCurrentVisibleGift(now)
end

function SM_Common_StoreV2:GetCumulativeSignGiftDeadline(giftID)
  return self.SubSystems.CumulativeSignGiftStore:GetVisibleDeadline(giftID)
end

function SM_Common_StoreV2:GetCumulativeSignGiftPaymentInfo(giftID)
  return self.SubSystems.CumulativeSignGiftStore:GetPaymentGoodsInfo(giftID)
end

function SM_Common_StoreV2:GetCumulativeSignGiftClaimableDays(giftID)
  return self.SubSystems.CumulativeSignGiftStore:GetClaimableDays(giftID)
end

function SM_Common_StoreV2:RequestCumulativeSignGiftList()
  return self.SubSystems.CumulativeSignGiftStore:RequestGoodsList()
end

function SM_Common_StoreV2:RequestClaimCumulativeSignGift(giftID)
  return self.SubSystems.CumulativeSignGiftStore:RequestClaim(giftID)
end

function SM_Common_StoreV2:IsCumulativePurchaseRewardConfigReady()
  return self.SubSystems.CumulativePurchaseReward:IsConfigReady()
end

function SM_Common_StoreV2:GetCumulativePurchaseRewardStatus()
  return self.SubSystems.CumulativePurchaseReward:GetPurchaseRewardStatus()
end

function SM_Common_StoreV2:GetCumulativePurchaseRewardItems()
  return self.SubSystems.CumulativePurchaseReward:GetPurchaseRewardItems()
end

function SM_Common_StoreV2:GetCumulativePurchaseRewardActivityTime()
  return self.SubSystems.CumulativePurchaseReward:GetPurchaseRewardActivityTime()
end

function SM_Common_StoreV2:IsCumulativePurchaseRewardActive()
  return self.SubSystems.CumulativePurchaseReward:IsActivityActive()
end

function SM_Common_StoreV2:GetCumulativePurchaseRewardCurrentTime()
  return self.SubSystems.CumulativePurchaseReward:GetCurrentTimestamp()
end

function SM_Common_StoreV2:IsCumulativePurchaseRewardStatusPending()
  return self.SubSystems.CumulativePurchaseReward:IsStatusPending()
end

function SM_Common_StoreV2:RequestCumulativePurchaseRewardState()
  return self.SubSystems.CumulativePurchaseReward:RequestState()
end

function SM_Common_StoreV2:RequestClaimCumulativePurchaseReward()
  return self.SubSystems.CumulativePurchaseReward:RequestClaim()
end

function SM_Common_StoreV2:MarkCumulativePurchaseRewardActiveRedDotRead()
  self.SubSystems.CumulativePurchaseReward:MarkActiveRedDotRead()
end

function SM_Common_StoreV2:MarkStoreSubTabNewRead(SubStoreID)
  self.SubSystems.StoreClientRedDot:MarkRead(SubStoreID)
end

function SM_Common_StoreV2:RegisterOnCumulativePurchaseRewardClaimed(luaObject, callback, ...)
  local bindID = self.SubSystems.CumulativePurchaseReward:RegisterOnRewardClaimed(luaObject, callback, ...)
  _SP.Logger.LogFormat("SM_Common_StoreV2:RegisterOnCumulativePurchaseRewardClaimed bindID[%s]", tostring(bindID))
  return bindID
end

function SM_Common_StoreV2:UnRegisterOnCumulativePurchaseRewardClaimed(bindID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:UnRegisterOnCumulativePurchaseRewardClaimed bindID[%s]", tostring(bindID))
  self.SubSystems.CumulativePurchaseReward:UnRegisterOnRewardClaimed(bindID)
end

function SM_Common_StoreV2:RegisterOnCumulativePurchaseRewardStatusUpdated(luaObject, callback, ...)
  return self.SubSystems.CumulativePurchaseReward:RegisterOnStatusUpdated(luaObject, callback, ...)
end

function SM_Common_StoreV2:UnRegisterOnCumulativePurchaseRewardStatusUpdated(bindID)
  self.SubSystems.CumulativePurchaseReward:UnRegisterOnStatusUpdated(bindID)
end

function SM_Common_StoreV2:GetSortedStoreIDs()
  _SP.Logger.Log("SM_Common_StoreV2:GetSortedStoreIDs")
  return self.SubSystems.StoreTableReader:GetSortedStoreIDs()
end

function SM_Common_StoreV2:GetSortedSubIDs(storeID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:GetSortedSubIDs storeID[%s]", tostring(storeID))
  return self.SubSystems.StoreTableReader:GetSortedSubIDs(storeID)
end

function SM_Common_StoreV2:RegisterOnStoreDataUpdate(luaobject, callback, ...)
  local bindID = self.SubSystems.StoreDataManager:RegisterOnStoreDataUpdate(luaobject, callback, ...)
  _SP.Logger.LogFormat("SM_Common_StoreV2:RegisterOnStoreDataUpdate bindID[%s]", tostring(bindID))
  return bindID
end

function SM_Common_StoreV2:UnRegisterOnStoreDataUpdate(bindID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:UnRegisterOnStoreDataUpdate bindID[%s]", tostring(bindID))
  self.SubSystems.StoreDataManager:UnRegisterOnStoreDataUpdate(bindID)
end

function SM_Common_StoreV2:RegisterOnStoreDataChange(luaobject, callback, ...)
  local bindID = self.SubSystems.StoreDataManager:RegisterOnStoreDataChange(luaobject, callback, ...)
  _SP.Logger.LogFormat("SM_Common_StoreV2:RegisterOnStoreDataChange bindID[%s]", tostring(bindID))
  return bindID
end

function SM_Common_StoreV2:UnRegisterOnStoreDataChange(bindID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:UnRegisterOnStoreDataChange bindID[%s]", tostring(bindID))
  self.SubSystems.StoreDataManager:UnRegisterOnStoreDataChange(bindID)
end

function SM_Common_StoreV2:RegisterOnStorePayResult(luaobject, callback, ...)
  local bindID = self.SubSystems.StoreDataManager:RegisterOnStorePayResult(luaobject, callback, ...)
  _SP.Logger.LogFormat("SM_Common_StoreV2:RegisterOnStorePayResult bindID[%s]", tostring(bindID))
  return bindID
end

function SM_Common_StoreV2:UnRegisterOnStorePayResult(bindID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:UnRegisterOnStorePayResult bindID[%s]", tostring(bindID))
  self.SubSystems.StoreDataManager:UnRegisterOnStorePayResult(bindID)
end

function SM_Common_StoreV2:RegisterOnStoreShipped(luaobject, callback, ...)
  local bindID = self.SubSystems.StoreDataManager:RegisterOnStoreShipped(luaobject, callback, ...)
  _SP.Logger.LogFormat("SM_Common_StoreV2:RegisterOnStoreShipped bindID[%s]", tostring(bindID))
  return bindID
end

function SM_Common_StoreV2:UnRegisterOnStoreShipped(bindID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:UnRegisterOnStoreShipped bindID[%s]", tostring(bindID))
  self.SubSystems.StoreDataManager:UnRegisterOnStoreShipped(bindID)
end

function SM_Common_StoreV2:RegisterOnStoreActivate(luaobject, callback, ...)
  local bindID = self.SubSystems.StoreDataManager:RegisterOnStoreActivate(luaobject, callback, ...)
  _SP.Logger.LogFormat("SM_Common_StoreV2:RegisterOnStoreActivate bindID[%s]", tostring(bindID))
  return bindID
end

function SM_Common_StoreV2:UnRegisterOnStoreActivate(bindID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:UnRegisterOnStoreActivate bindID[%s]", tostring(bindID))
  self.SubSystems.StoreDataManager:UnRegisterOnStoreActivate(bindID)
end

function SM_Common_StoreV2:RegisterOnStoreDeactivate(luaobject, callback, ...)
  local bindID = self.SubSystems.StoreDataManager:RegisterOnStoreDeactivate(luaobject, callback, ...)
  _SP.Logger.LogFormat("SM_Common_StoreV2:RegisterOnStoreDeactivate bindID[%s]", tostring(bindID))
  return bindID
end

function SM_Common_StoreV2:UnRegisterOnStoreDeactivate(bindID)
  _SP.Logger.LogFormat("SM_Common_StoreV2:UnRegisterOnStoreDeactivate bindID[%s]", tostring(bindID))
  self.SubSystems.StoreDataManager:UnRegisterOnStoreDeactivate(bindID)
end

function SM_Common_StoreV2:InFiatPayment(chargeType, bInPayment)
  self.SubSystems.StoreDataManager:InFiatPayment(chargeType, bInPayment)
end

function SM_Common_StoreV2:RegisterOnGetMonthCardInfo(luaobject, callback, ...)
  if self.SubSystems.MonthCard.OnMonthCardInfoDelegate then
    return self.SubSystems.MonthCard.OnMonthCardInfoDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_StoreV2:UnRegisterOnMonthCardInfo(bindID)
  if self.SubSystems.MonthCard.OnMonthCardInfoDelegate then
    self.SubSystems.MonthCard.OnMonthCardInfoDelegate:UnRegister(bindID)
  end
end

function SM_Common_StoreV2:NotifyMonthCardRewardFinished(SwitcherHandle)
  self.SubSystems.MonthCard:NotifyMonthCardRewardFinished(SwitcherHandle)
end

function SM_Common_StoreV2:RequestPlayerMonthCardInfo()
  return self.SubSystems.MonthCard:RequestPlayerMonthCardInfo()
end

function SM_Common_StoreV2:GetMonthCardInfo()
  return self.SubSystems.MonthCard:GetMonthCardInfo()
end

function SM_Common_StoreV2:GetMonthCardTime(monthCardID)
  return self.SubSystems.MonthCard:GetPlayerMonthCardRemainTime(monthCardID)
end

function SM_Common_StoreV2:IsMonthCardActive(cardID)
  return self:GetMonthCardTime(cardID) > 0
end

function SM_Common_StoreV2:MarkMonthCardItemUse(cardID)
  self.SubSystems.MonthCard:MarkMonthCardItemUse(cardID)
end

function SM_Common_StoreV2:CancelMonthCardItemUse(cardID)
  self.SubSystems.MonthCard:CancelMonthCardItemUse(cardID)
end

function SM_Common_StoreV2:GetChargeIDByCardID(cardID)
  if not self._ChargeIDByCardID then
    self:_BuildChargeIDMap()
  end
  return self._ChargeIDByCardID[cardID]
end

function SM_Common_StoreV2:IsMonthCardPurchaseDisabled(cardID)
  return self.SubSystems.MonthCard:IsMonthCardPurchaseDisabled(cardID)
end

function SM_Common_StoreV2:GetMonthCardDisplayInfo(cardID)
  return self.SubSystems.MonthCard:GetMonthCardDisplayInfo(cardID)
end

function SM_Common_StoreV2:RefreshMonthCardGoodsInfo(cardID)
  return self.SubSystems.MonthCard:RefreshPaymentGoodsInfo(cardID)
end

function SM_Common_StoreV2:RefreshMonthCardData(cardID)
  return self.SubSystems.MonthCard:RefreshMonthCardData(cardID)
end

function SM_Common_StoreV2:PayMonthCard(cardID)
  return self.SubSystems.MonthCard:PayMonthCard(cardID)
end

return SM_Common_StoreV2
