local SL_Common_SystemFunctionController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_SystemFunctionController.value = {
  {
    SystemName = "TypeDecoderSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/s_CSM_SFC_SystemFunctionTypeDecoder"
  },
  {
    SystemName = "SystemFunctionInfoCenter",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/s_CSM_SFC_SystemFunctionInfoCenter"
  },
  {
    SystemName = "FunctionStateChanger",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/s_CSM_SFC_FunctionStateChanger"
  },
  {
    SystemName = "SystemFunctionSwitchController",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/s_CSM_SFC_SystemFunctionSwitchController"
  },
  {
    SystemName = "SystemFunctionJump",
    SystemPath = "/Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/s_CSM_SFC_SystemFunctionJump"
  }
}
return SL_Common_SystemFunctionController
