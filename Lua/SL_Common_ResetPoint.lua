local SL_Common_ResetPoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_ResetPoint.value = {
  {
    SystemName = "ResetPoint",
    SystemPath = "/Module/CommonSubModule/SubModule_ResetPoint/ModuleSystem/s_CSM_RP_ResetPoint"
  },
  {
    SystemName = "DeathVolume",
    SystemPath = "/Module/CommonSubModule/SubModule_ResetPoint/ModuleSystem/s_CSM_RP_DeathVolume"
  },
  {
    SystemName = "InteractingResetBox",
    SystemPath = "/Module/CommonSubModule/SubModule_ResetPoint/ModuleSystem/s_CSM_RP_InteractingResetBox"
  }
}
return SL_Common_ResetPoint
