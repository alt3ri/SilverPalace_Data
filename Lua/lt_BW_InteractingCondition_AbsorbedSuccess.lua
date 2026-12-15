local lt_BW_InteractingCondition_AbsorbedSuccess = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_AbsorbedSuccess:OnInitialize(ConditionConfig)
  self.WaitingTime = ConditionConfig.AbsorbedTime
  self.bWaitingOver = false
end

function lt_BW_InteractingCondition_AbsorbedSuccess:OnCoreTick(DeltaTime)
  if self.bWaitingOver == false then
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    if CurrentTime - self.InitTime > self.WaitingTime then
      self:OnWaitingOver()
    end
  end
end

function lt_BW_InteractingCondition_AbsorbedSuccess:OnConditionActive()
  self.InitTime = UE.USPGlobalTimeSystem.GetSPGameTime()
  self.bWaitingOver = false
end

function lt_BW_InteractingCondition_AbsorbedSuccess:OnAbsorbedSuccess()
end

function lt_BW_InteractingCondition_AbsorbedSuccess:OnWaitingOver()
  self.bWaitingOver = true
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_AbsorbedSuccess:OnAbsorbedIn()
end

function lt_BW_InteractingCondition_AbsorbedSuccess:OnAbsorbedOut()
end

return lt_BW_InteractingCondition_AbsorbedSuccess
