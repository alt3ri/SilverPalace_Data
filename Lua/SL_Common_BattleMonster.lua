local SL_Common_BattleMonster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_BattleMonster.value = {
  {
    SystemName = "BattleMonster",
    SystemPath = "Module/CommonSubModule/SubModule_BattleMonster/ModuleSystem/s_Common_BattleMonsterSystem"
  },
  {
    SystemName = "GroupAI",
    SystemPath = "Module/CommonSubModule/SubModule_BattleMonster/ModuleSystem/s_Common_GroupAISystem"
  },
  {
    SystemName = "MonsterHealthSystem",
    SystemPath = "Module/CommonSubModule/SubModule_BattleMonster/ModuleSystem/s_Common_MonsterHealthSystem"
  },
  {
    SystemName = "TutorialSystem",
    SystemPath = "Module/CommonSubModule/SubModule_BattleMonster/ModuleSystem/s_Common_TutorialSystem"
  },
  {
    SystemName = "MonsterExecuteSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleMonster/ModuleSystem/s_CSM_BM_MonsterExecuteSystem"
  }
}
return SL_Common_BattleMonster
