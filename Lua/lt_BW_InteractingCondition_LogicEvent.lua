local lt_BW_InteractingCondition_LogicEvent = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_LogicEvent:OnInitialize(ConditionConfig)
  self.TargetLogicEventKey = ConditionConfig.LogicEventKey
end

function lt_BW_InteractingCondition_LogicEvent:OnCoreTick()
end

function lt_BW_InteractingCondition_LogicEvent:NeedTick()
  return false
end

function lt_BW_InteractingCondition_LogicEvent:OnReceiveLogicEvent(LogicEventKey)
  if LogicEventKey == self.TargetLogicEventKey then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_LogicEvent:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_LogicEvent:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_LogicEvent
