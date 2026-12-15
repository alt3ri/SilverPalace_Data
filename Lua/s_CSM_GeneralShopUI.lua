local s_CSM_GeneralShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GeneralShopUI:OnConstruct(waitingList)
  self.ShopIdTab = {}
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  self.ShopPageSort = {}
  self.AllPageIdListSort = {}
  self.AllItemGroupList = {}
  self.CurShopId = -1
  self.CurShopPageId = 0
  self.PopItemId = -1
  self.CurShopMoneyType = {}
  self.RefreshItemListTimeCycle = nil
  self.RefreshItemListTimeThreshold = nil
  self:LoadDataTables()
  self.Delegate_RefreshItemCount = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_RefreshPopupInfo = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_RefreshItemTime = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_GeneralShopUI:LoadDataTables()
  self.P_ShopGoodsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable)
  self.C_ShopTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ShopTabTable)
  self.P_ShopTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ShopTable)
  self:BuildCommodityShopMapping()
end

function s_CSM_GeneralShopUI:BuildCommodityShopMapping()
  self._CommodityShopMap = {}
  if not self.P_ShopTable or not self.P_ShopGoodsTable then
    return
  end
  local groupToShopIDSet = {}
  for shopID, shopInfo in pairs(self.P_ShopTable) do
    if shopInfo.GoodsGroupArray then
      for _, gid in ipairs(shopInfo.GoodsGroupArray) do
        if not groupToShopIDSet[gid] then
          groupToShopIDSet[gid] = {}
        end
        groupToShopIDSet[gid][shopID] = true
      end
    end
  end
  for commodityID, goodsData in pairs(self.P_ShopGoodsTable) do
    local group = goodsData.Group
    if group and groupToShopIDSet[group] then
      self._CommodityShopMap[commodityID] = groupToShopIDSet[group]
    end
  end
end

function s_CSM_GeneralShopUI:OnInitialize(waitingList)
  self.ShopModule = self:GetOtherSubModule("ShopModule")
  self.ShopSys = self.ShopModule:GetSubModuleSystem("MainShopSystem")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.intelCenterLevel = self.IntelCenterModule and self.IntelCenterModule:GetIntelLevel() or 0
  self.OnBuyCommodityReturnHandle = self.ShopModule:RegisterBuyShopCommodityResult(self, self.OnBuyCommodityReturn)
  self.OnShopCommodityListHandle = self.ShopModule:RegisterShopCommodityUpdate(self, self.OnShopCommodityList)
  self.ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ObtainItems)
  if self.ObserverHandle then
    self.UIActiveObserveaHandle = self.ObserverHandle:RegisterOnSystemFunctionActive(self, self.OnObtainItemsUIActive)
  end
end

function s_CSM_GeneralShopUI:OnActive()
end

function s_CSM_GeneralShopUI:OnClear(waitingList)
end

function s_CSM_GeneralShopUI:OnUnInitialize()
  if self.ShopModule then
    if self.OnBuyCommodityReturnHandle then
      self.ShopModule:UnregisterBuyShopCommodityResult(self.OnBuyCommodityReturnHandle)
      self.OnBuyCommodityReturnHandle = nil
    end
    if self.OnShopCommodityListHandle then
      self.ShopModule:UnregisterShopCommodityUpdate(self.OnShopCommodityListHandle)
      self.OnShopCommodityListHandle = nil
    end
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.Delegate_RefreshItemCount then
    self.Delegate_RefreshItemCount:UnBind()
    self.Delegate_RefreshItemCount = nil
  end
  if self.Delegate_RefreshPopupInfo then
    self.Delegate_RefreshPopupInfo:UnBind()
    self.Delegate_RefreshPopupInfo = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.ObserverHandle then
    self.ObserverHandle:UnRegisterOnSystemFunctionActive(self.UIActiveObserveaHandle)
    self.ObserverHandle = nil
  end
end

function s_CSM_GeneralShopUI:OnCoreTick(DeltaTime)
  self:RefreshItemListTime(DeltaTime)
end

function s_CSM_GeneralShopUI:RefreshItemListTime(DeltaTime)
  if not self.RefreshItemListTimeCycle then
    return
  end
  local threshold = self.RefreshItemListTimeThreshold or 5
  if threshold > self.RefreshItemListTimeCycle then
    self.RefreshItemListTimeCycle = self.RefreshItemListTimeCycle + DeltaTime
    return
  end
  self.RefreshItemListTimeCycle = 0
  self.Delegate_RefreshItemTime:Broadcast()
end

function s_CSM_GeneralShopUI:RegisterRefreshItemTimeDelegate(luaobject, callback, ...)
  return self.Delegate_RefreshItemTime:Register(luaobject, callback, ...)
end

function s_CSM_GeneralShopUI:UnRegisterRefreshItemTimeDelegate(BindID)
  self.Delegate_RefreshItemTime:UnRegister(BindID)
end

function s_CSM_GeneralShopUI:IsCommodityInShopGroup(commodityID, shopGroupID)
  shopGroupID = shopGroupID or 1901
  if not self._CommodityShopMap then
    self:BuildCommodityShopMapping()
  end
  local shopIDSet = self._CommodityShopMap[commodityID]
  if not shopIDSet then
    return false
  end
  local shopGroupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopGroupTable, shopGroupID)
  if not shopGroupData or not shopGroupData.ShopList then
    return false
  end
  for _, targetShopID in ipairs(shopGroupData.ShopList) do
    if shopIDSet[targetShopID] then
      return true
    end
  end
  return false
end

function s_CSM_GeneralShopUI:GetShopAndPageByCommodity(commodityID)
  for _, shopId in ipairs(self.ShopIdTab) do
    local commodityInfo = self.ShopItemListData[shopId] and self.ShopItemListData[shopId][commodityID]
    if commodityInfo then
      local group = commodityInfo.Group
      local tabID
      if self.AllItemGroupList[shopId] then
        tabID = self.AllItemGroupList[shopId][group]
      end
      return shopId, tabID
    end
  end
  return nil, nil
end

function s_CSM_GeneralShopUI:InitShopsData()
  self.CurShopId = self.ParentSubModule.CurShopID
  local ShopInfo = self.ParentSubModule.ShopModule:GetShopInfoByID(self.CurShopId)
  if ShopInfo then
    local C_ShopGroupTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopGroupTable, ShopInfo.ShopGroup)
    if C_ShopGroupTableInfo and C_ShopGroupTableInfo.ShopList then
      self:InitShopId(self.CurShopId, C_ShopGroupTableInfo.ShopList)
    else
      self:InitShopId(self.CurShopId)
    end
  end
  return true
end

function s_CSM_GeneralShopUI:InitShopId(ShopID, ShopIdTab)
  _SP.Logger.LogFormat("s_CSM_GeneralShopUI:InitShopId ShopID:%q", ShopID)
  if ShopIdTab then
    _SP.DeepCopyTable(ShopIdTab, self.ShopIdTab)
  else
    self.ShopIdTab = {
      self.CurShopId
    }
  end
  self:InitShopsInfo()
  self:InitCurShopPageTypeInfo()
end

function s_CSM_GeneralShopUI:InitShopsInfo()
  if not self.ShopModule then
    _SP.Logger.LogWarn(string.format("s_CSM_GeneralShopUI:InitShopsInfo  Get MainShopSystem Failed"))
    return
  end
  if not self.P_ShopGoodsTable then
    _SP.Logger.LogWarn(string.format("s_CSM_GeneralShopUI:InitShopsInfo  Get P_ShopGoodsTable Failed"))
  end
  if not self.C_ShopTabTable then
    _SP.Logger.LogWarn(string.format("s_CSM_GeneralShopUI:InitShopsInfo  Get C_ShopTabTable Failed"))
    return false
  end
  self.AllItemGroupList = {}
  self.AllPageIdListSort = {}
  self.CurShopMoneyType = {}
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  local AllPageIdListTemp = {}
  for TabID, TabInfo in pairs(self.C_ShopTabTable) do
    for _, ShopId in pairs(self.ShopIdTab) do
      if TabInfo.ShopID == ShopId then
        AllPageIdListTemp[TabID] = 1
        self.AllItemGroupList[ShopId] = self.AllItemGroupList[ShopId] or {}
        for _, GoodsGroupId in pairs(TabInfo.GoodsGroupArray) do
          self.AllItemGroupList[ShopId][GoodsGroupId] = TabID
        end
        break
      end
    end
  end
  local AllPageIdListSortIndex = 0
  for TabID, _ in pairs(AllPageIdListTemp) do
    AllPageIdListSortIndex = AllPageIdListSortIndex + 1
    self.AllPageIdListSort[AllPageIdListSortIndex] = TabID
  end
  table.sort(self.AllPageIdListSort)
  for _, ShopId in pairs(self.ShopIdTab) do
    self:InitSingleShopInfo(ShopId)
  end
  return true
end

function s_CSM_GeneralShopUI:InitSingleShopInfo(ShopId)
  if not ShopId then
    return
  end
  local CurrentShopInfo = self.ShopModule:GetShopInfoByID(ShopId)
  if not CurrentShopInfo then
    _SP.Logger.LogWarn(string.format("s_CSM_GeneralShopUI:InitSingleShopInfo   Get MainShopSystem GetCurrentShopInfo Failed   ShopID:%d", ShopId))
    return
  end
  local CommodityInfos = CurrentShopInfo.CommodityInfos
  local CurShopMoneyTypeTemp = {}
  local SellOutDataSort = {}
  local LockedDataSort = {}
  self.ShopItemListData[ShopId] = {}
  self.ShopItemListDataSort[ShopId] = {}
  self.CurShopMoneyType[ShopId] = {}
  for k, v in pairs(CommodityInfos) do
    self.ShopItemListData[ShopId][k] = {}
    local ShopItemListDataInfo = self.ShopItemListData[ShopId][k]
    ShopItemListDataInfo.CommodityID = v.CommodityID
    ShopItemListDataInfo.ItemID = v.ItemID
    if v.StoreNum == nil or v.StoreNum < 0 or nil == v.StoreMaxNum or v.StoreMaxNum < 0 then
      ShopItemListDataInfo.StoreMaxNum = 99
      ShopItemListDataInfo.StoreNum = 99
      ShopItemListDataInfo.IsLimitCount = false
    else
      ShopItemListDataInfo.StoreMaxNum = v.StoreMaxNum
      ShopItemListDataInfo.StoreNum = v.StoreNum
      ShopItemListDataInfo.IsLimitCount = true
      if v.StoreMaxNum < v.StoreNum then
        ShopItemListDataInfo.StoreNum = v.StoreMaxNum
      end
    end
    ShopItemListDataInfo.BuffDesTab = v.ItemTipsList or {}
    ShopItemListDataInfo.BuffDesParamsTab = v.ItemTipsParamsList or {}
    ShopItemListDataInfo.BuffDesParamsSeparator = v.ItemTipsParamsSeparator
    ShopItemListDataInfo.LimitTimeType = 0
    ShopItemListDataInfo.LimitEndTime = v.EndTime or 0
    ShopItemListDataInfo.CostID = v.CostID
    ShopItemListDataInfo.Cost_Money = v.CostNum
    ShopItemListDataInfo.OriginalCost = v.CostNum
    ShopItemListDataInfo.DiscountVal = 0
    ShopItemListDataInfo.BuffIcon = v.BuffIcon or ""
    ShopItemListDataInfo.Priority = v.Priority
    ShopItemListDataInfo.Name = ""
    ShopItemListDataInfo.Icon = ""
    ShopItemListDataInfo.Cost_TypePath = ""
    ShopItemListDataInfo.GoodGrade = ""
    ShopItemListDataInfo.RedPointWhenRefresh = v.RedPointWhenRefresh
    ShopItemListDataInfo.PreCondition = v.PreCondition
    ShopItemListDataInfo.Group = v.Group
    ShopItemListDataInfo.SizeType = 0
    local CostType = self:GetCostTypeByItemId(v.CostID)
    if CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
      local P_ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, v.CostID)
      if P_ItemTableInfo and P_ItemTableInfo.Param then
        local MoneyTableId = P_ItemTableInfo.Param[1]
        local MoneyInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, MoneyTableId)
        ShopItemListDataInfo.Cost_TypePath = MoneyInfo and MoneyInfo.IconPath or ""
      end
    else
      local GoodUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, v.CostID)
      ShopItemListDataInfo.Cost_TypePath = GoodUIInfo and GoodUIInfo.Icon or ""
    end
    if self.P_ShopGoodsTable and self.P_ShopGoodsTable[k] then
      if self.P_ShopGoodsTable[k].DiscountNum then
        ShopItemListDataInfo.DiscountVal = math.floor((self.P_ShopGoodsTable[k].DiscountNum - ShopItemListDataInfo.Cost_Money) * 100 / self.P_ShopGoodsTable[k].DiscountNum)
      end
      ShopItemListDataInfo.OriginalCost = self.P_ShopGoodsTable[k].DiscountNum
      ShopItemListDataInfo.LimitTimeType = self.P_ShopGoodsTable[k].TimeType or 0
      local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, self.P_ShopGoodsTable[k].ItemID)
      local P_ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self.P_ShopGoodsTable[k].ItemID)
      if ItemInfo then
        ShopItemListDataInfo.Icon = ItemInfo.Icon
        local GoodNameTextID = ItemInfo.Name or 0
        ShopItemListDataInfo.Name = _SP.MultiLanguageManager:GetLanguageTransData(GoodNameTextID)
        if v.ItemNum > 1 then
          ShopItemListDataInfo.Name = _SP.MultiLanguageManager:TryGetLocalizedText(1040030008, nil, ShopItemListDataInfo.Name, v.ItemNum)
        end
      end
      if P_ItemInfo then
        ShopItemListDataInfo.GoodGrade = P_ItemInfo.Rare
        local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
        local ItemType = ItemTableReader:GetItemTypeByID(v.ItemID)
        if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.HomeFurniture then
          local DecorationItemID = P_ItemInfo.Param and P_ItemInfo.Param[1]
          local P_HomeDecorationItemDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HomeDecorationItemTable, DecorationItemID)
          if P_HomeDecorationItemDataRow then
            ShopItemListDataInfo.SizeType = P_HomeDecorationItemDataRow.SizeType
          end
        end
      end
    end
    local PageTypeID = 0
    if self.AllItemGroupList[ShopId] then
      PageTypeID = self.AllItemGroupList[ShopId][v.Group] or 0
    end
    if not SellOutDataSort[PageTypeID] then
      SellOutDataSort[PageTypeID] = {}
    end
    if not LockedDataSort[PageTypeID] then
      LockedDataSort[PageTypeID] = {}
    end
    if not self.ShopItemListDataSort[ShopId][PageTypeID] then
      self.ShopItemListDataSort[ShopId][PageTypeID] = {}
    end
    if ShopItemListDataInfo.IsLimitCount and 0 == v.StoreNum then
      table.insert(SellOutDataSort[PageTypeID], k)
    elseif self:IsCommodityLocked(k, v.PreCondition) then
      table.insert(LockedDataSort[PageTypeID], k)
    else
      table.insert(self.ShopItemListDataSort[ShopId][PageTypeID], k)
    end
    if not CurShopMoneyTypeTemp[v.CostID] then
      CurShopMoneyTypeTemp[v.CostID] = 1
      table.insert(self.CurShopMoneyType[ShopId], v.CostID)
    end
  end
  table.sort(self.CurShopMoneyType[ShopId])
  for _, IdArray in pairs(SellOutDataSort) do
    self:SortByPriority(self.ShopItemListData[ShopId], IdArray)
  end
  for _, IdArray in pairs(LockedDataSort) do
    self:SortByPriority(self.ShopItemListData[ShopId], IdArray)
  end
  for _, IdArray in pairs(self.ShopItemListDataSort[ShopId]) do
    self:SortByPriority(self.ShopItemListData[ShopId], IdArray)
  end
  for PageTypeID, ItemIdTab in pairs(LockedDataSort) do
    for i = 1, #ItemIdTab do
      table.insert(self.ShopItemListDataSort[ShopId][PageTypeID], ItemIdTab[i])
    end
  end
  for PageTypeID, ItemIdTab in pairs(SellOutDataSort) do
    local ItemIdTabLen = #ItemIdTab
    if not self.ShopItemListDataSort[ShopId][PageTypeID] then
      self.ShopItemListDataSort[ShopId][PageTypeID] = {}
    end
    for i = 1, ItemIdTabLen do
      table.insert(self.ShopItemListDataSort[ShopId][PageTypeID], SellOutDataSort[PageTypeID][i])
    end
  end
end

function s_CSM_GeneralShopUI:IsCommodityLocked(CommodityID, PreCondition)
  if 1 ~= PreCondition then
    return false
  end
  local PrecondInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsPreconditionTable, CommodityID)
  return nil ~= PrecondInfo
end

function s_CSM_GeneralShopUI:InitCurShopPageTypeInfo()
  self.ShopPageSort = {}
  local ShopPageSortIndex = 0
  for _, TabID in pairs(self.AllPageIdListSort) do
    if self.C_ShopTabTable[TabID] and self.C_ShopTabTable[TabID].ShopID == self.CurShopId then
      ShopPageSortIndex = ShopPageSortIndex + 1
      self.ShopPageSort[ShopPageSortIndex] = TabID
    end
  end
  local CurShopPageId = self.ShopPageSort[1] or 0
  self:SetCurShopPageId(CurShopPageId)
end

function s_CSM_GeneralShopUI:SortByPriority(ItemListTab, ItemListIdTab)
  table.sort(ItemListIdTab, function(a, b)
    if ItemListTab[a].Priority == ItemListTab[b].Priority then
      return a < b
    else
      return ItemListTab[a].Priority < ItemListTab[b].Priority
    end
  end)
end

function s_CSM_GeneralShopUI:GetLimitTimeStrByEndTime(EndTime)
  if not EndTime or 0 == EndTime then
    return false, nil, -1
  end
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime then
    return false, nil, -1
  end
  local remain = EndTime - CurTime
  if remain <= 0 then
    return true, "0", 0
  end
  local TimeStr = _SP.GameTimeClockSystem:GetRemainingTimeShowString(EndTime, 3)
  local NextRefreshInterval
  if remain >= 86400 then
    NextRefreshInterval = remain % 3600
    if 0 == NextRefreshInterval then
      NextRefreshInterval = 3600
    end
  elseif remain >= 3600 then
    NextRefreshInterval = remain % 60
    if 0 == NextRefreshInterval then
      NextRefreshInterval = 60
    end
  else
    NextRefreshInterval = 5
  end
  return true, TimeStr, NextRefreshInterval
end

function s_CSM_GeneralShopUI:GetItemTypeDesc(ItemId)
  local ItemUITableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  if not ItemUITableInfo then
    _SP.Logger.LogWarn(string.format("s_CSM_GeneralShopUI:GetItemTypeDesc  Get  P_ItemTable ItemId:%d  Failed", ItemId))
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI:GetItemTypeDesc GetOtherSubModule: PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI:GetItemTypeDesc    GetSubModuleSystem: ItemTableReader is nil")
    return
  end
  return ItemTableReader:GetItemTypeDesc(ItemUITableInfo.ShowType)
end

function s_CSM_GeneralShopUI:RealOpenShopUI()
  self.ParentSubModule:OpenWidget("UMG_Main_GeneralShopUI")
  self.RefreshItemListTimeCycle = 0
  self.Delegate_RefreshItemCount:ExecuteIfBind(true)
end

function s_CSM_GeneralShopUI:ReqUpdateCurShopItems()
  self.ShopModule:InitShopNetData(self.CurShopId)
end

function s_CSM_GeneralShopUI:OnShopCommodityList(ShopList)
  if ShopList[self.CurShopId] == nil then
    _SP.Logger.LogFormat("s_CSM_GeneralShopUI:OnShopCommodityList ShopID:%q not included", self.CurShopId)
    return
  end
  _SP.Logger.Log("s_CSM_GeneralShopUI:OnShopCommodityList ")
  for ShopId, _ in pairs(ShopList) do
    self:InitSingleShopInfo(ShopId)
  end
  self.Delegate_RefreshItemCount:ExecuteIfBind(false)
end

function s_CSM_GeneralShopUI:OnObtainItemsUIActive()
  local ObtainItemsPopupModule = self:GetOtherSubModule("ObtainItemsPopup")
  if ObtainItemsPopupModule then
    local ViewModel = ObtainItemsPopupModule:GetViewModel()
    local Controller = ViewModel and ViewModel:GetWidgetLuaObject("UMG_Common_ObtainItemsUI")
    if Controller and Controller.WidgetBP then
      _SP.UIManager:SwitchFocus(Controller.WidgetBP)
    end
  end
end

function s_CSM_GeneralShopUI:ReqBuyItems(ItemIdAndCountData)
  _SP.Logger.Log(string.format("s_CSM_GeneralShopUI:ReqBuyItems ShopId: %d", self.CurShopId))
  self:TrackDataReport_Shop(ItemIdAndCountData)
  self.ShopModule:RequestBuyShopItem(self.CurShopId, ItemIdAndCountData)
end

function s_CSM_GeneralShopUI:TrackDataReport_Shop(ItemIdAndCountData)
  if -1 == self.CurShopId then
    return
  end
  local TrackHelper = self.ShopSys:GetShop_TrackHelper()
  local event_data = TrackHelper:BuildBaseEventData("1", self.CurShopId)
  local goods_id, goods_num = TrackHelper:ExtractGoodsInfo(ItemIdAndCountData)
  event_data.goods_id = goods_id
  event_data.goods_num = goods_num
  local config = _SP.TrackSystem.Config
  TrackHelper:Send(config.SubCategoryType.Shop_Pay_Click, event_data)
end

function s_CSM_GeneralShopUI:ShowTipNoCoinForBuy(CostID)
  local PopupSys = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
  if PopupSys then
    local MoneyTableEnum, NameKeyStr, MoneyTableId
    local CostType = self:GetCostTypeByItemId(CostID)
    if CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
      MoneyTableEnum = _SP.DataManager.DBConfig.TableType.C_MoneyTable
      NameKeyStr = "NameID"
      MoneyTableId = self:GetMoneyTabIdByItemId(CostID)
    else
      MoneyTableEnum = _SP.DataManager.DBConfig.TableType.C_ItemUITable
      NameKeyStr = "Name"
      MoneyTableId = CostID
    end
    if not MoneyTableEnum then
      _SP.Logger.LogWarn(string.format("s_CSM_GeneralShopUI:ShowTipNoCoinForBuy  Get Table Failed"))
      return false
    end
    local MoneyInfo = _SP.DataManager:GetTableRowByID(MoneyTableEnum, MoneyTableId)
    if MoneyInfo then
      PopupSys:ShowToastWidgetByID(1010700026, MoneyInfo[NameKeyStr])
    end
  end
end

function s_CSM_GeneralShopUI:OnBuyCommodityReturn(BuyResult)
  if BuyResult.GoodsList == nil or BuyResult.ShopID ~= self.CurShopId then
    return
  end
  self:ClosePopPurchaseItem()
  if BuyResult.Result == false then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI:OnBuyCommodityReturn Buy Goods failed")
  else
    local GoodsTab = {}
    local AwardNotifyItemIDs = self.ParentSubModule.SubModuleConfig.PurchaseAwardNotifyItemIDs
    for _, v in pairs(BuyResult.GoodsList) do
      local ShopGoodInfo = self.P_ShopGoodsTable[v.ID]
      local TempGoodTab = {}
      TempGoodTab.id = 0
      TempGoodTab.num = v.Num
      if ShopGoodInfo then
        TempGoodTab.id = ShopGoodInfo.ItemID
        TempGoodTab.num = v.Num * ShopGoodInfo.ItemNum
      end
      local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
      if PlayerDetailDataModule then
        local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
        local ItemType = ItemTableReader:GetItemTypeByID(TempGoodTab.id)
        if (not AwardNotifyItemIDs or AwardNotifyItemIDs[TempGoodTab.id] ~= true) and ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard and ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
          table.insert(GoodsTab, TempGoodTab)
        end
      end
    end
    if nil ~= GoodsTab[1] then
      _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", GoodsTab, "ObtainItemsUI")
    end
  end
end

function s_CSM_GeneralShopUI:CloseShop()
  _SP.Logger.Log(string.format("s_CSM_GeneralShopUI:CloseShop ShopId: %d", self.CurShopId))
  self.CurShopId = -1
  self.PopItemId = -1
  self.RefreshItemListTimeCycle = nil
  self.RefreshItemListTimeThreshold = nil
end

function s_CSM_GeneralShopUI:OpenPopPurchaseItem(ShopItemId)
  self.PopItemId = ShopItemId
  local ItemData = self.ShopItemListData[self.CurShopId][ShopItemId]
  if ItemData then
    self:PopupGoodsContent(ShopItemId, ItemData)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_GeneralShopUI:OpenPopUpPurchaseItem  Get Shop Item Data Failed  ShopItemId:%s", ShopItemId))
  end
end

function s_CSM_GeneralShopUI:ClosePopPurchaseItem()
  if self.PopItemId > 0 then
    self.PopItemId = -1
  end
  if self.GoodsClickPopupUIHandle then
    self.GoodsClickPopupUIHandle:OnSystemExit()
    self.GoodsClickPopupUIHandle = nil
  end
end

function s_CSM_GeneralShopUI:GetShopIdTab()
  return self.ShopIdTab
end

function s_CSM_GeneralShopUI:GetCurShopId()
  return self.CurShopId
end

function s_CSM_GeneralShopUI:SetCurShopId(shopId)
  self.CurShopId = shopId
  self:InitCurShopPageTypeInfo()
end

function s_CSM_GeneralShopUI:GetCurShopPageId()
  return self.CurShopPageId
end

function s_CSM_GeneralShopUI:SetCurShopPageId(shopPageId)
  self.CurShopPageId = shopPageId
end

function s_CSM_GeneralShopUI:GetCurShopItemListData()
  return self.ShopItemListData[self.CurShopId]
end

function s_CSM_GeneralShopUI:GetCurShopPageSortInfo()
  return self.ShopPageSort
end

function s_CSM_GeneralShopUI:GetPageTypeTab()
  return self.ShopPageSort
end

function s_CSM_GeneralShopUI:GetCurPageItemListDataSort()
  return self.ShopItemListDataSort[self.CurShopId][self.CurShopPageId] or {}
end

function s_CSM_GeneralShopUI:GetIntelCenterLevel()
  if not self.IntelCenterModule then
    return
  end
  self.intelCenterLevel = self.IntelCenterModule and self.IntelCenterModule:GetIntelLevel() or 0
  return self.intelCenterLevel
end

function s_CSM_GeneralShopUI:IsGoodsIntelCenterLevelMeet(CommodityId)
  local CurGoodsInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsPreconditionTable, CommodityId)
  if CurGoodsInfo and CurGoodsInfo and CurGoodsInfo.PrecondType == _SP.DataManager.DataEnumTypeConfig.ShopPrecondType.IntelCenterLevel then
    if self:GetIntelCenterLevel() >= CurGoodsInfo.Params then
      return true
    else
      return false
    end
  end
  return true
end

function s_CSM_GeneralShopUI:GetShopNameAndIconPath(ShopID)
  local ShopID_Here = ShopID or self.CurShopId
  local ShopUITabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopUITable, ShopID_Here)
  if not ShopUITabInfo then
    _SP.Logger.LogCfgError("C_ShopUITable", ShopID_Here, nil, "s_CSM_GeneralShopUI:GetShopNameAndIconPath  GetTableRowByID(Table:ShopUITable,Id:%d)  failed", ShopID_Here)
    return ""
  else
    return _SP.MultiLanguageManager:GetLanguageTransData(ShopUITabInfo.NameID), ShopUITabInfo.Icon
  end
end

function s_CSM_GeneralShopUI:GetPageTypeTabNameIdById(pageTypeID)
  local C_ShopTabTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopTabTable, pageTypeID)
  if C_ShopTabTableInfo then
    return C_ShopTabTableInfo.TabName
  end
  return nil
end

function s_CSM_GeneralShopUI:GetCurShopMoneyType()
  return self.CurShopMoneyType[self.CurShopId]
end

function s_CSM_GeneralShopUI:GetPlayerCoinNum(CostID)
  local MyCoinNum = 0
  local BagDataModule = self.ParentSubModule.MainModule.SubModules.PlayerDetailDataModule
  if BagDataModule then
    MyCoinNum = BagDataModule:GetItemCount(CostID)
  end
  return MyCoinNum
end

function s_CSM_GeneralShopUI:InitAsyLoadAsset(WaitingList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.SubSystemName)
  local ItemTableReader = self:_GetItemTableReader()
  if not ItemTableReader then
    return
  end
  self.CurShopId = self.ParentSubModule.CurShopID
  local ShopInfo = self.ParentSubModule.ShopModule:GetShopInfoByID(self.CurShopId)
  if not ShopInfo then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI:InitAsyLoadAsset ShopInfo is nil")
    return
  end
  local IconPaths = self:_GetAllIconPathsFromShopInfo(ShopInfo, ItemTableReader)
  self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemName)
  self.IconLoader:LoadIconList(IconPaths, self, self.OnLoadIconFinish, IconPaths)
end

function s_CSM_GeneralShopUI:_GetAllIconPathsFromShopInfo(ShopInfo, ItemTableReader)
  local IconPathSet = {}
  local C_ShopGroupTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopGroupTable, ShopInfo.ShopGroup)
  if C_ShopGroupTableInfo and C_ShopGroupTableInfo.ShopList then
    for _, ShopId in pairs(C_ShopGroupTableInfo.ShopList) do
      local ShopInfo = self.ParentSubModule.ShopModule:GetShopInfoByID(ShopId)
      if ShopInfo then
        for CommodityId, CommodityInfo in pairs(ShopInfo.CommodityInfos) do
          self:_CollectIconPathsForCommodity(CommodityId, CommodityInfo, ItemTableReader, IconPathSet)
        end
      end
    end
  end
  return self:_ConvertSetToArray(IconPathSet)
end

function s_CSM_GeneralShopUI:_ConvertSetToArray(Set)
  local Array = {}
  for Path, _ in pairs(Set) do
    table.insert(Array, Path)
  end
  return Array
end

function s_CSM_GeneralShopUI:_CollectIconPathsForCommodity(CommodityId, CommodityInfo, ItemTableReader, IconPathSet)
  local ItemId = CommodityInfo.ItemID
  if not ItemId then
    return
  end
  local ItemData = ItemTableReader:GetItemInfoById(ItemId)
  if not ItemData then
    return
  end
  if ItemData.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    local GoodUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemId)
    if GoodUIInfo and GoodUIInfo.Icon and GoodUIInfo.Icon ~= "" then
      IconPathSet[GoodUIInfo.Icon] = true
    end
  end
  local P_ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  if P_ItemInfo and P_ItemInfo.Rare then
    local QualityPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.PopupBig_2K, P_ItemInfo.Rare)
    if QualityPath and "" ~= QualityPath then
      IconPathSet[QualityPath] = true
    end
  end
end

function s_CSM_GeneralShopUI:_GetItemTableReader()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  return self.ParentSubModule:GetOtherSubModule("ItemTableReader")
end

function s_CSM_GeneralShopUI:OnLoadIconFinish(TextureList, IconPaths)
  _SP.Logger.Log("s_CSM_GeneralShopUI:OnLoadIconFinish")
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_GeneralShopUI:GetMoneyTabIdByItemId(ItemId)
  local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  return ItemInfo and ItemInfo.Param and ItemInfo.Param[1]
end

function s_CSM_GeneralShopUI:GetCostTypeByItemId(ItemId)
  local P_ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  if not P_ItemTableInfo then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI:GetCostTypeByItemId Get P_ItemTableInfo Failed  ItemId:%q", ItemId)
    return 1
  end
  local P_ItemTypeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTypeTable, P_ItemTableInfo.ShowType)
  if not P_ItemTypeTableInfo then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI:GetCostTypeByItemId Get P_ItemTypeTableInfo Failed ItemId:%q", ItemId)
    return 1
  end
  return P_ItemTypeTableInfo.ItemType
end

function s_CSM_GeneralShopUI:GetGoodsInfoForTrack()
  local ItemListDataSort = self.ShopItemListDataSort[self.CurShopId] and self.ShopItemListDataSort[self.CurShopId][self.CurShopPageId]
  if not ItemListDataSort then
    return ""
  end
  local GoodsInfoTab = {}
  for _, CommodityId in ipairs(ItemListDataSort) do
    table.insert(GoodsInfoTab, tostring(CommodityId))
  end
  return table.concat(GoodsInfoTab, "_")
end

function s_CSM_GeneralShopUI:IsCurrencyReplenishable(ItemID)
  if not ItemID then
    return false
  end
  if self:IsStaminaCurrency(ItemID) then
    return true
  end
  local MoneyType = self:GetOtherSubModule("ItemTableReader"):GetItemMoneyType(ItemID)
  return MoneyType == _SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond or MoneyType == _SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond
end

function s_CSM_GeneralShopUI:IsStaminaCurrency(ItemID)
  if not ItemID then
    return false
  end
  local StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  return nil ~= StaminaExchange and nil ~= StaminaExchange:GetStaminaTypeByItemID(ItemID, true)
end

function s_CSM_GeneralShopUI:PopupGoodsContent(ItemId, ItemShopSysData)
  local ShopItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable, ItemId)
  if not ShopItemInfo then
    _SP.Logger.LogCfgError("P_ShopGoodsTable", ItemId, nil, "c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo ItemId:%d not found", ItemId)
  end
  local GoodsInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ShopItemInfo.ItemID)
  if not GoodsInfo then
    return
  end
  local argsinfo = {
    GoodsID = ItemShopSysData.CommodityID,
    ItemID = ItemShopSysData.ItemID,
    Name = ItemShopSysData.Name,
    CurrencyType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency,
    CurrencyItemID = ItemShopSysData.CostID,
    Price = ItemShopSysData.Cost_Money,
    RemainingCount = ItemShopSysData.StoreNum,
    LimitCount = ItemShopSysData.StoreMaxNum,
    LimitType = ItemShopSysData.LimitTimeType,
    TakeDownTime = ItemShopSysData.LimitEndTime,
    Tag_Discount = ItemShopSysData.DiscountVal,
    ConfirmCallBack = self.OnGoodsContentPopupConfirm,
    BindLuaObject = self,
    CancelCallBack = nil
  }
  self.GoodsClickPopupUIHandle = _SP.SystemFunctionController:SwitchFloatingGroup("GoodsClickPopupUI", "GoodsClickPopupUI", argsinfo, false)
  if not self.GoodsClickPopupUIHandle then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI PopupGoodsContent failed")
  end
end

function s_CSM_GeneralShopUI:OnGoodsContentPopupConfirm(Data)
  local BuyCount = Data.BuyCount or 1
  local ItemId = Data.GoodsID
  if BuyCount > 0 then
    local ItemIdAndCountData = {}
    local ItemIdAndCountTemp = {}
    ItemIdAndCountTemp.id = ItemId
    ItemIdAndCountTemp.num = BuyCount
    table.insert(ItemIdAndCountData, ItemIdAndCountTemp)
    self:ReqBuyItems(ItemIdAndCountData)
  end
end

return s_CSM_GeneralShopUI
