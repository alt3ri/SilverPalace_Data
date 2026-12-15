local SL_BW_MapExplorationManger = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_MapExplorationManger.value = {
  {
    SystemName = "RegionTableReader",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_MapExplorationManger/ModuleSystem/s_BW_MM_MapExplorationTableReader"
  },
  {
    SystemName = "RegionalProgressSystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_MapExplorationManger/ModuleSystem/s_BW_MM_MapExplorationProgressSystem"
  },
  {
    SystemName = "InteractStateDataSystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_MapExplorationManger/ModuleSystem/s_BW_MM_InteractStateDataSystem"
  }
}
return SL_BW_MapExplorationManger
