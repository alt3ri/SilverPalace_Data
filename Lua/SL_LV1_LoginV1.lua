local SL_LV1_LoginV1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_LV1_LoginV1.value = {
  {
    SystemName = "SystemV1",
    SystemPath = "/Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/s_Login_Login_SystemV1"
  },
  {
    SystemName = "FlowAbortSystem",
    SystemPath = "/Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/s_Login_FlowAbort_System"
  },
  {
    SystemName = "QueueSystem",
    SystemPath = "/Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/s_Login_Queue_System"
  },
  {
    SystemName = "EnterGameSystem",
    SystemPath = "/Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/s_Login_EnterGame_System"
  }
}
return SL_LV1_LoginV1
