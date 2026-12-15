local SMC_HR_HorseRaceBeginningUI = {}
SMC_HR_HorseRaceBeginningUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HorseRace_Loading",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceBeginningUI/UMG_HorseRace_Loading.UMG_HorseRace_Loading_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceBeginningUI/Controller/c_UMG_HorseRace_Loading",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceBeginningUI
  }
}
return SMC_HR_HorseRaceBeginningUI
