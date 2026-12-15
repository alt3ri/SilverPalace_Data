local lt_BW_InteractingCondition_FocusOn = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_FocusOn:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_FocusOn:OnCoreTick()
  if self.OwnerStateFlowItem.bIsFocused == true and self.ConditionState == SubModuleConfig.ConditionState.Active then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_FocusOn:NeedTick()
  return false
end

function lt_BW_InteractingCondition_FocusOn:OnConditionActive()
  self:OnCoreTick()
end

function lt_BW_InteractingCondition_FocusOn:OnFocusedOn()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_FocusOn:OnFocusedOut()
end

function lt_BW_InteractingCondition_FocusOn:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_FocusOn:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_FocusOn
