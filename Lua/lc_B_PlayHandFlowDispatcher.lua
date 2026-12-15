local FlowDispatcher = {}

function FlowDispatcher:OnConstruct(dataSystem, flows)
  self._dataSystem = dataSystem
  self._FLOW_MAP = {
    Normal = flows.Normal,
    Win = flows.Win,
    Lose = flows.Lose,
    DirectLose = flows.DirectLose
  }
end

function FlowDispatcher:Dispatch(result, chooseCards)
  if not result or not result.success then
    return
  end
  local flow = self._FLOW_MAP[result.resultType]
  if not flow then
    _SP.Logger.LogWarn("[FlowDispatcher] unknown resultType=%s, no flow started", tostring(result.resultType))
    return
  end
  self._dataSystem._activeFlow = flow
  flow:Execute(chooseCards)
end

function FlowDispatcher:GetActiveFlow()
  return self._dataSystem._activeFlow
end

return FlowDispatcher
