local CameraSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local SP_CAMERA_ZOOM_OBSERVE_VALUE = 1

function CameraSystem:OnInitialize()
  self.profileName = "g_CameraSystem"
  self.cppCameraSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCameraGameSystem.StaticClass())
end

function CameraSystem:OnUnInitialize()
end

function CameraSystem:ActiveForbidInputOrbitalCameraByDT(CameraCurve, bPreloaded, OriginTransform, StartPercent, EndPercent, bReverse)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActiveForbidInputOrbitalCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():ActiveForbidInputOrbitalCameraByDT(CameraCurve, bPreloaded, OriginTransform, StartPercent, EndPercent, bReverse)
end

function CameraSystem:DeactiveForbidInputOrbitalCamera()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactiveForbidInputOrbitalCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():DeactiveForbidInputOrbitalCamera()
end

function CameraSystem:SetForbidInputOrbPlayRate(InPlayRate)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn("CameraSystem:SetForbidInputOrbPlayRate self.cppCameraSystem is nil")
    return
  end
  local ScenarioProxy = self.cppCameraSystem:GetScenarioDummyCameraProxy()
  if not ScenarioProxy then
    _SP.Logger.LogWarn("CameraSystem:SetForbidInputOrbPlayRate ScenarioDummyCameraProxy is nil")
    return
  end
  ScenarioProxy:SetForbidInputOrbPlayRate(InPlayRate)
end

function CameraSystem:PreLoadControllableOrbCameraCurve(InOrbitalCameraID, OnLoadDelegate)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:PreLoadControllableOrbCameraCurve self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():PreLoadControllableOrbCameraCurve(InOrbitalCameraID, OnLoadDelegate)
end

function CameraSystem:UnLoadControllableOrbCameraCurve(InOrbitalCameraID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:UnLoadControllableOrbCameraCurve self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():UnLoadControllableOrbCameraCurve(InOrbitalCameraID)
end

function CameraSystem:ActivateControllableOrbCamera(InOrbID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateControllableOrbCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():ActivateControllableOrbCamera(InOrbID)
end

function CameraSystem:ForceSetControllableOrbLocation(NewLoc)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ForceSetControllableOrbLocation self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():ForceSetControllableOrbLocation(NewLoc)
end

function CameraSystem:DeactivateControllableOrbCamera()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateControllableOrbCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():DeactivateControllableOrbCamera()
end

function CameraSystem:PreLoadCommonOrbCameraCurve(InOrbitalCameraID, OnLoadDelegate, LoadTag)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:PreLoadCommonOrbCameraCurve self.cppCameraSystem is nil"))
    return
  end
  LoadTag = LoadTag or "PreLoadCommonOrb_Lua"
  self.cppCameraSystem:GetAnimDummyCameraProxy():PreLoadCommonOrbCameraCurve(InOrbitalCameraID, OnLoadDelegate, LoadTag)
end

function CameraSystem:UnLoadCommonOrbCameraCurve(InOrbitalCameraID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:UnLoadCommonOrbCameraCurve self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetAnimDummyCameraProxy():UnLoadCommonOrbCameraCurve(InOrbitalCameraID)
end

function CameraSystem:ActivateCommonOrbCamera(OrbID, BlendInTime, BlendOutTime)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCommonOrbCamera self.cppCameraSystem is nil"))
    return 0
  end
  BlendInTime = BlendInTime or 0
  BlendOutTime = BlendOutTime or 0
  return self.cppCameraSystem:GetAnimDummyCameraProxy():ActivateCommonOrbCamera_lua(OrbID, BlendInTime, BlendOutTime)
end

function CameraSystem:ActivateCommonOrbCameraWithBaseTransform(OrbID, BaseTransform, BlendInTime, BlendOutTime)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCommonOrbCameraWithBaseTransform self.cppCameraSystem is nil"))
    return 0
  end
  BlendInTime = BlendInTime or 0
  BlendOutTime = BlendOutTime or 0
  return self.cppCameraSystem:GetAnimDummyCameraProxy():ActivateCommonOrbCameraWithBaseTrans_lua(OrbID, BaseTransform, BlendInTime, BlendOutTime)
end

function CameraSystem:DeactivateCommonOrbCamera(AnimCameraID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateCommonOrbCamera self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:GetAnimDummyCameraProxy():DeactivateAnimCamera_lua(AnimCameraID)
end

function CameraSystem:PreloadFieldMappingData(InID, OnLoadDelegate, LoadTag)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:PreloadFieldMappingData self.cppCameraSystem is nil"))
    return
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:PreloadFieldMappingData FieldMappingProxy is nil"))
    return
  end
  LoadTag = LoadTag or "FieldMappingDataLoad"
  FieldMappingProxy:PreloadFieldMappingData(InID, OnLoadDelegate, LoadTag)
end

function CameraSystem:UnloadFieldMappingData(InID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:UnloadFieldMappingData self.cppCameraSystem is nil"))
    return
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:UnloadFieldMappingData FieldMappingProxy is nil"))
    return
  end
  FieldMappingProxy:UnloadFieldMappingData(InID)
end

function CameraSystem:ActivateFieldMappingByID(InID, InBaseTransform, InFollowMonster, InMonster, InMonsterSocket, InSocketOffset)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateFieldMappingByID self.cppCameraSystem is nil"))
    return 0
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateFieldMappingByID FieldMappingProxy is nil"))
    return 0
  end
  InFollowMonster = InFollowMonster or false
  InMonsterSocket = InMonsterSocket or ""
  InSocketOffset = InSocketOffset or UE.FVector(0, 0, 0)
  return FieldMappingProxy:ActivateFieldMappingByID_lua(InID, InBaseTransform, InFollowMonster, InMonster, InMonsterSocket, InSocketOffset)
end

function CameraSystem:DeactivateFieldMapping(InHandleID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateFieldMapping self.cppCameraSystem is nil"))
    return
  end
  if not InHandleID then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateFieldMapping InHandleID is nil"))
    return
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateFieldMapping FieldMappingProxy is nil"))
    return
  end
  FieldMappingProxy:DeactivateFieldMapping_lua(InHandleID)
end

function CameraSystem:PreloadFieldOrbData(InID, LoadTag)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:PreloadFieldOrbData self.cppCameraSystem is nil"))
    return
  end
  if not InID then
    _SP.Logger.LogWarn(string.format("CameraSystem:PreloadFieldOrbData InID is nil"))
    return
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:PreloadFieldOrbData FieldMappingProxy is nil"))
    return
  end
  LoadTag = LoadTag or "FieldOrbDataLoad"
  FieldMappingProxy:PreloadFieldOrbData_lua(InID, LoadTag)
end

function CameraSystem:IsFieldOrbLoaded(InID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:IsFieldOrbLoaded self.cppCameraSystem is nil"))
    return false
  end
  if not InID then
    _SP.Logger.LogWarn(string.format("CameraSystem:IsFieldOrbLoaded InID is nil"))
    return false
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:IsFieldOrbLoaded FieldMappingProxy is nil"))
    return false
  end
  return FieldMappingProxy:IsFieldOrbLoaded(InID)
end

function CameraSystem:UnloadFieldOrbData(InID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:UnloadFieldOrbData self.cppCameraSystem is nil"))
    return
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:UnloadFieldOrbData FieldMappingProxy is nil"))
    return
  end
  FieldMappingProxy:UnloadFieldOrbData(InID)
end

function CameraSystem:ActivateFieldOrbByID(InID, InBaseTransform)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateFieldOrbByID self.cppCameraSystem is nil"))
    return 0
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateFieldOrbByID FieldMappingProxy is nil"))
    return 0
  end
  return FieldMappingProxy:ActivateFieldOrbByID_lua(InID, InBaseTransform)
end

function CameraSystem:DeactivateFieldOrb(InHandleID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateFieldOrb self.cppCameraSystem is nil"))
    return
  end
  if not InHandleID then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateFieldOrb InHandleID is nil"))
    return
  end
  local FieldMappingProxy = self.cppCameraSystem:GetFieldMappingDummyCameraProxy()
  if not FieldMappingProxy then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateFieldOrb FieldMappingProxy is nil"))
    return
  end
  FieldMappingProxy:DeactivateFieldOrb_lua(InHandleID)
end

function CameraSystem:ActiveGameplayCameraMode(StartTransform, StartFOV, EndTransform, EndFOV, MoveTime, CameraConstraint, MaxMoveSpeed, MoveAccTime, MoveDccTime)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActiveGameplayCameraMode self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():ActiveGameplayCameraMode(StartTransform, StartFOV, EndTransform, EndFOV, MoveTime, CameraConstraint, MaxMoveSpeed or 100, MoveAccTime or 1, MoveDccTime or 0.5)
end

function CameraSystem:ActiveGameplayCameraMode_ByPoints(StartTransform, StartFOV, Center, PlaneNormal, EndFOV, MoveTime, VisiblePoints, ScreenSafeMarginLeft, ScreenSafeMarginRight, ScreenSafeMarginBottom, ScreenSafeMarginTop, MaxMoveSpeed, MoveAccTime, MoveDccTime, bEnableCollision)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActiveGameplayCameraMode_ByPoints self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():ActiveGameplayCameraMode_ByPoints(StartTransform, StartFOV, Center, PlaneNormal, EndFOV, MoveTime, VisiblePoints, ScreenSafeMarginLeft or 0.1, ScreenSafeMarginRight or 0.1, ScreenSafeMarginBottom or 0.1, ScreenSafeMarginTop or 0.1, MaxMoveSpeed or 100, MoveAccTime or 1, MoveDccTime or 0.5, bEnableCollision or false)
end

function CameraSystem:IsGamePlayCameraCanMove_ByPoints(StartTransform, Center, PlaneNormal, EndFOV, VisiblePoints, ScreenSafeMarginLeft, ScreenSafeMarginRight, ScreenSafeMarginBottom, ScreenSafeMarginTop)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:IsGamePlayCameraCanMove_ByPoints self.cppCameraSystem is nil"))
    return false
  end
  return self.cppCameraSystem:GetScenarioDummyCameraProxy():IsGamePlayCameraCanMove_ByPoints(StartTransform, Center, PlaneNormal, EndFOV, VisiblePoints, ScreenSafeMarginLeft or 0.1, ScreenSafeMarginRight or 0.1, ScreenSafeMarginBottom or 0.1, ScreenSafeMarginTop or 0.1)
end

function CameraSystem:ActiveGameplayCameraModeSimple(Trans, FOV, BlendInConfig)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActiveGameplayCameraModeSimple self.cppCameraSystem is nil"))
    return
  end
  BlendInConfig = BlendInConfig or UE.FSPCameraBlendParam_V2()
  self.cppCameraSystem:GetScenarioDummyCameraProxy():ActiveGameplayCameraModeSimple(Trans, FOV, BlendInConfig)
end

function CameraSystem:DeactiveGameplayCameraMode(BlendOutConfig)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactiveGameplayCameraMode self.cppCameraSystem is nil"))
    return
  end
  BlendOutConfig = BlendOutConfig or UE.FSPCameraBlendParam_V2()
  self.cppCameraSystem:GetScenarioDummyCameraProxy():DeactiveGameplayCameraMode(BlendOutConfig)
end

function CameraSystem:AddLittleGameMoveInput(InputVec)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:AddLittleGameMoveInput self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():AddLittleGameMoveInput(InputVec)
end

function CameraSystem:EnableLittleGameModifyFOV(DeltaFOV, DeltaFOVIncreaseTime, DeltaFOVDecreaseTime)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:EnableLittleGameModifyFOV self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():EnableLittleGameModifyFOV(DeltaFOV, DeltaFOVIncreaseTime, DeltaFOVDecreaseTime)
end

function CameraSystem:DisableLittleGameModifyFOV()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DisableLittleGameModifyFOV self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():DisableLittleGameModifyFOV()
end

function CameraSystem:EnableDeltaRotationWithMouse(MaxDeltaYaw, MaxDeltaPitch, RotInterpSpeed)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:EnableDeltaRotationWithMouse self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():EnableDeltaRotationWithMouse(MaxDeltaYaw, MaxDeltaPitch, RotInterpSpeed)
end

function CameraSystem:DisableDeltaRotationWithMouse()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DisableDeltaRotationWithMouse self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():DisableDeltaRotationWithMouse()
end

function CameraSystem:SetLittleGamePOVDeltaRot(Pitch, Yaw, Roll)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:SetLittleGamePOVDeltaRot self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():SetLittleGamePOVDeltaRot(Pitch, Yaw, Roll)
end

function CameraSystem:DisableGamePlayInput(bEnable)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DisableGamePlayInput self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetScenarioDummyCameraProxy():DisableGamePlayInput(bEnable)
end

function CameraSystem:ManualAddMoveInput(MoveInput)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ManualAddMoveInput self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:GetAnimDummyCameraProxy():ManualAddMoveInput(MoveInput)
end

function CameraSystem:ActivateCylinderViewCameraByID(CylinderDataID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCylinderViewCameraByID self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:GetScenarioDummyCameraProxy():ActivateCylinderViewCameraByID(CylinderDataID)
end

function CameraSystem:ResetCylinderMoveCamera()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ResetCylinderMoveCamera self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:GetScenarioDummyCameraProxy():ForceResetCylinderMoveCamera()
end

function CameraSystem:DectivateCylinderViewCamera()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DectivateCylinderViewCamera self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:GetScenarioDummyCameraProxy():DectivateCylinderViewCamera()
end

function CameraSystem:ActivateAnimCamera(FOVCurve, LocationCurve, RotationCurve, PlayLocation, Duration, BlendInTime, BlendOutTime, ViewRotMode)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateAnimCamera self.cppCameraSystem is nil"))
    return 0
  end
  return self.cppCameraSystem:GetAnimDummyCameraProxy():ActivateAnimCamera_lua(FOVCurve, LocationCurve, RotationCurve, PlayLocation, Duration, BlendInTime, BlendOutTime, ViewRotMode or UE.EAnimCamViewRotMode.CameraPOV)
end

function CameraSystem:ActivateAnimCameraByStartAndEndPoints(PlayLocation, FOV, StartPoint, EndPoint, Duration, BlendInTime, blendOutTime, ViewRotMode)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateAnimCameraByStartAndEndPoints self.cppCameraSystem is nil"))
    return 0
  end
  return self.cppCameraSystem:GetAnimDummyCameraProxy():ActivateAnimCameraByStartAndEndPoints_lua(PlayLocation, FOV, StartPoint, EndPoint, Duration, BlendInTime, blendOutTime, ViewRotMode or UE.EAnimCamViewRotMode.CameraPOV)
end

function CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, FOV, startPoint, BlendInTime, BlendOutTime, ViewRotMode)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateAnimCameraBySinglePoint self.cppCameraSystem is nil"))
    return 0
  end
  return self.cppCameraSystem:GetAnimDummyCameraProxy():ActivateAnimCameraBySinglePoint_lua(PlayLocation, FOV, startPoint, BlendInTime, BlendOutTime, ViewRotMode or UE.EAnimCamViewRotMode.CameraPOV)
end

function CameraSystem:ActivateAnimCameraBySinglePointWithLocationRotation(PlayLocation, FOV, StartLocation, StartRotation, BlendInTime, BlendOutTime, ViewRotMode)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateAnimCameraBySinglePointWithLocationRotation self.cppCameraSystem is nil"))
    return 0
  end
  return self.cppCameraSystem:GetAnimDummyCameraProxy():ActivateAnimCameraBySinglePointWithLocationRotation_lua(PlayLocation, FOV, StartLocation, StartRotation, BlendInTime, BlendOutTime, ViewRotMode or UE.EAnimCamViewRotMode.CameraPOV)
end

function CameraSystem:DeactivateAnimCamera(AnimCameraID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateAnimCamera self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:GetAnimDummyCameraProxy():DeactivateAnimCamera_lua(AnimCameraID)
end

function CameraSystem:ActivateKillBoxCamera(Distance, BlendTime)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateKillBoxCamera self.cppCameraSystem is nil"))
    return
  end
  Distance = Distance or 500
  BlendTime = BlendTime or 0.5
  self.cppCameraSystem:ActivateKillBoxCamera_Lua(Distance, BlendTime)
end

function CameraSystem:DeactivateKillBoxCamera()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateKillBoxCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:DeactivateKillBoxCamera()
end

function CameraSystem:ActiveWarStateCamera(WarState)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActiveWarStateCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:ActiveWarStateCamera(WarState)
end

function CameraSystem:DeactiveWarStateCamera()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactiveWarStateCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:DeactiveWarStateCamera()
end

function CameraSystem:ActivateCameraFocusTarget(BlendInConfig, TargetActor, FocusSocket, RotationLagSpeed)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCameraFocusTarget self.cppCameraSystem is nil"))
    return 0
  end
  RotationLagSpeed = RotationLagSpeed or 5
  return self.cppCameraSystem:ActivateCameraFocusTarget_Lua(BlendInConfig, TargetActor, FocusSocket, RotationLagSpeed)
end

function CameraSystem:ActivateCameraFocusTargetLocation(BlendInConfig, TargetLocation, RotationLagSpeed)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCameraFocusTargetLocation self.cppCameraSystem is nil"))
    return 0
  end
  RotationLagSpeed = RotationLagSpeed or 5
  return self.cppCameraSystem:ActivateCameraFocusTargetLocation_Lua(BlendInConfig, TargetLocation, RotationLagSpeed)
end

function CameraSystem:ActivateCameraFocusWorldRotation(BlendInConfig, WorldRotation, RotationLagSpeed)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCameraFocusWorldRotation self.cppCameraSystem is nil"))
    return 0
  end
  RotationLagSpeed = RotationLagSpeed or 5
  return self.cppCameraSystem:ActivateCameraFocusWorldRotation_Lua(BlendInConfig, WorldRotation, RotationLagSpeed)
end

function CameraSystem:ActivateCameraFocusInRange(BlendInConfig, PlaneCenter, PlaneNormal, PlaneSize, MaxAllowAngle, PullBackInterpSpeed)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCameraFocusInRange self.cppCameraSystem is nil"))
    return 0
  end
  if not (BlendInConfig and PlaneCenter and PlaneNormal) or not PlaneSize then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateCameraFocusInRange invalid nil parameter"))
    return 0
  end
  MaxAllowAngle = MaxAllowAngle or 30
  PullBackInterpSpeed = PullBackInterpSpeed or 5
  local UEPlaneSize = PlaneSize
  if PlaneSize.x ~= nil and nil ~= PlaneSize.y then
    UEPlaneSize = _SP.TypeConversion.toUEVector2D(PlaneSize)
  end
  return self.cppCameraSystem:ActivateCameraFocusInRange_Lua(BlendInConfig, PlaneCenter, PlaneNormal, UEPlaneSize, MaxAllowAngle, PullBackInterpSpeed)
end

function CameraSystem:DeactivateCameraFocus(FocusHandleID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateCameraFocus self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:DeactivateCameraFocus_Lua(FocusHandleID)
end

function CameraSystem:ActivateAdditiveCameraByName(InName)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivateAdditiveCameraByName self.cppCameraSystem is nil"))
    return 0
  end
  return self.cppCameraSystem:ActivateAdditiveCameraByName_Lua(InName)
end

function CameraSystem:DeactivateAdditiveCamera(AdditiveHandleID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivateAdditiveCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:DeactivateAdditiveCamera_Lua(AdditiveHandleID)
end

function CameraSystem:ActiveStrafeCameraOnVehicle()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActiveStrafeCameraOnVehicle self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:ActiveStrafeCameraOnVehicle()
end

function CameraSystem:ResetStrafeCameraOnVehicle()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ResetStrafeCameraOnVehicle self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:ResetStrafeCameraOnVehicle()
end

function CameraSystem:ActivePostProcessOffset(InPPID)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivePostProcessOffset self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:ActivePostProcessOffset(InPPID)
end

function CameraSystem:DeactivatePostProcessOffset()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivatePostProcessOffset self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:DeactivatePostProcessOffset()
end

function CameraSystem:ActivatePhotoCamera(bFirstPerson, bResetRot, ZoomPos, InitialLookAtLocation)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivatePhotoCamera self.cppCameraSystem is nil"))
    return
  end
  local InitialRotation = UE.FRotator(0, 0, 0)
  if InitialLookAtLocation then
    InitialRotation = UE.UKismetMathLibrary.Conv_VectorToRotator(InitialLookAtLocation - self.cppCameraSystem:GetArmOrigin())
  end
  self.cppCameraSystem:GetPhotoDummyCameraProxy():ActivatePhotoCamera(bFirstPerson, bResetRot, ZoomPos, nil ~= InitialLookAtLocation, InitialRotation)
end

function CameraSystem:ActivatePhotoCameraSeamless()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivatePhotoCameraSeamless self.cppCameraSystem is nil"))
    return false
  end
  return self.cppCameraSystem:GetPhotoDummyCameraProxy():ActivatePhotoCameraSeamless()
end

function CameraSystem:ActivatePhotoCameraSeamlessAndAlignOrigin(WorldLocation)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ActivatePhotoCameraSeamlessAndAlignOrigin self.cppCameraSystem is nil"))
    return false
  end
  return self.cppCameraSystem:GetPhotoDummyCameraProxy():ActivatePhotoCameraSeamlessAndAlignOrigin(WorldLocation)
end

function CameraSystem:DeactivatePhotoCamera()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:DeactivatePhotoCamera self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetPhotoDummyCameraProxy():DeactivatePhotoCamera()
end

function CameraSystem:AddPhotoMoveInput(InputVector2D)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:AddPhotoMoveInput self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetPhotoDummyCameraProxy():AddMoveInput(InputVector2D)
end

function CameraSystem:AddPhotoLookInput(InputVector2D)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:AddPhotoLookInput self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetPhotoDummyCameraProxy():AddLookInput(InputVector2D)
end

function CameraSystem:AddPhotoZoomInput(ZoomInput)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:AddPhotoZoomInput self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetPhotoDummyCameraProxy():AddZoomInput(ZoomInput)
end

function CameraSystem:SetPhotoZoom(Value)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:SetPhotoZoom self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:GetPhotoDummyCameraProxy():SetZoom(Value)
end

function CameraSystem:SetPhotoFocalLength(FocalLengthMm)
  if type(FocalLengthMm) ~= "number" or FocalLengthMm ~= FocalLengthMm or FocalLengthMm == math.huge or FocalLengthMm == -math.huge or FocalLengthMm <= 0 then
    return false
  end
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn("CameraSystem:SetPhotoFocalLength self.cppCameraSystem is nil")
    return false
  end
  local PhotoProxy = self.cppCameraSystem:GetPhotoDummyCameraProxy()
  if not (PhotoProxy and PhotoProxy.UpdatePhotoCameraParameters) or not UE.FSPPhotoCameraParameterData then
    _SP.Logger.LogWarn("CameraSystem:SetPhotoFocalLength Photo camera interface unavailable")
    return false
  end
  local Parameters = UE.FSPPhotoCameraParameterData()
  Parameters.FocalLengthMm = FocalLengthMm
  return PhotoProxy:UpdatePhotoCameraParameters(Parameters)
end

function CameraSystem:SetPhotoRollDelta(RollDeltaDegrees)
  if type(RollDeltaDegrees) ~= "number" or RollDeltaDegrees ~= RollDeltaDegrees or RollDeltaDegrees == math.huge or RollDeltaDegrees == -math.huge then
    return false
  end
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn("CameraSystem:SetPhotoRollDelta self.cppCameraSystem is nil")
    return false
  end
  local PhotoProxy = self.cppCameraSystem:GetPhotoDummyCameraProxy()
  if not PhotoProxy or not PhotoProxy.SetPhotoRollDelta then
    _SP.Logger.LogWarn("CameraSystem:SetPhotoRollDelta Photo camera interface unavailable")
    return false
  end
  return PhotoProxy:SetPhotoRollDelta(RollDeltaDegrees)
end

function CameraSystem:ResetPhotoCameraParameters()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn("CameraSystem:ResetPhotoCameraParameters self.cppCameraSystem is nil")
    return false
  end
  local PhotoProxy = self.cppCameraSystem:GetPhotoDummyCameraProxy()
  if not PhotoProxy or not PhotoProxy.ResetPhotoCameraParameters then
    _SP.Logger.LogWarn("CameraSystem:ResetPhotoCameraParameters Photo camera interface unavailable")
    return false
  end
  return PhotoProxy:ResetPhotoCameraParameters()
end

function CameraSystem:GetPhotoZoom()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:GetPhotoZoom self.cppCameraSystem is nil"))
    return 0
  end
  return self.cppCameraSystem:GetZoomInfo("Photo", 1)
end

function CameraSystem:GetCurrentZoom()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:GetCurrentZoom self.cppCameraSystem is nil"))
    return 0
  end
  return self.cppCameraSystem:GetZoomInfo("Ground", 1)
end

function CameraSystem:IsObserveCameraActive()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:IsObserveCameraActive self.cppCameraSystem is nil"))
    return false
  end
  return self.cppCameraSystem:GetZoomInfo("ObserveMarker", 0) == SP_CAMERA_ZOOM_OBSERVE_VALUE
end

function CameraSystem:SetCameraLookAt(Location)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:SetCameraLookAt self.cppCameraSystem is nil"))
    return
  end
  local ArmOrigin = self.cppCameraSystem:GetArmOrigin()
  local Dir = UE.UKismetMathLibrary.Conv_VectorToRotator(Location - ArmOrigin)
  self.cppCameraSystem:MarkResetCameraRotation(Dir, true, true, true, false, UE.EResetRotationMode.Auto, UE.FSP_CameraDefaultRotationID())
end

function CameraSystem:ResetCameraRotation(ResetRotator, bWorldSpace)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:ResetCameraRotation self.cppCameraSystem is nil"))
    return
  end
  ResetRotator = ResetRotator or UE.FRotator(0, 0, 0)
  bWorldSpace = bWorldSpace or false
  self.cppCameraSystem:MarkResetCameraRotation(ResetRotator, bWorldSpace, true, true, false, UE.EResetRotationMode.Auto, UE.FSP_CameraDefaultRotationID())
end

function CameraSystem:GetCameraLocationRotation()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:GetCameraLocationRotation self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:CameraSys_GetCameraLocationRotation_CPP()
end

function CameraSystem:GetCameraViewRotation()
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:GetCameraViewRotation self.cppCameraSystem is nil"))
    return
  end
  return self.cppCameraSystem:CameraSys_GetCameraViewRotation_CPP()
end

function CameraSystem:OnOrbDataLoaded()
  print("CameraSystem Loaded!")
end

function CameraSystem:SetIgnoreDither(bInIgnoreDither, ECameraIgnoreDitherReason)
  if not self.cppCameraSystem then
    _SP.Logger.LogWarn(string.format("CameraSystem:SetIgnoreDither self.cppCameraSystem is nil"))
    return
  end
  self.cppCameraSystem:SetIgnoreDither(bInIgnoreDither, ECameraIgnoreDitherReason)
end

return CameraSystem
