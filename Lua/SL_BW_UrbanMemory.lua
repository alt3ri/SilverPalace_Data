local SL_BW_UrbanMemory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_UrbanMemory.value = {
  {
    SystemName = "UrbanMemory",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_UrbanMemory/ModuleSystem/s_BW_UM_UrbanMemory"
  },
  {
    SystemName = "CoreCollection",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_UrbanMemory/ModuleSystem/s_BW_UM_CoreCollection"
  },
  {
    SystemName = "ObserveCollection",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_UrbanMemory/ModuleSystem/s_BW_UM_ObserveCollection"
  },
  {
    SystemName = "BookCollection",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_UrbanMemory/ModuleSystem/s_BW_UM_BookCollection"
  }
}
return SL_BW_UrbanMemory
