local lt_BW_InteractingCondition_Capture_PickUpEnd = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Capture_PickUpEnd:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_Capture_PickUpEnd:OnCoreTick()
end

function lt_BW_InteractingCondition_Capture_PickUpEnd:NeedTick()
  return false
end

function lt_BW_InteractingCondition_Capture_PickUpEnd:OnPickUpEnd()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_Capture_PickUpEnd:OnBreakOut()
  self:OnConditionFinish()
end

return lt_BW_InteractingCondition_Capture_PickUpEnd
