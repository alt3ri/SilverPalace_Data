local SL_Common_SystemStateObserver = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_SystemStateObserver.value = {
  {
    SystemName = "Observer",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemStateObserver/ModuleSystem/s_CSM_SSO_Observer"
  },
  {
    SystemName = "GameFuncControll",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemStateObserver/ModuleSystem/s_CSM_SSO_GameFuncControll"
  },
  {
    SystemName = "FunSysControll",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemStateObserver/ModuleSystem/s_CSM_SSO_FunSysControll"
  },
  {
    SystemName = "CharacterFuncControll",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemStateObserver/ModuleSystem/s_CSM_SSO_CharacterFuncControll"
  },
  {
    SystemName = "GMCommand",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemStateObserver/ModuleSystem/s_CSM_SSO_GMCommand"
  },
  {
    SystemName = "DisableToast",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemStateObserver/ModuleSystem/s_CSM_SSO_DisableToast"
  },
  {
    SystemName = "ServerDisableList",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemStateObserver/ModuleSystem/s_CSM_SSO_ServerDisableList"
  }
}
return SL_Common_SystemStateObserver
