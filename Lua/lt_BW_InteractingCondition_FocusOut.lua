local lt_BW_InteractingCondition_FocusOut = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_FocusOut:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_FocusOut:OnCoreTick()
  if self.OwnerStateFlowItem.bIsFocused == false and self.ConditionState == SubModuleConfig.ConditionState.Active then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_FocusOut:NeedTick()
  return false
end

function lt_BW_InteractingCondition_FocusOut:OnConditionActive()
  self:OnCoreTick()
end

function lt_BW_InteractingCondition_FocusOut:OnFocusedOn()
end

function lt_BW_InteractingCondition_FocusOut:OnFocusedOut()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_FocusOut:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_FocusOut:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_FocusOut
