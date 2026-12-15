local SL_Common_PopupQueue = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PopupQueue.value = {
  {
    SystemName = "Scheduler",
    SystemPath = "/Module/CommonSubModule/SubModule_PopupQueue/ModuleSystem/s_CSM_PQ_Scheduler"
  },
  {
    SystemName = "DebugPanel",
    SystemPath = "/Module/CommonSubModule/SubModule_PopupQueue/ModuleSystem/s_CSM_PQ_DebugPanel"
  },
  {
    SystemName = "GMCommands",
    SystemPath = "/Module/CommonSubModule/SubModule_PopupQueue/ModuleSystem/s_CSM_PQ_GMCommands"
  }
}
return SL_Common_PopupQueue
