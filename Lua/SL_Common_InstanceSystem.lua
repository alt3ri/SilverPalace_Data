local SL_Common_InstanceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_InstanceSystem.value = {
  {
    SystemName = "FilterSystem",
    SystemPath = "Module/CommonSubModule/SubModule_InstanceSystem/ModuleSystem/Filter/s_Common_InstanceFilterSystem"
  },
  {
    SystemName = "InstanceSystem",
    SystemPath = "Module/CommonSubModule/SubModule_InstanceSystem/ModuleSystem/s_Common_InstanceSystem"
  }
}
return SL_Common_InstanceSystem
