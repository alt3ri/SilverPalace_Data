local SL_Common_BattleField = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_BattleField.value = {
  {
    SystemName = "BattleFieldSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleField/ModuleSystem/s_CSM_BF_BattleFieldSystem"
  },
  {
    SystemName = "BattleTimeSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleField/ModuleSystem/s_CSM_BF_BattleTimeSystem"
  },
  {
    SystemName = "CombatRegulationSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleField/ModuleSystem/s_CSM_BF_CombatRegulationSystem"
  },
  {
    SystemName = "SyncBattleDataSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleField/ModuleSystem/s_CSM_BF_SyncBattleDataSystem"
  }
}
return SL_Common_BattleField
