local LuaCoreTickerConfig = {}
LuaCoreTickerConfig.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {TimeBudget = 1, MaxFrameCount = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {TimeBudget = 1, MaxFrameCount = 4},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {TimeBudget = 1, MaxFrameCount = 4},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {TimeBudget = 2, MaxFrameCount = 5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {TimeBudget = 2.5, MaxFrameCount = 5}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {TimeBudget = 1, MaxFrameCount = 10},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {TimeBudget = 1, MaxFrameCount = 10},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {TimeBudget = 1.5, MaxFrameCount = 10},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {TimeBudget = 2, MaxFrameCount = 10},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {TimeBudget = 2.5, MaxFrameCount = 10}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {TimeBudget = 1, MaxFrameCount = 3},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {TimeBudget = 1, MaxFrameCount = 4},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {TimeBudget = 1, MaxFrameCount = 4},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {TimeBudget = 2, MaxFrameCount = 5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {TimeBudget = 2.5, MaxFrameCount = 5}
  }
}
return LuaCoreTickerConfig
