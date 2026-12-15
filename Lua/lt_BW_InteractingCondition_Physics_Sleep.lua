local lt_BW_InteractingCondition_Physics_Sleep = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_Sleep:OnInitialize(ConditionConfig)
  self.SleepDelayFrame = 2
  self.CheckFrame = 0
  self.ResetTime = ConditionConfig.ResetTime
  if self.ResetTime < 1.0E-4 then
    self.ResetTime = SubModuleConfig.PhysicsDefaultResetTime
  end
  self.InitTime = 0
  self.RectifyVelocityValue = UE.FVector(250.0, 250.0, 250.0)
  self.RectifyCheckHeightRange = 250
end

function lt_BW_InteractingCondition_Physics_Sleep:OnCoreTick()
  if self.InteractingActor == nil or nil == self.OwnerStateFlowItem then
    return
  end
  if self.OwnerStateFlowItem.IsPhysicsActor ~= true then
    return
  end
  if true == self.OwnerStateFlowItem.IsPulling then
    return
  end
  if true == self.OwnerStateFlowItem.IsInCapture then
    return
  end
  if true == self.OwnerStateFlowItem.DisablePhysicsSleep then
    return
  end
  self:TickSleep()
  self:TickReset()
end

function lt_BW_InteractingCondition_Physics_Sleep:TickSleep()
  self.CheckFrame = self.CheckFrame + 1
  if self.CheckFrame < self.SleepDelayFrame then
    return
  end
  local IsPhysicsAwake = self.InteractingActor:IsPhysicsAwake()
  if false == IsPhysicsAwake and false == self.OwnerStateFlowItem.InteractingObjectActor:CheckStacked(self.RectifyVelocityValue, self.RectifyCheckHeightRange) then
    self.OwnerStateFlowItem:DeActivePhysics()
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_Physics_Sleep:TickReset()
  local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
  if CurrentTime - self.InitTime > self.ResetTime then
    _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Sleep:TickReset Force Reset %s", tostring(self.OwnerStateFlowItem.InteractingObjectTypeID))
    self.OwnerStateFlowItem:DeActivePhysics()
    self.OwnerStateFlowItem:ResetToSpawnTransform()
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_Physics_Sleep:OnConditionActive()
  self.CheckFrame = 0
  self.InitTime = UE.USPGlobalTimeSystem.GetSPGameTime()
end

function lt_BW_InteractingCondition_Physics_Sleep:OnConditionDeActive()
  self.CheckFrame = 0
  self.InitTime = 0
end

return lt_BW_InteractingCondition_Physics_Sleep
