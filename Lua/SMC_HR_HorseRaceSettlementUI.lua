local SMC_HR_HorseRaceSettlementUI = {}
SMC_HR_HorseRaceSettlementUI.LocIDs = {
  Settlement_Time = 1830900021,
  Settlement_Best = 1830900042,
  Settlement_NewRecord = 1830900019
}
SMC_HR_HorseRaceSettlementUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HorseRace_Settlement_Bg",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/UMG_HorseRace_Settlement_Bg.UMG_HorseRace_Settlement_Bg_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/Controller/c_UMG_HorseRace_Settlement_Bg"
  },
  {
    WidgetName = "UMG_HorseRace_Settlement_Rank",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/UMG_HorseRace_Settlement_Rank.UMG_HorseRace_Settlement_Rank_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/Controller/c_UMG_HorseRace_Settlement_Rank"
  },
  {
    WidgetName = "UMG_HorseRace_Settlement_Subtitle",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/UMG_HorseRace_Settlement_Subtitle.UMG_HorseRace_Settlement_Subtitle_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HorseRace/SM_HR_HorseRaceSettlementUI/Controller/c_UMG_HorseRace_Settlement_Subtitle"
  }
}
return SMC_HR_HorseRaceSettlementUI
