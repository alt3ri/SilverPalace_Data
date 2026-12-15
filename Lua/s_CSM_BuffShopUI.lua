local s_CSM_BuffShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BuffShopUI:OnConstruct(waitingList)
  self.RefreshItemListTimeCycle = nil
  self.RefreshItemListTimeThreshold = nil
  self.CostType = _SP.DataManager.DataEnumTypeConfig.ItemType.Currency
  self.CurShopMoneyTypeTable = {}
end

function s_CSM_BuffShopUI:OnInitialize(waitingList)
  self.ShopModule = self:GetOtherSubModule("ShopModule")
  self.ShopSys = self.ShopModule:GetSubModuleSystem("MainShopSystem")
  self.Delegate_ItemCountChanged = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_CartListChanged = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_RefreshPopupInfo = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_RefreshItemTime = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBuyCommodityReturnHandle = self.ShopModule:RegisterBuyShopCommodityResult(self, self.OnBuyCommodityReturn)
  self.OnShopCommodityListHandle = self.ShopModule:RegisterShopCommodityUpdate(self, self.OnShopCommodityList)
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  self.ShoppingCartItemIdList = {}
  self.ShoppingCartBuffList = {}
  self.CurSatietyAddCount = 0
  self.CurMoneyCostInfo = {}
  self.CurShopId = -1
  self.PopItemId = -1
  self.CurShopName = ""
  self.CurShopIconPath = nil
  self.CurShopCostID = nil
  self.isPopUpShow = false
end

function s_CSM_BuffShopUI:OnActive()
end

function s_CSM_BuffShopUI:OnClear(waitingList)
end

function s_CSM_BuffShopUI:OnUnInitialize()
  self.Delegate_ItemCountChanged:UnBind()
  self.Delegate_CartListChanged:UnBind()
  self.Delegate_RefreshPopupInfo:UnBind()
  if self.OnBuyCommodityReturnHandle then
    self.ShopModule:UnregisterBuyShopCommodityResult(self.OnBuyCommodityReturnHandle)
    self.OnBuyCommodityReturnHandle = nil
  end
  if self.OnShopCommodityListHandle then
    self.ShopModule:UnregisterShopCommodityUpdate(self.OnShopCommodityListHandle)
    self.OnShopCommodityListHandle = nil
  end
end

function s_CSM_BuffShopUI:InitShopId(ShopId)
  self.CurShopId = ShopId
end

function s_CSM_BuffShopUI:InitShopInfo(ShopId)
  local CurrentShopInfo = self.ShopModule:GetCurrentShopInfo()
  if not CurrentShopInfo then
    _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:InitShopInfo   Get MainShopSystem GetCurrentShopInfo Failed   ShopID:%d", ShopId))
    return false
  end
  local CurShopMoneyTypeTemp = {}
  self.CurShopMoneyTypeTable = {}
  self.CurShopCostID = nil
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  local SellOutDataSort = {}
  local CommodityInfos = CurrentShopInfo.CommodityInfos
  for k, v in pairs(CommodityInfos) do
    self.ShopItemListData[k] = {}
    self.ShopItemListData[k].ItemID = v.ItemID
    if nil == v.StoreNum or nil == v.StoreMaxNum or v.StoreMaxNum < 0 or v.StoreNum < 0 then
      self.ShopItemListData[k].StoreMaxNum = 99
      self.ShopItemListData[k].StoreNum = 99
      self.ShopItemListData[k].IsLimitCount = false
    else
      self.ShopItemListData[k].StoreMaxNum = v.StoreMaxNum
      self.ShopItemListData[k].StoreNum = v.StoreNum
      self.ShopItemListData[k].IsLimitCount = true
    end
    local BuffIDListTab = {}
    for kk, vv in pairs(v.BuffList) do
      local BuffInfo = {}
      BuffInfo.Id = vv.ID
      BuffInfo.IconPath = vv.IconPath
      local BuyBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuyBuffUITable, vv.ID)
      if BuyBuffInfo then
        BuffInfo.Priority = BuyBuffInfo.Priority or 0
        BuffInfo.DescID = BuyBuffInfo.ShopDescID or ""
        BuffInfo.DescParams = BuyBuffInfo.ShopDescParams
      else
        BuffInfo.Priority = 0
        BuffInfo.DescID = ""
      end
      table.insert(BuffIDListTab, BuffInfo)
    end
    _SP.SPUtil.SortByField(BuffIDListTab, "Priority", true)
    self.ShopItemListData[k].BuffIDListTab = BuffIDListTab
    self.ShopItemListData[k].LimitTimeType = 0
    self.ShopItemListData[k].LimitEndTime = v.EndTime or 0
    self.ShopItemListData[k].CostID = v.CostID
    self.ShopItemListData[k].Cost_Money = v.CostNum
    self.ShopItemListData[k].OriginalCost = v.CostNum
    self.ShopItemListData[k].DiscountVal = 0
    self.ShopItemListData[k].Satiety = v.Satiety or -1
    self.ShopItemListData[k].Priority = v.Priority
    self.ShopItemListData[k].Name = ""
    self.ShopItemListData[k].Icon = ""
    self.ShopItemListData[k].SmallIconPath = ""
    self.ShopItemListData[k].Cost_TypePath = ""
    self.ShopItemListData[k].GoodGrade = 1
    self.ShopItemListData[k].GoodTypeId = v.Group
    self.ShopItemListData[k].GoodTypePath = v.BuffIcon
    self.ShopItemListData[k].RedPointWhenRefresh = v.RedPointWhenRefresh
    self.ShopItemListData[k].PreCondition = v.PreCondition
    local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, v.ItemID)
    local P_ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, v.ItemID)
    if ItemInfo then
      self.ShopItemListData[k].Icon = ItemInfo.Icon
      self.ShopItemListData[k].SmallIconPath = ItemInfo.HudIcon
      local GoodNameTextID = ItemInfo.Name or 0
      self.ShopItemListData[k].Name = _SP.MultiLanguageManager:GetLanguageTransData(GoodNameTextID)
    end
    if P_ItemInfo then
      self.ShopItemListData[k].GoodGrade = P_ItemInfo.Rare
    end
    P_ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, v.CostID)
    if P_ItemInfo then
      if not self.CostType then
        local ShowType = P_ItemInfo.ShowType
        local P_ItemTypeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTypeTable, ShowType) or {}
        self.CostType = P_ItemTypeTableInfo.ItemType or 1
      end
      if self.CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
        local MoneyTableId = P_ItemInfo.Param[1]
        local MoneyInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, MoneyTableId)
        self.ShopItemListData[k].Cost_TypePath = MoneyInfo and MoneyInfo.IconPath or ""
      else
        local GoodUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, v.CostID)
        self.ShopItemListData[k].Cost_TypePath = GoodUIInfo and GoodUIInfo.Icon or ""
      end
    end
    if not CurShopMoneyTypeTemp[v.CostID] then
      CurShopMoneyTypeTemp[v.CostID] = true
      table.insert(self.CurShopMoneyTypeTable, v.CostID)
    end
    local ShopBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopBuffTable, k)
    if ShopBuffInfo then
      if ShopBuffInfo.DiscountNum then
        self.ShopItemListData[k].DiscountVal = math.floor((ShopBuffInfo.DiscountNum - self.ShopItemListData[k].Cost_Money) * 100 / ShopBuffInfo.DiscountNum)
      end
      self.ShopItemListData[k].OriginalCost = ShopBuffInfo.DiscountNum
      self.ShopItemListData[k].LimitTimeType = ShopBuffInfo.TimeType or 0
    end
    if self.ShopItemListData[k].IsLimitCount and 0 == v.StoreNum then
      table.insert(SellOutDataSort, k)
    else
      table.insert(self.ShopItemListDataSort, k)
    end
    if not self.CurShopCostID then
      self.CurShopCostID = v.CostID
    end
  end
  self:SortByPriority(self.ShopItemListData, SellOutDataSort)
  self:SortByPriority(self.ShopItemListData, self.ShopItemListDataSort)
  local SellOutDataLen = #SellOutDataSort
  for i = 1, SellOutDataLen do
    table.insert(self.ShopItemListDataSort, SellOutDataSort[i])
  end
  self.CurShopId = ShopId
  local ShopUITabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffShopUITable, self.CurShopId)
  if ShopUITabInfo then
    self.CurShopName = _SP.MultiLanguageManager:GetLanguageTransData(ShopUITabInfo.NameID) or ""
    self.CurShopIconPath = ShopUITabInfo.Icon
  end
  return true
end

function s_CSM_BuffShopUI:SortByPriority(ItemListTab, ItemListIdTab)
  table.sort(ItemListIdTab, function(a, b)
    if ItemListTab[a].Priority == ItemListTab[b].Priority then
      return a < b
    else
      return ItemListTab[a].Priority < ItemListTab[b].Priority
    end
  end)
end

function s_CSM_BuffShopUI:RealOpenShopUI()
  self:InitShopInfo(self.CurShopId)
  self.ParentSubModule:SetShopUIOpen(true)
  self.RefreshItemListTimeCycle = 0
end

function s_CSM_BuffShopUI:UpdateShopData(ShopID)
  self:InitShopId(ShopID)
end

function s_CSM_BuffShopUI:ReqUpdateCurShopItems()
  self.ShopModule:InitShopNetData(self.CurShopId)
end

function s_CSM_BuffShopUI:OnShopCommodityList(ShopList)
  if ShopList[self.CurShopId] == nil then
    _SP.Logger.LogFormat("s_CSM_BuffShopUI:OnShopCommodityList ShopID:%q not included", self.CurShopId)
    return
  end
  if not self.ParentSubModule.HandleProxy then
    _SP.Logger.Log("s_CSM_BuffShopUI:OnShopCommodityList Shop ui is closed. skip")
    return
  end
  self:InitShopInfo(self.CurShopId)
  self.Delegate_ItemCountChanged:ExecuteIfBind()
end

function s_CSM_BuffShopUI:OnCoreTick(DeltaTime)
  self:RefreshItemListTime(DeltaTime)
end

function s_CSM_BuffShopUI:RefreshItemListTime(DeltaTime)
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

function s_CSM_BuffShopUI:RegisterRefreshItemTimeDelegate(luaobject, callback, ...)
  return self.Delegate_RefreshItemTime:Register(luaobject, callback, ...)
end

function s_CSM_BuffShopUI:UnRegisterRefreshItemTimeDelegate(BindID)
  self.Delegate_RefreshItemTime:UnRegister(BindID)
end

function s_CSM_BuffShopUI:ReqBuyItems()
  _SP.Logger.Log(string.format("s_CSM_BuffShopUI:ReqBuyItems "))
  for CostID, MoneyVal in pairs(self.CurMoneyCostInfo) do
    local MyCoinNum = self:GetPlayerCoinNum()
    local CostCoinNum = self.CurMoneyCostInfo[CostID] or 0
    if MyCoinNum < CostCoinNum then
      self:ShowTipNoCoinForBuy(CostID)
      return
    end
  end
  self:ReqBuyItemsPopup()
end

function s_CSM_BuffShopUI:ReqBuyItemsPopup()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_BuffShopUI:Button_Quit_OnButtonClicked    Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010700035)
  local MoneyTable, NameKeyStr, MoneyTableId
  if self.CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
    MoneyTable = _SP.DataManager.DBConfig.TableType.C_MoneyTable
    NameKeyStr = "NameID"
  else
    MoneyTable = _SP.DataManager.DBConfig.TableType.C_ItemUITable
    NameKeyStr = "Name"
  end
  if not MoneyTable then
    _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:ShowTipNoCoinForBuy  Get C_MoneyTable/C_ItemUITable Failed"))
    return false
  end
  for CostID, CostVal in pairs(self.CurMoneyCostInfo) do
    if self.CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
      MoneyTableId = self:GetMoneyTabIdByItemId(CostID)
    else
      MoneyTableId = CostID
    end
    local CostCoinNumStr = tostring(CostVal)
    local MoneyInfo = _SP.DataManager:GetTableRowByID(MoneyTable, MoneyTableId)
    if MoneyInfo then
      local TipsCoinName = _SP.MultiLanguageManager:GetLanguageTransData(MoneyInfo[NameKeyStr])
      args.content = UE.USPFunctionLibrary.FormatText_CPP(tips, CostCoinNumStr, TipsCoinName)
      args.confirmCallBack = self.ReqBuyItemsPopupConfirm
      args.cancelCallBack = self.ReqBuyItemsPopupCancel
      args.luaObject = self
      PopupSystem:OnOpenDialog(args)
      self.isPopUpShow = true
      break
    end
  end
end

function s_CSM_BuffShopUI:ReqBuyItemsPopupConfirm()
  if not self.isPopUpShow then
    return
  end
  local ItemIdAndCountData = {}
  for _, v in pairs(self.ShoppingCartItemIdList) do
    local ItemIdAndCountTemp = {}
    ItemIdAndCountTemp.id = v
    ItemIdAndCountTemp.num = 1
    table.insert(ItemIdAndCountData, ItemIdAndCountTemp)
  end
  self.ShopModule:RequestBuyShopItem(self.CurShopId, ItemIdAndCountData)
  self:TrackDataReport_Shop(4, ItemIdAndCountData)
  self.ParentSubModule:OnGuideAction("Popup_Dialog_Confirm")
  self.isPopUpShow = false
end

function s_CSM_BuffShopUI:ReqBuyItemsPopupCancel()
  self.isPopUpShow = false
end

function s_CSM_BuffShopUI:ShowTipNoCoinForBuy(CostId)
  local PopupSys = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
  if PopupSys then
    local NameID = self:GetItemNameIdByCostID(CostId)
    if NameID then
      PopupSys:ShowToastWidgetByID(1010700026, NameID)
    end
  end
end

function s_CSM_BuffShopUI:OnBuyCommodityReturn(BuyResult)
  if BuyResult.GoodsList == nil or BuyResult.ShopID ~= self.CurShopId then
    return
  end
  if BuyResult.Result == false then
    _SP.Logger.LogWarn("s_CSM_BuffShopUI:OnBuyCommodityReturn  Buy Goods failed", BuyResult.Result)
  elseif #BuyResult.GoodsList > 0 then
    self.ParentSubModule:TryExitSystem(true, self.ShopSys.ShopButtonType.ForceCloseAfterBuy)
    local PreviewItems = self:GetGoodsInPreview(BuyResult.GoodsList)
    local PreviewStr = table.concat(PreviewItems, "_")
    if false == self.ShopModule:GetSequencePlayerSystem():PlayShopSequence(self.CurShopId, 2, PreviewStr, BuyResult.GoodsList) then
      _SP.SystemFunctionController:SwitchMutexGroup("OutsideShopUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "OutsideShopUI", {
        bShowBackground = true,
        GoodsList = BuyResult.GoodsList
      })
    end
  end
end

function s_CSM_BuffShopUI:GetGoodsInPreview(GoodsList)
  local result = {}
  if not GoodsList or 0 == #GoodsList then
    return result
  end
  local ShopUITabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffShopUITable, self.CurShopId)
  if not ShopUITabInfo or not ShopUITabInfo.GoodsPreview then
    return result
  end
  local PreviewSet = {}
  for _, ItemID in ipairs(ShopUITabInfo.GoodsPreview) do
    PreviewSet[ItemID] = true
  end
  for _, Good in ipairs(GoodsList) do
    local ShopBuffRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopBuffTable, Good.ID)
    if ShopBuffRow and ShopBuffRow.ItemID and PreviewSet[ShopBuffRow.ItemID] then
      table.insert(result, Good.ID)
    end
  end
  return result
end

function s_CSM_BuffShopUI:CloseShop()
  _SP.Logger.Log(string.format("s_CSM_BuffShopUI:CloseShop ShopId: %d", self.CurShopId))
  self.ParentSubModule:SetShopUIOpen(false)
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  self.ShoppingCartItemIdList = {}
  self.ShoppingCartBuffList = {}
  self.CurSatietyAddCount = 0
  self.CurMoneyCostInfo = {}
  self.CurShopId = -1
  self.PopItemId = -1
  self.RefreshItemListTimeCycle = nil
end

function s_CSM_BuffShopUI:OpenPopPurchaseItem(ShopItemId, hasInCart, isEnableAddBtn)
  self.PopItemId = ShopItemId
  local ItemData = self.ShopItemListData[ShopItemId]
  if ItemData then
    self:PopupGoodsContent(ShopItemId, ItemData, hasInCart)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:OpenPopUpPurchaseItem  Get Shop Item Data Failed  ShopItemId:%s", ShopItemId))
  end
end

function s_CSM_BuffShopUI:ClosePopPurchaseItem()
  if self.GoodsClickPopupUIHandle then
    self.GoodsClickPopupUIHandle:OnSystemExit()
    self.GoodsClickPopupUIHandle = nil
  end
end

function s_CSM_BuffShopUI:ShoppingCartAdd(ItemId)
  table.insert(self.ShoppingCartItemIdList, ItemId)
  self:ShoppingCartBuffAdd(ItemId)
  self.Delegate_CartListChanged:ExecuteIfBind()
  self:TrackDataReport_Shop(2, ItemId)
end

function s_CSM_BuffShopUI:ShoppingCartDel(ItemId)
  local Len = #self.ShoppingCartItemIdList
  for i = 1, Len do
    if self.ShoppingCartItemIdList[i] == ItemId then
      table.remove(self.ShoppingCartItemIdList, i)
      self:ShoppingCartBuffDel(ItemId)
      self.Delegate_CartListChanged:ExecuteIfBind()
      self:TrackDataReport_Shop(3, ItemId)
      break
    end
  end
end

function s_CSM_BuffShopUI:ShoppingCartClear()
  self.ShoppingCartItemIdList = {}
  self:ShoppingCartBuffClear()
  self.Delegate_CartListChanged:ExecuteIfBind()
end

function s_CSM_BuffShopUI:GetShopNameAndIconPath()
  return self.CurShopName, self.CurShopIconPath
end

function s_CSM_BuffShopUI:GetShopItemDataById(Id)
  return self.ShopItemListData[Id]
end

function s_CSM_BuffShopUI:GetShopItemListData()
  return self.ShopItemListData
end

function s_CSM_BuffShopUI:GetShopItemListDataSort()
  return self.ShopItemListDataSort
end

function s_CSM_BuffShopUI:GetShoppingCartItemIdList()
  return self.ShoppingCartItemIdList
end

function s_CSM_BuffShopUI:IsTypeInShoppingCartByItemId(ItemId)
  if not ItemId or not self.ShopItemListData[ItemId] then
    return false
  end
  local ItemType = self.ShopItemListData[ItemId].GoodTypeId
  for _, v in pairs(self.ShoppingCartItemIdList) do
    if self.ShopItemListData[v] then
      local ItemTypeHere = self.ShopItemListData[v].GoodTypeId
      if ItemTypeHere == ItemType then
        return true
      end
    end
  end
  return false
end

function s_CSM_BuffShopUI:IsSellOutByItemId(ItemId)
  if self.ShopItemListData[ItemId] and self.ShopItemListData[ItemId].IsLimitCount then
    return self.ShopItemListData[ItemId].StoreNum < 1
  end
  return false
end

function s_CSM_BuffShopUI:IsInShoppingCartByItemId(ItemId)
  for _, v in pairs(self.ShoppingCartItemIdList) do
    if v == ItemId then
      return true
    end
  end
  return false
end

function s_CSM_BuffShopUI:GetShoppingCartBuffList()
  return self.ShoppingCartBuffList
end

function s_CSM_BuffShopUI:GetCurSatietyAddCount()
  return self.CurSatietyAddCount
end

function s_CSM_BuffShopUI:GetCurMoneyCostInfo()
  return self.CurMoneyCostInfo
end

function s_CSM_BuffShopUI:ShoppingCartBuffAdd(ItemId)
  local ItemInfo = self:GetItemInfoById(ItemId)
  if ItemInfo then
    local IsAdded = false
    for _, v in pairs(ItemInfo.BuffList) do
      local BuyBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuyBuffUITable, v.ID)
      if not BuyBuffInfo then
        _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:ShoppingCartBuffAdd  Get C_BuyBuffUITable  Data Failed  BuffId:%d", v.ID))
      end
      if BuyBuffInfo then
        local ShoppingCartBuffInfo = {}
        ShoppingCartBuffInfo.ID = BuyBuffInfo.ID
        ShoppingCartBuffInfo.GroupID = BuyBuffInfo.GroupID
        ShoppingCartBuffInfo.Priority = BuyBuffInfo.Priority
        ShoppingCartBuffInfo.DescID = BuyBuffInfo.ShopDescID
        ShoppingCartBuffInfo.DescParams = BuyBuffInfo.ShopDescParams
        ShoppingCartBuffInfo.SimpleDescID = BuyBuffInfo.SimpleDescID
        ShoppingCartBuffInfo.SimpleDescParams = BuyBuffInfo.SimpleDescParams
        ShoppingCartBuffInfo.IconPath = v.IconPath
        table.insert(self.ShoppingCartBuffList, ShoppingCartBuffInfo)
        IsAdded = true
      end
    end
    if IsAdded then
      self.CurSatietyAddCount = self.CurSatietyAddCount + ItemInfo.Satiety
      if not self.CurMoneyCostInfo[ItemInfo.CostID] then
        self.CurMoneyCostInfo[ItemInfo.CostID] = 0
      end
      self.CurMoneyCostInfo[ItemInfo.CostID] = self.CurMoneyCostInfo[ItemInfo.CostID] + ItemInfo.CostNum
    end
  end
  _SP.SPUtil.SortByField(self.ShoppingCartBuffList, "Priority", true)
end

function s_CSM_BuffShopUI:FormatBuffDescription(desc_id, desc_params)
  desc_id = tonumber(desc_id)
  if nil == desc_id then
    return ""
  end
  local desc = _SP.MultiLanguageManager:GetLanguageTransData(desc_id)
  if type(desc_params) == "string" and "" ~= desc_params then
    desc_params = _SP.SPUtil.split(desc_params, "#", true)
  end
  if type(desc_params) == "table" and #desc_params > 0 then
    return _SP.LocalizeUtil.FormatText(desc, table.unpack(desc_params))
  end
  return desc or ""
end

function s_CSM_BuffShopUI:GetItemInfoById(ItemId)
  local CurrentShopInfo = self.ShopModule:GetCurrentShopInfo()
  if CurrentShopInfo and CurrentShopInfo.CommodityInfos then
    return CurrentShopInfo.CommodityInfos[ItemId]
  end
  return nil
end

function s_CSM_BuffShopUI:GetItemSatietyById(ItemId)
  local ItemInfo = self:GetItemInfoById(ItemId)
  if ItemInfo then
    return ItemInfo.Satiety
  end
  return 0
end

function s_CSM_BuffShopUI:GetItemCostById(ItemId)
  local ItemInfo = self:GetItemInfoById(ItemId)
  if ItemInfo then
    return ItemInfo.CostNum
  end
  return 0
end

function s_CSM_BuffShopUI:ShoppingCartBuffDel(ItemId)
  local ItemInfo = self:GetItemInfoById(ItemId)
  if nil == ItemInfo or nil == ItemInfo.BuffList then
    _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:ShoppingCartBuffDel  GetItemInfoById Data Failed BuffItemId:%d", ItemId))
    return
  end
  local IsDel = false
  for _, v in pairs(ItemInfo.BuffList) do
    for ListIndex, vv in pairs(self.ShoppingCartBuffList) do
      if vv.ID == v.ID then
        table.remove(self.ShoppingCartBuffList, ListIndex)
        IsDel = true
        break
      end
    end
  end
  if IsDel then
    self.CurSatietyAddCount = self.CurSatietyAddCount - ItemInfo.Satiety
    if self.CurMoneyCostInfo[ItemInfo.CostID] then
      self.CurMoneyCostInfo[ItemInfo.CostID] = self.CurMoneyCostInfo[ItemInfo.CostID] - ItemInfo.CostNum
    end
  end
end

function s_CSM_BuffShopUI:ShoppingCartBuffClear()
  self.ShoppingCartBuffList = {}
  self.CurSatietyAddCount = 0
  self.CurMoneyCostInfo = {}
end

function s_CSM_BuffShopUI:GetBuffIconPathByOutsideBuffId(OutsideBuffId)
  local IconPath = ""
  local OutsideBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_OutsideBuffTable, OutsideBuffId)
  if OutsideBuffInfo then
    local BuffEffectID = OutsideBuffInfo.BuffEffectID
    local BuffUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffUITable, BuffEffectID)
    if BuffUIInfo then
      IconPath = BuffUIInfo.IconPath
    else
      _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:GetBuffIconPathByOutsideBuffId  Get C_BuffUITable Data Failed InsideBuffId:%d", BuffEffectID))
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:GetBuffIconPathByOutsideBuffId Get C_OutsideBuffTable Data Failed OutsideBuffId:%d", OutsideBuffId))
  end
  return IconPath
end

function s_CSM_BuffShopUI:SetIsPopUpShow(IsShow)
  self.isPopUpShow = IsShow
end

function s_CSM_BuffShopUI:GetIsPopUpShow()
  return self.isPopUpShow
end

function s_CSM_BuffShopUI:GetCurShopCostType()
  return self.CostType
end

function s_CSM_BuffShopUI:GetCurShopCostID()
  return self.CurShopCostID
end

function s_CSM_BuffShopUI:GetPlayerCoinNum()
  local MyCoinNum = 0
  local BagDataModule = self.ParentSubModule.MainModule.SubModules.PlayerDetailDataModule
  if BagDataModule then
    MyCoinNum = BagDataModule:GetItemCount(self.CurShopCostID)
  end
  return MyCoinNum
end

function s_CSM_BuffShopUI:GetItemNameIdByCostID(CostID)
  local MoneyTable, NameKeyStr, MoneyTableId
  if self.CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
    MoneyTable = _SP.DataManager.DBConfig.TableType.C_MoneyTable
    NameKeyStr = "NameID"
    MoneyTableId = self:GetMoneyTabIdByItemId(CostID)
  else
    MoneyTable = _SP.DataManager.DBConfig.TableType.C_ItemUITable
    NameKeyStr = "Name"
    MoneyTableId = CostID
  end
  if not MoneyTable then
    _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:GetItemNameStrByCostID  Get Table Failed"))
    return nil
  end
  local MoneyInfo = _SP.DataManager:GetTableRowByID(MoneyTable, MoneyTableId)
  if MoneyInfo then
    return MoneyInfo[NameKeyStr]
  end
end

function s_CSM_BuffShopUI:GetItemTypeDesc(ItemId)
  local ItemUITableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  if not ItemUITableInfo then
    _SP.Logger.LogWarn(string.format("s_CSM_BuffShopUI:GetItemTypeDesc  Get  P_ItemTable ItemId:%d  Failed", ItemId))
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_BuffShopUI:GetItemTypeDesc GetOtherSubModule: PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_BuffShopUI:GetItemTypeDesc    GetSubModuleSystem: ItemTableReader is nil")
    return
  end
  return ItemTableReader:GetItemTypeDesc(ItemUITableInfo.ShowType)
end

function s_CSM_BuffShopUI:GetCurShopMoneyType()
  return self.CurShopMoneyTypeTable
end

function s_CSM_BuffShopUI:TrackDataReport_Shop(ReportType, InItemData, params)
  if -1 == self.CurShopId then
    return
  end
  local TrackHelper = self.ShopSys:GetShop_TrackHelper()
  local event_data = TrackHelper:BuildBaseEventData("1", self.CurShopId)
  local config = _SP.TrackSystem.Config
  if 1 == ReportType then
    event_data.goods_id = tostring(InItemData or "")
    TrackHelper:Send(config.SubCategoryType.Shop_Goods_Click, event_data)
  elseif 2 == ReportType then
    event_data.goods_id = tostring(InItemData or "")
    TrackHelper:Send(config.SubCategoryType.Shop_Add_To_Cart, event_data)
  elseif 3 == ReportType then
    event_data.goods_id = tostring(InItemData or "")
    TrackHelper:Send(config.SubCategoryType.Shop_Remove_From_Cart, event_data)
  elseif 4 == ReportType then
    local goods_id, goods_num = TrackHelper:ExtractGoodsInfo(InItemData)
    event_data.goods_id = goods_id
    event_data.goods_num = goods_num
    TrackHelper:Send(config.SubCategoryType.Shop_Pay_Click, event_data)
  end
end

function s_CSM_BuffShopUI:GetMoneyTabIdByItemId(ItemId)
  local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  return ItemInfo and ItemInfo.Param and ItemInfo.Param[1]
end

function s_CSM_BuffShopUI:GetLimitTimeStrByEndTime(EndTime)
  if not EndTime or 0 == EndTime then
    return false, "", -1
  end
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime then
    return false, "", -1
  end
  local RemainSec = EndTime - CurTime
  if RemainSec <= 0 then
    return true, "0", 0
  end
  local NextRefreshInterval
  if RemainSec <= 60 then
    NextRefreshInterval = 1
  elseif RemainSec <= 3600 then
    NextRefreshInterval = RemainSec % 60
    if 0 == NextRefreshInterval then
      NextRefreshInterval = 60
    end
  elseif RemainSec <= 86400 then
    NextRefreshInterval = RemainSec % 3600
    if 0 == NextRefreshInterval then
      NextRefreshInterval = 3600
    end
  else
    NextRefreshInterval = RemainSec % 86400
    if 0 == NextRefreshInterval then
      NextRefreshInterval = 86400
    end
  end
  local TimeStr = _SP.GameTimeClockSystem:GetRemainingTimeShowString(EndTime, 3)
  return true, TimeStr, NextRefreshInterval
end

function s_CSM_BuffShopUI:IsCurrencyReplenishable(ItemID)
  if not ItemID then
    return false
  end
  if self:IsStaminaCurrency(ItemID) then
    return true
  end
  local MoneyType = self:GetOtherSubModule("ItemTableReader"):GetItemMoneyType(ItemID)
  return MoneyType == _SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond or MoneyType == _SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond
end

function s_CSM_BuffShopUI:IsStaminaCurrency(ItemID)
  if not ItemID then
    return false
  end
  local StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  return nil ~= StaminaExchange and nil ~= StaminaExchange:GetStaminaTypeByItemID(ItemID, true)
end

function s_CSM_BuffShopUI:PopupGoodsContent(ItemId, ItemShopSysData, hasInCart)
  local ShopItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopBuffTable, ItemId)
  if not ShopItemInfo then
    _SP.Logger.LogCfgError("P_ShopBuffTable", ItemId, nil, "c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo ItemId:%d not found", ItemId)
  end
  local GoodsInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ShopItemInfo.ItemID)
  if not GoodsInfo then
    return
  end
  local ConfirmTextID = 1010700031
  if hasInCart then
    ConfirmTextID = 1010700032
  end
  local argsinfo = {
    GoodsID = ItemId,
    ItemID = ItemShopSysData.ItemID,
    Name = ItemShopSysData.Name,
    CurrencyType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency,
    CurrencyItemID = ItemShopSysData.CostID,
    Price = ItemShopSysData.Cost_Money,
    HideQuantitySlider = true,
    IsSameTypeInShoppingCart = self:IsTypeInShoppingCartByItemId(ItemId) and not hasInCart,
    LimitType = ItemShopSysData.LimitTimeType,
    TakeDownTime = ItemShopSysData.LimitEndTime,
    Tag_Discount = ItemShopSysData.DiscountVal,
    ConfirmTextID = ConfirmTextID,
    ConfirmCallBack = self.OnButtonConfirmClicked,
    BindLuaObject = self,
    CancelCallBack = nil
  }
  if ItemShopSysData.IsLimitCount then
    argsinfo.RemainingCount = ItemShopSysData.StoreNum
    argsinfo.LimitCount = ItemShopSysData.StoreMaxNum
  end
  self.GoodsClickPopupUIHandle = _SP.SystemFunctionController:SwitchFloatingGroup("GoodsClickPopupUI", "GoodsClickPopupUI", argsinfo, false)
  if not self.GoodsClickPopupUIHandle then
    _SP.Logger.LogWarn("s_CSM_GeneralShopUI PopupGoodsContent failed")
  end
end

function s_CSM_BuffShopUI:OnButtonConfirmClicked(Data)
  local ItemId = Data.GoodsID
  local IsInShoppingCart = self:IsInShoppingCartByItemId(ItemId)
  if IsInShoppingCart then
    self:ShoppingCartDel(ItemId)
  else
    local CostID = self:GetCurShopCostID()
    local CurMoneyCostInfo = self:GetCurMoneyCostInfo()
    local CostCoinNum = CurMoneyCostInfo[CostID] or 0
    CostCoinNum = CostCoinNum + self:GetItemCostById(ItemId)
    local MyCoinNum = self:GetPlayerCoinNum()
    if CostCoinNum > MyCoinNum then
      if self:GetOtherSubModule("Popup") then
        local ItemNameId = self:GetItemNameIdByCostID(CostID)
        self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010700026, _SP.LocalizeUtil.LocalizeMark(0), ItemNameId)
      end
      return
    end
    self:ShoppingCartAdd(ItemId)
  end
  self:ClosePopPurchaseItem()
end

return s_CSM_BuffShopUI
