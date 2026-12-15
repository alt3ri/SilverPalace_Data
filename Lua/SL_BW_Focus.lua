local SL_BW_Focus = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_Focus.value = {
  {
    SystemName = "InputListener",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_Focus/ModuleSystem/s_BW_Foc_InputListenerSystem"
  },
  {
    SystemName = "TraceChecker",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_Focus/ModuleSystem/s_BW_Foc_FocusTraceSystem"
  },
  {
    SystemName = "FocusStateManager",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_Focus/ModuleSystem/s_BW_F_FocusStateManager"
  }
}
return SL_BW_Focus
