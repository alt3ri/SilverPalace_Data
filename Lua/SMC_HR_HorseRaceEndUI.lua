local SMC_HR_HorseRaceEndUI = {}
SMC_HR_HorseRaceEndUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HorseRace_Finish",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceEndUI/UMG_HorseRace_Finish.UMG_HorseRace_Finish_C",
    ZOrder = 2,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceEndUI/Controller/c_UMG_HorseRace_Finish",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceEndUI
  }
}
SMC_HR_HorseRaceEndUI.RankIconPath = {
  [1] = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_HorseRace/Img_HorseRace_Rank_1.Img_HorseRace_Rank_1",
  [2] = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_HorseRace/Img_HorseRace_Rank_2.Img_HorseRace_Rank_2",
  [3] = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_HorseRace/Img_HorseRace_Rank_3.Img_HorseRace_Rank_3"
}
return SMC_HR_HorseRaceEndUI
