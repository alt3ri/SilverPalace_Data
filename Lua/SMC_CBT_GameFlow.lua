local SMC_CBT_GameFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleConfigBase)
SMC_CBT_GameFlow.StableGridConfig = {
  GridSize = UE.FVector2D(100, 100),
  Resolution = UE.FVector2D(10000, 10000),
  BuildingFilterMaxHeight = 1000,
  InBuildingFilterMinHeight = 100
}
return SMC_CBT_GameFlow
