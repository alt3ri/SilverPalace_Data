local s_CSM_GCP_GoodsClickPopup_Common = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GCP_GoodsClickPopup_Common:OnConstruct(waitingList)
  self.CurWholeItemInfo = nil
  self.OpenDisplayPrice = nil
  self.PurchaseBlockReason = {
    ServerClosed = 1,
    Expired = 2,
    SoldOut = 3,
    InsufficientCurrency = 4,
    SystemDisabled = 5,
    HasSameTypeInShoppingCart = 6
  }
  self.ConfirmBtnDisableState = {
    Normal = 0,
    GrayOnly = 1,
    GrayNoHit = 2
  }
  self.RefreshTimer = 0
  self.RefreshTime = 3600
  self.DefaultRefreshTime = 3600
  self.Delegate_GoodsRefreshByIntervalTime = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BagItemChangedHandle = nil
end

function s_CSM_GCP_GoodsClickPopup_Common:OnInitialize(waitingList)
  self:EnsureBagItemChangedRegistered()
end

function s_CSM_GCP_GoodsClickPopup_Common:OnInitializeNetworkData(waitingList)
end

function s_CSM_GCP_GoodsClickPopup_Common:OnActive()
end

function s_CSM_GCP_GoodsClickPopup_Common:OnClear(waitingList)
end

function s_CSM_GCP_GoodsClickPopup_Common:OnUnInitialize()
  self:UnRegisterBagItemChanged()
  self.CurWholeItemInfo = nil
  self.OpenDisplayPrice = nil
  self.PlayerDetailDataModule = nil
  self.RefreshTime = self.DefaultRefreshTime
  self.RefreshTimer = 0
  if self.Delegate_GoodsRefreshByIntervalTime then
    self.Delegate_GoodsRefreshByIntervalTime:RemoveAll()
    self.Delegate_GoodsRefreshByIntervalTime = nil
  end
end

function s_CSM_GCP_GoodsClickPopup_Common:GetItemTableReader()
  return self:GetOtherSubModule("ItemTableReader")
end

function s_CSM_GCP_GoodsClickPopup_Common:EnsureBagItemChangedRegistered()
  if self.BagItemChangedHandle then
    return
  end
  local PlayerDetailDataModule = self.PlayerDetailDataModule or self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    return
  end
  self.PlayerDetailDataModule = PlayerDetailDataModule
  local BindID = PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnBagItemChanged)
  if BindID and -1 ~= BindID then
    self.BagItemChangedHandle = BindID
  end
end

function s_CSM_GCP_GoodsClickPopup_Common:UnRegisterBagItemChanged()
  if not self.BagItemChangedHandle then
    return
  end
  local PlayerDetailDataModule = self.PlayerDetailDataModule or self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.BagItemChangedHandle)
  end
  self.BagItemChangedHandle = nil
end

function s_CSM_GCP_GoodsClickPopup_Common:OnBagItemChanged(ItemDataList)
  local WholeInfo = self.CurWholeItemInfo
  if not (WholeInfo and self.ParentSubModule) or not self.ParentSubModule.SwitcherHandle then
    return
  end
  if WholeInfo.CurrencyType ~= _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency then
    return
  end
  local CurrencyItemID = tonumber(WholeInfo.CurrencyItemID)
  if not CurrencyItemID or type(ItemDataList) ~= "table" then
    return
  end
  for _, ItemData in pairs(ItemDataList) do
    if ItemData and tonumber(ItemData.ItemID) == CurrencyItemID then
      self.Delegate_GoodsRefreshByIntervalTime:Broadcast()
      return
    end
  end
end

function s_CSM_GCP_GoodsClickPopup_Common:RegisterPopupInfos(ItemArgs)
  self.RefreshTimer = 0
  local CurPlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if CurPlayerDetailDataModule then
    self.PlayerDetailDataModule = CurPlayerDetailDataModule
  end
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:RegisterPopupInfos PlayerDetailDataModule is nil")
  end
  self:EnsureBagItemChangedRegistered()
  local ItemTableReader = self:GetItemTableReader()
  if not ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:RegisterPopupInfos ItemTableReader is nil")
  end
  ItemArgs.ItemInfo = ItemTableReader and ItemArgs.ItemID and ItemTableReader:GetItemInfoById(ItemArgs.ItemID) or nil
  self.CurWholeItemInfo = ItemArgs
  self.OpenDisplayPrice = ItemArgs.Price
  self.CurBuyCount = 1
  self.CurTotalCost = self.CurWholeItemInfo.Price
  self:SyncEffectivePrice()
  self:SetRefreshTime(self:CalcSuggestedRefreshInterval())
end

function s_CSM_GCP_GoodsClickPopup_Common:GetItemType(ItemID)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  return ItemTableReader and ItemID and ItemTableReader:GetItemTypeByItemID(ItemID) or nil
end

function s_CSM_GCP_GoodsClickPopup_Common:GetItemShowType()
  return self.CurWholeItemInfo and self.CurWholeItemInfo.ItemInfo and self.CurWholeItemInfo.ItemInfo.ShowType
end

function s_CSM_GCP_GoodsClickPopup_Common:GetGoodsName()
  local WholeInfo = self.CurWholeItemInfo
  local GoodsName = WholeInfo and WholeInfo.Name
  if nil ~= GoodsName then
    if type(GoodsName) == "number" then
      GoodsName = _SP.MultiLanguageManager:GetLanguageTransData(GoodsName)
    end
  elseif WholeInfo and WholeInfo.ItemInfo and WholeInfo.ItemInfo.Name then
    GoodsName = _SP.MultiLanguageManager:GetLanguageTransData(WholeInfo.ItemInfo.Name)
  end
  GoodsName = GoodsName or ""
  if WholeInfo and WholeInfo.ItemNum and WholeInfo.ItemNum > 1 then
    GoodsName = string.format("%s x%s", GoodsName, tostring(WholeInfo.ItemNum))
  end
  return GoodsName
end

function s_CSM_GCP_GoodsClickPopup_Common:GetWholeGoodsInfo()
  return self.CurWholeItemInfo
end

function s_CSM_GCP_GoodsClickPopup_Common:GetItemInfoData()
  local WholeInfo = self.CurWholeItemInfo
  return WholeInfo and WholeInfo.ItemInfo
end

function s_CSM_GCP_GoodsClickPopup_Common:GetGoodsIcon()
  local ItemInfo = self:GetItemInfoData()
  return ItemInfo and ItemInfo.Icon
end

function s_CSM_GCP_GoodsClickPopup_Common:GetGoodsDesc()
  local ItemInfo = self:GetItemInfoData()
  if ItemInfo then
    return ItemInfo.Desc, ItemInfo.DescParams
  end
  return nil, nil
end

function s_CSM_GCP_GoodsClickPopup_Common:GetGoodsBackgroundDesc()
  local ItemInfo = self:GetItemInfoData()
  return ItemInfo and ItemInfo.BackgroundDesc
end

function s_CSM_GCP_GoodsClickPopup_Common:GetGoodsItemID()
  local WholeInfo = self.CurWholeItemInfo
  return WholeInfo and WholeInfo.ItemID
end

function s_CSM_GCP_GoodsClickPopup_Common:GetGoodsID()
  local WholeInfo = self.CurWholeItemInfo
  return WholeInfo and WholeInfo.GoodsID
end

function s_CSM_GCP_GoodsClickPopup_Common:GetIsSameTypeInShoppingCart()
  local WholeInfo = self.CurWholeItemInfo
  return nil ~= WholeInfo and WholeInfo.IsSameTypeInShoppingCart == true
end

function s_CSM_GCP_GoodsClickPopup_Common:GetItemInfoWithAttrData()
  local WholeInfo = self.CurWholeItemInfo
  local ItemTableReader = self:GetItemTableReader()
  if not (WholeInfo and WholeInfo.ItemID) or not ItemTableReader then
    return nil
  end
  return ItemTableReader:GetItemInfoById(WholeInfo.ItemID, {bIncludeAttrData = true})
end

function s_CSM_GCP_GoodsClickPopup_Common:InTargetTimeRange(StartTime, EndTime)
  StartTime = tonumber(StartTime)
  EndTime = tonumber(EndTime)
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime then
    return false
  end
  if nil ~= StartTime and 0 ~= StartTime and StartTime > CurTime then
    return false
  end
  if nil ~= EndTime and 0 ~= EndTime and EndTime - CurTime <= 0 then
    return false
  end
  return true
end

function s_CSM_GCP_GoodsClickPopup_Common:GetLastTime(EndTime)
  EndTime = tonumber(EndTime)
  if not EndTime then
    return nil, self.DefaultRefreshTime
  end
  local TimeStr = ""
  local OneDayTime = 86400
  local OneHourTime = 3600
  local OneMinTime = 60
  local CurrTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurrTime then
    return nil, self.DefaultRefreshTime
  end
  local DiffSeconds = os.difftime(EndTime, CurrTime)
  if DiffSeconds <= 0 then
    return nil, self.DefaultRefreshTime
  end
  local Days = math.floor(DiffSeconds / OneDayTime)
  local RemainingSeconds = DiffSeconds % OneDayTime
  local Hours = math.floor(RemainingSeconds / OneHourTime)
  RemainingSeconds = RemainingSeconds % OneHourTime
  local Minutes = math.floor(RemainingSeconds / OneMinTime)
  local Seconds = RemainingSeconds % OneMinTime
  local SuggestedRefreshTime = 1
  if Days > 0 then
    TimeStr = string.format("<Time d=%d h=%d></Time>", Days, Hours)
    SuggestedRefreshTime = DiffSeconds % OneHourTime
    if 0 == SuggestedRefreshTime then
      SuggestedRefreshTime = 1
    end
  elseif Hours > 0 then
    TimeStr = string.format("<Time h=%d m=%d></Time>", Hours, Minutes)
    SuggestedRefreshTime = DiffSeconds % OneMinTime
    if 0 == SuggestedRefreshTime then
      SuggestedRefreshTime = 1
    end
  elseif Minutes > 0 then
    TimeStr = string.format("<Time m=%d s=%d></Time>", Minutes, Seconds)
  elseif Seconds > 0 then
    local SecTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700247)
    TimeStr = UE.USPFunctionLibrary.FormatText_CPP(SecTrans, Seconds)
  else
    return nil, self.DefaultRefreshTime
  end
  TimeStr = _SP.RichTextUtil.TryRichTextConversation(TimeStr)
  return "<img id=\"T_Common_Icon_Countdown\"/>" .. TimeStr, SuggestedRefreshTime
end

function s_CSM_GCP_GoodsClickPopup_Common:IsInDiscount()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return false
  end
  local DiscountStartTime = tonumber(WholeInfo.DiscountStartTime)
  local DiscountEndTime = tonumber(WholeInfo.DiscountEndTime)
  if DiscountStartTime and 0 ~= DiscountStartTime and DiscountEndTime and 0 ~= DiscountEndTime then
    if not _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() then
      return WholeInfo.IsDiscount == true
    end
    return self:InTargetTimeRange(DiscountStartTime, DiscountEndTime)
  end
  return WholeInfo.IsDiscount == true
end

function s_CSM_GCP_GoodsClickPopup_Common:GetEffectivePrice()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return 0
  end
  local DisplayPrice = self.OpenDisplayPrice
  if nil == DisplayPrice then
    DisplayPrice = WholeInfo.Price
  end
  if self:IsInDiscount() then
    return DisplayPrice
  end
  if nil ~= WholeInfo.OriginalPrice then
    return WholeInfo.OriginalPrice
  end
  return DisplayPrice
end

function s_CSM_GCP_GoodsClickPopup_Common:SyncEffectivePrice()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return 0
  end
  local EffectivePrice = self:GetEffectivePrice()
  WholeInfo.Price = EffectivePrice
  return EffectivePrice
end

function s_CSM_GCP_GoodsClickPopup_Common:IsStaminaCurrency(ItemID)
  if not ItemID then
    return false
  end
  local StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  return nil ~= StaminaExchange and nil ~= StaminaExchange:GetStaminaTypeByItemID(ItemID, true)
end

function s_CSM_GCP_GoodsClickPopup_Common:GetCurrencyMoneyType(ItemID)
  local ItemTableReader = self:GetItemTableReader()
  if not ItemID or not ItemTableReader then
    return 0
  end
  return ItemTableReader:GetItemMoneyType(ItemID) or 0
end

function s_CSM_GCP_GoodsClickPopup_Common:IsCurrencyReplenishable(ItemID)
  if not ItemID then
    return false
  end
  if self:IsStaminaCurrency(ItemID) then
    return true
  end
  local ItemTableReader = self:GetItemTableReader()
  if ItemTableReader and ItemTableReader.IsPremiumCurrency and ItemTableReader:IsPremiumCurrency(ItemID) then
    return true
  end
  return self:CanExchange(ItemID)
end

function s_CSM_GCP_GoodsClickPopup_Common:GetPurchaseBlockReason()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo or WholeInfo.ItemID == nil then
    return self.PurchaseBlockReason.ServerClosed
  end
  if WholeInfo.SystemDisable then
    return self.PurchaseBlockReason.SystemDisabled
  end
  if (WholeInfo.LimitCount or 0) > 0 and (WholeInfo.RemainingCount or 0) <= 0 then
    return self.PurchaseBlockReason.SoldOut
  end
  if WholeInfo.RequirementMet == false then
    return self.PurchaseBlockReason.ServerClosed
  end
  if not self:InTargetTimeRange(WholeInfo.OnShelfTime, WholeInfo.TakeDownTime) then
    return self.PurchaseBlockReason.Expired
  end
  if WholeInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency and WholeInfo.CurrencyItemID then
    local CostNum = tonumber(WholeInfo.Price) or 0
    local TotalCost = tonumber(self.CurTotalCost) or tonumber(WholeInfo.Price) or 0
    CostNum = math.max(CostNum, TotalCost)
    if CostNum > 0 then
      local MyCoinNum = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetItemCount(WholeInfo.CurrencyItemID) or 0
      if CostNum > MyCoinNum then
        return self.PurchaseBlockReason.InsufficientCurrency
      end
    end
  end
  if WholeInfo.IsSameTypeInShoppingCart == true then
    return self.PurchaseBlockReason.HasSameTypeInShoppingCart
  end
  return nil
end

function s_CSM_GCP_GoodsClickPopup_Common:CalcCanPurchase()
  return self:GetPurchaseBlockReason() == nil
end

function s_CSM_GCP_GoodsClickPopup_Common:ApplyServerGoodsRefresh(GoodsData)
  local WholeInfo = self.CurWholeItemInfo
  if not GoodsData or not WholeInfo then
    return
  end
  if not self.ParentSubModule or not self.ParentSubModule.SwitcherHandle then
    return
  end
  if GoodsData.GoodsID ~= WholeInfo.GoodsID then
    return
  end
  if GoodsData.SystemDisable == nil or GoodsData.SystemDisable == WholeInfo.SystemDisable then
    return
  end
  WholeInfo.SystemDisable = GoodsData.SystemDisable
  self.Delegate_GoodsRefreshByIntervalTime:Broadcast()
end

function s_CSM_GCP_GoodsClickPopup_Common:GetMaxPurchaseCount()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return 999
  end
  local maxPurchaseNum = tonumber(WholeInfo.MaxCountOnce) or 999
  local LimitCount = WholeInfo.LimitCount or 0
  if LimitCount > 0 and WholeInfo.RemainingCount ~= nil then
    maxPurchaseNum = math.min(maxPurchaseNum, WholeInfo.RemainingCount)
  end
  if WholeInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency and WholeInfo.CurrencyItemID then
    local CostNum = tonumber(WholeInfo.Price) or 0
    if CostNum > 0 and self.PlayerDetailDataModule then
      local MyCoinNum = self.PlayerDetailDataModule:GetItemCount(WholeInfo.CurrencyItemID)
      maxPurchaseNum = math.min(maxPurchaseNum, math.floor(MyCoinNum / CostNum))
    end
  end
  return maxPurchaseNum
end

function s_CSM_GCP_GoodsClickPopup_Common:GetBlockReasonTextID(Reason)
  if Reason == self.PurchaseBlockReason.SoldOut then
    return 1010700023
  elseif Reason == self.PurchaseBlockReason.Expired then
    return 1010700023
  elseif Reason == self.PurchaseBlockReason.InsufficientCurrency then
    return 1010700046
  elseif Reason == self.PurchaseBlockReason.ServerClosed then
    return 1010700201
  elseif Reason == self.PurchaseBlockReason.SystemDisabled then
    return 1010700201
  elseif Reason == self.PurchaseBlockReason.HasSameTypeInShoppingCart then
    return 1010700024
  end
  return 1010700023
end

function s_CSM_GCP_GoodsClickPopup_Common:GetBlockReasonState(Reason)
  if Reason == self.PurchaseBlockReason.InsufficientCurrency or Reason == self.PurchaseBlockReason.HasSameTypeInShoppingCart then
    return 1
  end
  if nil == Reason then
    return 0
  end
  return 2
end

function s_CSM_GCP_GoodsClickPopup_Common:GetLimitPeriodEndTime(WholeInfo)
  if not WholeInfo then
    return nil
  end
  local LimitCount = WholeInfo.LimitCount or 0
  if LimitCount <= 0 then
    return nil
  end
  local LimitTypeNum = WholeInfo.LimitType
  local StoreLimitType = _SP.DataManager.DataEnumTypeConfig.StoreLimitType
  if LimitTypeNum == StoreLimitType.Daily then
    return _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
  elseif LimitTypeNum == StoreLimitType.Weekly then
    return _SP.GameTimeClockSystem:GetWeekRefreshTimestamp()
  elseif LimitTypeNum == StoreLimitType.Monthly then
    return _SP.GameTimeClockSystem:GetMonthRefreshTimestamp()
  end
  return nil
end

function s_CSM_GCP_GoodsClickPopup_Common:GetCurCountDownEndTime()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return nil
  end
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local DiscountEndTime = tonumber(WholeInfo.DiscountEndTime)
  if DiscountEndTime and 0 ~= DiscountEndTime and self:IsInDiscount() and (nil == CurTime or CurTime < DiscountEndTime) then
    return DiscountEndTime
  end
  local TakeDownTime = tonumber(WholeInfo.TakeDownTime)
  if nil ~= TakeDownTime and TakeDownTime > 0 and self:InTargetTimeRange(tonumber(WholeInfo.OnShelfTime), TakeDownTime) then
    return TakeDownTime
  end
  return self:GetLimitPeriodEndTime(WholeInfo)
end

function s_CSM_GCP_GoodsClickPopup_Common:CalcSuggestedRefreshInterval()
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime then
    return self.DefaultRefreshTime
  end
  local SuggestedRefreshTime = self.DefaultRefreshTime
  local CountDownEndTime = self:GetCurCountDownEndTime()
  if CountDownEndTime then
    local _, CountDownSuggestedRefreshTime = self:GetLastTime(CountDownEndTime)
    SuggestedRefreshTime = CountDownSuggestedRefreshTime or self.DefaultRefreshTime
  end
  local WholeInfo = self.CurWholeItemInfo
  if WholeInfo and not self:IsInDiscount() then
    local StartTime = tonumber(WholeInfo.DiscountStartTime)
    local DiscountEndTime = tonumber(WholeInfo.DiscountEndTime)
    if StartTime and 0 ~= StartTime and DiscountEndTime and 0 ~= DiscountEndTime then
      local RemainToStart = StartTime - CurTime
      if RemainToStart > 0 then
        SuggestedRefreshTime = math.min(SuggestedRefreshTime, math.max(1, math.ceil(RemainToStart)))
      end
    end
  end
  return math.max(1, math.min(self.DefaultRefreshTime, SuggestedRefreshTime))
end

function s_CSM_GCP_GoodsClickPopup_Common:RefreshFunctionTips()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return ""
  end
  local LimitNum = WholeInfo.LimitCount
  local StoreNum = WholeInfo.RemainingCount or 0
  local HasLimit = nil ~= LimitNum and LimitNum > 0
  local CountDownEndTime = self:GetCurCountDownEndTime()
  local CountDownStr = ""
  if CountDownEndTime then
    CountDownStr = self:GetLastTime(CountDownEndTime) or ""
  end
  local LimitPart = ""
  if HasLimit then
    LimitPart = _SP.MultiLanguageManager:GetLanguageTransData(1010700207) .. ":" .. StoreNum .. "/" .. LimitNum
  end
  local Parts = {}
  if "" ~= CountDownStr then
    Parts[_SP.SPUtil.CountTableNum(Parts) + 1] = CountDownStr
  end
  if "" ~= LimitPart then
    Parts[_SP.SPUtil.CountTableNum(Parts) + 1] = LimitPart
  end
  return table.concat(Parts, "  |  ")
end

function s_CSM_GCP_GoodsClickPopup_Common:RegisterDelegate_GoodsRefreshByIntervalTime(luaobject, callback, ...)
  return self.Delegate_GoodsRefreshByIntervalTime:Register(luaobject, callback, ...)
end

function s_CSM_GCP_GoodsClickPopup_Common:UnRegisterDelegate_GoodsRefreshByIntervalTime(bindId)
  self.Delegate_GoodsRefreshByIntervalTime:UnRegister(bindId)
end

function s_CSM_GCP_GoodsClickPopup_Common:OnCoreTick(DeltaTime)
  if not (self.CurWholeItemInfo and self.ParentSubModule) or not self.ParentSubModule.SwitcherHandle then
    self.RefreshTimer = 0
    return
  end
  self.RefreshTimer = self.RefreshTimer + DeltaTime
  if self.RefreshTimer < self.RefreshTime then
    return
  end
  self.RefreshTimer = 0
  self.Delegate_GoodsRefreshByIntervalTime:Broadcast()
  self:SetRefreshTime(self:CalcSuggestedRefreshInterval())
end

function s_CSM_GCP_GoodsClickPopup_Common:SetRefreshTime(RefreshTime)
  self.RefreshTime = RefreshTime or self.DefaultRefreshTime
end

function s_CSM_GCP_GoodsClickPopup_Common:SetCurPurchase(BuyCount, TotalCost)
  self.CurBuyCount = BuyCount or 1
  self.CurTotalCost = TotalCost
end

function s_CSM_GCP_GoodsClickPopup_Common:OnConfirmBtnClick()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return
  end
  local Reason = self:GetPurchaseBlockReason()
  if Reason == self.PurchaseBlockReason.SystemDisabled then
    self:ShowSystemDisabledToast()
    return
  end
  if Reason == self.PurchaseBlockReason.InsufficientCurrency then
    if WholeInfo.GrayedConfirmCallBack ~= nil then
      local InsufficientData = {
        Reason = Reason,
        GoodsID = WholeInfo.GoodsID,
        ItemID = WholeInfo.ItemID,
        CurrencyItemID = WholeInfo.CurrencyItemID,
        MissingNum = self:CalcInsufficientCurrencyNum()
      }
      if nil ~= WholeInfo.BindLuaObject then
        WholeInfo.GrayedConfirmCallBack(WholeInfo.BindLuaObject, InsufficientData)
      else
        WholeInfo.GrayedConfirmCallBack(InsufficientData)
      end
      return
    end
    self:ShowInsufficientCurrencyConfirmPopup()
    return
  end
  if nil ~= Reason then
    return
  end
  local Data = {
    GoodsID = WholeInfo.GoodsID,
    ItemID = WholeInfo.ItemID,
    BuyCount = self.CurBuyCount or 1,
    TotalCost = self.CurTotalCost
  }
  if nil ~= WholeInfo.ConfirmCallBack then
    if nil ~= WholeInfo.BindLuaObject then
      WholeInfo.ConfirmCallBack(WholeInfo.BindLuaObject, Data)
    else
      WholeInfo.ConfirmCallBack(Data)
    end
  else
    _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:OnConfirmBtnClick no ConfirmCallBack, close without purchase")
    self:CloseGoodsClickPopup()
  end
end

function s_CSM_GCP_GoodsClickPopup_Common:GetConfirmBtnDisableState()
  local Reason = self:GetPurchaseBlockReason()
  if nil == Reason then
    return self.ConfirmBtnDisableState.Normal
  end
  local WholeInfo = self.CurWholeItemInfo
  if Reason == self.PurchaseBlockReason.InsufficientCurrency and nil ~= WholeInfo and self:IsCurrencyReplenishable(WholeInfo.CurrencyItemID) then
    return self.ConfirmBtnDisableState.Normal
  end
  if Reason == self.PurchaseBlockReason.SystemDisabled then
    return self.ConfirmBtnDisableState.GrayOnly
  end
  return self.ConfirmBtnDisableState.GrayNoHit
end

function s_CSM_GCP_GoodsClickPopup_Common:CalcInsufficientCurrencyNum()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo then
    return 0
  end
  local TotalCost = tonumber(self.CurTotalCost) or tonumber(WholeInfo.Price) or 0
  local MyCoinNum = WholeInfo.CurrencyItemID and self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetItemCount(WholeInfo.CurrencyItemID) or 0
  return math.max(TotalCost - MyCoinNum, 0)
end

function s_CSM_GCP_GoodsClickPopup_Common:ShowInsufficientCurrencyConfirmPopup()
  local WholeInfo = self.CurWholeItemInfo
  if not WholeInfo or not WholeInfo.CurrencyItemID then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
  if nil == Popup then
    _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:ShowInsufficientCurrencyConfirmPopup PopupSystem not found")
    return
  end
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, WholeInfo.CurrencyItemID)
  local CurrencyName = MoneyData and MoneyData.Name and _SP.MultiLanguageManager:GetLanguageTransData(MoneyData.Name) or ""
  local Trans = _SP.MultiLanguageManager:GetLanguageTransData(1010700233)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = UE.USPFunctionLibrary.FormatText_CPP(Trans, tostring(self:CalcInsufficientCurrencyNum()), CurrencyName)
  args.confirmCallBack = self.OnInsufficientCurrencyConfirm
  args.cancelCallBack = self.OnInsufficientCurrencyCancel
  args.luaObject = self
  Popup:OnOpenDialog(args)
end

function s_CSM_GCP_GoodsClickPopup_Common:OnInsufficientCurrencyConfirm()
  local WholeInfo = self.CurWholeItemInfo
  self:CloseGoodsClickPopup()
  if WholeInfo then
    self:RouteCurrencyReplenish(WholeInfo.CurrencyItemID)
  end
end

function s_CSM_GCP_GoodsClickPopup_Common:OnInsufficientCurrencyCancel()
end

function s_CSM_GCP_GoodsClickPopup_Common:RouteCurrencyReplenish(CurrencyItemID)
  if not CurrencyItemID then
    return
  end
  local ItemTableReader = self:GetItemTableReader()
  if self:IsStaminaCurrency(CurrencyItemID) then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
      StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
    }, "StaminaExchangeUI")
    return
  end
  if ItemTableReader and ItemTableReader.IsPremiumCurrency and ItemTableReader:IsPremiumCurrency(CurrencyItemID) then
    _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
      _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney
    }, false)
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup and Popup.ShowCommonItemExchangePopup then
    if not self:CanExchange(CurrencyItemID) then
      if Popup.OnShowPropsTips then
        Popup:OnShowPropsTips({
          ItemListIds = {CurrencyItemID},
          CurClickIndex = 1
        })
      end
      return
    end
    local ItemExchangeModule = self:GetOtherSubModule("ItemExchange")
    if nil == ItemExchangeModule then
      _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:ItemExchangeModule is nil ")
      return
    end
    local _, SourceItemID = ItemExchangeModule:GetNeedItemID(CurrencyItemID)
    local ExchangeParams = {
      SourceItemID = SourceItemID or 0,
      TargetItemID = CurrencyItemID,
      LuaObject = self
    }
    if ItemTableReader and ItemTableReader.IsPremiumCurrency and ItemTableReader:IsPremiumCurrency(SourceItemID) then
      function ExchangeParams.OnExchangeFail()
        self:OpenGoRechargeConfirm(SourceItemID)
      end
    else
      function ExchangeParams.OnExchangeFail()
        self:ShowSourceInsufficientToast(SourceItemID)
      end
    end
    Popup:ShowCommonItemExchangePopup(ExchangeParams)
    return
  end
  _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:RouteCurrencyReplenish no path for currency " .. tostring(CurrencyItemID))
end

function s_CSM_GCP_GoodsClickPopup_Common:GoToRechargeStoreUI()
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
    _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney
  }, false)
end

function s_CSM_GCP_GoodsClickPopup_Common:OpenGoRechargeConfirm(SourceItemID)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:OpenGoRechargeConfirm Popup is nil")
    return
  end
  Popup:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(1010700230, nil, self:GetItemNameByID(SourceItemID)),
    confirmCallBack = self.GoToRechargeStoreUI,
    cancelCallBack = function()
    end,
    luaObject = self
  })
end

function s_CSM_GCP_GoodsClickPopup_Common:ShowSystemDisabledToast()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:ShowSystemDisabledToast Popup is nil")
    return
  end
  Popup:ShowToastWidgetByID(1011220083)
end

function s_CSM_GCP_GoodsClickPopup_Common:ShowSourceInsufficientToast(SourceItemID)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_GCP_GoodsClickPopup_Common:ShowSourceInsufficientToast Popup is nil")
    return
  end
  Popup:ShowToastWidgetByID(1010700260, nil, self:GetItemNameByID(SourceItemID))
end

function s_CSM_GCP_GoodsClickPopup_Common:GetItemNameByID(ItemID)
  local ItemTableReader = self:GetItemTableReader()
  if not ItemTableReader then
    return ""
  end
  local ItemData = ItemTableReader:GetItemInfoById(ItemID)
  local NameID = ItemData and (ItemData.NameID or ItemData.Name)
  return NameID and _SP.MultiLanguageManager:GetLanguageTransData(NameID) or ""
end

function s_CSM_GCP_GoodsClickPopup_Common:CanExchange(TargetItemID)
  TargetItemID = tonumber(TargetItemID) or 0
  if TargetItemID <= 0 then
    return false
  end
  local ItemExchangeModule = self:GetOtherSubModule("ItemExchange")
  if not ItemExchangeModule then
    return false
  end
  local bHasConfig, ExchangeData = ItemExchangeModule:GetExchangeItemCost(TargetItemID)
  if not bHasConfig or not ExchangeData then
    return false
  end
  return true
end

function s_CSM_GCP_GoodsClickPopup_Common:OnCancelBtnClick()
  local WholeInfo = self.CurWholeItemInfo
  if nil ~= WholeInfo and nil ~= WholeInfo.CancelCallBack then
    if nil ~= WholeInfo.BindLuaObject then
      WholeInfo.CancelCallBack(WholeInfo.BindLuaObject, WholeInfo)
    else
      WholeInfo.CancelCallBack(WholeInfo)
    end
  end
  self:CloseGoodsClickPopup()
end

function s_CSM_GCP_GoodsClickPopup_Common:OnCloseBtnClick()
  local WholeInfo = self.CurWholeItemInfo
  if nil ~= WholeInfo and nil ~= WholeInfo.CloseCallBack then
    if nil ~= WholeInfo.BindLuaObject then
      WholeInfo.CloseCallBack(WholeInfo.BindLuaObject, WholeInfo)
    else
      WholeInfo.CloseCallBack(WholeInfo)
    end
  end
  self:CloseGoodsClickPopup()
end

function s_CSM_GCP_GoodsClickPopup_Common:CloseGoodsClickPopup()
  self.ParentSubModule:CloseGoodsClickPopup()
end

return s_CSM_GCP_GoodsClickPopup_Common
