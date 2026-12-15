local s_CSM_S_MonthCardData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_MonthCardData:OnConstruct()
  self.CardInfo = {}
  self._MonthCardBuyDisable = {}
  self.StoreModule = nil
  self.OnMonthCardInfoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._MonthCardRewardSwitcherHandle = nil
  self._PendingMonthCardItemUse = nil
  self._bMonthCardPurchasePending = false
  self._MonthCardQueryRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONTH_CARD_QUERY.cmd, self, self.OnMonthCardQueryRsp)
  self._MonthCardDeliverNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONTH_CARD_DELIVER_NTF.cmd, self, self.OnMonthCardDeliverNtf)
  self._MonthCardDailyRewardNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONTH_CARD_DAILY_REWARD_NTF.cmd, self, self.OnMonthCardDailyRewardNtf)
  self._MonthCardDisableNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONTH_CARD_DISABLE_NTF.cmd, self, self.OnMonthCardDisableNtf)
end

function s_CSM_S_MonthCardData:OnInitialize()
  self.StoreModule = self.ParentSubModule
  self.PaymentModule = self:GetOtherSubModule("Payment")
  if not self.PaymentModule then
    _SP.Logger.LogError("s_CSM_S_MonthCardData:OnInitialize Payment module is nil")
  else
    self.PaymentProductInfoHandle = self.PaymentModule:RegisterQuertProductDelegate(self, self.OnPaymentProductInfoChanged)
  end
  self:RefreshMonthCardData()
end

function s_CSM_S_MonthCardData:OnUnInitialize()
  self.StoreModule = nil
  if self.PaymentProductInfoHandle and self.PaymentModule then
    self.PaymentModule:UnRegisterQuertProductDelegate(self.PaymentProductInfoHandle)
    self.PaymentProductInfoHandle = nil
  end
  self.PaymentModule = nil
  if self._MonthCardQueryRsp then
    _SP.NetWork:UnRegisterNetHandler(self._MonthCardQueryRsp)
    self._MonthCardQueryRsp = nil
  end
  if self._MonthCardDeliverNtf then
    _SP.NetWork:UnRegisterNetHandler(self._MonthCardDeliverNtf)
    self._MonthCardDeliverNtf = nil
  end
  if self._MonthCardDailyRewardNtf then
    _SP.NetWork:UnRegisterNetHandler(self._MonthCardDailyRewardNtf)
    self._MonthCardDailyRewardNtf = nil
  end
  if self._MonthCardDisableNtf then
    _SP.NetWork:UnRegisterNetHandler(self._MonthCardDisableNtf)
    self._MonthCardDisableNtf = nil
  end
  self._MonthCardBuyDisable = nil
  self._MonthCardRewardSwitcherHandle = nil
  self._PendingMonthCardItemUse = nil
  self._bMonthCardPurchasePending = nil
  self.OnMonthCardInfoDelegate:RemoveAll()
  self.OnMonthCardInfoDelegate = nil
  self.CardInfo = nil
end

function s_CSM_S_MonthCardData:OnStoreActivate(storeType)
  local monthCardType = _SP.DataManager.DataEnumTypeConfig.ChargeType.MonthCard
  if storeType ~= monthCardType then
    return
  end
  _SP.Logger.Log("s_CSM_S_MonthCardData:OnStoreActivate refresh MonthCard data")
  self:RefreshMonthCardData()
end

function s_CSM_S_MonthCardData:OnStoreReconnect(currentStoreType)
  _SP.Logger.LogFormat("s_CSM_S_MonthCardData:OnStoreReconnect refresh MonthCard data currentStoreType[%s]", tostring(currentStoreType))
  self:RefreshMonthCardData()
end

function s_CSM_S_MonthCardData:OnInitializeNetworkData(waitingList)
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    return
  end
  self:RequestPlayerMonthCardInfo()
end

function s_CSM_S_MonthCardData:OnMonthCardQueryRsp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError(string.format("SM_Common_StoreV2:OnMonthCardQueryRsp result: %s", tostring(MsgInfo.result)))
    return
  end
  local cardInfo = {}
  local MonthCardBuyDisable = {}
  local cards = MsgInfo.cards
  if nil == cards and MsgInfo.data then
    cards = MsgInfo.data.month_card_elems
  end
  for _, card in pairs(cards or {}) do
    local cardID = card.card_id or card.id
    local expireTime = card.expire_time or card.overdue_ts
    if cardID then
      cardInfo[cardID] = {card_id = cardID, expire_time = expireTime}
      MonthCardBuyDisable[cardID] = card.system_disable == true
    end
  end
  self.CardInfo = cardInfo
  self._MonthCardBuyDisable = MonthCardBuyDisable
  self.OnMonthCardInfoDelegate:Broadcast(self.CardInfo)
end

function s_CSM_S_MonthCardData:OnMonthCardDeliverNtf(MsgInfo)
  local card = MsgInfo and MsgInfo.card
  if not (card and card.card_id) or 0 == card.card_id then
    return
  end
  self.CardInfo[card.card_id] = {
    card_id = card.card_id,
    expire_time = card.expire_time
  }
  self._MonthCardBuyDisable[card.card_id] = card.system_disable == true
  self.OnMonthCardInfoDelegate:Broadcast(self.CardInfo)
  local pendingItemUse = self._PendingMonthCardItemUse
  self._PendingMonthCardItemUse = nil
  if pendingItemUse ~= card.card_id then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.MonthCardItemUseToastID.Success)
  end
end

function s_CSM_S_MonthCardData:OnMonthCardDisableNtf(MsgInfo)
  local cards = MsgInfo and MsgInfo.cards
  if type(cards) ~= "table" then
    return
  end
  local bChanged = false
  for _, card in pairs(cards) do
    if type(card) == "table" and type(card.card_id) == "number" and card.card_id > 0 then
      self._MonthCardBuyDisable[card.card_id] = card.system_disable == true
      bChanged = true
    end
  end
  if bChanged then
    self.OnMonthCardInfoDelegate:Broadcast(self.CardInfo)
  end
end

function s_CSM_S_MonthCardData:MarkMonthCardItemUse(cardID)
  self._PendingMonthCardItemUse = cardID
end

function s_CSM_S_MonthCardData:CancelMonthCardItemUse(cardID)
  if self._PendingMonthCardItemUse == cardID then
    self._PendingMonthCardItemUse = nil
  end
end

function s_CSM_S_MonthCardData:OnMonthCardDailyRewardNtf(MsgInfo)
  if not MsgInfo or type(MsgInfo.card_id) ~= "number" or MsgInfo.card_id <= 0 then
    return
  end
  if type(MsgInfo.rewards) ~= "table" or 0 == #MsgInfo.rewards then
    return
  end
  local validRewards = {}
  for _, reward in ipairs(MsgInfo.rewards) do
    if type(reward) == "table" and "number" == type(reward.item_id) and reward.item_id > 0 and "number" == type(reward.count) and reward.count > 0 then
      validRewards[#validRewards + 1] = {
        id = reward.item_id,
        num = reward.count
      }
    end
  end
  if 0 == #validRewards then
    return
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("s_CSM_S_MonthCardData:OnMonthCardDailyRewardNtf PopupQueue module is nil")
    return
  end
  local firstReward = validRewards[1]
  local bPurchaseTriggered = self._bMonthCardPurchasePending == true
  PopupQueue:EnqueueFullScreen("MonthCardReward", {
    id = firstReward.id,
    num = firstReward.num,
    monthCardID = MsgInfo.card_id,
    RewardItems = validRewards,
    bPurchaseTriggered = bPurchaseTriggered
  }, self, "MonthCardReward")
  self._bMonthCardPurchasePending = false
end

function s_CSM_S_MonthCardData:OnPopupConsume(Request)
  self._MonthCardRewardSwitcherHandle = nil
  local showData = Request and Request.ShowData
  local SwitcherHandle, switchReason
  if _SP.SystemFunctionController then
    switchReason = showData and showData.bPurchaseTriggered and _SP.SystemFunctionController.Config.SwitchReason.UserOperation or _SP.SystemFunctionController.Config.SwitchReason.SystemLogic
  end
  if _SP.SystemFunctionController and showData then
    SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("MonthCardReward", switchReason, "MonthCardReward", showData, false)
  end
  if SwitcherHandle then
    self._MonthCardRewardSwitcherHandle = SwitcherHandle
    self:TrackDataReport_Store_CardExposure({
      goods_id = showData and showData.monthCardID,
      source = "2"
    })
    return
  end
  _SP.Logger.LogError("s_CSM_S_MonthCardData:OnPopupConsume Switch MonthCardReward failed")
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    PopupQueue:NotifyFullScreenFailed(self, true)
  end
end

function s_CSM_S_MonthCardData:NotifyMonthCardRewardFinished(SwitcherHandle)
  if not SwitcherHandle or SwitcherHandle ~= self._MonthCardRewardSwitcherHandle then
    return
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue or PopupQueue:GetActiveFullScreenPopupType() ~= "MonthCardReward" then
    return
  end
  self._MonthCardRewardSwitcherHandle = nil
  PopupQueue:NotifyFullScreenFinished(self)
end

function s_CSM_S_MonthCardData:TrackDataReport_Store_CardExposure(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("StoreCard")
  event_data.windows_id = tostring(Params.windows_id or "")
  event_data.goods_id = tostring(Params.goods_id or "")
  event_data.source = tostring(Params.source or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Card_Exposure, event_data)
end

function s_CSM_S_MonthCardData:GetPlayerMonthCardRemainTime(monthCardID)
  if self.CardInfo[monthCardID] and self.CardInfo[monthCardID].expire_time and _SP.GameTimeClockSystem:IsServerTimeValid() then
    local CurrentTime = math.floor(_SP.GameTimeClockSystem:GetGameServerTimeInSeconds())
    local OverdueTime = math.floor(self.CardInfo[monthCardID].expire_time)
    if CurrentTime >= OverdueTime then
      return 0
    else
      local NextDayRefreshTime = _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
      return math.max(0, math.ceil((OverdueTime - NextDayRefreshTime) / 86400))
    end
  end
  return 0
end

function s_CSM_S_MonthCardData:RequestPlayerMonthCardInfo()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MONTH_CARD_QUERY, {}, false)
  return true
end

function s_CSM_S_MonthCardData:GetMonthCardInfo()
  return _SP.DeepCopyTable(self.CardInfo, {})
end

function s_CSM_S_MonthCardData:OnPaymentProductInfoChanged(PayTable)
  self.OnMonthCardInfoDelegate:Broadcast(self.CardInfo)
end

function s_CSM_S_MonthCardData:IsMonthCardPurchaseDisabled(cardID)
  return self._MonthCardBuyDisable[cardID] == true
end

function s_CSM_S_MonthCardData:GetMonthCardDisplayInfo(cardID)
  if type(cardID) ~= "number" or cardID <= 0 then
    return nil
  end
  local monthCardConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MonthCardTable, cardID)
  if not monthCardConfig then
    return nil
  end
  local chargeID = self.ParentSubModule:GetChargeIDByCardID(cardID)
  local paymentModule = self.PaymentModule
  local goodsInfo = paymentModule and chargeID and paymentModule:GetGoodsInfo(chargeID) or nil
  local symbol = paymentModule and paymentModule:GetCurrencySymbol() or nil
  local showSymbol = symbol and symbol.ShowSymbol or nil
  local price = paymentModule and paymentModule:GetGoodsPrice(chargeID) or nil
  local bCanPurchase = nil ~= goodsInfo and nil ~= chargeID and nil ~= showSymbol and nil ~= price
  local cardInfo = self.CardInfo and self.CardInfo[cardID] or nil
  local bSystemDisable = self:IsMonthCardPurchaseDisabled(cardID)
  return {
    CardID = cardID,
    ChargeID = chargeID,
    ChargeDays = monthCardConfig.ChargeDays,
    DaysUplimit = monthCardConfig.DaysUplimit,
    OnceRewards = monthCardConfig.OnceRewards,
    DailyRewards = monthCardConfig.DailyRewards,
    ExpireTime = cardInfo and cardInfo.expire_time or 0,
    RemainDays = self:GetPlayerMonthCardRemainTime(cardID),
    Price = price,
    Currency = goodsInfo and (goodsInfo.Currency or symbol and symbol.Currency) or nil,
    CurrencySymbol = showSymbol,
    PurchaseText = bCanPurchase and showSymbol .. tostring(price) or nil,
    CanPurchase = bCanPurchase and not bSystemDisable,
    SystemDisable = bSystemDisable
  }
end

function s_CSM_S_MonthCardData:RefreshPaymentGoodsInfo(cardID)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  if nil ~= cardID then
    if type(cardID) ~= "number" or cardID <= 0 then
      return false
    end
    local monthCardConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MonthCardTable, cardID)
    if not monthCardConfig then
      return false
    end
  end
  if not self.PaymentModule then
    return false
  end
  self.PaymentModule:QueryPayProductInfo()
  return true
end

function s_CSM_S_MonthCardData:RefreshMonthCardData(cardID)
  local bMonthCardRequested = self:RequestPlayerMonthCardInfo()
  local bGoodsRequested = self:RefreshPaymentGoodsInfo(cardID)
  return bMonthCardRequested, bGoodsRequested
end

function s_CSM_S_MonthCardData:PayMonthCard(cardID)
  if self:IsMonthCardPurchaseDisabled(cardID) then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.ClientValidationText.SystemDisabled)
    end
    return nil
  end
  local displayInfo = self:GetMonthCardDisplayInfo(cardID)
  self._PendingMonthCardItemUse = nil
  if not displayInfo or not displayInfo.CanPurchase then
    self._bMonthCardPurchasePending = false
    return nil
  end
  local payResult = self.PaymentModule:Pay(displayInfo.ChargeID)
  self._bMonthCardPurchasePending = nil ~= payResult and -1 ~= payResult
  return payResult
end

return s_CSM_S_MonthCardData
