local SMC_Common_WorldRegion = {}
SMC_Common_WorldRegion.SpawnTransformSourceType = {
  MapDefault = 1,
  SavePoint = 2,
  LastPosition = 3,
  TeleportPoint = 4
}
SMC_Common_WorldRegion.WorldSubRegionSystemConfigPath = "/Game/LogicRes/DevelopGame/WorldSubRegion/DA_WorldSubRegionSystemDataAsset.DA_WorldSubRegionSystemDataAsset"
SMC_Common_WorldRegion.CharacterMovementTraceConfigID = 1
SMC_Common_WorldRegion.VehicleMovementTraceConfigID = 2
SMC_Common_WorldRegion.PointRangeProcessCountPerFrame = 16
SMC_Common_WorldRegion.SameLevelSwitchStreamingSourceBaseRadius = 12800
SMC_Common_WorldRegion.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {SameLevelSwitchStreamingSourceRadiusFactor = 1}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {SameLevelSwitchStreamingSourceRadiusFactor = 0.8},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {SameLevelSwitchStreamingSourceRadiusFactor = 0.6},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {SameLevelSwitchStreamingSourceRadiusFactor = 0.4},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {SameLevelSwitchStreamingSourceRadiusFactor = 0.3}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {SameLevelSwitchStreamingSourceRadiusFactor = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {SameLevelSwitchStreamingSourceRadiusFactor = 1}
  }
}
SMC_Common_WorldRegion.TrackMoveType = {
  Other = 0,
  Walk = 1,
  Run = 2,
  Sprint = 3,
  Fall = 4,
  Crouch = 5,
  NarrowWalking = 6,
  Jump = 7,
  Hook = 8,
  TrackFlying = 9,
  RapidAscent = 10,
  RapidDescent = 11
}
SMC_Common_WorldRegion.TrackVehicleType = {
  Human = 1,
  GroundHorse = 2,
  FlyingHorse = 3
}
SMC_Common_WorldRegion.TrackSwitchType = {Active = 1, Passive = 2}
return SMC_Common_WorldRegion
