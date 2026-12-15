local SMC_BW_AnimatorSystem = {}
SMC_BW_AnimatorSystem.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {AnimPerformanceLevel = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {AnimPerformanceLevel = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {AnimPerformanceLevel = 2},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {AnimPerformanceLevel = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {AnimPerformanceLevel = 1}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {AnimPerformanceLevel = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {AnimPerformanceLevel = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {AnimPerformanceLevel = 2},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {AnimPerformanceLevel = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {AnimPerformanceLevel = 1}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {AnimPerformanceLevel = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {AnimPerformanceLevel = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {AnimPerformanceLevel = 2},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {AnimPerformanceLevel = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {AnimPerformanceLevel = 1}
  }
}
return SMC_BW_AnimatorSystem
