local s_CSM_SUIV2_StoreUI_CumulativeSignGift = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreUIV2/ModuleSystem/MainSystem/s_CSM_SUIV2_StoreUI_SpecificSystemBase")
local GOODS_BOX_TYPE = "CumulativeSignGift"
local WIDGET_NAME = "UMG_CumulativeSignGiftUI_Main"
local PURCHASE_STATE_UNKNOWN = "Unknown"
local PURCHASE_STATE_UNPURCHASED = "Unpurchased"
local PURCHASE_STATE_PURCHASED = "Purchased"

local function _ParseRewardItem(itemText)
  if type(itemText) ~= "string" then
    return nil
  end
  local itemIDText, itemCountText = string.match(itemText, "^(%d+)=(%d+)$")
  local itemID = tonumber(itemIDText)
  local itemCount = tonumber(itemCountText)
  if nil == itemID or itemID <= 0 or nil == itemCount or itemCount <= 0 then
    return nil
  end
  return {ItemID = itemID, ItemCount = itemCount}
end

local function _CopyPaymentInfo(paymentInfo)
  if nil == paymentInfo then
    return nil
  end
  return {
    ID = paymentInfo.ID,
    Price = paymentInfo.Price,
    RealPrice = paymentInfo.RealPrice,
    ShowPrice = paymentInfo.ShowPrice,
    OriginalPrice = paymentInfo.Original_Price or 0,
    DiscountPrice = paymentInfo.Discount_Price or 0,
    FakeOriginalPrice = paymentInfo.Fake_Original_Price or 0,
    Currency = paymentInfo.Currency,
    IsShow = paymentInfo.IsShow
  }
end

local function _GetChargePriceDisplay(chargeID, paymentModule)
  if nil == paymentModule or type(chargeID) ~= "number" or chargeID <= 0 then
    return "", ""
  end
  local priceText = paymentModule:GetGoodsPrice(chargeID)
  if type(priceText) ~= "string" or "" == priceText then
    return "", ""
  end
  local symbolInfo = paymentModule:GetCurrencySymbol()
  local showSymbol = type(symbolInfo) == "table" and symbolInfo.ShowSymbol or nil
  if type(showSymbol) ~= "string" or "" == showSymbol then
    return "", ""
  end
  return showSymbol, priceText
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnConstruct()
  self.Delegate_CumulativeSignGiftPageMounted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CumulativeSignGiftRenderModelChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CumulativeSignGiftPayResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._RenderModel = nil
  self._StoreDataUpdateHandle = nil
  self._StorePayResultHandle = nil
  self._PaymentProductHandle = nil
  self.CurSubTabIndex = -1
  self.SubTabIndexToSubStoreIDMap = {}
  self.StoreID = nil
  self.MainController = nil
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnInitialize()
  self.SysStoreUI = self.ParentSubModule:GetSubModuleSystem("CommonSys")
  self.SysUtilUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Util")
  self.SysPopupUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Popup")
  self.StoreModule = self:GetOtherSubModule("StoreModule")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  self.PaymentModule = self:GetOtherSubModule("Payment")
  local chargeTypeConfig = _SP.DataManager.DataEnumTypeConfig.ChargeType
  self.ChargeType = chargeTypeConfig and chargeTypeConfig.CumulativeSignGift or nil
  if self.StoreModule == nil then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnInitialize StoreModule is nil")
    return
  end
  self._StoreDataUpdateHandle = self.StoreModule:RegisterOnStoreDataUpdate(self, self.OnStoreDataUpdate)
  self._StorePayResultHandle = self.StoreModule:RegisterOnStorePayResult(self, self.OnStorePayResult)
  if self.PaymentModule then
    self._PaymentProductHandle = self.PaymentModule:RegisterQuertProductDelegate(self, self.OnPaymentProductInfoUpdated)
  end
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnUnInitialize()
  if self.StoreModule then
    if self._StoreDataUpdateHandle then
      self.StoreModule:UnRegisterOnStoreDataUpdate(self._StoreDataUpdateHandle)
      self._StoreDataUpdateHandle = nil
    end
    if self._StorePayResultHandle then
      self.StoreModule:UnRegisterOnStorePayResult(self._StorePayResultHandle)
      self._StorePayResultHandle = nil
    end
  end
  if self.PaymentModule and self._PaymentProductHandle then
    self.PaymentModule:UnRegisterQuertProductDelegate(self._PaymentProductHandle)
    self._PaymentProductHandle = nil
  end
  if self.Delegate_CumulativeSignGiftPageMounted then
    self.Delegate_CumulativeSignGiftPageMounted:RemoveAll()
    self.Delegate_CumulativeSignGiftPageMounted = nil
  end
  if self.Delegate_CumulativeSignGiftRenderModelChanged then
    self.Delegate_CumulativeSignGiftRenderModelChanged:RemoveAll()
    self.Delegate_CumulativeSignGiftRenderModelChanged = nil
  end
  if self.Delegate_CumulativeSignGiftPayResult then
    self.Delegate_CumulativeSignGiftPayResult:RemoveAll()
    self.Delegate_CumulativeSignGiftPayResult = nil
  end
  self._RenderModel = nil
  self.StoreModule = nil
  self.PopupModule = nil
  self.FeatureInfoModule = nil
  self.PaymentModule = nil
  self.SysStoreUI = nil
  self.SysUtilUI = nil
  self.SysPopupUI = nil
  self.MainController = nil
  self.StoreID = nil
  self.CurSubTabIndex = -1
  self.SubTabIndexToSubStoreIDMap = {}
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnActivateByTab(StoreID, SubStoreID)
  if self.StoreModule then
    self.StoreModule:OpenStore(self.ChargeType)
  end
  self.StoreID = StoreID
  self:BuildSubStoreIdsToMap()
  self.CurSubTabIndex = self:GetSubTabIndexBySubStoreId(SubStoreID) or 0
  local MainController = self:GetMainUMGController()
  if not MainController then
    return
  end
  MainController:RefreshSubTabListCount()
  self:RefreshGoodsList()
  MainController:UpdateCurrency(self:GetCurShowCurrencyList())
  local SubStoreInfo = self:GetCurSubStoreInfo()
  MainController:UpdateShopBg(SubStoreInfo and SubStoreInfo.UIBGBP_Path or nil)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnDeActivateByTab()
  if self.MainController then
    self.MainController:UpdateRulesFeatureKey(nil)
    self.MainController:ClearMountedGoodsList()
  end
  self.CurSubTabIndex = -1
  self.SubTabIndexToSubStoreIDMap = {}
  self.StoreID = nil
  self.MainController = nil
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnActivateBySubPage(SubTabIndex)
  self.CurSubTabIndex = SubTabIndex
  self:RefreshGoodsList()
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnDeActivateBySubPage()
  if self.MainController then
    self.MainController:UpdateRulesFeatureKey(nil)
  end
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:BuildSubStoreIdsToMap()
  self.SubTabIndexToSubStoreIDMap = {}
  if not self.StoreModule or not self.StoreID then
    return
  end
  local SubStoreIDs = self.StoreModule:GetSortedSubIDs(self.StoreID) or {}
  for Index, SubStoreID in ipairs(SubStoreIDs) do
    self.SubTabIndexToSubStoreIDMap[Index - 1] = SubStoreID
  end
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetSubTabCount()
  local Count = 0
  for _ in pairs(self.SubTabIndexToSubStoreIDMap) do
    Count = Count + 1
  end
  return Count
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetSubStoreIdByTabIndex(SubTabIndex)
  return self.SubTabIndexToSubStoreIDMap[SubTabIndex]
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetSubTabIndexBySubStoreId(SubStoreID)
  if nil == SubStoreID then
    return nil
  end
  for SubTabIndex, LocalSubStoreID in pairs(self.SubTabIndexToSubStoreIDMap) do
    if LocalSubStoreID == SubStoreID then
      return SubTabIndex
    end
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetCurSubTabIndex()
  return self.CurSubTabIndex
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetCurSubStoreId()
  return self:GetSubStoreIdByTabIndex(self.CurSubTabIndex)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetCurSubStoreInfo()
  return self.SysStoreUI:GetSubStoreInfoById(self:GetCurSubStoreId())
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetSingleSubStoreInfoBySubTabIndex(SubTabIndex)
  local SubStoreID = self:GetSubStoreIdByTabIndex(SubTabIndex)
  if nil == SubStoreID then
    return nil
  end
  return self.SysStoreUI:GetSubStoreInfoById(SubStoreID)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetCurShowCurrencyList()
  return self.SysStoreUI:GetSubStoreShowCurrencyList(self:GetCurSubStoreId())
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:RefreshGoodsList()
  local MainController = self:GetMainUMGController()
  if not MainController then
    return
  end
  local bMounted = self:UpdateGoodsListStyle(MainController, MainController.WidgetBP.Slot_List)
  MainController:SetEmptyPlaceholderVisible(not bMounted)
  if bMounted then
    MainController:NotifyGoodsListMounted(GOODS_BOX_TYPE)
  end
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:_BuildMilestone(reward, purchaseState, accumulatedDays, claimedDays)
  local state = "Unknown"
  if purchaseState == PURCHASE_STATE_UNPURCHASED then
    state = 1 == reward.Day and "PurchaseImmediate" or "Locked"
  elseif purchaseState == PURCHASE_STATE_PURCHASED then
    if claimedDays[reward.Day] then
      state = "Claimed"
    elseif accumulatedDays >= reward.Day then
      state = "Claimable"
    else
      state = "Locked"
    end
  end
  local items = {}
  for _, itemText in ipairs(reward.Items or {}) do
    local item = _ParseRewardItem(itemText)
    if item then
      items[_SP.SPUtil.CountTableNum(items) + 1] = item
    end
  end
  return {
    RewardID = reward.ID,
    Day = reward.Day,
    State = state,
    bJackpot = reward.Jackpot == true,
    Items = items
  }
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:_BuildEmptyRenderModel()
  return {
    bVisible = false,
    GiftID = 0,
    ChargeID = 0,
    PurchaseState = PURCHASE_STATE_UNKNOWN,
    Source = "None",
    bAuthoritative = false,
    bPermanent = false,
    Title = 0,
    SubTitle = 0,
    DiscountLabel = 0,
    InfoID = 0,
    DeadlineTimestamp = nil,
    DeadlineType = nil,
    RemainingSeconds = nil,
    AccumulatedDays = 0,
    PurchaseButtonState = "Unknown",
    bCanPurchase = false,
    ClaimButtonState = "Unavailable",
    bCanClaim = false,
    CurrencySymbol = "",
    PriceNumber = "",
    PaymentInfo = nil,
    Milestones = {},
    bSystemDisable = false
  }
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:_BuildRenderModel()
  if self.StoreModule == nil then
    return self:_BuildEmptyRenderModel()
  end
  local gift = self.StoreModule:GetCurrentCumulativeSignGift()
  if nil == gift then
    return self:_BuildEmptyRenderModel()
  end
  local state = self.StoreModule:GetCumulativeSignGiftState(gift.ID)
  local deadlineTimestamp, deadlineType = self.StoreModule:GetCumulativeSignGiftDeadline(gift.ID)
  local now = self.StoreModule:GetCumulativeSignGiftCurrentTime()
  local remainingSeconds
  if nil ~= now and nil ~= deadlineTimestamp then
    remainingSeconds = math.max(0, deadlineTimestamp - now)
  end
  local paymentInfo = self.StoreModule:GetCumulativeSignGiftPaymentInfo(gift.ID)
  local claimableDays = self.StoreModule:GetCumulativeSignGiftClaimableDays(gift.ID)
  local onShelfTimestamp = state.OnShelfTimestamp
  local purchaseEndTimestamp = state.PurchaseEndTimestamp
  local bCanPurchase = state.PurchaseState == PURCHASE_STATE_UNPURCHASED and state.bAuthoritative == true and nil ~= now and (true == state.bPermanent or nil ~= onShelfTimestamp and nil ~= purchaseEndTimestamp and now >= onShelfTimestamp and now < purchaseEndTimestamp)
  local purchaseButtonState = "Unknown"
  if state.PurchaseState == PURCHASE_STATE_UNPURCHASED then
    purchaseButtonState = bCanPurchase and "Available" or "Unavailable"
  elseif state.PurchaseState == PURCHASE_STATE_PURCHASED then
    purchaseButtonState = "Purchased"
  end
  local bCanClaim = state.bAuthoritative == true and state.PurchaseState == PURCHASE_STATE_PURCHASED and _SP.SPUtil.CountTableNum(claimableDays) > 0 and nil ~= now and (true == state.bPermanent or nil ~= state.TakeDownTimestamp and now < state.TakeDownTimestamp)
  local claimButtonState = "Unavailable"
  if _SP.SPUtil.CountTableNum(claimableDays) > 0 then
    claimButtonState = bCanClaim and "Available" or "Unavailable"
  elseif state.PurchaseState == PURCHASE_STATE_PURCHASED then
    claimButtonState = "NoClaimableReward"
  end
  local milestones = {}
  local rewards = self.StoreModule:GetCumulativeSignGiftRewards(gift.ID)
  for _, reward in ipairs(rewards) do
    milestones[_SP.SPUtil.CountTableNum(milestones) + 1] = self:_BuildMilestone(reward, state.PurchaseState, state.AccumulatedDays, state.ClaimedDays)
  end
  local currencySymbol, priceNumber = _GetChargePriceDisplay(gift.ChargeID, self.PaymentModule)
  return {
    bVisible = true,
    GiftID = gift.ID,
    ChargeID = gift.ChargeID,
    PurchaseState = state.PurchaseState,
    Source = state.Source,
    bAuthoritative = state.bAuthoritative == true,
    bPermanent = true == state.bPermanent,
    Title = gift.Title or 0,
    SubTitle = gift.SubTitle or 0,
    DiscountLabel = gift.DiscountLabel or 0,
    InfoID = gift.InfoID or 0,
    DeadlineTimestamp = deadlineTimestamp,
    DeadlineType = deadlineType,
    RemainingSeconds = remainingSeconds,
    AccumulatedDays = state.AccumulatedDays or 0,
    PurchaseButtonState = purchaseButtonState,
    bCanPurchase = bCanPurchase,
    ClaimButtonState = claimButtonState,
    bCanClaim = bCanClaim,
    CurrencySymbol = currencySymbol,
    PriceNumber = priceNumber,
    PaymentInfo = _CopyPaymentInfo(paymentInfo),
    Milestones = milestones,
    bSystemDisable = true == state.bSystemDisable
  }
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:RefreshRenderModel()
  self._RenderModel = _SP.SPUtil.MakeDeepConst(self:_BuildRenderModel())
  if self.SysStoreUI:GetActiveTabSystem() == self then
    local MainController = self:GetMainUMGController()
    if MainController and MainController.bIsShow then
      MainController:UpdateRulesFeatureKey(self:GetRulesFeatureKey())
      self.SysStoreUI:TryMarkTabNewRedDotRead(self.ChargeType)
    end
  end
  self.Delegate_CumulativeSignGiftRenderModelChanged:Broadcast(self._RenderModel)
  return self._RenderModel
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetRenderModel()
  if self._RenderModel == nil then
    self._RenderModel = _SP.SPUtil.MakeDeepConst(self:_BuildRenderModel())
  end
  return self._RenderModel
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:UpdateGoodsListStyle(parentWidget, widgetSlot)
  if self.SysStoreUI:GetActiveTabSystem() ~= self then
    return false
  end
  local bMounted = self.SysUtilUI:RegisterGoodsUMGByType(GOODS_BOX_TYPE, WIDGET_NAME, parentWidget, widgetSlot)
  if not bMounted then
    return false
  end
  local renderModel = self:RefreshRenderModel()
  self.Delegate_CumulativeSignGiftPageMounted:Broadcast(self.SysUtilUI.GoodsListPanelLuaObject, GOODS_BOX_TYPE, renderModel)
  return true
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:RequestPurchase(giftID)
  local renderModel = self:GetRenderModel()
  giftID = tonumber(giftID) or renderModel.GiftID
  if not renderModel.bCanPurchase or giftID ~= renderModel.GiftID or self.ChargeType == nil then
    return false
  end
  local PayGoodsID = renderModel.ChargeID and 0 ~= renderModel.ChargeID and tostring(renderModel.ChargeID) or ""
  self.SysStoreUI:TrackDataReport_Store_PayClick({
    product_id = giftID,
    goods_id = PayGoodsID,
    goods_num = 1,
    button_name = "1"
  })
  self.SysStoreUI:RecordTrackPendingPurchase(self.ChargeType, giftID, PayGoodsID, 1, true)
  return self.StoreModule:BuyChargeGoods(self.ChargeType, giftID)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:RequestClaimAll(giftID)
  local renderModel = self:GetRenderModel()
  giftID = tonumber(giftID) or renderModel.GiftID
  if not renderModel.bCanClaim or giftID ~= renderModel.GiftID then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_CumulativeSignGift:RequestClaimAll unavailable GiftID[%s]", tostring(giftID))
    return false
  end
  return self.StoreModule:RequestClaimCumulativeSignGift(giftID)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OpenRewardItemPreview(milestoneIndex, itemIndex)
  itemIndex = tonumber(itemIndex) or 0
  local milestone = self:GetRenderModel().Milestones[tonumber(milestoneIndex) or 0]
  if nil == milestone or nil == milestone.Items[itemIndex] or nil == self.PopupModule then
    return false
  end
  local itemListIDs = {}
  local itemNumList = {}
  for _, item in ipairs(milestone.Items) do
    itemListIDs[_SP.SPUtil.CountTableNum(itemListIDs) + 1] = item.ItemID
    itemNumList[_SP.SPUtil.CountTableNum(itemNumList) + 1] = item.ItemCount
  end
  self.PopupModule:OnShowPropsTips({
    ItemListIds = itemListIDs,
    CurClickIndex = itemIndex,
    ItemNumList = itemNumList
  }, "StoreUIV2_CumulativeSignGift")
  return true
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:GetRulesFeatureKey()
  local renderModel = self:GetRenderModel()
  local infoID = renderModel.InfoID
  if not renderModel.bVisible or self.FeatureInfoModule == nil or type(infoID) ~= "number" or infoID <= 0 then
    return nil
  end
  local tableTypes = _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  local tableType = tableTypes and tableTypes.C_FeatureInfoTable or nil
  local infoRow = nil ~= tableType and _SP.DataManager:GetTableRowByID(tableType, infoID) or nil
  local featureKey = infoRow and infoRow.FeatureKey or nil
  if type(featureKey) ~= "string" or "" == featureKey then
    return nil
  end
  return featureKey
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OpenRules()
  local featureKey = self:GetRulesFeatureKey()
  if nil == featureKey then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_CumulativeSignGift:OpenRules invalid InfoID[%s]", tostring(self:GetRenderModel().InfoID))
    return false
  end
  self.FeatureInfoModule:ShowFeatureInfo(featureKey)
  return true
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnStoreDataUpdate(chargeType)
  if chargeType ~= self.ChargeType then
    return
  end
  self:RefreshRenderModel()
  self.SysStoreUI:RefreshStorePage(chargeType)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnStorePayResult(chargeType, payRet)
  if chargeType ~= self.ChargeType then
    return
  end
  self.SysStoreUI:OnTrackPayResult(chargeType, payRet, true)
  if not payRet or 0 == payRet.ret or self.SysPopupUI then
  end
  self.Delegate_CumulativeSignGiftPayResult:Broadcast(payRet)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:OnPaymentProductInfoUpdated()
  self:RefreshRenderModel()
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:RegisterDelegate_PageMounted(luaObject, callback, ...)
  return self.Delegate_CumulativeSignGiftPageMounted:Register(luaObject, callback, ...)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:UnRegisterDelegate_PageMounted(bindID)
  self.Delegate_CumulativeSignGiftPageMounted:UnRegister(bindID)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:RegisterDelegate_RenderModelChanged(luaObject, callback, ...)
  return self.Delegate_CumulativeSignGiftRenderModelChanged:Register(luaObject, callback, ...)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:UnRegisterDelegate_RenderModelChanged(bindID)
  self.Delegate_CumulativeSignGiftRenderModelChanged:UnRegister(bindID)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:RegisterDelegate_PayResult(luaObject, callback, ...)
  return self.Delegate_CumulativeSignGiftPayResult:Register(luaObject, callback, ...)
end

function s_CSM_SUIV2_StoreUI_CumulativeSignGift:UnRegisterDelegate_PayResult(bindID)
  self.Delegate_CumulativeSignGiftPayResult:UnRegister(bindID)
end

return s_CSM_SUIV2_StoreUI_CumulativeSignGift
