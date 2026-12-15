local lt_BW_InteractingCondition_Physics_CheckState = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_CheckState:OnInitialize(ConditionConfig)
  self.CheckActive = ConditionConfig.CheckActive
end

function lt_BW_InteractingCondition_Physics_CheckState:OnCoreTick()
  if self.OwnerStateFlowItem.IsPhysicsActive == self.CheckActive then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_Physics_CheckState:OnConditionActive()
end

function lt_BW_InteractingCondition_Physics_CheckState:Execute_OpenPhysics()
end

return lt_BW_InteractingCondition_Physics_CheckState
