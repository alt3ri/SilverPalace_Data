local SL_Common_RealtySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_RealtySystem.value = {
  {
    SystemName = "RealtyMainUI",
    SystemPath = "/Module/CommonSubModule/SubModule_RealtySystem/ModuleSystem/s_CSM_RS_RealtyMainUI"
  },
  {
    SystemName = "RealtyPatrol",
    SystemPath = "/Module/CommonSubModule/SubModule_RealtySystem/ModuleSystem/s_CSM_RS_RealtyPatrol"
  },
  {
    SystemName = "PatrolOverview",
    SystemPath = "/Module/CommonSubModule/SubModule_RealtySystem/ModuleSystem/s_CSM_RS_PatrolOverview"
  },
  {
    SystemName = "RealtyDetail",
    SystemPath = "/Module/CommonSubModule/SubModule_RealtySystem/ModuleSystem/s_CSM_RS_RealtyDetail"
  }
}
return SL_Common_RealtySystem
