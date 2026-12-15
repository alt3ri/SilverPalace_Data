local SL_Common_GameplaySystemDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GameplaySystemDispatcher.value = {
  {
    SystemName = "Dispatcher",
    SystemPath = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/ModuleSystem/s_CSM_GSD_Dispatcher"
  },
  {
    SystemName = "DebugPanel",
    SystemPath = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/ModuleSystem/s_CSM_GSD_DebugPanel"
  }
}
return SL_Common_GameplaySystemDispatcher
