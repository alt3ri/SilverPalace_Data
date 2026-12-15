local SMC_Common_PassiveObject = {}
SMC_Common_PassiveObject.PassiveObjectModuleName = "PassiveObjectEditMode_"
SMC_Common_PassiveObject.InstancePoolSize = 32
SMC_Common_PassiveObject.PassiveObjectFeatureType = {None = 0, TOD = 101}
SMC_Common_PassiveObject.InstanceState = {
  None = 0,
  PendingLoad = 1,
  Loading = 2,
  Loaded = 3,
  Creating = 4,
  Ready = 5
}
SMC_Common_PassiveObject.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {NearLoadRadius = 12800, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {NearLoadRadius = 10000, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {NearLoadRadius = 8000, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {NearLoadRadius = 6400, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {NearLoadRadius = 6000, StaticItemUpdateTime = 0.25}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {NearLoadRadius = 12800, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {NearLoadRadius = 10000, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {NearLoadRadius = 6400, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {NearLoadRadius = 6000, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {NearLoadRadius = 3000, StaticItemUpdateTime = 0.25}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {NearLoadRadius = 12800, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {NearLoadRadius = 10000, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {NearLoadRadius = 6400, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {NearLoadRadius = 6000, StaticItemUpdateTime = 0.25},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {NearLoadRadius = 3000, StaticItemUpdateTime = 0.25}
  },
  [-1] = {NearLoadRadius = 12800, StaticItemUpdateTime = 0.25}
}
return SMC_Common_PassiveObject
