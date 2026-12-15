local lt_Common_Store_MonthCard = _SP.MakeClass("Module/CommonSubModule/SubModule_Store/ModuleSystem/StoreType/lt_Common_Store_StoreTypeInterface")

function lt_Common_Store_MonthCard:OnConstruct()
end

function lt_Common_Store_MonthCard:InitStoreData(SubStoreID)
  self.CommodityInfos = {}
  self.subStoreID = SubStoreID
  self.StoreInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, SubStoreID)
end

function lt_Common_Store_MonthCard:UpdateFromServer(MonthCardInfo, Param)
  self.CommodityInfos = {}
  self.StoreInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, self.subStoreID)
  if self.StoreInfo and self.StoreInfo.RelatedTableID then
    for key, value in pairs(self.StoreInfo.RelatedTableID) do
      local ChargeAwardData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ChargeAwardTable, value)
      if ChargeAwardData and ChargeAwardData.SubID then
        local MonthCardData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MonthCardTable, ChargeAwardData.SubID)
        if MonthCardData then
          self.CommodityInfos[MonthCardData.ID] = {
            CommodityID = MonthCardData.ID,
            ChargeDays = MonthCardData.ChargeDays,
            DaysUplimit = MonthCardData.DaysUplimit,
            NowItemID = MonthCardData.NowItemId,
            NowItemNum = MonthCardData.NowNum,
            DayItemID = MonthCardData.DayItemId,
            DayItemNum = MonthCardData.DayNum,
            PayType = _SP.DataManager.DataEnumTypeConfig.PayType.Money,
            Name = MonthCardData.Name,
            Desc = MonthCardData.Desc,
            ShowPrice = "",
            OverTime = 0,
            StartTime = 0,
            EndTime = 0,
            IsShow = true,
            Currency = 0,
            LimitType = 0,
            LimitNum = 0,
            AreasID = {},
            HasMonthCard = false
          }
        end
      end
    end
  end
  if _SP.SPUtil.CountTableNum(MonthCardInfo) > 0 then
    local cardtable = {}
    for index, value in pairs(self.CommodityInfos) do
      if MonthCardInfo[value.CommodityID] ~= nil then
        local CardInfo = MonthCardInfo[value.CommodityID]
        if Param and _SP.SPUtil.CountTableNum(Param) > 0 and Param[value.CommodityID] then
          value.OverTime = Param[value.CommodityID]
          value.HasMonthCard = true
        end
        value.IsShow = CardInfo.IsShow
        value.Currency = CardInfo.Currency
        value.ShowPrice = CardInfo.ShowPrice
        value.LimitType = CardInfo.PeriodType
        value.LimitNum = CardInfo.PeriodNum
        value.AreasID = CardInfo.AreasID
        cardtable[value.CommodityID] = value
      end
    end
    self.CommodityInfos = {}
    _SP.DeepCopyTable(cardtable, self.CommodityInfos)
  end
end

function lt_Common_Store_MonthCard:GetGoodsDataByID(InGoodsID)
  return self.CommodityInfos[InGoodsID]
end

function lt_Common_Store_MonthCard:GetGoodsData()
  return self.CommodityInfos
end

function lt_Common_Store_MonthCard:GetStoreUIData()
  if self.StoreInfo then
    local Result = {
      Name = self.StoreInfo.Name,
      Icon = self.StoreInfo.Icon
    }
    return Result
  end
  return nil
end

function lt_Common_Store_MonthCard:SetStoreID(SubStoreID)
  self.StoreID = SubStoreID
end

return lt_Common_Store_MonthCard
