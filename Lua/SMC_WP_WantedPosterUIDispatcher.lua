local SMC_WP_WantedPosterUIDispatcher = {}
SMC_WP_WantedPosterUIDispatcher.ESettlementType = {
  None = 1,
  Battle = 2,
  Adventure = 3,
  ChooseReward = 4
}
SMC_WP_WantedPosterUIDispatcher.EEventType_New = {
  RandomReward_Bless = 1,
  RandomReward_Relic = 2,
  RandomReward_Gem = 3,
  RewardTip_Bless = 4,
  RewardTip_Relic = 5,
  RewardTip_RelicNegative = 6,
  RewardTip_Gem = 7,
  GemEvolution = 8,
  GemMerge = 9
}
SMC_WP_WantedPosterUIDispatcher.EventTypeInBackgroundModuleMap = {
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RandomReward_Bless] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RandomReward_Relic] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RandomReward_Gem] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_Bless] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_Relic] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_RelicNegative] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_Gem] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.GemEvolution] = true,
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.GemMerge] = true
}
SMC_WP_WantedPosterUIDispatcher.EventTypeFunctionName = {
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RandomReward_Bless] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RandomReward_Relic] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RandomReward_Gem] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_Bless] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_Relic] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_RelicNegative] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.RewardTip_Gem] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.GemEvolution] = "DoEvent_AddEventToBackgroundModule",
  [SMC_WP_WantedPosterUIDispatcher.EEventType_New.GemMerge] = "DoEvent_AddEventToBackgroundModule"
}
return SMC_WP_WantedPosterUIDispatcher
