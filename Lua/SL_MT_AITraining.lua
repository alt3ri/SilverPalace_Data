local SL_MT_AITraining = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_MT_AITraining.value = {
  {
    SystemName = "AITrainingSystem",
    SystemPath = "Module/MainModule_MonsterTraining/SM_MT_AITraining/ModuleSystem/s_MT_AI_AITrainingSystem"
  },
  {
    SystemName = "AITrainingGMUISystem",
    SystemPath = "/Module/MainModule_MonsterTraining/SM_MT_AITraining/ModuleSystem/s_MT_AI_AITrainingGMUISystem"
  }
}
return SL_MT_AITraining
