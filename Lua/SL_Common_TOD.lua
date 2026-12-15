local SL_Common_TOD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_TOD.value = {
  {
    SystemName = "TODSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_TOD/ModuleSystem/s_CSM_TOD_TODSystem"
  },
  {
    SystemName = "WindField",
    SystemPath = "/Module/CommonSubModule/SubModule_TOD/ModuleSystem/s_CSM_TOD_WindField"
  }
}
return SL_Common_TOD
