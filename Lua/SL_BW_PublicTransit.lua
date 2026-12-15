local SL_BW_PublicTransit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_PublicTransit.value = {
  {
    SystemName = "Manager",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_PublicTransit/ModuleSystem/s_BW_PT_Manager"
  },
  {
    SystemName = "StationPuzzle_Manager",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_PublicTransit/ModuleSystem/s_BW_PT_StationPuzzle_Manager"
  }
}
return SL_BW_PublicTransit
