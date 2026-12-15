local SL_Common_TaskNav = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_TaskNav.value = {
  {
    SystemName = "TaskNavSystem_StepTarget",
    SystemPath = "/Module/CommonSubModule/SubModule_TaskNav/ModuleSystem/s_CSM_TN_TaskNavSystem_StepTarget"
  },
  {
    SystemName = "TaskNavSystem",
    SystemPath = "Module/CommonSubModule/SubModule_TaskNav/ModuleSystem/s_CSM_TN_TaskNavSystem"
  },
  {
    SystemName = "TaskNavUI",
    SystemPath = "Module/CommonSubModule/SubModule_TaskNav/ModuleSystem/s_CSM_TN_TaskNavUI"
  },
  {
    SystemName = "TaskNavSystem_POI",
    SystemPath = "/Module/CommonSubModule/SubModule_TaskNav/ModuleSystem/s_CSM_TN_TaskNavSystem_POI"
  },
  {
    SystemName = "TaskNavSystem_Network",
    SystemPath = "/Module/CommonSubModule/SubModule_TaskNav/ModuleSystem/s_CSM_TN_TaskNavSystem_Network"
  },
  {
    SystemName = "TaskNavSystem_Hunt",
    SystemPath = "/Module/CommonSubModule/SubModule_TaskNav/ModuleSystem/s_CSM_TN_TaskNavSystem_Hunt"
  }
}
return SL_Common_TaskNav
