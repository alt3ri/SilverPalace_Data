local lt_BW_InteractingCondition_TimePass = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_TimePass:OnInitialize(ConditionConfig)
  self.bWaitingOver = false
  self.WaitingTime = ConditionConfig.PastTime
end

function lt_BW_InteractingCondition_TimePass:OnCoreTick()
  if self.bWaitingOver == false then
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    if CurrentTime - self.InitTime > self.WaitingTime then
      self:OnWaitingOver()
    end
  end
end

function lt_BW_InteractingCondition_TimePass:OnWaitingOver()
  self.bWaitingOver = true
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_TimePass:OnConditionActive()
  self.InitTime = UE.USPGlobalTimeSystem.GetSPGameTime()
end

return lt_BW_InteractingCondition_TimePass
