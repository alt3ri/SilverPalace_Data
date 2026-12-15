local c_UMG_SpecialShopUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SpecialShopUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemOwnedNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDes = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDetailDes = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExchangeItemNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemExchangeMaxNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BuyText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoxRightVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Percent_Exchange = _SP.CommonDefine.WidgetLuaBindingType.float,
    ExchangeItemCost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTypeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoxLimitInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ImgLimitTimeVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitInfoRichText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitInfoBgSwit = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BuyBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SliderState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReduceBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    MaxBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemDesVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDetailDesVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BoxUniFallViewBuffVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PCVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Bind_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewShopItems.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Bind_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewShopItems.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.BindBuffList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewBuff.BP_OnEntryInitialized, self, self.RefreshBuffList)
  self.BindBuffListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewBuff.BP_OnEntryReleased, self, self.ReleasedBuffList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.SpecialShopUISys = self:GetSubModuleSystem("SpecialShopUI")
  self.SpecialShopUISys.Delegate_RefreshItemCount:Bind(self, self.RefreshItemListCount)
  self.SpecialShopUISys.Delegate_UpdatePurchaseInfo:Bind(self, self.UpdatePurchaseInfo)
  self.BindTab_ItemListChild = {}
  self.ItemSingleCost = 0
  self.ItemCostID = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
  self.ItemCurStoreNum = 0
  self.ExchangeCount = 0
  self.CurItemListChildIndex = -1
  self.CurItemListChildId = -1
  self.GoodGradeUITable = nil
  self.RichTextLimitInfoTab = {}
  self.ViewModelItemId = -1
  self:SetWidgetLuaBindingLocalizedText("BuyText", 1010700021)
end

function c_UMG_SpecialShopUI_Main:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemList)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListReleased)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffList)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffListReleased)
  if self.Bind_ItemListFinished then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Bind_ItemListFinished)
    self.Bind_ItemListFinished = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.SpecialShopUISys.Delegate_RefreshItemCount:UnBind()
  self.SpecialShopUISys.Delegate_UpdatePurchaseInfo:UnBind()
end

function c_UMG_SpecialShopUI_Main:OnShow()
  self.CurItemListChildIndex = -1
  self.RefreshItemListTimeCycle = 0
  self.popup = self:GetOtherSubModule("Popup")
  if self.popup then
    self.popup:OnCreateCurrencyWidget(self.WidgetName)
    self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_SpecialShopUI_Main:OnShow popup is nil")
  end
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTickFunc)
end

function c_UMG_SpecialShopUI_Main:OnTickFunc(DeltaTime)
  self:RefreshItemListTime(DeltaTime)
  self:EnableAutoChangeExchangeCount(DeltaTime)
end

function c_UMG_SpecialShopUI_Main:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.RefreshItemListTimeCycle = nil
  self.CurItemListChildIndex = -1
  self.CurItemListChildId = -1
  self:UnInitCoin()
end

function c_UMG_SpecialShopUI_Main:OnShowCurrencyWidget()
  self.UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  self:InitCoin()
end

function c_UMG_SpecialShopUI_Main:InitCoin()
  local currencyCostID = self.SpecialShopUISys:GetCurShopCostID()
  if not currencyCostID then
    return
  end
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, self.UMG_Common_CurrencyList.WidgetBP, self.UMG_Common_CurrencyList.ControllerID)
  self.popup:GetViewModel():OpenWidgetByID(self.UMG_Common_CurrencyList.ControllerID)
  self.UMG_Common_CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local currencyTypeList = {}
  currencyTypeList[1] = {
    currencyID = currencyCostID or 1,
    isShowAdd = true,
    luaObject = self,
    Callback = self.OnClickAddCoin,
    args = {Param_CoinType = currencyCostID}
  }
  self.UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs(currencyTypeList)
end

function c_UMG_SpecialShopUI_Main:OnClickAddCoin(ParamTab)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_SpecialShopUI_Main : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local a = {}
  a[1] = ParamTab.Param_CoinType
  local args = {ItemListIds = a, CurClickIndex = 1}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_SpecialShopUI_Main:UnInitCoin()
  if self.popup and self.bindCurrencyCreateHandle then
    if self.UMG_Common_CurrencyList then
      self.popup:GetViewModel():CloseWidgetByID(self.UMG_Common_CurrencyList.ControllerID)
      self.UMG_Common_CurrencyList = nil
    end
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_SpecialShopUI_Main:RefreshItemListCount()
  if self.CurItemListChildIndex > -1 then
    local ItemListDataSort = self.SpecialShopUISys:GetShopItemListDataSort()
    local ItemListData = self.SpecialShopUISys:GetShopItemListData()
    local ItemId = ItemListDataSort[self.CurItemListChildIndex] or 0
    local ChildInfo = ItemListData[ItemId]
    if ItemId == self.CurItemListChildId and ChildInfo.StoreNum <= 0 then
      self.CurItemListChildId = -1
      self.CurItemListChildIndex = -1
      self:SetWidgetLuaBindingValue("BoxRightVisi", UE.ESlateVisibility.Collapsed)
    end
  end
  local ItemListDataSort = self.SpecialShopUISys:GetShopItemListDataSort()
  local ItemsLen = _SP.SPUtil.CountTableNum(ItemListDataSort)
  self.WidgetBP.UniFallViewShopItems:BP_SetListItems(ItemsLen)
end

function c_UMG_SpecialShopUI_Main:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local ItemListDataSort = self.SpecialShopUISys:GetShopItemListDataSort()
  local ItemListData = self.SpecialShopUISys:GetShopItemListData()
  local ItemId = ItemListDataSort[IndexNum] or 0
  local ChildInfo = ItemListData[ItemId]
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700023)
  ItemListChild.TextSellOut:SetText(TempTextStr)
  TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700074)
  ItemListChild.TextLimit:SetText(TempTextStr)
  ItemListChild.InCartState:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ChildName = ""
  local IsSellOut = false
  if nil ~= ChildInfo then
    ChildName = ChildInfo.Name
    if 0 == ChildInfo.StoreNum then
      IsSellOut = true
    end
    if ChildInfo.IsLimitCount then
      ItemListChild.BoxLimitInfo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local LimitCountStrTab = {
        "0",
        "/",
        "0"
      }
      LimitCountStrTab[1] = tostring(ChildInfo.StoreNum)
      LimitCountStrTab[3] = tostring(ChildInfo.StoreMaxNum)
      local LimitCountStr = table.concat(LimitCountStrTab)
      ItemListChild.TextLimitCount:SetText(LimitCountStr)
    else
      ItemListChild.BoxLimitInfo:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if "" ~= ChildInfo.Cost_TypePath then
      self.IconLoader:LoadIcon(ChildInfo.Cost_TypePath, self, self.OnListLoadIcon, self.WidgetBP.UniFallViewShopItems, itemIndex, "Icon_Coin")
      ItemListChild.Icon_Coin:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Icon_Coin:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local MyCoinNum = self.SpecialShopUISys:GetPlayerCoinNum()
    local CoinsNumStr = tostring(ChildInfo.Cost_Money)
    if MyCoinNum < ChildInfo.Cost_Money then
      local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
      CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
    end
    if ChildInfo.DiscountVal > 0 then
      TempTextStr = tostring(ChildInfo.OriginalCost)
      ItemListChild.Text_PrediscountPrice:SetText(TempTextStr)
      local DiscountStrTab = {
        "-",
        "",
        "%"
      }
      DiscountStrTab[2] = tostring(ChildInfo.DiscountVal)
      TempTextStr = table.concat(DiscountStrTab)
      ItemListChild.Text_Discount:SetText(TempTextStr)
      ItemListChild.Overlay_PrediscountPrice:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.Overlay_Discount:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Overlay_PrediscountPrice:SetVisibility(UE.ESlateVisibility.Collapsed)
      ItemListChild.Overlay_Discount:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local args = {
      bShowMarkers = false,
      bShowItemNum = true,
      bShowSatiety = false
    }
    if "" ~= ChildInfo.BuffIcon then
      args.bShowMarkers = true
    end
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, ItemListChild, ChildInfo.ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.CommodityBG, args, true)
    ItemListChild.TextBlock_ItemNum:SetText(CoinsNumStr)
    local ExistTimeLimit, TextCountdown
    ExistTimeLimit = true
    TextCountdown = _SP.GameTimeClockSystem:GetRemainingTimeShowString(ChildInfo.LimitEndTime)
    if not TextCountdown or "" == TextCountdown then
      ExistTimeLimit = false
    end
    local IsCdLimit = ChildInfo.LimitTimeType >= _SP.DataManager.DataEnumTypeConfig.GoodsTimeType.NaturalMonth
    if ExistTimeLimit then
      if "0" == TextCountdown then
        self.SpecialShopUISys:ReqUpdateCurShopItems()
      end
      ItemListChild.Overlay_Countdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.BoxCountdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.TextCountdown:SetText(TextCountdown)
      local ClockIconPath = ""
      if IsCdLimit then
        ClockIconPath = self.ParentSubModule.SubModuleConfig.LimitTimeIconPath.LimitCycle
        ItemListChild.Img_Bg_Sales:SetColorAndOpacity(ItemListChild.SalesBgColor[1])
      else
        ClockIconPath = self.ParentSubModule.SubModuleConfig.LimitTimeIconPath.LimitOnce
        ItemListChild.Img_Bg_Sales:SetColorAndOpacity(ItemListChild.SalesBgColor[2])
      end
      ItemListChild.Img_Bg_Sales:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(ClockIconPath, self, self.OnLoadListIcon, self.WidgetBP.UniFallViewShopItems, itemIndex, "Img_Clock")
    else
      ItemListChild.Img_Bg_Sales:SetVisibility(UE.ESlateVisibility.Collapsed)
      ItemListChild.Overlay_Countdown:SetVisibility(UE.ESlateVisibility.Collapsed)
      ItemListChild.BoxCountdown:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  ItemListChild.ItemName:SetText(ChildName)
  if not IsSellOut then
    ItemListChild.DisAddCartState:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    ItemListChild.DisAddCartState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.DisAddCartStateSwit:SetActiveWidgetIndex(2)
    ItemListChild.DisAddCartStateSwit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  ItemListChild.Image_OnSele:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
  end
  self.BindTab_ItemListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_OnSele.OnClicked, self, function()
    self:OnClicked_ItemListChild(IndexNum, ItemId)
  end)
  if self.CurItemListChildId > 0 then
    if self.CurItemListChildId == ItemId then
      self.CurItemListChildIndex = -1
      self:OnClicked_ItemListChild(IndexNum, ItemId)
    else
      self:UpdateItemListChildEffect(IndexNum, false)
    end
  elseif self.CurItemListChildIndex < 0 and not IsSellOut then
    self:OnClicked_ItemListChild(IndexNum, ItemId)
  else
    self:UpdateItemListChildEffect(IndexNum, false)
  end
end

function c_UMG_SpecialShopUI_Main:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
    self.BindTab_ItemListChild[IndexNum] = nil
  end
end

function c_UMG_SpecialShopUI_Main:RefreshItemListTime(DeltaTime)
  if not self.RefreshItemListTimeCycle then
    return
  end
  if self.RefreshItemListTimeCycle < 5 then
    self.RefreshItemListTimeCycle = self.RefreshItemListTimeCycle + DeltaTime
    return
  end
  self.RefreshItemListTimeCycle = 0
  local ShopItemsListName = "UniFallViewShopItems"
  local ItemsNum = self.WidgetBP[ShopItemsListName]:GetListItems()
  ItemsNum = ItemsNum - 1
  for Index = 0, ItemsNum do
    local ChildWidget = self.WidgetBP[ShopItemsListName]:GetEntryWidgetFromItem(Index)
    if ChildWidget then
      local ExistTimeLimit = true
      local TextCountdown = ""
      local EntryIndex = self.WidgetBP[ShopItemsListName]:GetEntryIndex(Index)
      local ItemListDataSort = self.SpecialShopUISys:GetShopItemListDataSort()
      local ItemListData = self.SpecialShopUISys:GetShopItemListData()
      local ItemId = ItemListDataSort[EntryIndex + 1] or 0
      local ChildInfo = ItemListData[ItemId]
      if ChildInfo then
        TextCountdown = _SP.GameTimeClockSystem:GetRemainingTimeShowString(ChildInfo.LimitEndTime)
      end
      if "" == TextCountdown or not TextCountdown then
        ExistTimeLimit = false
      end
      if ExistTimeLimit then
        ChildWidget.Overlay_Countdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        ChildWidget.TextCountdown:SetText(TextCountdown)
        if "0" == TextCountdown then
          self.SpecialShopUISys:ReqUpdateCurShopItems()
        end
        if self.CurItemListChildId == ItemId and 0 == self.ViewModel.LimitInfoBgSwit then
          self.RichTextLimitInfoTab[1] = TextCountdown
          local RichTextLimitInfo = table.concat(self.RichTextLimitInfoTab)
          self:SetWidgetLuaBindingValue("LimitInfoRichText", RichTextLimitInfo)
        end
      else
        ChildWidget.Overlay_Countdown:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_SpecialShopUI_Main:OnClicked_ItemListChild(ItemTabIndex, ItemId)
  if self.CurItemListChildIndex ~= ItemTabIndex then
    if self.CurItemListChildIndex > -1 then
      self:UpdateItemListChildEffect(self.CurItemListChildIndex, false)
    end
    self.CurItemListChildIndex = ItemTabIndex
    self.CurItemListChildId = ItemId
    self:UpdateItemListChildEffect(self.CurItemListChildIndex, true)
  end
  if self.SpecialShopUISys then
    self.SpecialShopUISys:UpdatePurchaseInfo(ItemId)
    self.WidgetBP.ScrollBoxDesc:ScrollToStart()
  end
end

function c_UMG_SpecialShopUI_Main:UpdateItemListChildEffect(ItemListChildIndex, bShowSelectedUI)
  local CurChildWidget = self.WidgetBP.UniFallViewShopItems:GetEntryWidgetFromItem(ItemListChildIndex - 1)
  if CurChildWidget then
    if bShowSelectedUI then
      CurChildWidget.Image_OnSele:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      CurChildWidget.Image_OnSele:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_SpecialShopUI_Main:UpdatePurchaseInfo(ItemId, ItemShopSysData)
  self.SliderNumData = nil
  local ShopItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable, ItemId)
  if not ShopItemInfo then
    _SP.Logger.LogCfgError("P_ShopGoodsTable", ItemId, nil, "c_UMG_SpecialShopUI_Main:UpdatePurchaseInfo Get ShopItemInfo failed")
  end
  local GoodUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ShopItemInfo.ItemID)
  if not GoodUIInfo then
    _SP.Logger.LogCfgError("C_ItemUITable", ShopItemInfo.ItemID, nil, "c_UMG_SpecialShopUI_Main:UpdatePurchaseInfo Get ItemInfo failed")
  end
  if not GoodUIInfo then
    _SP.Logger.LogCfgError("P_ShopGoodsTable", ItemId, nil, "c_UMG_SpecialShopUI_Main:UpdatePurchaseInfo  Get GoodUITable ID:%d Data failed", ItemId)
  else
    if GoodUIInfo.Desc then
      self:SetWidgetLuaBindingValue("ItemDesVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      if type(GoodUIInfo.DescParams) == "table" and #GoodUIInfo.DescParams > 0 then
        self:SetWidgetLuaBindingLocalizedText("ItemDes", GoodUIInfo.Desc, nil, table.unpack(GoodUIInfo.DescParams))
      else
        self:SetWidgetLuaBindingLocalizedText("ItemDes", GoodUIInfo.Desc)
      end
    else
      self:SetWidgetLuaBindingValue("ItemDesVisi", UE.ESlateVisibility.Collapsed)
    end
    if GoodUIInfo.BackgroundDesc then
      self:SetWidgetLuaBindingValue("ItemDetailDesVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("ItemDetailDes", GoodUIInfo.BackgroundDesc)
    else
      self:SetWidgetLuaBindingValue("ItemDetailDesVisi", UE.ESlateVisibility.Collapsed)
    end
  end
  if not ItemShopSysData then
    self:SetWidgetLuaBindingValue("BoxRightVisi", UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWarn(string.format("c_UMG_SpecialShopUI_Main:UpdatePurchaseInfo  Get Shop Item SysData Failed  ShopItemId:%d", ItemId))
    return
  end
  local ItemsLen = _SP.SPUtil.CountTableNum(ItemShopSysData.BuffDesTab)
  if ItemsLen > 0 then
    self.WidgetBP.UniFallViewBuff:BP_SetListItems(ItemsLen)
    self:SetWidgetLuaBindingValue("BoxUniFallViewBuffVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BoxUniFallViewBuffVisi", UE.ESlateVisibility.Collapsed)
  end
  if ItemShopSysData.Cost_TypePath ~= "" then
    self.IconLoader:LoadIcon(ItemShopSysData.Cost_TypePath, self, self.OnLoadIcon, self.WidgetBP.CoinIcon)
  end
  self.RichTextLimitInfoTab = {
    "",
    "",
    "",
    "",
    "",
    "",
    ""
  }
  self.ViewModelItemId = ItemId
  local BagDataSys = self.ParentSubModule.MainModule.SubModules.PlayerDetailDataModule.SubSystems.BagData
  if BagDataSys then
    local ShopGoodInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable, ItemId)
    if ShopGoodInfo then
      local ShopGoodItemId = ShopGoodInfo.ItemID
      local ItemOwnedNum = BagDataSys:GetItemNumByID(ShopGoodItemId)
      if ItemOwnedNum then
        self:SetWidgetLuaBindingLocalizedText("ItemOwnedNum", 1010700039, nil, ItemOwnedNum)
      end
    else
      _SP.Logger.LogWarn(string.format("c_UMG_SpecialShopUI_Main:UpdatePurchaseInfo  Get ShopGoodsTable ID:%d Data failed", ItemId))
    end
  end
  self:SetWidgetLuaBindingValue("ItemName", ItemShopSysData.Name)
  if self.ViewModel.BoxRightVisi ~= UE.ESlateVisibility.SelfHitTestInvisible then
    self:SetWidgetLuaBindingValue("BoxRightVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.ItemSingleCost = ItemShopSysData.Cost_Money
  self.ItemCostID = self.SpecialShopUISys:GetCurShopCostID()
  local ItemTypeText = ""
  local ItemTypeTextId = self.SpecialShopUISys:GetItemTypeDesc(ItemShopSysData.ItemID)
  if ItemTypeTextId and "" ~= ItemTypeTextId then
    ItemTypeText = _SP.MultiLanguageManager:GetLanguageTransData(ItemTypeTextId)
  end
  self:SetWidgetLuaBindingValue("ItemTypeText", ItemTypeText)
  local MyCoinNum = self.SpecialShopUISys:GetPlayerCoinNum()
  self.ItemCurStoreNum = 0
  if ItemShopSysData.StoreNum < 1 then
    self:SetWidgetLuaBindingValue("LimitInfoBgSwit", 2)
    self:SetWidgetLuaBindingValue("ImgLimitTimeVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BoxLimitInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("LimitInfoRichText", 1010700023)
    self:SetBuyBtnEnable(false)
  elseif MyCoinNum < self.ItemSingleCost then
    self:SetWidgetLuaBindingValue("LimitInfoBgSwit", 1)
    self:SetWidgetLuaBindingValue("ImgLimitTimeVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BoxLimitInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("LimitInfoRichText", 1010700046)
    self:SetBuyBtnEnable(false)
    self:SetWidgetLuaBindingValue("ItemExchangeMaxNum", "1")
    _SP.Logger.Log(string.format("c_UMG_SpecialShopUI_Main:UpdatePurchaseInfo   MoneyCount:%d", MyCoinNum))
  else
    self:SetWidgetLuaBindingValue("LimitInfoBgSwit", 0)
    local ExistTimeLimit, TextCountdown
    ExistTimeLimit = true
    TextCountdown = _SP.GameTimeClockSystem:GetRemainingTimeShowString(ItemShopSysData.LimitEndTime)
    if "" == TextCountdown or not TextCountdown then
      ExistTimeLimit = false
    end
    if ExistTimeLimit then
      self.RichTextLimitInfoTab[1] = TextCountdown
      self:SetWidgetLuaBindingValue("ImgLimitTimeVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("ImgLimitTimeVisi", UE.ESlateVisibility.Collapsed)
    end
    local ItemCount = MyCoinNum / self.ItemSingleCost
    if ItemCount < ItemShopSysData.StoreNum then
      self.ItemCurStoreNum = math.floor(ItemCount)
    else
      self.ItemCurStoreNum = ItemShopSysData.StoreNum
    end
    if ItemShopSysData.IsLimitCount then
      if ExistTimeLimit then
        self.RichTextLimitInfoTab[2] = " | "
      end
      self.RichTextLimitInfoTab[3] = _SP.MultiLanguageManager:GetLanguageTransData(1010700018)
      self.RichTextLimitInfoTab[4] = ":"
      self.RichTextLimitInfoTab[5] = tostring(ItemShopSysData.StoreNum)
      self.RichTextLimitInfoTab[6] = "/"
      self.RichTextLimitInfoTab[7] = tostring(ItemShopSysData.StoreMaxNum)
      local RichTextLimitInfo = table.concat(self.RichTextLimitInfoTab)
      self:SetWidgetLuaBindingValue("LimitInfoRichText", RichTextLimitInfo)
    else
      self:SetWidgetLuaBindingValue("LimitInfoRichText", self.RichTextLimitInfoTab[1])
    end
    if not ExistTimeLimit and not ItemShopSysData.IsLimitCount then
      self:SetWidgetLuaBindingValue("BoxLimitInfoVisi", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("BoxLimitInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self:SetBuyBtnEnable(true)
  end
  if self.ItemCurStoreNum < 1 then
    self:SetWidgetLuaBindingValue("ItemExchangeMaxNum", "1")
  else
    local ItemCountMaxNumStr = tostring(self.ItemCurStoreNum)
    self:SetWidgetLuaBindingValue("ItemExchangeMaxNum", ItemCountMaxNumStr)
  end
  local InitSliderPercent = 0
  if self.ItemCurStoreNum <= 1 then
    InitSliderPercent = 1
  else
    InitSliderPercent = 0
  end
  self:SetWidgetLuaBindingValue("SliderState", true)
  self.WidgetBP.Slider_ExchangeCount:SetValue(InitSliderPercent)
  self:Slider_ExchangeCount_OnValueChanged(InitSliderPercent)
end

function c_UMG_SpecialShopUI_Main:RefreshBuffList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local CurSysData = self.SpecialShopUISys:GetShopItemListData()
  local CurItemSysData = CurSysData[self.CurItemListChildId]
  local BuyBuffDesc = CurItemSysData.BuffDesTab[IndexNum]
  if BuyBuffDesc then
    if CurItemSysData.BuffIcon ~= "" then
      self.IconLoader:LoadIcon(CurItemSysData.BuffIcon, self, self.OnListLoadIcon, self.WidgetBP.UniFallViewBuff, itemIndex, "Icon")
    end
    local desc_params = CurItemSysData.BuffDesParamsTab and CurItemSysData.BuffDesParamsTab[IndexNum]
    local RichTextHere
    if CurItemSysData.BuffDesParamsSeparator == "$" then
      local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
      RichTextHere = ItemTableReader and ItemTableReader:FormatItemEffectDescription(BuyBuffDesc, desc_params) or _SP.MultiLanguageManager:GetLanguageTransData(BuyBuffDesc)
    else
      if type(desc_params) == "string" and "" ~= desc_params then
        desc_params = _SP.SPUtil.split(desc_params, "#", true)
      end
      local desc = _SP.MultiLanguageManager:GetLanguageTransData(BuyBuffDesc)
      RichTextHere = type(desc_params) == "table" and #desc_params > 0 and _SP.LocalizeUtil.FormatText(desc, table.unpack(desc_params)) or desc
    end
    ItemListChild.Desc:SetText(RichTextHere)
  end
end

function c_UMG_SpecialShopUI_Main:ReleasedBuffList(delegateID, itemIndex, ItemListChild)
end

function c_UMG_SpecialShopUI_Main:SetBuyBtnEnable(bEnable)
  if self.ViewModel.BuyBtnState == bEnable then
    return
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor.A = 1
  if bEnable then
    SlateColor.SpecifiedColor.R = 0.005182
    SlateColor.SpecifiedColor.G = 0.004777
    SlateColor.SpecifiedColor.B = 0.004777
  else
    SlateColor.SpecifiedColor.R = 0.341915
    SlateColor.SpecifiedColor.G = 0.341915
    SlateColor.SpecifiedColor.B = 0.341915
  end
  self:SetWidgetLuaBindingValue("BuyBtnState", bEnable)
  self.WidgetBP.SPRichPurchase:SetDefaultColorAndOpacity(SlateColor)
end

function c_UMG_SpecialShopUI_Main:BtnClose_OnButtonClicked()
  self:CloseShop()
end

function c_UMG_SpecialShopUI_Main:CloseShop()
  self.ParentSubModule:TryExitSystem(true)
end

function c_UMG_SpecialShopUI_Main:Btn_Add_OnButtonClicked()
  if not self.ViewModel.AddBtnState then
    return
  end
  local CurMaxNum = self.ItemCurStoreNum
  if CurMaxNum > self.ExchangeCount then
    CurMaxNum = CurMaxNum - 1
    local Percent = self.ExchangeCount / CurMaxNum
    self.WidgetBP.Slider_ExchangeCount:SetValue(Percent)
  end
end

function c_UMG_SpecialShopUI_Main:Btn_Reduce_OnButtonClicked()
  if not self.ViewModel.ReduceBtnState then
    return
  end
  local ExchangeItemNum = self.ExchangeCount
  local CurMaxNum = self.ItemCurStoreNum - 1
  if ExchangeItemNum > 0 then
    ExchangeItemNum = ExchangeItemNum - 2
    local Percent = ExchangeItemNum / CurMaxNum
    self.WidgetBP.Slider_ExchangeCount:SetValue(Percent)
  end
end

function c_UMG_SpecialShopUI_Main:InitSliderData()
  self.SliderNumData = {}
  local CurMaxNum = self.ItemCurStoreNum - 1
  if CurMaxNum > 0 then
    for i = 1, self.ItemCurStoreNum do
      self.SliderNumData[i] = (i - 1) / CurMaxNum * 10000
      self.SliderNumData[i] = math.floor(self.SliderNumData[i])
    end
  elseif 0 == CurMaxNum then
    self.SliderNumData[1] = 10000
  end
end

function c_UMG_SpecialShopUI_Main:GetExchangeNumBySliderVal(SliderVal)
  if not self.SliderNumData then
    self:InitSliderData()
    return nil
  end
  local SliderValInt = math.floor(SliderVal * 10000)
  local ReturnVal = 0
  for i = 1, self.ItemCurStoreNum do
    if SliderValInt - self.SliderNumData[i] + 1 >= 0 then
      ReturnVal = i
    else
      break
    end
  end
  local CurVmPercentInt = math.floor(self.ViewModel.Percent_Exchange * 10000)
  if SliderValInt < CurVmPercentInt and (SliderValInt > self.SliderNumData[ReturnVal] + 1 or SliderValInt < self.SliderNumData[ReturnVal] - 1) and ReturnVal < self.ItemCurStoreNum then
    ReturnVal = ReturnVal + 1
  end
  local SliderPercentVal = self.SliderNumData[ReturnVal]
  if SliderPercentVal then
    SliderPercentVal = SliderPercentVal / 10000
  else
    SliderPercentVal = 1
  end
  return ReturnVal, SliderPercentVal
end

function c_UMG_SpecialShopUI_Main:Slider_ExchangeCount_OnValueChanged(fValue)
  local ExchangeCountTemp, PercentValue = self:GetExchangeNumBySliderVal(fValue)
  if not ExchangeCountTemp then
    self.ExchangeCount = (self.ItemCurStoreNum - 1) * fValue
    self.ExchangeCount = math.floor(self.ExchangeCount)
    self.ExchangeCount = self.ExchangeCount + 1
    PercentValue = fValue
  elseif ExchangeCountTemp == self.ExchangeCount then
    return
  else
    self.ExchangeCount = ExchangeCountTemp
  end
  self:SetWidgetLuaBindingValue("Percent_Exchange", fValue)
  local CoinsNumStr = ""
  local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
  if self.ItemCurStoreNum < 1 then
    self:SetWidgetLuaBindingLocalizedText("ExchangeItemNum", 1010700040, nil, 1)
    CoinsNumStr = tostring(self.ItemSingleCost)
    CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
  else
    self:SetWidgetLuaBindingLocalizedText("ExchangeItemNum", 1010700040, nil, self.ExchangeCount)
    local ExchangeItemCost = self.ItemSingleCost * self.ExchangeCount
    CoinsNumStr = tostring(ExchangeItemCost)
    local MyCoinNum = self.SpecialShopUISys:GetPlayerCoinNum()
    if ExchangeItemCost > MyCoinNum then
      CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
    end
  end
  self:SetWidgetLuaBindingValue("ExchangeItemCost", CoinsNumStr)
  if self.ItemCurStoreNum > 1 then
    if 1 == self.ExchangeCount then
      self:SetWidgetLuaBindingValue("AddBtnState", true)
      self:SetWidgetLuaBindingValue("MaxBtnState", true)
      self:SetWidgetLuaBindingValue("ReduceBtnState", false)
    elseif self.ExchangeCount == self.ItemCurStoreNum then
      self:SetWidgetLuaBindingValue("AddBtnState", false)
      self:SetWidgetLuaBindingValue("MaxBtnState", false)
      self:SetWidgetLuaBindingValue("ReduceBtnState", true)
    else
      self:SetWidgetLuaBindingValue("AddBtnState", true)
      self:SetWidgetLuaBindingValue("MaxBtnState", true)
      self:SetWidgetLuaBindingValue("ReduceBtnState", true)
    end
  else
    self:SetWidgetLuaBindingValue("ReduceBtnState", false)
    self:SetWidgetLuaBindingValue("AddBtnState", false)
    self:SetWidgetLuaBindingValue("MaxBtnState", false)
    self:SetWidgetLuaBindingValue("SliderState", false)
  end
end

function c_UMG_SpecialShopUI_Main:Btn_ToMaxNum_OnButtonClicked()
  if not self.ViewModel.MaxBtnState then
    return
  end
  self.WidgetBP.Slider_ExchangeCount:SetValue(1)
end

function c_UMG_SpecialShopUI_Main:Button_Buy_OnButtonClicked()
  if self.CurItemListChildId < 1 then
    return
  end
  local MyCoinNum = self.SpecialShopUISys:GetPlayerCoinNum()
  if MyCoinNum >= self.ExchangeCount then
    local ItemId = self.ViewModelItemId
    if self.ExchangeCount > 0 then
      local ItemIdAndCountData = {}
      local ItemIdAndCountTemp = {}
      ItemIdAndCountTemp.id = ItemId
      ItemIdAndCountTemp.num = self.ExchangeCount
      table.insert(ItemIdAndCountData, ItemIdAndCountTemp)
      self.SpecialShopUISys:ReqBuyItems(ItemIdAndCountData)
    end
  else
    self.SpecialShopUISys:ShowTipNoCoinForBuy(self.ItemCostID)
  end
end

function c_UMG_SpecialShopUI_Main:Button_Buy_Disable_OnButtonClicked()
  self.SpecialShopUISys:ShowTipNoCoinForBuy(self.ItemCostID)
end

function c_UMG_SpecialShopUI_Main:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_SpecialShopUI_Main:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_SpecialShopUI_Main:EnableAutoChangeExchangeCount(DTime)
  if self.ExchangeCountAutoAdd == nil then
    return
  end
  if nil ~= self.AutoChangeExchangeCountInterval then
    local NewTime = self.AutoChangeExchangeCountInterval + DTime
    if NewTime < 0.1 then
      self.AutoChangeExchangeCountInterval = NewTime
      return
    end
  end
  self.AutoChangeExchangeCountInterval = 0
  if self.ExchangeCountAutoAdd == true then
    self:Btn_Add_OnButtonClicked()
  elseif self.ExchangeCountAutoAdd == false then
    self:Btn_Reduce_OnButtonClicked()
  end
end

return c_UMG_SpecialShopUI_Main
