local lt_Common_Shop_ShopTypeInterface = {}

function lt_Common_Shop_ShopTypeInterface:OnConstruct()
end

function lt_Common_Shop_ShopTypeInterface:InitShopData(ShopTableRow, MetaObj)
  _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeInterface:InitShopData Need to be override")
end

function lt_Common_Shop_ShopTypeInterface:UpdateCommodityServerData(CommodityInfo)
  _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeInterface:UpdateCommodityServerData Need to be override")
end

function lt_Common_Shop_ShopTypeInterface:GetPeriodRefreshTimeStamp(LimitType)
  if LimitType == _SP.DataManager.DataEnumTypeConfig.PeriodType.Daily then
    return _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
  elseif LimitType == _SP.DataManager.DataEnumTypeConfig.PeriodType.Weekly then
    return _SP.GameTimeClockSystem:GetWeekRefreshTimestamp()
  elseif LimitType == _SP.DataManager.DataEnumTypeConfig.PeriodType.Monthly then
    return _SP.GameTimeClockSystem:GetMonthRefreshTimestamp()
  end
  return nil
end

function lt_Common_Shop_ShopTypeInterface:_FillPeriodRefreshEndTime(CommodityInfoMap)
  local PeriodRefreshTimeStampMap = {}
  for _, CommodityInfo in pairs(CommodityInfoMap) do
    local LimitType = CommodityInfo.LimitType
    if not CommodityInfo.EndTime and LimitType then
      local RefreshTimeStamp = PeriodRefreshTimeStampMap[LimitType]
      if nil == RefreshTimeStamp then
        RefreshTimeStamp = self:GetPeriodRefreshTimeStamp(LimitType) or false
        PeriodRefreshTimeStampMap[LimitType] = RefreshTimeStamp
      end
      if RefreshTimeStamp then
        CommodityInfo.EndTime = RefreshTimeStamp
      end
    end
  end
end

return lt_Common_Shop_ShopTypeInterface
