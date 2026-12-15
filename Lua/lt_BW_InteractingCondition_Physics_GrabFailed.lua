local lt_BW_InteractingCondition_Physics_GrabFailed = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_GrabFailed:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_Physics_GrabFailed:OnCoreTick()
end

function lt_BW_InteractingCondition_Physics_GrabFailed:NeedTick()
  return false
end

function lt_BW_InteractingCondition_Physics_GrabFailed:OnConditionActive()
end

function lt_BW_InteractingCondition_Physics_GrabFailed:OnCaptureEnd()
  self:OnConditionFinish()
end

return lt_BW_InteractingCondition_Physics_GrabFailed
