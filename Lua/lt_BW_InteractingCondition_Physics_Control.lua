local lt_BW_InteractingCondition_Physics_Control = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_Control:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_Physics_Control:OnCoreTick()
end

function lt_BW_InteractingCondition_Physics_Control:NeedTick()
  return false
end

function lt_BW_InteractingCondition_Physics_Control:OnConditionActive()
  self:SetCanControl(true)
end

function lt_BW_InteractingCondition_Physics_Control:OnConditionFinish()
  self:SetCanControl(false)
  local ConditionState = self.ParentSubModule.SubModuleConfig.ConditionState
  self.ConditionState = ConditionState.Finish
end

function lt_BW_InteractingCondition_Physics_Control:SetCanControl(bCanControl)
  if self.OwnerStateFlowItem == nil then
    return
  end
  if nil == self.InteractingActor then
    return
  end
  self.InteractingActor:SetCanControl(bCanControl)
end

function lt_BW_InteractingCondition_Physics_Control:OnCaptureTick()
  if self.OwnerStateFlowItem == nil then
    return false
  end
  if self.OwnerStateFlowItem.IsPhysicsActive == true then
    self:OnConditionFinish()
    return true
  end
  self.OwnerStateFlowItem:ActivePhysics()
  if self.OwnerStateFlowItem.IsPhysicsActive == true then
    self:OnConditionFinish()
    return true
  end
  return false
end

return lt_BW_InteractingCondition_Physics_Control
