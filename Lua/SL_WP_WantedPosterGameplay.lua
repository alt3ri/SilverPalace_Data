local SL_WP_WantedPosterGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_WP_WantedPosterGameplay.value = {
  {
    SystemName = "RogueSubLevelSystem",
    SystemPath = "/Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/ModuleSystem/s_WP_WPG_RogueSubLevelSystem"
  },
  {
    SystemName = "WantedPosterGameplaySystem",
    SystemPath = "/Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/ModuleSystem/s_WP_WPG_WantedPosterGameplaySystem"
  },
  {
    SystemName = "WantedPosterBattleSystem",
    SystemPath = "/Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/ModuleSystem/s_WP_WPG_WantedPosterBattleSystem"
  },
  {
    SystemName = "WPCommonData",
    SystemPath = "/Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/ModuleSystem/s_WP_WPG_WPCommonData"
  }
}
return SL_WP_WantedPosterGameplay
