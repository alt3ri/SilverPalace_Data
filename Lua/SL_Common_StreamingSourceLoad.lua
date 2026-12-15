local SL_Common_StreamingSourceLoad = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_StreamingSourceLoad.value = {
  {
    SystemName = "LogicSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_StreamingSourceLoad/ModuleSystem/s_CSSL_LogicSystem"
  },
  {
    SystemName = "NewStreamingSourceSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_StreamingSourceLoad/ModuleSystem/s_CSSL_NewStreamingSourceSystem"
  }
}
return SL_Common_StreamingSourceLoad
