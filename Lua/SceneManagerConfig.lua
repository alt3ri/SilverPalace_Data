local SceneManagerConfig = {}
SceneManagerConfig.TransitionMapPath = "/Game/Maps/WP/Common/TransitionMap"
SceneManagerConfig.MainLevelLoadingKey = "LoadingMainLevel"
SceneManagerConfig.MainModuleLoadingKey = "LoadingMainModule"
SceneManagerConfig.MainModuleInitializeKey = "InitializeMainModule"
SceneManagerConfig.MainModuleUnInitializeKey = "UnInitializeMainModule"
SceneManagerConfig.MainModuleInitNetworkDataKey = "InitNetworkDataMainModule"
local CommonDefine = require("Global/Common/CommonDefine")
local ModuleType = CommonDefine.ModuleType
SceneManagerConfig.OpenLevelParam = {
  [ModuleType.WP_FightTest] = "?game=/Game/LogicRes/DevelopGame/BattleDevelop/WorldConfig/BattleDevelopGameMode.BattleDevelopGameMode_C",
  [ModuleType.RoamingMode] = "?game=/Game/LogicRes/DevelopGame/BattleDevelop/WorldConfig/BattleDevelopGameMode.BattleDevelopGameMode_C"
}
SceneManagerConfig.BreakOutReason = {
  None = 1,
  NetWorkBreakOut = 2,
  ExitFromMenu = 3
}
return SceneManagerConfig
