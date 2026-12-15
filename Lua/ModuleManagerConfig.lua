local ModuleManagerConfig = {}
ModuleManagerConfig.SubModuleSwitcherState = {
  None = 1,
  FadeInToBlack = 2,
  ClearSubModule = 3,
  UnInitialize = 4,
  Construct = 5,
  InitNetworkData = 11,
  Initialize = 6,
  Active = 7,
  ActiveFinish = 8,
  FadeOutBlack = 9,
  Finish = 10
}
ModuleManagerConfig.BlackBoardFadeInTime = 0.2
ModuleManagerConfig.BlackBoardFadeOutTime = 0.2
ModuleManagerConfig.WidgetsFadeInTime = 0.1
ModuleManagerConfig.WidgetsFadeOutTime = 0.2
return ModuleManagerConfig
