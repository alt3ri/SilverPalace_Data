local PreInteractiveTaskBase = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IS_PreInteractiveTaskBase")
local RestoreNPCFacingTask = _SP.LuaClass(PreInteractiveTaskBase)
RestoreNPCFacingTask.EState = {WaitingForLeave = 1, Restoring = 2}

function RestoreNPCFacingTask:OnConstruct(InSystem, InPipeline)
  RestoreNPCFacingTask.Super.OnConstruct(self, InSystem, InPipeline)
  self.Name = "RestoreNPCFacing"
  self.InteractingObjectInstanceID = nil
  self.InitialLocation = nil
  self.InitialYaw = nil
  self.State = nil
  self.Elapsed = 0
  self.DeltaYaw = 0
  self.StartYaw = 0
  self.bFinished = false
  self.PlotActorInstanceID = nil
  self.PlotMgr = nil
  self.CtrlLocomotionHandle = nil
  self.DeltaTranslation = UE.FVector(0, 0, 0)
  self.DeltaRotation = UE.FQuat(0, 0, 0, 1)
end

function RestoreNPCFacingTask:OnStart()
  self.bFinished = self.InteractingObjectInstanceID == nil or nil == self.InitialLocation or nil == self.InitialYaw
  _SP.Logger.LogFormat("RestoreNPCFacingTask TASK_CREATED InstanceID=%s InitialYaw=%s Finished=%s", tostring(self.InteractingObjectInstanceID), tostring(self.InitialYaw), tostring(self.bFinished))
end

function RestoreNPCFacingTask:OnInteractiveFinished(InTransform)
  if self.bFinished or self.State == RestoreNPCFacingTask.EState.Restoring then
    return
  end
  local NPCConfig = self.InteractiveSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig
  local RestoreDistance = NPCConfig and NPCConfig.NPCRestoreRotateDistance
  local RotateTime = NPCConfig and NPCConfig.NPCRotateTime or 1
  if RotateTime <= 0 then
    RotateTime = 0.01
  end
  if type(RestoreDistance) ~= "number" or RestoreDistance <= 0 then
    _SP.Logger.LogFormat("RestoreNPCFacingTask TASK_DISABLED InstanceID=%s RestoreDistance=%s", tostring(self.InteractingObjectInstanceID), tostring(RestoreDistance))
    self.bFinished = true
    return
  end
  local PlayerLocation
  if InTransform then
    if InTransform.GetLocation then
      PlayerLocation = InTransform:GetLocation()
    elseif InTransform.GetTranslation then
      PlayerLocation = InTransform:GetTranslation()
    elseif InTransform.Translation then
      PlayerLocation = InTransform.Translation
    elseif InTransform.Location then
      PlayerLocation = InTransform.Location
    elseif InTransform.x then
      PlayerLocation = InTransform
    end
  end
  if not PlayerLocation then
    local RoleManager = self.InteractiveSystem.ParentSubModule.MainModule.SubModules.RoleManager
    if RoleManager then
      local X, Y, Z = RoleManager:GetCharacterLocation()
      PlayerLocation = UE.FVector(X, Y, Z)
    end
  end
  if not PlayerLocation then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_NO_PLAYER_LOCATION InstanceID=%s", tostring(self.InteractingObjectInstanceID))
    self.bFinished = true
    return
  end
  local Distance = UE.UKismetMathLibrary.Vector_Distance2D(UE.FVector(self.InitialLocation.x, self.InitialLocation.y, self.InitialLocation.z), PlayerLocation)
  if RestoreDistance >= Distance then
    if self.State ~= RestoreNPCFacingTask.EState.WaitingForLeave then
      _SP.Logger.LogFormat("RestoreNPCFacingTask WAIT_FOR_LEAVE InstanceID=%s Distance=%.2f RestoreDistance=%.2f", tostring(self.InteractingObjectInstanceID), Distance, RestoreDistance)
    end
    self.State = RestoreNPCFacingTask.EState.WaitingForLeave
    return
  end
  _SP.Logger.LogFormat("RestoreNPCFacingTask LEAVE_DISTANCE_REACHED InstanceID=%s Distance=%.2f RestoreDistance=%.2f", tostring(self.InteractingObjectInstanceID), Distance, RestoreDistance)
  local InteractingObjectSubModule = self.InteractiveSystem.InteractingObjectSubModule
  local CurrentRotator = InteractingObjectSubModule and InteractingObjectSubModule:GetInteractingObjectActorRotation(self.InteractingObjectInstanceID)
  local PlotActorInstanceID = InteractingObjectSubModule and InteractingObjectSubModule:GetInteractingObjectPlotActorInstanceID(self.InteractingObjectInstanceID)
  if not CurrentRotator or not PlotActorInstanceID then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_INVALID_ACTOR InstanceID=%s HasRotator=%s PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(nil ~= CurrentRotator), tostring(PlotActorInstanceID))
    self.bFinished = true
    return
  end
  local DeltaYaw = (self.InitialYaw - CurrentRotator.Yaw + 180) % 360 - 180
  if math.abs(DeltaYaw) <= 0.01 then
    CurrentRotator.Yaw = self.InitialYaw
    InteractingObjectSubModule:SetInteractingObjectActorRotation(self.InteractingObjectInstanceID, CurrentRotator, false)
    _SP.Logger.LogFormat("RestoreNPCFacingTask ALREADY_AT_INITIAL_YAW InstanceID=%s InitialYaw=%.2f", tostring(self.InteractingObjectInstanceID), self.InitialYaw)
    self.bFinished = true
    return
  end
  self.StartYaw = CurrentRotator.Yaw
  self.DeltaYaw = DeltaYaw
  self.Elapsed = 0
  self.PlotActorInstanceID = PlotActorInstanceID
  self.PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if not self.PlotMgr then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_NO_PLOT_MGR InstanceID=%s", tostring(self.InteractingObjectInstanceID))
    self.bFinished = true
    return
  end
  local InteractingObjectActor = InteractingObjectSubModule:GetInteractingObjectActor(self.InteractingObjectInstanceID)
  if not InteractingObjectActor then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_NO_ACTOR InstanceID=%s", tostring(self.InteractingObjectInstanceID))
    self.bFinished = true
    return
  end
  local RotationCurve
  if DeltaYaw < 0 then
    RotationCurve = InteractingObjectActor.PlotRotRotationCurveL
  else
    RotationCurve = InteractingObjectActor.PlotRotRotationCurveR
  end
  if not RotationCurve or not InteractingObjectActor.PlotRotPositionCurve then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_NO_CURVE InstanceID=%s", tostring(self.InteractingObjectInstanceID))
    self.bFinished = true
    return
  end
  local ObserveInfo = self.PlotMgr:GetObserveInfo(self.PlotActorInstanceID)
  if not ObserveInfo then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_NO_OBSERVE_INFO InstanceID=%s PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(self.PlotActorInstanceID))
    self.bFinished = true
    return
  end
  local TargetRotator = CurrentRotator
  TargetRotator.Yaw = self.InitialYaw
  local TargetRotation = UE.UKismetMathLibrary.Conv_RotatorToQuaternion(TargetRotator)
  local CtrlLocomotionHandle = self.PlotMgr:K2_NotifyControlledLocomotionActivated(InteractingObjectActor.PlotRotPositionCurve, RotationCurve, ObserveInfo.WorldTransform.Rotation, TargetRotation:GetForwardVector(), RotateTime)
  if not CtrlLocomotionHandle then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_INVALID_CURVE_HANDLE InstanceID=%s", tostring(self.InteractingObjectInstanceID))
    self.CtrlLocomotionHandle = nil
    self.bFinished = true
    return
  end
  self.CtrlLocomotionHandle = CtrlLocomotionHandle
  if DeltaYaw < 0 then
    InteractingObjectSubModule:DoInteractingObjectAnimActionByString(self.InteractingObjectInstanceID, "RotateInPlace_L", nil, true)
  else
    InteractingObjectSubModule:DoInteractingObjectAnimActionByString(self.InteractingObjectInstanceID, "RotateInPlace_R", nil, true)
  end
  _SP.Logger.LogFormat("RestoreNPCFacingTask RESTORE_STARTED InstanceID=%s StartYaw=%.2f InitialYaw=%.2f DeltaYaw=%.2f RotateTime=%s", tostring(self.InteractingObjectInstanceID), self.StartYaw, self.InitialYaw, self.DeltaYaw, tostring(RotateTime))
  InteractingObjectSubModule:SetInteractingObjectActorRotation(self.InteractingObjectInstanceID, CurrentRotator, false)
  self.State = RestoreNPCFacingTask.EState.Restoring
end

function RestoreNPCFacingTask:Update(DeltaTime)
  if self.bFinished or self.State ~= RestoreNPCFacingTask.EState.Restoring then
    return
  end
  local NPCConfig = self.InteractiveSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig
  local RotateTime = NPCConfig and NPCConfig.NPCRotateTime or 1
  if RotateTime <= 0 then
    RotateTime = 0.01
  end
  local ObserveInfo = self.PlotMgr and self.PlotMgr:GetObserveInfo(self.PlotActorInstanceID)
  if not ObserveInfo then
    _SP.Logger.LogWarn("RestoreNPCFacingTask TASK_CANCEL_NO_OBSERVE_INFO InstanceID=%s PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(self.PlotActorInstanceID))
    self.bFinished = true
    return
  end
  self.Elapsed = math.min(self.Elapsed + DeltaTime, RotateTime)
  local Transform = ObserveInfo.WorldTransform
  if self.PlotMgr:K2_UpdateSampleControlledLocomotion(self.CtrlLocomotionHandle, DeltaTime, self.DeltaTranslation, self.DeltaRotation) then
    Transform.Translation = Transform.Translation + self.DeltaTranslation
    Transform.Rotation = self.DeltaRotation * Transform.Rotation
    self.PlotMgr:SetPlotActorTransform(self.PlotActorInstanceID, Transform, true)
  end
  if RotateTime <= self.Elapsed then
    self.bFinished = true
    _SP.Logger.LogFormat("RestoreNPCFacingTask RESTORE_COMPLETED InstanceID=%s InitialYaw=%.2f Elapsed=%.3f", tostring(self.InteractingObjectInstanceID), self.InitialYaw, self.Elapsed)
  end
end

function RestoreNPCFacingTask:IsFinished()
  return self.bFinished == true
end

function RestoreNPCFacingTask:OnFinish()
  self.bFinished = true
  if self.CtrlLocomotionHandle and self.PlotMgr then
    self.PlotMgr:K2_NotifyControlledLocomotionDeactivated(self.CtrlLocomotionHandle)
  end
  self.CtrlLocomotionHandle = nil
  self.PlotActorInstanceID = nil
  self.PlotMgr = nil
end

return RestoreNPCFacingTask
