local lt_BW_InteractingCondition_MoveFarAway = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_MoveFarAway:OnInitialize(ConditionConfig)
  self.TriggerDistance = ConditionConfig.TriggerDistance
  self.RangeCheckType = ConditionConfig.RangeCheckType
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(true)
end

function lt_BW_InteractingCondition_MoveFarAway:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(false)
end

function lt_BW_InteractingCondition_MoveFarAway:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_MoveFarAway:GetSpatialTickDistance()
  return self.TriggerDistance
end

function lt_BW_InteractingCondition_MoveFarAway:IsLeaveRangeSpatialCondition()
  return true
end

function lt_BW_InteractingCondition_MoveFarAway:OnCoreTick()
  local currentDistance = self:GetOwnerDistanceToPlayer(self.RangeCheckType)
  if currentDistance < 0 then
    return
  end
  if currentDistance > self.TriggerDistance then
    self:OnConditionFinish()
  end
end

return lt_BW_InteractingCondition_MoveFarAway
