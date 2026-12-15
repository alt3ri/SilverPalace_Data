local SMC_Common_Photo = {}
SMC_Common_Photo.PhotoSavePath = "/Saved//Screenshots"
SMC_Common_Photo.HideModelType = {
  Character = 1,
  NPC = 2,
  Monster = 3,
  SilverCreature = 4,
  Max = 4
}
SMC_Common_Photo.SaveFailedReason = {
  None = 0,
  SaveProcessing = 1,
  PermissionDenied = 2
}
SMC_Common_Photo.OpenPhotoSource = {
  MainMenu = 1,
  Interaction = 2,
  Scenario = 3,
  JumpSystem = 4,
  GamePauseUI = 5
}
SMC_Common_Photo.TaskPhotoActionType = 52
SMC_Common_Photo.MaxGroupPhotoCharacterNum = 4
SMC_Common_Photo.EPhotoDragSource = {
  None = 0,
  Touch = 1,
  Controller = 2
}
SMC_Common_Photo.DefaultRoleStickMoveSpeed = 300
SMC_Common_Photo.DefaultPoseIndex = 1
SMC_Common_Photo.HorizontalPlaneOffset = 5
SMC_Common_Photo.PhotoCharacterInitParams = {
  bEnablePostProcessBlueprint = true,
  ForcedLOD = 1,
  CollisionCapsuleRadius = 42,
  CollisionCapsuleHalfHeight = 96,
  PickPreciseScreenHeight = 1.0,
  MaxPickDistance = 100000,
  DragMinDistance = 100,
  DragFallbackWorldUnitsPerPixel = 1,
  DragSpeedScale = 1,
  SearchPointsPerRing = 8,
  PlacementMaxHeightDifferenceCapsuleScale = 0.78125,
  WalkableFloorZ = 0.71,
  MaxStepHeight = 45,
  SweepBackoffDistance = 0.1,
  MoveSegmentRadiusScale = 0.5,
  MaxMoveSegments = 128,
  MaxSlideIterations = 3,
  SupportedPrefixIterations = 8
}
SMC_Common_Photo.CameraSettingGroup = {
  [1] = _SP.DataManager.DataEnumTypeConfig.EPhotoSetting.FocalLength,
  [2] = _SP.DataManager.DataEnumTypeConfig.EPhotoSetting.DepthOfField,
  [3] = _SP.DataManager.DataEnumTypeConfig.EPhotoSetting.LensYaw
}
return SMC_Common_Photo
