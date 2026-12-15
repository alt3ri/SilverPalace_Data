local SL_BW_Case = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_Case.value = {
  {
    SystemName = "CaseFakeData",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_Case/ModuleSystem/s_BW_C_CaseFakeData"
  },
  {
    SystemName = "CaseNetWork",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_Case/ModuleSystem/s_BW_C_NetWork"
  },
  {
    SystemName = "Case",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_Case/ModuleSystem/s_BW_C_Case"
  }
}
return SL_BW_Case
