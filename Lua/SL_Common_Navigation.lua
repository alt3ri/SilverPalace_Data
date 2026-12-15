local SL_Common_Navigation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Navigation.value = {
  {
    SystemName = "Navigation",
    SystemPath = "/Module/CommonSubModule/SubModule_Navigation/ModuleSystem/s_CSM_N_Navigation"
  },
  {
    SystemName = "NavUniqueCache",
    SystemPath = "/Module/CommonSubModule/SubModule_Navigation/ModuleSystem/s_CSM_N_NavUniqueCache"
  },
  {
    SystemName = "NavSave",
    SystemPath = "/Module/CommonSubModule/SubModule_Navigation/ModuleSystem/s_CSM_N_NavSave"
  }
}
return SL_Common_Navigation
