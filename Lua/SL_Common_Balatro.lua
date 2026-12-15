local SL_Common_Balatro = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Balatro.value = {
  {
    SystemName = "LogicDriver",
    SystemPath = "/Module/CommonSubModule/SubModule_Balatro/ModuleSystem/s_CSM_B_LogicDriver"
  },
  {
    SystemName = "Network",
    SystemPath = "/Module/CommonSubModule/SubModule_Balatro/ModuleSystem/s_CSM_B_Network"
  },
  {
    SystemName = "FakeNetwork",
    SystemPath = "/Module/CommonSubModule/SubModule_Balatro/ModuleSystem/s_CSM_B_FakeNetwork"
  },
  {
    SystemName = "Data",
    SystemPath = "/Module/CommonSubModule/SubModule_Balatro/ModuleSystem/s_CSM_B_Data"
  }
}
return SL_Common_Balatro
