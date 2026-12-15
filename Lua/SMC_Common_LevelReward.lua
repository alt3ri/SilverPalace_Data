local SMC_Common_LevelReward = {}
local ProtoLevelRewardState = _SP.MsgEnum.EnmPlayerLevelRewardState
SMC_Common_LevelReward.LevelRewardState = {
  None = ProtoLevelRewardState.ENM_PLAYER_LEVEL_REWARD_STATE_NONE,
  NotReached = ProtoLevelRewardState.ENM_PLAYER_LEVEL_REWARD_STATE_NOT_REACHED,
  Claimable = ProtoLevelRewardState.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMABLE,
  Claimed = ProtoLevelRewardState.ENM_PLAYER_LEVEL_REWARD_STATE_CLAIMED
}
SMC_Common_LevelReward.LevelRewardStateTextMap = {
  [SMC_Common_LevelReward.LevelRewardState.None] = "None",
  [SMC_Common_LevelReward.LevelRewardState.NotReached] = "NotReached",
  [SMC_Common_LevelReward.LevelRewardState.Claimable] = "Claimable",
  [SMC_Common_LevelReward.LevelRewardState.Claimed] = "Claimed"
}
SMC_Common_LevelReward.LevelRewardDataClassPath = "Module/CommonSubModule/SubModule_LevelReward/ModuleSystem/Data/lt_CSM_LR_LevelReward_Data"
SMC_Common_LevelReward.ServerErrorTextTable = {
  [_SP.MsgEnum.EnmTextCode.ENM_TEXT_PLAYER_LEVEL_REWARD_NO_CLAIMABLE] = false
}
return SMC_Common_LevelReward
