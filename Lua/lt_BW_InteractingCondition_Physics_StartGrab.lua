local lt_BW_InteractingCondition_Physics_StartGrab = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_StartGrab:OnInitialize(ConditionConfig)
  self.CaptureZRange = SubModuleConfig.PhysicsCaptureZRange
  self.PullingDistanceMin = SubModuleConfig.PhysicsPullingDistanceMin
  self.PullingDistanceMax = SubModuleConfig.PhysicsPullingDistanceMax
  self.OwnerStateFlowItem:SetNeedTickDistanceToCamera(true)
end

function lt_BW_InteractingCondition_Physics_StartGrab:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToCamera(false)
end

function lt_BW_InteractingCondition_Physics_StartGrab:OnCoreTick()
end

function lt_BW_InteractingCondition_Physics_StartGrab:NeedTick()
  return false
end

function lt_BW_InteractingCondition_Physics_StartGrab:OnConditionActive()
end

function lt_BW_InteractingCondition_Physics_StartGrab:OnCaptureTick(TargetPos)
  local horizontalDistance = self.OwnerStateFlowItem:GetHorizontalDistanceToCamera()
  local verticalDistance = self.OwnerStateFlowItem:GetVerticalDistanceToCamera()
  if horizontalDistance <= self.PullingDistanceMin and verticalDistance <= self.CaptureZRange then
    self:OnConditionFinish()
    return true
  end
  return false
end

return lt_BW_InteractingCondition_Physics_StartGrab
