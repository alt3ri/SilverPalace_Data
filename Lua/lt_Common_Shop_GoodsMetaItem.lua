local lt_Common_Shop_GoodsMetaItem = _SP.MakeClass("Module/CommonSubModule/SubModule_Shop/ModuleSystem/GoodsMeta/lt_Common_Shop_GoodsMetaInterface")

function lt_Common_Shop_GoodsMetaItem:OnConstruct(GoodsTable)
  self.GroupCommodityMetaData = {}
  for CommodityID, CommodityInfo in pairs(GoodsTable) do
    local CommodityMetaData = {
      CommodityID = CommodityID,
      Group = CommodityInfo.Group,
      ItemID = CommodityInfo.ItemID,
      ItemNum = CommodityInfo.ItemNum,
      LimitType = CommodityInfo.LimitType,
      LimitNum = CommodityInfo.LimitNum,
      CostID = CommodityInfo.CostID,
      CostNum = CommodityInfo.CostNum,
      Priority = CommodityInfo.Priority,
      RedPointWhenRefresh = CommodityInfo.RedPointWhenRefresh
    }
    if self.GroupCommodityMetaData[CommodityInfo.Group] == nil then
      self.GroupCommodityMetaData[CommodityInfo.Group] = {}
    end
    self.GroupCommodityMetaData[CommodityInfo.Group][CommodityID] = CommodityMetaData
  end
end

function lt_Common_Shop_GoodsMetaItem:GetGoodsMetaDataByGroup(GroupID)
  return self.GroupCommodityMetaData[GroupID]
end

return lt_Common_Shop_GoodsMetaItem
