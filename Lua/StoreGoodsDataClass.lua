local StoreGoodsDataClass = {}

local function _CalcIsDiscount(startTime, endTime)
  startTime = startTime or 0
  endTime = endTime or 0
  if 0 == startTime or 0 == endTime then
    return false
  end
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogWarn("StoreGoodsDataClass._CalcIsDiscount server time invalid, treat as no discount")
    return false
  end
  local nowSec = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  return startTime <= nowSec and endTime >= nowSec
end

function StoreGoodsDataClass.New(raw)
  local goodsInfo = {}
  goodsInfo.GoodsId = raw.id
  goodsInfo.ItemId = raw.item_id
  goodsInfo.ItemNum = raw.item_num
  goodsInfo.CurrencyType = raw.currency_type
  goodsInfo.CurrencyItemID = raw.currency_param
  goodsInfo.OriginalPrice = tonumber(raw.original_price) or 0
  goodsInfo.OnShelfTime = raw.on_shelf_time
  goodsInfo.TakeDownTime = raw.take_down_time
  goodsInfo.MaxItemsPerPurchase = raw.limit_count_once
  goodsInfo.LimitType = raw.limit_type
  goodsInfo.LimitParam = raw.limit_param
  goodsInfo.LimitCount = raw.limit_count
  goodsInfo.RequirementType = raw.requirement_type
  goodsInfo.RequirementParam = raw.requirement_param
  goodsInfo.DiscountPrice = tonumber(raw.discount_price) or 0
  goodsInfo.DiscountStartTime = raw.discount_start_time
  goodsInfo.DiscountEndTime = raw.discount_end_time
  goodsInfo.IsDiscount = _CalcIsDiscount(goodsInfo.DiscountStartTime, goodsInfo.DiscountEndTime)
  goodsInfo.FakeOriginalPrice = raw.fake_origin_price
  goodsInfo.RemainingCount = raw.remaining_count
  goodsInfo.RequirementMet = raw.requirement_met
  goodsInfo.SystemDisable = raw.system_disable or false
  goodsInfo.CurrencyShowType = nil
  goodsInfo.CurrencyRealPrice = nil
  goodsInfo.ChargeType = nil
  return goodsInfo
end

return StoreGoodsDataClass
