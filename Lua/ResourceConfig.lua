local ResourceConfig = {}
ResourceConfig.ZhSplashSetting = {
  TexGameLogo = "/Game/StartUpDev/UI/Atlas/MainModule_HotUpdateV1/SM_HotUpdateV1_HotUpdateV1/icon_login_gamelogo.icon_login_gamelogo",
  TexHealthTips = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Chinese/icon_login_healthy.icon_login_healthy",
  TexCorpLogo = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Chinese/icon_login_happyelementslogo.icon_login_happyelementslogo"
}
ResourceConfig.ZhTWSplashSetting = {
  TexGameLogo = "/Game/StartUpDev/UI/Atlas/MainModule_HotUpdateV1/SM_HotUpdateV1_HotUpdateV1/img_login_logo_chinese2.img_login_logo_chinese2",
  TexHealthTips = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Chinese/icon_login_healthy.icon_login_healthy",
  TexCorpLogo = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Chinese/icon_login_happyelementslogo.icon_login_happyelementslogo"
}
ResourceConfig.EnSplashSetting = {
  TexGameLogo = "/Game/StartUpDev/UI/Atlas/MainModule_HotUpdateV1/SM_HotUpdateV1_HotUpdateV1/icon_login_gamelogo_english.icon_login_gamelogo_english",
  TexHealthTips = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/English/icon_login_healthy.icon_login_healthy",
  TexCorpLogo = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/English/icon_login_happyelementslogo.icon_login_happyelementslogo"
}
ResourceConfig.JaSplashSetting = {
  TexGameLogo = "/Game/StartUpDev/UI/Atlas/MainModule_HotUpdateV1/SM_HotUpdateV1_HotUpdateV1/img_login_logo_japanese.img_login_logo_japanese",
  TexHealthTips = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Japanese/icon_login_healthy.icon_login_healthy",
  TexCorpLogo = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Japanese/icon_login_happyelementslogo.icon_login_happyelementslogo"
}
ResourceConfig.KoSplashSetting = {
  TexGameLogo = "/Game/StartUpDev/UI/Atlas/MainModule_HotUpdateV1/SM_HotUpdateV1_HotUpdateV1/icon_login_gamelogo_kr.icon_login_gamelogo_kr",
  TexHealthTips = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Korean/icon_login_healthy.icon_login_healthy",
  TexCorpLogo = "/Game/StartUpDev/UI/Atlas/MainModule_Splash/Language/Korean/icon_login_happyelementslogo.icon_login_happyelementslogo"
}
ResourceConfig.SplashConfigs = {
  ResourceConfig.ZhSplashSetting,
  ResourceConfig.ZhTWSplashSetting,
  ResourceConfig.EnSplashSetting,
  ResourceConfig.JaSplashSetting,
  ResourceConfig.KoSplashSetting
}
ResourceConfig.VersionUpdateRes = {
  PlayerUpdateLoopPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_VersionUpdate/Update_Loop_Movie/MP_Update_Loop.MP_Update_Loop",
  SourceUpdateLoopPath = "/Game/StartUpDev/Movies/Update_Loop.Update_Loop",
  TexUpdateLoopPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/Login_Loop_Movie/MT_Login_Loop.MT_Login_Loop",
  VidUpdateLoopPath = "/Game/StartUpDev/Movies/Update_Loop.mp4",
  MatUpdateLoopPath = "/Game/MasterMaterial/Shaders/MainMaterialInstance/UI/MI_VidScale2Fill.MI_VidScale2Fill",
  PlayerUpdate2LoginPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_VersionUpdate/Update_To_Login_Movie/MP_Update_To_Login.MP_Update_To_Login",
  SourceUpdate2LoginPath = "/Game/StartUpDev/Movies/Update_To_Login.Update_To_Login"
}
ResourceConfig.LoginRes = {
  PlayerLoginPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/Login_Loop_Movie/MP_Login_Loop.MP_Login_Loop",
  SourceLoginPath = "/Game/StartUpDev/Movies/Login_Loop.Login_Loop"
}
return ResourceConfig
