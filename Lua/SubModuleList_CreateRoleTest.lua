local SubModuleList_CreateRoleTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleSubModuleList)
SubModuleList_CreateRoleTest.value = {
  {
    SubModuleName = "GameEffect",
    SubModulePath = "Module/CommonSubModule/SubModule_GameEffect/SM_Common_GameEffect"
  },
  {
    SubModuleName = "SystemFunctionController",
    SubModulePath = "Module/CommonSubModule/SubModule_SystemFunctionController/SM_Common_SystemFunctionController"
  },
  {
    SubModuleName = "GameplaySystemDispatcher",
    SubModulePath = "Module/CommonSubModule/SubModule_GameplaySystemDispatcher/SM_Common_GameplaySystemDispatcher"
  },
  {
    SubModuleName = "InteractingObjectSubModule",
    SubModulePath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/SM_BW_InteractingObject"
  },
  {
    SubModuleName = "SPSequenceManager",
    SubModulePath = "Module/CommonSubModule/SubModule_SPSequenceManager/SM_Common_SPSequenceManager"
  },
  {
    SubModuleName = "SystemStateObserver",
    SubModulePath = "/Module/CommonSubModule/SubModule_SystemStateObserver/SM_Common_SystemStateObserver"
  },
  {
    SubModuleName = "ScenarioModule",
    SubModulePath = "Module/CommonSubModule/SubModule_Scenario/SM_Common_Scenario"
  },
  {
    SubModuleName = "PuzzleModule",
    SubModulePath = "Module/CommonSubModule/SubModule_Puzzle/SM_Common_Puzzle"
  },
  {
    SubModuleName = "SensitiveWord",
    SubModulePath = "/Module/CommonSubModule/SubModule_SensitiveWord/SM_Common_SensitiveWord"
  },
  {
    SubModuleName = "FlowControl",
    SubModulePath = "/Module/MainModule_CreateRole/SM_CR_FlowControl/SM_CR_FlowControl"
  },
  {
    SubModuleName = "CreateRole",
    SubModulePath = "/Module/MainModule_CreateRoleTest/SM_CRT_CreateRole/SM_CRT_CreateRole"
  },
  {
    SubModuleName = "CreateRoleUI",
    SubModulePath = "/Module/MainModule_CreateRole/SM_CR_CreateRoleUI/SM_CR_CreateRoleUI"
  }
}
return SubModuleList_CreateRoleTest
