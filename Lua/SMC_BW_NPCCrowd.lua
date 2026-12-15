local SMC_BW_NPCCrowd = {}
SMC_BW_NPCCrowd.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      VisibleRangeRadius = 8000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 210,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      VisibleRangeRadius = 7000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      VisibleRangeRadius = 6000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 180,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      VisibleRangeRadius = 6000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 180,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      VisibleRangeRadius = 5000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 180,
      MaxAcquirePerFrame = 10
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      VisibleRangeRadius = 6000,
      ScenarioMaxShowCount = 200,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 10
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      VisibleRangeRadius = 5500,
      ScenarioMaxShowCount = 200,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 9
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      VisibleRangeRadius = 5000,
      ScenarioMaxShowCount = 200,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 180,
      MaxAcquirePerFrame = 8
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      VisibleRangeRadius = 4500,
      ScenarioMaxShowCount = 200,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 180,
      MaxAcquirePerFrame = 7
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      VisibleRangeRadius = 4000,
      ScenarioMaxShowCount = 200,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 140,
      MaxAcquirePerFrame = 6
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      VisibleRangeRadius = 8000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      VisibleRangeRadius = 7000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      VisibleRangeRadius = 6000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      VisibleRangeRadius = 6000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 12
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      VisibleRangeRadius = 5000,
      ScenarioMaxShowCount = 210,
      CameraFOV = 140,
      MaxPoolSize = 250,
      MaxShowCount = 205,
      MaxAcquirePerFrame = 10
    }
  }
}
return SMC_BW_NPCCrowd
