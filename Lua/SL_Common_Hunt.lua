local SL_Common_Hunt = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Hunt.value = {
  {
    SystemName = "Network",
    SystemPath = "/Module/CommonSubModule/SubModule_Hunt/ModuleSystem/s_CSM_H_Network"
  },
  {
    SystemName = "BattleFieldDecorator",
    SystemPath = "/Module/CommonSubModule/SubModule_Hunt/ModuleSystem/s_CSM_H_BattleFieldDecorator"
  },
  {
    SystemName = "MonsterHunter",
    SystemPath = "/Module/CommonSubModule/SubModule_Hunt/ModuleSystem/s_CSM_H_MonsterHunter"
  },
  {
    SystemName = "FakeData",
    SystemPath = "/Module/CommonSubModule/SubModule_Hunt/ModuleSystem/s_CSM_H_FakeData"
  },
  {
    SystemName = "GMCommands",
    SystemPath = "/Module/CommonSubModule/SubModule_Hunt/ModuleSystem/s_CSM_H_GMCommands"
  }
}
return SL_Common_Hunt
