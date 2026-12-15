local SMC_HR_HorseRaceBigCountdown = {}
SMC_HR_HorseRaceBigCountdown.WidgetPanelList = {
  {
    WidgetName = "UMG_HorseRace_CountDown",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceBigCountdown/UMG_HorseRace_CountDown.UMG_HorseRace_CountDown_C",
    ZOrder = -2,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceBigCountdown/Controller/c_UMG_HorseRace_CountDown",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceBigCountdown
  }
}
return SMC_HR_HorseRaceBigCountdown
