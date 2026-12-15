local c_UMG_StoreUI_Exchange_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_Exchange_List:OnInitialize()
  self.SysUtilUI = self:GetSubModuleSystem("StoreUI_Util")
  self.SysItemGoodsUI = self:GetSubModuleSystem("ItemGoodsSys")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.SoldOutState = 0
  self.NotAvailable = 1
  self.Handle_ItemListChild = {}
  self.ListSuggestedRefresh = nil
end

function c_UMG_StoreUI_Exchange_List:OnUnInitialize()
end

function c_UMG_StoreUI_Exchange_List:OnShow()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:RegisterHandles()
  self:RefreshItemListCount()
end

function c_UMG_StoreUI_Exchange_List:OnHidden()
  self:UnRegisterHandles()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_StoreUI_Exchange_List:RegisterHandles()
  self.Handle_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Handle_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.Handle_GoodsListRefreshByIntervalTime = self.SysUtilUI:RegisterDelegate_GoodsListRefreshByIntervalTime(self, self.OnGoodsListRefreshByIntervalTime)
  self.Handle_GoodsRedDotActiveChange = self.RedDotUIModule:RegisterRedDotNodeActiveChange(self, self.OnGoodsRedDotActiveChange)
end

function c_UMG_StoreUI_Exchange_List:UnRegisterHandles()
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
      self.SysItemGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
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

function c_UMG_StoreUI_Exchange_List:OnGoodsListRefreshByIntervalTime()
  self:RefreshItemListTime()
end

function c_UMG_StoreUI_Exchange_List:RefreshItemListCount()
  local CurItemListCount = self.SysItemGoodsUI:GetCurGoodsCount()
  self.ListSuggestedRefresh = nil
  self.WidgetBP.UniFallView_Item:BP_SetListItems(CurItemListCount)
  self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(0)
end

function c_UMG_StoreUI_Exchange_List:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local SingleGoodsInfo = self.SysItemGoodsUI:MakeSingleGoodsInfo(itemIndex)
  if nil == SingleGoodsInfo then
    return
  end
  ItemListChild.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.IconLoader:LoadIcon(SingleGoodsInfo.IconPath, self, self.OnListLoadGoodsIcon, ItemListChild, self.SysUtilUI:GetItemType(SingleGoodsInfo.ItemId))
  local ItemBGName = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.ExchangeBG, SingleGoodsInfo.Rare)
  if ItemBGName then
    self.IconLoader:LoadIcon(ItemBGName, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Img_Bg)
  end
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
    self.SysItemGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
  end
  local RegId, NewRegId = self.SysItemGoodsUI:RegisterGoodsRedDot(SingleGoodsInfo.GoodsId, ItemListChild.UMG_Common_RedDot)
  self._GoodsRedDotRegisterIds[itemIndex] = {RegId = RegId, NewRegId = NewRegId}
end

function c_UMG_StoreUI_Exchange_List:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  if self.Handle_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListChild[IndexNum])
    self.Handle_ItemListChild[IndexNum] = nil
  end
  if self._GoodsRedDotRegisterIds and self._GoodsRedDotRegisterIds[IndexNum] then
    local Old = self._GoodsRedDotRegisterIds[IndexNum]
    self.SysItemGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
    self._GoodsRedDotRegisterIds[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Exchange_List:OnClicked_ItemListChild(delegateID, ItemIndex)
  self.SysItemGoodsUI:OnItemClickPopup(ItemIndex)
end

function c_UMG_StoreUI_Exchange_List:OnGoodsRedDotActiveChange(RedDotConfigId, DynamicId, bActive)
  local Enum = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if RedDotConfigId ~= Enum.ChargeGoods and RedDotConfigId ~= Enum.ChargeGoods_New then
    return
  end
  if not self.WidgetBP then
    return
  end
  local ItemIndex = self.SysItemGoodsUI:GetCurGoodsIndexById(DynamicId)
  if nil == ItemIndex then
    return
  end
  local ItemListChild = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(ItemIndex)
  if ItemListChild then
    self.SysUtilUI:InitItemTagInfo(ItemListChild, self.SysItemGoodsUI:MakeSingleGoodsInfo(ItemIndex))
  end
end

function c_UMG_StoreUI_Exchange_List:UpdatePrediscountPriceDisplay(ItemListChild, FakePriceStr)
  local bShow = nil ~= FakePriceStr and "" ~= FakePriceStr and "0" ~= FakePriceStr and 0 ~= FakePriceStr
  ItemListChild.Text_PrediscountPrice:SetText(FakePriceStr or "")
  ItemListChild.Switch_Discount:SetActiveWidgetIndex(bShow and 0 or 1)
end

function c_UMG_StoreUI_Exchange_List:UpdateItemStateInfo(ItemListChild, SingleGoodsInfo)
  ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.Collapsed)
  local SoldOutEnum = _SP.DataManager.DataEnumTypeConfig.SoldOutDisplayType
  local LimitCount = SingleGoodsInfo.LimitCount or 0
  local bSoldOut = LimitCount > 0 and (SingleGoodsInfo.RemainingCount or 0) <= 0
  if bSoldOut and SingleGoodsInfo.Sold_Out_Display == SoldOutEnum.Disappear then
    ItemListChild:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  ItemListChild:SetVisibility(UE.ESlateVisibility.Visible)
  if LimitCount > 0 then
    ItemListChild.CornerTag_PurchaseLimit.TextLimit:SetText(self.SysUtilUI:localizationTextByText("PurchaseLimit"))
    ItemListChild.CornerTag_PurchaseLimit.TextLimitCount:SetText(tostring(SingleGoodsInfo.RemainingCount) .. "/" .. LimitCount)
    ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if bSoldOut and SingleGoodsInfo.Sold_Out_Display ~= SoldOutEnum.Disappear then
      ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.SW_NotForSale:SetActiveWidgetIndex(self.SoldOutState)
      local TextKey = SingleGoodsInfo.Sold_Out_Display == SoldOutEnum.ShowHave and "Owned" or "SoldOut"
      ItemListChild.TextSellOut:SetText(self.SysUtilUI:localizationTextByText(TextKey))
    end
  end
  if not bSoldOut and SingleGoodsInfo.RequirementMet == false then
    ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.SW_NotForSale:SetActiveWidgetIndex(self.NotAvailable)
    local TempTextStr = self.SysUtilUI:GetRequirementText(SingleGoodsInfo.RequirementType, SingleGoodsInfo.RequirementParam) or self.SysUtilUI:localizationTextByText("NotAvailable")
    ItemListChild.Text_SellOut:SetText(TempTextStr)
  end
  if ItemListChild.Panel_Abnormal then
    if SingleGoodsInfo.SystemDisable then
      ItemListChild.Panel_Abnormal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Panel_Abnormal:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_StoreUI_Exchange_List:UpdateLimitedTagInfo(ItemListChild, SingleGoodsInfo)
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

function c_UMG_StoreUI_Exchange_List:RefreshItemListTime()
  local ListViewWidget = self.WidgetBP.UniFallView_Item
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
      local CurItemListData = self.SysItemGoodsUI:MakeSingleGoodsInfo(EntryIndex)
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

function c_UMG_StoreUI_Exchange_List:UpdateListSuggestedRefreshTime(Suggest)
  if Suggest and (not self.ListSuggestedRefresh or Suggest < self.ListSuggestedRefresh) then
    self.ListSuggestedRefresh = Suggest
  end
  self.SysUtilUI:SetRefreshTime(self.ListSuggestedRefresh)
end

function c_UMG_StoreUI_Exchange_List:InitItemIconByGameCurrencyInfo(ItemListChild, SingleGoodsInfo, FakeOriginalPrice)
  self:UpdatePrediscountPriceDisplay(ItemListChild, FakeOriginalPrice)
  local GameCurrencyCostNum
  if SingleGoodsInfo.IsDiscount then
    GameCurrencyCostNum = tonumber(SingleGoodsInfo.DiscountPrice) or 0
  else
    GameCurrencyCostNum = SingleGoodsInfo.OriginalPrice or 0
  end
  local PlayerGameCurrencyNum = self.SysUtilUI:GetPlayerGameCurrencyNum(SingleGoodsInfo.CurrencyItemID)
  local GameCurrencyInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, SingleGoodsInfo.CurrencyItemID)
  if GameCurrencyInfo and GameCurrencyInfo.Icon ~= "" then
    ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(GameCurrencyInfo.Icon, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Icon_Currency)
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

function c_UMG_StoreUI_Exchange_List:InitItemIconByFiatCurrencyInfo(ItemListChild, SingleGoodsInfo, FakeOriginalPrice)
  self:UpdatePrediscountPriceDisplay(ItemListChild, FakeOriginalPrice)
  ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ShowPrice = tostring(SingleGoodsInfo.CurrencyRealPrice or 0)
  ItemListChild.Text_Price:SetText(ShowPrice)
end

function c_UMG_StoreUI_Exchange_List:OnListLoadGoodsIcon(Texture, ListWidget, ItemType)
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
    ListWidget.SW_Icon:SetActiveWidgetIndex(2)
    ListWidget.Image_WeaponIcon:SetBrushFromTexture(Texture)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    ListWidget.SW_Icon:SetActiveWidgetIndex(1)
    ListWidget.Icon_Character:SetBrushFromTexture(Texture)
  else
    ListWidget.SW_Icon:SetActiveWidgetIndex(0)
    ListWidget.Icon_Prop:SetBrushFromTexture(Texture)
  end
end

return c_UMG_StoreUI_Exchange_List
