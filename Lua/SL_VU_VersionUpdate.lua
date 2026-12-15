local SL_VU_VersionUpdate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_VU_VersionUpdate.value = {
  {
    SystemName = "VersionUpdate",
    SystemPath = "StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/s_VU_VU_VersionUpdate"
  },
  {
    SystemName = "StartUpDev",
    SystemPath = "StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/s_VU_VU_StartUpDev"
  }
}
return SL_VU_VersionUpdate
