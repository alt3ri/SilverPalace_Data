local SL_Common_SpotLight = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_SpotLight.value = {
  {
    SystemName = "SpotLightSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_SpotLight/ModuleSystem/s_CSM_SL_SpotLight"
  },
  {
    SystemName = "SpotLightAreaControl",
    SystemPath = "/Module/CommonSubModule/SubModule_SpotLight/ModuleSystem/s_CSM_SL_SpotLightAreaControl"
  }
}
return SL_Common_SpotLight
