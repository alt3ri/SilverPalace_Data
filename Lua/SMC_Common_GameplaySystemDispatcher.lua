local SMC_Common_GameplaySystemDispatcher = {}
SMC_Common_GameplaySystemDispatcher.HandleObj = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Handles/gsd_Dispatcher_Handle"
SMC_Common_GameplaySystemDispatcher.Jobs = {
  BlackBlock = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_BlackBlock",
  WorldState = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_WorldState",
  LoadSubModules = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_LoadSubModules",
  UnLoadSubModules = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_UnLoadSubModules",
  BirdBlock = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_BirdBlock",
  DynamicTransitionBlock = "/Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_DynamicTransitionBlock"
}
return SMC_Common_GameplaySystemDispatcher
