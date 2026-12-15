local SL_BW_WorldEnemyEncounter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_WorldEnemyEncounter.value = {
  {
    SystemName = "WorldEnemyEncounter",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_WorldEnemyEncounter/ModuleSystem/s_BW_WEE_WorldEnemyEncounter"
  },
  {
    SystemName = "EnemyDetector",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_WorldEnemyEncounter/ModuleSystem/s_BW_WEE_EnemyDetector"
  }
}
return SL_BW_WorldEnemyEncounter
