local SL_Common_HouseRegion = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_HouseRegion.value = {
  {
    SystemName = "HouseContainerSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_HouseRegion/ModuleSystem/s_CSM_HR_HouseContainerSystem"
  },
  {
    SystemName = "HouseScenario",
    SystemPath = "/Module/CommonSubModule/SubModule_HouseRegion/ModuleSystem/s_CSM_HR_HouseScenario"
  },
  {
    SystemName = "HouseRegionNavSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_HouseRegion/ModuleSystem/s_CSM_HR_HouseRegionNavSystem"
  }
}
return SL_Common_HouseRegion
