local SubModuleList_CreateRole = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleSubModuleList)
SubModuleList_CreateRole.value = {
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
    SubModulePath = "/Module/MainModule_CreateRole/SM_CR_CreateRole/SM_CR_CreateRole"
  },
  {
    SubModuleName = "CreateRoleUI",
    SubModulePath = "/Module/MainModule_CreateRole/SM_CR_CreateRoleUI/SM_CR_CreateRoleUI"
  },
  {
    SubModuleName = "LocationPointModule",
    SubModulePath = "Module/CommonSubModule/SubModule_LocationPoint/SM_Common_LocationPoint"
  },
  {
    SubModuleName = "MapExplorationManger",
    SubModulePath = "/Module/MainModule_BigWorld/SM_BW_MapExplorationManger/SM_BW_MapExplorationManger"
  },
  {
    SubModuleName = "InputSystem",
    SubModulePath = "Module/CommonSubModule/SubModule_InputSystem/SM_Common_InputSystem"
  },
  {
    SubModuleName = "GameSettingSubModule",
    SubModulePath = "Module/CommonSubModule/SubModule_GameSettingSubModule/SM_Common_GameSettingSubModule"
  },
  {
    SubModuleName = "UIManager",
    SubModulePath = "/Module/CommonSubModule/SubModule_UIManager/SM_Common_UIManager"
  },
  {
    SubModuleName = "UINavigationActionBar",
    SubModulePath = "/Module/CommonSubModule/SubModule_UINavigationActionBar/SM_Common_UINavigationActionBar"
  },
  {
    SubModuleName = "VisibilityModule",
    SubModulePath = "/Module/CommonSubModule/SubModule_Visibility/SM_Common_Visibility"
  },
  {
    SubModuleName = "Popup",
    SubModulePath = "/Module/CommonSubModule/SubModule_Popup/SM_Common_Popup"
  },
  {
    SubModuleName = "GlobalFloatingPrompt",
    SubModulePath = "Module/CommonSubModule/SubModule_GlobalFloatingPrompt/SM_Common_GlobalFloatingPrompt"
  },
  {
    SubModuleName = "FilterCommon",
    SubModulePath = "/Module/CommonSubModule/SubModule_FilterCommon/SM_Common_FilterCommon"
  },
  {
    SubModuleName = "WorldRegionModule",
    SubModulePath = "Module/CommonSubModule/SubModule_WorldRegion/SM_Common_WorldRegion"
  }
}
return SubModuleList_CreateRole
