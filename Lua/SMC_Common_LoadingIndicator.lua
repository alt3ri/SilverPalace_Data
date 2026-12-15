local SMC_Common_LoadingIndicator = {}
SMC_Common_LoadingIndicator.WidgetPanelList = {
  {
    WidgetName = "StartUp_LoadingIndicator",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLoading,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/StartUp_LoadingIndicator/UMG_Common_LoadingIndicator.UMG_Common_LoadingIndicator_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_LoadingIndicator/Controller/c_UMG_Common_LoadingIndicator"
  }
}
return SMC_Common_LoadingIndicator
