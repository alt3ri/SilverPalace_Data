local SL_Common_TaskSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_TaskSystem.value = {
  {
    SystemName = "TaskInfoSystem",
    SystemPath = "Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_Common_TS_TaskInfoSystem"
  },
  {
    SystemName = "TaskDebugPanel",
    SystemPath = "/Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_CSM_TS_TaskDebugPanel"
  },
  {
    SystemName = "TaskLoadNet",
    SystemPath = "Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_CSM_TS_TaskLoadNet"
  },
  {
    SystemName = "TaskLoad",
    SystemPath = "/Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_CSM_TS_TaskLoad"
  },
  {
    SystemName = "TaskLoadDirect",
    SystemPath = "Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_CSM_TS_TaskLoadDirect"
  },
  {
    SystemName = "TaskArchiveTest",
    SystemPath = "Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_Common_TS_TaskArchiveTest"
  },
  {
    SystemName = "TaskHardTest",
    SystemPath = "Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_Common_TS_TaskHardTest"
  },
  {
    SystemName = "TaskLocalVar",
    SystemPath = "/Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/s_CSM_TS_TaskLocalVar"
  }
}
return SL_Common_TaskSystem
