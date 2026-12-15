local SL_Common_MobileOperation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_MobileOperation.value = {
  {
    SystemName = "MobileOperationCheckFunction",
    SystemPath = "/Module/CommonSubModule/SubModule_MobileOperation/ModuleSystem/s_CSM_MO_MobileOperationCheckFunction"
  },
  {
    SystemName = "MobileOperation",
    SystemPath = "/Module/CommonSubModule/SubModule_MobileOperation/ModuleSystem/s_CSM_MO_MobileOperation"
  },
  {
    SystemName = "MobileOperationDefaultDispatcher",
    SystemPath = "/Module/CommonSubModule/SubModule_MobileOperation/ModuleSystem/s_CSM_MO_MobileOperationDefaultDispatcher"
  }
}
return SL_Common_MobileOperation
