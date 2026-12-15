local lt_Common_Store_ChargeMoney = _SP.MakeClass("Module/CommonSubModule/SubModule_Store/ModuleSystem/StoreType/lt_Common_Store_StoreTypeInterface")

function lt_Common_Store_ChargeMoney:OnConstruct()
end

function lt_Common_Store_ChargeMoney:InitStoreData(SubStoreID)
  self.CommodityInfos = {}
  self.SubStoreID = SubStoreID
  self.StoreInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, SubStoreID)
end

function lt_Common_Store_ChargeMoney:UpdateFromServer(ChargeTable, Param)
  self.CommodityInfos = {}
  for _, ServerChargeItem in pairs(ChargeTable) do
    local ChargeItem = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ChargeAwardTable, ServerChargeItem.ID)
    local ChargeMoneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ChargeMoneyTable)
    if ChargeItem and ChargeItem.ChargeType == _SP.DataManager.DataEnumTypeConfig.EnmChargeType.MoneyShop then
      self.CommodityInfos[ChargeItem.ID] = {
        CommodityID = ChargeItem.ID,
        StartTime = ChargeItem.StartTime,
        EndTime = ChargeItem.EndTime,
        PayType = _SP.DataManager.DataEnumTypeConfig.PayType.SDK,
        CostNum = ChargeItem.ChinaPrice,
        AreasID = ChargeItem.AreasID,
        ShowPrice = ""
      }
      if ChargeMoneyTable and ChargeMoneyTable[ChargeItem.SubID] then
        self.CommodityInfos[ChargeItem.ID].ItemID = ChargeMoneyTable[ChargeItem.SubID].MoneyItemId
        self.CommodityInfos[ChargeItem.ID].BaseItemNum = ChargeMoneyTable[ChargeItem.SubID].BaseNum
        self.CommodityInfos[ChargeItem.ID].PresentItemNum = ChargeMoneyTable[ChargeItem.SubID].PresentNum
        self.CommodityInfos[ChargeItem.ID].FirstPresentNum = ChargeMoneyTable[ChargeItem.SubID].FirstPresentNum
        self.CommodityInfos[ChargeItem.ID].IsFirstPresent = true
        self.CommodityInfos[ChargeItem.ID].Name = ChargeMoneyTable[ChargeItem.SubID].Name
        self.CommodityInfos[ChargeItem.ID].IconPath = ChargeMoneyTable[ChargeItem.SubID].IconPath
      end
      self.CommodityInfos[ChargeItem.ID].IsFirstPresent = ServerChargeItem.IsFirstPresent
      self.CommodityInfos[ChargeItem.ID].IsShow = ServerChargeItem.IsShow
      if ServerChargeItem.ShowPrice then
        self.CommodityInfos[ChargeItem.ID].ShowPrice = ServerChargeItem.ShowPrice
      end
      if ServerChargeItem.StartTime then
        self.CommodityInfos[ChargeItem.ID].StartTime = ServerChargeItem.StartTime
      end
      if ServerChargeItem.EndTime then
        self.CommodityInfos[ChargeItem.ID].EndTime = ServerChargeItem.EndTime
      end
      if ServerChargeItem.PeriodType then
        self.CommodityInfos[ChargeItem.ID].LimitType = ServerChargeItem.PeriodType
      end
      if ServerChargeItem.PeriodNum then
        self.CommodityInfos[ChargeItem.ID].LimitNum = ServerChargeItem.PeriodNum
      end
      if ServerChargeItem.Currency then
        self.CommodityInfos[ChargeItem.ID].Currency = ServerChargeItem.Currency
      end
      if ServerChargeItem.AreasID then
        self.CommodityInfos[ChargeItem.ID].AreasID = ServerChargeItem.AreasID
      end
    end
  end
end

function lt_Common_Store_ChargeMoney:GetGoodsDataByID(InGoodsID)
  return self.CommodityInfos[InGoodsID]
end

function lt_Common_Store_ChargeMoney:GetGoodsData()
  return self.CommodityInfos
end

function lt_Common_Store_ChargeMoney:GetStoreUIData()
  if self.StoreInfo then
    local Result = {
      Name = self.StoreInfo.Name,
      Icon = self.StoreInfo.Icon
    }
    return Result
  end
  return nil
end

return lt_Common_Store_ChargeMoney
