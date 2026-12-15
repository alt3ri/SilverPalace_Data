local IntelSettlementStepControllerBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function IntelSettlementStepControllerBase:GetSettlementStep()
  return self._settlement_step
end

function IntelSettlementStepControllerBase:SetSettlementStep(settlement_step)
  local previous_step = self._settlement_step
  self._settlement_step = settlement_step
  if previous_step ~= settlement_step then
    self:OnSettlementStepChanged(settlement_step, previous_step)
  end
end

function IntelSettlementStepControllerBase:OnSettlementStepChanged(settlement_step, previous_step)
end

return IntelSettlementStepControllerBase
