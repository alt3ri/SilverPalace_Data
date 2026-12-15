local lt_Common_Store_StoreTypeInterface = {}

function lt_Common_Store_StoreTypeInterface:OnConstruct()
end

function lt_Common_Store_StoreTypeInterface:InitStoreData(SubStoreID)
  _SP.Logger.LogWarn("lt_Common_Store_StoreTypeInterface:InitStoreData Need to be override")
end

function lt_Common_Store_StoreTypeInterface:UpdateFromServer(MsgInfo, Param)
  _SP.Logger.LogWarn("lt_Common_Store_StoreTypeInterface:UpdateFromServer Need to be override")
end

function lt_Common_Store_StoreTypeInterface:GetGoodsDataByID(InGoodsID)
  _SP.Logger.LogWarn("lt_Common_Store_StoreTypeInterface:GetGoodsDataByID Need to be override")
end

function lt_Common_Store_StoreTypeInterface:GetGoodsData()
  _SP.Logger.LogWarn("lt_Common_Store_StoreTypeInterface:GetGoodsData Need to be override")
end

function lt_Common_Store_StoreTypeInterface:GetStoreUIData()
  _SP.Logger.LogWarn("lt_Common_Store_StoreTypeInterface:GetShopName Need to be override")
end

return lt_Common_Store_StoreTypeInterface
