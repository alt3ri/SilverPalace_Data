local SL_Common_HorseRace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_HorseRace.value = {
  {
    SystemName = "HorseRaceData",
    SystemPath = "/Module/CommonSubModule/SubModule_HorseRace/ModuleSystem/s_CSM_HR_HorseRaceData"
  },
  {
    SystemName = "HorseRaceDisplaySystem",
    SystemPath = "/Module/CommonSubModule/SubModule_HorseRace/ModuleSystem/s_CSM_HR_HorseRaceDisplaySystem"
  },
  {
    SystemName = "HorseRaceActorManager",
    SystemPath = "/Module/CommonSubModule/SubModule_HorseRace/ModuleSystem/s_CSM_HR_HorseRaceActorManager"
  }
}
return SL_Common_HorseRace
