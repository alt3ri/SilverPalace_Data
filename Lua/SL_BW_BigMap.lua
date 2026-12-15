local SL_BW_BigMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_BigMap.value = {
  {
    SystemName = "BigMap",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_BigMap/ModuleSystem/s_BW_BM_BigMap"
  },
  {
    SystemName = "BigMapSideMgr",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_BigMap/ModuleSystem/s_BW_BM_BigMapSideMgr"
  },
  {
    SystemName = "BigMapUtils",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_BigMap/ModuleSystem/s_BW_BM_BigMapUtils"
  }
}
return SL_BW_BigMap
