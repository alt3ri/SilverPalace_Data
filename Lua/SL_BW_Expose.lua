local SL_BW_Expose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_Expose.value = {
  {
    SystemName = "Expose",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_Expose/ModuleSystem/s_BW_E_Expose"
  },
  {
    SystemName = "ExposeBattleData",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_Expose/ModuleSystem/s_BW_E_ExposeBattleData"
  },
  {
    SystemName = "ExposeLimit",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_Expose/ModuleSystem/s_BW_E_ExposeLimit"
  }
}
return SL_BW_Expose
