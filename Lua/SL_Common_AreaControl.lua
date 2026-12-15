local SL_Common_AreaControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_AreaControl.value = {
  {
    SystemName = "AreaControl",
    SystemPath = "/Module/CommonSubModule/SubModule_AreaControl/ModuleSystem/s_CSM_AC_AreaControl"
  },
  {
    SystemName = "AreaControlDebug",
    SystemPath = "/Module/CommonSubModule/SubModule_AreaControl/ModuleSystem/s_CSM_AC_AreaControlDebug"
  },
  {
    SystemName = "AreaControlBoxDebug",
    SystemPath = "/Module/CommonSubModule/SubModule_AreaControl/ModuleSystem/s_CSM_AC_AreaControlBoxDebug"
  },
  {
    SystemName = "AreaInstanceChange",
    SystemPath = "/Module/CommonSubModule/SubModule_AreaControl/ModuleSystem/s_CSM_AC_AreaInstanceChange"
  }
}
return SL_Common_AreaControl
