local SL_WP_WantedPosterHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_WP_WantedPosterHUD.value = {
  {
    SystemName = "Main",
    SystemPath = "/Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/ModuleSystem/s_WP_WPHUD_WantedPosterHUD"
  },
  {
    SystemName = "WPReactorSystem",
    SystemPath = "/Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/ModuleSystem/s_WP_WPHUD_ReactorSystem"
  }
}
return SL_WP_WantedPosterHUD
