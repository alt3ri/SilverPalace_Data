local SL_Common_Safe = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Safe.value = {
  {
    SystemName = "SafeSystem",
    SystemPath = "Module/CommonSubModule/SubModule_Safe/ModuleSystem/s_CSM_Safe_SafeSystem"
  },
  {
    SystemName = "SafeCameraSystem",
    SystemPath = "Module/CommonSubModule/SubModule_Safe/ModuleSystem/s_CSM_Safe_CameraSystem"
  }
}
return SL_Common_Safe
