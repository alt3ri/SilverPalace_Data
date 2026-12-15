local SL_Common_RepeatableDungeonSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_RepeatableDungeonSystem.value = {
  {
    SystemName = "Common",
    SystemPath = "/Module/CommonSubModule/SubModule_RepeatableDungeonSystem/ModuleSystem/s_CSM_RDS_Common"
  },
  {
    SystemName = "WorldBoss",
    SystemPath = "/Module/CommonSubModule/SubModule_RepeatableDungeonSystem/ModuleSystem/s_CSM_RDS_WorldBoss"
  },
  {
    SystemName = "Dungeon",
    SystemPath = "/Module/CommonSubModule/SubModule_RepeatableDungeonSystem/ModuleSystem/s_CSM_RDS_Dungeon"
  },
  {
    SystemName = "ZombieWave",
    SystemPath = "/Module/CommonSubModule/SubModule_RepeatableDungeonSystem/ModuleSystem/s_CSM_RDS_ZombieWave"
  }
}
return SL_Common_RepeatableDungeonSystem
