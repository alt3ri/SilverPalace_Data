local SMC_Common_AsyncTrace = {}
SMC_Common_AsyncTrace.AsyncTraceSystemConfig = "/Game/LogicRes/Configs/DataAsset/DA_AsyncTraceSystemConfig.DA_AsyncTraceSystemConfig"
SMC_Common_AsyncTrace.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {ChaosEnable = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {ChaosEnable = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {ChaosEnable = false}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {ChaosEnable = false}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {ChaosEnable = false},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {ChaosEnable = false}
  },
  [-1] = {ChaosEnable = false}
}
return SMC_Common_AsyncTrace
