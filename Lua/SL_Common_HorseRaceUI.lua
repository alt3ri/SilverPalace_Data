local SL_Common_HorseRaceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_HorseRaceUI.value = {
  {
    SystemName = "HorseRaceTrackUISys",
    SystemPath = "/Module/CommonSubModule/SubModule_HorseRaceUI/ModuleSystem/s_CSM_HRUI_TrackUI"
  },
  {
    SystemName = "HorseRaceRiderUISys",
    SystemPath = "/Module/CommonSubModule/SubModule_HorseRaceUI/ModuleSystem/s_CSM_HRUI_RiderUI"
  }
}
return SL_Common_HorseRaceUI
