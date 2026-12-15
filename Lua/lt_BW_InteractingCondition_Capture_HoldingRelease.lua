local lt_BW_InteractingCondition_Capture_HoldingRelease = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Capture_HoldingRelease:OnInitialize(ConditionConfig)
  self.bIsHolding = false
  self.InterpSpeed = SubModuleConfig.CaptureLerpInterpSpeed
  self.Stiffness = SubModuleConfig.CaptureLerpStiffness
  self.CriticalDamping = SubModuleConfig.CaptureLerpCriticalDamping
  self.TargetVelocityAmount = SubModuleConfig.CaptureLerpTargetVelocityAmount
end

function lt_BW_InteractingCondition_Capture_HoldingRelease:OnCoreTick()
  if self.bIsHolding == true and self.TargetPosition ~= nil then
    self.InteractingActor:StartLerpActorPositionBySpringInterp(self.TargetPosition, self.InterpSpeed, self.Stiffness, self.CriticalDamping, 1, self.TargetVelocityAmount, true)
  end
end

function lt_BW_InteractingCondition_Capture_HoldingRelease:OnConditionActive()
end

function lt_BW_InteractingCondition_Capture_HoldingRelease:OnConditionDeActive()
  if self.bIsHolding == true then
    self.bIsHolding = false
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_Capture_HoldingRelease:OnHolding(TargetPosition)
  if self.bIsHolding == false and self.ConditionState == self.ParentSubModule.SubModuleConfig.ConditionState.Active then
    self.bIsHolding = true
  end
  self.TargetPosition = TargetPosition
end

function lt_BW_InteractingCondition_Capture_HoldingRelease:OnHoldingRelease()
  self:OnConditionFinish()
end

return lt_BW_InteractingCondition_Capture_HoldingRelease
