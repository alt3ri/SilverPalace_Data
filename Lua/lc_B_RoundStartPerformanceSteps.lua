local FlowSteps = {}

local function _CheckGameValid(dataSystem, flow)
  if not dataSystem.GameController then
    flow:OnFlowFinish("Abort")
    return false
  end
  return true
end

function FlowSteps.RS_DisableInput(dataSystem, flow, step_name, action_name)
  if not _CheckGameValid(dataSystem, flow) then
    return
  end
  dataSystem.ParentSubModule:DisableBalatroUIInput("RoundStartPerformance")
end

function FlowSteps.RS_OpenRoundStart(dataSystem, flow, step_name, action_name)
  if not _CheckGameValid(dataSystem, flow) then
    return
  end
  dataSystem._performanceMode = true
  dataSystem:OpenRoundStart()
end

function FlowSteps.RS_CloseRoundStart(dataSystem, flow, step_name, action_name)
  if not _CheckGameValid(dataSystem, flow) then
    return
  end
  dataSystem._performanceMode = false
  dataSystem:CloseRoundStart()
end

function FlowSteps.RS_DealerHoldCard(dataSystem, flow, step_name, action_name)
  if not _CheckGameValid(dataSystem, flow) then
    return
  end
  if dataSystem.LogicDriver and dataSystem.LogicDriver.Dealer_StageHoldCard then
    dataSystem.LogicDriver:Dealer_StageHoldCard()
  end
end

function FlowSteps.RS_OpenOpponentScore(dataSystem, flow, step_name, action_name)
  if not _CheckGameValid(dataSystem, flow) then
    return
  end
  dataSystem._performanceMode = false
  dataSystem:OpenOpponentScore()
  flow:OnStepFinish(step_name)
end

function FlowSteps.Build(dataSystem)
  local flow = dataSystem.ParentSubModule:BuildBusinessFlow("RoundStartPerformance")
  if not flow then
    _SP.Logger.LogError("[RoundStartPerformanceSteps] Build: BuildBusinessFlow failed")
    return nil
  end
  local AnimeCountdown = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "AnimeCountdown")
  AnimeCountdown = tonumber(AnimeCountdown) or 2
  flow:RegisterStep("DisableInput", dataSystem, FlowSteps.RS_DisableInput, 0.5)
  flow:RegisterStep("OpenRoundStart", dataSystem, FlowSteps.RS_OpenRoundStart, 1.5)
  flow:RegisterStep("CloseRoundStart", dataSystem, FlowSteps.RS_CloseRoundStart, 0.3)
  flow:RegisterStep("DealerHoldCard", dataSystem, FlowSteps.RS_DealerHoldCard, AnimeCountdown)
  flow:RegisterStep("OpenOpponentScore", dataSystem, FlowSteps.RS_OpenOpponentScore)
  flow:RegisterFinal(dataSystem.ParentSubModule, dataSystem.ParentSubModule.CommonFlowStep_EnableInput)
  return flow
end

return FlowSteps
