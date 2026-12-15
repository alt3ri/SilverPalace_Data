local lt_BW_InteractingCondition_AlwaysTrue = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_AlwaysTrue:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_AlwaysTrue:OnCoreTick()
end

function lt_BW_InteractingCondition_AlwaysTrue:NeedTick()
  return false
end

function lt_BW_InteractingCondition_AlwaysTrue:OnConditionActive()
  self:OnConditionFinish()
end

return lt_BW_InteractingCondition_AlwaysTrue
