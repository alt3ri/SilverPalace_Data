local ChargeGoodsDataClass = {}

function ChargeGoodsDataClass.New(raw)
  local goodsInfo = {}
  goodsInfo.GoodsId = raw.id or 0
  goodsInfo.CurrencyItemID = raw.charge_id or 0
  goodsInfo.ItemId = raw.item_id or 0
  goodsInfo.BaseNum = raw.base_num or 0
  goodsInfo.DoubleBonus_Num = raw.double_bonus_num or 0
  goodsInfo.BonusNum = raw.bonus_num or 0
  goodsInfo.IsFirstCharge = raw.is_first_charge or false
  goodsInfo.SystemDisable = raw.system_disable or false
  goodsInfo.CurrencyType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency
  goodsInfo.ChargeType = nil
  goodsInfo.CurrencyShowType = nil
  goodsInfo.CurrencyRealPrice = nil
  return goodsInfo
end

return ChargeGoodsDataClass
