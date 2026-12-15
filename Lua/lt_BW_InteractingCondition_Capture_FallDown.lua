local lt_BW_InteractingCondition_Capture_FallDown = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Capture_FallDown:OnInitialize(ConditionConfig)
  self.MaxTime = 2
  self.InitTime = -1
  self.bWaitingOver = false
end

function lt_BW_InteractingCondition_Capture_FallDown:OnCoreTick()
  if self.InteractingActor.bStartMoving == false and false == self.InteractingActor.bStartRotate then
    self:Finish()
  end
  if false == self.bWaitingOver then
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    if CurrentTime - self.InitTime > self.MaxTime then
      self:Finish()
    end
  end
end

function lt_BW_InteractingCondition_Capture_FallDown:OnFallDown()
  if not self.OwnerStateFlowItem:CheckIsControllerBySystem() then
    self.InteractingActor:StartDropByCapture()
  end
end

function lt_BW_InteractingCondition_Capture_FallDown:Finish()
  self.bWaitingOver = true
  self.InitTime = -1
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_Capture_FallDown:OnConditionActive()
  self.InitTime = UE.USPGlobalTimeSystem.GetSPGameTime()
  self.bWaitingOver = false
  self:OnFallDown()
end

return lt_BW_InteractingCondition_Capture_FallDown
