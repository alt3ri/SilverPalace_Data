local IntelGameplayProxyBase = {}

function IntelGameplayProxyBase:OnConstruct(settlement_flow, active_params)
  self._settlement_flow = settlement_flow
  self._active_params = active_params or {}
end

function IntelGameplayProxyBase:GetActiveParams()
  return self._active_params
end

function IntelGameplayProxyBase:GetSystem()
  return self._settlement_flow
end

function IntelGameplayProxyBase:GetParentSubModule()
  return self._settlement_flow.ParentSubModule
end

function IntelGameplayProxyBase:GetSubModuleConfig()
  return self._settlement_flow.ParentSubModule.SubModuleConfig
end

function IntelGameplayProxyBase:GetOtherSubModule(sub_module_name)
  if self._settlement_flow == nil then
    return nil
  end
  return self._settlement_flow:GetOtherSubModule(sub_module_name)
end

function IntelGameplayProxyBase:GetCurrentStep()
  return self._settlement_flow ~= nil and self._settlement_flow:GetCurrentStep() or nil
end

function IntelGameplayProxyBase:GetCurrentStepController()
  return self._settlement_flow ~= nil and self._settlement_flow:GetCurrentStepController() or nil
end

function IntelGameplayProxyBase:GotoNextStep()
  return self._settlement_flow ~= nil and self._settlement_flow:GotoNextStep() or false
end

function IntelGameplayProxyBase:ExitSettlementFlow()
  return self._settlement_flow ~= nil and self._settlement_flow:ExitSettlementFlow() or false
end

function IntelGameplayProxyBase:GetStep(index, previous_step)
  _SP.Logger.LogError("[IntelGameplayProxyBase:GetStep] Proxy must implement GetStep, index=%s", tostring(index))
  return nil
end

function IntelGameplayProxyBase:GetSubModules()
  return nil
end

function IntelGameplayProxyBase:IsComplete()
  return true
end

function IntelGameplayProxyBase:OnSettlementFinished()
end

return IntelGameplayProxyBase
