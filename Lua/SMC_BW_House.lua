local SMC_BW_House = {}
SMC_BW_House.HouseV2ClassPath = "Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/lt_BW_H_HouseV2"
SMC_BW_House.DropRefreshIntervalTime = 1.0
SMC_BW_House.HouseEvent = {
  CanBuy = 3,
  CanLevelUp = 1,
  CanOpening = 2
}
SMC_BW_House.DefaultZoneID = 1
SMC_BW_House.DefaultBlendTime = 1
SMC_BW_House.DefaultDuration = 1
SMC_BW_House.PropertyNameText = {
  [1] = 1920100246,
  [2] = 1920100247,
  [3] = 1920100248
}
SMC_BW_House.ZoneIDWeightStrength = 2
SMC_BW_House.NearZero = 1.0E-6
SMC_BW_House.CameraStreamingRadius = 20000
SMC_BW_House.PlayerStreamingRadius = 10000
SMC_BW_House.EnterBlendTime = 0
SMC_BW_House.EnterDuration = 1
SMC_BW_House.EnterTransitionID = 2
SMC_BW_House.DefaultHousePriceMoneyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
SMC_BW_House.HouseUpgradeMoneyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
SMC_BW_House.HousePriceMoneyTypeToRichImgID = {
  [_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins] = "Currency_RealtySystem",
  [_SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond] = "Currency_RMBDiamond",
  [_SP.DataManager.DataEnumTypeConfig.MoneyType.ThoughtFrags] = "Currency_ThoughtFrags",
  [_SP.DataManager.DataEnumTypeConfig.MoneyType.ThoughtSand] = "Currency_ThoughtSand",
  [_SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin] = "Currency_21100008"
}
SMC_BW_House.DefaultHousePriceRichImgID = "Currency_RealtySystem"
SMC_BW_House.CurrencyBarItemList = {
  {
    MoneyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins,
    bShowAdd = false
  },
  {
    MoneyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin,
    bShowAdd = false
  }
}

function SMC_BW_House.GetHousePriceMoneyType(PriceMoneyType)
  PriceMoneyType = tonumber(PriceMoneyType)
  if not PriceMoneyType or PriceMoneyType <= 0 then
    return SMC_BW_House.DefaultHousePriceMoneyType
  end
  return PriceMoneyType
end

function SMC_BW_House.GetHouseUpgradeMoneyType()
  return SMC_BW_House.HouseUpgradeMoneyType
end

function SMC_BW_House.GetHousePriceRichImgID(PriceMoneyType)
  local RichImgID = SMC_BW_House.HousePriceMoneyTypeToRichImgID[PriceMoneyType]
  if not RichImgID then
    return SMC_BW_House.DefaultHousePriceRichImgID
  end
  return RichImgID
end

SMC_BW_House.HouseTypeToMapNotOwnedID = {
  [_SP.CommonEnumType.EnmHouseType.LandMark] = 65,
  [_SP.CommonEnumType.EnmHouseType.Central] = 41,
  [_SP.CommonEnumType.EnmHouseType.Surround] = 44,
  [_SP.CommonEnumType.EnmHouseType.Intel] = 67,
  [_SP.CommonEnumType.EnmHouseType.Interior] = 137
}
SMC_BW_House.HouseTypeToMapOwnedID = {
  [_SP.CommonEnumType.EnmHouseType.LandMark] = 66,
  [_SP.CommonEnumType.EnmHouseType.Central] = 43,
  [_SP.CommonEnumType.EnmHouseType.Surround] = 45,
  [_SP.CommonEnumType.EnmHouseType.Intel] = 68,
  [_SP.CommonEnumType.EnmHouseType.Interior] = 138
}
SMC_BW_House.PrimaryHouseTypeSet = {
  [_SP.CommonEnumType.EnmHouseType.Central] = true,
  [_SP.CommonEnumType.EnmHouseType.LandMark] = true,
  [_SP.CommonEnumType.EnmHouseType.Intel] = true,
  [_SP.CommonEnumType.EnmHouseType.Interior] = true
}
SMC_BW_House.IntelHouseTypeSet = {
  [_SP.CommonEnumType.EnmHouseType.Intel] = true
}
SMC_BW_House.LandMarkHouseTypeSet = {
  [_SP.CommonEnumType.EnmHouseType.LandMark] = true
}
SMC_BW_House.InteriorHouseTypeSet = {
  [_SP.CommonEnumType.EnmHouseType.Interior] = true
}
SMC_BW_House.TempHouseTypePresentationAlias = {
  [_SP.CommonEnumType.EnmHouseType.Interior] = _SP.CommonEnumType.EnmHouseType.LandMark
}
SMC_BW_House.HouseIntelTypeNameTrans = {
  [_SP.DataManager.DataEnumTypeConfig.IntelBuildType.Social] = 1890000032,
  [_SP.DataManager.DataEnumTypeConfig.IntelBuildType.Trade] = 1890000033,
  [_SP.DataManager.DataEnumTypeConfig.IntelBuildType.Authority] = 1890000034,
  [_SP.DataManager.DataEnumTypeConfig.IntelBuildType.Media] = 1890000035
}
SMC_BW_House.CameraZoneToHouseAudioID = 14619
SMC_BW_House.CameraHouseToZoneAudioID = 14620
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
SMC_BW_House.ClientValidationText = {
  HouseAlreadyUnlocked = 1920100207,
  NoIncome = 1920100202,
  HouseNotOpen = 1920100206,
  HouseLevelMax = 1920100215,
  TargetGroupNotFinished = 1920100217,
  ShopCurrencyNotEnough = 1920100220,
  ShopGoodsNotExist = 1920100221,
  ShopGoodsBuyCntNotEnough = 1920100222,
  IncomeClaimCD = 1920100219,
  IncomeClaimCDState = 1920100085,
  GradeExpNotEnough = 1920100233,
  GradeMaxLevel = 1920100234,
  HouseLevelUpMoneyNotEnough = 1920100235,
  GradeNotEnough = 1920100252,
  NoDispatchReward = 1920100243,
  NoDispatchSnapshot = 1920100244,
  HouseBuyAttributeNotEnough = 1920100165,
  HouseBuyCurrencyNotEnough = 1920100166,
  HouseSystemLocked = 1000012137
}
SMC_BW_House.ServerErrorTextTable = {
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_NOT_UNLOCK] = 1920100198,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_ALREADY_OWN] = 1920100199,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_NOT_EXIST] = 1920100200,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_NOT_ENOUGH_CURRENCY] = 1920100201,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_NO_INCOME] = 1920100202,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_CENTRAL_HOUSE_NOT_OPEN] = 1920100203,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_ALREADY_OPEN] = 1920100204,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_NOT_BUY] = 1920100236,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_SURROUND_CANNOT_UPGRADE] = 1920100205,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_NOT_OPEN] = 1920100206,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_ALREADY_UNLOCKED] = 1920100207,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_CANNOT_UNLOCK_BY_RANGE] = 1920100208,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_CANNOT_UNLOCK_RANGE_OUT] = 1920100209,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_ATTR_NOT_ENOUGH] = 1920100237,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_CHARACTER_ALREADY_DISPATCHED] = 1920100210,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_CHARACTER_IDENTITY_INVALID] = 1920100211,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_CHARACTER_ELEMENT_INVALID] = 1920100212,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_NO_DISPATCH_CHAR] = 1920100213,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_DISPATCH_BUILDING_LIMIT] = 1920100251,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_LEVEL_MAX] = 1920100215,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_INVALID_CHARUID] = 1920100216,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_TARGET_GROUP_NOT_FINISHED] = 1920100217,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_TARGET_GROUP_ALREADY_CLAIMED] = 1920100218,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_INCOME_CD] = 1920100219,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_SHOP_CURRENCY_NOT_ENOUGH] = 1920100220,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_SHOP_GOODS_NOT_EXIST] = 1920100221,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_SHOP_GOODS_BUY_CNT_NOT_ENOUGH] = 1920100222,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_CANT_DISPATCH] = 1920100223,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_DISPATCH_CHAR_CANT_CLAIM] = 1920100224,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_BATCH_DISPATCH_EMPTY] = 1920100242,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_SHOP_GOODS_ALREADY_BOUGHT] = 1920100249,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_SYS_LEVEL_NOT_ENOUGH] = 1920100252
}
return SMC_BW_House
