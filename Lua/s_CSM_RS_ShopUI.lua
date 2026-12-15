local s_CSM_RS_ShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RS_ShopUI:OnConstruct(waitingList)
  self.AsyLoadPopAssetDelegateIdTab = {}
  self:InitCameraAnimation()
end

function s_CSM_RS_ShopUI:OnInitialize(waitingList)
  self.SysHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RealtyShopUI)
  if self.SysHandle ~= nil then
    self.SysHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SysHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.SysHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.SysHandle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self.Delegate_ItemCountChanged = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_RefreshPopupInfo = _SP.DeclarationUtil.LuaDelegate()
  self.HouseModule = self:GetOtherSubModule("House")
  self.GoodsInfoChangedHandle = self.HouseModule:RegisterGoodsInfoChangeDelegate(self, self.UpdateGoodsInfo)
  self.LvTab = {}
end

function s_CSM_RS_ShopUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_RS_ShopUI:OnActive()
end

function s_CSM_RS_ShopUI:OnClear(waitingList)
end

function s_CSM_RS_ShopUI:OnUnInitialize()
  if self.SysHandle ~= nil then
    self.SysHandle:UnRegisterOnSystemFunctionActive()
    self.SysHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysHandle:UnRegisterOnSystemFunctionLoad()
    self.SysHandle:UnRegisterOnSystemFunctionUnLoad()
    self.SysHandle = nil
  end
  if self.GoodsInfoChangedHandle then
    self.HouseModule:UnRegisterGoodsInfoChangeDelegate(self.GoodsInfoChangedHandle)
  end
  self.Delegate_ItemCountChanged:UnBind()
  self.Delegate_RefreshPopupInfo:UnBind()
end

function s_CSM_RS_ShopUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams.OpenShop and Params.ActiveParams.OpenShop.NpcInstanceID then
    self:StartCameraAnimation(Params.ActiveParams.OpenShop.NpcInstanceID)
    return
  end
  self.ParentSubModule:OpenWidget("UMG_RealtySystem_Shop")
end

function s_CSM_RS_ShopUI:OnSystemFunctionDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_RealtySystem_Shop")
  self.ParentSubModule:CloseWidget("UMG_PurchasePopup_RealtySystem")
  self:OnExitCameraAnim()
end

function s_CSM_RS_ShopUI:OnSystemFunctionLoad(Params, WaitingList)
  self.P_HouseShopMemberLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseShopMemberLevelTable)
  self.C_ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.C_BuyBuffUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BuyBuffUITable)
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. "_WaitingData")
  end
  self.HouseModule:Req_ShopInfo()
end

function s_CSM_RS_ShopUI:OnSystemFunctionUnLoad(Params)
end

function s_CSM_RS_ShopUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_RS_ShopUI:OnCoreTick(DeltaTime)
  self:OnTickCameraAnimation(DeltaTime)
end

function s_CSM_RS_ShopUI:UpdateGoodsInfo()
  self.ShopItemListData = {}
  self.ShopItemListDataSort = {}
  local GoodsInfoTab = self.HouseModule:GetShopDataConst()
  local IndexN = 0
  for _, info in pairs(GoodsInfoTab) do
    if self.C_ItemUITable[info.ItemID] then
      self.ShopItemListData[info.ItemID] = {}
      self.ShopItemListData[info.ItemID].NameId = self.C_ItemUITable[info.ItemID].Name
      self.ShopItemListData[info.ItemID].Price = info.Price
      self.ShopItemListData[info.ItemID].RemainCnt = info.RemainCnt
      self.ShopItemListData[info.ItemID].TotalCnt = info.TotalCnt
      self.ShopItemListData[info.ItemID].IsSellOut = info.RemainCnt <= 0
      local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
      local ItemBuffTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable)
      local OutsideBuffConfTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideBuffTable)
      local BuffList = {}
      local ItemInfo = ItemTable[info.ItemID]
      if ItemInfo and ItemInfo.Param and ItemInfo.Param[1] then
        local ItemBuffTableInfo = ItemBuffTable[tonumber(ItemInfo.Param[1])]
        if ItemBuffTableInfo and ItemBuffTableInfo.BuffList then
          for _, BuffID in pairs(ItemBuffTableInfo.BuffList) do
            BuffList[BuffID] = {}
            BuffList[BuffID].ID = BuffID
            if OutsideBuffConfTable and OutsideBuffConfTable[BuffID] then
              local BuffEffectID = OutsideBuffConfTable[BuffID].BuffEffectID
              if BuffEffectID and self.C_BuffUITable[BuffEffectID] then
                BuffList[BuffID].IconPath = self.C_BuffUITable[BuffEffectID].IconPath
              end
            end
          end
        end
      end
      local BuffIDListTab = {}
      for kk, vv in pairs(BuffList) do
        local BuffInfo = {}
        BuffInfo.Id = vv.ID
        BuffInfo.IconPath = vv.IconPath
        if self.C_BuyBuffUITable[vv.ID] then
          BuffInfo.Priority = self.C_BuyBuffUITable[vv.ID].Priority or 0
          BuffInfo.DescID = self.C_BuyBuffUITable[vv.ID].ShopDescID or ""
          BuffInfo.DescParams = self.C_BuyBuffUITable[vv.ID].ShopDescParams
        else
          BuffInfo.Priority = 0
          BuffInfo.DescID = ""
        end
        table.insert(BuffIDListTab, BuffInfo)
      end
      _SP.SPUtil.SortByField(BuffIDListTab, "Priority", true)
      self.ShopItemListData[info.ItemID].BuffIDListTab = BuffIDListTab
      IndexN = IndexN + 1
      self.ShopItemListDataSort[IndexN] = info.ItemID
    else
      _SP.Logger.LogWarn(string.format("s_CSM_RS_ShopUI:UpdateGoodsInfo    Table:C_ItemUITable Cannot Find Id:%d", info.ItemID))
    end
  end
  table.sort(self.ShopItemListDataSort, function(a, b)
    if self.ShopItemListData[a].IsSellOut ~= self.ShopItemListData[b].IsSellOut then
      return self.ShopItemListData[b].IsSellOut
    elseif self.C_ItemUITable[a].Priority ~= self.C_ItemUITable[b].Priority then
      local APriority = self.C_ItemUITable[a].Priority or 0
      local BPriority = self.C_ItemUITable[b].Priority or 0
      return APriority > BPriority
    elseif self.C_ItemUITable[a].Rare ~= self.C_ItemUITable[b].Rare then
      return self.C_ItemUITable[a].Rare > self.C_ItemUITable[b].Rare
    else
      return b < a
    end
  end)
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  else
    self.Delegate_ItemCountChanged:ExecuteIfBind()
  end
end

function s_CSM_RS_ShopUI:OpenPopPurchaseItemByIndexN(IndexN)
  local ShopItemId = self.ShopItemListDataSort[IndexN]
  if ShopItemId then
    local ItemData = self.ShopItemListData[ShopItemId]
    local ItemUIData = self.C_ItemUITable[ShopItemId]
    self.Delegate_RefreshPopupInfo:ExecuteIfBind(ShopItemId, ItemData, ItemUIData)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_RS_ShopUI:OpenPopPurchaseItemByIndexN  Get Shop Item Data Failed  IndexN:%s", IndexN))
  end
end

function s_CSM_RS_ShopUI:GetLvInfoById(Id)
  if self.P_HouseShopMemberLevelTable then
    return self.P_HouseShopMemberLevelTable[Id]
  end
  return nil
end

function s_CSM_RS_ShopUI:GetItemLvByIndexN(IndexN)
  local CountMax = self:GetItemsCountMax()
  for i = IndexN, CountMax do
    if self.LvTab[i] then
      return self.LvTab[i]
    end
  end
end

function s_CSM_RS_ShopUI:GetItemsCountMax()
  if self.ItemsCountMax then
    return self.ItemsCountMax
  end
  self.ItemsCountMax = 0
  self.LvTab = {}
  if self.P_HouseShopMemberLevelTable then
    for LvId, info in pairs(self.P_HouseShopMemberLevelTable) do
      if info.GoodsNum > self.ItemsCountMax then
        self.ItemsCountMax = info.GoodsNum
      end
      if self.LvTab[info.GoodsNum] then
        if LvId <= self.LvTab[info.GoodsNum] then
          self.LvTab[info.GoodsNum] = LvId
        end
      else
        self.LvTab[info.GoodsNum] = LvId
      end
    end
  end
  return self.ItemsCountMax
end

function s_CSM_RS_ShopUI:GetItemsCountCur()
  return #self.ShopItemListDataSort
end

function s_CSM_RS_ShopUI:GetItemInfoByIndexN(IndexN)
  local ShopItemId = self.ShopItemListDataSort[IndexN]
  if ShopItemId then
    return ShopItemId, self.ShopItemListData[ShopItemId]
  end
end

function s_CSM_RS_ShopUI:GetItemsUITabInfoById(ItemId)
  return self.C_ItemUITable[ItemId]
end

function s_CSM_RS_ShopUI:GetPlayerCoinNum()
  local MyCoinNum = 0
  local BagDataModule = self.ParentSubModule.MainModule.SubModules.PlayerDetailDataModule
  if BagDataModule then
    MyCoinNum = BagDataModule:GetItemCount(_SP.DataManager.DataEnumTypeConfig.CurrencyType.HouseCoins)
  end
  return MyCoinNum
end

function s_CSM_RS_ShopUI:InitAsyLoadPopAsset()
  self.ItemIconObjTab = {}
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_RS_ShopUI :InitAsyLoadPopAsset PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_RS_ShopUI :InitAsyLoadPopAsset ItemTableReader is nil")
    return
  end
  local Len = #self.ShopItemListDataSort
  for i = 1, Len do
    local ItemId = self.ShopItemListDataSort[i]
    self:AsyLoadPopAssetByItemID(ItemId, ItemTableReader)
  end
end

function s_CSM_RS_ShopUI:AsyLoadPopAssetByItemID(ItemId, ItemTableReader)
  local GoodUIInfo = self.C_ItemUITable[ItemId]
  if not GoodUIInfo then
    _SP.Logger.LogWarn("s_CSM_RS_ShopUI:AsyLoadPopAssetByItemID C_ItemUITable not found")
    return
  end
  local itemData = {}
  itemData = ItemTableReader:GetItemInfoById(ItemId)
  if _SP.SPUtil.CountTableNum(itemData) <= 0 then
    _SP.Logger.LogWarn("s_CSM_RS_ShopUI :AsyLoadPopAssetByItemID  itemData is nil ItemID: " .. ItemId)
    return
  end
  local AsyLoadAssetDelegateIdTabIndex = #self.AsyLoadPopAssetDelegateIdTab + 1
  if itemData.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    local IconPath = GoodUIInfo.Icon
    if IconPath and "" ~= IconPath then
      self.AsyLoadPopAssetDelegateIdTab[AsyLoadAssetDelegateIdTabIndex] = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadPopIcon, {IconPath}, "RS_ShopsUI")
      AsyLoadAssetDelegateIdTabIndex = AsyLoadAssetDelegateIdTabIndex + 1
    end
  end
  local ImgQualityPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.PopupBig_2K, self.C_ItemUITable[ItemId].Rare)
  self.AsyLoadPopAssetDelegateIdTab[AsyLoadAssetDelegateIdTabIndex] = _SP.LoadManager:AsyncLoadAsset(ImgQualityPath, self, self.OnLoadPopIcon, {ImgQualityPath}, "RS_ShopsUI")
end

function s_CSM_RS_ShopUI:OnLoadPopIcon(DelegateID, IconObject, IconPath)
  self.ItemIconObjTab[IconPath] = IconObject
end

function s_CSM_RS_ShopUI:GetPopAsset(IconPath)
  return self.ItemIconObjTab[IconPath]
end

function s_CSM_RS_ShopUI:ReleasePopAsset()
  for _, v in pairs(self.AsyLoadPopAssetDelegateIdTab) do
    _SP.LoadManager:ReleaseLoadHandle(v)
  end
  self.AsyLoadPopAssetDelegateIdTab = {}
  self.ItemIconObjTab = {}
end

function s_CSM_RS_ShopUI:SetCoinPath(Path)
  self.CoinIconPath = Path
end

function s_CSM_RS_ShopUI:GetCoinPath()
  return self.CoinIconPath
end

function s_CSM_RS_ShopUI:GetItemTypeDesc(ItemId)
  local P_ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if not P_ItemTable then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "s_CSM_RS_ShopUI:GetItemTypeDesc  Get Table P_ItemTable Failed")
  end
  local ItemUITableInfo = P_ItemTable[ItemId]
  if not ItemUITableInfo then
    _SP.Logger.LogWarn(string.format("s_CSM_RS_ShopUI:GetItemTypeDesc  Get  P_ItemTable ItemId:%d  Failed", ItemId))
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_RS_ShopUI:GetItemTypeDesc GetOtherSubModule: PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_RS_ShopUI:GetItemTypeDesc    GetSubModuleSystem: ItemTableReader is nil")
    return
  end
  return ItemTableReader:GetItemTypeDesc(ItemUITableInfo.ShowType)
end

function s_CSM_RS_ShopUI:FormatBuffDescription(desc_id, desc_params)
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

function s_CSM_RS_ShopUI:ReqBuyItems(ItemID, Num)
  self.HouseModule:Req_ShopBuy(ItemID, Num)
end

function s_CSM_RS_ShopUI:ShowTipNoCoinForBuy(CostID)
  local PopupSys = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
  if PopupSys then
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
    local MoneyTable = _SP.DataManager:GetTable(MoneyTableEnum)
    if not MoneyTable then
      _SP.Logger.LogCfgError(MoneyTableEnum, nil, nil, "s_CSM_RS_ShopUI:ShowTipNoCoinForBuy  Get Table Failed")
      return false
    end
    local MoneyInfo = MoneyTable[MoneyTableId]
    if MoneyInfo then
      PopupSys:ShowToastWidgetByID(1010700026, MoneyInfo[NameKeyStr])
    end
  end
end

function s_CSM_RS_ShopUI:InitCameraAnimation()
  self.TimerEvent_CameraAnimation = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_CameraAnimation:Bind(self, self.OnCameraAnimEnd)
  self.CameraPosition = _SP.BaseType.FVector:new(80, -40, 120)
  self.CameraRotation = _SP.BaseType.FRotator:new(0, -175, 0)
  self.bHideCurrentCharacter = false
  self:InitCameraAnimationConfigs()
end

function s_CSM_RS_ShopUI:InitCameraAnimationConfigs()
  local C_AffinityConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityConstConfig)
  if not C_AffinityConstConfig then
    _SP.Logger.LogWarn("s_CSM_SpecialShopUI:InitCameraAnimationConfigs cant find C_AffinityConstConfig")
    return
  end
end

function s_CSM_RS_ShopUI:OnTickCameraAnimation(DeltaTime)
  if self.AnimCameraID then
    self.TimerEvent_CameraAnimation:TickEvent(DeltaTime)
  end
end

function s_CSM_RS_ShopUI:StartCameraAnimation(NpcInstanceID)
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
  self.AnimCameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, 90, StartPoint, 0.5, 0.5)
end

function s_CSM_RS_ShopUI:OnCameraAnimEnd()
  self.ParentSubModule:OpenWidget("UMG_RealtySystem_Shop")
end

function s_CSM_RS_ShopUI:OnExitCameraAnim()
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

return s_CSM_RS_ShopUI
