local SMC_Common_PopupQueue = {}
SMC_Common_PopupQueue.PopupQueueLevel = {
  FullScreen = 1,
  LevelA = 2,
  LevelB = 3,
  LevelC = 4
}
SMC_Common_PopupQueue.LevelCSubType = {PreciousItem = 1, NormalItem = 2}
SMC_Common_PopupQueue.LevelCInterceptResult = {
  Consumed = 1,
  PassDown = 2,
  Skip = 3
}
SMC_Common_PopupQueue.PopupQueueOrder = {
  [SMC_Common_PopupQueue.PopupQueueLevel.FullScreen] = {
    ObtainRare = 500,
    ObtainItems = 700,
    MonthCardReward = 800,
    BigMonthCardGradeUI = 900,
    SystemUnlock = 1000,
    PaymentDue = 1100
  },
  [SMC_Common_PopupQueue.PopupQueueLevel.LevelA] = {
    AdventureLevelUp = 100,
    WorldLevelUp = 200,
    TaskNormal = 500,
    POI = 600,
    RegionUnlock = 700
  },
  [SMC_Common_PopupQueue.PopupQueueLevel.LevelB] = {},
  [SMC_Common_PopupQueue.PopupQueueLevel.LevelC] = {PreciousItem = 100, NormalItem = 500}
}
SMC_Common_PopupQueue.DefaultOrder = 999
SMC_Common_PopupQueue.ConsumeTimeout = {
  [SMC_Common_PopupQueue.PopupQueueLevel.FullScreen] = 0,
  [SMC_Common_PopupQueue.PopupQueueLevel.LevelA] = 0,
  [SMC_Common_PopupQueue.PopupQueueLevel.LevelB] = 0,
  [SMC_Common_PopupQueue.PopupQueueLevel.LevelC] = 0
}
return SMC_Common_PopupQueue
