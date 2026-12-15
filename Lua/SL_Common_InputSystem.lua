local SL_Common_InputSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_InputSystem.value = {
  {
    SystemName = "InputSystem",
    SystemPath = "Module/CommonSubModule/SubModule_InputSystem/ModuleSystem/s_Common_InputSystem"
  },
  {
    SystemName = "MountBuffer",
    SystemPath = "Module/CommonSubModule/SubModule_InputSystem/ModuleSystem/s_CSM_IS_MountBuffer"
  }
}
return SL_Common_InputSystem
