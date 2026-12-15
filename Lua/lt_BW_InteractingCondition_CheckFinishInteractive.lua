local lt_BW_InteractingCondition_CheckFinishInteractive = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_CheckFinishInteractive:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_CheckFinishInteractive:OnCoreTick()
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if FunctionalNPCModule and not FunctionalNPCModule:InInteractive() then
    self:OnConditionFinish()
  end
end

return lt_BW_InteractingCondition_CheckFinishInteractive
