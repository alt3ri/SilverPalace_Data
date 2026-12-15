local SL_Common_LocationPoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_LocationPoint.value = {
  {
    SystemName = "SavePoint",
    SystemPath = "/Module/CommonSubModule/SubModule_LocationPoint/ModuleSystem/s_CSM_LP_SavePoint"
  },
  {
    SystemName = "TeleportPoint",
    SystemPath = "/Module/CommonSubModule/SubModule_LocationPoint/ModuleSystem/s_CSM_LP_TeleportPoint"
  },
  {
    SystemName = "POITaskRegionSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_LocationPoint/ModuleSystem/s_CSM_LP_POITaskRegionSystem"
  }
}
return SL_Common_LocationPoint
