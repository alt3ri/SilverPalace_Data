local s_CSM_WPUI_Shop_Relic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPUI_Shop_Relic:OnConstruct()
  self.AudioIdTab = {14070, 14060}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.ShopModule = self:GetOtherSubModule("WantedPosterShop")
end

function s_CSM_WPUI_Shop_Relic:OnSystemFunctionActive(Params, WaitingList)
  _SP.Logger.Log("s_CSM_WPUI_Shop_Relic:OnSystemFunctionActive")
  self.ParentSubModule:SetShopUIOpen(true)
end

function s_CSM_WPUI_Shop_Relic:OnSystemFunctionConstruct(Params, WaitingList)
  local ParamsVars
  if Params.ActiveParams.SystemJump then
    ParamsVars = {}
    self.CurShopId = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    self.CurShopId = Params.ActiveParams.OpenShop.ShopID
  else
    _SP.Logger.LogError("s_CSM_WPUI_Shop_Relic:OnSystemFuncActive  Get Params error")
    self:ExitSystem()
  end
  self.ItemListData = {}
  self.ItemListDataSort = {}
  self.OnShopCommodityListHandle = self.ShopModule:RegisterShopCommodityListResult(self, self.OnShopCommodityList)
  self.OnBuyCommodityReturnHandle = self.ShopModule:RegisterBuyShopCommodityResult(self, self.OnBuyCommodityReturn)
  self.ShopModule:RequestShopCommodityList(self.CurShopId)
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemPath .. tostring("ShopData"))
  end
end

function s_CSM_WPUI_Shop_Relic:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterRelicShopUI,
    AudioID = 0
  })
end

function s_CSM_WPUI_Shop_Relic:OnUnInitialize()
  if self.OnShopCommodityListHandle then
    self.ShopModule:UnregisterShopCommodityListResult(self.OnShopCommodityListHandle)
    self.OnShopCommodityListHandle = nil
  end
  if self.OnBuyCommodityReturnHandle then
    self.ShopModule:UnregisterBuyShopCommodityResult(self.OnBuyCommodityReturnHandle)
    self.OnBuyCommodityReturnHandle = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_WPUI_Shop_Relic:OnSystemFunctionUnLoad(Params, WaitingList)
end

function s_CSM_WPUI_Shop_Relic:OnSystemFunctionDeActive(Params)
  _SP.Logger.Log("s_CSM_WPUI_Shop_Relic:OnSystemFunctionDeActive")
  self.ParentSubModule:SetShopUIOpen(false)
end

function s_CSM_WPUI_Shop_Relic:OnShopCommodityList(ShopID, CommodityList)
  if self.CurShopId ~= ShopID or not CommodityList then
    return
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  local C_WantedPosterRelic = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic)
  if not C_WantedPosterRelic then
    _SP.Logger.LogCfgError("C_WantedPosterRelic", nil, nil, "s_CSM_WPUI_Shop_Relic:InitUITabData  Get C_WantedPosterRelic Failed")
    return
  end
  local P_WantedPosterRelicTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable)
  if not P_WantedPosterRelicTable then
    _SP.Logger.LogCfgError("P_WantedPosterRelicTable", nil, nil, "s_CSM_WPUI_Shop_Relic:InitUITabData  Get P_WantedPosterRelicTable Failed")
    return
  end
  self.ItemListDataSort = {}
  local ItemListDataSortLen = 0, 0
  for _, ItemInfo in pairs(CommodityList) do
    local ItemId = ItemInfo.ID
    if not self.ItemListData[ItemId] then
      self.ItemListData[ItemId] = {}
      self.ItemListData[ItemId].Name = ""
      self.ItemListData[ItemId].IsLimitCont = false
      self.ItemListData[ItemId].DescID = 0
      self.ItemListData[ItemId].IconPath = ""
      self.ItemListData[ItemId].QualityType = 1
      self.ItemListData[ItemId].StoreNum = 0
      local ShopConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPShop, ItemId)
      if ShopConfig then
        self.ItemListData[ItemId].IsLimitCont = ShopConfig.LimitNum > 0
        local RelicID = ShopConfig.ResourceID
        if RelicID then
          local C_RelicInfo = C_WantedPosterRelic[RelicID]
          if C_RelicInfo then
            self.ItemListData[ItemId].Name = _SP.MultiLanguageManager:GetLanguageTransData(C_RelicInfo.Name)
            self.ItemListData[ItemId].DescID = C_RelicInfo.Desc
            self.ItemListData[ItemId].IconPath = C_RelicInfo.IconPath
            local DescText = _SP.MultiLanguageManager:GetLanguageTransData(C_RelicInfo.Desc)
            local DescValue = C_RelicInfo.DescValue
            if DescValue and #DescValue > 0 then
              DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValue))
            end
            self.ItemListData[ItemId].DescText = DescText
          else
            _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_Relic:OnShopCommodityList  Get C_WantedPosterRelic-ID:%d   Failed", RelicID))
          end
          local P_RelicInfo = P_WantedPosterRelicTable[RelicID]
          if P_RelicInfo then
            self.ItemListData[ItemId].QualityType = P_RelicInfo.Quality
          else
            _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_Relic:OnShopCommodityList  Get P_WantedPosterRelicTable-ID:%d   Failed", RelicID))
          end
        else
          _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_Relic:OnShopCommodityList  Get P_WPShop-ID:%d   RelicID Failed", ItemId))
        end
        self.ItemListData[ItemId].StoreNum = ShopConfig.LimitNum - ItemInfo.BuyCount
      else
        _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_Relic:OnShopCommodityList  Get P_WPShop-ID:%d  Failed", ItemId))
      end
    end
    self.ItemListData[ItemId].Cost_Money = ItemInfo.Price
    ItemListDataSortLen = ItemListDataSortLen + 1
    self.ItemListDataSort[ItemListDataSortLen] = ItemId
  end
  table.sort(self.ItemListDataSort)
end

function s_CSM_WPUI_Shop_Relic:ReqBuyCommodity(CommodityId)
  _SP.Logger.Log(string.format("s_CSM_WPUI_Shop_Relic:ReqBuyCommodity  CommodityId:%d    self.CurShopId:%d", CommodityId, self.CurShopId))
  self.ShopModule:RequestBuyShopItem(self.CurShopId, CommodityId, 1)
end

function s_CSM_WPUI_Shop_Relic:OnBuyCommodityReturn(ResultTab)
  _SP.Logger.Log(string.format("s_CSM_WPUI_Shop_Relic:OnBuyCommodityReturn  Return-ShopID:%d    self.CurShopId:%d", ResultTab.ShopID, self.CurShopId))
  if ResultTab.ShopID ~= self.CurShopId or ResultTab.Result then
  else
  end
end

function s_CSM_WPUI_Shop_Relic:GetShopItemListDataSort()
  return self.ItemListDataSort
end

function s_CSM_WPUI_Shop_Relic:GetShopItemListData()
  return self.ItemListData
end

function s_CSM_WPUI_Shop_Relic:GetItemBgPathByQualityType(QualityType)
  local TemBgPath = ""
  TemBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_01.bg_com_store_commoditybg_01"
  if QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
    TemBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_02.bg_com_store_commoditybg_02"
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
    TemBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_03.bg_com_store_commoditybg_03"
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
    TemBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_04.bg_com_store_commoditybg_04"
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
    TemBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_05.bg_com_store_commoditybg_05"
  end
  return TemBgPath
end

function s_CSM_WPUI_Shop_Relic:ExitSystem()
  _SP.Logger.Log("s_CSM_WPUI_Shop_Relic:ExitSystem ")
  self.ShopModule:CloseShop()
  self.CurShopId = -1
end

function s_CSM_WPUI_Shop_Relic:GetShopCostItemIconPath()
  local CostTypePath = ""
  local ItemID = self:GetShopCostID()
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, ItemID)
  if MoneyData and MoneyData.IconPath then
    CostTypePath = MoneyData.IconPath
  end
  return CostTypePath
end

function s_CSM_WPUI_Shop_Relic:GetShopCostID()
  if self.WantedPosterGamePlay == nil then
    self.WantedPosterGamePlay = self:GetOtherSubModule("WantedPosterGameplay")
    if self.WantedPosterGamePlay == nil then
      _SP.Logger:LogError("s_WP_WantedPosterShopData:GetShopCostID WantedPosterGameplay is nil")
      return 0
    end
  end
  return self.WantedPosterGamePlay:GetWPCurrencyID()
end

function s_CSM_WPUI_Shop_Relic:GetCurrencyCount()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if self.PlayerDetailDataModule == nil then
      _SP.Logger:LogError("s_WP_WantedPosterShopData:GetCurrencyCount PlayerDetailDataModule is nil")
      return 0
    end
  end
  return self.PlayerDetailDataModule:GetItemCount(self:GetShopCostID()) or 0
end

return s_CSM_WPUI_Shop_Relic
