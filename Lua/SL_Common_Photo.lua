local SL_Common_Photo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Photo.value = {
  {
    SystemName = "PhotoSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Photo/ModuleSystem/s_CSM_P_PhotoSystem"
  },
  {
    SystemName = "PhotoDetectionSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Photo/ModuleSystem/s_CSM_P_PhotoDetectionSystem"
  },
  {
    SystemName = "PhotoSettingSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Photo/ModuleSystem/s_CSM_P_PhotoSettingSystem"
  }
}
return SL_Common_Photo
