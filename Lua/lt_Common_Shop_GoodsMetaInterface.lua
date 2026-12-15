local lt_Common_Shop_GoodsMetaInterface = {}

function lt_Common_Shop_GoodsMetaInterface:OnConstruct(GoodsTable)
end

function lt_Common_Shop_GoodsMetaInterface:GetGoodsMetaDataByGroup(GroupID)
  _SP.Logger.LogWarn("[Shop]lt_Common_Shop_GoodsMetaInterface:GetGoodsMetaDataByGroup Need to be override")
  return nil
end

return lt_Common_Shop_GoodsMetaInterface
