local lt_BW_InteractingCondition_Physics_CancelAiming = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_CancelAiming:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_Physics_CancelAiming:OnCoreTick()
end

function lt_BW_InteractingCondition_Physics_CancelAiming:NeedTick()
  return false
end

function lt_BW_InteractingCondition_Physics_CancelAiming:OnConditionActive()
end

return lt_BW_InteractingCondition_Physics_CancelAiming
