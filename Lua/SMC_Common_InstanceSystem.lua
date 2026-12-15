local SMC_Common_InstanceSystem = {}
SMC_Common_InstanceSystem.FilterColumnMapping = {
  FunctionalNPCInstanceIDs = UE.ESPLESystemType.WorldRegionEditMode,
  PatrolMonsterInstanceIDs = UE.ESPLESystemType.MonsterAIEditMode,
  ScenarioNPCInstanceIDs = UE.ESPLESystemType.ScenarioEditMode,
  POITaskRegionInstanceIDs = UE.ESPLESystemType.POITaskRegion,
  PedestrianSplineIDs = UE.ESPLESystemType.SplineEditMode
}
SMC_Common_InstanceSystem.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {LoadingRangeRate = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {LoadingRangeRate = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {LoadingRangeRate = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {LoadingRangeRate = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {LoadingRangeRate = 1}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {LoadingRangeRate = 0.7, InstanceManagerTickInterval = 0.04},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {LoadingRangeRate = 0.5, InstanceManagerTickInterval = 0.045},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {LoadingRangeRate = 0.4, InstanceManagerTickInterval = 0.05},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {LoadingRangeRate = 0.3, InstanceManagerTickInterval = 0.055},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {LoadingRangeRate = 0.25, InstanceManagerTickInterval = 0.06}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {LoadingRangeRate = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {LoadingRangeRate = 1},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {LoadingRangeRate = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {LoadingRangeRate = 0.5},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {LoadingRangeRate = 0.25}
  },
  [-1] = {LoadingRangeRate = 1}
}
SMC_Common_InstanceSystem.ModuleTypeToSystemsList = {
  [-1] = {
    ScenarioEditMode = 1,
    SplineEditMode = 2,
    BattleAreaEditMode = 3,
    WorldRegionEditMode = 4,
    SpecialMoveEditMode = 5,
    CollectionObjectEditMode = 6,
    MonsterAIEditMode = 7,
    SPLEAudioEditMode = 9,
    TaskSystemEditMode = 10,
    SystemFunctionControllerEditMode = 11,
    DestructableObjectEditMode = 12,
    WorldSubRegionEditMode = 13,
    HouseRegionEditMode = 14,
    VisibilityEditMode = 16,
    DuctEditMode = 17,
    POITaskRegion = 18,
    PuzzleInstanceEditMode = 22,
    TramEditMode = 23,
    CableCarEditMode = 24,
    ClaimEditMode = 26,
    PassiveObjectEditMode = 27,
    NPCCrowdEditMode = 28,
    NPCCrowdTemplateEditMode = 29,
    POIFlagEditMode = 31,
    PortalEditMode = 32,
    TrafficEditMode = 33,
    ElevatorEditMode = 34,
    IntersectionScheduleEditMode = 35
  }
}
return SMC_Common_InstanceSystem
