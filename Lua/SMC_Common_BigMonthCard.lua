local SMC_Common_BigMonthCard = {}
SMC_Common_BigMonthCard.FakeNetWorkEnable = false
SMC_Common_BigMonthCard.LevelRatioConst = 10000
SMC_Common_BigMonthCard.MaxLevelConst = 1000
SMC_Common_BigMonthCard.BigMonthCardLevelTable = {
  _SP.DataManager.DBConfig.TableType.P_BigMonthCardLevelTable_1,
  _SP.DataManager.DBConfig.TableType.P_BigMonthCardLevelTable_2,
  _SP.DataManager.DBConfig.TableType.P_BigMonthCardLevelTable_3
}
SMC_Common_BigMonthCard.BigMonthCardEventTable = {
  _SP.DataManager.DBConfig.TableType.P_BigMonthCardEventTable_1,
  _SP.DataManager.DBConfig.TableType.P_BigMonthCardEventTable_2,
  _SP.DataManager.DBConfig.TableType.P_BigMonthCardEventTable_3
}
SMC_Common_BigMonthCard.GameConstantsConfig = {
  BuyLevelItemID = "BuyLevelItemID",
  BuyLevelItemCount = "BuyLevelItemCount",
  WeeklyEventExpLimit = "WeeklyEventExpLimit",
  CirclePeriod = "CirclePeriod"
}
SMC_Common_BigMonthCard.BigMonthCardItemUseToastID = {
  HighSuccess = 1010700264,
  LowSuccess = 1010700263,
  Fail = 1010700265
}
SMC_Common_BigMonthCard.EnmBigMonthCardGrade = {
  ENM_BIG_MONTH_CARD_GRADE_NONE = 0,
  ENM_BIG_MONTH_CARD_GRADE_PAID = 1,
  ENM_BIG_MONTH_CARD_GRADE_PRIME = 2
}
SMC_Common_BigMonthCard.EnmBigMonthCardEventStatus = {
  ENM_BIG_MONTH_CARD_EVENT_NONE = 0,
  ENM_BIG_MONTH_CARD_EVENT_CLAIM = 1,
  ENM_BIG_MONTH_CARD_EVENT_PROGRESS = 2,
  ENM_BIG_MONTH_CARD_EVENT_FINISH = 3
}
return SMC_Common_BigMonthCard
