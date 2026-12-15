local s_CSM_SpecialShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SpecialShopUI:OnConstruct(waitingList)
  self.CostType = _SP.DataManager.DataEnumTypeConfig.ItemType.Currency
end

function s_CSM_SpecialShopUI:OnInitialize(waitingList)
  self.Delegate_RefreshItemCount = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_UpdatePurchaseInfo = _SP.DeclarationUtil.LuaDelegate()
  self.ShopModule = self:GetOtherSubModule("ShopModule")
  self.OnBuyCommodityReturnHandle = self.ShopModule:RegisterBuyShopCommodityResult(self, self.OnBuyCommodityReturn)
  self.OnShopCommodityListHandle = self.ShopModule:RegisterShopCommodityUpdate(self, self.OnShopCommodityList)
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  self.CurShopId = -1
  self.PopItemId = -1
  self.CurShopCostID = nil
end

function s_CSM_SpecialShopUI:OnActive()
end

function s_CSM_SpecialShopUI:OnClear(waitingList)
end

function s_CSM_SpecialShopUI:OnUnInitialize()
  self.Delegate_RefreshItemCount:UnBind()
  self.Delegate_UpdatePurchaseInfo:UnBind()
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
end

function s_CSM_SpecialShopUI:OnCoreTick(DeltaTime)
  self:OnTickCameraAnimation(DeltaTime)
end

function s_CSM_SpecialShopUI:InitShopId(ShopID)
  self.CurShopId = ShopID
end

function s_CSM_SpecialShopUI:InitShopInfo(ShopId)
  self.CurShopCostID = nil
  local CurrentShopInfo = self.ShopModule:GetCurrentShopInfo()
  if not CurrentShopInfo then
    _SP.Logger.LogWarn(string.format("s_CSM_SpecialShopUI:InitShopInfo  Get MainShopSystem GetCurrentShopInfo Failed  ShopID:%d", ShopId))
    return false
  end
  self.CostType = nil
  self.CurShopId = CurrentShopInfo.ShopID
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  local UnAchieveDataSort = {}
  local SellOutDataSort = {}
  local CommodityInfos = CurrentShopInfo.CommodityInfos
  for k, v in pairs(CommodityInfos) do
    self.ShopItemListData[k] = {}
    self.ShopItemListData[k].CommodityID = v.CommodityID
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
    self.ShopItemListData[k].BuffDesTab = v.ItemTipsList or {}
    self.ShopItemListData[k].BuffDesParamsTab = v.ItemTipsParamsList or {}
    self.ShopItemListData[k].BuffDesParamsSeparator = v.ItemTipsParamsSeparator
    self.ShopItemListData[k].LimitTimeType = 0
    self.ShopItemListData[k].LimitEndTime = v.EndTime or 0
    self.ShopItemListData[k].CostID = v.CostID
    self.ShopItemListData[k].Cost_Money = v.CostNum
    self.ShopItemListData[k].OriginalCost = v.CostNum
    self.ShopItemListData[k].DiscountVal = 0
    self.ShopItemListData[k].BuffIcon = v.BuffIcon or ""
    self.ShopItemListData[k].Priority = v.Priority
    self.ShopItemListData[k].Name = ""
    self.ShopItemListData[k].Icon = ""
    self.ShopItemListData[k].Cost_TypePath = ""
    self.ShopItemListData[k].GoodGrade = ""
    local P_ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, v.CostID)
    if not self.CostType and P_ItemTableInfo then
      local ShowType = P_ItemTableInfo.ShowType
      local P_ItemTypeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTypeTable, ShowType) or {}
      self.CostType = P_ItemTypeTableInfo.ItemType or 1
    end
    if self.CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
      if P_ItemTableInfo then
        local MoneyTableId = P_ItemTableInfo.Param[1]
        local MoneyInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, MoneyTableId)
        self.ShopItemListData[k].Cost_TypePath = MoneyInfo and MoneyInfo.IconPath or ""
      end
    else
      local GoodUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, v.CostID)
      self.ShopItemListData[k].Cost_TypePath = GoodUIInfo and GoodUIInfo.Icon or ""
    end
    local ShopGoodsInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable, k)
    if ShopGoodsInfo then
      if ShopGoodsInfo.DiscountNum then
        self.ShopItemListData[k].DiscountVal = math.floor((ShopGoodsInfo.DiscountNum - self.ShopItemListData[k].Cost_Money) * 100 / ShopGoodsInfo.DiscountNum)
      end
      self.ShopItemListData[k].OriginalCost = ShopGoodsInfo.DiscountNum
      self.ShopItemListData[k].LimitTimeType = ShopGoodsInfo.TimeType or 0
      local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ShopGoodsInfo.ItemID)
      local P_ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ShopGoodsInfo.ItemID)
      if ItemInfo then
        self.ShopItemListData[k].Icon = ItemInfo.Icon
        local GoodNameTextID = ItemInfo.Name or 0
        self.ShopItemListData[k].Name = _SP.MultiLanguageManager:GetLanguageTransData(GoodNameTextID)
        if v.ItemNum > 1 then
          self.ShopItemListData[k].Name = _SP.MultiLanguageManager:TryGetLocalizedText(1040030008, nil, self.ShopItemListData[k].Name, v.ItemNum)
        end
      end
      if P_ItemInfo then
        self.ShopItemListData[k].GoodGrade = P_ItemInfo.Rare
      end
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
  self:SortByPriority(self.ShopItemListData, UnAchieveDataSort)
  self:SortByPriority(self.ShopItemListData, SellOutDataSort)
  self:SortByPriority(self.ShopItemListData, self.ShopItemListDataSort)
  local UnAchieveDataLen = #UnAchieveDataSort
  for i = 1, UnAchieveDataLen do
    table.insert(self.ShopItemListDataSort, UnAchieveDataSort[i])
  end
  local SellOutDataLen = #SellOutDataSort
  for i = 1, SellOutDataLen do
    table.insert(self.ShopItemListDataSort, SellOutDataSort[i])
  end
  return true
end

function s_CSM_SpecialShopUI:SortByPriority(ItemListTab, ItemListIdTab)
  table.sort(ItemListIdTab, function(a, b)
    if ItemListTab[a].Priority == ItemListTab[b].Priority then
      return a < b
    else
      return ItemListTab[a].Priority < ItemListTab[b].Priority
    end
  end)
end

function s_CSM_SpecialShopUI:GetCurShopCostType()
  return self.CostType
end

function s_CSM_SpecialShopUI:GetCurShopCostID()
  return self.CurShopCostID
end

function s_CSM_SpecialShopUI:GetPlayerCoinNum()
  local MyCoinNum = 0
  local BagDataModule = self.ParentSubModule.MainModule.SubModules.PlayerDetailDataModule
  if BagDataModule then
    MyCoinNum = BagDataModule:GetItemCount(self.CurShopCostID)
  end
  return MyCoinNum
end

function s_CSM_SpecialShopUI:GetItemNameIdByCostID(CostID)
  local MoneyTableEnum, NameKeyStr, MoneyTableId
  if self.CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
    MoneyTableEnum = _SP.DataManager.DBConfig.TableType.C_MoneyTable
    NameKeyStr = "NameID"
    MoneyTableId = self:GetMoneyTabIdByItemId(CostID)
  else
    MoneyTableEnum = _SP.DataManager.DBConfig.TableType.C_ItemUITable
    NameKeyStr = "Name"
    MoneyTableId = CostID
  end
  local MoneyInfo = _SP.DataManager:GetTableRowByID(MoneyTableEnum, MoneyTableId)
  if MoneyInfo then
    return MoneyInfo[NameKeyStr]
  end
end

function s_CSM_SpecialShopUI:GetItemTypeDesc(ItemId)
  local ItemUITableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  if not ItemUITableInfo then
    _SP.Logger.LogWarn(string.format("s_CSM_SpecialShopUI:GetItemTypeDesc  Get  P_ItemTable ItemId:%d  Failed", ItemId))
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_SpecialShopUI:GetItemTypeDesc GetOtherSubModule: PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_SpecialShopUI:GetItemTypeDesc    GetSubModuleSystem: ItemTableReader is nil")
    return
  end
  return ItemTableReader:GetItemTypeDesc(ItemUITableInfo.ShowType)
end

function s_CSM_SpecialShopUI:RealOpenShopUI(CurNpcInstanceID)
  local ReInit = self:InitShopInfo(self.CurShopId)
  if ReInit then
    if CurNpcInstanceID and CurNpcInstanceID > 0 then
      self:StartCameraAnimation(CurNpcInstanceID)
    else
      self:OnCameraAnimEnd()
    end
  end
end

function s_CSM_SpecialShopUI:OnShopCommodityList(ShopList)
  if ShopList[self.CurShopId] == nil then
    _SP.Logger.LogFormat("s_CSM_SpecialShopUI:OnShopCommodityList ShopID:%q not included", self.CurShopId)
    return
  end
  self:InitShopInfo(self.CurShopId)
  self.Delegate_RefreshItemCount:ExecuteIfBind()
end

function s_CSM_SpecialShopUI:ReqBuyItems(ItemIdAndCountData)
  _SP.Logger.Log(string.format("s_CSM_SpecialShopUI:ReqBuyItems ShopId: %d", self.CurShopId))
  self.ShopModule:RequestBuyShopItem(self.CurShopId, ItemIdAndCountData)
end

function s_CSM_SpecialShopUI:OnBuyCommodityReturn(BuyResult)
  if BuyResult.GoodsList == nil or BuyResult.ShopID ~= self.CurShopId then
    return
  end
  if BuyResult.Result == false then
    _SP.Logger.LogWarn("s_CSM_CommonShopUI_2K:OnBuyCommodityReturn Buy Goods failed")
  else
    local GoodsTab = {}
    for _, v in pairs(BuyResult.GoodsList) do
      local ShopGoodInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable, v.ID)
      local TempGoodTab = {}
      TempGoodTab.id = 0
      TempGoodTab.num = v.Num
      if ShopGoodInfo then
        TempGoodTab.id = ShopGoodInfo.ItemID
        TempGoodTab.num = v.Num * ShopGoodInfo.ItemNum
      end
      table.insert(GoodsTab, TempGoodTab)
    end
    if nil ~= next(GoodsTab) then
      local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
      if nil ~= SystemFunctionController then
        SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", GoodsTab, "ObtainItemsUI")
      end
    end
  end
end

function s_CSM_SpecialShopUI:CloseShop()
  _SP.Logger.Log(string.format("s_CSM_SpecialShopUI:CloseShop ShopId: %d", self.CurShopId))
  self.ParentSubModule:SetShopUIOpen(false)
  self.CurShopId = -1
  self.PopItemId = -1
  self:OnExitCameraAnim()
end

function s_CSM_SpecialShopUI:UpdatePurchaseInfo(ShopItemId)
  self.PopItemId = ShopItemId or -1
  local ItemData = self.ShopItemListData[ShopItemId]
  self.Delegate_UpdatePurchaseInfo:ExecuteIfBind(ShopItemId, ItemData)
end

function s_CSM_SpecialShopUI:ShowTipNoCoinForBuy(CostID)
  local PopupSys = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
  if PopupSys then
    local NameID = self:GetItemNameIdByCostID()
    if NameID then
      PopupSys:ShowToastWidgetByID(1010700026, NameID)
    end
  end
end

function s_CSM_SpecialShopUI:GetShopItemListData()
  return self.ShopItemListData
end

function s_CSM_SpecialShopUI:GetShopItemListDataSort()
  return self.ShopItemListDataSort
end

function s_CSM_SpecialShopUI:GetMoneyTabIdByItemId(ItemId)
  local P_ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  if P_ItemTableInfo and P_ItemTableInfo.Param then
    return P_ItemTableInfo.Param[1]
  end
end

function s_CSM_SpecialShopUI:InitCameraAnimation()
  local ShopUIData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopUITable, self.CurShopId)
  if ShopUIData then
    self.CameraPosition = _SP.TypeConversion.toUEVector(ShopUIData.CameraRelativeLocation or {
      x = 0,
      y = 0,
      z = 0
    })
    self.CameraRotation = _SP.TypeConversion.toUERotator(ShopUIData.CameraRelativeRotation or {
      x = 0,
      y = 0,
      z = 0
    })
    self.CameraFOV = ShopUIData.CameraFOV
    self.CameraBlendInTime = 0
    self.CameraBlendOutTime = 0
    if ShopUIData.CameraBlendInTime and ShopUIData.CameraBlendInTime > 0 then
      self.CameraBlendInTime = ShopUIData.CameraBlendInTime / 1000
    end
    if ShopUIData.CameraBlendOutTime and ShopUIData.CameraBlendOutTime > 0 then
      self.CameraBlendOutTime = ShopUIData.CameraBlendOutTime / 1000
    end
  else
    _SP.Logger.LogWarn("s_CSM_SpecialShopUI:InitCameraAnimation Get C_ShopUITable ShopID:%q Failed", self.CurShopId)
    return
  end
  self.TimerEvent_CameraAnimation = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_CameraAnimation:Bind(self, self.OnCameraAnimEnd)
  self.bHideCurrentCharacter = false
  self:InitCameraAnimationConfigs()
end

function s_CSM_SpecialShopUI:InitCameraAnimationConfigs()
end

function s_CSM_SpecialShopUI:OnTickCameraAnimation(DeltaTime)
  if self.AnimCameraID then
    self.TimerEvent_CameraAnimation:TickEvent(DeltaTime)
  end
end

function s_CSM_SpecialShopUI:ReqUpdateCurShopItems()
  self.ShopModule:InitShopNetData(self.CurShopId)
end

function s_CSM_SpecialShopUI:StartCameraAnimation(NpcInstanceID)
  local SM_BW_InteractingObject = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  local PlayLocation = SM_BW_InteractingObject:GetInteractingObjectTransform(NpcInstanceID)
  if nil == PlayLocation then
    self:OnCameraAnimEnd()
    return false
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule then
    self.bHideCurrentCharacter = true
    RoleManagerModule:HideCurrentCharacter()
  end
  self.TimerEvent_CameraAnimation:Start(false, 1)
  local StartPoint = _SP.TypeConversion.NewTransform(self.CameraPosition, self.CameraRotation)
  self.AnimCameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, self.CameraFOV, StartPoint, self.CameraBlendInTime, self.CameraBlendOutTime)
end

function s_CSM_SpecialShopUI:OnCameraAnimEnd()
  self.ParentSubModule:SetShopUIOpen(true)
  self.Delegate_RefreshItemCount:ExecuteIfBind()
end

function s_CSM_SpecialShopUI:OnExitCameraAnim()
  if self.AnimCameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self.AnimCameraID)
    self.AnimCameraID = nil
  end
  if self.bHideCurrentCharacter then
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if RoleManagerModule then
      self.bHideCurrentCharacter = false
      RoleManagerModule:ShowCurrentCharacter()
    end
  end
end

return s_CSM_SpecialShopUI
