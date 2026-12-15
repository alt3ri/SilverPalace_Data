local lt_BW_InteractingCondition_Physics_Throw = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()

function lt_BW_InteractingCondition_Physics_Throw:OnInitialize(ConditionConfig)
end

function lt_BW_InteractingCondition_Physics_Throw:OnCoreTick()
end

function lt_BW_InteractingCondition_Physics_Throw:NeedTick()
  return false
end

function lt_BW_InteractingCondition_Physics_Throw:OnConditionActive()
end

function lt_BW_InteractingCondition_Physics_Throw:OnCaptureThrow()
  self.InteractingActor:DestroyTrajectoryPreview()
  self.InteractingActor:ApplyPhysics_EndHandle()
  self.InteractingActor:SetLastReleaseType(UE.EPhysicsActorReleaseType.Thrown)
  self.InteractingActor:ExecuteThrow(0)
  self:OnConditionFinish()
end

return lt_BW_InteractingCondition_Physics_Throw
