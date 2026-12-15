local SL_Common_GachaResult = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GachaResult.value = {
  {
    SystemName = "GachaResult",
    SystemPath = "/Module/CommonSubModule/SubModule_GachaResult/ModuleSystem/s_CSM_GR_GachaResult"
  },
  {
    SystemName = "GachaVideoCeremony",
    SystemPath = "/Module/CommonSubModule/SubModule_GachaResult/ModuleSystem/s_CSM_GR_GachaVideoCeremonySystem"
  },
  {
    SystemName = "GachaScenarioCeremony",
    SystemPath = "/Module/CommonSubModule/SubModule_GachaResult/ModuleSystem/s_CSM_GR_GachaScenarioCeremonySystem"
  },
  {
    SystemName = "ScenarioUIEventDispatcher",
    SystemPath = "/Module/CommonSubModule/SubModule_GachaResult/ModuleSystem/s_CSM_GR_ScenarioUIEventDispatcher"
  }
}
return SL_Common_GachaResult
