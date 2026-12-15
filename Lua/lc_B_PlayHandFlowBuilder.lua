local FlowSteps = require("Module/CommonSubModule/SubModule_Balatro/Flows/lc_B_PlayHandFlowSteps")
local FlowBuilder = {}

local function _RegisterPreScoreSteps(flow, dataSystem)
  flow:RegisterStep("DisableInput", dataSystem.ParentSubModule, dataSystem.ParentSubModule.CommonFlowStep_DisableInput)
  flow:RegisterStep("PlayHandUI", dataSystem, FlowSteps.PlayHandUI, 5)
  flow:RegisterStep("ScoreAnim", dataSystem, FlowSteps.PlayScoreAnimating)
  flow:RegisterStep("PlayScoreAnimation", dataSystem, FlowSteps.PlayScoreAnimation, 3)
  flow:RegisterStep("ShowCalculation", dataSystem, FlowSteps.OnShowCalculation)
  flow:RegisterStep("DiscardPlayedCards", dataSystem, FlowSteps.DiscardPlayedCards, 1)
  flow:RegisterStep("CleanUpScoredList", dataSystem, FlowSteps.CleanUpScoredList)
end

function FlowBuilder.BuildPlayHandFlow_Normal(dataSystem)
  local flow = dataSystem.ParentSubModule:BuildBusinessFlow("PlayHandFlow_Normal")
  if not flow then
    _SP.Logger.LogError("[FlowBuilder] BuildPlayHandFlow_Normal: BuildBusinessFlow failed")
    return nil
  end
  _RegisterPreScoreSteps(flow, dataSystem)
  flow:RegisterStep("ShowHandRefresh", dataSystem, FlowSteps.OnShowHandsAfterPlay)
  flow:RegisterStep("RestartActorAnimTimer", dataSystem, FlowSteps.OnRestartActorAnimTimer)
  flow:RegisterFinal(dataSystem.ParentSubModule, dataSystem.ParentSubModule.CommonFlowStep_EnableInput)
  return flow
end

function FlowBuilder.BuildPlayHandFlow_Win(dataSystem)
  local flow = dataSystem.ParentSubModule:BuildBusinessFlow("PlayHandFlow_Win")
  if not flow then
    _SP.Logger.LogError("[FlowBuilder] BuildPlayHandFlow_Win: BuildBusinessFlow failed")
    return nil
  end
  local AnimeCountdown = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "WinCardTime")
  AnimeCountdown = tonumber(AnimeCountdown) or 3
  _RegisterPreScoreSteps(flow, dataSystem)
  flow:RegisterStep("CleanupTable", dataSystem, FlowSteps.CleanupTable)
  flow:RegisterStep("DoEndRound", dataSystem, FlowSteps.DoEndRound)
  flow:RegisterStep("JokerEndRoundEffects", dataSystem, FlowSteps.JokerEndRoundEffects)
  flow:RegisterStep("CalcBlindReward", dataSystem, FlowSteps.DoCalcBlindReward)
  flow:RegisterStep("GoldCardSettlement", dataSystem, FlowSteps.GoldCardSettlement)
  flow:RegisterStep("BlindEnd", dataSystem, FlowSteps.DoBlindEnd)
  flow:RegisterStep("CardFlyOut", dataSystem, FlowSteps.OnCardFlyOut)
  flow:RegisterStep("ResetDeck", dataSystem, FlowSteps.OnResetDeck, 0.7)
  flow:RegisterStep("CloseRunWidget", dataSystem, FlowSteps.OnCloseRunWidget)
  flow:RegisterStep("ActorAnimWin", dataSystem, FlowSteps.OnActorAnimWin, AnimeCountdown)
  flow:RegisterStep("DispatchPostBlindEnd", dataSystem, FlowSteps.DispatchPostBlindEnd)
  flow:RegisterFinal(dataSystem.ParentSubModule, dataSystem.ParentSubModule.CommonFlowStep_EnableInput)
  return flow
end

function FlowBuilder.BuildPlayHandFlow_Lose(dataSystem)
  local flow = dataSystem.ParentSubModule:BuildBusinessFlow("PlayHandFlow_Lose")
  if not flow then
    _SP.Logger.LogError("[FlowBuilder] BuildPlayHandFlow_Lose: BuildBusinessFlow failed")
    return nil
  end
  local AnimeCountdown = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "DefeatCardTime")
  AnimeCountdown = tonumber(AnimeCountdown) or 4
  _RegisterPreScoreSteps(flow, dataSystem)
  flow:RegisterStep("CleanupTable", dataSystem, FlowSteps.CleanupTable)
  flow:RegisterStep("CalcBlindReward", dataSystem, FlowSteps.DoCalcBlindReward)
  flow:RegisterStep("BlindEnd", dataSystem, FlowSteps.DoBlindEnd)
  flow:RegisterStep("CloseRunWidget", dataSystem, FlowSteps.OnCloseRunWidget)
  flow:RegisterStep("ActorAnimLose", dataSystem, FlowSteps.OnActorAnimLose, AnimeCountdown)
  flow:RegisterStep("DispatchPostBlindEnd", dataSystem, FlowSteps.DispatchPostBlindEnd)
  flow:RegisterFinal(dataSystem.ParentSubModule, dataSystem.ParentSubModule.CommonFlowStep_EnableInput)
  return flow
end

function FlowBuilder.BuildPlayHandFlow_DirectLose(dataSystem)
  local flow = dataSystem.ParentSubModule:BuildBusinessFlow("PlayHandFlow_DirectLose")
  if not flow then
    _SP.Logger.LogError("[FlowBuilder] BuildPlayHandFlow_DirectLose: BuildBusinessFlow failed")
    return nil
  end
  local AnimeCountdown = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "DefeatCardTime")
  AnimeCountdown = tonumber(AnimeCountdown) or 4
  flow:RegisterStep("DisableInput", dataSystem.ParentSubModule, dataSystem.ParentSubModule.CommonFlowStep_DisableInput)
  flow:RegisterStep("CleanUpScoredList", dataSystem, FlowSteps.CleanUpScoredList)
  flow:RegisterStep("CleanupTable", dataSystem, FlowSteps.CleanupTable)
  flow:RegisterStep("CalcBlindReward", dataSystem, FlowSteps.DoCalcBlindReward)
  flow:RegisterStep("BlindEnd", dataSystem, FlowSteps.DoBlindEnd)
  flow:RegisterStep("CloseRunWidget", dataSystem, FlowSteps.OnCloseRunWidget)
  flow:RegisterStep("ActorAnimLose", dataSystem, FlowSteps.OnActorAnimLose, AnimeCountdown)
  flow:RegisterStep("DispatchPostBlindEnd", dataSystem, FlowSteps.DispatchPostBlindEnd)
  flow:RegisterFinal(dataSystem.ParentSubModule, dataSystem.ParentSubModule.CommonFlowStep_EnableInput)
  return flow
end

function FlowBuilder.BuildAll(dataSystem)
  return {
    Normal = FlowBuilder.BuildPlayHandFlow_Normal(dataSystem),
    Win = FlowBuilder.BuildPlayHandFlow_Win(dataSystem),
    Lose = FlowBuilder.BuildPlayHandFlow_Lose(dataSystem),
    DirectLose = FlowBuilder.BuildPlayHandFlow_DirectLose(dataSystem)
  }
end

return FlowBuilder
