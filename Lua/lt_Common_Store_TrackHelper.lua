local lt_Common_Store_TrackHelper = {}
local json = require("Util/Json/dkjson")
local ChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType
local ChargeTypeToShopId = {
  [ChargeType.Recommond] = 1,
  [ChargeType.StoreGift] = 2,
  [ChargeType.ChargeMoney] = 3,
  [ChargeType.StoreItem] = 4,
  [ChargeType.MonthCard] = 5,
  [ChargeType.CumulativeSignGift] = 6
}

function lt_Common_Store_TrackHelper.GetShopIdByChargeType(chargeType)
  if nil == chargeType then
    return ""
  end
  local id = ChargeTypeToShopId[chargeType]
  return id and tostring(id) or ""
end

function lt_Common_Store_TrackHelper.EncodeCoinInfo(coinMap)
  if type(coinMap) ~= "table" or next(coinMap) == nil then
    return "{}"
  end
  local obj = {}
  for itemId, count in pairs(coinMap) do
    obj[tostring(itemId)] = tonumber(count) or 0
  end
  return json.encode(obj)
end

function lt_Common_Store_TrackHelper.ConcatGoodsInfo(idList)
  if type(idList) ~= "table" then
    return ""
  end
  local segs = {}
  for i = 1, #idList do
    segs[#segs + 1] = tostring(idList[i])
  end
  return table.concat(segs, "_")
end

function lt_Common_Store_TrackHelper.GetPayGoodsId(goodsInfo)
  if nil == goodsInfo then
    return ""
  end
  if goodsInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency then
    return ""
  end
  local payId = goodsInfo.CurrencyItemID
  if goodsInfo.IsDiscount and (tonumber(goodsInfo.DiscountPrice) or 0) > 0 then
    payId = goodsInfo.DiscountPrice
  end
  if nil == payId or 0 == payId then
    return ""
  end
  return tostring(payId)
end

function lt_Common_Store_TrackHelper.ConcatPayGoodsInfo(goodsInfoList)
  if type(goodsInfoList) ~= "table" then
    return ""
  end
  local segs = {}
  for i = 1, #goodsInfoList do
    local payId = lt_Common_Store_TrackHelper.GetPayGoodsId(goodsInfoList[i])
    if "" ~= payId then
      segs[#segs + 1] = payId
    end
  end
  return table.concat(segs, "_")
end

function lt_Common_Store_TrackHelper.BuildTimeInfoJson(timeList)
  if type(timeList) ~= "table" or 0 == #timeList then
    return "[]"
  end
  local arr = {}
  for i = 1, #timeList do
    local it = timeList[i]
    arr[#arr + 1] = {
      goods_id = tostring(it.goods_id or ""),
      end_time = tostring(it.end_time or ""),
      discount = tostring(it.discount or ""),
      is_double = tonumber(it.is_double) or 0
    }
  end
  return json.encode(arr)
end

return lt_Common_Store_TrackHelper
