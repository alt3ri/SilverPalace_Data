local SL_Common_Guide_CheckList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Guide_CheckList.value = {
  {
    SystemName = "CheckListSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Guide_CheckList/ModuleSystem/s_CSM_GCL_System"
  },
  {
    SystemName = "GCLGMCommand",
    SystemPath = "/Module/CommonSubModule/SubModule_Guide_CheckList/ModuleSystem/s_CSM_GCL_GMCommand"
  }
}
return SL_Common_Guide_CheckList
