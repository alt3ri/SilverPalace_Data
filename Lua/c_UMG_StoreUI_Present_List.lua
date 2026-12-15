local c_UMG_StoreUI_Present_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_Present_List:OnInitialize()
  self.SysUtilUI = self:GetSubModuleSystem("StoreUI_Util")
  self.SysGiftGoodsUI = self:GetSubModuleSystem("GiftGoodsSys")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.SoldOutState = 0
  self.NotAvailable = 1
  self.Handle_ItemListChild = {}
  self.ListSuggestedRefresh = nil
end

function c_UMG_StoreUI_Present_List:OnUnInitialize()
end

function c_UMG_StoreUI_Present_List:OnShow()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:RegisterHandles()
  self:RefreshItemListCount()
end

function c_UMG_StoreUI_Present_List:OnHidden()
  self:UnRegisterHandles()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_StoreUI_Present_List:RegisterHandles()
  self.Handle_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Multi.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Handle_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Multi.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.Handle_GoodsListRefreshByIntervalTime = self.SysUtilUI:RegisterDelegate_GoodsListRefreshByIntervalTime(self, self.OnGoodsListRefreshByIntervalTime)
  self.Handle_GoodsRedDotActiveChange = self.RedDotUIModule:RegisterRedDotNodeActiveChange(self, self.OnGoodsRedDotActiveChange)
end

function c_UMG_StoreUI_Present_List:UnRegisterHandles()
  if self.Handle_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemList)
    self.Handle_ItemList = nil
  end
  if self.Handle_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListReleased)
    self.Handle_ItemListReleased = nil
  end
  for _, v in pairs(self.Handle_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Handle_ItemListChild = {}
  if self._GoodsRedDotRegisterIds then
    for _, Old in pairs(self._GoodsRedDotRegisterIds) do
      self.SysGiftGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
    end
    self._GoodsRedDotRegisterIds = {}
  end
  if self.Handle_GoodsListRefreshByIntervalTime then
    self.SysUtilUI:UnRegisterDelegate_GoodsListRefreshByIntervalTime(self.Handle_GoodsListRefreshByIntervalTime)
    self.Handle_GoodsListRefreshByIntervalTime = nil
  end
  if self.Handle_GoodsRedDotActiveChange then
    self.RedDotUIModule:UnRegisterRedDotNodeActiveChange(self.Handle_GoodsRedDotActiveChange)
    self.Handle_GoodsRedDotActiveChange = nil
  end
end

function c_UMG_StoreUI_Present_List:OnGoodsListRefreshByIntervalTime()
  self:RefreshItemListTime()
end

function c_UMG_StoreUI_Present_List:RefreshItemListCount()
  local CurItemListCount = self.SysGiftGoodsUI:GetCurGoodsCount()
  self.ListSuggestedRefresh = nil
  self.WidgetBP.UniFallView_Multi:BP_SetListItems(CurItemListCount)
  self.WidgetBP.UniFallView_Multi:BP_SetSelectedItem(0)
end

function c_UMG_StoreUI_Present_List:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local SingleGoodsInfo = self.SysGiftGoodsUI:MakeSingleGoodsInfo(itemIndex)
  if nil == SingleGoodsInfo then
    return
  end
  self.IconLoader:LoadIcon(SingleGoodsInfo.Icon_Path, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Item_Icon)
  self.IconLoader:LoadIcon(SingleGoodsInfo.BG_Icon, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Img_Bg_Quality)
  self:UpdateItemStateInfo(ItemListChild, SingleGoodsInfo)
  local TagSuggest = self:UpdateLimitedTagInfo(ItemListChild, SingleGoodsInfo)
  self:UpdateListSuggestedRefreshTime(TagSuggest)
  if SingleGoodsInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency then
    self:InitItemIconByGameCurrencyInfo(ItemListChild, SingleGoodsInfo, SingleGoodsInfo.FakeOriginalPrice)
  elseif SingleGoodsInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency then
    self:InitItemIconByFiatCurrencyInfo(ItemListChild, SingleGoodsInfo, SingleGoodsInfo.FakeOriginalPrice)
  end
  self.SysUtilUI:InitItemTagInfo(ItemListChild, SingleGoodsInfo)
  local GoodNameTextID = SingleGoodsInfo.Name_Key or 0
  local GoodName = _SP.MultiLanguageManager:GetLanguageTransData(GoodNameTextID)
  if SingleGoodsInfo.ItemNum and SingleGoodsInfo.ItemNum > 1 then
    GoodName = string.format("%s x%s", GoodName or "", tostring(SingleGoodsInfo.ItemNum))
  end
  ItemListChild.Text_Name:SetText(GoodName)
  if self.Handle_ItemListChild[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListChild[itemIndex])
  end
  self.Handle_ItemListChild[itemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, self.OnClicked_ItemListChild, itemIndex)
  self._GoodsRedDotRegisterIds = self._GoodsRedDotRegisterIds or {}
  if self._GoodsRedDotRegisterIds[itemIndex] then
    local Old = self._GoodsRedDotRegisterIds[itemIndex]
    self.SysGiftGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
  end
  local RegId, NewRegId = self.SysGiftGoodsUI:RegisterGoodsRedDot(SingleGoodsInfo.GoodsId, ItemListChild.UMG_Common_RedDot)
  self._GoodsRedDotRegisterIds[itemIndex] = {RegId = RegId, NewRegId = NewRegId}
end

function c_UMG_StoreUI_Present_List:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  if self.Handle_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListChild[IndexNum])
    self.Handle_ItemListChild[IndexNum] = nil
  end
  if self._GoodsRedDotRegisterIds and self._GoodsRedDotRegisterIds[IndexNum] then
    local Old = self._GoodsRedDotRegisterIds[IndexNum]
    self.SysGiftGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
    self._GoodsRedDotRegisterIds[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Present_List:OnClicked_ItemListChild(delegateID, ItemIndex)
  self.SysGiftGoodsUI:OnItemClickPopup(ItemIndex)
end

function c_UMG_StoreUI_Present_List:OnGoodsRedDotActiveChange(RedDotConfigId, DynamicId, bActive)
  local Enum = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if RedDotConfigId ~= Enum.ChargeGoods and RedDotConfigId ~= Enum.ChargeGoods_New then
    return
  end
  if not self.WidgetBP then
    return
  end
  local ItemIndex = self.SysGiftGoodsUI:GetCurGoodsIndexById(DynamicId)
  if nil == ItemIndex then
    return
  end
  local ItemListChild = self.WidgetBP.UniFallView_Multi:GetEntryWidgetFromItem(ItemIndex)
  if ItemListChild then
    self.SysUtilUI:InitItemTagInfo(ItemListChild, self.SysGiftGoodsUI:MakeSingleGoodsInfo(ItemIndex))
  end
end

function c_UMG_StoreUI_Present_List:UpdatePrediscountPriceDisplay(ItemListChild, FakePriceStr)
  local bShow = nil ~= FakePriceStr and "" ~= FakePriceStr and "0" ~= FakePriceStr and 0 ~= FakePriceStr
  if bShow then
    ItemListChild.Overlay_PrediscountPrice:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.Text_PrediscountPrice:SetText(FakePriceStr)
  else
    ItemListChild.Overlay_PrediscountPrice:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_StoreUI_Present_List:UpdateItemStateInfo(ItemListChild, SingleGoodsInfo)
  ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.Collapsed)
  local SoldOutEnum = _SP.DataManager.DataEnumTypeConfig.SoldOutDisplayType
  local LimitCount = SingleGoodsInfo.LimitCount or 0
  local ShouldCut = false
  local bSoldOut = LimitCount > 0 and (SingleGoodsInfo.RemainingCount or 0) <= 0
  if bSoldOut and SingleGoodsInfo.Sold_Out_Display == SoldOutEnum.Disappear then
    ItemListChild:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  ItemListChild:SetVisibility(UE.ESlateVisibility.Visible)
  if LimitCount > 0 then
    local TempLimitPurchaseStr = self.SysUtilUI:GetPeriodRefreshTimeStamp(SingleGoodsInfo.LimitType) or ""
    ItemListChild.CornerTag_PurchaseLimit.TextLimit:SetText(TempLimitPurchaseStr)
    ItemListChild.CornerTag_PurchaseLimit.TextLimitCount:SetText(tostring(SingleGoodsInfo.RemainingCount) .. "/" .. tostring(SingleGoodsInfo.LimitCount))
    ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if bSoldOut and SingleGoodsInfo.Sold_Out_Display ~= SoldOutEnum.Disappear then
      ShouldCut = true
      ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.SW_NotForSale:SetActiveWidgetIndex(self.SoldOutState)
      local TextKey = SingleGoodsInfo.Sold_Out_Display == SoldOutEnum.ShowHave and "Owned" or "SoldOut"
      ItemListChild.TextSellOut:SetText(self.SysUtilUI:localizationTextByText(TextKey))
    end
  end
  if not bSoldOut and SingleGoodsInfo.RequirementMet == false then
    ShouldCut = true
    ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.SW_NotForSale:SetActiveWidgetIndex(self.NotAvailable)
    local TempTextStr = self.SysUtilUI:GetRequirementText(SingleGoodsInfo.RequirementType, SingleGoodsInfo.RequirementParam) or self.SysUtilUI:localizationTextByText("NotAvailable")
    ItemListChild.Text_SellOut:SetText(TempTextStr)
  end
  if ItemListChild.Panel_Abnormal then
    if SingleGoodsInfo.SystemDisable then
      ShouldCut = true
      ItemListChild.Panel_Abnormal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Panel_Abnormal:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local OverlayCut = ItemListChild.Overlay_Cut
  if OverlayCut then
    OverlayCut:SetClipping(ShouldCut and UE.EWidgetClipping.ClipToBounds or UE.EWidgetClipping.Inherit)
  end
end

function c_UMG_StoreUI_Present_List:UpdateLimitedTagInfo(ItemListChild, SingleGoodsInfo)
  ItemListChild.CornerTag_DiscountTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.CornerTag_RefreshingTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  local DiscountStartTime = SingleGoodsInfo.DiscountStartTime
  local DiscountEndTime = SingleGoodsInfo.DiscountEndTime
  if DiscountEndTime and 0 ~= DiscountEndTime and self.SysUtilUI:InTargetTimeRange(DiscountStartTime, DiscountEndTime) then
    local TextCountdown, Suggest = self.SysUtilUI:GetLastTime(DiscountEndTime)
    if nil ~= TextCountdown then
      ItemListChild.CornerTag_DiscountTimeSale.Text_RefreshingTimeSale:SetText(TextCountdown)
      ItemListChild.CornerTag_DiscountTimeSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.Switch_Time:SetActiveWidgetIndex(2)
      return Suggest
    end
  end
  local StartTime = SingleGoodsInfo.OnShelfTime
  local EndTime = SingleGoodsInfo.TakeDownTime
  if EndTime and 0 ~= EndTime and self.SysUtilUI:InTargetTimeRange(StartTime, EndTime) then
    local TextCountdown, Suggest = self.SysUtilUI:GetLastTime(EndTime)
    if nil ~= TextCountdown then
      ItemListChild.CornerTag_LimitedTimeSale.Text_LimitedTimeSale:SetText(TextCountdown)
      ItemListChild.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.Switch_Time:SetActiveWidgetIndex(0)
      return Suggest
    end
  end
  local StoreLimitType = _SP.DataManager.DataEnumTypeConfig.StoreLimitType
  local LimitTypeNum = SingleGoodsInfo.LimitType
  if LimitTypeNum == StoreLimitType.Daily or LimitTypeNum == StoreLimitType.Weekly or LimitTypeNum == StoreLimitType.Monthly then
    local RefreshEndTime = self.SysUtilUI:GetPeriodRefreshEndTime(SingleGoodsInfo)
    if RefreshEndTime then
      local TextCountdown, Suggest = self.SysUtilUI:GetLastTime(RefreshEndTime)
      if nil ~= TextCountdown then
        ItemListChild.CornerTag_RefreshingTimeSale.Text_RefreshingTimeSale:SetText(TextCountdown)
        ItemListChild.CornerTag_RefreshingTimeSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        ItemListChild.Switch_Time:SetActiveWidgetIndex(1)
        return Suggest
      end
    end
  end
  return nil
end

function c_UMG_StoreUI_Present_List:RefreshItemListTime()
  local ListViewWidget = self.WidgetBP.UniFallView_Multi
  if not ListViewWidget then
    return
  end
  local ItemsNum = ListViewWidget:GetListItems()
  ItemsNum = ItemsNum - 1
  local SuggestedRefresh
  for Index = 0, ItemsNum do
    local ItemListChild = ListViewWidget:GetEntryWidgetFromItem(Index)
    if ItemListChild then
      local EntryIndex = ListViewWidget:GetEntryIndex(Index)
      local CurItemListData = self.SysGiftGoodsUI:MakeSingleGoodsInfo(EntryIndex)
      if CurItemListData then
        self:UpdateItemStateInfo(ItemListChild, CurItemListData)
        local Suggest = self:UpdateLimitedTagInfo(ItemListChild, CurItemListData)
        if Suggest and (not SuggestedRefresh or SuggestedRefresh > Suggest) then
          SuggestedRefresh = Suggest
        end
      end
    end
  end
  self.SysUtilUI:SetRefreshTime(SuggestedRefresh)
end

function c_UMG_StoreUI_Present_List:UpdateListSuggestedRefreshTime(Suggest)
  if Suggest and (not self.ListSuggestedRefresh or Suggest < self.ListSuggestedRefresh) then
    self.ListSuggestedRefresh = Suggest
  end
  self.SysUtilUI:SetRefreshTime(self.ListSuggestedRefresh)
end

function c_UMG_StoreUI_Present_List:InitItemIconByGameCurrencyInfo(ItemListChild, ItemInfo, FakeOriginalPrice)
  self:UpdatePrediscountPriceDisplay(ItemListChild, FakeOriginalPrice)
  local GameCurrencyType = ItemInfo.CurrencyItemID
  local GameCurrencyCostNum
  if ItemInfo.IsDiscount then
    GameCurrencyCostNum = tonumber(ItemInfo.DiscountPrice) or 0
  else
    GameCurrencyCostNum = ItemInfo.OriginalPrice or 0
  end
  local PlayerGameCurrencyNum = self.SysUtilUI:GetPlayerGameCurrencyNum(GameCurrencyType)
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, GameCurrencyType)
  if nil == MoneyData then
    _SP.Logger.LogWarning("c_asePopup_Base:InitItemIconByMoneyInfo MoneyData is nil")
    return false
  end
  if MoneyData.Icon ~= "" then
    ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(MoneyData.Icon, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Icon_Currency)
  else
    ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if GameCurrencyCostNum <= 0 then
    local FreeText = self.SysUtilUI:localizationTextByText("Free")
    ItemListChild.Text_Price:SetText(FreeText)
    return
  end
  local CoinsNumStr = tostring(GameCurrencyCostNum)
  if GameCurrencyCostNum > PlayerGameCurrencyNum then
    CoinsNumStr = "<Warn>" .. CoinsNumStr
  end
  ItemListChild.Text_Price:SetText(CoinsNumStr)
end

function c_UMG_StoreUI_Present_List:InitItemIconByFiatCurrencyInfo(ItemListChild, ItemInfo, FakeOriginalPrice)
  self:UpdatePrediscountPriceDisplay(ItemListChild, FakeOriginalPrice)
  local ShowPrice = ItemInfo.CurrencyRealPrice or 0
  ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.Text_Price:SetText(ShowPrice)
end

return c_UMG_StoreUI_Present_List
