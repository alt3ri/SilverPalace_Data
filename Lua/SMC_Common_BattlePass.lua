local SMC_Common_BattlePass = {}
local RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
SMC_Common_BattlePass.BattlePassID = 1001
SMC_Common_BattlePass.BattlePassIDs = {1001, 1002}
SMC_Common_BattlePass.RedDotForwardRules = {
  [1002] = {
    SourceConfigType = RedDotConfigType.WantedPoster_BattleReward,
    DestConfigType = RedDotConfigType.IntelCenter_GameplayEntry_Reward,
    DestDynamicId = SystemFunctionType.Balatro,
    bDisableSource = true
  }
}
return SMC_Common_BattlePass
