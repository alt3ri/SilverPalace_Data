local lt_BW_InteractingCondition_StartAbsorbed = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_StartAbsorbed:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_StartAbsorbed:OnCoreTick()
end

function lt_BW_InteractingCondition_StartAbsorbed:NeedTick()
  return false
end

function lt_BW_InteractingCondition_StartAbsorbed:OnConditionActive()
end

function lt_BW_InteractingCondition_StartAbsorbed:OnAbsorbedStart()
end

function lt_BW_InteractingCondition_StartAbsorbed:OnAbsorbedIn()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_StartAbsorbed:OnAbsorbedOut()
end

return lt_BW_InteractingCondition_StartAbsorbed
