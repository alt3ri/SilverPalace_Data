local SL_BW_BigWorldPerformance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_BigWorldPerformance.value = {
  {
    SystemName = "TimePassing",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_BigWorldPerformance/ModuleSystem/s_BW_BWP_TimePassing"
  },
  {
    SystemName = "GameTimeControlUI",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_BigWorldPerformance/ModuleSystem/s_BW_BWP_GameTimeControlUI"
  }
}
return SL_BW_BigWorldPerformance
