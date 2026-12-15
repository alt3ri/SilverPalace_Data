local lt_BW_InteractingCondition_Physics_GrabSuccess = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_GrabSuccess:OnInitialize(ConditionConfig)
  self.GrabTime = ConditionConfig.GrabTime
  self.bWaitingOver = false
end

function lt_BW_InteractingCondition_Physics_GrabSuccess:OnCoreTick()
  if self.bWaitingOver == false then
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    if CurrentTime - self.InitTime > self.GrabTime then
      self:OnGrabSuccess()
    end
  end
end

function lt_BW_InteractingCondition_Physics_GrabSuccess:OnConditionActive()
  self.InitTime = UE.USPGlobalTimeSystem.GetSPGameTime()
  self.bWaitingOver = false
  if self.GrabTime <= 0.01 then
    self:OnGrabSuccess()
  end
end

function lt_BW_InteractingCondition_Physics_GrabSuccess:OnGrabSuccess()
  self.bWaitingOver = true
  self.OwnerStateFlowItem:ActivePhysics()
  self.OwnerStateFlowItem:CorrectionActivePhysicsState()
  self.OwnerStateFlowItem:EnableCameraLimit()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_Physics_GrabSuccess:OnCaptureEnd()
end

return lt_BW_InteractingCondition_Physics_GrabSuccess
