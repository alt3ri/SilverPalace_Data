local SubModuleList_VersionUpdate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleSubModuleList)
SubModuleList_VersionUpdate.value = {
  {
    SubModuleName = "GameSettingCenter",
    SubModulePath = "/Module/CommonSubModule/SubModule_GameSettingCenter/SM_Common_GameSettingCenter"
  },
  {
    SubModuleName = "VersionUpdate",
    SubModulePath = "/StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/SM_VU_VersionUpdate"
  },
  {
    SubModuleName = "LoadingIndicator",
    SubModulePath = "/Module/CommonSubModule/SubModule_LoadingIndicator/SM_Common_LoadingIndicator"
  },
  {
    SubModuleName = "InputSystem",
    SubModulePath = "/Module/CommonSubModule/SubModule_InputSystem/SM_Common_InputSystem"
  },
  {
    SubModuleName = "UINavigation",
    SubModulePath = "/Module/CommonSubModule/SubModule_UINavigation/SM_Common_UINavigation"
  },
  {
    SubModuleName = "UIManager",
    SubModulePath = "/Module/CommonSubModule/SubModule_UIManager/SM_Common_UIManager"
  },
  {
    SubModuleName = "GameSettingSubModule",
    SubModulePath = "/Module/CommonSubModule/SubModule_GameSettingSubModule/SM_Common_GameSettingSubModule"
  },
  {
    SubModuleName = "GameSettingUI",
    SubModulePath = "/Module/CommonSubModule/SubModule_GameSettingUI/SM_Common_GameSettingUI"
  }
}
return SubModuleList_VersionUpdate
