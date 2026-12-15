local lt_BW_InteractingCondition_AbsorbedFailed = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_AbsorbedFailed:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_AbsorbedFailed:OnCoreTick()
end

function lt_BW_InteractingCondition_AbsorbedFailed:NeedTick()
  return false
end

function lt_BW_InteractingCondition_AbsorbedFailed:OnConditionActive()
end

function lt_BW_InteractingCondition_AbsorbedFailed:OnAbsorbedFailed()
end

function lt_BW_InteractingCondition_AbsorbedFailed:OnAbsorbedIn()
end

function lt_BW_InteractingCondition_AbsorbedFailed:OnAbsorbedOut()
  self:OnConditionFinish()
end

return lt_BW_InteractingCondition_AbsorbedFailed
