local SL_BW_POITask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_POITask.value = {
  {
    SystemName = "POITask",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_POITask/ModuleSystem/s_BW_POIT_POITask"
  },
  {
    SystemName = "HuntPOI",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_POITask/ModuleSystem/s_BW_POIT_HuntPOI"
  },
  {
    SystemName = "POITaskStreet",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_POITask/ModuleSystem/s_BW_POIT_POITask_Street"
  }
}
return SL_BW_POITask
