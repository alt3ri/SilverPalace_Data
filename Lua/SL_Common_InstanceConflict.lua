local SL_Common_InstanceConflict = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_InstanceConflict.value = {
  {
    SystemName = "ConflictBroker",
    SystemPath = "Module/CommonSubModule/SubModule_InstanceConflict/ModuleSystem/s_Common_IC_ConflictBroker"
  },
  {
    SystemName = "NPCConflict",
    SystemPath = "Module/CommonSubModule/SubModule_InstanceConflict/ModuleSystem/s_Common_IC_NPCConflict"
  }
}
return SL_Common_InstanceConflict
