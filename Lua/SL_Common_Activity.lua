local SL_Common_Activity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Activity.value = {
  {
    SystemName = "Activity_Center",
    SystemPath = "/Module/CommonSubModule/SubModule_Activity/ModuleSystem/s_CSM_A_Activity_Center"
  },
  {
    SystemName = "Activity_Main",
    SystemPath = "/Module/CommonSubModule/SubModule_Activity/ModuleSystem/s_CSM_A_Activity_Main"
  }
}
return SL_Common_Activity
