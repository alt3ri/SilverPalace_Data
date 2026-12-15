local lt_BW_InteractingCondition_Physics_Grab = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_Physics_Grab:OnInitialize(ConditionConfig)
  self.CaptureLostStartTime = nil
  self.OcclusionLostStartTime = nil
  self.CancelDelayTime = SubModuleConfig.PhysicsCaptureCancelledDelayTime
  self.OcclusionCancelDelayTime = SubModuleConfig.OcclusionCancelDelayTime or 0.5
  self.LerpTime = SubModuleConfig.GrabLerpTime or 0.5
  self.CorrectionInterval = 0.5
  self.NextCorrectionTime = nil
  self.IsKinematicsActor = false
end

function lt_BW_InteractingCondition_Physics_Grab:UpdateHandleTarget(TargetPosition)
  if nil ~= TargetPosition then
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    local PassTime = CurrentTime - self.InitTime
    if PassTime < self.LerpTime then
      local StartLocation = self.InteractingActor:K2_GetActorLocation()
      local RealLocation = UE.UKismetMathLibrary.VLerp(StartLocation, TargetPosition, PassTime / self.LerpTime)
      self.InteractingActor:ApplyPhysics_SetHandleLocation(RealLocation)
    else
      self.InteractingActor:ApplyPhysics_SetHandleLocation(TargetPosition)
    end
  end
end

function lt_BW_InteractingCondition_Physics_Grab:OnConditionActive()
  if self.OwnerStateFlowItem.IsInCapture == false then
    if self:IsCaptureHoldDebugEnabled() == true then
      _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Active But IsInCapture Is False. InteractingInstanceID:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID))
    end
    self:OnConditionFinish()
    return
  end
  self.IsKinematicsActor = self.OwnerStateFlowItem:IsKinematicsActor()
  self.CaptureLostStartTime = nil
  self.OcclusionLostStartTime = nil
  self.NextCorrectionTime = nil
  if self:IsCaptureHoldDebugEnabled() == true then
    _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Active. InteractingInstanceID:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID))
  end
  self.InteractingActor:ApplyPhysics_StartHandle()
  if self.InteractingActor:IsShowTrajectory() and self.InteractingActor:IsUseKinematics() then
    self.InteractingActor:SetTrajectoryPreviewParams(SubModuleConfig.TrajectoryTimeStep, SubModuleConfig.TrajectorySegments)
    self.InteractingActor:CreateTrajectoryPreview()
  end
  self.InitTime = UE.USPGlobalTimeSystem.GetSPGameTime()
end

function lt_BW_InteractingCondition_Physics_Grab:OnCaptureTick(TargetPosition)
  local bCanKeep, bBlockedByOcclusion = self:IsCaptureCanKeepHolding()
  local bDebug = self:IsCaptureHoldDebugEnabled()
  if true == bCanKeep then
    if true == self.IsKinematicsActor then
      local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
      if self.NextCorrectionTime == nil or CurrentTime >= self.NextCorrectionTime then
        self.OwnerStateFlowItem:ActivePhysics()
        self.OwnerStateFlowItem:CorrectionActivePhysicsState()
        self.NextCorrectionTime = CurrentTime + self.CorrectionInterval
      end
    end
    if true == bDebug and nil ~= self.OcclusionLostStartTime then
      local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
      local LostDuration = CurrentTime - self.OcclusionLostStartTime
      _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Occlusion recovered. InteractingInstanceID:%s, Duration:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID), tostring(LostDuration))
    end
    if true == bDebug and nil ~= self.CaptureLostStartTime then
      local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
      local LostDuration = CurrentTime - self.CaptureLostStartTime
      _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Keep recovered. InteractingInstanceID:%s, Duration:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID), tostring(LostDuration))
    end
    self.CaptureLostStartTime = nil
    self.OcclusionLostStartTime = nil
    return true
  else
    local CurrentTime = UE.USPGlobalTimeSystem.GetSPGameTime()
    if true == bBlockedByOcclusion then
      self.CaptureLostStartTime = nil
      if nil == self.OcclusionLostStartTime then
        self.OcclusionLostStartTime = CurrentTime
        if true == bDebug then
          _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Occlusion lost start. InteractingInstanceID:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID))
        end
      else
        local LostDuration = CurrentTime - self.OcclusionLostStartTime
        if LostDuration >= self.OcclusionCancelDelayTime then
          if true == bDebug then
            _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Occlusion lost timeout. InteractingInstanceID:%s, Duration:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID), tostring(LostDuration))
          end
          return false
        end
      end
    else
      self.OcclusionLostStartTime = nil
      if nil == self.CaptureLostStartTime then
        self.CaptureLostStartTime = CurrentTime
        if true == bDebug then
          _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Keep lost start. InteractingInstanceID:%s, BlockedByOcclusion:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID), tostring(bBlockedByOcclusion))
        end
      else
        local LostDuration = CurrentTime - self.CaptureLostStartTime
        if LostDuration >= self.CancelDelayTime then
          if true == bDebug then
            _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Keep lost timeout. InteractingInstanceID:%s, Duration:%s, BlockedByOcclusion:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID), tostring(LostDuration), tostring(bBlockedByOcclusion))
          end
          return false
        end
      end
    end
    return true
  end
  return true
end

function lt_BW_InteractingCondition_Physics_Grab:IsCaptureCanKeepHolding()
  local bDebug = self:IsCaptureHoldDebugEnabled()
  return UE.USPGameLuaFunctionLibrary.IsInteractingObjectCanKeepHoldingWithBlockReason(_SP.GetWorld(), self.OwnerStateFlowItem.InteractingInstanceID, SubModuleConfig.PhysicsCaptureCancelledDistance, SubModuleConfig.PhysicsCaptureCancelledAngle, 50, SubModuleConfig.AbsorbConeApexOffset, SubModuleConfig.AbsorbConeLeftOffset, bDebug)
end

function lt_BW_InteractingCondition_Physics_Grab:OnCaptureEnd()
  if self:IsCaptureHoldDebugEnabled() == true then
    _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_Physics_Grab: Capture end. InteractingInstanceID:%s", tostring(self.OwnerStateFlowItem.InteractingInstanceID))
  end
  self.CaptureLostStartTime = nil
  self.OcclusionLostStartTime = nil
  self.InteractingActor:DestroyTrajectoryPreview()
  self.InteractingActor:ApplyPhysics_EndHandle()
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_Physics_Grab:IsCaptureHoldDebugEnabled()
  if self.bEnableDebug == true then
    return true
  end
  if self.ParentSubModule == nil then
    return false
  end
  local StateFlowSystem = self.ParentSubModule:GetSubModuleSystem("StateFlowSystem")
  return nil ~= StateFlowSystem and true == StateFlowSystem.bEnableAllInteractingObjectDebug
end

return lt_BW_InteractingCondition_Physics_Grab
