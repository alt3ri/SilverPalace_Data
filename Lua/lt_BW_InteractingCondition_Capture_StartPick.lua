local lt_BW_InteractingCondition_Capture_StartPick = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Capture_StartPick:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_Capture_StartPick:OnCoreTick()
end

function lt_BW_InteractingCondition_Capture_StartPick:NeedTick()
  return false
end

function lt_BW_InteractingCondition_Capture_StartPick:OnPickUpStart()
end

function lt_BW_InteractingCondition_Capture_StartPick:OnUnInitialize()
end

function lt_BW_InteractingCondition_Capture_StartPick:OnBreakOut()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_Capture_StartPick:OnCaptureStartPickTimerOn()
  self:OnConditionFinish()
end

return lt_BW_InteractingCondition_Capture_StartPick
