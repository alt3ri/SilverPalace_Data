local SL_Common_BattleAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_BattleAttribute.value = {
  {
    SystemName = "AttributesCollector",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleAttribute/ModuleSystem/s_CSM_BA_AttributesCollector"
  },
  {
    SystemName = "MainData",
    SystemPath = "Module/CommonSubModule/SubModule_BattleAttribute/ModuleSystem/s_BattleAttribute_MainData"
  },
  {
    SystemName = "DebugData",
    SystemPath = "Module/CommonSubModule/SubModule_BattleAttribute/ModuleSystem/s_BattleAttribute_DebugData"
  }
}
return SL_Common_BattleAttribute
