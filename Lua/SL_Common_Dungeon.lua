local SL_Common_Dungeon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Dungeon.value = {
  {
    SystemName = "DungeonProcessSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessSystem"
  },
  {
    SystemName = "RepeatableDungeonGameplaySystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/s_CSM_D_RepeatableDungeonGameplaySystem"
  },
  {
    SystemName = "AbyssGamplaySystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/s_CSM_D_AbyssGamplaySystem"
  },
  {
    SystemName = "CharacterTrialGameplay",
    SystemPath = "/Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/s_CSM_D_CharacterTrialGameplay"
  }
}
return SL_Common_Dungeon
