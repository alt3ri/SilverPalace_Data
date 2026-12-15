local FlowSteps = {}

local function _GetRunController(dataSystem)
  local viewModel = dataSystem.ParentSubModule and dataSystem.ParentSubModule.ViewModel
  if not viewModel then
    return nil
  end
  return viewModel:GetWidgetLuaObject("UMG_Balatro_Run")
end

function FlowSteps.PlayHandUI(dataSystem, flow, step_name, action_name, ChooseCards)
  local controller = _GetRunController(dataSystem)
  if not controller or not controller.bIsShow then
    flow:OnFlowFinish()
    return
  end
  controller:PlayCardsUI(ChooseCards, function()
    flow:OnStepFinish("PlayHandUI")
  end)
end

function FlowSteps.PlayScoreAnimating(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  if not result then
    flow:OnStepFinish("ScoreAnim")
    return
  end
  local calcuSteps = result.scoreData and result.scoreData.calcuSteps
  if not calcuSteps or 0 == #calcuSteps or not dataSystem.ScoreAnimDirector then
    flow:OnStepFinish("ScoreAnim")
    return
  end
  dataSystem.ScoreAnimDirector:Play(calcuSteps, dataSystem, function()
    local pendingCards = dataSystem._pendingHandCardsAfterScore
    dataSystem._pendingHandCardsAfterScore = nil
    local controller = _GetRunController(dataSystem)
    if controller and controller.StopAllCalculationLevelAnims then
      controller:StopAllCalculationLevelAnims()
    end
    flow:OnStepFinish("ScoreAnim")
  end)
end

function FlowSteps.DiscardPlayedCards(dataSystem, flow, step_name, action_name, ...)
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow then
    controller:DiscardPlayedCards()
  end
end

function FlowSteps.CleanUpScoredList(dataSystem, flow, step_name, action_name, ...)
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow then
    controller:CleanUpScoredList()
  end
  flow:OnStepFinish("CleanUpScoredList")
end

function FlowSteps.PlayScoreAnimation(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  if not result then
    flow:OnStepFinish("PlayScoreAnimation")
    return
  end
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow and controller.PlayScoreAnimation then
    controller:PlayScoreAnimation(function()
      flow:OnStepFinish("PlayScoreAnimation")
    end)
  else
    flow:OnStepFinish("PlayScoreAnimation")
  end
end

function FlowSteps.OnShowCalculation(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  if not result then
    flow:OnStepFinish("ShowCalculation")
    return
  end
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow then
    controller:OnShowScore(result.scoreData)
    controller:OnShowHandsRemaining(result.handsRemaining)
  end
  flow:OnStepFinish("ShowCalculation")
end

function FlowSteps.OnShowHandsAfterPlay(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow and result then
    controller:OnShowHandCards(result.handCards)
  end
  flow:OnStepFinish("ShowHandRefresh")
end

function FlowSteps.CleanupTable(dataSystem, flow, step_name, action_name, ...)
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow and controller.PlayCleanupTableAnim then
    controller:PlayCleanupTableAnim(function()
      flow:OnStepFinish("CleanupTable")
    end)
  else
    flow:OnStepFinish("CleanupTable")
  end
end

function FlowSteps.DoCalcBlindReward(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  local controller = _GetRunController(dataSystem)
  if not (result and result.roundResult) or not dataSystem.GameController then
    dataSystem._pendingGoldDelta = 0
    dataSystem._pendingBlindRewardEvents = {}
    flow:OnStepFinish("CalcBlindReward")
    return
  end
  local SMC = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro")
  local events = {}
  local gm = dataSystem.GameController.GameManager
  local handleId
  if gm and gm.LiveEventBus then
    handleId = gm.LiveEventBus:Subscribe(dataSystem, function(event)
      if event and event.Type == SMC.LiveEventType.MoneyChanged then
        table.insert(events, event)
      end
    end)
  end
  local goldDelta = dataSystem.GameController:CalcBlindReward(result.roundResult.isWin) or 0
  if handleId and gm and gm.LiveEventBus then
    gm.LiveEventBus:Unsubscribe(handleId)
  end
  dataSystem._pendingGoldDelta = goldDelta
  dataSystem._pendingBlindRewardEvents = events
  if controller and controller.bIsShow and controller.PlayBlindRewardAnim then
    controller:PlayBlindRewardAnim(goldDelta, function()
      flow:OnStepFinish("CalcBlindReward")
    end)
  else
    flow:OnStepFinish("CalcBlindReward")
  end
end

function FlowSteps.DoBlindEnd(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  if not (result and result.roundResult) or not dataSystem.LogicDriver then
    flow:OnStepFinish("BlindEnd")
    return
  end
  local score = result.roundResult and result.roundResult.totalScore or 0
  dataSystem.LogicDriver:Req_BalatroBlindEnd(result.roundResult.isWin, dataSystem._pendingGoldDelta or 0, nil, score)
end

function FlowSteps.DoEndRound(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  if not (result and result.roundResult) or not dataSystem.GameController then
    dataSystem._pendingEndRoundResult = {
      ok = false,
      shopID = 0,
      events = {}
    }
    flow:OnStepFinish("DoEndRound")
    return
  end
  dataSystem._pendingEndRoundResult = dataSystem.GameController:EndRound(math.floor(result.roundResult.totalScore))
  flow:OnStepFinish("DoEndRound")
end

function FlowSteps.JokerEndRoundEffects(dataSystem, flow, step_name, action_name, ...)
  local endRoundResult = dataSystem._pendingEndRoundResult
  local events = endRoundResult and endRoundResult.events or {}
  if not dataSystem.BlindEndAnimDirector or 0 == #events then
    flow:OnStepFinish("JokerEndRoundEffects")
    return
  end
  dataSystem.BlindEndAnimDirector:Play(events, dataSystem, function()
    flow:OnStepFinish("JokerEndRoundEffects")
  end)
end

function FlowSteps.GoldCardSettlement(dataSystem, flow, step_name, action_name, ...)
  local events = dataSystem._pendingBlindRewardEvents or {}
  dataSystem._pendingBlindRewardEvents = nil
  if not dataSystem.BlindEndAnimDirector or 0 == #events then
    flow:OnStepFinish("GoldCardSettlement")
    return
  end
  dataSystem.BlindEndAnimDirector:Play(events, dataSystem, function()
    flow:OnStepFinish("GoldCardSettlement")
  end)
end

function FlowSteps.OnRestartActorAnimTimer(dataSystem, flow, step_name, action_name, ...)
  local controller = _GetRunController(dataSystem)
  if not controller or not controller.bIsShow then
    flow:OnStepFinish("RestartActorAnimTimer")
    return
  end
  controller:StartActorAnimTimer()
  flow:OnStepFinish("RestartActorAnimTimer")
end

function FlowSteps.OnCardFlyOut(dataSystem, flow, step_name, action_name, ...)
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow then
    controller:OnCardFlyOut(flow, step_name)
  end
end

function FlowSteps.OnResetDeck(dataSystem, flow, step_name, action_name, ...)
  local controller = _GetRunController(dataSystem)
  if controller and controller.bIsShow then
    controller:OnPlayResetDeck(flow, step_name)
  end
end

function FlowSteps.OnCloseRunWidget(dataSystem, flow, step_name, action_name, ...)
  dataSystem:_CloseRunWidget()
  flow:OnStepFinish("CloseRunWidget")
end

function FlowSteps.OnActorAnimWin(dataSystem, flow, step_name, action_name, ...)
  if not dataSystem.LogicDriver then
    flow:OnStepFinish("OnActorAnimWin")
    return
  end
  dataSystem.LogicDriver:Dealer_StageWinCard()
end

function FlowSteps.OnActorAnimLose(dataSystem, flow, step_name, action_name, ...)
  if not dataSystem.LogicDriver then
    flow:OnStepFinish("ActorAnimLose")
    return
  end
  dataSystem.LogicDriver:Dealer_StageDefeatCard()
end

function FlowSteps.DispatchPostBlindEnd(dataSystem, flow, step_name, action_name, ...)
  local result = dataSystem._pendingPlayResult
  if result and result.roundResult then
    dataSystem._LastRoundIsWin = result.roundResult.isWin and true or false
    dataSystem.RoundResultCache = result.roundResult
  end
  dataSystem:DispatchPostBlindEnd(flow)
end

return FlowSteps
