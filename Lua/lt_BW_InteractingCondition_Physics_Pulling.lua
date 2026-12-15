local lt_BW_InteractingCondition_Physics_Pulling = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_Pulling:OnInitialize(ConditionConfig)
  self.IsPulling = false
  self.PullingStartTime = 0
  self.PullingStopTime = 0
  self.PullingDuration = 0
  self.TargetPos = nil
  self.PullingDistanceMin = SubModuleConfig.PhysicsPullingDistanceMin
  self.PullingDistanceMax = SubModuleConfig.PhysicsPullingDistanceMax
  self.OwnerStateFlowItem:SetNeedTickDistanceToCamera(true)
end

function lt_BW_InteractingCondition_Physics_Pulling:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToCamera(false)
end

function lt_BW_InteractingCondition_Physics_Pulling:OnConditionActive()
  self.IsPulling = false
  self.PullingStartTime = 0
  self.PullingStopTime = 0
  self.PullingDuration = 0
  self.TargetPos = nil
end

function lt_BW_InteractingCondition_Physics_Pulling:OnCoreTick()
  if self.IsPulling == true then
    local currentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    self.PullingDuration = currentTime - self.PullingStartTime
    self.InteractingActor:ApplyPhysics_Pulling(self.PullingDuration, self.TargetPos, true)
  end
end

function lt_BW_InteractingCondition_Physics_Pulling:OnCaptureTick(TargetPos)
  local distance = self.OwnerStateFlowItem:GetHorizontalDistanceToCamera()
  if distance >= self.PullingDistanceMax then
    self:OnCaptureEnd()
    return false
  elseif distance <= self.PullingDistanceMin then
    self:OnCaptureEnd()
    return false
  else
    self.TargetPos = TargetPos
    if self.IsPulling == false then
      self:OnPullingStart()
    end
  end
  return true
end

function lt_BW_InteractingCondition_Physics_Pulling:OnPullingStart()
  self.IsPulling = true
  local currentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
  if self.PullingStopTime > 0 then
    local idleTime = currentTime - self.PullingStopTime
    local residualTime = self.PullingDuration - idleTime
    if residualTime < 0 then
      residualTime = 0
    end
    self.PullingStartTime = currentTime - residualTime
  else
    self.PullingStartTime = currentTime
  end
  self.OwnerStateFlowItem.IsPulling = true
end

function lt_BW_InteractingCondition_Physics_Pulling:OnCaptureEnd()
  if self.IsPulling == true then
    local currentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    self.PullingStopTime = currentTime
    self.PullingDuration = currentTime - self.PullingStartTime
  end
  self.IsPulling = false
  self.PullingTimer = 0
  self.OwnerStateFlowItem.IsPulling = false
end

return lt_BW_InteractingCondition_Physics_Pulling
