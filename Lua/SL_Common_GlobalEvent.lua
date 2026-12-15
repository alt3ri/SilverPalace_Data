local SL_Common_GlobalEvent = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GlobalEvent.value = {
  {
    SystemName = "GlobalEvent",
    SystemPath = "/Module/CommonSubModule/SubModule_GlobalEvent/ModuleSystem/s_CSM_GE_GlobalEvent"
  },
  {
    SystemName = "EventTrigger",
    SystemPath = "/Module/CommonSubModule/SubModule_GlobalEvent/ModuleSystem/s_CSM_GE_EventTrigger"
  }
}
return SL_Common_GlobalEvent
