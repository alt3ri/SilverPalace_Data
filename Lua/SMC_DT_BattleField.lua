local SMC_DT_BattleField = {}
SMC_DT_BattleField.WidgetPanelList = {}
SMC_DT_BattleField.BattleAreaConfig = {PreferredID = 99960101, FallbackID = 2030010101}
SMC_DT_BattleField.StableGridConfig = {
  Origin = UE.FVector(0, 0, 0),
  GridSize = UE.FVector2D(100, 100),
  Resolution = UE.FVector2D(10000, 10000),
  BuildingFilterMaxHeight = 100,
  InBuildingFilterMinHeight = 10
}
return SMC_DT_BattleField
