local lt_BW_InteractingCondition_Capture_PickUp = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Capture_PickUp:OnInitialize(ConditionConfig)
  self.InterpSpeed = SubModuleConfig.CaptureLerpInterpSpeed
  self.Stiffness = SubModuleConfig.CaptureLerpStiffness
  self.CriticalDamping = SubModuleConfig.CaptureLerpCriticalDamping
  self.TargetVelocityAmount = SubModuleConfig.CaptureLerpTargetVelocityAmount
end

function lt_BW_InteractingCondition_Capture_PickUp:OnCoreTick()
  if self.InteractingActor.bStartMoving == false then
    self:OnPickUpFinish()
  end
end

function lt_BW_InteractingCondition_Capture_PickUp:OnConditionActive()
end

function lt_BW_InteractingCondition_Capture_PickUp:OnConditionDeActive()
end

function lt_BW_InteractingCondition_Capture_PickUp:OnPickUpStart(TargetPosition)
  self.InteractingActor:StartUpLerpActorPositionBySpringInterp(TargetPosition, self.InterpSpeed, self.Stiffness, self.CriticalDamping, 1, self.TargetVelocityAmount, true, 50, 50)
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_Capture_PickUp:OnPickUpFinish()
end

function lt_BW_InteractingCondition_Capture_PickUp:OnBreakOut()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_Capture_PickUp:OnUnInitialize()
end

return lt_BW_InteractingCondition_Capture_PickUp
