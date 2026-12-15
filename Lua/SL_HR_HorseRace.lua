local SL_HR_HorseRace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_HR_HorseRace.value = {
  {
    SystemName = "HorseRaceGameplaySystem",
    SystemPath = "/Module/MainModule_HorseRace/SM_HR_HorseRace/ModuleSystem/s_HR_HR_HorseRaceGameplaySystem"
  },
  {
    SystemName = "HorseRaceInteractActorSystem",
    SystemPath = "/Module/MainModule_HorseRace/SM_HR_HorseRace/ModuleSystem/s_HR_HR_HorseRaceInteractActorSystem"
  },
  {
    SystemName = "HorseRaceProcessSystem",
    SystemPath = "/Module/MainModule_HorseRace/SM_HR_HorseRace/ModuleSystem/s_HR_HR_HorseRaceProcessSystem"
  },
  {
    SystemName = "HorseRaceTrackSystem",
    SystemPath = "/Module/MainModule_HorseRace/SM_HR_HorseRace/ModuleSystem/s_HR_HR_HorseRaceTrackSystem"
  }
}
return SL_HR_HorseRace
