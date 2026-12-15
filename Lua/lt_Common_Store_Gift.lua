local lt_Common_Store_Gift = _SP.MakeClass("Module/CommonSubModule/SubModule_Store/ModuleSystem/StoreType/lt_Common_Store_StoreTypeInterface")
local GiftStoreID = 999

function lt_Common_Store_Gift:OnConstruct()
end

function lt_Common_Store_Gift:InitStoreData(SubStoreID)
  self.CommodityInfos = {}
  self.SubStoreID = SubStoreID
  self.StoreInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, SubStoreID)
end

function lt_Common_Store_Gift:UpdateFromServer(msgInfo, Param)
  _SP.Logger.Log(string.format("Log lt_Common_Store_Gift:UpdateFromServer"))
  local ShopID = Param
  local ShopGoodsList = msgInfo
  self:UpdateShopGoodsList(ShopID, ShopGoodsList)
end

function lt_Common_Store_Gift:UpdateShopGoodsList(ShopID, ShopGoodsList)
  self.CommodityInfos = {}
  if ShopGoodsList then
    local GoodGiftUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GoodGiftUITable)
    for key, value in pairs(ShopGoodsList) do
      local ShopGoods = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GiftTable, value.ID)
      if ShopGoods then
        local ServerData = value
        if ServerData then
          self.CommodityInfos[ShopGoods.ID] = {
            CommodityID = ServerData.ID,
            GroupID = ShopGoods.Group,
            ItemID = ShopGoods.ItemID,
            ItemNum = 1,
            StoreNum = ServerData.PeriodNum,
            ShowPrice = "",
            PayType = _SP.DataManager.DataEnumTypeConfig.PayType.SDK,
            MoneyType = ServerData.Currency,
            LimitType = ServerData.PeriodType,
            LimitNum = ShopGoods.LimitNum,
            CostNum = ServerData.ShowPrice,
            Currency = ServerData.Currency,
            AreasID = ServerData.AreasID,
            StartTime = ServerData.StartTime,
            EndTime = ServerData.EndTime,
            IsShow = ServerData.IsShow
          }
          if GoodGiftUITable[ShopGoods.ID] then
            self.CommodityInfos[ShopGoods.ID].ShowPrice = GoodGiftUITable[ShopGoods.ID].ShowPrice
            self.CommodityInfos[ShopGoods.ID].GiftTag = GoodGiftUITable[ShopGoods.ID].GiftTag
            self.CommodityInfos[ShopGoods.ID].GiftParam = GoodGiftUITable[ShopGoods.ID].GiftParam
            self.CommodityInfos[ShopGoods.ID].Priority = GoodGiftUITable[ShopGoods.ID].Priority
          end
          if ServerData.ShowPrice then
            self.CommodityInfos[ShopGoods.ID].ShowPrice = ServerData.ShowPrice
          end
        end
      end
    end
  end
end

function lt_Common_Store_Gift:GetGiftGoodsTable(ShopID)
  local ShopData = {}
  ShopData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GiftTable)
  ShopData.ItemNum = 1
  ShopData.MoneyType = 1
  ShopData.PayType = _SP.DataManager.DataEnumTypeConfig.PayType.SDK
  return ShopData
end

function lt_Common_Store_Gift:GetGiftShopData()
  local ShopData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ShopTable)
  return ShopData
end

function lt_Common_Store_Gift:GetGoodsDataByID(InGoodsID)
  return self.CommodityInfos[InGoodsID]
end

function lt_Common_Store_Gift:GetGoodsData()
  return self.CommodityInfos
end

function lt_Common_Store_Gift:GetStoreUIData()
  if self.StoreInfo then
    local Result = {
      Name = self.StoreInfo.Name,
      Icon = self.StoreInfo.Icon
    }
    return Result
  end
  return nil
end

return lt_Common_Store_Gift
