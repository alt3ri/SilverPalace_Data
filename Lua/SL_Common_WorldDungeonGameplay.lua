local SL_Common_WorldDungeonGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_WorldDungeonGameplay.value = {
  {
    SystemName = "WorldBossGameplaySystem",
    SystemPath = "/Module/CommonSubModule/SubModule_WorldDungeonGameplay/ModuleSystem/s_CSM_WDG_WorldBossGameplaySystem"
  },
  {
    SystemName = "ZombieWaveGameplaySystem",
    SystemPath = "/Module/CommonSubModule/SubModule_WorldDungeonGameplay/ModuleSystem/s_CSM_WDG_ZombieWaveGameplaySystem"
  },
  {
    SystemName = "WorldRepeatableDungeonsGameplaySystem",
    SystemPath = "/Module/CommonSubModule/SubModule_WorldDungeonGameplay/ModuleSystem/s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem"
  }
}
return SL_Common_WorldDungeonGameplay
